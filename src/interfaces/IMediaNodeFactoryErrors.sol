// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IMediaNodeFactoryErrors {
    error UnauthorizedAccess();
    error AlreadyInstantiated();
    error InvalidCreationFee(uint256 creation_fee);
    error InvalidMinDeposit(uint256 min_deposit);
    error InvalidMinLeaseHours(uint256 min_lease_hours);
    error InvalidMaxLeaseHours(uint256 max_lease_hours);
    error InvalidInitialDepositPercentage(uint256 initial_deposit_percentage);
    error UrlAlreadyExists(string url);
    error InvalidName(string name);
    error InvalidDescription(string description);
    error InvalidUrl(string url);
    error InvalidPricePerHour(uint256 price_per_hour);
    error InvalidCpu(uint256 cpu);
    error InvalidRam(uint256 ram_in_gb);
    error InvalidStorage(uint256 storage_in_gb);
    error InvalidId(uint256 id);
    error InvalidDeposit(uint256 deposit, uint256 min_required_deposit);
    error InvalidMediaNodeImplementation();
    error MediaNodeImplementationNotSet();
    error TransferFailed();
}