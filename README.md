# 🔷 SPECTRA NFT — WEB3 Capstone Project
### Simple NFT Collection | Launchzed Fundamentals Batch

---

## 🎯 Project Summary

**SPECTRA** is a full-stack Web3 NFT minting DApp featuring:
- **10 unique generative NFTs** with on-chain rarity traits
- **ERC-721 smart contract** built with OpenZeppelin (production-grade)
- **Interactive minting frontend** with MetaMask wallet integration
- **Live mint progress**, generative art canvas, and animated UI

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| Smart Contract | Solidity ^0.8.19 |
| Libraries | OpenZeppelin ERC-721, Ownable, ReentrancyGuard |
| Framework | Hardhat |
| Wallet SDK | ethers.js v6 |
| Frontend | HTML5 + CSS3 + Vanilla JS |
| Network | Ethereum Sepolia Testnet |
| Art Storage | IPFS (via Pinata) |

---

## 📁 Project Structure

```
spectra-nft/
├── contracts/
│   └── SpectraNFT.sol        ← Main ERC-721 contract
├── scripts/
│   └── deploy.js             ← Deployment script
├── test/
│   └── SpectraNFT.test.js    ← Unit tests
├── metadata/                 ← NFT JSON metadata files (upload to IPFS)
│   ├── 1.json
│   ├── 2.json
│   └── ...
├── hardhat.config.js
├── index.html                ← Frontend DApp (single file)
└── README.md
```

---

## ⚙️ Smart Contract Features

### Key Functions

| Function | Access | Description |
|---|---|---|
| `mintNFT()` | Public (payable) | Mint next available NFT, sends back excess ETH |
| `ownerMint(addr, id)` | Owner only | Reserve-mint a specific token ID |
| `setMintPrice(price)` | Owner only | Update mint price |
| `setMintingActive(bool)` | Owner only | Pause/resume minting |
| `withdraw()` | Owner only | Withdraw contract ETH balance |
| `tokensOfOwner(addr)` | View | Get all token IDs owned by address |
| `rarityName(tokenId)` | View | Get rarity label for a token |
| `remainingSupply()` | View | How many NFTs remain |
| `collectionInfo()` | View | Full collection overview |

### Events

```solidity
event NFTMinted(address indexed minter, uint256 indexed tokenId, string name, uint8 rarity);
event PriceUpdated(uint256 oldPrice, uint256 newPrice);
event FundsWithdrawn(address owner, uint256 amount);
event MintingStatusChanged(bool active);
```

### Collection Data (On-Chain)

| # | Name | Rarity | Price |
|---|---|---|---|
| 1 | Nebula Genesis | ★ Legendary | 0.08 ETH |
| 2 | Void Fractal | Epic | 0.065 ETH |
| 3 | Solar Flux | Rare | 0.055 ETH |
| 4 | Arctic Pulse | Rare | 0.055 ETH |
| 5 | Bio Nexus | Epic | 0.07 ETH |
| 6 | Ember Core | Rare | 0.05 ETH |
| 7 | Quantum Rift | ★ Legendary | 0.09 ETH |
| 8 | Crystal Bloom | Common | 0.05 ETH |
| 9 | Phantom Wave | Rare | 0.055 ETH |
| 10 | Origin Prime | ★ Legendary | 0.10 ETH |

---

## 🚀 Deployment Guide

### Step 1 — Setup Project

```bash
mkdir spectra-nft && cd spectra-nft
npm init -y
npm install --save-dev hardhat @nomicfoundation/hardhat-toolbox
npm install @openzeppelin/contracts
npx hardhat init
# Choose: "Create a JavaScript project"
```

Copy `SpectraNFT.sol` → `contracts/SpectraNFT.sol`

### Step 2 — Create Deployment Script

Create `scripts/deploy.js`:

```javascript
const hre = require("hardhat");

async function main() {
  console.log("🚀 Deploying SpectraNFT...");

  const SpectraNFT = await hre.ethers.getContractFactory("SpectraNFT");
  const nft = await SpectraNFT.deploy();
  await nft.waitForDeployment();

  const address = await nft.getAddress();
  console.log("✅ SpectraNFT deployed to:", address);
  console.log("📋 Copy this address to index.html → CONTRACT_ADDRESS");
}

main().catch((err) => { console.error(err); process.exitCode = 1; });
```

### Step 3 — Configure Hardhat

Replace `hardhat.config.js`:

```javascript
require("@nomicfoundation/hardhat-toolbox");

module.exports = {
  solidity: {
    version: "0.8.19",
    settings: { optimizer: { enabled: true, runs: 200 } }
  },
  networks: {
    sepolia: {
      url: `https://sepolia.infura.io/v3/${process.env.INFURA_KEY}`,
      accounts: [process.env.PRIVATE_KEY]
    }
  },
  etherscan: {
    apiKey: process.env.ETHERSCAN_KEY  // for contract verification
  }
};
```

Create `.env` file (**never commit this!**):
```
INFURA_KEY=your_infura_project_id_here
PRIVATE_KEY=your_metamask_private_key_here
ETHERSCAN_KEY=your_etherscan_api_key_here
```

### Step 4 — Get Testnet ETH

1. Go to [sepoliafaucet.com](https://sepoliafaucet.com)
2. Enter your MetaMask wallet address
3. Receive free Sepolia ETH

### Step 5 — Compile & Deploy

```bash
npx hardhat compile
npx hardhat run scripts/deploy.js --network sepolia
```

Output:
```
🚀 Deploying SpectraNFT...
✅ SpectraNFT deployed to: 0xAbCd1234...
📋 Copy this address to index.html → CONTRACT_ADDRESS
```

### Step 6 — Verify Contract (Optional but Impressive)

```bash
npx hardhat verify --network sepolia 0xAbCd1234...
```

### Step 7 — Update Frontend

Open `index.html`, find line ~310:
```javascript
const CONTRACT_ADDRESS = "0x0000000000000000000000000000000000000000";
//                        ↑ Replace with your deployed address
```

### Step 8 — Open the DApp

Simply open `index.html` in your browser (or deploy to GitHub Pages / Vercel).

---

## 🧪 Local Testing

```bash
# Start local node
npx hardhat node

