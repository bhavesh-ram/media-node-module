const hre = require("hardhat");

const [owner] = await hre.ethers.getSigners();
const MediaNode = await hre.ethers.getContractFactory("MediaNode");
const mediaNode = await MediaNode.attach("0x5FbDB2315678afecb367f032d93F642f64180aa3");

// Register a node
await mediaNode.registerMediaNode({
  id: "node1",
  price_per_hour: 100,
  name: "Node Name",
  description: "Node Description",
  url: "http://example.com",
  cpu: 4,
  ram_in_gb: 16,
  storage_in_gb: 256
}, { value: 10 });