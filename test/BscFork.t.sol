// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;
import {TestFhevm, TypedValue, EncryptedInput} from "@fhevm/forge/TestFhevm.sol";
import {ISettlement} from "../src/ConfidentialThresholdEngine.sol";
import {MockPriceOracle} from "./MockPriceOracle.sol";
import {AegisVault} from "../src/AegisVault.sol";
import {externalEuint64, euint64} from "@fhevm/solidity/lib/FHE.sol";

interface Wrapper {
    function confidentialTotalSupply() external view returns (euint64);
    function setOperator(address, uint48) external;
    function wrap(address, uint256) external;
    function confidentialBalanceOf(address) external view returns (euint64);
}

interface Underlying {
    function mint(address, uint256) external;
    function approve(address, uint256) external returns (bool);
}

contract BscForkTest is TestFhevm {
    Wrapper constant cash = Wrapper(0xbD875FBC6048461f703691793049Da082CeF9e78);
    Underlying constant usd = Underlying(0xF468c93b4F9c5Fc72698d0674B7C5c61ceD124DC);

    function testBscFlow() public {
        vm.skip(block.chainid != 97);
        emit log_named_uint("BSC fork block", block.number);
        Account memory owner = makeAccount("fresh-fork-wallet");
        // Initialize the local FHEVM before constructor and wrapping calls.
        encryptUint64(0, address(this), owner.addr);
        // Only the pre-fork aggregate supply is synthetic. Never assign user balances.
        forkUnknown(cash.confidentialTotalSupply(), uint64(1000000e6));
        MockPriceOracle feed = new MockPriceOracle();
        AegisVault app = new AegisVault(ISettlement(address(cash)), feed);
        vm.startPrank(owner.addr);
        usd.mint(owner.addr, 2000e6);
        usd.approve(address(cash), 2000e6);
        cash.wrap(owner.addr, 2000e6);
        cash.setOperator(address(app), uint48(block.timestamp + 900));
        vm.stopPrank();
        (externalEuint64 x, bytes memory proof) = encryptUint64(1000e6, address(app), owner.addr);
        vm.prank(owner.addr);
        app.seed(x, proof);
        assertEq(decrypt(cash.confidentialBalanceOf(owner.addr), address(cash), owner.key), 1000e6);
        TypedValue[] memory values = new TypedValue[](3);
        values[0] = tvUint64(500e6);
        values[1] = tvUint64(200e6);
        values[2] = tvUint64(600e6);
        EncryptedInput memory r = encryptValues(values, address(app), owner.addr);
        vm.prank(owner.addr);
        bytes32 id =
            app.openConfidentialPosition(r.externalEuint64At(0), r.externalEuint64At(1), r.externalEuint64At(2), r._ip);
        app.checkAndLiquidate(id);
        assertEq(decrypt(cash.confidentialBalanceOf(owner.addr), address(cash), owner.key), 700e6);
        vm.prank(owner.addr);
        feed.setPrice(550e6);
        app.checkAndLiquidate(id);
        assertEq(decrypt(cash.confidentialBalanceOf(owner.addr), address(cash), owner.key), 1000e6);
    }
}

import {PriceOracle} from "../src/PriceOracle.sol";

contract FeedForkTest is TestFhevm {
    function testNetworkFeed() public {
        vm.skip(block.chainid != 97);
        uint64 mark = new PriceOracle().price(address(this));
        emit log_named_uint("BNB/USD micro", mark);
        assertGt(mark, 0);
    }
}
