// scripts/deploy.js
const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

const defaultConfig = require("../tasks/default-config.json");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with the account:", deployer.address);

  // Read the default config file
  const defaultConfigPath = path.join(__dirname, "../tasks/default-config.json");
  const defaultConfig = JSON.parse(fs.readFileSync(defaultConfigPath, "utf8"));

  // Deploy MediaNode implementation contract first
  const MediaNode = await hre.ethers.getContractFactory("MediaNode");
  const mediaNodeImplementation = await MediaNode.deploy();
  await mediaNodeImplementation.waitForDeployment();
  const mediaNodeImplementationAddress = await mediaNodeImplementation.getAddress();
  console.log("MediaNode implementation deployed to:", mediaNodeImplementationAddress);
  // Update the default config file
  defaultConfig["media-node-implementation-address"] = mediaNodeImplementationAddress;

  // Deploy MediaNodeFactory with the implementation address
  const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
  const mediaNodeFactory = await MediaNodeFactory.deploy(deployer.address);
  await mediaNodeFactory.waitForDeployment();
  console.log("MediaNodeFactory deployed to:", await mediaNodeFactory.getAddress());

  // Get the deployed address
  const factoryAddress = await mediaNodeFactory.getAddress();
  console.log("MediaNodeFactory address:", factoryAddress);
  
  // Update the default config file
  defaultConfig["factory-address"] = factoryAddress;
  defaultConfig["factory-wallet-address"] = deployer.address;

  console.log("Deployment completed successfully!");

  // Instantiate the factory
  const tx = await mediaNodeFactory.Instantiate(
    100, // creation_fee
    1, // min_lease_hours
    10, // max_lease_hours
    50, // initial_deposit_percentage
    10, // min_deposit
    mediaNodeImplementationAddress
  );
  console.log("Instantiate transaction hash:", tx.hash);
  await tx.wait();
  console.log("✅ Factory instantiated successfully!");

  // Update the default config file
  defaultConfig["media-node-address"] = deployer.address;
  defaultConfig["media-node-wallet-address"] = deployer.address;
  defaultConfig["factory-params"] = {
    creation_fee: 100,
    min_lease_hours: 1,
    max_lease_hours: 10,
    initial_deposit_percentage: 50,
    min_deposit: 10
  };

  // Write the updated config back to the file
  fs.writeFileSync(defaultConfigPath, JSON.stringify(defaultConfig, null, 2));
  console.log("✅ Default config updated successfully!");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});