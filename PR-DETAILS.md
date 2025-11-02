## Overview

This PR introduces the core smart contract infrastructure for the Crop Residue Bioenergy Market platform. The implementation enables blockchain-based trading of agricultural residues with verifiable sustainability certifications and secure payment escrow.

## Changes

### Smart Contracts Implemented

**1. Residue Lot NFT Contract** (`residue-lot-nft.clar`)
- Tokenizes baled agricultural residues as unique NFTs (240 lines)
- Stores comprehensive quality metrics including moisture percentage, bale composition, and weight data
- Implements marketplace functionality with listing/unlisting capabilities
- Enables secure ownership transfers with validation checks
- Provides lot data updates and attestation attachment

**2. Sustainability Attestations Contract** (`sustainability-attestations.clar`)
- Certifies environmental compliance of residue removal practices (248 lines)
- Manages authorized certifier registry with registration/removal functions
- Issues verifiable sustainability certificates with configurable validity periods
- Tracks removal rates, soil organic matter, and carbon sequestration metrics
- Implements revocation and validity extension mechanisms
- Enforces threshold compliance for sustainable harvesting

**3. Delivery Escrow Contract** (`delivery-escrow.clar`)
- Manages secure payment escrow for marketplace transactions (325 lines)
- Integrates weighbridge data verification for delivery confirmation
- Implements multi-stage transaction workflow (pending → in-transit → delivered → confirmed)
- Provides dispute resolution mechanism with admin arbitration
- Calculates and collects platform fees automatically
- Supports cancellation for pending transactions

## Technical Details

### Contract Features

**NFT Management**
- SIP-009 compliant token standard
- Quality data immutably stored on-chain
- Marketplace listing with price discovery
- Transfer restrictions during active listings

**Certification System**
- Authorized certifier management
- Configurable sustainability thresholds (30-70% removal rate)
- Minimum soil organic matter requirements (20%)
- Time-based certificate expiration
- Revocation capability for invalid certifications

**Escrow Mechanism**
- STX-based payment holding
- Multi-party transaction states
- Cryptographic weighbridge data hashing
- Proportional dispute resolution
- Platform fee collection (2% default, max 10%)

### Security Considerations

- All functions include proper authorization checks
- Owner validation for sensitive operations
- Status-based state machine prevents invalid transitions
- Funds locked in contract escrow until release conditions met
- No cross-contract calls to minimize attack surface

### Data Structures

**Lot NFT Data Model**
```clarity
{
  owner: principal,
  moisture-percentage: uint,
  bale-type: string-ascii,
  bale-count: uint,
  avg-bale-weight: uint,
  total-weight: uint,
  attestation-id: optional uint,
  created-at: uint
}
```

**Attestation Data Model**
```clarity
{
  lot-id: uint,
  certifier: principal,
  removal-rate: uint,
  soil-organic-matter: uint,
  carbon-sequestration: uint,
  issued-at: uint,
  expires-at: uint,
  revoked: bool,
  notes: string-ascii
}
```

**Escrow Data Model**
```clarity
{
  lot-id: uint,
  buyer: principal,
  seller: principal,
  amount: uint,
  status: uint,
  created-at: uint,
  delivered-at: optional uint,
  confirmed-at: optional uint,
  weighbridge-hash: optional buff,
  actual-weight: optional uint,
  dispute-reason: optional string-ascii,
  dispute-resolver: optional principal
}
```

## Testing

All contracts pass Clarinet syntax validation:
```
✔ 3 contracts checked
! 8 warnings detected (unchecked data - expected for user inputs)
```

## Use Cases Enabled

1. **Farmers/Sellers**: Mint NFTs for baled residues, list for sale, receive secure payments
2. **Buyers**: Browse certified lots, purchase with escrow protection, confirm deliveries
3. **Certifiers**: Issue sustainability attestations, maintain compliance standards
4. **Platform**: Collect fees, resolve disputes, ensure transaction integrity

## Next Steps

- Implement TypeScript unit tests for all contract functions
- Deploy to Stacks testnet for integration testing
- Develop web interface for marketplace interactions
- Integrate IoT weighbridge data feeds
- Add analytics dashboard for sustainability metrics

## Contract Line Counts

- `residue-lot-nft.clar`: 240 lines
- `sustainability-attestations.clar`: 248 lines
- `delivery-escrow.clar`: 325 lines

**Total**: 813 lines of production Clarity code

## Notes

- No external dependencies or cross-contract calls
- Simple, clean implementation focusing on core functionality
- All contracts follow Clarity best practices
- Ready for testnet deployment and testing
