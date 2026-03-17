# De.Fi Scanner — Manual Audit Note for GPASS (TENDAR_GPASS_FOUNDATION)

**Contract (BNB Chain):** [0x732de110387d7Ab0e421C789629e3C2B9d3DDD99](https://bscscan.com/token/0x732de110387d7Ab0e421C789629e3C2B9d3DDD99#code)  
**Source file:** `TENDAR_GPASS_FOUNDATION.sol`  
**Token:** GAMEPASS (GPASS) — LayerZero V2 Omnichain Fungible Token (OFT)

This note is for the De.Fi audit team to complete manual review. We request re-evaluation of two **High Risk** findings that we believe are **false positives** for this contract type.

---

## 1. ETH draining (High Risk)

**Scanner message:**  
"Contract permits native token draining in token transfers/approvals, risking unintended native token loss."

**Explanation — why this is expected and not a vulnerability:**

- This contract is a **LayerZero V2 OFT** (Omnichain Fungible Token). It implements the standard [LayerZero OFT pattern](https://layerzero.network/) for cross-chain token transfers.
- The only **payable** entrypoints are:
  - **`send(SendParam, MessagingFee, address)`** — Users call this to bridge GPASS to another chain. The `msg.value` (BNB on BNB Chain) is the **LayerZero cross-chain messaging fee**. It is passed directly to the LayerZero endpoint via `endpoint.send{ value: messageValue }(...)` and is **not retained** by the token contract. The contract does not hold or "drain" native tokens.
  - **`lzReceive(...)`** — Called by the **LayerZero endpoint only** when a cross-chain message is delivered. Any `msg.value` is part of the protocol's executor payment flow and is forwarded by the endpoint, not stored by this contract.
- There is **no `receive()` or `fallback()`**. Users cannot "send BNB to the token" except by calling `send()` with the exact fee amount; that amount is forwarded to the protocol.
- **Conclusion:** Native token (BNB) is accepted only to pay the LayerZero fee and is passed through to the official endpoint. This is **standard OFT behaviour**, not a drain or a vulnerability. We request that this finding be closed or downgraded for LayerZero V2 OFT implementations where `msg.value` is used solely for `endpoint.send{ value }`.

---

## 2. Fake Token Approval (High Risk)

**Scanner message:**  
"Users may lose native tokens when revoking fake tokens, leading to unintended asset loss."

**Explanation — why this is a false positive:**

- This contract uses **standard ERC20** behaviour for approvals:
  - **`approve(address spender, uint256 amount)`** — Standard EIP-20; only updates the allowance mapping. It does **not** accept or transfer native tokens (BNB). There is no `payable` on `approve`.
  - **`increaseAllowance(address spender, uint256 addedValue)`** and **`decreaseAllowance(address spender, uint256 subtractedValue)`** — Standard OpenZeppelin-style helpers; they only modify allowances and do not touch native tokens.
- There is **no custom "revoke" function** that interacts with BNB. Revoking approval is done by calling `approve(spender, 0)` or `decreaseAllowance`, which only update token allowance.
- **Conclusion:** The token implements standard ERC20 approval semantics. No code path in transfer/approval flows handles or transfers native tokens. We request that this finding be closed for this contract.

---

## Summary for audit team

| Finding              | Requested action | Reason |
|----------------------|------------------|--------|
| ETH draining         | Close / downgrade | Payable use is only for LZ fee passthrough; no retention of BNB by the token contract. |
| Fake Token Approval  | Close            | Standard ERC20 approve/increase/decrease allowance; no native token involvement. |

We are happy to provide further code references or a short call if needed. Thank you for the manual review.

— GPASS Team
