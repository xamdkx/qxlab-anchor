# QxLabAnchor — onchain research-integrity anchor on Base

> Proof that a quant research lab never rewrote its own history.

**QxLabAnchor** is a minimal smart contract deployed on **Base mainnet** by
[qx-lab.com](https://qx-lab.com), an automated quantitative trading research lab.
Every day the lab computes a SHA‑256 hash of its research ledger — the strategy
verdicts, walk‑forward results, and live forward‑test stats — and **anchors that
hash onchain**. Anyone can later verify that a result the lab published on a given
day matches what was committed onchain at that timestamp. No silent edits, no
hindsight curve‑fitting in the record.

Trading research is drowning in unfalsifiable backtest screenshots. This is a tiny
step toward **verifiable provenance**: the numbers were committed before the outcome
was known, and the chain is the witness.

## Live on Base

| | |
|---|---|
| **Contract** | [`0x6823f319983CB9A291a2ecAfC5AB5715F65543b0`](https://basescan.org/address/0x6823f319983CB9A291a2ecAfC5AB5715F65543b0) |
| **Network** | Base (mainnet) |
| **Ops wallet** | [`0x283e1A2ee3720F7C96B20F1E73E3B22c44dD5Bc9`](https://basescan.org/address/0x283e1A2ee3720F7C96B20F1E73E3B22c44dD5Bc9) |
| **Builder Code** | `bc_147cqm5e` (Base attribution, verified in onchain calldata) |
| **Site** | [qx-lab.com](https://qx-lab.com) |

## How it works

```solidity
function anchor(bytes32 h, string calldata tag) external; // owner-only: commit a daily ledger hash
function attest(bytes32 h) external;                       // anyone: co-sign an anchored hash
mapping(bytes32 => uint256) public anchoredAt;             // hash  -> first-seen timestamp
mapping(string => bytes32)  public latest;                 // tag   -> latest anchored hash
```

1. **Anchor** — once per day the lab calls `anchor(hash, "research-ledger")`. The
   contract records the block timestamp the first time a hash is seen and updates
   the latest pointer for that tag. Events (`Anchored`) make the full history
   indexable.
2. **Attest** — any visitor can call `attest(hash)` to publicly co‑sign a hash they
   independently verified, building a web of third‑party attestations.
3. **Verify** — re‑hash a published ledger snapshot and check `anchoredAt(hash)` is
   non‑zero and predates the result. If it doesn't match, the lab edited history.

The full contract is [`QxLabAnchor.sol`](./QxLabAnchor.sol) (~30 lines, MIT). ABI in
[`abi.json`](./abi.json).

## Why Base

- **Cheap, frequent anchoring** — a daily write is fractions of a cent, so integrity
  doesn't cost more than it's worth.
- **Builder Code attribution** — anchors carry the `bc_147cqm5e` suffix in calldata,
  attributing the activity to the lab as a Base builder.
- **x402 paid attestation** — a companion endpoint (priced via Coinbase's
  [x402](https://www.x402.org/) HTTP‑payment standard at $0.10) lets third parties
  pay to have an attestation submitted on their behalf — a small experiment in
  monetizing onchain provenance.

## Verify an anchor yourself

```bash
# 1. hash any published ledger snapshot
sha256sum research_ledger_2026-06-13.json
# 2. read the contract on Base — anchoredAt(hash) should be a timestamp <= publish date
#    (via Basescan "Read Contract", or any web3 client against the address above)
```

---

Built by [qx-lab.com](https://qx-lab.com) on **Base** · contract MIT‑licensed · not financial advice.
