set -euo pipefail

input_version="${INPUT_VERSION:-latest}"
gh_token="${GH_TOKEN:-}"

ver="${input_version#v}"
if [[ "$ver" == "latest" ]]; then
  auth_header=()
  if [[ -n "$gh_token" ]]; then
    auth_header=(-H "Authorization: Bearer ${gh_token}")
  fi

  response=$(curl -fsSL "${auth_header[@]}" \
    -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/Sudhanshu-Ambastha/jar-cart/releases/latest")

  tag=$(printf '%s\n' "$response" \
    | sed -n -E 's/^[[:space:]]*"tag_name"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p')

  ver="${tag#v}"
  if [[ -z "$ver" ]]; then
    echo "::error::Failed to resolve latest jar-cart release tag."
    exit 1
  fi
fi

case "${RUNNER_OS:-}" in
  Linux)
    os="linux"
    ext="tar.gz"
    ;;
  macOS)
    os="macos"
    ext="tar.gz"
    ;;
  Windows)
    os="windows"
    ext="zip"
    ;;
  *)
    echo "::error::Unsupported RUNNER_OS: ${RUNNER_OS:-<unset>}"
    exit 1
    ;;
esac

case "${RUNNER_ARCH:-}" in
  X64)
    arch="x64"
    ;;
  ARM64)
    arch="arm64"
    ;;
  *)
    echo "::error::Unsupported RUNNER_ARCH: ${RUNNER_ARCH:-<unset>}"
    exit 1
    ;;
esac

if [[ "$os" == "windows" && "$arch" != "x64" ]]; then
  echo "::error::Unsupported Windows architecture: ${RUNNER_ARCH}"
  exit 1
fi

asset="jarcart-${ver}-${os}-${arch}.${ext}"

{
  echo "version=${ver}"
  echo "asset=${asset}"
  echo "ext=${ext}"
} >> "${GITHUB_OUTPUT}"