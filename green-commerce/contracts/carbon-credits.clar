;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-insufficient-payment (err u103))
(define-constant err-already-sold (err u104))
(define-constant err-not-verified (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-invalid-rating (err u107))

;; Data Variables
(define-data-var next-product-id uint u1)
(define-data-var platform-fee-percent uint u250) ;; 2.5% in basis points
(define-data-var total-carbon-offset uint u0)

;; Verifier list
(define-map verifiers principal bool)

;; Product Listings
(define-map products
  uint
  {
    seller: principal,
    name: (string-ascii 100),
    description: (string-utf8 500),
    price: uint,
    carbon-offset: uint, ;; in grams of CO2
    is-verified: bool,
    verified-by: (optional principal),
    is-sold: bool,
    category: (string-ascii 50),
    quantity: uint
  }
)

;; Purchase Records
(define-map purchases
  { buyer: principal, product-id: uint }
  {
    purchase-price: uint,
    timestamp: uint,
    carbon-saved: uint,
    rating: (optional uint)
  }
)

;; User Carbon Impact
(define-map user-carbon-impact
  principal
  {
    total-offset: uint,
    total-purchases: uint,
    total-spent: uint
  }
)

;; Seller Statistics
(define-map seller-stats
  principal
  {
    total-sales: uint,
    total-revenue: uint,
    products-listed: uint,
    average-rating: uint,
    total-ratings: uint
  }
)

;; Admin Functions
(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set verifiers verifier true)
    (ok true)))

(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-delete verifiers verifier)
    (ok true)))

(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-amount) ;; max 10%
    (var-set platform-fee-percent new-fee)
    (ok true)))

;; Product Management
(define-public (list-product 
    (name (string-ascii 100))
    (description (string-utf8 500))
    (price uint)
    (carbon-offset uint)
    (category (string-ascii 50))
    (quantity uint))
  (let
    ((product-id (var-get next-product-id))
     (seller-key tx-sender)
     (current-stats (default-to 
       { total-sales: u0, total-revenue: u0, products-listed: u0, average-rating: u0, total-ratings: u0 }
       (map-get? seller-stats seller-key))))
    (asserts! (> price u0) err-invalid-amount)
    (asserts! (> quantity u0) err-invalid-amount)
    (map-set products product-id {
      seller: tx-sender,
      name: name,
      description: description,
      price: price,
      carbon-offset: carbon-offset,
      is-verified: false,
      verified-by: none,
      is-sold: false,
      category: category,
      quantity: quantity
    })
    (map-set seller-stats seller-key (merge current-stats { 
      products-listed: (+ (get products-listed current-stats) u1)
    }))
    (var-set next-product-id (+ product-id u1))
    (ok product-id)))

(define-public (verify-product (product-id uint))
  (let
    ((product (unwrap! (map-get? products product-id) err-not-found))
     (is-verifier (default-to false (map-get? verifiers tx-sender))))
    (asserts! is-verifier err-unauthorized)
    (asserts! (not (get is-verified product)) err-invalid-amount)
    (map-set products product-id (merge product {
      is-verified: true,
      verified-by: (some tx-sender)
    }))
    (ok true)))

(define-public (update-product-quantity (product-id uint) (new-quantity uint))
  (let
    ((product (unwrap! (map-get? products product-id) err-not-found)))
    (asserts! (is-eq (get seller product) tx-sender) err-unauthorized)
    (asserts! (not (get is-sold product)) err-already-sold)
    (map-set products product-id (merge product { quantity: new-quantity }))
    (ok true)))

