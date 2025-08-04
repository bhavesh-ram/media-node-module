// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MediaNodeTypes} from "../types/MediaNodeTypes.sol";
import {Decimal} from "../lib/Math/Decimal.sol";

interface IMediaNodeEvents {
    event MediaNodeUpdated (
        uint256 id,
        uint256 price_per_hour,
        string name,
        string description,
        string url,
        MediaNodeTypes.HardwareSpecs hardware_specs,
        MediaNodeTypes.MediaNodeStatus status,
        uint256 created_at,
        uint256 updated_at
    );
    event MediaNodeSpecs (
        uint32 cpu,
        uint32 ram_in_gb,
        uint32 storage_in_gb
    );
    event MediaNodeDeposited (
        uint256 id,
        Decimal amount,
        address sender,
        MediaNodeTypes.MediaNodeStatus status
    );
    event MediaNodeDeleted (
        uint256 id,
        MediaNodeTypes.MediaNodeStatus status,
        uint256 created_at,
        uint256 updated_at
    );
}