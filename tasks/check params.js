const hre = require("hardhat");

async function main() {
  const [owner] = await hre.ethers.getSigners();
  console.log("Testing with account:", owner.address);

  // Get the deployed factory contract
  const MediaNodeFactory = await hre.ethers.getContractAt("MediaNodeFactory", "0xe7f1725e7734ce288f8367e1bb143e90bb3f0512");
  const mediaNodeFactory = await MediaNodeFactory.attach("0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266");

  console.log("Factory address:", await mediaNodeFactory.getAddress());

  try {
    // Get the params to verify
    const params = await mediaNodeFactory.getParams();
    console.log(params);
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