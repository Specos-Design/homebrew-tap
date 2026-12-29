cask "tacho" do
  version "0.3.1,6"
  sha256 "b5085484b086050c673cef253276571555e1ce149c7ad906c9fd33adf0c9082c"

  url "https://updates.specos.design/tacho/Tacho-v#{version.csv.first}-build.#{version.csv.second}.zip"
  name "Tacho"
  desc "Menu bar controller for local LLM servers"
  homepage "https://specos.design/"

  livecheck do
    url "https://updates.specos.design/tacho/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on macos: :tahoe

  app "Tacho.app"

  zap trash: [
    "~/Library/Caches/design.specos.tacho",
    "~/Library/HTTPStorages/design.specos.tacho",
    "~/Library/Logs/Tacho",
    "~/Library/Preferences/design.specos.tacho.plist",
  ]
end
