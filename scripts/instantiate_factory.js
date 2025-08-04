// scripts/instantiate_factory.js
const hre = require("hardhat");

async function main() {
  const [owner] = await hre.ethers.getSigners();
  console.log("Instantiating factory with account:", owner.address);

  try {
    // Get the deployed factory contract
    const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
    const mediaNodeFactory = await MediaNodeFactory.attach("0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512");

    console.log("Factory address:", await mediaNodeFactory.getAddress());

    // Check if already instantiated
    try {
      const params = await mediaNodeFactory.getParams();
      console.log("Factory is already instantiated!");
      console.log("Params:", {
        instantiator: params.instantiator,
        creation_fee: params.creation_fee.toString(),
        min_lease_hours: params.min_lease_hours.toString(),
        max_lease_hours: params.max_lease_hours.toString(),
        initial_deposit_percentage: params.initial_deposit_percentage.value.toString(),
        min_deposit: params.min_deposit.toString()
      });
      return;
    } catch (error) {
      console.log("Factory not instantiated yet, proceeding...");
    }

    // Call Instantiate with parameters
    console.log("Calling Instantiate...");
    const tx = await mediaNodeFactory.Instantiate(
      100,        // creation_fee
      1,          // min_lease_hours
      10,         // max_lease_hours
      { value: 500000 },  // initial_deposit_percentage (50% = 500000 / 1000000)
      10          // min_deposit
    );

    console.log("Instantiate transaction hash:", tx.hash);
    await tx.wait();
    console.log("✅ Factory instantiated successfully!");

    // Verify the params
    const newParams = await mediaNodeFactory.getParams();
    console.log("New params:", {
      instantiator: newParams.instantiator,
      creation_fee: newParams.creation_fee.toString(),
      min_lease_hours: newParams.min_lease_hours.toString(),
      max_lease_hours: newParams.max_lease_hours.toString(),
      initial_deposit_percentage: newParams.initial_deposit_percentage.value.toString(),
      min_deposit: newParams.min_deposit.toString()
    });

  } catch (error) {
    console.error("Error instantiating factory:", error.message);
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
}); 