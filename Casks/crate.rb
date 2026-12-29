cask "crate" do
  version "0.1.26,31"
  sha256 "f8abf0ab6f872bf0c478706f7847fa210fc491b3470224e2a771c1958d6783c6"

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
