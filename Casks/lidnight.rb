# typed: strict
# frozen_string_literal: true

cask "lidnight" do
  version "1.11.89"
  sha256 "6745ab04fb21429eada2b02eba83498be3d3f706202ec20f963158342aa646ac"

  url "https://lidnight.app/download/Lidnight-#{version}.dmg"
  name "Lidnight"
  desc "Keep a MacBook awake with the lid closed while AI agents work"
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
end
