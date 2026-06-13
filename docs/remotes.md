# Remote contract

> **Owned by the remote-architect. Audited by the exploit-reviewer.**
> Every RemoteEvent/RemoteFunction must appear here BEFORE it is implemented
> (constraints §1). This document is the source of truth — handlers are audited
> against it. Keep it in sync (docs-keeper).

## How to read this

Each remote gets one row. `Direction`: C→S / S→C / both. Prefer `RemoteEvent`;
justify any `OnServerInvoke`; never `OnClientInvoke`.

| Name | Location | Direction | Type | Arg types | Validation | Rate limit | Cooldown | Owner | Flags |
|---|---|---|---|---|---|---|---|---|---|
| _ExampleRemote_ | `ReplicatedStorage.Shared.Remotes` | C→S | RemoteEvent | `amount: number` | type=number, 1≤amount≤100 | 4/s | 0.25s | `ExampleRemoteHandler` | — |

**Flags:** `movement` (needs anti-cheat sanity), `user-text` (needs filtering),
`purchase` (needs monetization review).

## Validation checklist (every C→S remote)

- [ ] Type guard on every argument
- [ ] Range / finiteness guard
- [ ] Ownership / reachability check
- [ ] Rate limit
- [ ] Cooldown
- [ ] Server decides the outcome; result replicated back (no client authority)

_Replace the example row with your real remotes as the remote-architect designs them._
