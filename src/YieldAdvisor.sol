// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title YieldAdvisor
 * @dev AI Yield Strategy Advisor contract that allows users to deposit ERC20 tokens
 * and provides yield strategies with configurable APY rates.
 * @author AI Yield Advisor Team
 */
contract YieldAdvisor is Ownable, ReentrancyGuard {
    // State variables
    string public currentStrategy;
    uint256 public currentAPY; // APY in basis points (e.g., 500 = 5%)

    // Mapping to track user balances for each token
    mapping(address => mapping(address => uint256)) public userBalances;

    // Mapping to track total deposits for each token
    mapping(address => uint256) public totalDeposits;

    // Events
    event Deposit(address indexed user, address indexed token, uint256 amount);
    event Withdraw(address indexed user, address indexed token, uint256 amount);
    event StrategyUpdated(string newStrategy, uint256 newAPY);

    /**
     * @dev Constructor sets the owner and initial strategy
     * @param _initialStrategy The initial yield strategy name
     * @param _initialAPY The initial APY in basis points
     */
    constructor(string memory _initialStrategy, uint256 _initialAPY) Ownable(msg.sender) {
        currentStrategy = _initialStrategy;
        currentAPY = _initialAPY;
        emit StrategyUpdated(_initialStrategy, _initialAPY);
    }

    /**
     * @dev Allows users to deposit ERC20 tokens into the yield strategy
     * @param token The address of the ERC20 token to deposit
     * @param amount The amount of tokens to deposit
     */
    function deposit(address token, uint256 amount) external nonReentrant {
        require(token != address(0), "YieldAdvisor: Invalid token address");
        require(amount > 0, "YieldAdvisor: Amount must be greater than 0");

        IERC20 tokenContract = IERC20(token);

        // Check if user has sufficient balance
        require(tokenContract.balanceOf(msg.sender) >= amount, "YieldAdvisor: Insufficient token balance");

        // Check if contract has sufficient allowance
        require(tokenContract.allowance(msg.sender, address(this)) >= amount, "YieldAdvisor: Insufficient allowance");

        // Transfer tokens from user to contract
        require(tokenContract.transferFrom(msg.sender, address(this), amount), "YieldAdvisor: Transfer failed");

        // Update user balance and total deposits
        userBalances[msg.sender][token] += amount;
        totalDeposits[token] += amount;

        emit Deposit(msg.sender, token, amount);
    }

    /**
     * @dev Allows users to withdraw their deposited ERC20 tokens
     * @param token The address of the ERC20 token to withdraw
     * @param amount The amount of tokens to withdraw
     */
    function withdraw(address token, uint256 amount) external nonReentrant {
        require(token != address(0), "YieldAdvisor: Invalid token address");
        require(amount > 0, "YieldAdvisor: Amount must be greater than 0");
        require(userBalances[msg.sender][token] >= amount, "YieldAdvisor: Insufficient balance");

        IERC20 tokenContract = IERC20(token);

        // Check if contract has sufficient balance
        require(tokenContract.balanceOf(address(this)) >= amount, "YieldAdvisor: Contract insufficient balance");

        // Update user balance and total deposits
        userBalances[msg.sender][token] -= amount;
        totalDeposits[token] -= amount;

        // Transfer tokens from contract to user
        require(tokenContract.transfer(msg.sender, amount), "YieldAdvisor: Transfer failed");

        emit Withdraw(msg.sender, token, amount);
    }

    /**
     * @dev Updates the yield strategy and APY (only owner can call this)
     * @param newStrategy The new strategy name
     * @param newAPY The new APY in basis points
     */
    function updateStrategy(string memory newStrategy, uint256 newAPY) external onlyOwner {
        require(bytes(newStrategy).length > 0, "YieldAdvisor: Strategy name cannot be empty");
        require(newAPY <= 10000, "YieldAdvisor: APY cannot exceed 100%");

        currentStrategy = newStrategy;
        currentAPY = newAPY;

        emit StrategyUpdated(newStrategy, newAPY);
    }

    /**
     * @dev Returns the balance of a specific token for a specific user
     * @param user The address of the user
     * @param token The address of the token
     * @return The balance of the token for the user
     */
    function getUserBalance(address user, address token) external view returns (uint256) {
        return userBalances[user][token];
    }

    /**
     * @dev Returns the total deposits for a specific token
     * @param token The address of the token
     * @return The total deposits for the token
     */
    function getTotalDeposits(address token) external view returns (uint256) {
        return totalDeposits[token];
    }

    /**
     * @dev Returns the current strategy information
     * @return strategy The current strategy name
     * @return apy The current APY in basis points
     */
    function getCurrentStrategy() external view returns (string memory strategy, uint256 apy) {
        return (currentStrategy, currentAPY);
    }

    /**
     * @dev Emergency function to withdraw any ERC20 token (only owner)
     * @param token The address of the token to withdraw
     * @param amount The amount to withdraw
     */
    function emergencyWithdraw(address token, uint256 amount) external onlyOwner {
        require(token != address(0), "YieldAdvisor: Invalid token address");

        IERC20 tokenContract = IERC20(token);
        require(tokenContract.balanceOf(address(this)) >= amount, "YieldAdvisor: Insufficient balance");

        require(tokenContract.transfer(owner(), amount), "YieldAdvisor: Transfer failed");
    }
}
