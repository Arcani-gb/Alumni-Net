# AlumniNet Smart Contract

## Overview

AlumniNet is a decentralized credit delegation system built on the Stacks blockchain using Clarity smart contracts. It enables university alumni networks to support recent graduates through a reputation-based credit system, milestone tracking, endorsements, and community funding pools.

## Purpose

The contract facilitates:
- Alumni supporting recent graduates with delegated credits
- Tracking and rewarding graduate achievements through milestones
- Building reputation scores through positive network interactions
- Community-driven funding through credit pools
- Peer endorsements and verification systems

## Features

### 1. User Registration
- **Alumni Registration**: Alumni can register with an initial credit balance
- **Graduate Registration**: Recent graduates register with their graduation year
- Both user types start with a base reputation score of 50

### 2. Credit Delegation
- Alumni can delegate credits directly to graduates
- Each delegation increases both parties' reputation scores
- All delegations are tracked on-chain with timestamps
- Total network credit delegation is monitored

### 3. Milestone System
- Graduates create milestones (goals/achievements) with reward amounts
- Alumni verify completed milestones and reward credits
- Milestone completion significantly boosts graduate reputation
- Tracks milestone history and verification details

### 4. Endorsement System
- Network members can endorse each other with ratings (1-5 stars)
- Endorsements include text comments for context
- Ratings directly impact reputation scores
- Prevents duplicate endorsements between the same parties

### 5. Community Credit Pools
- Create collective funding pools for specific purposes
- Alumni contribute credits to shared pools
- Pool creators distribute funds to deserving graduates
- Tracks all contributions and distributions
- Pools can be activated or deactivated

### 6. Reputation System
- Dynamic reputation scores for all network members
- Scores increase through positive actions:
  - Delegating credits: +1 reputation
  - Receiving credits: +2 reputation
  - Verifying milestones: +3 reputation
  - Completing milestones: +5 reputation
  - Pool contributions: +2 reputation
  - Endorsements: +1 to +5 based on rating

### 7. Verification System
- Contract owner can verify alumni and graduates
- University verification list for institutional trust
- Verified status visible in member profiles

## Contract Functions

### Read-Only Functions

```clarity
(get-alumni-info (alumni-address principal))
```
Returns complete alumni profile information.

```clarity
(get-graduate-info (graduate-address principal))
```
Returns complete graduate profile information.

```clarity
(get-delegation (alumni-address principal) (graduate-address principal))
```
Returns delegation details between specific alumni and graduate.

```clarity
(get-milestone (milestone-id uint))
```
Returns milestone details by ID.

```clarity
(get-endorsement (endorser principal) (endorsed principal))
```
Returns endorsement details between two members.

```clarity
(get-pool (pool-id uint))
```
Returns credit pool information.

```clarity
(get-pool-contribution (pool-id uint) (contributor principal))
```
Returns contribution amount for a specific contributor to a pool.

```clarity
(get-total-alumni)
```
Returns total number of registered alumni.

```clarity
(get-total-graduates)
```
Returns total number of registered graduates.

```clarity
(get-total-credit-delegated)
```
Returns cumulative credits delegated across the network.

```clarity
(is-university-verified (university (string-ascii 100)))
```
Checks if a university is verified.

### Public Functions

#### Registration

```clarity
(register-alumni (initial-credit uint))
```
Register as an alumni member with initial credit balance.

```clarity
(register-graduate (graduation-year uint))
```
Register as a graduate with graduation year.

#### Credit Management

```clarity
(delegate-credit (graduate-address principal) (amount uint))
```
Alumni delegates credits to a specific graduate.

```clarity
(add-credit (amount uint))
```
Alumni adds more credits to their balance.

#### Milestones

```clarity
(create-milestone (title (string-ascii 100)) (description (string-ascii 500)) (credit-reward uint))
```
Graduate creates a new milestone with reward amount.

```clarity
(verify-milestone (milestone-id uint))
```
Alumni verifies and rewards a completed milestone.

#### Endorsements

