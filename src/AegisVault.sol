// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;
import {FHE, ebool, euint64, externalEuint64} from "@fhevm/solidity/lib/FHE.sol";
import {ConfidentialThresholdEngine, ISettlement} from "./ConfidentialThresholdEngine.sol";
import {IPrice} from "./PriceOracle.sol";

/// Same-asset credit sandbox. A public BNB price drives voluntary auto-repayment.
contract AegisVault is ConfidentialThresholdEngine {
    struct Position {
        euint64 line;
        euint64 debt;
        euint64 collateral;
    }
    mapping(bytes32 => Position) public positions;
    IPrice public immutable oracle;
    euint64 public locked;
    euint64 public reserve;

    constructor(ISettlement token, IPrice feed) ConfidentialThresholdEngine(token) {
        oracle = feed;
        locked = FHE.asEuint64(0);
        reserve = FHE.asEuint64(0);
        FHE.allowThis(locked);
        FHE.allowThis(reserve);
    }

    /// Irrecoverable test liquidity donation.
    function seed(externalEuint64 x, bytes calldata proof) external {
        _reserve(FHE.add(reserve, _pull(_input(x, proof))));
    }

    function _reserve(euint64 amount) private {
        reserve = amount;
        FHE.allowThis(reserve);
    }

    function _lock(euint64 amount) private {
        locked = amount;
        FHE.allowThis(locked);
    }

    function openConfidentialPosition(
        externalEuint64 deposit,
        externalEuint64 loan,
        externalEuint64 line,
        bytes calldata proof
    ) external returns (bytes32 id) {
        euint64 c = _pull(_input(deposit, proof));
        euint64 d = _input(loan, proof);
        // At most 50% LTV. Divide collateral, so an oversized loan cannot wrap.
        ebool ok = FHE.and(FHE.le(d, FHE.div(c, 2)), FHE.le(d, reserve));
        euint64 paid = _pay(msg.sender, _when(ok, d));
        _reserve(FHE.sub(reserve, paid));
        _lock(FHE.add(locked, c));
        id = _register();
        positions[id] =
            Position(_store(_input(line, proof), msg.sender), _store(paid, msg.sender), _store(c, msg.sender));
    }

    function addCollateral(bytes32 id, externalEuint64 amount, bytes calldata proof) external owned(id) {
        Position storage p = positions[id];
        euint64 received = _pull(_when(FHE.gt(p.collateral, 0), _input(amount, proof)));
        p.collateral = _store(FHE.add(p.collateral, received), msg.sender);
        _lock(FHE.add(locked, received));
    }

    function checkAndLiquidate(bytes32 id) external {
        address user = ownerOf[id];
        if (user == address(0)) revert UnknownRecord();
        Position storage p = positions[id];
        uint64 mark = oracle.price(user);
        ebool hit = _hit(mark, p.line, true);
        // Keep the debt portion as reserve and refund all remaining collateral.
        _settle(p, user, hit, _when(hit, p.debt));
        emit Checked(id, mark);
    }

    function repayAndClose(bytes32 id) external owned(id) {
        Position storage p = positions[id];
        euint64 received = _pull(p.debt);
        _settle(p, msg.sender, FHE.eq(received, p.debt), FHE.asEuint64(0));
        _reserve(FHE.add(reserve, received));
    }

    function _settle(Position storage p, address user, ebool ready, euint64 offset) private {
        euint64 refund = _pay(user, _when(ready, FHE.sub(p.collateral, offset)));
        _reserve(FHE.add(reserve, offset));
        euint64 released = FHE.add(offset, refund);
        _lock(FHE.sub(locked, released));
        p.collateral = _store(FHE.sub(p.collateral, released), user);
        p.debt = _store(FHE.select(ready, FHE.asEuint64(0), p.debt), user);
    }

    event SnapshotHandles(bytes32 indexed id, euint64 line, euint64 debt, euint64 collateral);

    function grantAuditorAccess(bytes32 id, address reader) external owned(id) {
        if (reader == address(0)) revert InvalidInput();
        Position storage p = positions[id];
        FHE.allow(p.line, reader);
        FHE.allow(p.debt, reader);
        FHE.allow(p.collateral, reader);
        emit AccessGranted(id, reader);
        emit SnapshotHandles(id, p.line, p.debt, p.collateral);
    }

    event CoverageSnapshot(bytes32 indexed id, address indexed reader, ebool result);

    // A fixed predicate avoids letting an auditor probe arbitrary ratios.
    function attestCoverage(bytes32 id, address reader) external owned(id) returns (ebool result) {
        if (reader == address(0)) revert InvalidInput();
        Position storage p = positions[id];
        result = FHE.and(FHE.gt(p.debt, 0), FHE.le(p.debt, FHE.div(p.collateral, 3)));
        FHE.allowThis(result);
        FHE.allow(result, reader);
        FHE.allow(result, msg.sender);
        emit CoverageSnapshot(id, reader, result);
    }
}
