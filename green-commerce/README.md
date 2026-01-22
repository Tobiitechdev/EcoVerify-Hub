# Carbon Credits Marketplace

## Overview

Carbon Credits is a decentralized eco-friendly product marketplace built for the **EcoVerify Hub** platform. This smart contract enables sellers to list sustainable products with verified carbon offset credentials, while buyers can make environmentally conscious purchases and track their positive environmental impact in real-time.

## Use Case

Traditional e-commerce lacks transparency around environmental impact. Carbon Credits solves this by:

- **Verified Green Products**: Only eco-certified products with proven carbon offsets can be sold
- **Impact Tracking**: Every purchase automatically calculates and records CO2 offset
- **Seller Accountability**: Third-party verifiers approve products before they can be purchased
- **Transparent Metrics**: Real-time tracking of individual and platform-wide environmental impact
- **Quality Assurance**: Buyer rating system ensures product quality and seller reputation

## Key Features

### Product Verification System
- Designated verifiers approve eco-friendly claims
- Products must be verified before purchase
- Transparency on who verified each product
- Prevents greenwashing and false claims

### Carbon Impact Tracking
- Each product lists carbon offset in grams of CO2
- Automatic calculation of buyer's total environmental impact
- Platform-wide carbon offset statistics
- Permanent on-chain record of positive environmental actions

### Marketplace Functions
- List products with descriptions, pricing, and carbon data
- Multiple quantity support per listing
- Category organization for easy discovery
- Inventory management for sellers
- Purchase history with timestamps

### Seller Reputation
- Track total sales and revenue per seller
- Calculate average ratings from buyers
- Display number of products listed
- Transparent performance metrics

### Buyer Analytics
- Total carbon offset achieved through purchases
- Number of eco-friendly products bought
- Total spending on sustainable goods
- Purchase history with ratings

## Technical Details

**Platform Economics:**
- Default platform fee: 2.5% (adjustable by owner)
- Maximum fee cap: 10%
- Fee collected on each transaction
- Sellers receive (price - platform fee)

**Verification Model:**
- Contract owner designates trusted verifiers
- Verifiers can approve/reject product listings
- Only verified products can be purchased
- Maintains data integrity and trust

## Usage Examples

### List an Eco-Friendly Product
```clarity
(contract-call? .carbon-credits list-product 
  "Bamboo Toothbrush Set"
  u"Biodegradable bamboo toothbrushes - 4 pack. Saves 50g plastic per set."
  u100000 ;; Price in micro-units
  u50 ;; 50 grams CO2 offset
  "Personal Care"
  u100) ;; 100 units available
;; Returns: (ok u1) - Product ID
```

### Verify a Product (Verifiers Only)
```clarity
(contract-call? .carbon-credits verify-product u1)
;; Returns: (ok true)
```

### Purchase a Product
```clarity
(contract-call? .carbon-credits purchase-product u1 u100000)
;; Returns: (ok { product-id: u1, carbon-saved: u50, payment: u100000 })
```

### Rate a Purchase
```clarity
(contract-call? .carbon-credits rate-purchase u1 u5) ;; 5-star rating
;; Returns: (ok true)
```

### Check Your Environmental Impact
```clarity
(contract-call? .carbon-credits get-user-impact tx-sender)
;; Returns: (ok (some { total-offset: u250, total-purchases: u5, total-spent: u500000 }))
```

### View Seller Statistics
```clarity
(contract-call? .carbon-credits get-seller-stats 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: seller's sales data, revenue, and ratings
```

### Calculate Purchase Breakdown
```clarity
(contract-call? .carbon-credits calculate-purchase-breakdown u1)
;; Returns: total price, platform fee, seller receives, carbon offset
```

## Admin Functions

Only contract owner can execute:
- `add-verifier`: Authorize new product verifiers
- `remove-verifier`: Revoke verifier status
- `set-platform-fee`: Adjust marketplace fee (max 10%)

## Product Lifecycle

1. **Listing**: Seller creates product with eco-credentials
2. **Verification**: Approved verifier reviews and certifies claims
3. **Purchase**: Buyer acquires verified eco-friendly product
4. **Impact Recording**: Carbon offset automatically tracked
5. **Rating**: Buyer reviews product quality (1-5 stars)
6. **Analytics**: All parties view transparent impact metrics

## Error Codes

- `u100` - Owner-only operation
- `u101` - Product/record not found
- `u102` - Unauthorized action
- `u103` - Insufficient payment
- `u104` - Product already sold out
- `u105` - Product not verified
- `u106` - Invalid amount (price/quantity)
- `u107` - Invalid rating (must be 1-5)

## Security Features

- **Verification Gatekeeper**: Prevents unverified products from being sold
- **Ownership Validation**: Only sellers can modify their listings
- **Payment Verification**: Ensures sufficient funds before purchase
- **Inventory Control**: Prevents overselling through quantity tracking
- **One Rating Per Purchase**: Buyers can only rate products they've bought
- **Immutable Records**: All transactions permanently recorded on-chain

## Platform Statistics

Track global impact:
- Total CO2 offset across all purchases
- Number of products listed
- Current platform fee percentage

## Repository Structure

```
green-commerce/
├── contracts/
│   └── carbon-credits.clar
├── tests/
│   └── carbon-credits_test.ts
└── README.md
```

## Competition Submission Highlights

This contract demonstrates:

1. **Social Impact** - Addresses real environmental concerns
2. **Trust System** - Multi-party verification mechanism
3. **Complex State** - Tracks products, purchases, impacts, and ratings
4. **Economic Model** - Sustainable marketplace with fee structure
5. **User Analytics** - Comprehensive tracking and reporting
6. **Access Control** - Role-based permissions (owner, verifier, seller, buyer)
7. **Production Ready** - Full error handling and validation
8. **Scalability** - Efficient data structures for many users

## Environmental Impact

By using blockchain for verification and tracking:
- **Transparency**: Immutable proof of carbon offsets
- **Accountability**: Verifiable eco-friendly claims
- **Motivation**: Gamification of sustainable shopping
- **Visibility**: Clear metrics on environmental contribution

This creates a trusted marketplace where conscious consumers can support sustainable businesses while tracking their positive environmental impact.

## Future Enhancements

Potential additions:
- Carbon credit NFTs for major milestones
- Seller certification tiers
- Product recommendations based on impact
- Community voting on verifiers
- Bulk purchase discounts
- Subscription models for recurring eco-products
- Integration with physical carbon offset projects