;; Purchase Functions
(define-public (purchase-product (product-id uint) (payment uint))
  (let
    (
      (product (unwrap! (map-get? products product-id) err-not-found))
      (buyer tx-sender)
      (seller (get seller product))
      (price (get price product))
      (carbon-offset (get carbon-offset product))
      (platform-fee (/ (* price (var-get platform-fee-percent)) u10000))
      (seller-amount (- price platform-fee))
      (buyer-impact (default-to 
        { total-offset: u0, total-purchases: u0, total-spent: u0 }
        (map-get? user-carbon-impact buyer)))
      (seller-data (default-to 
        { total-sales: u0, total-revenue: u0, products-listed: u0, average-rating: u0, total-ratings: u0 }
        (map-get? seller-stats seller)))
    )
    (asserts! (get is-verified product) err-not-verified)
    (asserts! (not (get is-sold product)) err-already-sold)
    (asserts! (> (get quantity product) u0) err-invalid-amount)
    (asserts! (>= payment price) err-insufficient-payment)
    
    ;; Update product
    (if (is-eq (get quantity product) u1)
      (map-set products product-id (merge product { is-sold: true, quantity: u0 }))
      (map-set products product-id (merge product { quantity: (- (get quantity product) u1) })))
    
    ;; Record purchase
    (map-set purchases { buyer: buyer, product-id: product-id } {
      purchase-price: price,
      timestamp: stacks-block-height,
      carbon-saved: carbon-offset,
      rating: none
    })
    
    ;; Update buyer impact
    (map-set user-carbon-impact buyer {
      total-offset: (+ (get total-offset buyer-impact) carbon-offset),
      total-purchases: (+ (get total-purchases buyer-impact) u1),
      total-spent: (+ (get total-spent buyer-impact) price)
    })
    
    ;; Update seller stats
    (map-set seller-stats seller {
      total-sales: (+ (get total-sales seller-data) u1),
      total-revenue: (+ (get total-revenue seller-data) seller-amount),
      products-listed: (get products-listed seller-data),
      average-rating: (get average-rating seller-data),
      total-ratings: (get total-ratings seller-data)
    })
    
    ;; Update global carbon offset
    (var-set total-carbon-offset (+ (var-get total-carbon-offset) carbon-offset))
    
    (ok { product-id: product-id, carbon-saved: carbon-offset, payment: price })))

(define-public (rate-purchase (product-id uint) (rating uint))
  (let
    (
      (purchase-key { buyer: tx-sender, product-id: product-id })
      (purchase (unwrap! (map-get? purchases purchase-key) err-not-found))
      (product (unwrap! (map-get? products product-id) err-not-found))
      (seller (get seller product))
      (seller-data (unwrap! (map-get? seller-stats seller) err-not-found))
      (current-total-ratings (get total-ratings seller-data))
      (current-avg (get average-rating seller-data))
      (new-total-ratings (+ current-total-ratings u1))
      (new-avg (/ (+ (* current-avg current-total-ratings) rating) new-total-ratings))
    )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (asserts! (is-none (get rating purchase)) err-invalid-amount)
    
    (map-set purchases purchase-key (merge purchase { rating: (some rating) }))
    (map-set seller-stats seller (merge seller-data {
      average-rating: new-avg,
      total-ratings: new-total-ratings
    }))
    (ok true)))

;; Read-Only Functions
(define-read-only (get-product (product-id uint))
  (ok (map-get? products product-id)))

(define-read-only (get-purchase (buyer principal) (product-id uint))
  (ok (map-get? purchases { buyer: buyer, product-id: product-id })))

(define-read-only (get-user-impact (user principal))
  (ok (map-get? user-carbon-impact user)))

(define-read-only (get-seller-stats (seller principal))
  (ok (map-get? seller-stats seller)))

(define-read-only (get-platform-stats)
  (ok {
    total-carbon-offset: (var-get total-carbon-offset),
    total-products: (- (var-get next-product-id) u1),
    platform-fee: (var-get platform-fee-percent)
  }))

(define-read-only (is-verifier (address principal))
  (ok (default-to false (map-get? verifiers address))))

(define-read-only (calculate-purchase-breakdown (product-id uint))
  (match (map-get? products product-id)
    product
      (let
        ((price (get price product))
         (fee (/ (* price (var-get platform-fee-percent)) u10000)))
        (ok (some {
          total-price: price,
          platform-fee: fee,
          seller-receives: (- price fee),
          carbon-offset: (get carbon-offset product)
        })))
    (ok none)))