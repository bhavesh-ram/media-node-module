// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MediaNodeFactoryTypes} from "../types/MediaNodeFactoryTypes.sol";
import {MediaNodeTypes} from "../types/MediaNodeTypes.sol";

interface IMediaNodeFactoryEvents {
    event MediaNodeFactoryInstantiated(MediaNodeFactoryTypes.Params params);
    event MediaNodeRegistered(
        uint256 id,
        uint256 price_per_hour,
        string name,
        string description,
        string url,
        address owner,
        MediaNodeTypes.MediaNodeStatus status,
        MediaNodeTypes.Deposit[] deposits,
        uint256 created_at,
        uint256 updated_at
    );
}