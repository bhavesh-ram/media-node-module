const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

const defaultConfig = require("../tasks/default-config.json");

async function main() {
  // Read the default config file
  const defaultConfigPath = path.join(__dirname, "../tasks/default-config.json");
  const defaultConfig = JSON.parse(fs.readFileSync(defaultConfigPath, "utf8"));

  // Get the deployed factory contract
  const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
  const mediaNodeFactory = await MediaNodeFactory.attach(defaultConfig["factory-address"]);

  console.log("Factory address:", await mediaNodeFactory.getAddress());

  try {
    // Register a media node
    const tx = await mediaNodeFactory.registerMediaNode([
      "1", // id
      "10", // price_per_hour
      "Test Media Node", // name
      "Test Description", // description
      "https://test910.com", // url
      ["2", "10", "20"] // hardware_specs
    ], {
      value: 2
    });

    console.log("Register media node transaction hash:", tx.hash);
    const receipt = await tx.wait();
    console.log("Register media node successful!");
  
    let mediaNodeId = null;
    // print events
    console.log("Events:");
    if (receipt.logs && receipt.logs.length > 0) {
      receipt.logs.forEach((log, index) => {
        console.log(`Event ${index}:`, log);
        
        // Extract and display the media node ID from MediaNodeRegistered event
        if (log.fragment && log.fragment.name === 'MediaNodeRegistered') {
          mediaNodeId = log.args[0];
          console.log(`Media Node ID: ${mediaNodeId}`);
        }
      });
    } else {
      console.log("No events found");
    }

    if (mediaNodeId) {
      // Get the media node contract
      const mediaNodeContractAddress = await mediaNodeFactory.mediaNodeContractAddressesMap(mediaNodeId);
      console.log("Media node contract address:", mediaNodeContractAddress);

      // Update the default config file
      defaultConfig["media-node-address"] = mediaNodeContractAddress;
      fs.writeFileSync(defaultConfigPath, JSON.stringify(defaultConfig, null, 2));
      console.log("✅ Default config updated successfully!");
    }

  } catch (error) {
    console.error("Error calling Instantiate:", error.message);
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
}); 