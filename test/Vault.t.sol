// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;
import {Fixture, Cash} from "./Fixture.sol";
import {MockPriceOracle} from "./MockPriceOracle.sol";
import {AegisVault} from "../src/AegisVault.sol";
import {ebool, euint64, externalEuint64} from "@fhevm/solidity/lib/FHE.sol";
import {EncryptedInput} from "@fhevm/forge/LibEncryptedInput.sol";
import {TypedValue} from "@fhevm/forge/TypedValue.sol";

contract VaultTest is Fixture {
    AegisVault vault;
    MockPriceOracle feed;

    function setUp() public override {
        super.setUp();
        cash = new Cash();
        feed = new MockPriceOracle();
        vault = new AegisVault(cash, feed);
        init(address(vault));
        (address u, address v) = (alice.addr, address(vault));
        (externalEuint64 x, bytes memory proof) = encryptUint64(1000e6, v, u);
        vm.prank(u);
        vault.seed(x, proof);
    }

    function open(uint64 c, uint64 d) internal returns (bytes32) {
        TypedValue[] memory values = new TypedValue[](3);
        values[0] = tvUint64(c);
        values[1] = tvUint64(d);
        values[2] = tvUint64(600e6);
        EncryptedInput memory r = encryptValues(values, address(vault), alice.addr);
        resetHCU();
        vm.prank(alice.addr);
        uint256 start = gasleft();
        bytes32 id = vault.openConfidentialPosition(
            r.externalEuint64At(0), r.externalEuint64At(1), r.externalEuint64At(2), r._ip
        );
        report(start);
        return id;
    }

    function check(uint64 mark) internal returns (bytes32 id) {
        id = open(500e6, 200e6);
        vm.prank(alice.addr);
        feed.setPrice(mark);
        uint256 n = cash.sends();
        resetHCU();
        uint256 start = gasleft();
        vault.checkAndLiquidate(id);
        report(start);
        assertEq(cash.sends(), n + 1);
    }

    function testAbove() public {
        check(601e6);
        assertEq(wallet(), 3700e6);
    }

    function testAtLine() public {
        bytes32 id = check(600e6);
        assertEq(wallet(), 4000e6);
        vault.checkAndLiquidate(id);
        assertEq(wallet(), 4000e6);
    }

    function testBelow() public {
        check(550e6);
        assertEq(wallet(), 4000e6);
    }

    function testOversizedDebt() public {
        bytes32 id = open(500e6, type(uint64).max);
        assertEq(wallet(), 3500e6);
        vm.prank(alice.addr);
        vault.repayAndClose(id);
        assertEq(wallet(), 4000e6);
    }

    function testInsufficientDeposit() public {
        open(5001e6, 200e6);
        assertEq(wallet(), 4000e6);
    }

    function testTopupRepay() public {
        bytes32 id = open(500e6, 200e6);
        (externalEuint64 x, bytes memory p) = encryptUint64(70e6, address(vault), alice.addr);
        vm.prank(alice.addr);
        vault.addCollateral(id, x, p);
        assertEq(wallet(), 3630e6);
        vm.prank(alice.addr);
        vault.repayAndClose(id);
        assertEq(wallet(), 4000e6);
        vault.checkAndLiquidate(id);
        assertEq(wallet(), 4000e6);
    }

    function testACL() public {
        bytes32 id = open(500e6, 200e6);
        vm.expectRevert();
        vault.grantAuditorAccess(id, reader.addr);
        vm.expectRevert();
        vault.repayAndClose(id);
        vm.prank(alice.addr);
        vault.grantAuditorAccess(id, reader.addr);
        (euint64 line,,) = vault.positions(id);
        assertEq(decrypt(line, address(vault), reader.key), 600e6);
    }

    function testCoverage() public {
        bytes32 id = open(600e6, 200e6);
        vm.expectRevert();
        vault.attestCoverage(id, reader.addr);
        vm.prank(alice.addr);
        ebool result = vault.attestCoverage(id, reader.addr);
        assertTrue(decrypt(result, address(vault), reader.key));
        (euint64 line,,) = vault.positions(id);
        assertFalse(cash.permitted(line, reader.addr));
    }

    function testLowCoverage() public {
        bytes32 id = open(599e6, 200e6);
        vm.prank(alice.addr);
        ebool result = vault.attestCoverage(id, reader.addr);
        assertFalse(decrypt(result, address(vault), reader.key));
    }

    function testFuzzNetting(uint32 raw, uint32 requested) public {
        uint64 c = uint64(raw) % 2000000001;
        bytes32 id = open(c, uint64(requested));
        vm.prank(alice.addr);
        feed.setPrice(550e6);
        vault.checkAndLiquidate(id);
        assertEq(wallet(), 4000e6);
    }
}
