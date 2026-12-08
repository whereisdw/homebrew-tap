# typed: strict
# frozen_string_literal: true

cask "lidnight" do
  version "1.11.93"
  sha256 "afd4550862b93221040a762e14f997e612e14ae9ee81fec80643dc08d8862db5"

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

  # FM-68: Homebrew runs `uninstall` during both `brew uninstall` and `brew upgrade`.
  # Snapshot an already-installed privileged helper into Homebrew's per-operation private
  # 0700 `{{temp}}` directory before `uninstall` removes it.
  # - Plain `brew uninstall`: `uninstall` restores `pmset` and deletes helper/sudoers/plist,
  #   `postflight_steps` does NOT run, and Homebrew deletes `{{temp}}`.
  # - `brew upgrade` / `brew reinstall`: Homebrew shares `{{temp}}` into `postflight_steps`,
  #   which restores the helper in the same `sudo` session after `visudo -cf` validation.
  # - Fresh `brew install`: `{{temp}}` is empty, so all guarded `postflight_steps` are skipped.
  # Canonical Homebrew Cask stanza order (`rubocops/cask/constants/stanza.rb`):
  # `postflight_steps` -> `uninstall_preflight_steps` -> `uninstall` -> `zap`.
  # Atomic all-or-nothing guard: restore ONLY when both `lidnight-power` and `sudoers.lidnight`
  # exist in `{{temp}}` AND `visudo -cf` passes first (prevents half-restored state on hardened
  # 0750 `/etc/sudoers.d` Macs; first upgrade from <=1.11.91 falls back to app AP-f 1-click notice).
  # Requires Homebrew 7.0+ (Homebrew/brew#24295 cross-phase `{{temp}}`).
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
  end

  uninstall_preflight_steps do
    if_path_exists "/Library/PrivilegedHelperTools/lidnight-power" do
      copy "/Library/PrivilegedHelperTools/lidnight-power", "{{temp}}/lidnight-power"
    end
    if_path_exists "/Library/PrivilegedHelperTools/lidnight-smc" do
      copy "/Library/PrivilegedHelperTools/lidnight-smc", "{{temp}}/lidnight-smc"
    end
    if_path_exists "/Library/LaunchDaemons/app.lidnight.reset-sleep.plist" do
      copy "/Library/LaunchDaemons/app.lidnight.reset-sleep.plist",
           "{{temp}}/app.lidnight.reset-sleep.plist"
    end
    if_path_exists "/etc/sudoers.d/lidnight" do
      run "/bin/cat",
          args:        ["/etc/sudoers.d/lidnight"],
          stdout_path: "{{temp}}/sudoers.lidnight",
          sudo:        true
    end
  end

  uninstall launchctl: "app.lidnight.reset-sleep",
            quit:      "app.lidnight.Lidnight",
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
            ]

  zap trash: [
    "~/.lidnight",
    "~/.local/bin/lidnight",
    "~/Library/Application Support/Lidnight",
    "~/Library/Caches/app.lidnight.Lidnight",
    "~/Library/HTTPStorages/app.lidnight.Lidnight",
    "~/Library/Preferences/app.lidnight.Lidnight.plist",
  ]

  caveats <<~EOS
    Monitoring AI sessions, limits, and Mac resources requires no admin password.
    Closed-lid keep-awake (MacBook only) and fan control ask once for your admin password
    to install a fixed-command helper, removable anytime in Settings > Power before uninstalling.
  EOS
end
