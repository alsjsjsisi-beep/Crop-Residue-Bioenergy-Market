# Crop Residue Bioenergy Market

## Overview

The Crop Residue Bioenergy Market is a blockchain-based marketplace platform that enables transparent trading of baled agricultural residues with verifiable sustainability attestations. This system tokenizes crop residue lots, certifies their environmental impact, and manages secure delivery transactions through smart contracts on the Stacks blockchain.

## Problem Statement

Agricultural residue markets lack transparency, traceability, and standardized sustainability metrics. Buyers and sellers struggle with:
- Verifying the quality and composition of baled residues
- Ensuring sustainable removal rates that protect soil health
- Managing trust and payment security in delivery transactions
- Tracking environmental impact and certification compliance

## Solution

This platform leverages blockchain technology to create a trustless marketplace where:
- Each residue lot is tokenized as an NFT with immutable quality data
- Sustainability metrics are cryptographically attested and verifiable
- Payments are held in escrow and released based on delivery confirmation
- All transactions are transparent and auditable

## System Architecture

### Core Components

1. **Residue Lot NFT Contract** (`residue-lot-nft.clar`)
   - Tokenizes baled residue lots as unique NFTs
   - Stores moisture content, bale composition, and weight data
   - Enables ownership transfer and marketplace listing
   - Tracks lot provenance and history

2. **Sustainability Attestations Contract** (`sustainability-attestations.clar`)
   - Certifies environmental compliance of residue removal
   - Records soil impact assessments and removal rate thresholds
   - Issues verifiable sustainability certificates
   - Maintains certification authority registry

3. **Delivery Escrow Contract** (`delivery-escrow.clar`)
   - Manages secure payment escrow for transactions
   - Integrates weighbridge data for delivery verification
   - Handles dispute resolution workflows
   - Releases payments upon confirmed delivery

## Features

### For Sellers
- Mint NFTs representing baled residue lots
- Attach detailed quality and composition data
- List lots for sale with pricing
- Receive secure payments through escrow
- Build reputation through verified deliveries

### For Buyers
- Browse certified sustainable residue lots
- Verify quality metrics and sustainability attestations
- Initiate purchases with escrow protection
- Confirm deliveries with weighbridge integration
- Dispute resolution mechanism

### For Certifiers
- Issue sustainability attestations
- Verify soil impact and removal rates
- Maintain certification standards
- Track compliance across lots

## Technical Details

### Technology Stack
- **Blockchain**: Stacks (Bitcoin L2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Token Standard**: SIP-009 (NFT)

### Data Models

**Residue Lot NFT**
- Lot ID (unique identifier)
- Moisture percentage
- Bale composition (type, count, avg weight)
- Total weight
- Owner address
- Listing price (optional)
- Sustainability certificate ID

**Sustainability Attestation**
- Certificate ID
- Lot ID reference
- Removal rate percentage
- Soil organic matter impact
- Certifier address
- Issuance timestamp
- Expiration date

**Delivery Escrow**
- Transaction ID
- Buyer address
- Seller address
- Lot ID
- Escrow amount
- Weighbridge data hash
- Delivery status
- Dispute status

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/alsjsjsisi-beep/Crop-Residue-Bioenergy-Market.git

# Navigate to project directory
cd Crop-Residue-Bioenergy-Market

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test
```

### Development Workflow

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Open Clarinet console
clarinet console

# Deploy to devnet
clarinet integrate
```

## Smart Contract Functions

### Residue Lot NFT

**Public Functions**
- `mint-lot` - Create a new residue lot NFT
- `transfer-lot` - Transfer lot ownership
- `list-for-sale` - List lot on marketplace
- `unlist-lot` - Remove lot from marketplace
- `update-lot-data` - Update moisture/composition data

**Read-Only Functions**
- `get-lot-data` - Retrieve lot information
- `get-owner` - Get current owner
- `get-listing-price` - Get sale price
- `get-total-lots` - Get total minted lots

### Sustainability Attestations

**Public Functions**
- `issue-attestation` - Create sustainability certificate
- `revoke-attestation` - Invalidate certificate
- `register-certifier` - Add authorized certifier
- `remove-certifier` - Remove certifier authorization

**Read-Only Functions**
- `get-attestation` - Retrieve certificate data
- `is-valid-attestation` - Check certificate validity
- `is-certifier` - Check certifier status
- `get-lot-attestations` - Get all certificates for a lot

### Delivery Escrow

**Public Functions**
- `create-escrow` - Initialize escrow transaction
- `confirm-delivery` - Buyer confirms receipt
- `submit-weighbridge-data` - Record delivery weight
- `release-payment` - Complete transaction
- `initiate-dispute` - Open dispute case
- `resolve-dispute` - Admin dispute resolution

**Read-Only Functions**
- `get-escrow-details` - Retrieve transaction info
- `get-escrow-status` - Check transaction status
- `get-weighbridge-data` - Get delivery verification

## Use Cases

### Agricultural Residue Trading
Farmers and biomass processors can trade corn stover, wheat straw, and other residues with full transparency and quality assurance.

### Bioenergy Supply Chain
Biofuel producers can source sustainably-certified feedstock with verified environmental compliance.

### Carbon Credit Programs
Link residue removal practices to carbon sequestration initiatives with blockchain-verified data.

### Research and Compliance
Regulatory bodies and researchers can access immutable records of sustainable biomass harvesting practices.

## Security Considerations

- All contract functions include proper authorization checks
- Escrow funds are locked until delivery confirmation
- Only authorized certifiers can issue attestations
- Dispute resolution requires admin privileges
- NFT transfers validate ownership

## Roadmap

- **Phase 1**: Core smart contract deployment
- **Phase 2**: Web interface development
- **Phase 3**: Weighbridge IoT integration
- **Phase 4**: Mobile app for field operations
- **Phase 5**: Multi-chain expansion

## Contributing

Contributions are welcome! Please submit pull requests with:
- Clear description of changes
- Updated tests
- Documentation updates

## License

MIT License

## Contact

For questions or support, please open an issue on GitHub.

---

**Building sustainable biomass markets on the blockchain**
