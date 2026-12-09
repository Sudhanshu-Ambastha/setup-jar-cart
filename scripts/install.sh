set -euo pipefail

version="${VERSION:?VERSION is required}"
asset="${ASSET:?ASSET is required}"
ext="${EXT:?EXT is required}"
cache_hit="${CACHE_HIT:-false}"
tool_cache="${RUNNER_TOOL_CACHE:?RUNNER_TOOL_CACHE is required}"
runner_arch="${RUNNER_ARCH:?RUNNER_ARCH is required}"

install_dir="${tool_cache}/jarcart/${version}/${runner_arch}"
bin_dir="${install_dir}/bin"

if [[ "$cache_hit" != "true" || ! -d "$bin_dir" ]]; then
  base_url="https://github.com/Sudhanshu-Ambastha/jar-cart/releases/download/v${version}"
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT

  echo "Downloading ${asset}..."
  curl -fsSL "${base_url}/${asset}" -o "${tmp_dir}/${asset}"
  curl -fsSL "${base_url}/${asset}.sha256" -o "${tmp_dir}/${asset}.sha256"

  expected_sha="$(awk '{print $1}' "${tmp_dir}/${asset}.sha256" | tr -d '\r\n' | tr '[:upper:]' '[:lower:]')"
  if command -v sha256sum >/dev/null 2>&1; then
    actual_sha="$(sha256sum "${tmp_dir}/${asset}" | awk '{print tolower($1)}')"
  else
    actual_sha="$(shasum -a 256 "${tmp_dir}/${asset}" | awk '{print tolower($1)}')"
  fi

  if [[ "$expected_sha" != "$actual_sha" ]]; then
    echo "::error::SHA-256 mismatch for ${asset}! Expected ${expected_sha}, got ${actual_sha}"
    exit 1
  fi
  echo "Verified SHA-256: ${actual_sha}"

  mkdir -p "$bin_dir"
  tar -xzf "${tmp_dir}/${asset}" -C "$tmp_dir"
  extracted_dir="${tmp_dir}/jarcart-${version}/bin"

  cp "${extracted_dir}/jar-cart" "${bin_dir}/jar-cart"
  chmod +x "${bin_dir}/jar-cart"

  if [[ -e "${extracted_dir}/jcr" ]]; then
    cp -P "${extracted_dir}/jcr" "${bin_dir}/jcr"
    chmod +x "${bin_dir}/jcr" 2>/dev/null || true
  else
    ln -sf "${bin_dir}/jar-cart" "${bin_dir}/jcr"
  fi
else
  echo "Restored jar-cart v${version} from tool cache"
  if [[ ! -e "${bin_dir}/jcr" && -x "${bin_dir}/jar-cart" ]]; then
    ln -sf "${bin_dir}/jar-cart" "${bin_dir}/jcr"
  fi
fi

echo "${bin_dir}" >> "${GITHUB_PATH}"
echo "bin-path=${bin_dir}" >> "${GITHUB_OUTPUT}"