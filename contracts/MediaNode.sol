// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/utils/Strings.sol";

contract MediaNode {
    uint256 constant min_deposit = 10;
    uint256 constant required_deposit = 50;
    struct hardware_specs {
        uint32 cpu;
        uint32 ram_in_gb;
        uint32 storage_in_gb;
    }
    struct deposits {
        address depositer;
        uint256 amount;
    }
    struct Node {
        string id;
        address owner;
        uint256 price_per_hour;
        string name;
        string description;
        string url;
        bool leased;
        hardware_specs hardware_specs;
        deposits[] deposits;
    }
    mapping (uint256 => Node) MediaNodes;
    mapping (string => uint256) MediaNodesMap;
    uint256 MediaNodecount = 1;

    struct RegisterMediaNodeInput {
        string id;
        uint256 price_per_hour;
        string name;
        string description;
        string url;
        uint32 cpu;
        uint32 ram_in_gb;
        uint32 storage_in_gb;
    }

    struct NodeView {
        string id;
        address owner;
        uint256 price_per_hour;
        string name;
        string description;
        string url;
        bool leased;
        hardware_specs hardware_specs;
    }

    function registerMediaNode (
        RegisterMediaNodeInput calldata input
    ) public payable returns (Node memory) {
        for (uint256 i=0;i< MediaNodecount;i++) {
            require(
                keccak256(bytes(MediaNodes[i].id)) != keccak256(bytes(input.id)),
                'Media Node already exists with this id'
            );
            require(
                keccak256(bytes(MediaNodes[i].url)) != keccak256(bytes(input.url)),
                'Media Node already exists with this id'
            );
        }

        require(
            msg.value >= min_deposit && msg.value <= required_deposit,
            string(
                abi.encodePacked(
                    "Invalid deposit! deposit should be between ",
                    Strings.toString(min_deposit),
                    " and ",
                    Strings.toString(required_deposit)
                )
            )
        );

        uint256 nodeIndex = MediaNodecount;
        Node storage node = MediaNodes[nodeIndex];
        node.id = input.id;
        node.price_per_hour = input.price_per_hour;
        node.description = input.description;
        node.name = input.name;
        node.url = input.url;
        node.leased = false;
        node.owner = msg.sender;

        hardware_specs memory specs;
        specs.cpu = input.cpu;
        specs.ram_in_gb = input.ram_in_gb;
        specs.storage_in_gb = input.storage_in_gb;
        node.hardware_specs = specs;

        MediaNodesMap[input.id] = nodeIndex;

        deposits memory dep;
        dep.amount = msg.value;
        dep.depositer = msg.sender;
        node.deposits.push(dep);

        MediaNodecount++;

        return node;
    }

    function updateMediaNode (
        string calldata id,
        uint256 price_per_hour,
        string calldata name,
        string calldata description,
        uint32 cpu,
        uint32 ram_in_gb,
        uint32 storage_in_gb
    ) public returns (Node memory) {
        uint256 index = MediaNodesMap[id];
        require(
            index != 0, 
            string(abi.encodePacked('Not found Media node with the provided id ', id))
        );

        Node storage node = MediaNodes[index];
        require(
            node.owner == msg.sender,
            'Unauthorized access' 
        );

        if (price_per_hour != 0) {
            node.price_per_hour = price_per_hour;
        }

        if (bytes(name).length != 0) {
            node.name = name;
        }

        if (bytes(description).length != 0) {
            node.description = description;
        }

        if (cpu != 0) {
            node.hardware_specs.cpu = cpu;
        }

        if (ram_in_gb != 0) {
            node.hardware_specs.ram_in_gb = ram_in_gb;
        }

        if (storage_in_gb != 0) {
            node.hardware_specs.storage_in_gb = storage_in_gb;
        }

        return node;
    }

    function depositMediaNode (
        string calldata id
    ) public payable returns (string memory) {
        uint256 index = MediaNodesMap[id];
        require(
            index != 0, 
            string(abi.encodePacked('Not found Media node with the provided id ', id))
        );

        deposits[] storage total_deposits = MediaNodes[index].deposits;
        uint256 total_deposited_amount = 0;

        for (uint256 i=0;i< total_deposits.length; i++) {
            total_deposited_amount += total_deposits[i].amount;
        }
        
        require(
            msg.value + total_deposited_amount >= min_deposit && msg.value + total_deposited_amount <= required_deposit,
            string(abi.encodePacked('Invalid deposit! deposit should be between ', min_deposit, 'and', required_deposit))
        );

        Node storage node = MediaNodes[index];

        deposits memory dep;
        dep.amount = msg.value;
        dep.depositer = msg.sender;

        node.deposits.push(dep);

        MediaNodes[index] = node;

        return 'Deposit Success!';
    }

    function deleteMediaNode (
        string calldata id
    ) public payable returns (string memory) {
        uint256 index = MediaNodesMap[id];

        require(
            index != 0, 
            string(abi.encodePacked('Not found Media node with the provided id ', id))
        );

        Node storage node = MediaNodes[index];
        require(
            node.owner == msg.sender,
            'Unauthorized access' 
        );

        require(
            !node.leased,
            'Cannot delete, currently node is leased'
        );

        for (uint256 i=0;i< node.deposits.length; i++) {
            (bool success, ) = payable(node.deposits[i].depositer).call{value: node.deposits[i].amount}("");
            require(success, "Transfer failed.");
            delete node.deposits[i];
        }

        delete MediaNodes[index];
        delete MediaNodesMap[id];

        return 'Deleted Successfully!';
    }

    function getMediaNode(
        string calldata id
    ) public view returns (Node memory) {
        uint256 index = MediaNodesMap[id];
        return MediaNodes[index];
    }

    function getMediaNodes() public view returns (NodeView[] memory) {
        NodeView[] memory nodes = new NodeView[](MediaNodecount - 1);
        for (uint256 i = 1; i < MediaNodecount; i++) {
            Node storage n = MediaNodes[i];
            nodes[i-1] = NodeView(
                n.id, n.owner, n.price_per_hour, n.name, n.description, n.url, n.leased, n.hardware_specs
            );
        }
        return nodes;
    }

}
