// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IPrice {
    function price(address user) external view returns (uint64);
}

interface IAggregator {
    function decimals() external view returns (uint8);
    function latestRoundData() external view returns (uint80, int256, uint256, uint256, uint80);
}

/// BSC testnet BNB / USD. Never substitute a fallback price on failure.
contract PriceOracle is IPrice {
    IAggregator public constant source = IAggregator(0x2514895c72f50D8bd4B4F9b1110F0D6bD2c97526);

    function price(address) external view returns (uint64) {
        (uint80 round, int256 value,, uint256 updated, uint80 answered) = source.latestRoundData();
        require(source.decimals() == 8 && value >= 100 && uint256(value) / 100 <= type(uint64).max, "bad price");
        require(
            answered >= round && updated > 0 && updated <= block.timestamp && block.timestamp - updated <= 2 hours,
            "stale price"
        );
        return uint64(uint256(value) / 100);
    }
}
