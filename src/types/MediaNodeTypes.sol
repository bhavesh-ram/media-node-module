// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Decimal} from "../lib/Math/Decimal.sol";

library MediaNodeTypes {
    struct MediaNode {
        uint256 id;
        address owner;
        uint256 price_per_hour;
        string name;
        string description;
        string url;
        bool leased;
        HardwareSpecs hardware_specs;
        Deposit[] deposits;
        MediaNodeStatus status;
        uint256 created_at;
        uint256 updated_at;
    }

    enum MediaNodeStatus {
        DEPOSIT,
        ACTIVE,
        DELETED
    }

    struct Deposit {
        Decimal amount;
        address sender;
    }

    struct HardwareSpecs {
        uint32 cpu;
        uint32 ram_in_gb;
        uint32 storage_in_gb;
    }

    struct UpdateMediaNodeInput {
        string id;
        uint256 price_per_hour;
        string name;
        string description;
        string url;
        uint32 cpu;
        uint32 ram_in_gb;
        uint32 storage_in_gb;
    }

    struct DepositMediaNodeInput {
        string id;
    }

    struct DeleteMediaNodeInput {
        string id;
    }

    struct GetMediaNodeInput {
        string id;
    }

    struct MediaNodeView {
        string id;
        address owner;
        uint256 price_per_hour;
        string name;
        string description;
        string url;
        bool leased;
        HardwareSpecs hardware_specs;
        MediaNodeStatus status;
        Deposit[] deposits;
        uint256 created_at;
        uint256 updated_at;
    }
}