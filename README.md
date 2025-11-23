# GrainFlow

A blockchain-based smart contract system for tokenizing grain and cereal crop batches with on-chain records to verify origin and agricultural quality.

## Overview

GrainFlow provides a transparent and immutable solution for tracking grain batches throughout the supply chain. Built on the Stacks blockchain using Clarity smart contracts, it enables farmers, distributors, and buyers to create, verify, and transfer ownership of grain batch tokens with complete traceability.

## Features

- **Batch Tokenization**: Create unique digital tokens for grain batches with comprehensive metadata
- **Quality Tracking**: Record and update quality scores (0-100 scale) for each batch
- **Origin Verification**: Store immutable records of grain origin and harvest information
- **Organic Certification**: Track organic certification status for premium grain batches
- **Ownership Transfer**: Securely transfer batch ownership with complete price history
- **Transfer History**: Maintain a complete audit trail of all batch transfers
- **Verification System**: Contract owner verification mechanism for quality assurance
- **Quantity Management**: Track grain quantity in kilograms for each batch

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3.0
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Data Structures

The contract maintains four primary data maps:

1. **grain-batches**: Core batch information including owner, grain type, origin, harvest date, quantity, quality score, and organic certification
2. **batch-verifications**: Verification records with verifier identity, date, and notes
3. **batch-transfers**: Complete transfer history with from/to addresses, dates, and prices
4. **batch-transfer-count**: Transfer count tracker for each batch

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (version 2.0 or higher)
- [Node.js](https://nodejs.org/) (version 16 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GrainFlow
```

2. Install Clarinet (if not already installed):
```bash
# macOS and Linux
brew install clarinet

# Windows
scoop install clarinet
```

3. Navigate to the contract directory:
```bash
cd GrainFlow_contract
```

4. Verify the installation:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Creating a Grain Batch

Create a new grain batch token with origin and quality information:

```clarity
(contract-call? .GrainFlow create-batch
    "Hard Red Winter Wheat"     ;; grain-type
    "Kansas, USA"               ;; origin
    u1704067200                 ;; harvest-date (block height or timestamp)
    u50000                      ;; quantity-kg (50,000 kg)
    u95                         ;; quality-score (95/100)
    true                        ;; organic-certified
)
```

**Returns**: `(ok u1)` - The new batch ID

### Transferring Batch Ownership

Transfer ownership of a grain batch to another principal:

```clarity
(contract-call? .GrainFlow transfer-batch
    u1                                          ;; batch-id
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC  ;; recipient
    u100000000                                   ;; price-ustx (100 STX)
)
```

**Returns**: `(ok true)` on success

### Verifying a Batch

Contract owner can verify batch quality:

```clarity
(contract-call? .GrainFlow verify-batch
    u1                                      ;; batch-id
    "Inspected and approved - Grade A"     ;; notes
)
```

**Returns**: `(ok true)` on success

### Updating Quality Score

Batch owner can update the quality score:

```clarity
(contract-call? .GrainFlow update-quality-score
    u1      ;; batch-id
    u92     ;; new-quality-score
)
```

**Returns**: `(ok true)` on success

### Reading Batch Information

Get complete batch information:

```clarity
(contract-call? .GrainFlow get-batch u1)
```

**Returns**: Optional batch data including all metadata

### Checking Batch Ownership

Verify if a principal owns a specific batch:

```clarity
(contract-call? .GrainFlow is-batch-owner
    u1                                          ;; batch-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; user principal
)
```

**Returns**: `(ok true)` or `(ok false)`

### Retrieving Transfer History

Get a specific transfer record:

```clarity
(contract-call? .GrainFlow get-batch-transfer
    u1      ;; batch-id
    u0      ;; transfer-index
)
```

Get total transfer count:

```clarity
(contract-call? .GrainFlow get-transfer-count u1)
```

### Checking Organic Certification

```clarity
(contract-call? .GrainFlow is-organic-certified u1)
```

**Returns**: `(ok true)` or `(ok false)`

## Contract Functions Documentation

### Public Functions

#### create-batch
Creates a new grain batch token.

**Parameters**:
- `grain-type` (string-ascii 50): Type of grain (e.g., "Wheat", "Corn", "Barley")
- `origin` (string-ascii 100): Geographic origin of the grain
- `harvest-date` (uint): Harvest date (block height or timestamp)
- `quantity-kg` (uint): Quantity in kilograms
- `quality-score` (uint): Quality score between 0-100
- `organic-certified` (bool): Organic certification status

**Returns**: `(ok uint)` - The new batch ID

**Errors**:
- `err-invalid-quality-score` (u104): Quality score exceeds 100

#### transfer-batch
Transfers ownership of a grain batch.

**Parameters**:
- `batch-id` (uint): ID of the batch to transfer
- `recipient` (principal): Address of the new owner
- `price-ustx` (uint): Transfer price in micro-STX

**Returns**: `(ok true)` on success

**Errors**:
- `err-batch-not-found` (u102): Batch does not exist
- `err-not-authorized` (u101): Caller is not the batch owner

#### verify-batch
Verifies batch quality (contract owner only).

**Parameters**:
- `batch-id` (uint): ID of the batch to verify
- `notes` (string-ascii 256): Verification notes

**Returns**: `(ok true)` on success

**Errors**:
- `err-batch-not-found` (u102): Batch does not exist
- `err-owner-only` (u100): Only contract owner can verify

#### update-quality-score
Updates the quality score of a batch (owner only).

**Parameters**:
- `batch-id` (uint): ID of the batch
- `new-quality-score` (uint): New quality score (0-100)

**Returns**: `(ok true)` on success

**Errors**:
- `err-batch-not-found` (u102): Batch does not exist
- `err-not-authorized` (u101): Caller is not the batch owner
- `err-invalid-quality-score` (u104): Quality score exceeds 100

### Read-Only Functions

#### get-batch
Retrieves complete batch information.

**Parameters**: `batch-id` (uint)

**Returns**: `(ok (optional batch-data))`

#### get-batch-verification
Retrieves batch verification information.

**Parameters**: `batch-id` (uint)

**Returns**: `(ok (optional verification-data))`

#### get-batch-transfer
Retrieves a specific transfer record.

**Parameters**:
- `batch-id` (uint)
- `transfer-index` (uint)

**Returns**: `(ok (optional transfer-data))`

#### get-transfer-count
Gets the total number of transfers for a batch.

**Parameters**: `batch-id` (uint)

**Returns**: `(ok (optional {count: uint}))`

#### is-batch-owner
Checks if a principal owns a specific batch.

**Parameters**:
- `batch-id` (uint)
- `user` (principal)

**Returns**: `(ok bool)`

#### get-current-batch-id
Gets the current batch ID nonce.

**Parameters**: None

**Returns**: `(ok uint)`

#### is-organic-certified
Checks if a batch is organic certified.

**Parameters**: `batch-id` (uint)

**Returns**: `(ok bool)`

#### get-quality-score
Retrieves the quality score for a batch.

**Parameters**: `batch-id` (uint)

**Returns**: `(ok (optional uint))`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `GrainFlow_contract/settings/Testnet.toml`

2. Check the contract for errors:
```bash
cd GrainFlow_contract
clarinet check
```

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `GrainFlow_contract/settings/Mainnet.toml`

2. Ensure thorough testing on testnet first

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Local Development

Run a local development environment:

```bash
clarinet integrate
```

This starts a local Stacks blockchain for testing.

## Security Notes

### Access Control

- **Contract Owner**: Only the contract owner (deployer) can verify batches
- **Batch Owner**: Only the current batch owner can transfer ownership or update quality scores
- **Quality Score Validation**: Quality scores are strictly validated to be between 0-100

### Best Practices

1. **Immutable Records**: Once created, core batch information (grain type, origin, harvest date) cannot be modified
2. **Transfer History**: All transfers are permanently recorded on-chain with complete provenance
3. **Quality Updates**: While quality scores can be updated by the owner, all updates are timestamped with block height
4. **Verification System**: Only authorized verifiers (contract owner) can add verification records

### Potential Risks

- **Centralized Verification**: Current implementation restricts verification to the contract owner. Consider implementing a multi-verifier system for production use.
- **No Burn Mechanism**: Batches cannot be destroyed once created. Consider adding a burn function if needed.
- **Price Information**: Transfer prices are stored but no actual STX transfer occurs. Implement payment logic if required.
- **Quality Score Trust**: Quality score updates rely on owner honesty. Implement verification requirements before score changes in production.

### Audit Recommendations

Before mainnet deployment:

1. Conduct a professional security audit
2. Implement comprehensive unit and integration tests
3. Add events/logging for all state changes
4. Consider implementing a multi-signature verification system
5. Add emergency pause functionality for critical issues
6. Implement proper payment mechanisms if financial transactions are required

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Only contract owner can perform this action |
| u101 | err-not-authorized | Caller is not authorized for this action |
| u102 | err-batch-not-found | Batch ID does not exist |
| u103 | err-batch-already-exists | Batch already exists (reserved for future use) |
| u104 | err-invalid-quality-score | Quality score must be between 0-100 |
| u105 | err-batch-already-transferred | Batch transfer error (reserved for future use) |

## Use Cases

### Agricultural Supply Chain

- Farmers tokenize grain batches at harvest
- Quality inspectors verify and certify batches
- Distributors purchase and transfer ownership
- End buyers verify origin and quality history

### Organic Certification Tracking

- Track organic certification status from farm to market
- Maintain immutable proof of organic origin
- Verify certification throughout supply chain

### Price Discovery

- Record historical transfer prices
- Analyze market trends by grain type and quality
- Establish fair market value based on quality scores

### Quality Management

- Monitor quality degradation over time
- Track quality updates through supply chain
- Identify optimal handling practices

## Development

### Project Structure

```
GrainFlow/
├── GrainFlow_contract/
│   ├── contracts/
│   │   └── GrainFlow.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml             # Development network config
│   │   ├── Testnet.toml            # Testnet config
│   │   └── Mainnet.toml            # Mainnet config
│   ├── Clarinet.toml               # Project configuration
│   ├── package.json                # Node.js dependencies
│   └── tsconfig.json               # TypeScript configuration
└── README.md                       # This file
```

### Testing

Create tests in `GrainFlow_contract/tests/` directory:

```clarity
;; Example test structure
(define-public (test-create-batch)
    (contract-call? .GrainFlow create-batch
        "Test Wheat" "Test Origin" u1000 u1000 u90 true
    )
)
```

Run tests:
```bash
clarinet test
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run `clarinet check` to verify
6. Submit a pull request

## License

Please specify your license here.

## Support

For issues, questions, or contributions, please contact the project maintainers or open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.
