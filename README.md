# setup-jar-cart

Official GitHub Action to install [`jar-cart`](https://github.com/Sudhanshu-Ambastha/jar-cart) (`jar-cart` and `jcr`) across Linux, macOS, and Windows runners with `.sha256` checksum verification, tool caching, and `.jar-cart` CAS/JDK runtime caching.

## Features

- **Cross-Platform:** Supports `linux-x64`, `linux-arm64`, `macos-x64`, `macos-arm64`, and `windows-x64`.
- **Checksum Verified:** Validates every downloaded release archive against its official `.sha256` sidecar before installation.
- **Fast CI Runs:** Caches both the `jar-cart` binary in `$RUNNER_TOOL_CACHE` and `~/.jar-cart` (content-addressable artifact cache and isolated JDK runtimes).
- **Zero-Config `PATH` Setup:** Exposes both `jar-cart` and the collision-free `jcr` alias on `PATH` for all subsequent workflow steps.

---

## Quick Start

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6

      - uses: Sudhanshu-Ambastha/setup-jar-cart@v1.0.0

      - name: Sync dependencies and provision JDK
        run: jcr sync

      - name: Build and test project
        run: |
          jcr build
          jcr run script test
```

---

## Pin a Specific `jar-cart` Version & Cache Keys

```yaml
- uses: Sudhanshu-Ambastha/setup-jar-cart@v1.0.0
  with:
    version: "0.6.3"
    cache-dependency-path: |
      jar-cart.xml
      jar-cart.lock
```

---

## Inputs

| Input                   | Description                                                                                          | Required | Default                                                                           |
| ----------------------- | ---------------------------------------------------------------------------------------------------- | -------- | --------------------------------------------------------------------------------- |
| `version`               | `jar-cart` version to install (e.g., `"0.6.3"` or `"latest"`). Minimum supported version is `0.6.1`. | No       | `"latest"`                                                                        |
| `cache`                 | Cache the `.jar-cart` directory (CAS artifacts and provisioned JDK runtimes).                        | No       | `"true"`                                                                          |
| `cache-dependency-path` | Newline-separated paths or globs used to compute the `.jar-cart` cache key.                          | No       | `jar-cart.json`<br>`jar-cart.xml`<br>`jar-cart.workspace.json`<br>`jar-cart.lock` |
| `token`                 | GitHub token used to resolve the latest release tag without hitting API rate limits.                 | No       | `${{ github.token }}`                                                             |

## Outputs

| Output     | Description                                                            |
| ---------- | ---------------------------------------------------------------------- |
| `version`  | The resolved `jar-cart` version installed (without leading `v`).       |
| `bin-path` | Directory path containing the installed `jar-cart` and `jcr` binaries. |

---

## Cross-Platform Matrix Example

```yaml
jobs:
  test:
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@v6

      - uses: Sudhanshu-Ambastha/setup-jar-cart@v1.0.0
        with:
          version: "0.6.3"

      - run: |
          jar-cart --version
          jcr --version
          jcr sync
          jcr run src
          jcr run script test
```

## Repository Layout

```text
setup-jar-cart/
├── .github/
│   ├── scripts/
│   │   └── verify.sh
│   └── workflows/
│       └── test-and-release.yml
├── scripts/
│   ├── install.ps1
│   ├── install.sh
│   └── resolve.sh
├── test/
│   ├── jar-cart.lock
│   ├── jar-cart.xml
│   └── src/
│       └── Main.java
├── action.yml
├── LICENSE
└── README.md

```

## License

[MIT](./LICENSE)
