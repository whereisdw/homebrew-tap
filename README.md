# Dawon Labs Homebrew tap

Close your MacBook lid while Claude Code or Codex is working, and macOS puts the machine to sleep mid-turn. `caffeinate` stops idle sleep, not lid-closed sleep, and manual `pmset disablesleep 1` leaves your Mac awake in a bag if you forget to reset it. **Lidnight** (Apple Silicon, macOS 13+) keeps it awake only while agents work, then lets it sleep automatically.

```bash
brew install whereisdw/tap/lidnight
```

### Catches the three moments overnight runs stop

- **Closing the lid (even on battery):** stays awake while Claude Code, Codex, Kiro, Gemini CLI, or Antigravity run, sleeps 10 minutes after tasks finish, and cuts off at 10% battery or 45 °C (42 °C warning).
- **Approval waits:** flags every waiting session in the menu bar and lets you approve or reply from your phone over AES-GCM (`/remote/`, Pro; `rm -rf`, `git push`, and `sudo` stay Mac-only).
- **Limit stops and temporary service errors (Pro, opt-in):** continues stopped Claude Code or Codex sessions once per 5-hour or weekly limit reset (logged to `ResumeLedger`, with a Mac and phone alert if sending fails), and retries temporary Claude Code server or overload errors up to 3 times (1 / 5 / 15 min) over the session socket.

**Also in the same menu bar app:** live session status, 5-hour/weekly usage limits, a wake-up recap, and Mac CPU, memory, battery temperature, network, and temperature-based SMC fan control.

**Free vs. Pro, trial & pricing (Apple Silicon, macOS 13+; Intel Macs are not supported; closed-source, Apple-notarized DMG):** Open-lid keep-awake, session monitoring, and limit tracking are **free** (no admin password, no account). **Pro** adds closed-lid battery mode, phone alerts/approvals, opt-in limit-reset auto-resume, opt-in Claude Code error auto-retry, and SMC fan control (asks for an admin password once to install a removable privileged helper). Pro is a one-time license of **$9.99** (1 Mac) or **$14.99** (3 Macs, $5.00/Mac) with 1.x updates and a **14-day full refund**. Every download includes a **14 days or 5 closed-lid runs (10+ min)** Pro trial, no payment card required.

- Website & direct DMG: https://lidnight.app/en/?from=brew
- Pro pricing & 3-Mac pack: https://lidnight.app/en/buy/?from=brew

## What Lidnight Handles Overnight (v1.11.90)

1. **Closed-lid runs on battery** (10-min auto-sleep, 10% battery cutoff, 42°C/45°C heat guard):

![Lidnight v1.11.90 closed-lid awake menu bar and Power & protection settings](./assets/card-1-lid-closed.png)

2. **Approval waits & encrypted mobile browser `/remote/`** (destructive commands stay Mac-only):

![Lidnight v1.11.90 menu bar approval card and encrypted mobile /remote/ screen](./assets/card-2-approval-remote.png)

3. **Opt-in limit-reset auto-resume & Claude Code temporary error auto-retry**:

![Lidnight v1.11.90 Settings AI setup Behavior panel for limit-reset resume and service error retry](./assets/card-3-limit-resume-retry.png)

- Website: [lidnight.app](https://lidnight.app/en/?from=brew)
- Install: `brew install --cask whereisdw/tap/lidnight`

---

## Casks in this tap

| Cask | Install | What it does |
|---|---|---|
| `lidnight` | `brew install whereisdw/tap/lidnight` | Closed-lid keep-awake, AI session/limit monitor, encrypted phone approvals, opt-in limit-reset resume / error retry, and Mac resource/fan control |
| `lidnight-limits` | `brew install --cask whereisdw/tap/lidnight-limits` | Free, MIT open-source menu bar viewer for Claude Code and Codex 5-hour and weekly limits ([source](https://github.com/whereisdw/lidnight-limits)) |

## Updates & uninstall

Lidnight updates itself; `brew upgrade --cask lidnight` also works, and this tap is updated automatically on every release. Uninstalling via `brew uninstall --cask lidnight` restores macOS sleep (`pmset -a disablesleep 0`) and removes the privileged helper files.
