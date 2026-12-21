# AegisVault privacy and trust

## Protected data

External euint64 inputs are bound to the engine and sender through a Zama proof. Amounts and thresholds use six decimal places. Stored position handles are available to the owner and engine. The oracle price is public. The engine computes the comparison, debt offset and refund with ciphertexts. It never asks a keeper to decrypt an outcome. The encrypted aggregate collateral has no public decryption permission.

A coverage snapshot grants the reader a fixed Boolean answer. Full disclosure grants permanent access to the handles at that point in time. An unchanged threshold stays readable to a prior full reader. A reader can retain the result forever. A position owner may create repeated snapshots that reveal changes. The contract cannot revoke information.

## Failure modes

The oracle checks eight decimals, positive price, round consistency, and a maximum age of two hours. Stale prices stop automatic checks. The borrower can still repay. Submitters control check timing and can delay or censor transactions. No guaranteed execution time exists.

The settlement token is trusted to transfer either the whole amount or encrypted zero and to enforce its operator and ACL semantics. The reserve books actual transferred amounts. A rejected loan can leave collateral locked until a close. The same token secures and funds loans. There is no interest model, transferable lender share, bad-debt auction or mainnet protection. Anyone may add to the test reserve, which has no withdrawal function.

## Observable information and verification

The public can replay call order, review Solidity, compare receipt gas and events, and check the oracle or market window. The public cannot independently inspect a user's secret plaintext. Operators rely on the Zama coprocessor, gateway and KMS, token implementation, trusted wallet and frontend. A compromised endpoint, malicious extension, screenshots or an authorized reader can disclose inputs. Network metadata and timing, approval scope, wrapping, addresses and interactions are observable. No anonymity, universal constant gas, full MEV resistance or economic safety is promised. The frontend keeps SDK credentials in memory. Disconnecting reloads the page and does not revoke allowances. Explicitly revoke the token operator.
