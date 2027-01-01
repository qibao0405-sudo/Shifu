<div align="center">
  <img src="./fortune.svg" width="130" alt="Shifu's lucky cat holding a red envelope">
  <h1>Shifu · 拾福</h1>
  <p>Send a BNB or token red envelope to multiple recipients on BNB Smart Chain.</p>
  <p><a href="README.md">简体中文</a> · <b>English</b> · <a href="DEPLOY.md">Deployment</a> · <a href="SECURITY.md">Security</a></p>
</div>

> [!WARNING]
> BSC **mainnet only** (chain ID 56). Real assets, irreversible transactions. No independent security audit. Never send tokens directly to a packet contract or give the site a seed phrase or private key.

## What a packet does

Choose a list of friends or a public packet. A friends list is public on-chain, but only eligible addresses can claim. Anyone can claim a public packet, **even without the link**. Bots may get there first. Each address can claim once. Each payout is the remaining amount divided by the remaining number of shares, rounded down. The sender must request any refund after expiry.

- The V4 contract handles BNB, preset USDT / USDC and custom, standard, exact-transfer BEP-20 tokens. Check the chain, token contract and decimals. Metadata is not endorsement. Fees, rebasing or changing transfer restrictions may block claims or refunds.
- Token approval and funding are separate. Check and, if appropriate, revoke any residual allowance. Claims, refunds and gas sponsorship signatures do not require token approval.
- Everyone pays their own gas by default. Optionally, the organizer can sponsor eligible friends-only claims and refunds via a separate server wallet. Sending and token approvals still require BNB. A sponsorship is not a reservation or guarantee.
- Packet history is local to the device and wallet. Restore a sent packet using the original sending wallet and its successful transaction hash or code. Keep private links safe: lost sponsorship credentials cannot be reconstructed.
- Old V3 packets still support BNB. Switching to V4 does not migrate assets. Keep the old contract address.

## Run or review

Open `index.html` locally for a visual preview; no secrets are needed. Use an HTTPS origin and a wallet-enabled browser for wallet features. Deploy only the files listed in [DEPLOY.md](DEPLOY.md) to Cloudflare Pages. GitHub Pages cannot run the Worker.

The frontend bundles ethers, readable application logic and navigation in three inline scripts. `_worker.js` is the original bundled Worker, not its unbundled project. The V4 source and Standard JSON input are included; legacy V3 Solidity source is not. To compare the compiled V4 artifact with the page and Worker, run these commands in a disposable checkout with Node.js 22+:

```sh
npm install --no-save --ignore-scripts --package-lock=false solc@0.8.26
node verify.cjs
```

The check runs locally, never deploys and does not verify an on-chain address. Keep all private keys, authenticated RPC URLs and signed links out of the repository. Report sensitive issues privately; do not post secrets or operational details in public tickets.

Original project contributions: [MIT](LICENSE). Third-party components retain their own licenses and notices. See [NOTICE.txt](NOTICE.txt).
