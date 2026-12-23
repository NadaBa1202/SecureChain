// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract SecureChain {
    struct Product {
        string code;
        string name;
        string manufacturer;
        string origin;
        bool exists;
    }

    struct Step {
        string role;
        string actor;
        string place;
        uint256 date; // Unix time in seconds, sent by the server
    }

    address public owner; // the server's account
    mapping(string => Product) private products;
    mapping(string => Step[]) private steps;

    event ProductCreated(string code, string name);
    event StepAdded(string code, string role, uint256 date);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not authorized");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function createProduct(
        string calldata code,
        string calldata name,
        string calldata manufacturer,
        string calldata origin
    ) external onlyOwner {
        require(bytes(code).length > 0, "Empty code");
        require(!products[code].exists, "Product already exists");
        products[code] = Product(code, name, manufacturer, origin, true);
        emit ProductCreated(code, name);
    }

    function addStep(
        string calldata code,
        string calldata role,
        string calldata actor,
        string calldata place,
        uint256 date
    ) external onlyOwner {
        require(products[code].exists, "Unknown product");
        steps[code].push(Step(role, actor, place, date));
        emit StepAdded(code, role, date);
    }

    // Unknown code: returns a product with exists = false
    function getProduct(string calldata code) external view returns (Product memory) {
        return products[code];
    }

    function getSteps(string calldata code) external view returns (Step[] memory) {
        return steps[code];
    }
}