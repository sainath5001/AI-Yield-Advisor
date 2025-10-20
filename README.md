# AI Yield Strategy Advisor

A comprehensive Solidity smart contract system built with Foundry for managing AI-driven yield strategies in DeFi protocols.

## 🚀 Features

- **ERC20 Token Deposits**: Users can deposit any ERC20 token (USDC, DAI, etc.)
- **Flexible Withdrawals**: Users can withdraw their deposited tokens at any time
- **AI Strategy Management**: Owner can update yield strategies and APY rates
- **Multi-Token Support**: Support for multiple ERC20 tokens simultaneously
- **Security Features**: Reentrancy protection, access control, and emergency functions
- **Event Logging**: Comprehensive event emission for all major operations

## 📋 Contract Functions

### Core Functions
- `deposit(address token, uint256 amount)` - Deposit ERC20 tokens
- `withdraw(address token, uint256 amount)` - Withdraw deposited tokens
- `updateStrategy(string newStrategy, uint256 newAPY)` - Update strategy (owner only)
- `getUserBalance(address user, address token)` - Get user's token balance
- `getTotalDeposits(address token)` - Get total deposits for a token
- `getCurrentStrategy()` - Get current strategy info

### Events
- `Deposit(address user, address token, uint256 amount)`
- `Withdraw(address user, address token, uint256 amount)`
- `StrategyUpdated(string newStrategy, uint256 newAPY)`

## 🛠️ Installation & Setup

### Prerequisites
- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Git

### Installation
```bash
# Clone the repository
git clone <your-repo-url>
cd AI-Yield-Advisor

# Install dependencies
forge install

# Build the project
forge build
```

## 🧪 Testing

Run the comprehensive test suite:

```bash
# Run all tests
forge test

# Run tests with gas reporting
forge test --gas-report

# Run specific test
forge test --match-test testDeposit

# Run tests with verbose output
forge test -vvv
```

### Test Coverage
The test suite includes:
- ✅ Constructor and initialization tests
- ✅ Deposit functionality and edge cases
- ✅ Withdraw functionality and edge cases
- ✅ Strategy update functionality
- ✅ Access control tests
- ✅ Reentrancy protection tests
- ✅ Event emission tests
- ✅ Emergency functions
- ✅ Full workflow integration tests

## 🚀 Deployment

### Local Deployment
```bash
# Start local Anvil node
anvil

# Deploy to local network (in another terminal)
forge script script/DeployYieldAdvisor.s.sol --rpc-url http://localhost:8545 --broadcast
```

### Testnet Deployment
```bash
# Set your private key
export PRIVATE_KEY=your_private_key_here

# Deploy to Sepolia testnet
forge script script/DeployYieldAdvisor.s.sol --rpc-url https://sepolia.infura.io/v3/YOUR_INFURA_KEY --broadcast --verify
```

### Mainnet Deployment
```bash
# Deploy to Ethereum mainnet
forge script script/DeployYieldAdvisor.s.sol --rpc-url https://mainnet.infura.io/v3/YOUR_INFURA_KEY --broadcast --verify
```

## 📖 Usage Examples

### Example Flow

1. **User deposits USDC**:
```solidity
// User approves the contract to spend USDC
usdc.approve(address(yieldAdvisor), 1000 * 10**6);

// User deposits 1000 USDC
yieldAdvisor.deposit(address(usdc), 1000 * 10**6);
```

2. **Owner updates strategy**:
```solidity
// Only owner can call this
yieldAdvisor.updateStrategy("Advanced AI Yield Farming", 1000); // 10% APY
```

3. **User withdraws tokens**:
```solidity
// User withdraws 500 USDC
yieldAdvisor.withdraw(address(usdc), 500 * 10**6);
```

### Integration Example
```solidity
// Check user balance
uint256 balance = yieldAdvisor.getUserBalance(userAddress, address(usdc));

// Check total deposits
uint256 totalDeposits = yieldAdvisor.getTotalDeposits(address(usdc));

// Get current strategy
(string memory strategy, uint256 apy) = yieldAdvisor.getCurrentStrategy();
```

## 🔒 Security Features

- **Reentrancy Protection**: All external functions use `nonReentrant` modifier
- **Access Control**: Strategy updates restricted to contract owner
- **Input Validation**: Comprehensive checks for addresses and amounts
- **Emergency Functions**: Owner can withdraw tokens in emergency situations
- **Safe Transfers**: Uses OpenZeppelin's battle-tested ERC20 implementation

## 📊 Gas Optimization

The contract is optimized for gas efficiency:
- Uses `uint256` for calculations
- Minimal storage operations
- Efficient event emission
- Optimized Solidity version (0.8.20)

## 🏗️ Architecture

```
YieldAdvisor.sol
├── Ownable (OpenZeppelin) - Access control
├── ReentrancyGuard (OpenZeppelin) - Reentrancy protection
├── IERC20 (OpenZeppelin) - Token interface
└── Core functionality
    ├── Deposit/Withdraw logic
    ├── Strategy management
    ├── Balance tracking
    └── Event emission
```

## 🔧 Configuration

### Foundry Configuration (`foundry.toml`)
- Solidity version: 0.8.20
- Optimizer enabled with 200 runs
- Gas reporting enabled
- Comprehensive test configuration

### Dependencies
- OpenZeppelin Contracts: Latest version
- Forge Standard Library: Latest version

## 📝 License

MIT License - see LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run the test suite
6. Submit a pull request

## 📞 Support

For questions or support, please open an issue in the repository.

## 🎯 Roadmap

- [ ] Multi-signature wallet integration
- [ ] Automated yield harvesting
- [ ] Cross-chain bridge support
- [ ] Advanced analytics dashboard
- [ ] Governance token integration

---

**Built with ❤️ using Foundry and Solidity**