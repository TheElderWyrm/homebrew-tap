# TheElderWyrm/homebrew-tap

Homebrew casks for my macOS apps.

## Install

```sh
brew install --cask theelderwyrm/tap/mousegestures
```

(The `brew tap` step is implicit — naming the tap in the install command adds it.)

Already have the app in `/Applications` from a manual download? Homebrew refuses to
overwrite it. Hand the existing copy over instead, and brew takes it from there:

```sh
brew install --cask --adopt theelderwyrm/tap/mousegestures
```

To remove the app but keep its settings:

```sh
brew uninstall --cask mousegestures
```

To remove everything it wrote (preferences, gestures, logs, plugin data):

```sh
brew uninstall --zap --cask mousegestures
```

## Casks

| Cask | App | Upstream |
|------|-----|----------|
| `mousegestures` | [MouseGestures](https://mousegestures.app/) — screen-edge and corner mouse gestures for macOS | [TheElderWyrm/MouseGestures](https://github.com/TheElderWyrm/MouseGestures) |

## How versions stay current

`.github/workflows/update-cask.yml` runs `scripts/bump-cask.sh` hourly. The script
reads the upstream repo's latest **non-prerelease** GitHub release, and if its tag
differs from the cask's `version`, downloads the release asset, recomputes the
`sha256`, verifies both edits landed, and commits.

The MouseGestures release workflow also fires a `repository_dispatch` at this repo
(event type `new-release`) right after it publishes, so a bump normally lands within
seconds of a release rather than waiting for the hourly run. That path needs a
`TAP_DISPATCH_TOKEN` secret in the upstream repo; the schedule is the fallback and
needs no credential at all, so releases keep flowing even if that token lapses.

Nothing is hardcoded per-app beyond the three arguments in the workflow, so adding
another app is a new cask file plus one more `bump-cask.sh` line:

```sh
scripts/bump-cask.sh Casks/<cask>.rb <owner>/<repo> '<AssetName>-$VERSION.dmg'
```

`.github/workflows/test.yml` separately audits and actually installs each cask on a
macOS runner, so a bad bump fails visibly instead of at a user's terminal.

## Why a tap and not homebrew-cask?

homebrew-cask requires upstream notability (75+ stars / 30+ forks / 30+ watchers) for
GitHub-hosted projects. Until MouseGestures clears that bar, this tap is the
supported install path; the cask here is written to homebrew-cask's own style rules
so it can be submitted unchanged later.
