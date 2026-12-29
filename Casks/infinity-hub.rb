cask "infinity-hub" do
  version "1.1.0,3"
  sha256 "136f46ee944999ea14542f2b46f034281c0ec311217f17656c55c9ad56cd58f1"

  url "https://updates.specos.design/infinityhub/Infinity-Hub-v#{version.csv.first}-build.#{version.csv.second}.zip"
  name "Infinity Hub"
  desc "Menu bar battery hub for AM Infinity mice"
  homepage "https://github.com/Clyde-He/Infinity-Hub"

  livecheck do
    url "https://updates.specos.design/infinityhub/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on macos: :sonoma

  app "Infinity Hub.app"

  zap trash: [
    "~/Library/Caches/design.specos.infinityhub",
    "~/Library/HTTPStorages/design.specos.infinityhub",
    "~/Library/Preferences/design.specos.infinityhub.plist",
  ]
end
