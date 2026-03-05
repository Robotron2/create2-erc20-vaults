// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/utils/Base64.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract VaultNFT is ERC721 {
    using Strings for uint256;

    uint256 public nextId;

    struct VaultData {
        address token;
        uint256 amount;
        address vault;
    }

    mapping(uint256 => VaultData) public data;

    constructor() ERC721("Vault Position", "VAULT") {}

    function mint(address to, address token, uint256 amount, address vault) external returns (uint256 id) {
        id = nextId++;

        _mint(to, id);

        data[id] = VaultData(token, amount, vault);
    }

    function tokenURI(uint256 id) public view override returns (string memory) {
        VaultData memory d = data[id];

        string memory svg = string.concat(
            "<svg xmlns='http://www.w3.org/2000/svg' width='350' height='350'>",
            "<rect width='100%' height='100%' fill='black'/>",
            "<text x='10' y='40' fill='white'>Vault NFT</text>",
            "<text x='10' y='80' fill='white'>Token:</text>",
            "<text x='10' y='110' fill='white'>",
            Strings.toHexString(uint160(d.token), 20),
            "</text>",
            "<text x='10' y='160' fill='white'>Deposit:</text>",
            "<text x='10' y='190' fill='white'>",
            d.amount.toString(),
            "</text>",
            "</svg>"
        );

        string memory image = string.concat("data:image/svg+xml;base64,", Base64.encode(bytes(svg)));

        return string.concat(
            "data:application/json;base64,",
            Base64.encode(bytes(string.concat('{"name":"Vault NFT","image":"', image, '"}')))
        );
    }
}
