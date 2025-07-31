const hre = require("hardhat");

const [owner] = await hre.ethers.getSigners();
const MediaNode = await hre.ethers.getContractFactory("MediaNode");
const mediaNode = await MediaNode.attach("0x610178da211fef7d417bc0e6fed39f05609ad788");

const nodes = await mediaNode.getMediaNodes();
console.log(nodes);