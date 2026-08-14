cask "mousegestures" do
  version "1.0.1"
  sha256 "47a9d8b50be06f9d96e61dfb9554230e24a39cb2d01dcbb6798c9120df19664a"

  url "https://github.com/TheElderWyrm/MouseGestures/releases/download/v#{version}/MouseGestures.dmg",
      verified: "github.com/TheElderWyrm/MouseGestures/"
  name "MouseGestures"
  desc "Menu bar utility that fires actions from screen-edge and corner gestures"
  homepage "https://mousegestures.app/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "MouseGestures.app"

  uninstall quit: "com.mousegestures.MouseGestures"

  zap trash: [
    "~/Library/Application Support/MouseGestures",
    "~/Library/Caches/com.mousegestures.MouseGestures",
    "~/Library/HTTPStorages/com.mousegestures.MouseGestures",
    "~/Library/Logs/MouseGestures",
    "~/Library/Preferences/com.mousegestures.MouseGestures.plist",
    "~/Library/Saved Application State/com.mousegestures.MouseGestures.savedState",
  ]
end
