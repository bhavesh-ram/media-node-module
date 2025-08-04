// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.19;

import {Decimal} from "./lib/Math/Decimal.sol";
import { Clones } from "@openzeppelin/contracts/proxy/Clones.sol";
import {IMediaNodeFactoryEvents} from "./interfaces/IMediaNodeFactoryEvents.sol";
import {IMediaNodeFactoryErrors} from "./interfaces/IMediaNodeFactoryErrors.sol";
import {MediaNodeFactoryTypes} from "./types/MediaNodeFactoryTypes.sol";
import {IMediaNodeEvents} from "./interfaces/IMediaNodeEvents.sol";
import {DecimalMath} from "./lib/Math/Decimal.sol";
import {MediaNodeTypes} from "./types/MediaNodeTypes.sol";
import {IMediaNode} from "./interfaces/IMediaNode.sol";

contract MediaNodeFactory is IMediaNodeFactoryEvents, IMediaNodeFactoryErrors, IMediaNodeEvents {

    address public contractOwner;
    address public mediaNodeImplementation;
    bool private _instantiated;

    MediaNodeFactoryTypes.Params public params;

    mapping(uint256 => address) public mediaNodeOwnersMap;
    mapping(string => uint256) public mediaNodeUrlsMap;
    mapping(uint256 => address) public mediaNodeContractAddressesMap;

    uint256 public mediaNodeCount = 1;

    modifier onlyOwner() {
        require(
            msg.sender == contractOwner,
            IMediaNodeFactoryErrors.UnauthorizedAccess()
        );
        _;
    }

    modifier isNotInstantiated() {
        require(
            !_instantiated,
            IMediaNodeFactoryErrors.AlreadyInstantiated() 
        );
        _;
    }

    modifier isMediaNodeImplementationSet() {
        require(
            mediaNodeImplementation != address(0) && _instantiated,
            IMediaNodeFactoryErrors.MediaNodeImplementationNotSet()
        );
        _;
    }

    constructor(address _contractOwner) {
        contractOwner = _contractOwner;
        _instantiated = false;
    }

    function Instantiate(
        uint256 creation_fee,
        uint256 min_lease_hours,
        uint256 max_lease_hours,
        uint256 initial_deposit_percentage,
        uint256 min_deposit,
        address _mediaNodeImplementation
    ) external onlyOwner isNotInstantiated {
        if (_mediaNodeImplementation == address(0)) {
            revert IMediaNodeFactoryErrors.InvalidMediaNodeImplementation();
        }
        mediaNodeImplementation = _mediaNodeImplementation;

        if (creation_fee == 0) {
            revert IMediaNodeFactoryErrors.InvalidCreationFee(creation_fee);
        }
        if (min_lease_hours == 0) {
            revert IMediaNodeFactoryErrors.InvalidMinLeaseHours(min_lease_hours);
        }
        if (max_lease_hours == 0) {
            revert IMediaNodeFactoryErrors.InvalidMaxLeaseHours(max_lease_hours);
        }
        if (initial_deposit_percentage == 0 || initial_deposit_percentage > 100) {
            revert IMediaNodeFactoryErrors.InvalidInitialDepositPercentage(initial_deposit_percentage);
        }
        if (min_lease_hours > max_lease_hours) {
            revert IMediaNodeFactoryErrors.InvalidMinLeaseHours(min_lease_hours);
        }
        if (min_deposit == 0) {
            revert IMediaNodeFactoryErrors.InvalidMinDeposit(min_deposit);
        }

        params = MediaNodeFactoryTypes.Params({
            instantiator: msg.sender,
            creation_fee: creation_fee,
            min_lease_hours: min_lease_hours,
            max_lease_hours: max_lease_hours,
            initial_deposit_percentage: initial_deposit_percentage,
            min_deposit: min_deposit
        });

        _instantiated = true;

        emit MediaNodeFactoryInstantiated(params);
    }

    function registerMediaNode (
        MediaNodeFactoryTypes.NewMediaNodeRegistration calldata input
    ) public payable isMediaNodeImplementationSet {
        _validateRegistrationInput(input);
        _checkUrlExists(input.url);
        
        uint256 id = mediaNodeCount;
        MediaNodeTypes.MediaNodeStatus status = _determineStatus(msg.value);
        
        MediaNodeTypes.MediaNode memory nodeDetails = _createNodeDetails(input, id, status);
        
        address nodeAddress = _deployAndInitializeNode(nodeDetails);
        
        mediaNodeOwnersMap[id] = msg.sender;
        mediaNodeUrlsMap[input.url] = id;
        mediaNodeContractAddressesMap[id] = nodeAddress;
        mediaNodeCount++;
        
        _transferFunds(nodeAddress);
        
        _emitEvents(id, input, status, nodeDetails.deposits);
    }

    function _validateRegistrationInput(MediaNodeFactoryTypes.NewMediaNodeRegistration calldata input) private view {
        Decimal memory creation_fee_decimal = DecimalMath.fromNumber(params.creation_fee);
        Decimal memory amount_decimal = DecimalMath.fromNumber(msg.value);
        Decimal memory min_required_deposit = DecimalMath.mul(
            creation_fee_decimal, 
            DecimalMath.div(DecimalMath.fromNumber(params.initial_deposit_percentage), DecimalMath.fromNumber(100))
        );
        if (amount_decimal.value < min_required_deposit.value) {
            revert IMediaNodeFactoryErrors.InvalidDeposit(msg.value, DecimalMath.floor(min_required_deposit));
        }
        if (bytes(input.name).length == 0) {
            revert IMediaNodeFactoryErrors.InvalidName(input.name);
        }
        if (bytes(input.description).length == 0) {
            revert IMediaNodeFactoryErrors.InvalidDescription(input.description);
        }
        if (bytes(input.url).length == 0) {
            revert IMediaNodeFactoryErrors.InvalidUrl(input.url);
        }
        if (input.price_per_hour == 0) {
            revert IMediaNodeFactoryErrors.InvalidPricePerHour(input.price_per_hour);
        }
        if (input.hardware_specs.cpu == 0) {
            revert IMediaNodeFactoryErrors.InvalidCpu(input.hardware_specs.cpu);
        }
        if (input.hardware_specs.ram_in_gb == 0) {
            revert IMediaNodeFactoryErrors.InvalidRam(input.hardware_specs.ram_in_gb);
        }
        if (input.hardware_specs.storage_in_gb == 0) {
            revert IMediaNodeFactoryErrors.InvalidStorage(input.hardware_specs.storage_in_gb);
        }
    }

    function _checkUrlExists(string calldata url) private view {
        if (mediaNodeUrlsMap[url] != 0) {
            revert IMediaNodeFactoryErrors.UrlAlreadyExists(url);
        }
    }

    function _determineStatus(uint256 value) private view returns (MediaNodeTypes.MediaNodeStatus) {
        if (value >= params.creation_fee) {
            return MediaNodeTypes.MediaNodeStatus.ACTIVE;
        }
        return MediaNodeTypes.MediaNodeStatus.DEPOSIT;
    }

    function _createNodeDetails(
        MediaNodeFactoryTypes.NewMediaNodeRegistration calldata input,
        uint256 id,
        MediaNodeTypes.MediaNodeStatus status
    ) private view returns (MediaNodeTypes.MediaNode memory) {
        MediaNodeTypes.Deposit[] memory deposits = new MediaNodeTypes.Deposit[](1);
        deposits[0] = MediaNodeTypes.Deposit({
            amount: msg.value,
            sender: msg.sender
        });

        return MediaNodeTypes.MediaNode({
            id: id,
            price_per_hour: input.price_per_hour,
            name: input.name,
            description: input.description,
            url: input.url,
            hardware_specs: input.hardware_specs,
            status: status,
            owner: msg.sender,
            leased: false,
            created_at: block.timestamp,
            updated_at: block.timestamp,
            deposits: deposits
        });
    }

    function _deployAndInitializeNode(MediaNodeTypes.MediaNode memory nodeDetails) private returns (address) {
        address initiator = Clones.clone(mediaNodeImplementation);
        IMediaNode node = IMediaNode(initiator);
        node.initialize(nodeDetails, address(this));
        return initiator;
    }

    function _transferFunds(address nodeAddress) private {
        (bool success, ) = payable(nodeAddress).call{value: msg.value}("");
        if (!success) {
            revert IMediaNodeFactoryErrors.TransferFailed();
        }
    }

    function _emitEvents(
        uint256 id,
        MediaNodeFactoryTypes.NewMediaNodeRegistration calldata input,
        MediaNodeTypes.MediaNodeStatus status,
        MediaNodeTypes.Deposit[] memory deposits
    ) private {
        emit IMediaNodeFactoryEvents.MediaNodeRegistered(
            id,
            input.price_per_hour,
            input.name,
            input.description,
            input.url,
            msg.sender,
            status,
            deposits,
            block.timestamp,
            block.timestamp
        );
        emit IMediaNodeEvents.MediaNodeSpecs(
            input.hardware_specs.cpu,
            input.hardware_specs.ram_in_gb,
            input.hardware_specs.storage_in_gb
        );
    }

    function getParams() public view returns (MediaNodeFactoryTypes.Params memory) {
        return params;
    }
}

// ["1", "10", "bhavesh", "chillar vinay", "abc", ["2", "10", "20"]]
// 100,1,10,[10],10