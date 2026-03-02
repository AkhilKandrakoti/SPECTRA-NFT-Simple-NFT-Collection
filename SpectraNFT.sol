// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * ███████╗██████╗ ███████╗ ██████╗████████╗██████╗  █████╗
 * ██╔════╝██╔══██╗██╔════╝██╔════╝╚══██╔══╝██╔══██╗██╔══██╗
 * ███████╗██████╔╝█████╗  ██║        ██║   ██████╔╝███████║
 * ╚════██║██╔═══╝ ██╔══╝  ██║        ██║   ██╔══██╗██╔══██║
 * ███████║██║     ███████╗╚██████╗   ██║   ██║  ██║██║  ██║
 * ╚══════╝╚═╝     ╚══════╝ ╚═════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝
 *
 * @title SpectraNFT
 * @author WEB3 Capstone — Launchzed Fundamentals Batch
 * @notice A curated collection of 10 unique NFTs (ERC-721)
 * @dev Built with OpenZeppelin ERC-721 + Ownable
 *
 * Features:
 *   - Fixed supply of 10 NFTs
 *   - Configurable mint price (default 0.05 ETH)
 *   - Owner can withdraw proceeds
 *   - Each NFT has unique metadata URI
 *   - Events emitted for all state changes
 */

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract SpectraNFT is ERC721URIStorage, Ownable, ReentrancyGuard {

    // ─────────────────────────────────────────────────
    //  LIBRARY USAGE
    // ─────────────────────────────────────────────────
    using Counters for Counters.Counter;

    // ─────────────────────────────────────────────────
    //  STATE VARIABLES
    // ─────────────────────────────────────────────────

    Counters.Counter private _tokenIdCounter;

    uint256 public constant MAX_SUPPLY   = 10;
    uint256 public          mintPrice    = 0.05 ether;
    uint256 public          totalMinted  = 0;
    bool    public          mintingActive = true;

    // Mapping from token ID → custom name
    mapping(uint256 => string) public nftName;

    // Mapping from token ID → rarity (1=Common, 2=Rare, 3=Epic, 4=Legendary)
    mapping(uint256 => uint8) public nftRarity;

    // Track minters
    mapping(address => uint256[]) public mintedBy;

    // ─────────────────────────────────────────────────
    //  EVENTS
    // ─────────────────────────────────────────────────

    event NFTMinted(
        address indexed minter,
        uint256 indexed tokenId,
        string  name,
        uint8   rarity
    );

    event PriceUpdated(uint256 oldPrice, uint256 newPrice);
    event FundsWithdrawn(address owner, uint256 amount);
    event MintingStatusChanged(bool active);

    // ─────────────────────────────────────────────────
    //  COLLECTION METADATA (stored on-chain)
    // ─────────────────────────────────────────────────

    // NFT metadata: index 0 = token 1
    string[10] private _names = [
        "Nebula Genesis",
        "Void Fractal",
        "Solar Flux",
        "Arctic Pulse",
        "Bio Nexus",
        "Ember Core",
        "Quantum Rift",
        "Crystal Bloom",
        "Phantom Wave",
        "Origin Prime"
    ];

    // 1=Common, 2=Rare, 3=Epic, 4=Legendary
    uint8[10] private _rarities = [4, 3, 2, 2, 3, 2, 4, 1, 2, 4];

    // IPFS base URI for token metadata JSON files
    string private _baseTokenURI = "ipfs://QmSpectraMetadata/";

    // ─────────────────────────────────────────────────
    //  CONSTRUCTOR
    // ─────────────────────────────────────────────────

    constructor() ERC721("SpectraNFT", "SPEC") {}

    // ─────────────────────────────────────────────────
    //  MODIFIERS
    // ─────────────────────────────────────────────────

    modifier mintingIsActive() {
        require(mintingActive, "SpectraNFT: Minting is paused");
        _;
    }

    modifier supplyAvailable() {
        require(totalMinted < MAX_SUPPLY, "SpectraNFT: All NFTs have been minted");
        _;
    }

    modifier correctPayment() {
        require(msg.value >= mintPrice, "SpectraNFT: Insufficient ETH sent");
        _;
    }

    // ─────────────────────────────────────────────────
    //  MINTING
    // ─────────────────────────────────────────────────

    /**
     * @notice Mint the next available NFT in the collection
     * @dev Mints sequentially from token ID 1–10
     *      Excess ETH is refunded automatically
     * @return newTokenId The token ID that was minted
     */
    function mintNFT()
        external
        payable
        nonReentrant
        mintingIsActive
        supplyAvailable
        correctPayment
        returns (uint256)
    {
        // Increment counter (starts at 1)
        _tokenIdCounter.increment();
        uint256 newTokenId = _tokenIdCounter.current();

        // Assign metadata from pre-defined collection
        uint256 idx = newTokenId - 1;
        string memory name = _names[idx];
        uint8  rarity = _rarities[idx];

        // Store on-chain data
        nftName[newTokenId]   = name;
        nftRarity[newTokenId] = rarity;
        mintedBy[msg.sender].push(newTokenId);
        totalMinted++;

        // Mint the token
        _safeMint(msg.sender, newTokenId);

        // Set token URI (points to IPFS JSON metadata)
        string memory tokenURI = string(
            abi.encodePacked(_baseTokenURI, _toString(newTokenId), ".json")
        );
        _setTokenURI(newTokenId, tokenURI);

        // Refund excess payment
        if (msg.value > mintPrice) {
            payable(msg.sender).transfer(msg.value - mintPrice);
        }

        emit NFTMinted(msg.sender, newTokenId, name, rarity);
        return newTokenId;
    }

    /**
     * @notice Mint a specific token ID (owner only, for reservations)
     * @param recipient Address to receive the NFT
     * @param tokenId   The specific token ID to mint (1–10)
     */
    function ownerMint(address recipient, uint256 tokenId)
        external
        onlyOwner
        supplyAvailable
    {
        require(tokenId >= 1 && tokenId <= MAX_SUPPLY, "SpectraNFT: Invalid token ID");
        require(!_exists(tokenId), "SpectraNFT: Token already minted");

        uint256 idx = tokenId - 1;
        nftName[tokenId]   = _names[idx];
        nftRarity[tokenId] = _rarities[idx];
        mintedBy[recipient].push(tokenId);
        totalMinted++;

        _safeMint(recipient, tokenId);
        _setTokenURI(tokenId, string(abi.encodePacked(_baseTokenURI, _toString(tokenId), ".json")));

        emit NFTMinted(recipient, tokenId, _names[idx], _rarities[idx]);
    }

    // ─────────────────────────────────────────────────
    //  ADMIN FUNCTIONS
    // ─────────────────────────────────────────────────

    /**
     * @notice Update the mint price
     * @param newPrice New price in wei
     */
    function setMintPrice(uint256 newPrice) external onlyOwner {
        emit PriceUpdated(mintPrice, newPrice);
        mintPrice = newPrice;
    }

    /**
     * @notice Pause or resume minting
     * @param active True to enable, false to pause
     */
    function setMintingActive(bool active) external onlyOwner {
        mintingActive = active;
        emit MintingStatusChanged(active);
    }

    /**
     * @notice Update base URI for token metadata
     * @param baseURI New IPFS base URI
     */
    function setBaseURI(string calldata baseURI) external onlyOwner {
        _baseTokenURI = baseURI;
    }

    /**
     * @notice Withdraw all contract ETH to owner
     */
    function withdraw() external onlyOwner nonReentrant {
        uint256 balance = address(this).balance;
        require(balance > 0, "SpectraNFT: No funds to withdraw");
        payable(owner()).transfer(balance);
        emit FundsWithdrawn(owner(), balance);
    }

    // ─────────────────────────────────────────────────
    //  VIEW FUNCTIONS
    // ─────────────────────────────────────────────────

    /**
     * @notice Get all token IDs minted by a specific address
     */
    function tokensOfOwner(address owner_) external view returns (uint256[] memory) {
        return mintedBy[owner_];
    }

    /**
     * @notice Get the rarity name for a token
     */
    function rarityName(uint256 tokenId) external view returns (string memory) {
        require(_exists(tokenId), "SpectraNFT: Token does not exist");
        uint8 r = nftRarity[tokenId];
        if (r == 4) return "Legendary";
        if (r == 3) return "Epic";
        if (r == 2) return "Rare";
        return "Common";
    }

    /**
     * @notice Check how many NFTs remain unminted
     */
    function remainingSupply() external view returns (uint256) {
        return MAX_SUPPLY - totalMinted;
    }

    /**
     * @notice Get full info about all 10 NFTs
     */
    function collectionInfo() external view returns (
        string[10] memory names,
        uint8[10]  memory rarities,
        bool[10]   memory minted
    ) {
        names    = _names;
        rarities = _rarities;
        for (uint256 i = 1; i <= MAX_SUPPLY; i++) {
            minted[i-1] = _exists(i);
        }
    }

    /**
     * @notice Contract ETH balance
     */
    function contractBalance() external view returns (uint256) {
        return address(this).balance;
    }

    // ─────────────────────────────────────────────────
    //  OVERRIDES
    // ─────────────────────────────────────────────────

    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }

    // ─────────────────────────────────────────────────
    //  INTERNAL UTILITIES
    // ─────────────────────────────────────────────────

    function _toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) { digits++; temp /= 10; }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits--;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }

    // Reject ETH sent directly (must use mintNFT)
    receive() external payable {
        revert("SpectraNFT: Use mintNFT() to send ETH");
    }
}
