# Specos Homebrew Tap

Homebrew casks for Specos apps. Every app here is signed with Developer ID, notarized by Apple, and updates itself with Sparkle.

## Install

Homebrew loads casks from a third-party tap only after you trust it:

```bash
brew tap specos-design/tap
brew trust --tap specos-design/tap
brew install --cask specos-design/tap/crate
```

| App | Cask | Requires |
| --- | --- | --- |
| Crate | `crate` | macOS 14 |
| Infinity Hub | `infinity-hub` | macOS 14 |
| Needle | `needle-app` | macOS 26 |
| Tacho | `tacho` | macOS 26 |

The Needle cask is `needle-app` because homebrew/core already has a `needle` formula.

## Updates

The apps update themselves with Sparkle, so the casks declare `auto_updates true`. Homebrew still upgrades one when the installed app is older than the cask, which only happens when Sparkle has not caught up yet.

The **Update casks** workflow reads each app's Sparkle feed every four hours. When a feed has a newer build, it downloads the ZIP, records its sha256, and commits the cask to `main`. **CI** runs `brew style` and `brew audit` on pull requests and on pushes that change a cask, and checks each app's signature, Gatekeeper assessment and notarization ticket.

`updates.specos.design` is a custom domain on the R2 bucket `specos-update`, behind Cloudflare Bot Fight Mode, which challenges requests from CI runners. Both workflows therefore read the feeds and ZIPs through the R2 API with a read-only token stored as the `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID` and `R2_SECRET_ACCESS_KEY` secrets. To set or rotate it, create an R2 API token with Object Read only on `specos-update`, then run:

```bash
./scripts/configure-r2-secrets.sh
```

## Adding an app

An app can join when it publishes Sparkle updates to `updates.specos.design` through Specos Workflows. Copy an existing cask and change the token, `url`, feed URL, `name`, `desc`, `depends_on macos`, `app` and `zap` paths, then run:

```bash
brew style Casks
brew audit --cask --online --strict specos-design/tap/<token>
```
