# Building and releasing

Releases are built on the owner's own computers, one for each system.

## Setting up a computer

Every system needs Blood, in the version that `package.blood` names.

**Linux** (Ubuntu 26.04 with Clang 21), with the official `wgpu-native` v29 in `/usr/local`:

```sh
sudo apt-get install -y libwayland-dev libxkbcommon-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev libxcb-randr0-dev zenity
# wgpu-linux-x86_64-release.zip from github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1:
# libwgpu_native.so into /usr/local/lib, webgpu.h and wgpu.h into /usr/local/include/webgpu, then
sudo ldconfig
# Only for the downloads:
sudo apt-get install -y patchelf dpkg-dev unzip desktop-file-utils appstream
```

**Windows 11**, in PowerShell or Git Bash. Only Visual Studio needs an administrator:

- LLVM's `clang` and `lld-link` (23.1.7), on the `PATH` while building.
- The C++ tools and the Windows SDK from Visual Studio 2022. Blood finds those by itself.
- Inno Setup 6, only for the installer.

## Building the downloads

They end up in `release/out`. What each script does and why is in its comments.

```sh
SIGN="Developer ID Application: NAME (TEAM)" NOTARY=bloodpanel release/mac.sh     # BloodPanel.app and its .dmg
release/linux.sh                                                                  # the .deb, .AppImage and .tar.gz
powershell -ExecutionPolicy Bypass -File release\windows.ps1                      # the installer
```

- **Mac:** the certificate (until January 31, 2028) and the `bloodpanel` profile for Apple's check are in the keychain of the owner's Mac. Without `SIGN` and `NOTARY`, the app only runs on the Mac that made it.
- **Linux:** the downloads need glibc 2.38, which means Ubuntu 24.04, Debian 13, Fedora 39, or later.
- **Windows:** the installer isn't signed, so Windows shows "Windows protected your PC", and "Run anyway" is behind "More info".

## Testing by hand

- Finder gives a running app its files in another way than the command line: `open -n --env HOME=OTHER -a APP FILE`.
- For the Linux theme, start `dbus-run-session` itself with the other `HOME`, or `gsettings` changes the real setting.
- For Git's `core.editor`, clear `GIT_EDITOR`, which comes first.
- `blood build --emit ir --target aarch64-apple-darwin -o DIR` checks the Mac version from another system. Its `declare` lines are the outside functions it needs.

## Releasing

Only when the owner asks. 0.1.0 went like this:

1. Set `version` in `package.blood`, and push that commit to `main`. Everything is built from that one commit, after the tests and lint pass on each system.
2. Build the downloads, each on its own system.
3. `gh release create vVERSION --draft --target COMMIT`, signed in as DotJberg, and put all five files on it. Compare their SHA-256 with the builds, and only then publish it. The download page links to `releases/latest/download/NAME`, so the names have to stay the same.
4. Put the new version and the SHA-256 of the .dmg in `Casks/bloodpanel.rb` in `DotJberg/homebrew-tap`, and try `brew upgrade --cask bloodpanel`. From the first version after 0.1.0, the cask also needs `binary "#{appdir}/BloodPanel.app/Contents/MacOS/bloodpanel", target: "bp"`.
5. The sizes on the download page are in `src/bloodpanel.ts` in `DotJberg/dotjberg.com`. Cloudflare publishes each push to its `main`.
