# Dawon Labs Homebrew tap

```bash
brew install whereisdw/tap/lidnight
```

**Lidnight** keeps your MacBook awake while AI coding agents work, even with the lid closed on battery, and lets it sleep when the work finishes.

### Why Pro is worth paying for

- **Keep agents running with the lid closed (even on battery):** stays awake while Claude Code, Codex, Kiro, Gemini CLI, or Antigravity run, sleeps 10 minutes after tasks finish, and cuts off at 10% battery or 45°C.
- **Session status, limits, and phone approvals in one place:** see every active or waiting session and your 5-hour/weekly usage limits in the menu bar, approve or reply from your phone over AES-GCM (`/remote/`), and read a recap when you open the lid.
- **Mac resources and thermal control alongside your runs:** watch CPU, memory, battery temperature, and network activity from the same menu bar app, with per-temperature SMC fan control.

**Pricing & trial (Apple Silicon, macOS 13+, Apple-notarized):** Open-lid monitoring and limit tracking are **free** (no admin password, no account). **Pro** is a one-time payment of **$9.99** (1 Mac) or **$14.99** (3 Macs, $5.00/Mac) with 1.x updates and a **14-day full refund**. Every download includes a **14 days or 5 closed-lid runs (10+ min)** Pro trial, no payment card required.

- Website & direct DMG: https://lidnight.app/en/?from=brew
- Pro pricing & 3-Mac pack: https://lidnight.app/en/buy/?from=brew

---

## Casks in this tap

| Cask | Install | What it does |
|---|---|---|
| `lidnight` | `brew install whereisdw/tap/lidnight` | Closed-lid keep-awake, AI session/limit monitor, encrypted phone approvals, and Mac resource/fan control |
| `lidnight-limits` | `brew install --cask whereisdw/tap/lidnight-limits` | Free, open-source menu bar viewer for Claude Code and Codex 5-hour and weekly limits |

Lidnight updates itself; `brew upgrade --cask lidnight` also works. This tap is updated automatically on every release.
