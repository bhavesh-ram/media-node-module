// scripts/deploy.js
const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with the account:", deployer.address);

  const MediaNode = await hre.ethers.getContractFactory("MediaNode");
  const mediaNode = await MediaNode.deploy();
  await mediaNode.waitForDeployment();
  console.log("MediaNode deployed to:", mediaNode.address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});