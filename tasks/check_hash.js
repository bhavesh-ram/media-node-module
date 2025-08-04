const { ethers } = require("hardhat");

async function main() {
  const txHash = "0xae254ff6489f1ea11134c5d8bab676e4e8f4b73ec7a0e1fa15206881a41a016e";
  const receipt = await ethers.provider.getTransactionReceipt(txHash);
  console.log(receipt.logs);
  // Load the contract ABI
  const contract = await ethers.getContractAt("MediaNodeFactory", "0xe7f1725e7734ce288f8367e1bb143e90bb3f0512");

  for (const log of receipt.logs) {
    try {
      const parsed = contract.interface.parseLog(log);
      console.log(`📢 Event: ${parsed.name}`);
      console.log(parsed.args);
    } catch (err) {
      // log is not from this contract
    }
  }
}

main();
