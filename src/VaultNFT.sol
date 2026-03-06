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
            "<svg xmlns='http://www.w3.org/2000/svg' width='350' height='490'>",
            // ===== DEFS =====
            "<defs>",
            "<pattern id='dots' width='4' height='4' patternUnits='userSpaceOnUse'>",
            "<circle cx='1' cy='1' r='0.4' fill='#00000008'/>",
            "</pattern>",
            "<filter id='shadow' x='-5%' y='-5%' width='110%' height='115%'>",
            "<feDropShadow dx='0' dy='4' stdDeviation='6' flood-color='#00000022'/>",
            "</filter>",
            "</defs>",
            // ===== BACKGROUND =====
            "<rect width='350' height='490' fill='#e8e4dc'/>",
            "<rect x='30' y='0' width='290' height='490' fill='#faf8f3' filter='url(#shadow)'/>",
            "<rect x='30' y='0' width='290' height='490' fill='url(#dots)'/>",
            // ===== PERFORATED TOP EDGE =====
            "<rect x='30' y='0' width='290' height='12' fill='#e8e4dc'/>",
            "<circle cx='50'  cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='72'  cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='94'  cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='116' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='138' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='160' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='182' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='204' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='226' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='248' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='270' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='292' cy='12' r='7' fill='#e8e4dc'/>",
            "<circle cx='314' cy='12' r='7' fill='#e8e4dc'/>",
            // ===== HEADER  (y: 30–90) =====
            "<text x='175' y='58' fill='#1a1a1a' font-size='22' font-family='Georgia,serif' font-weight='bold' text-anchor='middle' letter-spacing='6'>VAULT</text>",
            "<text x='175' y='76' fill='#888880' font-size='8' font-family='Courier New,monospace' text-anchor='middle' letter-spacing='4'>DEPOSIT RECEIPT</text>",
            "<line x1='50' y1='88' x2='300' y2='88' stroke='#ccc8be' stroke-width='0.75'/>",
            // ===== META ROWS  (y: 100–152) =====
            "<text x='50'  y='104' fill='#888880' font-size='8' font-family='Courier New,monospace' letter-spacing='1'>TYPE</text>",
            "<text x='300' y='104' fill='#1a1a1a' font-size='8' font-family='Courier New,monospace' text-anchor='end' letter-spacing='1'>ERC-20 DEPOSIT</text>",
            "<text x='50'  y='120' fill='#888880' font-size='8' font-family='Courier New,monospace' letter-spacing='1'>NETWORK</text>",
            "<text x='300' y='120' fill='#1a1a1a' font-size='8' font-family='Courier New,monospace' text-anchor='end' letter-spacing='1'>ETHEREUM</text>",
            "<text x='50'  y='136' fill='#888880' font-size='8' font-family='Courier New,monospace' letter-spacing='1'>STATUS</text>",
            "<text x='300' y='136' fill='#2a7a2a' font-size='8' font-family='Courier New,monospace' text-anchor='end' letter-spacing='1'>&#10003; CONFIRMED</text>",
            "<line x1='50' y1='150' x2='300' y2='150' stroke='#ccc8be' stroke-width='0.75' stroke-dasharray='4,4'/>",
            // ===== TOKEN ADDRESS  (y: 162–192) =====
            "<text x='50' y='166' fill='#888880' font-size='8' font-family='Courier New,monospace' letter-spacing='2'>TOKEN ADDRESS</text>",
            "<text x='50' y='184' fill='#1a1a1a' font-size='9.5' font-family='Courier New,monospace' letter-spacing='0.5'>",
            Strings.toHexString(uint160(d.token), 20),
            "</text>",
            "<line x1='50' y1='198' x2='300' y2='198' stroke='#ccc8be' stroke-width='0.75' stroke-dasharray='4,4'/>",
            // ===== VAULT ADDRESS  (y: 210–240) =====
            "<text x='50' y='214' fill='#888880' font-size='8' font-family='Courier New,monospace' letter-spacing='2'>VAULT ADDRESS</text>",
            "<text x='50' y='232' fill='#1a1a1a' font-size='9.5' font-family='Courier New,monospace' letter-spacing='0.5'>",
            Strings.toHexString(uint160(d.vault), 20),
            "</text>",
            "<line x1='50' y1='246' x2='300' y2='246' stroke='#ccc8be' stroke-width='0.75' stroke-dasharray='4,4'/>",
            // ===== AMOUNT  (y: 258–330) =====
            "<text x='50'  y='262' fill='#888880' font-size='8' font-family='Courier New,monospace' letter-spacing='2'>DEPOSITED</text>",
            "<text x='300' y='262' fill='#888880' font-size='8' font-family='Courier New,monospace' text-anchor='end' letter-spacing='1'>AMOUNT</text>",
            "<line x1='50' y1='270' x2='300' y2='270' stroke='#1a1a1a' stroke-width='1'/>",
            "<line x1='50' y1='273' x2='300' y2='273' stroke='#1a1a1a' stroke-width='0.4'/>",
            "<text x='50' y='304' fill='#1a1a1a' font-size='22' font-family='Georgia,serif' font-weight='bold' letter-spacing='-0.5'>",
            d.amount.toString(),
            "</text>",
            "<line x1='50' y1='318' x2='300' y2='318' stroke='#1a1a1a' stroke-width='1'/>",
            "<line x1='50' y1='321' x2='300' y2='321' stroke='#1a1a1a' stroke-width='0.4'/>",
            // ===== BARCODE  (y: 336–366) =====
            "<rect x='50'  y='336' width='3' height='30' fill='#1a1a1a'/>",
            "<rect x='55'  y='336' width='1' height='30' fill='#1a1a1a'/>",
            "<rect x='58'  y='336' width='4' height='30' fill='#1a1a1a'/>",
            "<rect x='64'  y='336' width='1' height='30' fill='#1a1a1a'/>",
            "<rect x='67'  y='336' width='2' height='30' fill='#1a1a1a'/>",
            "<rect x='71'  y='336' width='3' height='30' fill='#1a1a1a'/>",
            "<rect x='76'  y='336' width='1' height='30' fill='#1a1a1a'/>",
            "<rect x='79'  y='336' width='4' height='30' fill='#1a1a1a'/>",
            "<rect x='85'  y='336' width='2' height='30' fill='#1a1a1a'/>",
            "<rect x='89'  y='336' width='1' height='30' fill='#1a1a1a'/>",
            "<rect x='92'  y='336' width='3' height='30' fill='#1a1a1a'/>",
            "<rect x='97'  y='336' width='2' height='30' fill='#1a1a1a'/>",
            "<rect x='101' y='336' width='1' height='30' fill='#1a1a1a'/>",
            "<rect x='104' y='336' width='4' height='30' fill='#1a1a1a'/>",
            "<rect x='110' y='336' width='2' height='30' fill='#1a1a1a'/>",
            "<rect x='114' y='336' width='3' height='30' fill='#1a1a1a'/>",
            "<rect x='119' y='336' width='1' height='30' fill='#1a1a1a'/>",
            "<rect x='122' y='336' width='2' height='30' fill='#1a1a1a'/>",
            "<rect x='126' y='336' width='4' height='30' fill='#1a1a1a'/>",
            "<rect x='132' y='336' width='1' height='30' fill='#1a1a1a'/>",
            "<rect x='135' y='336' width='3' height='30' fill='#1a1a1a'/>",
            // ===== FOOTER  (y: 390–410) =====
            "<text x='175' y='390' fill='#aaa89e' font-size='7' font-family='Courier New,monospace' text-anchor='middle' letter-spacing='2'>THANK YOU FOR DEPOSITING</text>",
            "<text x='175' y='404' fill='#ccc8be' font-size='7' font-family='Courier New,monospace' text-anchor='middle' letter-spacing='1'>SECURED BY SMART CONTRACT</text>",
            // ===== PERFORATED BOTTOM EDGE =====
            "<rect x='30' y='478' width='290' height='12' fill='#e8e4dc'/>",
            "<circle cx='50'  cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='72'  cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='94'  cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='116' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='138' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='160' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='182' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='204' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='226' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='248' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='270' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='292' cy='478' r='7' fill='#e8e4dc'/>",
            "<circle cx='314' cy='478' r='7' fill='#e8e4dc'/>",
            "</svg>"
        );

        string memory image = string.concat("data:image/svg+xml;base64,", Base64.encode(bytes(svg)));

        return string.concat(
            "data:application/json;base64,",
            Base64.encode(bytes(string.concat('{"name":"Vault NFT","image":"', image, '"}')))
        );
    }

    function _formatAmount(uint256 weiAmount) internal pure returns (string memory) {
        // Handle zero explicitly
        if (weiAmount == 0) return "0 ETH";

        uint256 whole = weiAmount / 1e18;
        uint256 frac = (weiAmount % 1e18) / 1e12; // 6 decimal places

        // If no fractional part, skip the decimal entirely
        if (frac == 0) return string.concat(whole.toString(), " ETH");

        // Zero-pad to 6 digits
        string memory fracStr = frac.toString();
        uint256 fracLen = bytes(fracStr).length;
        string memory padding = "";
        if (fracLen == 1) padding = "00000";
        else if (fracLen == 2) padding = "0000";
        else if (fracLen == 3) padding = "000";
        else if (fracLen == 4) padding = "00";
        else if (fracLen == 5) padding = "0";

        // Trim trailing zeros from fractional part
        bytes memory fracBytes = bytes(string.concat(padding, fracStr));
        uint256 end = fracBytes.length;
        while (end > 1 && fracBytes[end - 1] == "0") end--;
        bytes memory trimmed = new bytes(end);
        for (uint256 i = 0; i < end; i++) {
            trimmed[i] = fracBytes[i];
        }

        return string.concat(whole.toString(), ".", string(trimmed), " ETH");
    }
}
