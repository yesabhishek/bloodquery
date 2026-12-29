<img src="docs/brand/bloodquery.svg" width="80" alt="BloodQuery logo">

# BloodQuery

A free, open-source database client built with [Blood](https://blood-lang.org/). Browse tables, edit cells and run SQL in a native desktop window. SQLite is available immediately. Supported remote clients download on first use.

| Platform | Download | How to run |
|---|---|---|
| Windows x64 | [ZIP](https://github.com/blue-hex/bloodquery/releases/download/v0.1.2/BloodQuery-v0.1.2-windows-x64.zip) | Extract the folder and run `BloodQuery.exe`. This preview is unsigned. |
| Linux x64 | [tar.gz](https://github.com/blue-hex/bloodquery/releases/download/v0.1.2/BloodQuery-v0.1.2-linux-x64.tar.gz) | Extract and run `./bloodquery` inside the folder. Keep `libwgpu_native.so` beside the executable. |
| macOS Apple Silicon | [ZIP](https://github.com/blue-hex/bloodquery/releases/download/v0.1.2/BloodQuery-0.1.2-macOS-arm64-notarized.zip) | Extract the ZIP and move BloodQuery.app to Applications. |

[Release notes and checksums](https://github.com/blue-hex/bloodquery/releases/tag/v0.1.2) · [Build from source](#build-from-source)

The Windows and Linux previews passed automated tests on Windows Server 2025 and Ubuntu 24.04. Windows uses Direct3D 12. Linux needs a Vulkan driver and the desktop runtime libraries. On Ubuntu 24.04, install missing dependencies with `sudo apt install libsqlite3-0 libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 libharfbuzz0b libfontconfig1 libfreetype6 libvulkan1`.

### Homebrew on Apple Silicon

The [Blue Hex tap](https://github.com/blue-hex/homebrew-tap) installs the signed and notarized macOS preview. Review the [cask](https://github.com/blue-hex/homebrew-tap/blob/HEAD/Casks/bloodquery.rb) before trusting it. Skip the trust line on older Homebrew versions without that command.

```sh
brew tap blue-hex/tap
brew trust --cask blue-hex/tap/bloodquery
brew install --cask blue-hex/tap/bloodquery
```

### Try the SQLite demo

This 22-second walkthrough uses rendered app views and a simulated pointer. [View a still screenshot](docs/workspace.png).

![Edit a project name, run SQL to find five active projects and open the connection picker](docs/demo.gif)

### Add the Linux app icon

Put the extracted folder in its final location and run `./install-launcher.sh` inside it. This registers BloodQuery with your desktop’s app menu for the current user. Run it again if you move or upgrade the folder. The standalone executable also runs without registration.

## Run on macOS

1. On an Apple Silicon Mac (M-series), download the signed ZIP above. The two source archives on GitHub are for developers.
2. Extract the ZIP, move **BloodQuery.app** to **Applications** and open it. The compiled app runs without installing Blood, Python or Homebrew.
3. Start with the built-in SQLite demo. Select **projects**, click a name, edit it and press **Save**. The demo resets when you quit.
4. To keep changes, open **+ Connection** and choose **New SQLite file** or **SQLite** for an existing database. For remote connections, see the [driver guide](docs/drivers.md).

Blue Hex Software Private Limited signed this preview with Developer ID. Apple notarized the app, and the download includes the stapled notarization ticket. Use a test database or read-only credentials when exploring live connections.

## Working with records

- **Navigate.** Use ↑ and ↓ to move the selection across rows and pages. Use ← and → for columns. On wide tables, pan horizontally with a trackpad, Shift + wheel or the bottom scrollbar. The row numbers stay in place. Save or discard a changed cell before navigating away.
- **Appearance.** Select **Light** or **Dark** in the toolbar. The setting lasts for this session. Launch with `--light` to start in light mode.
- **Filter.** In Data, click **Filters**, choose a column or **Any column**, select an operator and enter a value. Add rules and choose **AND** or **OR**, then **Apply**. For example, combine `status Equals Active` and `id >= 100`. Contains, Starts with and Ends with treat % and _ literally. Use LIKE for wildcards. Clear resets the rules. Closing Filters removes the applied restriction.
- **Export.** Choose **Export** and a new filename. On macOS and Windows you can browse for a destination. On Linux enter a full path. Existing files are never overwritten. CSV offers optional headers and a formula guard that prefixes formula-like values with an apostrophe. Disable it only for trusted data when exact text is needed. JSON keeps non-null values as strings and requires unique column names.

CSV and JSON can export one selected record, the current page or all rows of a loaded SQL result. For SQLite, PostgreSQL and MySQL-family table connections, the filter builder and full-table export run on the database. These tables also support SQL INSERT output. Full exports include applied filters and sorting and fetch 100 rows at a time. Concurrent writes or unstable ordering on tables without a key may change results between pages. Stopping an export or a write error can leave an incomplete file. Export uses displayed values, including binary placeholders, and is unsuitable for a database backup.

## Build from source

BloodQuery uses **Blood 0.0.25** and the dependencies pinned in `package.lock`. There is no Intel Mac build.

### macOS and Linux prerequisites

- **Apple Silicon macOS** — Install Xcode Command Line Tools 16.3 or newer with `xcode-select --install` if missing. Full Xcode is only needed for distribution tools.
- **Linux** — Install Git, curl, Clang 19 or newer, SQLite development headers, a Vulkan driver and development packages for Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig. Install **wgpu-native v29** and follow [Blood’s Linux UI setup](https://github.com/anomalyco/blood/tree/v0.0.25/pkg/ui#linux-install-wgpu-native-outside-the-system-search-paths) before building. A headless build can pass tests but fail to open a window if the renderer is missing.

If you need the compiler, download the [Blood installer](https://blood-lang.org/install.sh), review it and install the pinned version.

```sh
curl -fsSL https://blood-lang.org/install.sh -o blood-install.sh
sh blood-install.sh --version 0.0.25
export PATH="$HOME/.blood/bin:$PATH"
blood version
```

### Build and run on macOS or Linux

```sh
git clone https://github.com/blue-hex/bloodquery.git
cd bloodquery
blood pkg fetch
blood build
./bloodquery
```

Run `./bloodquery --connections` to open the connection picker directly. On Linux, enter an absolute path for SQLite files. After editing source files, run `blood build` again.

On macOS you can also build a local, ad hoc signed app bundle without an Apple Developer account. From the repository root run

```sh
sh scripts/macos.sh
open ./BloodQuery.app
```

### Build and run on Windows x64 (experimental)

Install Git for Windows, LLVM with Clang and LLD, Visual Studio Build Tools with the Desktop development with C++ workload, and a Windows 10 or 11 SDK with WinSQLite3. Follow [Blood’s Windows installation guide](https://github.com/anomalyco/blood/blob/v0.0.25/docs/windows-bootstrap.md) using the [0.0.25 Windows x64 compiler ZIP](https://github.com/anomalyco/blood/releases/download/v0.0.25/blood-0.0.25-windows-x86_64.zip). Open x64 Developer PowerShell with `blood` on your PATH.

```powershell
blood version
git clone https://github.com/blue-hex/bloodquery.git
Set-Location bloodquery
& "$env:ProgramFiles\Git\bin\bash.exe" scripts/build-windows.sh
.\BloodQuery.exe
```

Blood 0.0.25 rejects inline assembly in the Windows SDK headers when compiling the desktop UI as an external package. The script stages the verified dependencies as local packages in a temporary workspace and runs the BloodQuery tests before building.

## Desktop releases

The [Desktop releases workflow](https://github.com/blue-hex/bloodquery/actions/workflows/desktop.yml) runs when a GitHub release is published. It checks out the release tag on native runners, checks the dependency lock, runs the application tests and SQLite fixture, then builds and tests each package. Only packages that pass are uploaded to the release.

Platforms are published independently. GitHub drops a macOS job after 15 minutes if no Apple silicon runner is free. If that happens, open the run and choose **Re-run failed jobs**. The missing package is added and the checksums are updated.

| Platform | Installer | Portable |
|---|---|---|
| Windows x64 | `BloodQuery-<tag>-windows-x64-setup.exe`, installs for the current user without administrator rights | `BloodQuery-<tag>-windows-x64.zip` |
| Linux x64 | `BloodQuery-<tag>-linux-x64.deb` for Ubuntu 24.04 or newer, install with `sudo apt install ./<file>` | `BloodQuery-<tag>-linux-x64.tar.gz` |
| macOS Apple Silicon | `BloodQuery-<tag>-macos-arm64.dmg`, drag the app to Applications | |

`SHA256SUMS.txt` covers every package on the release. Existing packages are never overwritten, so files attached by hand are kept. Each installer is installed, launched with a headless render and, on Windows and Linux, uninstalled again. Pull requests that change packaging run the same builds without publishing.

To test an existing tag, choose **Run workflow**, enter the tag and leave **Publish** unchecked. To add the packages to a release, enable publishing. The tag must match the version in `package.blood` and include the installer scripts (later than v0.1.2).

### Signing the macOS disk image in CI

Without credentials the workflow attaches an ad hoc signed `BloodQuery-<tag>-macos-arm64-unsigned.dmg`. macOS blocks its first launch until the user chooses **Open Anyway** in System Settings > Privacy & Security. To sign, notarize and staple the image instead, add these repository secrets. Set all five.

| Secret | Value |
|---|---|
| `MACOS_CERTIFICATE_BASE64` | Developer ID Application identity exported as .p12, base64 encoded |
| `MACOS_CERTIFICATE_PASSWORD` | Export password of the .p12 |
| `APPLE_API_KEY_BASE64` | App Store Connect API key (.p8), base64 encoded |
| `APPLE_API_KEY_ID` | Key ID |
| `APPLE_API_ISSUER_ID` | Issuer ID |

## Connect

![Connection chooser](docs/connections.png)

The searchable picker lists 23 engines. SQLite works immediately. BloodQuery downloads missing supported clients on first connection, verifies the archives and caches the libraries per user. ODBC vendor drivers still require setup. See the [connection guide](docs/drivers.md) for platform coverage, cache management, profiles and live test coverage.

## Work with data

Select a table and click a non-key cell to edit it directly. **Save** or Cmd/Ctrl+Enter applies the draft. **Discard** or Escape cancels it. NULL is distinct from an empty string. BloodQuery checks the primary key and original value when writing. One cell can be pending at a time. Primary keys, binary and multiline cells, query results and tables without a reliable key are read-only.

![Inline editing in the Data grid](docs/editing.png)

Inline editing targets SQLite, PostgreSQL, CockroachDB, Greenplum, MySQL, MariaDB, DuckDB, SQL Server and Oracle. Other engines use their native command field for writes where supported. The plus buttons for new rows and tables still prepare SQL. Use Structure and Index to inspect metadata. Use Cmd/Ctrl+T to open the command field and Cmd/Ctrl+Enter to run a statement. Commands can commit changes immediately. Saved queries, history and recently opened SQLite files last for the session.

## Performance and tests

On an Apple M5 Mac, v0.1.1 took a median **210 ms** to show a window across 11 warm launches. Median process RSS two seconds later was **107 MiB** with the built-in SQLite demo. [Method, raw results and reproduction steps](docs/benchmarks/README.md).

Run these from the repository root after building. The final shell script is for macOS and Linux only.

```sh
blood test
blood check
blood lint
blood build
sh scripts/test-driver.sh
```

The last command uses a temporary SQLite file and a million-row in-memory fixture. It reports the time inside the worker for 101 indexed reads of 101 rows each, followed by a deep OFFSET query. These measurements exclude thread startup, scheduling, UI updates and disk latency. SQLite browsing uses seek pagination for unsorted, unfiltered tables with a leading integer rowid primary key. Other views use OFFSET. Concurrent edits can change page boundaries.

The grid draws up to 100 rows per page. A manual result preview is bounded by 10,000 rows, 65,536 cells including headers, and 4 MiB of display text. Narrow large queries with WHERE and LIMIT. These limits protect the preview and do not limit work on the database server. Large values, NULL and binary data are displayed as text or placeholders. Do not use the preview for lossless export.

## Scope

This is an early independent implementation. Outstanding work includes live validation for more drivers, multiple concurrent tabs, batch editing, a credential manager, data import, lossless backups, SSH tunnels, cancellation and a multiline SQL editor. There is no claim of TablePlus compatibility or performance parity.

The project license is in LICENSE. Blood and bundled dependency notices are in notices/.

## App icons

The vector logo is in [docs/brand/bloodquery.svg](docs/brand/bloodquery.svg). The Linux launcher uses it directly. Run `sh scripts/icons.sh` on macOS after updating the 1024px PNG to regenerate the Mac and Windows icon files in `assets/`. Use the packaged Mac app to see the Dock and Finder icon.

## macOS distribution

Run `sh scripts/release-macos.sh --dry-run` to test packaging and local signing without contacting Apple. For distribution, install a Developer ID Application identity with its private key in the login keychain and run `xcrun notarytool store-credentials BloodQuery` interactively. Keep credentials outside this repository. Set `BQ_NOTARY_PROFILE` to select another keychain profile or `BQ_SIGN_ID` to select a specific Developer ID Application fingerprint.

Run `sh scripts/release-macos.sh` to sign, notarize, staple and verify an Apple Silicon ZIP under `dist/`. The hardened runtime allows third-party native database libraries via the library validation exception. Use `--publish` to additionally upload the verified ZIP to the existing GitHub release matching the package version. This requires a clean checkout and matching tagged application sources. Copy the SHA-256 value from the local `.sha256` file into the release notes alongside the download link.
