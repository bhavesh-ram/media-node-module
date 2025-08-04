// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IMediaNode} from "./interfaces/IMediaNode.sol";
import {IMediaNodeErrors} from "./interfaces/IMediaNodeErrors.sol";
import {MediaNodeTypes} from "./types/MediaNodeTypes.sol";
import {DecimalMath, Decimal} from "./lib/Math/Decimal.sol";
import {MediaNodeFactory} from "./MediaNodeFactory.sol";
import {MediaNodeFactoryTypes} from "./types/MediaNodeFactoryTypes.sol";
import {IMediaNodeEvents} from "./interfaces/IMediaNodeEvents.sol";

contract MediaNode is IMediaNode, IMediaNodeErrors, IMediaNodeEvents {
    MediaNodeTypes.MediaNode public node;
    MediaNodeFactoryTypes.Params public mediaNodeFactoryParams;

    address public MediaNodeFactoryAddress;

    modifier onlyOwner() {
        require(
            msg.sender == node.owner,
            IMediaNodeErrors.UnauthorizedAccess()
        );
        _;
    }

    modifier isFactoryInitialized() {
        require(
            msg.sender == MediaNodeFactoryAddress,
            IMediaNodeErrors.InvalidMediaNodeFactoryAddress(MediaNodeFactoryAddress)
        );
        _;
    }

    constructor() {
        // Empty constructor for cloning
    }

    function initialize(MediaNodeTypes.MediaNode memory nodeDetails, address _MediaNodeFactoryAddress) external {
        // Only allow initialization once
        require(MediaNodeFactoryAddress == address(0), "Already initialized");
        require(_MediaNodeFactoryAddress != address(0), "Invalid factory address");
        
        MediaNodeFactoryAddress = _MediaNodeFactoryAddress;
        node = nodeDetails;
        mediaNodeFactoryParams = MediaNodeFactory(MediaNodeFactoryAddress).getParams();
    }

    function updateMediaNode (MediaNodeTypes.UpdateMediaNodeInput calldata input) external onlyOwner {
        if (input.price_per_hour != 0) {
            node.price_per_hour = input.price_per_hour;
        }
        if (bytes(input.name).length != 0) {
            node.name = input.name;
        }
        if (bytes(input.description).length != 0) {
            node.description = input.description;
        }
        if (input.cpu != 0) {
            node.hardware_specs.cpu = input.cpu;
        }
        if (input.ram_in_gb != 0) {
            node.hardware_specs.ram_in_gb = input.ram_in_gb;
        }
        if (input.storage_in_gb != 0) {
            node.hardware_specs.storage_in_gb = input.storage_in_gb;
        }
        node.updated_at = block.timestamp;

        emit IMediaNodeEvents.MediaNodeUpdated(
            node.id,
            node.price_per_hour,
            node.name,
            node.description,
            node.url,
            node.hardware_specs,
            node.status,
            node.created_at,
            node.updated_at
        );
    }

    function depositMediaNode () public payable {
        if (msg.value == 0) {
            revert IMediaNodeErrors.InvalidDepositAmount(msg.value);
        }

        if (msg.value < mediaNodeFactoryParams.min_deposit) {
            revert IMediaNodeErrors.DepositAmountTooLow(msg.value);
        }

        MediaNodeTypes.Deposit[] memory total_deposits = node.deposits;
        Decimal memory total_deposited_amount = DecimalMath.fromNumber(0);

        for (uint256 i=0;i< total_deposits.length; i++) {
            total_deposited_amount = DecimalMath.add(total_deposited_amount, total_deposits[i].amount);
        }

        total_deposited_amount = DecimalMath.add(total_deposited_amount, DecimalMath.fromNumber(msg.value));

        if (DecimalMath.gt(total_deposited_amount, DecimalMath.fromNumber(mediaNodeFactoryParams.creation_fee)) || total_deposited_amount.value == mediaNodeFactoryParams.creation_fee) {
            node.status = MediaNodeTypes.MediaNodeStatus.ACTIVE;
        }

        MediaNodeTypes.Deposit memory deposit = MediaNodeTypes.Deposit({
            amount: DecimalMath.fromNumber(msg.value),
            sender: msg.sender
        });

        node.deposits.push(deposit);

        node.updated_at = block.timestamp;

        emit IMediaNodeEvents.MediaNodeDeposited(
            node.id,
            DecimalMath.fromNumber(msg.value),
            msg.sender,
            node.status
        );
    }

    function deleteMediaNode () public payable onlyOwner {
        if (node.leased) {
            revert IMediaNodeErrors.MediaNodeCurrentlyLeased();
        }

        for (uint256 i=0;i< node.deposits.length; i++) {
            uint256 amount = node.deposits[i].amount.value;
            (bool success, ) = payable(node.deposits[i].sender).call{value: amount}("");
            if (!success) {
                revert IMediaNodeErrors.RefundFailed();
            }
            delete node.deposits[i];
        }

        node.status = MediaNodeTypes.MediaNodeStatus.DELETED;
        node.updated_at = block.timestamp;

        emit IMediaNodeEvents.MediaNodeDeleted(
            node.id,
            node.status,
            node.created_at,
            node.updated_at
        );
    }

    function getMediaNodeDetails() public view returns (MediaNodeTypes.MediaNode memory) {
        return node;
    }
}