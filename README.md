
## Core Features

### 1. Donor Registration & Management
- Register as a blood donor with personal details and blood type
- Track donation history and eligibility status
- Maintain donor reputation scores based on donation frequency

### 2. Tokenized Donation Incentives
- Earn BloodX tokens (BLX) for each successful donation
- Token rewards based on blood type rarity and donation frequency
- Redeemable tokens for benefits or transferable to others

### 3. Blood Bank Management
- Register verified blood banks with location and capacity
- Track blood inventory by type
- Manage donation requests and distributions

### 4. Donation Tracking
- Record every donation with timestamp, location, and amount
- Immutable donation history on blockchain
- Verification system for authentic donations

### 5. Redemption System
- Redeem tokens for rewards, discounts, or priority access
- Transfer tokens to family members or those in need
- Burn tokens to support emergency blood drives

## Benefits

### For Donors
- Transparent reward system
- Recognition for life-saving contributions
- Portable donation history
- Financial incentives

### For Blood Banks
- Increased donor engagement
- Better inventory management
- Reduced operational costs
- Fraud prevention

### For Recipients
- Transparent blood supply chain
- Quality assurance through blockchain verification
- Faster access to required blood types

## Technical Architecture

### Smart Contract: blood-bank.clar
The main contract handles:
- Donor registration and profile management
- Blood bank registration and verification
- Donation recording and token minting
- Token redemption and transfers
- Blood inventory tracking
- Donation eligibility verification

### Data Structures
- **Donors**: Principal address, name, blood type, donation count, tokens earned, last donation date
- **Blood Banks**: Principal address, name, location, verified status, total collections
- **Donations**: Unique ID, donor, blood bank, blood type, amount, date, tokens awarded
- **Inventory**: Blood bank address, blood type, available units

## Usage

### Setup
```bash
# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Donor Flow
1. Register as donor with blood type
2. Visit verified blood bank
3. Complete donation
4. Receive BLX tokens
5. Redeem tokens or transfer as needed

### Blood Bank Flow
1. Register as blood bank
2. Get verified by contract owner
3. Record donations from registered donors
4. Manage blood inventory
5. Fulfill blood requests

## Token Economics

- **Standard Donation**: 100 BLX tokens
- **Rare Blood Type Bonus**: +50 BLX (O-, AB-)
- **Frequent Donor Bonus**: +25 BLX (every 5th donation)
- **Redemption Rate**: Configurable by contract owner

## Security Features

- Only verified blood banks can record donations
- Minimum 56-day waiting period between donations
- Principal-based authentication
- Owner-only administrative functions
- Immutable donation records

## Project Structure

```
bloodx/
├── contracts/
│   └── blood-bank.clar
├── tests/
├── settings/
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

Built with:
- Clarity smart contract language
- Clarinet development environment
- Stacks blockchain

## Future Enhancements

- Multi-signature verification for large transactions
- Integration with real-world blood bank APIs
- Mobile app for donor engagement
- DAO governance for token economics
- Cross-chain compatibility

## License

MIT License

## Contributing

Contributions welcome! Please ensure all contracts pass `clarinet check` before submitting.

## Contact

For questions or support, please open an issue in the repository.
