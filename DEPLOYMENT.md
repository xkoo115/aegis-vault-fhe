# AegisVault on BSC Testnet

Chain 97 · 2026-12-21

## Deployment

| Contract | Address | Creation | Verification |
| --- | --- | --- | --- |
| PriceOracle | [0xAad9b8b9D9612C1544Ef9E9AC9BDDC4F8375A24b](https://testnet.bscscan.com/address/0xAad9b8b9D9612C1544Ef9E9AC9BDDC4F8375A24b) | [0xf3394a00e1…](https://testnet.bscscan.com/tx/0xf3394a00e1b04a82ee7a61b46869de3144a79a32aed4e0ddc96e288b51e113e7) | [Sourcify match](https://repo.sourcify.dev/97/0xAad9b8b9D9612C1544Ef9E9AC9BDDC4F8375A24b) |
| AegisVault | [0x3a0a4a0704cbe939f37Ab1AfBF1a7af45f967A54](https://testnet.bscscan.com/address/0x3a0a4a0704cbe939f37Ab1AfBF1a7af45f967A54) | [0x19a5bcb93e…](https://testnet.bscscan.com/tx/0x19a5bcb93e7299dd4f6a6d19977dc6525aeaa73ec71018c86b45f2506b487d75) | [Sourcify match](https://repo.sourcify.dev/97/0x3a0a4a0704cbe939f37Ab1AfBF1a7af45f967A54) |

## Live flow

Two independent encrypted positions were checked against the BNB/USD price feed. The test verified a zero payment above the line, settlement below it, replay prevention, top-up and close. A fixed coverage result was decrypted by the owner. A separate reader was checked against the on-chain ACL for the result and three private fields. There was no second wallet decryption.

The transaction receipts below are public. Personal decryption was performed by the test runner with a dedicated account and the Zama SDK. Readers can independently check public calls and events. Encrypted values are not disclosed in this report.

| Operation | Result | Block | Gas | Logs | Receipt |
| --- | --- | ---: | ---: | ---: | --- |
| USDCMock.mint | success | 149744281 | 52575 | 1 | [0x9a4da434b1…](https://testnet.bscscan.com/tx/0x9a4da434b15feb06ef7807b895f1228f5a44e89907cc4fa1431037883a42ec84) |
| USDCMock.approve | success | 149744287 | 46892 | 1 | [0xc495deb510…](https://testnet.bscscan.com/tx/0xc495deb5108b487e8ab0a529afb7a3777c53f68059470a176a0fa78e7733fa6e) |
| cUSDCMock.wrap | success | 149744294 | 374961 | 16 | [0x5f9c731110…](https://testnet.bscscan.com/tx/0x5f9c731110fec98b62dada25cf4a77124d75d2f043702609cdb2d66e22dfbdab) |
| A.operator-7 | success | 149744383 | 51210 | 1 | [0xe59b3ee2df…](https://testnet.bscscan.com/tx/0xe59b3ee2df6b70c6530026f733d3801f4b6dcbff181c1fbaa1cc1a68ef28848a) |
| A.reserve | success | 149744390 | 655156 | 18 | [0xc9a24debf5…](https://testnet.bscscan.com/tx/0xc9a24debf5a5584e0f435dc5b586e1c5d16f289b57e8e096563c7dad2aea050c) |
| A.openBelow | success | 149744408 | 1353985 | 48 | [0x6e11f7feb9…](https://testnet.bscscan.com/tx/0x6e11f7feb9c75ffd4c805c859e4d9ca662ade449f655cf010e8e2078bac0a717) |
| A.openAbove | success | 149744427 | 1336885 | 48 | [0x5c32255562…](https://testnet.bscscan.com/tx/0x5c32255562cec9a8d890c5f93c394529f8680f586d02baf76f7c87a4e82007a5) |
| A.checkHold | success | 149744460 | 821733 | 34 | [0x92f50af1cb…](https://testnet.bscscan.com/tx/0x92f50af1cbcd0c12673201a9c3e9affc203e5a6cde2676d61530115bfdf0aa15) |
| A.coverage | success | 149744484 | 223289 | 8 | [0x18778b0626…](https://testnet.bscscan.com/tx/0x18778b06262c918797b928e572aac18066557a4229dce5529c990218b8883067) |
| A.checkHit | success | 149744501 | 821733 | 34 | [0x942eb60e01…](https://testnet.bscscan.com/tx/0x942eb60e0102649e93863303cd39fdcceeb36e15880c5644611f4c1011d57b8e) |
| A.repeat | success | 149744527 | 821733 | 34 | [0xababe01b75…](https://testnet.bscscan.com/tx/0xababe01b75e35ceec1181571a58a43cbc6ba9e87476ce2b1a28c39158c44e2f0) |
| A.add | success | 149744563 | 759135 | 23 | [0xe69ab06ce7…](https://testnet.bscscan.com/tx/0xe69ab06ce75fb8ddb13a08f02c3cff6eefdc7c637ad2e50cc618aba73a74badd) |
| A.close | success | 149744588 | 1104027 | 47 | [0xf75167bef6…](https://testnet.bscscan.com/tx/0xf75167bef644b32079e19fc021aa3ceff3eac84c6f2dae6707fdf07eb7f49db6) |
| A.revoke-17 | success | 149744623 | 29262 | 1 | [0xb7c1bf9471…](https://testnet.bscscan.com/tx/0xb7c1bf94719c7725a98a6f99e36c1d255792cca929d20e9655faa64895311fa9) |

The two prototypes share one isolated test account and a single batch of wrapped test tokens. The wrapper allowance and both operator grants were checked after revocation. Gas is state dependent.

MetaMask flagged the hosted interfaces during earlier testing. Do not connect or sign while a warning is active. The above transactions used locally compiled source and a dedicated test runner. These results do not validate the MetaMask browser flow.

## Reproduce the public checks

Use the transaction links above, or open [the receipt viewer](https://aegis-vault-fhe.vercel.app/#receipts). The client reads a list of transaction hashes and expected destinations from web/deployment.json. It queries the live chain for receipt status and gas usage on demand. A dash means the check is unavailable or did not pass. The three token preparation transactions appear in both reports.

Sourcify reported `match` for creation and runtime, not `exact_match`. The build omits CBOR metadata. We also compared the local compiled bytecode, constructor inputs and on-chain runtime, accounting for immutable fields. Explorer links point to the public transactions. We do not claim a BscScan source verification badge.

## Observations

The first check on each side of the line used 821,733 gas and produced 34 logs at a feed value of $443.27916. The hold, settlement and repeat outcomes were checked through private decryption. These observations do not imply constant gas in other states.
