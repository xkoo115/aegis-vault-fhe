# AegisVault

[Web app](https://aegis-vault-fhe.vercel.app/) · BNB Privacy Hackathon · Zama · xkoo115

> **Security notice** — MetaMask displayed a potential phishing or wallet-draining warning on this site. Do not connect or sign while the warning is active. The [review request for the original GitHub Pages origin](https://github.com/MetaMask/eth-phishing-detect/issues/325066) is open. Use the public receipt viewer without connecting. The tests ran from an isolated testnet account outside the hosted sites.

A treasury can set a private BNB stress threshold, settle a test debt without publishing a liquidation flag, and grant an auditor just one coverage predicate.

[BSC deployment record](DEPLOYMENT.md) · [Check the receipts without a wallet](https://aegis-vault-fhe.vercel.app/#receipts) · [Video walkthrough](https://aegis-vault-fhe.vercel.app/technical.mp4)

## Explore without a wallet

Choose 6, 12 or 24 Chainlink updates. Focus the price chart and use the arrow keys to inspect individual observations. Enter collateral, debt and a trigger price, then choose **Preview position**. The browser computes the loan limit, loan-to-value ratio and remaining collateral assuming the requested debt is funded. No transaction is created by the preview. Inputs stay in the current page and are not persisted.

## On-chain workflow after safety review

Open Wallet setup using the steps below. The reserve must be seeded before a loan can be paid. **A reserve contribution is a permanent donation of test tokens.** The application limits debt to half the actual collateral and to available liquidity. If the requested loan fails either check, the debt becomes zero. The borrower can reclaim deposited collateral through repayment and close.

Use an independent record on each side of the current Chainlink mark to compare checks. When BNB/USD is at or below the chosen threshold, the contract offsets debt against collateral and transfers the excess to the borrower. Otherwise it transfers encrypted zero. The oracle reads the [BSC testnet BNB/USD proxy](https://testnet.bscscan.com/address/0x2514895c72f50D8bd4B4F9b1110F0D6bD2c97526). The chart shows up to 24 available rounds. The contract refuses stale or invalid data. Manual repayment remains available.

The Audit portal offers two irreversible choices. Coverage discloses whether debt is positive and collateral is at least three times debt. Full access discloses the three handles in the grant transaction. Send the handles to the reader using an agreed channel. They must use the same engine and sign a permit. The public build uses the shared vault by default.

## Where this differs

[GhostLend](https://github.com/Himess/ghostlend) describes a one-bit liquidation reveal. [null402](https://www.zama.org/post/zama-at-the-pl-genesis-hackathon-the-winning-projects) explores private solvency checks. Here, settlement uses no public trigger result. The fixed audit predicate is delivered to an authorized reader separately. The position has same-asset collateral and debt. BNB is a voluntary risk signal. This model demonstrates protective netting, not a two-asset lending market. Next milestone is independent collateral pricing and a redeemable lender reserve with explicit loss accounting.

## Run locally

Use Node 22.12+ and Foundry 1.7.1. The generated web/contracts.json bundles the ABI and deployment bytecode. Rebuild it after changing contracts.

```sh
npm ci
forge soldeer install
npm run artifacts
npm test
npm run build
npm run preview
```

The default language is English. Change the language selector to use simplified or traditional Chinese, Japanese, Korean, Russian, French, German, Arabic, Italian, Spanish or Portuguese. Arabic switches the reading direction. Local storage remembers the locale. The default engine is pinned in web/deployment.json. The build contains no sample balances, trades, charts, prefilled financial inputs or fallback quote. Test cases live under test/.

## BSC testnet setup after safety review

1. Use a dedicated test wallet on chain 97 with [test BNB](https://www.bnbchain.org/en/testnet-faucet). Check every transaction in the wallet. No mainnet deployment is supported.
2. The shared testnet instance is listed in [DEPLOYMENT.md](DEPLOYMENT.md). Use the read-only receipt viewer to inspect the confirmed calls. The connected wallet path remains unverified. Do not accept a risk override. Only use the wallet setup steps below after the alert has been resolved.
3. Enter an amount in wallet setup. Mint [USDCMock](https://testnet.bscscan.com/address/0xF468c93b4F9c5Fc72698d0674B7C5c61ceD124DC), approve the wrapper for that amount, then wrap into [cUSDCMock](https://testnet.bscscan.com/address/0xbD875FBC6048461f703691793049Da082CeF9e78). These steps are public. Skip them if the wallet is funded.
4. Check the engine address and source before granting it 15 minutes of operator access to the entire test balance. Revoke the operator when finished. Trigger checks are permissionless, so an external keeper or a person must call them.
5. A confirmed transaction may have moved encrypted zero. Decrypt the current record to check the result. The relayer and coprocessor may take time to synchronize. Refresh the records before retrying any transaction.

Wallet mode uses the SDK BSC testnet preset. Optional VITE_RPC_URL and VITE_RELAYER_URL are public endpoints. If authentication is needed, use a private server-side proxy and point the browser at its public URL. Keep secrets out of frontend settings.

## Provenance and verification

The original application code is MIT licensed. Dependencies retain their licenses. Tooling follows the [Zama Foundry template](https://github.com/zama-ai/fhevm-foundry-template). The project uses [Zama Solidity and SDK](https://docs.zama.org/protocol), viem, Lucide, Vite and Fontsource. The two entries by xkoo115 share the ConfidentialThresholdEngine, test token double, wallet infrastructure, localization and parts of the interface. Their business contracts, markets, workflows and tests differ. AI assistance was used for implementation and documentation.

See [test evidence](VERIFICATION.md) and [privacy assumptions](THREAT-MODEL.md). These prototypes have no security audit. Use test assets only.
