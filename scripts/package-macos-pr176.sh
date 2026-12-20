#!/bin/bash
# Package the two release binaries compiled from the current checkout.
set -euo pipefail
cd "$(dirname "$0")/.."
[[ "$(uname -s)" == Darwin && "$(uname -m)" == arm64 ]]
git diff --quiet HEAD -- || { echo 'Commit tracked changes before packaging.' >&2; exit 1; }
commit=$(git rev-parse HEAD)
version=$(node -p "require('./package.json').version")
release=src-tauri/target/release
out="artifacts/macos-pr176-$commit"
name=AntiGravity-Switch-PR176-macOS-arm64.zip
[[ ! -e "$out" ]] || { echo 'Output directory already exists.' >&2; exit 1; }
mkdir -p "$out"
export ABV_DATA_DIR="$PWD/$out/synthetic"
mkdir -p "$ABV_DATA_DIR"
for bin in agy-switch-desktop agy-switch; do
  test -x "$release/$bin"
  test "$(lipo -archs "$release/$bin")" = arm64
done
./node_modules/.bin/tauri bundle -b app --ci --no-sign
base="$release/bundle/macos/AntiGravity Switch.app"
[[ -d "$base" ]] || base="$release/bundle/macos/agy-switch.app"
test -d "$base"
app="$out/AntiGravity Switch PR176.app"
ditto "$base" "$app"
install -m 755 "$release/agy-switch" "$app/Contents/MacOS/agy-switch"
codesign --force --sign - --timestamp=none "$app/Contents/MacOS/agy-switch"
sign_app() {
  codesign --force --sign - --timestamp=none --entitlements src-tauri/Entitlements.plist "$app"
  codesign --verify --deep --strict "$app"
}
sign_app
node scripts/verify-macos-bundle.mjs "$app" "$version"
python3 - "$app/Contents/Info.plist" "$commit" <<'PY'
import plistlib, sys
from pathlib import Path
path = Path(sys.argv[1])
info = plistlib.loads(path.read_bytes())
info.update(CFBundleDisplayName="AntiGravity Switch PR176", CFBundleName="AntiGravity Switch PR176",
            AGYSourceCommit=sys.argv[2], AGYLocalBuild="PR176-mac-preserve-2",
            AGYUpstreamPRCommit="7013aec01810775e209c489be8b93577ec2b07dd")
path.write_bytes(plistlib.dumps(info))
PY
sign_app
for bin in agy-switch-desktop agy-switch; do
  node scripts/test-cli.mjs "$app/Contents/MacOS/$bin"
done
python3 - "$app" "$out/$name" <<'PY'
import sys, zipfile
from pathlib import Path
app, dest = map(Path, sys.argv[1:])
files = ['Contents/Info.plist', 'Contents/MacOS/agy-switch',
         'Contents/MacOS/agy-switch-desktop', 'Contents/Resources/icon.icns',
         'Contents/_CodeSignature/CodeResources']
actual = {p.relative_to(app).as_posix() for p in app.rglob('*') if p.is_file()}
if actual != set(files) or any(p.is_symlink() for p in app.rglob('*')):
    raise SystemExit("Unexpected app bundle contents")
with zipfile.ZipFile(dest,'x',zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
    for f in files:
        path = app / f
        if b'/Users/' in path.read_bytes():
            raise SystemExit("Machine-specific path in " + f)
        archive.write(path, app.name + '/' + f)
    for f in ['LICENSE','README.md']:
        archive.write(f)
PY
(cd "$out" && shasum -a 256 "$name" > "$name.sha256" && shasum -a 256 -c "$name.sha256")
ditto -x -k "$out/$name" "$out/check"
codesign --verify --deep --strict "$out/check/AntiGravity Switch PR176.app"
echo "$out/$name"
