# sing-box-geo

分享链接和二维码中的节点名称会自动加上中文 **国家+地区** 前缀，后面保留原来的传输方式和 IP 或域名。

```text
美国+加利福尼亚州-hysteria2-203.0.113.10
日本+东京-ws-example.org
```

## 全新安装

在支持 systemd 或 OpenRC 的 Linux 服务器上以 root 身份运行。需要 Bash、wget 和可用的 CA 证书。支持 amd64 和 arm64。默认创建 Hysteria2 配置。

```bash
bash <(wget -qO- https://raw.githubusercontent.com/Elio668/sing-box-geo/main/install.sh)
```

安装和 `sb update.sh` 都从[本仓库的 Releases](https://github.com/Elio668/sing-box-geo/releases) 下载管理脚本。sing-box 内核仍从 [SagerNet/sing-box](https://github.com/SagerNet/sing-box) 获取。

## 已安装原版

仅适用于按 233boy/sing-box 标准目录安装的服务器。以下命令会备份管理脚本并切换到本仓库，保留原有配置、证书和内核。请勿为改名运行 `sb reinstall`，该命令会卸载现有配置。

```bash
(
  set -e
  cd /etc/sing-box
  test -f sh/src/core.sh && test -f sh/sing-box.sh || exit 1
  tmp=$(mktemp -d /etc/sing-box/geo.XXXXXXXX)
  wget -O "$tmp/code.tar.gz" https://github.com/Elio668/sing-box-geo/releases/latest/download/code.tar.gz
  mkdir "$tmp/sh"
  tar -xzf "$tmp/code.tar.gz" -C "$tmp/sh"
  test -s "$tmp/sh/src/core.sh"
  chmod +x "$tmp/sh/sing-box.sh"
  mv sh "$tmp/backup"
  if ! mv "$tmp/sh" sh; then mv "$tmp/backup" sh; exit 1; fi
  echo "原脚本已备份到 $tmp/backup"
)
```

运行 `sb url` 获取新链接，或用 `sb qr` 显示二维码。已导入客户端的旧节点需要重新导入才能看到新名字。分享链接和二维码含有连接凭据，请勿公开。

## 地区识别

- 生成链接时，脚本通过 HTTPS 向 [ipwho.is](https://ipwhois.io/documentation) 查询服务器公网 IP。只有域名、没有已知 IP 时，按请求的出口 IP 查询。查询不包含节点域名、密码或 UUID。
- 优先使用省、州或地区，缺失或与国家重名时尝试城市。只能查到国家时显示国家，查询失败时显示 `未知地区`。IP 归属地可能与机房实际位置有差异。
- 普通链接中的中文和加号使用 URL 编码，VMess 将名称写入 JSON 的 `ps` 字段。客户端导入后可看到中文。
- 如需跳过本次定位并手动指定名称前缀，可运行 `SB_NODE_PREFIX='日本+东京' sb url`。

## 来源与许可

本仓库由 Elio668 于 2026-12-14 基于 [233boy/sing-box 的 6082f1b 版本](https://github.com/233boy/sing-box/tree/6082f1bf70ed4550a5fbd5c9fe147ba5228189d5) 修改，沿用 [GPL-3.0](LICENSE)。改动包括节点名称、脚本发布及更新来源、HTTPS 证书验证和缺少 `shuf` 时的兼容性修复。

## 管理命令

运行 `sb help` 查看帮助。更多管理命令可参考[原项目文档](https://233boy.com/sing-box/sing-box-script/)。

```
Usage: sing-box [options]... [args]...

基本:
   v, version                                      显示当前版本
   ip                                              返回当前主机的 IP
   pbk                                             同等于 sing-box generate reality-keypair
   get-port                                        返回一个可用的端口
   ss2022                                          返回一个可用于 Shadowsocks 2022 的密码

一般:
   a, add [protocol] [args... | auto]              添加配置
   c, change [name] [option] [args... | auto]      更改配置
   d, del [name]                                   删除配置**
   i, info [name]                                  查看配置
   qr [name]                                       二维码信息
   url [name]                                      URL 信息
   log                                             查看日志
更改:
   full [name] [...]                               更改多个参数
   id [name] [uuid | auto]                         更改 UUID
   host [name] [domain]                            更改域名
   port [name] [port | auto]                       更改端口
   path [name] [path | auto]                       更改路径
   passwd [name] [password | auto]                 更改密码
   key [name] [Private key | auto] [Public key]    更改密钥
   method [name] [method | auto]                   更改加密方式
   sni [name] [ ip | domain]                       更改 serverName
   new [name] [...]                                更改协议
   web [name] [domain]                             更改伪装网站

进阶:
   dns [...]                                       设置 DNS
   dd, ddel [name...]                              删除多个配置**
   fix [name]                                      修复一个配置
   fix-all                                         修复全部配置
   fix-caddyfile                                   修复 Caddyfile
   fix-config.json                                 修复 config.json
   import                                          导入 sing-box/v2ray 脚本配置

管理:
   un, uninstall                                   卸载
   u, update [core | sh | caddy] [ver]             更新
   U, update.sh                                    更新脚本
   s, status                                       运行状态
   start, stop, restart [caddy]                    启动, 停止, 重启
   t, test                                         测试运行
   reinstall                                       重装脚本

测试:
   debug [name]                                    显示一些 debug 信息, 仅供参考
   gen [...]                                       同等于 add, 但只显示 JSON 内容, 不创建文件, 测试使用
   no-auto-tls [...]                               同等于 add, 但禁止自动配置 TLS, 可用于 *TLS 相关协议
其他:
   bbr                                             启用 BBR, 如果支持
   bin [...]                                       运行 sing-box 命令, 例如: sing-box bin help
   [...] [...]                                     兼容绝大多数的 sing-box 命令, 例如: sing-box generate uuid
   h, help                                         显示此帮助界面

谨慎使用 del, ddel, 此选项会直接删除配置; 无需确认
反馈问题) https://github.com/Elio668/sing-box-geo/issues
文档(doc) https://233boy.com/sing-box/sing-box-script/
```
