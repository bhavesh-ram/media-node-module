// scripts/deploy.js
const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with the account:", deployer.address);

  // Deploy MediaNodeFactory
  const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
  const mediaNodeFactory = await MediaNodeFactory.deploy(deployer.address);
  await mediaNodeFactory.waitForDeployment();
  console.log("MediaNodeFactory deployed to:", await mediaNodeFactory.getAddress());

  // Get the deployed address
  const factoryAddress = await mediaNodeFactory.getAddress();
  console.log("MediaNodeFactory address:", factoryAddress);

  // Optional: You can also deploy a MediaNode implementation contract if needed
  // This would be the contract that gets cloned by the factory
  // const MediaNode = await hre.ethers.getContractFactory("MediaNode");
  // const mediaNodeImplementation = await MediaNode.deploy();
  // await mediaNodeImplementation.waitForDeployment();
  // console.log("MediaNode implementation deployed to:", await mediaNodeImplementation.getAddress());

  console.log("Deployment completed successfully!");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});