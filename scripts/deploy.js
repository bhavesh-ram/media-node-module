// scripts/deploy.js
const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with the account:", deployer.address);

  // Deploy MediaNode implementation contract first
  const MediaNode = await hre.ethers.getContractFactory("MediaNode");
  const mediaNodeImplementation = await MediaNode.deploy();
  await mediaNodeImplementation.waitForDeployment();
  const mediaNodeImplementationAddress = await mediaNodeImplementation.getAddress();
  console.log("MediaNode implementation deployed to:", mediaNodeImplementationAddress);

  // Deploy MediaNodeFactory with the implementation address
  const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
  const mediaNodeFactory = await MediaNodeFactory.deploy(deployer.address, mediaNodeImplementationAddress);
  await mediaNodeFactory.waitForDeployment();
  console.log("MediaNodeFactory deployed to:", await mediaNodeFactory.getAddress());

  // Get the deployed address
  const factoryAddress = await mediaNodeFactory.getAddress();
  console.log("MediaNodeFactory address:", factoryAddress);

  console.log("Deployment completed successfully!");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});