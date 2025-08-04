// scripts/instantiate_and_get_params.js
const hre = require("hardhat");

async function main() {
  const [owner] = await hre.ethers.getSigners();
  console.log("Instantiating factory and getting params with account:", owner.address);

  try {
    // Get the deployed factory contract
    const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
    const mediaNodeFactory = await MediaNodeFactory.attach("0xf39fd6e51aad88f6f4ce6ab8827279cfffb92266");

    console.log("Factory address:", await mediaNodeFactory.getAddress());

    // Check if already instantiated by checking the _instantiated flag
    let isInstantiated = false;
    try {
      // Try to get params - if it fails or returns empty data, it's not instantiated
      const params = await mediaNodeFactory.getParams();
      
      // Check if the instantiator address is non-zero (indicates proper instantiation)
      if (params.instantiator !== "0x0000000000000000000000000000000000000000") {
        console.log("✅ Factory is already instantiated!");
        console.log("Current params:", {
          instantiator: params.instantiator,
          creation_fee: params.creation_fee.toString(),
          min_lease_hours: params.min_lease_hours.toString(),
          max_lease_hours: params.max_lease_hours.toString(),
          initial_deposit_percentage: params.initial_deposit_percentage.value.toString(),
          min_deposit: params.min_deposit.toString()
        });
        isInstantiated = true;
      } else {
        console.log("Factory appears to be deployed but not instantiated (instantiator is zero address)");
      }
    } catch (error) {
      console.log("Factory not instantiated yet (getParams failed):", error.message);
    }

    // If not instantiated, instantiate it
    if (!isInstantiated) {
      console.log("Calling Instantiate...");
      
      // Create the Decimal struct for initial_deposit_percentage (50% = 0.5)
      const initialDepositPercentage = {
        value: hre.ethers.parseUnits("0.5", 18) // 50% as a decimal with 18 decimals
      };
      
      const tx = await mediaNodeFactory.Instantiate(
        100,        // creation_fee
        1,          // min_lease_hours
        10,         // max_lease_hours
        initialDepositPercentage,  // initial_deposit_percentage (50%)
        10          // min_deposit
      );

      console.log("Instantiate transaction hash:", tx.hash);
      await tx.wait();
      console.log("✅ Factory instantiated successfully!");

      // Wait a moment for the transaction to be processed
      await new Promise(resolve => setTimeout(resolve, 2000));

      // Get the new params after instantiation
      const newParams = await mediaNodeFactory.getParams();
      console.log("New params after instantiation:", {
        instantiator: newParams.instantiator,
        creation_fee: newParams.creation_fee.toString(),
        min_lease_hours: newParams.min_lease_hours.toString(),
        max_lease_hours: newParams.max_lease_hours.toString(),
        initial_deposit_percentage: newParams.initial_deposit_percentage.value.toString(),
        min_deposit: newParams.min_deposit.toString()
      });
    }

    // Additional parameter verification
    console.log("\n📋 Final Parameter Summary:");
    const finalParams = await mediaNodeFactory.getParams();
    console.log({
      instantiator: finalParams.instantiator,
      creation_fee: finalParams.creation_fee.toString(),
      min_lease_hours: finalParams.min_lease_hours.toString(),
      max_lease_hours: finalParams.max_lease_hours.toString(),
      initial_deposit_percentage: finalParams.initial_deposit_percentage.value.toString(),
      min_deposit: finalParams.min_deposit.toString()
    });

  } catch (error) {
    console.error("Error in instantiate and get params:", error.message);
    
    // Additional debugging information
    if (error.message.includes("could not decode result data")) {
      console.log("\n🔍 Debugging Info:");
      console.log("This error typically occurs when:");
      console.log("1. The contract is not properly instantiated");
      console.log("2. The params struct contains uninitialized values");
      console.log("3. There's a mismatch in the expected return data structure");
      console.log("\nTry running the instantiate script first to properly initialize the contract.");
    }
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
}); 