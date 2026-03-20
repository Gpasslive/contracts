# GPASS (TENDAR_GPASS_BASE) vs Stargate (STG) — Final Comparison

## Purpose

This document summarizes the final, scanner-friendly GPASS OFT design and how it compares to Stargate Token (STG), without emergency pause and with value taken from the STG pattern where applicable.

---

## STG token reference addresses

Used for comparison and scanner reference:

| Chain | STG contract address |
|-------|----------------------|
| **Ethereum** | `0xaf5191b0de278c7286d6c7cc6ab6bb8a73ba2cd6` |
| **Optimism** | `0x296f55f8fb28e498b858d0bcda06d955b2cb3f97` |
| **Polygon** | `0x2f6f07cdcf3588944bf4c42ac74ff24bf56e7590` |
| **BNB Chain (BSC)** | `0xb0d502e938ed5f4df2e681fe6e419ff29631d62b` ([bscscan](https://bscscan.com/address/0xb0d502e938ed5f4df2e681fe6e419ff29631d62b#code)) |

Ethereum (mainnet) was the primary reference for the comparison. For BNB Chain, both GPASS and STG are deployed; use STG BSC for like-for-like scanner comparison (e.g. De.Fi).

---

## Summary Table

| Aspect | STG (Ethereum) | GPASS (TENDAR_GPASS_BASE) |
|--------|-----------------|---------------------------|
| **Standard** | ERC20 + LayerZero v1 (OmnichainFungibleToken) | ERC20 + LayerZero V2 OFT |
| **Supply model** | One-time mint on main endpoint only | One-time mint at deployment only (constructor) |
| **Post-deploy mint** | No (only receive-mint on satellites) | **No** — removed to align with scanner expectations |
| **Supply cap** | 1B STG (fixed) | None — one-time mint amount set in constructor only |
| **Pause** | Yes (`pauseSendTokens`) | **No** — not implemented per product choice |
| **Ownership** | Can renounce (no-op override) | **Cannot renounce** — `renounceOwnership()` reverts |
| **Governance view** | `owner()` only | `governance()` + `owner()` (same address) |
| **Optional LZ admin** | setConfig, setSendVersion, setReceiveVersion | setEnforcedOptions, setPreCrime, setMsgInspector **disabled** (revert) |
| **Scanner / honeypot** | No warning in Trust Wallet | Design targets no “unlimited mint” / “renounced” flags |

**Anti-whale (scanner alignment):** GPASS has no transfer limits, max tx, or max wallet. Same as STG: unlimited number of transactions, and no anti-whale parameters that could be modified by owner. Rescan of the new base should show the same positive checks as STG on these two items.

---

## What We Adopted from STG

1. **Single initial supply**  
   Supply is created only at deployment (constructor). No ongoing `mint()` — avoids “additional issuance” / “unlimited mint” scanner warnings.

2. **Governance clarity**  
   `governance()` returns the same as `owner()` for a clear, public “who controls peers/delegate” view.

---

## What We Did Differently (Value-Add)

1. **Renounce disabled**  
   STG uses an empty `renounceOwnership()` override. GPASS **reverts** on `renounceOwnership()` with `GPASS_OwnershipNotRenounceable()`, so:
   - Ownership is never renounced.
   - Scanners that flag “renounced ownership” see an explicit, non-renounceable contract.

2. **No pause**  
   Per your requirement: no emergency pause. Keeps the contract simpler and avoids extra state/flags.

3. **LayerZero V2**  
   GPASS uses the current OFT (V2) with `OAppCore` (peers, delegate). STG is LayerZero v1.

4. **Optional LZ features disabled**  
   `setEnforcedOptions`, `setPreCrime`, `setMsgInspector` are overridden to revert (`GPASS_FeatureDisabled()`), reducing surface and making behavior predictable.

5. **Custom errors**  
   All GPASS-specific reverts use custom errors (gas-efficient and clear for audits/scanners).

---

## Contract Checklist (Final)

- [x] ERC20 standard + LayerZero V2 OFT
- [x] One-time supply at deployment (no post-deploy mint)
- [x] No supply cap (initial amount is whatever is passed in constructor)
- [x] No emergency pause
- [x] `renounceOwnership()` reverts (governance retained)
- [x] `governance()` view for owner address
- [x] Optional LZ admin functions disabled
- [x] Custom errors only (no string reverts for GPASS logic)
- [x] Zero-address checks on constructor args

---

## Deployment (Base Chain)

Constructor arguments:

- `_endpoint` — LayerZero V2 endpoint for the chain
- `_delegate` — Delegate address for the OApp
- `_initialOwner` — Owner (governance) address
- `_initialSupplyRecipient` — Receives the one-time mint
- `_initialSupplyAmount` — Amount to mint once at deployment (e.g. 1_000_000 * 10**18 for 1M tokens)

After deployment, supply is fixed; only transfers, burns, and cross-chain moves apply. Use satellite contracts on other chains with no mint capability.

---

## De.Fi scanner alerts (GPASS vs STG on BNB Chain)

De.Fi scanner may show **High Risk** for GPASS while STG on BSC does not. Beyond **Missing Liquidity** (which you are addressing), the other two high-severity items are:

| Alert | What it means | Why GPASS can be flagged |
|-------|----------------|---------------------------|
| **ETH draining** | Contract permits native token draining in token transfers/approvals. | LayerZero V2 OFT has **payable** `send()` and `lzReceive()`: users send BNB to pay cross-chain fees; the contract forwards that value to the endpoint. Scanners often flag any token contract that accepts `msg.value` as native token risk, even though the flow is intentional and the contract does not retain BNB. |
| **Fake Token Approval** | Users may lose native tokens when revoking fake tokens. | Generic heuristic about approve/revoke. GPASS uses standard ERC20 approve / increaseAllowance / decreaseAllowance. No special revoke that touches native tokens. False positive for standard ERC20. |
| **No interaction in 30 days** | Attention Required — contract inactivity. | Goes away once there is transfer/OFT activity. |

**Note:** The deployed contract on BNB is **TENDAR_GPASS_MAIN_V1** (with recovery manager). It has more surface (payable OFT, optional features) than **TENDAR_GPASS_BASE**. STG on BSC may use a different architecture or be whitelisted. For new deployments, **TENDAR_GPASS_BASE** / **TENDAR_GPASS_SATELLITE_BASE** are the scanner-oriented versions.
