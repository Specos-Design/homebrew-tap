cask "crate" do
  version "0.1.27,32"
  sha256 "2ccb1dde8dfe852b7fc0633feea34959095e1c6db2a0cf8968e111d792e987cb"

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
