// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Vault {
    address public token;

    constructor(address _token) {
        token = _token;
    }

    function deposit(uint256 amount) external {
        IERC20(token).transferFrom(msg.sender, address(this), amount);
    }

    function balance() public view returns (uint256) {
        return IERC20(token).balanceOf(address(this));
    }
}
