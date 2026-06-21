#!/usr/bin/env bash
# shellcheck disable=SC2016
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CT_SCRIPT="${ROOT_DIR}/ct/etcd.sh"
INSTALL_SCRIPT="${ROOT_DIR}/install/etcd-install.sh"
README="${ROOT_DIR}/README.md"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

assert_file() {
  local file="$1"
  [[ -f "$file" ]] || fail "Missing ${file}"
}

assert_contains() {
  local file="$1"
  local pattern="$2"
  grep -Eq "$pattern" "$file" || fail "${file} does not contain pattern: ${pattern}"
}

assert_file "$CT_SCRIPT"
assert_file "$INSTALL_SCRIPT"
assert_file "$README"

bash -n "$CT_SCRIPT"
bash -n "$INSTALL_SCRIPT"

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck "$CT_SCRIPT" "$INSTALL_SCRIPT" "$0"
fi

assert_contains "$CT_SCRIPT" 'community-scripts/ProxmoxVED/main/misc/build\.func'
assert_contains "$CT_SCRIPT" 'APP="etcd"'
assert_contains "$CT_SCRIPT" 'var_arm64="\$\{var_arm64:-yes\}"'
assert_contains "$CT_SCRIPT" 'export ETCD_INITIAL_CLUSTER'
assert_contains "$CT_SCRIPT" 'check_for_gh_release "etcd" "etcd-io/etcd"'
assert_contains "$CT_SCRIPT" 'fetch_and_deploy_gh_release "etcd" "etcd-io/etcd" "prebuild"'

assert_contains "$INSTALL_SCRIPT" 'source /dev/stdin <<<"\$FUNCTIONS_FILE_PATH"'
assert_contains "$INSTALL_SCRIPT" 'fetch_and_deploy_gh_release "etcd" "etcd-io/etcd" "prebuild"'
assert_contains "$INSTALL_SCRIPT" 'ETCD_INITIAL_CLUSTER='
assert_contains "$INSTALL_SCRIPT" 'ETCD_INITIAL_CLUSTER_STATE='
assert_contains "$INSTALL_SCRIPT" 'EnvironmentFile=-/etc/default/etcd'
assert_contains "$INSTALL_SCRIPT" 'ExecStart=/usr/local/bin/etcd'
assert_contains "$INSTALL_SCRIPT" 'systemctl enable -q --now etcd'
assert_contains "$INSTALL_SCRIPT" 'motd_ssh'
assert_contains "$INSTALL_SCRIPT" 'cleanup_lxc'

assert_contains "$README" 'ETCD_INITIAL_CLUSTER'
assert_contains "$README" 'COMMUNITY_SCRIPTS_URL'

printf 'All script checks passed.\n'
