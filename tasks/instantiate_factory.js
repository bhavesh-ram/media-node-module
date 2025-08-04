const hre = require("hardhat");

async function main() {
  const [owner] = await hre.ethers.getSigners();
  console.log("Testing with account:", owner.address);

  // Get the deployed factory contract
  const MediaNodeFactory = await hre.ethers.getContractFactory("MediaNodeFactory");
  const mediaNodeFactory = await MediaNodeFactory.attach("0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266");

  console.log("Factory address:", await mediaNodeFactory.getAddress());

  try {
    // Call Instantiate with correct parameters
    // Note: initial_deposit_percentage should be a Decimal struct
    // For 50% = 0.5, we use 500000 (0.5 * 1e6)
    const tx = await mediaNodeFactory.Instantiate(
      100,        // creation_fee
      1,          // min_lease_hours
      10,         // max_lease_hours
      { value: 250000 },  // initial_deposit_percentage (25%)
      10          // min_deposit
    );

    console.log("Instantiate transaction hash:", tx.hash);
    await tx.wait();
    console.log("Instantiate successful!");

    // Get the params to verify
    const params = await mediaNodeFactory.getParams();
    console.log("Params:", {
      instantiator: params.instantiator,
      creation_fee: params.creation_fee.toString(),
      min_lease_hours: params.min_lease_hours.toString(),
      max_lease_hours: params.max_lease_hours.toString(),
      initial_deposit_percentage: params.initial_deposit_percentage.value.toString(),
      min_deposit: params.min_deposit.toString()
    });

  } catch (error) {
    console.error("Error calling Instantiate:", error.message);
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
}); 