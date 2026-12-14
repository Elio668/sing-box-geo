#!/bin/bash
# Run from the repository root. The tests never contact a location service.
set -eo pipefail
. src/core.sh
unset SB_NODE_PREFIX
ip=203.0.113.10
is_addr=$ip
port=8443
is_https_port=443
uuid=00000000-0000-4000-8000-000000000001
password=test
is_dont_show_info=1
ss_password=test
ss_method=aes-128-gcm
is_socks_user=test
is_socks_pass=test
is_servername=example.org
is_public_key=test
path=/test

fixture='{"success":true,"country":"日本","region":"东京","city":"千代田"}'
wget() {
    [[ "$6" == "https://ipwho.is/$ip?lang=zh-CN&fields=success,country,region,city" ]] || return 1
    printf '%s' "$fixture"
}
openssl() { printf '%s\n' 'SHA256 Fingerprint=AA:BB:CC'; }

expect() {
    if [[ $1 != "$2" ]]; then
        printf 'Expected <%s>, got <%s>\n' "$2" "$1" >&2
        exit 1
    fi
}
expect "$(node_prefix)" '日本+东京'
expect "$(ip=2001:db8::1 node_prefix)" '日本+东京'
expect "$(ip= node_prefix)" '日本+东京'
expect "$(fixture='{"success":true,"country":"日本","city":"大阪"}' node_prefix)" '日本+大阪'
expect "$(fixture='{"success":true,"country":"新加坡","region":"新加坡"}' node_prefix)" '新加坡'
expect "$(fixture='{"success":true,"country":"法国"}' node_prefix)" '法国'

check_fragment() (
    is_protocol=$1 net=$2 host=$3 is_anytls_domain=$4
    info
    expect "${is_url%%://*}" "${is_protocol/shadowsocks/ss}"
    expect "${is_url##*#}" "%E6%97%A5%E6%9C%AC%2B%E4%B8%9C%E4%BA%AC-$net-${host:-${is_anytls_domain:-$ip}}"
    if [[ $net == hysteria2 ]]; then
        expect "${is_url%%#*}" "hysteria2://test@$ip:8443?alpn=h3&insecure=1&allowInsecure=1&pinSHA256=AABBCC"
    fi
)
check_fragment hysteria2 hysteria2
check_fragment shadowsocks ss
check_fragment tuic tuic
check_fragment trojan trojan
check_fragment vless reality
check_fragment socks socks
check_fragment anytls anytls
check_fragment anytls anytls '' example.org
for transport in ws h2 httpupgrade; do
    check_fragment vless "$transport" example.org
    check_fragment trojan "$transport" example.org
done

check_vmess() (
    is_protocol=vmess net=$1 host=$2 is_addr=${2:-$ip}
    info
    expect "${is_url%%://*}" vmess
    decoded=$(printf '%s' "${is_url#vmess://}" | base64 -d)
    expect "$(jq -r .ps <<<"$decoded")" "${SB_NODE_PREFIX:-日本+东京}-$net-$is_addr"
    expect "$(jq -r .id <<<"$decoded")" "$uuid"
    expect "$(jq -r .add <<<"$decoded")" "$is_addr"
    if [[ $host ]]; then
        expect "$(jq -r .path <<<"$decoded")" "$path"
        expect "$(jq -r .tls <<<"$decoded")" tls
    elif [[ $net == quic ]]; then
        expect "$(jq -r .alpn <<<"$decoded")" h3
    fi
)
for transport in ws tcp http quic; do check_vmess "$transport"; done
for transport in ws h2 httpupgrade; do check_vmess "$transport" example.org; done
SB_NODE_PREFIX='New York+"A" #1' check_vmess tcp

is_protocol=tuic net=tuic
for fixture in '{"success":false}' 'bad response' '{}'; do
    info
    expect "${is_url##*#}" "$(jq -nr '"未知地区" | @uri')-tuic-$ip"
done
wget() { return 1; }
info
expect "${is_url##*#}" "$(jq -nr '"未知地区" | @uri')-tuic-$ip"
SB_NODE_PREFIX='A+B #1' info
expect "${is_url##*#}" "A%2BB%20%231-tuic-$ip"
echo 'Location, fallback, VMess and URI checks passed.'
