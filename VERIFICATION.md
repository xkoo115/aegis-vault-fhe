# Verification record

2026-12-21 · Foundry 1.7.1 · solc 0.8.27 · Zama Foundry 0.14.1 · Solidity library 0.14.9 · SDK 3.9.2

Run npm ci and forge soldeer install first. The testnet fork needs an archive-capable public RPC. Fork cases intentionally skip in the default local run.

```sh
forge test -vv
forge test --fork-url https://bsc-testnet-rpc.publicnode.com --fork-block-number 149721660 --match-contract '.*ForkTest' -vv
npm run build
```

The fork uses official USDCMock and cUSDCMock bytecode and the Foundry cleartext stack. Only the pre-existing encrypted aggregate supply is assigned a synthetic baseline so local arithmetic can run. No account balance is injected. Mint, approval, wrapping, operator consent and settlement run on the fork. This produces no public transaction. The separate [live test](DEPLOYMENT.md) used a local test-only signer, the Zama public relayer, and real BSC transactions. Sourcify returned a match for both contracts. Browser signing and BscScan source verification have not been demonstrated.

For the SDK test start a fresh isolated Anvil on localhost port 8545. Run the following only on that disposable local node. The first command mirrors the test FHEVM into Anvil. The JS test uses its corresponding gateway domain.

```sh
forge test --fork-url http://127.0.0.1:8545 --match-contract SDKTest
node test/sdk-check.mjs
```

Browser validation covers initial English with a Chinese browser locale, all 12 languages, Arabic RTL, preference persistence, all three main pages, missing-wallet handling and horizontal viewport overflow at 390 and 1440 px. Translation quality has not had a native-speaker review for every language.

## Reference feed in the complete fork test

Run the following with transaction isolation. Putting all the calls in one EVM transaction exceeds the handle depth limit. Isolating them reproduces the intended transaction boundaries without disabling the meter. The test uses the deployed Chainlink feed on the fork and checks two different lines, duplicate checks and manual closure.

```sh
forge test --isolate --fork-url https://bsc-testnet-rpc.publicnode.com --fork-block-number 149721660 --match-contract LiveReferenceCheck -vv
```

## Local benchmark

The meter resets immediately before each measured call. HCU includes a confidential token test double. Gas is measured with gasleft inside the test runner. These are matched local examples, not BSC receipts. State-dependent gas changes on subsequent calls. The suite checks measured calls against 20 million transaction HCU and 5 million maximum handle HCU.

11 local tests passed, including 256 randomized repayment examples. Two baseline fork tests passed, in addition to the isolated test above. One used a controlled fixture for both price outcomes and one read the actual BNB/USD feed. The deployed web bytecode uses PriceOracle. MockPriceOracle is confined to tests.

| Call | Gas | HCU | Max handle |
| --- | ---: | ---: | ---: |
| Open | 1,440,002 | 2,479,096 | 1,520,000 |
| First check above line | 716,150 | 1,655,160 | 2,161,000 |
| First check at line | 716,150 | 1,655,160 | 2,161,000 |

## Multi-transaction SDK integration

Start a fresh, disposable Anvil on loopback only. Use chain 31337 with the default local development accounts. In a second terminal run the commands below after installing dependencies. Stop and discard this Anvil instance afterwards.

```sh
forge build
forge test --fork-url http://127.0.0.1:8545 --match-contract SDKTest
node test/integration.mjs
```

The JS driver uses the Zama cleartext SDK and independent local transactions. It verifies that the node is Anvil on the local chain, then installs only two gas-metering callbacks at the Foundry VM address. These callbacks are required by the local arithmetic library and do nothing on Anvil. They do not supply prices, balances or comparison results. The cash contract is a test double. The driver reads cleartext results only from the disposable executor. The proof domain matches the local Foundry bootstrap configuration. These gas readings include fixture overhead, have no HCU interpretation, and can vary.

```text
PASS Cash · local block 2 · gas 808976
PASS MockPriceOracle · local block 3 · gas 172887
PASS AegisVault · local block 4 · gas 1835579
PASS mint · local block 5 · gas 250941
PASS approve · local block 6 · gas 43986
PASS seed · local block 7 · gas 1263885
PASS openConfidentialPosition · local block 8 · gas 2959751
PASS attestCoverage · local block 9 · gas 583994
PASS checkAndLiquidate · local block 10 · gas 1973577
PASS line / debt / collateral · local cleartext 600000000 / 180000000 / 600000000
PASS setPrice · local block 11 · gas 45185
PASS checkAndLiquidate · local block 12 · gas 2007961
PASS line / debt / collateral · local cleartext 600000000 / 0 / 0
PASS checkAndLiquidate · local block 13 · gas 1908461
PASS wallet after repeat · local cleartext 1000000000
```
