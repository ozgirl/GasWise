# GasWise ⚡

**Smart Gas Optimization for the Stacks Blockchain**

GasWise is a decentralized gas price oracle and optimization tool that helps users and developers minimize transaction costs on the Stacks blockchain. By aggregating real-time network data and providing intelligent fee recommendations, GasWise ensures your transactions are both cost-effective and timely.

## 🌟 Features

- **Real-Time Gas Price Oracle**: Get current gas prices across three priority levels (low, medium, high)
- **Congestion Monitoring**: Track network congestion to make informed decisions about transaction timing
- **User Preferences**: Set maximum gas prices and auto-optimization preferences
- **Transaction Queue Management**: Queue transactions with optimal fee suggestions
- **Decentralized Oracle Network**: Multiple oracles submit reports for accurate pricing data
- **Cost Estimation**: Calculate transaction costs before submitting

## 🏗️ Architecture

GasWise operates as a Clarity smart contract on the Stacks blockchain with the following components:

### Core Components

1. **Gas Price Oracle**: Stores and retrieves gas prices at different priority levels
2. **Oracle Network**: Registered oracles submit regular gas price reports
3. **User Preferences**: Customizable settings for individual users
4. **Transaction Queue**: Manages queued transactions with fee optimization

### Priority Levels

- **Low Priority**: Best for non-urgent transactions (~1x base fee)
- **Medium Priority**: Standard transactions (~2x base fee)
- **High Priority**: Urgent transactions (~3x base fee)

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for testing

### Installation

```bash
# Clone the repository
git clone https://github.com/ozgirl/gaswise.git
cd gaswise

# Install dependencies
clarinet install

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## 📖 Usage

### For Users

#### Get Current Gas Prices

```clarity
(contract-call? .gaswise get-current-gas-prices)
```

#### Get Optimal Fee for Priority Level

```clarity
(contract-call? .gaswise get-optimal-fee "medium")
```

#### Set User Preferences

```clarity
(contract-call? .gaswise set-user-preferences 
  u5000000  ;; max gas price
  true      ;; auto-optimize
  "medium"  ;; preferred priority
)
```

#### Queue a Transaction

```clarity
(contract-call? .gaswise queue-transaction 
  0x1234...  ;; transaction ID
  "low"      ;; priority level
)
```

### For Oracles

#### Register as an Oracle

```clarity
(contract-call? .gaswise register-oracle)
```

#### Submit Gas Report

```clarity
(contract-call? .gaswise submit-gas-report
  u1000   ;; low priority fee
  u2000   ;; medium priority fee
  u3000   ;; high priority fee
  u65     ;; congestion level (0-100)
)
```

### For Contract Owner

#### Update Base Fee

```clarity
(contract-call? .gaswise update-base-fee u1200)
```

## 🔧 API Reference

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-current-gas-prices` | None | Gas price object | Returns current gas prices for all priority levels |
| `get-optimal-fee` | priority: string | uint | Returns optimal fee for specified priority |
| `get-user-preferences` | user: principal | Preferences object | Returns user's saved preferences |
| `estimate-transaction-cost` | priority: string, complexity: uint | uint | Estimates total transaction cost |
| `get-congestion-level` | None | uint | Returns current network congestion (0-100) |
| `is-oracle` | address: principal | bool | Checks if address is registered oracle |

### Public Functions

| Function | Parameters | Access | Description |
|----------|------------|--------|-------------|
| `register-oracle` | None | Anyone | Register as a gas price oracle |
| `submit-gas-report` | low, medium, high, congestion | Oracles | Submit gas price data |
| `set-user-preferences` | max-gas, auto-opt, priority | Users | Save user preferences |
| `queue-transaction` | tx-id, priority | Users | Queue transaction with fee suggestion |
| `mark-transaction-executed` | tx-id | Users | Mark queued transaction as executed |
| `update-base-fee` | new-fee | Owner | Update base fee parameter |
| `deactivate-oracle` | oracle | Owner | Deactivate an oracle |

## 🧪 Testing

Run the test suite:

```bash
clarinet test
```

Run integration tests:

```bash
clarinet integrate
```

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request
