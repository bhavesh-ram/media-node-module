const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

const defaultConfig = require("../tasks/default-config.json");

async function main() {
  const [owner] = await hre.ethers.getSigners();
  console.log("Testing with account:", owner.address);

  // Read the default config file
  const defaultConfigPath = path.join(__dirname, "../tasks/default-config.json");
  const defaultConfig = JSON.parse(fs.readFileSync(defaultConfigPath, "utf8"));

  // Get the deployed factory contract
  const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
  const mediaNodeFactory = await MediaNodeFactory.attach(defaultConfig["factory-address"]);

  console.log("Factory address:", await mediaNodeFactory.getAddress());

  try {
    // Get the params to verify
    const params = await mediaNodeFactory.getParams();
    console.log("Params:")
    console.log(params);

  } catch (error) {
    console.error("Error calling Instantiate:", error.message);
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
}); 