```clarity
(endorse-member (endorsed principal) (rating uint) (comment (string-ascii 200)))
```
Endorse another network member with rating and comment.

#### Credit Pools

```clarity
(create-credit-pool (name (string-ascii 100)) (description (string-ascii 500)) (target-amount uint))
```
Create a new community credit pool.

```clarity
(contribute-to-pool (pool-id uint) (amount uint))
```
Contribute credits to an existing pool.

```clarity
(distribute-pool-credits (pool-id uint) (graduate-address principal) (amount uint))
```
Pool creator distributes credits to a graduate.

#### Administration

```clarity
(verify-member (member-address principal) (is-alumni-member bool))
```
Contract owner verifies a member (alumni or graduate).

```clarity
(add-verified-university (university (string-ascii 100)))
```
Contract owner adds a university to the verified list.

## Error Codes

- `u100`: Owner-only function
- `u101`: Not registered as alumni
- `u102`: Not registered as graduate
- `u103`: Insufficient credit balance
- `u104`: Already registered
- `u105`: Invalid amount (must be greater than 0)
- `u106`: Not verified
- `u107`: Already verified
- `u108`: Milestone not found
- `u109`: Already endorsed
- `u110`: Invalid rating (must be 1-5)
- `u111`: Pool not found or inactive

## Data Structures

### Alumni Profile
- Credit balance
- Total credits delegated
- Registration timestamp
- Verification status
- Reputation score
- Endorsement count

### Graduate Profile
- Total credits received
- Registration timestamp
- Graduation year
- Verification status
- Reputation score
- Milestone count

### Delegation Record
- Amount delegated
- Timestamp
- Active status

### Milestone
- Graduate address
- Title and description
- Credit reward amount
- Completion status
- Verifier address
- Creation timestamp

### Endorsement
- Rating (1-5)
- Comment text
- Timestamp

### Credit Pool
- Name and description
- Total credits accumulated
- Target amount
- Creator address
- Active status
- Beneficiary count

## Usage Example

### For Alumni

1. Register with initial credits:
```clarity
(contract-call? .alumni-net register-alumni u1000)
```

2. Delegate credits to a graduate:
```clarity
(contract-call? .alumni-net delegate-credit 'ST1GRADUATE... u100)
```

3. Verify a graduate's milestone:
```clarity
(contract-call? .alumni-net verify-milestone u0)
```

4. Create and contribute to a community pool:
```clarity
(contract-call? .alumni-net create-credit-pool "Scholarship Fund" "Support students in STEM" u5000)
(contract-call? .alumni-net contribute-to-pool u0 u200)
```

### For Graduates

1. Register with graduation year:
```clarity
(contract-call? .alumni-net register-graduate u2024)
```

2. Create a milestone:
```clarity
(contract-call? .alumni-net create-milestone "First Job" "Secured first employment in tech industry" u50)
```

3. Endorse an alumni member:
```clarity
(contract-call? .alumni-net endorse-member 'ST1ALUMNI... u5 "Excellent mentor and supporter")
```

## Security Considerations

- All credit transfers require sufficient balance
- Users cannot register twice
- Only pool creators can distribute pool funds
- Only contract owner can verify members and universities
- Endorsements are immutable once created
- Milestone rewards are only paid once upon verification

## Deployment

1. Ensure Clarinet is installed
2. Place contract in `contracts/` directory
3. Run syntax check:
```bash
clarinet check
```
4. Test the contract:
```bash
clarinet test
```
5. Deploy to testnet or mainnet using Clarinet or Stacks CLI

## Future Enhancements

Potential improvements for future versions:
- Time-locked credit vesting schedules
- Multi-signature verification for large delegations
- Graduate success metrics and analytics
- Alumni matching system based on fields of study
- Automated milestone verification through oracles
- Cross-university network connections
- NFT badges for achievements
- Integration with educational credentials

## License

This smart contract is provided as-is for educational and commercial use.

## Support

For issues, questions, or contributions, please refer to the project repository or contact the development team.