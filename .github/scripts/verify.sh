set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${script_dir}/../.." && pwd)"
test_dir="${repo_root}/test"

jar-cart --version
jcr --version

home_dir="${HOME:-${USERPROFILE:-}}"
if command -v cygpath >/dev/null 2>&1 && [[ -n "${home_dir}" ]]; then
  home_dir="$(cygpath -u "${home_dir}")"
fi

mkdir -p "${home_dir}/.jar-cart/jdks"

if [[ -n "${JAVA_HOME:-}" ]]; then
  jdk_src="${JAVA_HOME}"
  if command -v cygpath >/dev/null 2>&1; then
    jdk_src="$(cygpath -u "${JAVA_HOME}")"
  fi
  ln -sfn "${jdk_src}" "${home_dir}/.jar-cart/jdks/25" || cp -r "${jdk_src}" "${home_dir}/.jar-cart/jdks/25"
fi

cd "${test_dir}"
jcr run src
jar-cart run script hello
jar-cart run script test
jar-cart build
jar-cart run jar dist/app.jar