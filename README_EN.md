<div align="center">
  <img src="./kitty.svg" width="130" alt="Shifu Kitty theme illustration">
  <h1>Shifu · 拾福</h1>
  <p>v5.0.1 · Kitty theme · BNB and token red envelopes on BNB Smart Chain.</p>
  <p><a href="README.md">简体中文</a> · <b>English</b> · <a href="DEPLOY.md">Deployment</a> · <a href="SECURITY.md">Security</a></p>
</div>

> [!WARNING]
> BSC **mainnet only** (chain ID 56). Real assets, irreversible transactions. No independent security audit. Never send tokens directly to a packet contract or give the site a seed phrase or private key.

## Updating from V5.0

Update the site only; no contract redeployment is required. Sponsorship is shared, not reserved. Closed packets no longer invite sharing. On connection, up to 12 recent outstanding local records are checked read-only. Refresh the refund list for a full check. Partial results are labeled. No automatic refunds or fallback payments.

## What a packet does

Choose a list of friends or a public packet. A friends list is public on-chain, but only eligible addresses can claim. A public packet without a passphrase can be claimed even without the link. Bots may get there first. Each address can claim once. The default split divides the remaining amount by the remaining number of shares, rounded down. The sender must request any refund after expiry.

V5 supports three optional features: variable shares using on-chain pseudorandomness (not suitable for high-value drawings), a claim passphrase, and a permanently public message up to 120 UTF-8 bytes. Use a new random passphrase and share it separately from the link. It cannot be recovered. Do not include it in the public message. A passphrase alone does not restrict the number of wallets per person.

- V4 and V5 handle BNB, preset USDT / USDC and custom, standard, exact-transfer BEP-20 tokens. Check the chain, token contract and decimals. Metadata is not endorsement. Fees, rebasing or changing transfer restrictions may block claims or refunds.
- Token approval and funding are separate. Check and, if appropriate, revoke any residual allowance. Claims, refunds and gas sponsorship signatures do not require token approval.
- Everyone pays their own gas by default. Optionally, the organizer can sponsor eligible friends-only claims and refunds via a separate server wallet. Sending and token approvals still require BNB. A sponsorship is not a reservation or guarantee.
- Packet history is local to the device and wallet. Restore a sent packet using the original sending wallet and its successful transaction hash or code. Keep private links safe: lost sponsorship credentials cannot be reconstructed.
- Keep your existing site origin, old addresses, packet codes and sponsorship links. V3 still handles BNB. Old packets remain on their original contracts. To create a packet with V5 features, load a verified matching V5 contract or deploy one. Updating GitHub or the website alone neither upgrades contracts nor migrates funds or allowances.

## Run or review

Open `index.html` locally for a visual preview; no secrets are needed. Use an HTTPS origin and a wallet-enabled browser for wallet features. Deploy only the files listed in [DEPLOY.md](DEPLOY.md) to Cloudflare Pages. GitHub Pages cannot run the Worker.

The frontend bundles ethers, application logic and navigation in three inline scripts. `_worker.js` is the bundled Worker. V4 and V5 sources and Standard JSON inputs are included; legacy V3 Solidity source is not. To verify the V5 artifact and V4 runtime against the site, run these commands in a disposable checkout with Node.js 22+:

```sh
npm install --no-save --ignore-scripts --package-lock=false solc@0.8.26
node verify.cjs
```

The check runs locally, never deploys and does not verify an on-chain address. Keep all private keys, authenticated RPC URLs and signed links out of the repository. Report sensitive issues privately; do not post secrets or operational details in public tickets.

Original project contributions: [MIT](LICENSE). The Kitty artwork, icons and branding are not covered by that license. Check permissions before publishing. See [NOTICE.txt](NOTICE.txt) for third-party notices.
