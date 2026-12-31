cask "crate" do
  version "0.1.28,33"
  sha256 "d3a52c9f5ea3d02faeef68a7c24110f8f195dd8708ecb1a214f0f5d04cbec1db"

  url "https://updates.specos.design/crate/Crate-v#{version.csv.first}-build.#{version.csv.second}.zip"
  name "Crate"
  desc "Keeps your app setup in sync between computers"
  homepage "https://specos.design/"

  livecheck do
    url "https://updates.specos.design/crate/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on macos: :sonoma

  app "Crate.app"

  zap trash: [
    "~/Library/Application Support/Crate",
    "~/Library/Caches/design.specos.crate",
    "~/Library/HTTPStorages/design.specos.crate",
    "~/Library/Preferences/design.specos.crate.plist",
  ]
end
