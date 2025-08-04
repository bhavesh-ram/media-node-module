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
    
    MediaNodeTypes.Deposit[] public deposits;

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

    constructor() {}

    function initialize(MediaNodeTypes.MediaNode memory nodeDetails, address _MediaNodeFactoryAddress) external {
        require(MediaNodeFactoryAddress == address(0), "Already initialized");
        require(_MediaNodeFactoryAddress != address(0), "Invalid factory address");
        
        MediaNodeFactoryAddress = _MediaNodeFactoryAddress;
        node = nodeDetails;
        mediaNodeFactoryParams = MediaNodeFactory(MediaNodeFactoryAddress).getParams();
        
        deposits.push(MediaNodeTypes.Deposit({
            amount: nodeDetails.deposits[0].amount,
            sender: nodeDetails.deposits[0].sender
        }));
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
            revert IMediaNodeErrors.InvalidDepositAmount(msg.value, mediaNodeFactoryParams.min_deposit);
        }

        if (msg.value < mediaNodeFactoryParams.min_deposit) {
            revert IMediaNodeErrors.DepositAmountTooLow(msg.value, mediaNodeFactoryParams.min_deposit);
        }

        uint256 total_deposited_amount = 0;

        for (uint256 i=0;i< deposits.length; i++) {
            total_deposited_amount += deposits[i].amount;
        }

        total_deposited_amount += msg.value;

        if (total_deposited_amount >= mediaNodeFactoryParams.creation_fee) {
            node.status = MediaNodeTypes.MediaNodeStatus.ACTIVE;
        }

        MediaNodeTypes.Deposit memory deposit = MediaNodeTypes.Deposit({
            amount: msg.value,
            sender: msg.sender
        });

        deposits.push(deposit);

        node.updated_at = block.timestamp;

        emit IMediaNodeEvents.MediaNodeDeposited(
            node.id,
            msg.value,
            msg.sender,
            node.status
        );
    }

    function deleteMediaNode () public payable onlyOwner {
        if (node.leased) {
            revert IMediaNodeErrors.MediaNodeCurrentlyLeased();
        }

        if (node.status == MediaNodeTypes.MediaNodeStatus.DELETED) {
            revert IMediaNodeErrors.MediaNodeAlreadyDeleted();
        }

        for (uint256 i=0;i< deposits.length; i++) {
            uint256 amount = deposits[i].amount;
            (bool success, ) = payable(deposits[i].sender).call{value: amount}("");
            if (!success) {
                revert IMediaNodeErrors.RefundFailed();
            }
            delete deposits[i];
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
        MediaNodeTypes.MediaNode memory nodeWithDeposits = node;
        nodeWithDeposits.deposits = deposits;
        return nodeWithDeposits;
    }

    function getDepositsCount() public view returns (uint256) {
        return deposits.length;
    }

    function getDeposit(uint256 index) public view returns (MediaNodeTypes.Deposit memory) {
        require(index < deposits.length, "Deposit index out of bounds");
        return deposits[index];
    }

    receive() external payable {}
}