# ✈️ Flight Delay Insurance Smart Contract

> **Automated flight delay insurance powered by blockchain technology** 🚀

A decentralized insurance platform that automatically compensates passengers for flight delays using smart contracts on the Stacks blockchain.

## 🌟 Features

- **🛡️ Automatic Protection**: Create insurance policies for your flights
- **⚡ Instant Claims**: Smart contract automatically processes payouts based on flight data
- **🔒 Trustless**: No need to trust insurance companies - everything is handled by code
- **💰 Fair Pricing**: Premium is only 10% of coverage amount
- **📊 Real-time Status**: Oracle integration for live flight status updates
- **🔄 Flexible Cancellation**: Cancel policies before departure with 50% refund

## 💡 How It Works

1. **📝 Create Policy**: Purchase insurance for your flight
2. **🛫 Flight Monitoring**: Oracle tracks your flight status automatically  
3. **⏰ Delay Detection**: Smart contract detects delays from flight data
4. **💸 Automatic Payout**: Compensation sent instantly to your wallet

## 🎯 Payout Structure

| Delay Duration | Payout |
|----------------|--------|
| 60-119 minutes | 50% of coverage amount |
| 120+ minutes   | 100% of coverage amount |
| < 60 minutes   | No payout |

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) v16+
- Stacks wallet for testing

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/flight-delay-insurance
cd flight-delay-insurance

# Install dependencies
npm install

# Run tests
clarinet test
```

### 🧪 Testing

```bash
# Run all tests
clarinet test

# Run specific test
clarinet test tests/flight-delay-insurance.test.ts

# Check contract syntax
clarinet check
```

## 📋 Contract Interface

### Public Functions

#### `create-policy`
Create a new flight insurance policy
```clarity
(create-policy flight-number departure-date coverage-amount)
```
- **flight-number**: Flight identifier (e.g., "AA1234")
- **departure-date**: Block height of departure
- **coverage-amount**: Maximum payout in microSTX

#### `process-claim`  
Process insurance claim for a policy
```clarity
(process-claim policy-id)
```

#### `cancel-policy`
Cancel active policy before departure
```clarity
(cancel-policy policy-id)
```

#### `update-flight-status` (Oracle Only)
Update flight status information
```clarity
(update-flight-status flight-number departure-date delay-minutes status)
```

### Read-Only Functions

- `get-policy(policy-id)` - Get policy details
- `get-flight-status(flight-number departure-date)` - Get flight status
- `get-policy-claim(policy-id)` - Get claim information
- `get-contract-stats()` - Get contract statistics
- `get-oracle-address()` - Get current oracle address

## 🔧 Usage Examples

### Creating a Policy

```clarity
;; Create policy for flight AA1234 departing at block 1000
;; Coverage: 1 STX, Premium: 0.1 STX
(contract-call? .flight-delay-insurance create-policy "AA1234" u1000 u1000000)
```

### Processing a Claim

```clarity
;; Process claim for policy #1
(contract-call? .flight-delay-insurance process-claim u1)
```

### Checking Policy Status

```clarity
;; Get policy details
(contract-call? .flight-delay-insurance get-policy u1)
```

## 🏗️ Architecture

### Data Structures

**Policies Map**
- Policy holder information
- Flight details and coverage
- Status and timestamps

**Flight Status Map**
- Real-time flight information
- Delay tracking
- Status updates from oracle

**Claims Map**
- Processed claims tracking
- Payout amounts and timestamps

### Security Features

- ✅ Owner-only functions for admin operations
- ✅ Oracle authorization for flight data updates  
- ✅ Policy expiration handling
- ✅ Double-claim prevention
- ✅ Input validation and error handling

## 📊 Contract Statistics

Track important metrics:
- Total premiums collected
- Total payouts processed
- Number of active policies

## 🌐 Oracle Integration

The contract relies on trusted oracles to provide flight status data:

- Flight delay information
- Departure confirmations
- Real-time status updates

Only authorized oracle addresses can update flight status to ensure data integrity.

## ⚠️ Important Notes

- Policies expire 1440 blocks (~10 days) after creation
- Premium is automatically calculated as 10% of coverage amount
- Oracle must update flight status for claims to be processed
- Cancelled policies receive 50% premium refund



## 📄 License

MIT License - see [LICENSE](LICENSE) file for details

## 🛠️ Development

### Local Development

```bash
# Start Clarinet console
clarinet console

# Deploy contract locally
::deploy_contract contracts/flight-delay-insurance.clar

# Interact with contract
(contract-call? .flight-delay-insurance get-contract-stats)
```

### Testing Oracle Integration

```clarity
;; Set oracle address (owner only)
(contract-call? .flight-delay-insurance set-oracle-address 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Update flight status (oracle only)
(contract-call? .flight-delay-insurance update-flight-status "AA1234" u1000 u180 "delayed")

;; Check flight status
(contract-call? .flight-delay-insurance get-flight-status "AA1234" u1000)
```

---

**Built with ❤️ for the Stacks ecosystem** 🔗

# Flight Delay Insurance