# In another terminal, deploy locally
npx hardhat run scripts/deploy.js --network localhost
```

### Run Unit Tests

Create `test/SpectraNFT.test.js`:

```javascript
const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SpectraNFT", function () {
  let nft, owner, user1;

  beforeEach(async () => {
    [owner, user1] = await ethers.getSigners();
    const NFT = await ethers.getContractFactory("SpectraNFT");
    nft = await NFT.deploy();
  });

  it("Should have correct name and symbol", async () => {
    expect(await nft.name()).to.equal("SpectraNFT");
    expect(await nft.symbol()).to.equal("SPEC");
  });

  it("Should mint NFT with correct ETH", async () => {
    const price = await nft.mintPrice();
    await nft.connect(user1).mintNFT({ value: price });
    expect(await nft.totalMinted()).to.equal(1);
    expect(await nft.ownerOf(1)).to.equal(user1.address);
  });

  it("Should reject mint with insufficient ETH", async () => {
    await expect(
      nft.connect(user1).mintNFT({ value: ethers.parseEther("0.001") })
    ).to.be.revertedWith("SpectraNFT: Insufficient ETH sent");
  });

  it("Should not exceed max supply", async () => {
    const price = await nft.mintPrice();
    for (let i = 0; i < 10; i++) {
      await nft.connect(owner).ownerMint(owner.address, i + 1);
    }
    await expect(
      nft.connect(user1).mintNFT({ value: price })
    ).to.be.revertedWith("SpectraNFT: All NFTs have been minted");
  });

  it("Owner can withdraw funds", async () => {
    const price = await nft.mintPrice();
    await nft.connect(user1).mintNFT({ value: price });
    const balBefore = await ethers.provider.getBalance(owner.address);
    await nft.withdraw();
    const balAfter = await ethers.provider.getBalance(owner.address);
    expect(balAfter).to.be.gt(balBefore);
  });
});
```

```bash
npx hardhat test
```

---

## 🎨 IPFS Metadata Setup

Create JSON metadata files for each NFT and upload to IPFS via [Pinata](https://pinata.cloud):

Example `1.json`:
```json
{
  "name": "Nebula Genesis #001",
  "description": "A legendary genesis piece from the SPECTRA collection — on-chain generative art.",
  "image": "ipfs://YOUR_IMAGE_CID/1.png",
  "attributes": [
    { "trait_type": "Rarity", "value": "Legendary" },
    { "trait_type": "Type", "value": "Nebula" },
    { "trait_type": "Edition", "value": "Genesis" }
  ]
}
```

After uploading, call `setBaseURI("ipfs://YOUR_METADATA_FOLDER_CID/")` on the contract.

---

## 🔒 Security Features

- ✅ **ReentrancyGuard** — prevents reentrancy attacks on mint/withdraw
- ✅ **Ownable** — restricts admin functions to contract deployer
- ✅ **MAX_SUPPLY** — hardcoded cap, cannot be changed after deployment
- ✅ **Excess ETH refund** — automatically returns overpayment
- ✅ **SafeMint** — prevents minting to zero address or contracts without receiver
- ✅ **receive() revert** — rejects direct ETH transfers

---

## 🌐 Frontend Features

- ✅ MetaMask wallet connection with network validation
- ✅ Demo mode (no wallet needed for preview)
- ✅ Live generative art (10 unique Canvas algorithms)
- ✅ Minting progress bar with live counter
- ✅ Mint modal with transaction confirmation flow
- ✅ Toast notifications for all transaction states
- ✅ Scroll-triggered reveal animations
- ✅ Custom cursor with hover effects
- ✅ Particle network background
- ✅ Floating 3D showcase card
- ✅ Syntax-highlighted Solidity code panel
- ✅ Fully responsive (mobile → desktop)

---

## 📸 What Hiring Managers See

This project demonstrates:
1. **Smart contract development** — ERC-721, OpenZeppelin, events, modifiers, security patterns
2. **Web3 integration** — ethers.js v6, MetaMask, transaction handling, error states
3. **Frontend engineering** — canvas API, CSS animations, responsive design, UX flows
4. **DeFi/NFT understanding** — token standards, minting mechanics, wallet UX

---

## 👨‍💻 Author

**WEB3 Capstone Project**  
Launchzed Fundamentals Batch  
Built with OpenZeppelin + Hardhat + ethers.js

---

*Deployed on Ethereum Sepolia Testnet*
