// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";

import "../src/VaultFactory.sol";
import "../src/VaultNFT.sol";
import "../src/Vault.sol";

// interface IERC20 {
//     function transfer(address,uint) external returns(bool);
//     function approve(address,uint) external returns(bool);
// }

contract VaultTest is Test {
    address USDC = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48;

    VaultFactory factory;
    VaultNFT nft;

    address whale = 0xf584F8728B874a6a5c7A8d4d387C9aae9172D621;

    function setUp() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"));

        nft = new VaultNFT();

        factory = new VaultFactory(address(nft));

        vm.startPrank(whale);

        IERC20(USDC).transfer(address(this), 1_000_000e6);

        vm.stopPrank();

        IERC20(USDC).approve(address(factory), type(uint256).max);
    }

    function testDeposit() public {
        factory.deposit(USDC, 100e6);

        address vault = factory.vaults(USDC);

        assertTrue(vault != address(0));
    }

    function testVaultDepositFunction() public {
        factory.deposit(USDC, 100e6);

        address vaultAddr = factory.vaults(USDC);
        Vault vault = Vault(vaultAddr);

        IERC20(USDC).approve(vaultAddr, 50e6);

        vault.deposit(50e6);

        uint256 balance = vault.balance();

        assertEq(balance, 150e6);
    }

    function testVaultDeploysOnFirstDeposit() public {
        factory.deposit(USDC, 100e6);

        address vault = factory.vaults(USDC);

        assertTrue(vault != address(0));
    }

    function testVaultReusedForSameToken() public {
        factory.deposit(USDC, 100e6);
        address vault1 = factory.vaults(USDC);

        factory.deposit(USDC, 50e6);
        address vault2 = factory.vaults(USDC);

        assertEq(vault1, vault2);
    }

    function testVaultReceivesTokens() public {
        factory.deposit(USDC, 200e6);

        address vault = factory.vaults(USDC);

        uint256 balance = IERC20(USDC).balanceOf(vault);

        assertEq(balance, 200e6);
    }

    function testMultipleDepositsIncreaseBalance() public {
        factory.deposit(USDC, 100e6);
        factory.deposit(USDC, 300e6);

        address vault = factory.vaults(USDC);

        uint256 balance = IERC20(USDC).balanceOf(vault);

        assertEq(balance, 400e6);
    }

    function testNFTMintedOnDeposit() public {
        factory.deposit(USDC, 100e6);

        assertEq(nft.balanceOf(address(this)), 1);
    }

    function testNFTStoresVaultData() public {
        factory.deposit(USDC, 100e6);

        (address token, uint256 amount, address vault) = nft.data(0);

        assertEq(token, USDC);
        assertEq(amount, 100e6);
        assertEq(vault, factory.vaults(USDC));
    }

    function testDeterministicVaultAddress() public {
        bytes32 salt = bytes32(uint256(uint160(USDC)));

        bytes memory bytecode = abi.encodePacked(type(Vault).creationCode, abi.encode(USDC));

        bytes32 hash = keccak256(bytecode);

        address predicted = vm.computeCreate2Address(salt, hash, address(factory));

        factory.deposit(USDC, 100e6);

        address deployed = factory.vaults(USDC);

        assertEq(predicted, deployed);
    }

    function testTokenURI() public {
        factory.deposit(USDC, 100e6);

        string memory uri = nft.tokenURI(0);

        assertTrue(bytes(uri).length > 0);
    }
}
