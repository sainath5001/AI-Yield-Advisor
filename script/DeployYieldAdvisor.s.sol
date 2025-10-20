// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/YieldAdvisor.sol";

/**
 * @title DeployYieldAdvisor
 * @dev Deployment script for YieldAdvisor contract
 * @author AI Yield Advisor Team
 */
contract DeployYieldAdvisor is Script {
    function run() external {
        // Get the private key from environment variables
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy the YieldAdvisor contract with initial parameters
        YieldAdvisor yieldAdvisor = new YieldAdvisor(
            "AI Optimized DeFi Yield Strategy", // Initial strategy name
            750 // Initial APY: 7.5% (750 basis points)
        );
        
        // Stop broadcasting
        vm.stopBroadcast();
        
        // Log deployment information
        console.log("YieldAdvisor deployed to:", address(yieldAdvisor));
        console.log("Deployer:", vm.addr(deployerPrivateKey));
        console.log("Initial Strategy:", yieldAdvisor.currentStrategy());
        console.log("Initial APY:", yieldAdvisor.currentAPY());
        
        // Verify deployment
        require(address(yieldAdvisor) != address(0), "Deployment failed");
        require(yieldAdvisor.owner() == vm.addr(deployerPrivateKey), "Owner not set correctly");
    }
}
