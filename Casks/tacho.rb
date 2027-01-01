cask "tacho" do
  version "0.4.0,7"
  sha256 "22a633154a57c292023014492b3e7b7385574a97590afbffc052609082e7fcde"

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
  binary "#{appdir}/Tacho.app/Contents/Helpers/tacho"

  zap trash: [
    "~/Library/Caches/design.specos.tacho",
    "~/Library/HTTPStorages/design.specos.tacho",
    "~/Library/Logs/Tacho",
    "~/Library/Preferences/design.specos.tacho.plist",
  ]
end
