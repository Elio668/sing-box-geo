#!/bin/bash
# Validate the default install in a temporary directory with a local Linux core.
# No service, host configuration or package manager is touched.
[[ -x $1 ]] || exit 1
. src/core.sh
is_core=sing-box
is_core_bin=$1
is_core_dir=$(mktemp -d) || exit 1
trap 'rm -rf -- "$is_core_dir"' EXIT
is_conf_dir=$is_core_dir/conf
is_config_json=$is_core_dir/config.json
mkdir -p "$is_conf_dir" "$is_core_dir/bin" || exit 1
is_new_install=1
is_dont_show_info=1
ip=203.0.113.10
SB_NODE_PREFIX='日本+东京'
port=8443
manage() { :; }
add hy2
wait
set -e
[[ -s $is_config_json && -s $is_conf_dir/Hysteria2-8443.json ]]
[[ $is_url == "hysteria2://"*"@$ip:8443?"*"pinSHA256="*"#%E6%97%A5%E6%9C%AC%2B%E4%B8%9C%E4%BA%AC-hysteria2-$ip" ]]
[[ ${#is_sha256} == 64 ]]
"$is_core_bin" check -c "$is_config_json" -C "$is_conf_dir"
echo 'Hysteria2 configuration and share link passed.'
