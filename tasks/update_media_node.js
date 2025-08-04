const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

const defaultConfig = require("../tasks/default-config.json");

async function main() {
  // Read the default config file
  const defaultConfigPath = path.join(__dirname, "../tasks/default-config.json");
  const defaultConfig = JSON.parse(fs.readFileSync(defaultConfigPath, "utf8"));

  // Get the deployed factory contract
  const MediaNode = await hre.ethers.getContractAt("MediaNode", defaultConfig["media-node-address"]);
  const mediaNode = await MediaNode.attach(defaultConfig["media-node-address"]);

  // Deposit to the media node
  const tx = await mediaNode.updateMediaNode([
    100,
    "Updated Node Name",
    "Updated Node Description",
    "https://updated.com",
    0,
    16,
    256
  ]);

  console.log("Update media node transaction hash:", tx.hash);
  await tx.wait();
  console.log("Update media node successful!");

  // Get the updated media node
  const updatedMediaNode = await mediaNode.getMediaNodeDetails();
  console.log("Updated media node:")
  console.log(updatedMediaNode);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
}); 
