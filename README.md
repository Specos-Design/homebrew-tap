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
| NXPort | `nxport` | macOS 26 |
| Tacho | `tacho` | macOS 26 |

The Needle cask is `needle-app` because homebrew/core already has a `needle` formula.

## Updates

The apps update themselves with Sparkle, so the casks declare `auto_updates true`. Homebrew still upgrades one when the installed app is older than the cask, which only happens when Sparkle has not caught up yet.

The **Update casks** workflow reads each app's Sparkle feed every four hours. When a feed has a newer build, it downloads the ZIP, records its sha256, audits the cask (including Homebrew's Gatekeeper check), and commits it to `main`.

## Adding an app

An app can join when it publishes Sparkle updates to `updates.specos.design` through Specos Workflows. Copy an existing cask and change the token, `url`, feed URL, `name`, `desc`, `depends_on macos`, `app` and `zap` paths, then run:

```bash
brew style Casks
brew audit --cask --online --strict specos-design/tap/<token>
```
