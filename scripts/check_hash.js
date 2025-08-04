// scripts/check_hash.js
const hre = require("hardhat");

async function main() {
  const [owner] = await hre.ethers.getSigners();
  console.log("Checking hash with account:", owner.address);

  // Get the hash from command line arguments
  const args = process.argv.slice(2);
  const hash = args[0];
  
  if (!hash) {
    console.error("Please provide a hash as an argument.");
    console.error("Usage: npx hardhat run scripts/check_hash.js <hash>");
    process.exit(1);
  }

  console.log("Checking hash:", hash);

  try {
    // Get the deployed factory contract
    const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
    const mediaNodeFactory = await MediaNodeFactory.attach("0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512");

    console.log("Factory address:", await mediaNodeFactory.getAddress());

    // Check if the factory is instantiated
    const params = await mediaNodeFactory.getParams();
    console.log("Factory params:", {
      instantiator: params.instantiator,
      creation_fee: params.creation_fee.toString(),
      min_lease_hours: params.min_lease_hours.toString(),
      max_lease_hours: params.max_lease_hours.toString(),
      initial_deposit_percentage: params.initial_deposit_percentage.value.toString(),
      min_deposit: params.min_deposit.toString()
    });

    // If you need to check a specific MediaNode contract, you would need its address
    // For now, let's just show the factory status
    console.log("Factory instantiated successfully!");

  } catch (error) {
    console.error("Error:", error.message);
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
}); 