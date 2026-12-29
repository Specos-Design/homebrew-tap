cask "needle-app" do
  version "0.2.1,12"
  sha256 "1fc7d14918e1cca138ad2e25d71438e124822b0aaa14d910cb1d64b7e66ee49a"

  url "https://updates.specos.design/needle/Needle-v#{version.csv.first}-build.#{version.csv.second}.zip"
  name "Needle"
  desc "Menu bar companion and desktop widget for Apple Music"
  homepage "https://specos.design/"

  livecheck do
    url "https://updates.specos.design/needle/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on macos: :tahoe

  app "Needle.app"

  zap trash: [
    "~/Library/Application Scripts/design.specos.needle",
    "~/Library/Application Scripts/design.specos.needle.widget",
    "~/Library/Application Scripts/group.design.specos.needle",
    "~/Library/Caches/design.specos.needle",
    "~/Library/Containers/design.specos.needle",
    "~/Library/Containers/design.specos.needle.widget",
    "~/Library/Group Containers/group.design.specos.needle",
  ]
end
