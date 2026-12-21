// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

// Each judge controls a separate, public stress scenario.
import {IPrice} from "../src/PriceOracle.sol";

contract MockPriceOracle is IPrice {
    mapping(address => uint64) private marks;
    event PriceUpdated(address indexed user, uint64 price);

    function price(address user) external view returns (uint64) {
        return marks[user] == 0 ? 680e6 : marks[user];
    }

    function setPrice(uint64 value) external {
        require(value > 0 && value <= 2000e6, "out of range");
        marks[msg.sender] = value;
        emit PriceUpdated(msg.sender, value);
    }
}
