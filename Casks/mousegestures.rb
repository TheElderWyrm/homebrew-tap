cask "mousegestures" do
  version "1.1.0"
  sha256 "c30856f8f4715dc2578714b392f4ff5857aa0b1505794b4d17d2d1d2862bd373"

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
