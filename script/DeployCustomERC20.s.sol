// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../src/CustomERC20.sol";

contract DeployCustomERC20 is Script {
    function run() external returns (CustomERC20) {
        // Configuration: Change these values for your token
        string memory tokenName = "MyCustomToken";
        string memory tokenSymbol = "MCT";

        // Optional: Mint initial supply to deployer
        uint256 initialSupply = 1000000 * 10 ** 18; // 1 million tokens

        vm.startBroadcast();

        // Deploy the token
        CustomERC20 token = new CustomERC20(tokenName, tokenSymbol);

        console.log("============================================");
        console.log("CustomERC20 Token Deployed!");
        console.log("============================================");
        console.log("Contract Address:", address(token));
        console.log("Token Name:", token.name());
        console.log("Token Symbol:", token.symbol());
        console.log("Decimals:", token.decimals());
        console.log("Deployer (Admin & Minter):", msg.sender);
        console.log("============================================");

        // Mint initial supply to deployer (optional)
        if (initialSupply > 0) {
            token.mint(msg.sender, initialSupply);
            console.log(
                "Initial Supply Minted:",
                initialSupply / 10 ** 18,
                "tokens"
            );
            console.log(
                "Deployer Balance:",
                token.balanceOf(msg.sender) / 10 ** 18,
                "tokens"
            );
            console.log("============================================");
        }

        vm.stopBroadcast();

        console.log("\nNext Steps:");
        console.log("1. Save the contract address above");
        console.log("2. Verify your contract on Monad Explorer");
        console.log(
            "3. Add the token to your wallet using the contract address"
        );
        console.log("\nTo verify your contract, run:");
        console.log("forge verify-contract <ADDRESS> CustomERC20 \\");
        console.log(
            '--constructor-args $(cast abi-encode "constructor(string,string)" "MyCustomToken" "MCT") \\'
        );
        console.log("--chain 10143 --verifier sourcify \\");
        console.log(
            "--verifier-url https://sourcify-api-monad.blockvision.org"
        );

        return token;
    }
}
