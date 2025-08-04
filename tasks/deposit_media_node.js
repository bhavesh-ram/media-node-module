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
  const tx = await mediaNode.depositMediaNode({ value: 10 });
  console.log("Deposit media node transaction hash:", tx.hash);
  await tx.wait();
  console.log("Deposit media node successful!");

}
