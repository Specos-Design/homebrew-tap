cask "nxport" do
  version "0.1.0,1"
  sha256 "8ae667ab6098d85a0f05dacf2669a35a0c8f8910e4ee0a1fe6cf79f2a48d0de0"

  url "https://updates.specos.design/nxport/NXPort-v#{version.csv.first}-build.#{version.csv.second}.zip"
  name "NXPort"
  desc "Keeps native Switch game ports up to date across devices"
  homepage "https://specos.design/"

  livecheck do
    url "https://updates.specos.design/nxport/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on macos: :tahoe

  app "NXPort.app"

  zap trash: [
    "~/Library/Caches/design.specos.nxport",
    "~/Library/Caches/NXPort",
    "~/Library/HTTPStorages/design.specos.nxport",
    "~/Library/Preferences/design.specos.nxport.plist",
  ]
end
