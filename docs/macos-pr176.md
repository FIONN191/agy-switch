# Build the macOS PR176 edition

This community fork builds the Apple Silicon desktop app and CLI from [W1nge’s PR #176](https://github.com/anglee0323/agy-switch/pull/176) with the [macOS session changes](https://github.com/FIONN191/agy-switch/commit/bde7e36). The displayed application version stays at 4.10.20. The tag, source commit and archive checksum identify this particular build.

## Requirements

Use an Apple Silicon Mac with Xcode Command Line Tools, Node.js, npm, Rust, Python 3, CMake and Ninja. The packaged build used Node 24 and Rust 1.100.1. Run these commands in a clean checkout. The build and test commands do not require signing in to Google.

```bash
git clone --branch macos-pr176-r2 https://github.com/FIONN191/agy-switch.git
cd agy-switch
export ABV_DATA_DIR="$(mktemp -d)"
export CARGO_HOME="${CARGO_HOME:-$HOME/.cargo}"
export RUSTUP_HOME="${RUSTUP_HOME:-$HOME/.rustup}"
export RUSTFLAGS="--remap-path-prefix=$HOME=/build --remap-path-prefix=$PWD=/src --remap-path-prefix=$CARGO_HOME=/cargo --remap-path-prefix=$RUSTUP_HOME=/rustup"
export CFLAGS="-ffile-prefix-map=$HOME=/build"
export CXXFLAGS="$CFLAGS"
export CARGO_PROFILE_RELEASE_OPT_LEVEL=1 CARGO_PROFILE_RELEASE_LTO=false
export CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 CARGO_PROFILE_RELEASE_DEBUG=0
export CARGO_PROFILE_RELEASE_STRIP=debuginfo
npm ci
npm run build
cargo build --locked --release --manifest-path src-tauri/Cargo.toml --bin agy-switch-desktop --bin agy-switch
cargo test --locked --release --manifest-path src-tauri/Cargo.toml --lib
bash scripts/package-macos-pr176.sh
```

The script writes a ZIP and checksum to `artifacts/macos-pr176-<commit>/`. It checks the upstream bundle, applies the PR176 display name and build identifiers, signs the bundle locally, runs the CLI smoke tests with synthetic data and verifies the unzipped signature. It never publishes a release. Local signatures are ad hoc. Apple notarization and Gatekeeper acceptance are separate checks. Independent builds may have different checksums.

## Scope and limitations

The repair checks for the Unified marker to choose the active login. Switching to a legacy login preserves the inactive Unified entry. The marker is moved to `~/Library/Application Support/AGY Switch Local Backups/markers`. A matching Unified entry can be resumed when the saved email matches and the session includes a refresh token. Marker files alone cannot restore credentials.

This fork does not grant missing OAuth scopes. A Google account may require a new sign-in. Always check the email in Antigravity Settings after a switch. The upstream updater and data directory remain unchanged. Keep private account data, OAuth callbacks, logs and credentials out of issues and release archives.
