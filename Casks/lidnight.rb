# typed: strict
# frozen_string_literal: true

cask "lidnight" do
  version "1.11.107"
  sha256 "4e44613aa6007224b09e883db321b6a1f40e49d41c0f4819564832c8e1ca55a9"

  url "https://lidnight.app/download/Lidnight-#{version}.dmg"
  name "Lidnight"
  desc "Menu bar monitor for AI coding agents with lid-closed MacBook keep-awake"
  homepage "https://lidnight.app/"

  livecheck do
    url "https://lidnight.app/version.json"
    strategy :json do |json|
      json["version"]
    end
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :ventura

  app "Lidnight.app"

  # Passwordless `brew upgrade` + FM-68 legacy migration bridge (first public release: 1.11.97;
  # 1.11.95/1.11.96 were never published):
  # - From 1.11.97 onward, `uninstall_preflight_steps` and `uninstall` NEVER invoke `sudo`
  #   and NEVER delete the optional privileged helper, so `NONINTERACTIVE=1 brew upgrade`
  #   completes without any admin password prompt and preserves all 4 helper files in place.
  # - When `uninstall quit: "app.lidnight.Lidnight"` quits a running app, Lidnight's own
  #   `applicationWillTerminate` calls the NOPASSWD `lidnight-power lid-off` helper safely.
  # - Legacy bridge: Homebrew runs the *old* installed cask's `uninstall` during an upgrade.
  #   Customers upgrading once from <=1.11.94 (which still snapshotted & deleted the helper
  #   with `sudo`, so that one upgrade can still ask for the admin password) have `{{temp}}/lidnight-power` + `{{temp}}/sudoers.lidnight` populated by
  #   the old cask; the guarded `postflight_steps` block below restores them in that same
  #   session. On 1.11.97 -> later upgrades and fresh installs, those temp files do not exist so
  #   zero `sudo` commands execute.
  # - Full helper removal (requiring `sudo`) lives in `zap` (`brew uninstall --zap lidnight`)
  #   or inside the app (Settings > Power > Permissions > Remove).
  postflight_steps do
    if_path_exists "lidnight-power", base: :temp do
      if_path_exists "sudoers.lidnight", base: :temp do
        run "/usr/sbin/visudo",
            args: ["-cf", "{{temp}}/sudoers.lidnight"],
            sudo: true
        run "/usr/bin/install",
            args: ["-d", "-o", "root", "-g", "wheel", "-m", "755", "/Library/PrivilegedHelperTools"],
            sudo: true
        run "/usr/bin/install",
            args: [
              "-o", "root", "-g", "wheel", "-m", "755",
              "{{temp}}/lidnight-power", "/Library/PrivilegedHelperTools/lidnight-power"
            ],
            sudo: true
        if_path_exists "lidnight-smc", base: :temp do
          run "/usr/bin/install",
              args: [
                "-o", "root", "-g", "wheel", "-m", "755",
                "{{temp}}/lidnight-smc", "/Library/PrivilegedHelperTools/lidnight-smc"
              ],
              sudo: true
        end
        if_path_exists "app.lidnight.reset-sleep.plist", base: :temp do
          run "/usr/bin/install",
              args: [
                "-o", "root", "-g", "wheel", "-m", "644",
                "{{temp}}/app.lidnight.reset-sleep.plist",
                "/Library/LaunchDaemons/app.lidnight.reset-sleep.plist"
              ],
              sudo: true
        end
        run "/usr/bin/install",
            args: [
              "-o", "root", "-g", "wheel", "-m", "440",
              "{{temp}}/sudoers.lidnight", "/etc/sudoers.d/lidnight"
            ],
            sudo: true
      end
    end
    # P1(1.11.95): 업그레이드 직전 Lidnight 가 실행 중이었다면(was-running) 새 버전 설치 뒤 바로 다시 실행(비-sudo).
    # 신규 brew install 에는 was-running 이 없어 자동으로 창을 띄우지 않는다.
    if_path_exists "was-running", base: :temp do
      run "/usr/bin/open",
          args: ["-a", "/Applications/Lidnight.app"]
    end
  end

  uninstall_preflight_steps do
    run "/bin/sh",
        args: ["-c", 'if /usr/bin/pgrep -x Lidnight >/dev/null 2>&1; then : > "$1"; fi', "_", "{{temp}}/was-running"]
  end

  uninstall quit: "app.lidnight.Lidnight"

  zap launchctl: "app.lidnight.reset-sleep",
      script:    {
        executable: "/usr/bin/pmset",
        args:       ["-a", "disablesleep", "0"],
        sudo:       true,
      },
      delete:    [
        "/etc/sudoers.d/lidnight",
        "/Library/LaunchDaemons/app.lidnight.reset-sleep.plist",
        "/Library/PrivilegedHelperTools/lidnight-power",
        "/Library/PrivilegedHelperTools/lidnight-smc",
      ],
      trash:     [
        "~/.lidnight",
        "~/.local/bin/lidnight",
        "~/Library/Application Support/Lidnight",
        "~/Library/Caches/app.lidnight.Lidnight",
        "~/Library/HTTPStorages/app.lidnight.Lidnight",
        "~/Library/Preferences/app.lidnight.Lidnight.plist",
      ]

  caveats <<~EOS
    Start Lidnight now: open -a Lidnight
    Monitoring AI sessions, limits, and Mac resources requires no admin password.
    Once 1.11.97 or later is installed, later `brew upgrade --cask lidnight` runs complete
    without an admin password and preserve any installed closed-lid/fan helper.
    Remove the optional helper anytime in Settings > Power > Permissions > Remove, or with `brew uninstall --zap lidnight`.
  EOS
end
