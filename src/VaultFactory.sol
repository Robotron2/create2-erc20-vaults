// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./Vault.sol";
import "./VaultNFT.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract VaultFactory {
    mapping(address => address) public vaults;

    VaultNFT public nft;

    constructor(address _nft) {
        nft = VaultNFT(_nft);
    }

    function deposit(address token, uint256 amount) external {
        address vault = vaults[token];

        if (vault == address(0)) {
            vault = deployVault(token);
        }

        IERC20(token).transferFrom(msg.sender, vault, amount);

        nft.mint(msg.sender, token, amount, vault);
    }

    function deployVault(address token) internal returns (address vault) {
        bytes32 salt = bytes32(uint256(uint160(token)));

        vault = address(new Vault{salt: salt}(token));

        vaults[token] = vault;
    }
}
