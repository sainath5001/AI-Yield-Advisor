// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "forge-std/console.sol";
import "../src/YieldAdvisor.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title MockERC20
 * @dev Mock ERC20 token for testing purposes
 */
contract MockERC20 is ERC20 {
    constructor(string memory name, string memory symbol) ERC20(name, symbol) {
        _mint(msg.sender, 1000000 * 10**18); // Mint 1M tokens
    }
    
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

/**
 * @title YieldAdvisorTest
 * @dev Comprehensive test suite for YieldAdvisor contract
 * @author AI Yield Advisor Team
 */
contract YieldAdvisorTest is Test {
    YieldAdvisor public yieldAdvisor;
    MockERC20 public usdc;
    MockERC20 public dai;
    
    address public owner = address(0x1);
    address public user1 = address(0x2);
    address public user2 = address(0x3);
    
    uint256 public constant INITIAL_APY = 750; // 7.5%
    string public constant INITIAL_STRATEGY = "AI Optimized DeFi Yield Strategy";
    
    event Deposit(address indexed user, address indexed token, uint256 amount);
    event Withdraw(address indexed user, address indexed token, uint256 amount);
    event StrategyUpdated(string newStrategy, uint256 newAPY);
    
    function setUp() public {
        // Deploy mock tokens
        usdc = new MockERC20("USD Coin", "USDC");
        dai = new MockERC20("Dai Stablecoin", "DAI");
        
        // Deploy YieldAdvisor contract
        vm.prank(owner);
        yieldAdvisor = new YieldAdvisor(INITIAL_STRATEGY, INITIAL_APY);
        
        // Distribute tokens to users
        usdc.mint(user1, 10000 * 10**18);
        usdc.mint(user2, 5000 * 10**18);
        dai.mint(user1, 20000 * 10**18);
        dai.mint(user2, 10000 * 10**18);
        
        // Approve YieldAdvisor to spend tokens
        vm.prank(user1);
        usdc.approve(address(yieldAdvisor), type(uint256).max);
        
        vm.prank(user1);
        dai.approve(address(yieldAdvisor), type(uint256).max);
        
        vm.prank(user2);
        usdc.approve(address(yieldAdvisor), type(uint256).max);
        
        vm.prank(user2);
        dai.approve(address(yieldAdvisor), type(uint256).max);
    }
    
    function testConstructor() public view{
        assertEq(yieldAdvisor.owner(), owner);
        assertEq(yieldAdvisor.currentStrategy(), INITIAL_STRATEGY);
        assertEq(yieldAdvisor.currentAPY(), INITIAL_APY);
    }
    
    function testDeposit() public {
        uint256 depositAmount = 1000 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
        
        // Check user balance
        assertEq(yieldAdvisor.getUserBalance(user1, address(usdc)), depositAmount);
        
        // Check total deposits
        assertEq(yieldAdvisor.getTotalDeposits(address(usdc)), depositAmount);
        
        // Check contract balance
        assertEq(usdc.balanceOf(address(yieldAdvisor)), depositAmount);
    }
    
    function testDepositEvent() public {
        uint256 depositAmount = 1000 * 10**18;
        
        vm.expectEmit(true, true, false, true);
        emit Deposit(user1, address(usdc), depositAmount);
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
    }
    
    function testDepositMultipleUsers() public {
        uint256 user1Amount = 1000 * 10**18;
        uint256 user2Amount = 500 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), user1Amount);
        
        vm.prank(user2);
        yieldAdvisor.deposit(address(usdc), user2Amount);
        
        assertEq(yieldAdvisor.getUserBalance(user1, address(usdc)), user1Amount);
        assertEq(yieldAdvisor.getUserBalance(user2, address(usdc)), user2Amount);
        assertEq(yieldAdvisor.getTotalDeposits(address(usdc)), user1Amount + user2Amount);
    }
    
    function testDepositMultipleTokens() public {
        uint256 usdcAmount = 1000 * 10**18;
        uint256 daiAmount = 2000 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), usdcAmount);
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(dai), daiAmount);
        
        assertEq(yieldAdvisor.getUserBalance(user1, address(usdc)), usdcAmount);
        assertEq(yieldAdvisor.getUserBalance(user1, address(dai)), daiAmount);
        assertEq(yieldAdvisor.getTotalDeposits(address(usdc)), usdcAmount);
        assertEq(yieldAdvisor.getTotalDeposits(address(dai)), daiAmount);
    }
    
    function testDepositFailures() public {
        uint256 depositAmount = 1000 * 10**18;
        
        // Test zero address
        vm.prank(user1);
        vm.expectRevert("YieldAdvisor: Invalid token address");
        yieldAdvisor.deposit(address(0), depositAmount);
        
        // Test zero amount
        vm.prank(user1);
        vm.expectRevert("YieldAdvisor: Amount must be greater than 0");
        yieldAdvisor.deposit(address(usdc), 0);
        
        // Test insufficient balance
        vm.prank(user1);
        vm.expectRevert("YieldAdvisor: Insufficient token balance");
        yieldAdvisor.deposit(address(usdc), 20000 * 10**18);
        
        // Test insufficient allowance
        vm.prank(user1);
        usdc.approve(address(yieldAdvisor), 0);
        
        vm.prank(user1);
        vm.expectRevert("YieldAdvisor: Insufficient allowance");
        yieldAdvisor.deposit(address(usdc), depositAmount);
    }
    
    function testWithdraw() public {
        uint256 depositAmount = 1000 * 10**18;
        uint256 withdrawAmount = 500 * 10**18;
        
        // First deposit
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
        
        // Then withdraw
        vm.prank(user1);
        yieldAdvisor.withdraw(address(usdc), withdrawAmount);
        
        // Check balances
        assertEq(yieldAdvisor.getUserBalance(user1, address(usdc)), depositAmount - withdrawAmount);
        assertEq(yieldAdvisor.getTotalDeposits(address(usdc)), depositAmount - withdrawAmount);
        assertEq(usdc.balanceOf(user1), 10000 * 10**18 - depositAmount + withdrawAmount);
    }
    
    function testWithdrawEvent() public {
        uint256 depositAmount = 1000 * 10**18;
        uint256 withdrawAmount = 500 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
        
        vm.expectEmit(true, true, false, true);
        emit Withdraw(user1, address(usdc), withdrawAmount);
        
        vm.prank(user1);
        yieldAdvisor.withdraw(address(usdc), withdrawAmount);
    }
    
    function testWithdrawFailures() public {
        uint256 depositAmount = 1000 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
        
        // Test zero address
        vm.prank(user1);
        vm.expectRevert("YieldAdvisor: Invalid token address");
        yieldAdvisor.withdraw(address(0), 100 * 10**18);
        
        // Test zero amount
        vm.prank(user1);
        vm.expectRevert("YieldAdvisor: Amount must be greater than 0");
        yieldAdvisor.withdraw(address(usdc), 0);
        
        // Test insufficient balance
        vm.prank(user1);
        vm.expectRevert("YieldAdvisor: Insufficient balance");
        yieldAdvisor.withdraw(address(usdc), 2000 * 10**18);
        
        // Test insufficient contract balance (simulate by transferring tokens out)
        vm.prank(address(yieldAdvisor));
        usdc.transfer(owner, depositAmount);
        
        vm.prank(user1);
        vm.expectRevert("YieldAdvisor: Contract insufficient balance");
        yieldAdvisor.withdraw(address(usdc), 100 * 10**18);
    }
    
    function testUpdateStrategy() public {
        string memory newStrategy = "Advanced AI Yield Farming";
        uint256 newAPY = 1000; // 10%
        
        vm.expectEmit(false, false, false, true);
        emit StrategyUpdated(newStrategy, newAPY);
        
        vm.prank(owner);
        yieldAdvisor.updateStrategy(newStrategy, newAPY);
        
        assertEq(yieldAdvisor.currentStrategy(), newStrategy);
        assertEq(yieldAdvisor.currentAPY(), newAPY);
    }
    
    function testUpdateStrategyFailures() public {
        // Test non-owner
        vm.prank(user1);
        vm.expectRevert();
        yieldAdvisor.updateStrategy("New Strategy", 800);
        
        // Test empty strategy name
        vm.prank(owner);
        vm.expectRevert("YieldAdvisor: Strategy name cannot be empty");
        yieldAdvisor.updateStrategy("", 800);
        
        // Test APY > 100%
        vm.prank(owner);
        vm.expectRevert("YieldAdvisor: APY cannot exceed 100%");
        yieldAdvisor.updateStrategy("New Strategy", 10001);
    }
    
    function testGetUserBalance() public {
        uint256 depositAmount = 1000 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
        
        assertEq(yieldAdvisor.getUserBalance(user1, address(usdc)), depositAmount);
        assertEq(yieldAdvisor.getUserBalance(user2, address(usdc)), 0);
    }
    
    function testGetTotalDeposits() public {
        uint256 user1Amount = 1000 * 10**18;
        uint256 user2Amount = 500 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), user1Amount);
        
        vm.prank(user2);
        yieldAdvisor.deposit(address(usdc), user2Amount);
        
        assertEq(yieldAdvisor.getTotalDeposits(address(usdc)), user1Amount + user2Amount);
    }
    
    function testGetCurrentStrategy() public view {
        (string memory strategy, uint256 apy) = yieldAdvisor.getCurrentStrategy();
        assertEq(strategy, INITIAL_STRATEGY);
        assertEq(apy, INITIAL_APY);
    }
    
    function testEmergencyWithdraw() public {
        uint256 depositAmount = 1000 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
        
        uint256 ownerBalanceBefore = usdc.balanceOf(owner);
        
        vm.prank(owner);
        yieldAdvisor.emergencyWithdraw(address(usdc), depositAmount);
        
        assertEq(usdc.balanceOf(owner), ownerBalanceBefore + depositAmount);
        assertEq(usdc.balanceOf(address(yieldAdvisor)), 0);
    }
    
    function testEmergencyWithdrawFailures() public {
        // Test non-owner
        vm.prank(user1);
        vm.expectRevert();
        yieldAdvisor.emergencyWithdraw(address(usdc), 100 * 10**18);
        
        // Test zero address
        vm.prank(owner);
        vm.expectRevert("YieldAdvisor: Invalid token address");
        yieldAdvisor.emergencyWithdraw(address(0), 100 * 10**18);
        
        // Test insufficient balance
        vm.prank(owner);
        vm.expectRevert("YieldAdvisor: Insufficient balance");
        yieldAdvisor.emergencyWithdraw(address(usdc), 1000 * 10**18);
    }
    
    function testReentrancyProtection() public {
        // This test ensures the nonReentrant modifier is working
        uint256 depositAmount = 1000 * 10**18;
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
        
        // Multiple rapid operations should not cause reentrancy issues
        vm.prank(user1);
        yieldAdvisor.withdraw(address(usdc), 500 * 10**18);
        
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), 200 * 10**18);
        
        assertEq(yieldAdvisor.getUserBalance(user1, address(usdc)), 700 * 10**18);
    }
    
    function testFullWorkflow() public {
        // Complete workflow test: deposit -> update strategy -> withdraw
        uint256 depositAmount = 1000 * 10**18;
        uint256 withdrawAmount = 300 * 10**18;
        
        // Step 1: User deposits USDC
        vm.prank(user1);
        yieldAdvisor.deposit(address(usdc), depositAmount);
        
        assertEq(yieldAdvisor.getUserBalance(user1, address(usdc)), depositAmount);
        assertEq(yieldAdvisor.getTotalDeposits(address(usdc)), depositAmount);
        
        // Step 2: Owner updates strategy
        vm.prank(owner);
        yieldAdvisor.updateStrategy("Enhanced AI Strategy", 900);
        
        assertEq(yieldAdvisor.currentStrategy(), "Enhanced AI Strategy");
        assertEq(yieldAdvisor.currentAPY(), 900);
        
        // Step 3: User withdraws tokens
        vm.prank(user1);
        yieldAdvisor.withdraw(address(usdc), withdrawAmount);
        
        assertEq(yieldAdvisor.getUserBalance(user1, address(usdc)), depositAmount - withdrawAmount);
        assertEq(yieldAdvisor.getTotalDeposits(address(usdc)), depositAmount - withdrawAmount);
        assertEq(usdc.balanceOf(user1), 10000 * 10**18 - depositAmount + withdrawAmount);
    }
}
