const hre = require("hardhat");

const [owner] = await hre.ethers.getSigners();
const MediaNode = await hre.ethers.getContractFactory("MediaNode");
const mediaNode = await MediaNode.attach("0x610178da211fef7d417bc0e6fed39f05609ad788");

await mediaNode.updateMediaNode("node1", 0, "bhavesh", "bhavesh", 0, 0, 0);