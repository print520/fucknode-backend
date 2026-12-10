# 功能介绍

[下载 HTML 使用手册](https://github.com/print520/fucknode-backend/releases/latest/download/fucknode-docs.zip) · [手册源文件](docs/index.html)

解压后打开 `fucknode-docs/docs/index.html`。

fucknode 后端同时支持 vmess、trojan、ss、ssr、vless、hysteria、tuic、anytls、mieru、naive 协议，支持多个面板对接，功能丰富。

fucknode 后端特点

- 专为面板对接打造，独立实现每个协议，优化内存和 CPU 性能
- 支持主流面板 webapi 对接，自动加载节点配置与上报流量
- 安装与配置简单明了，支持单实例多节点与多实例管理
- 支持 proxy protocol 获取用户真实 IP

## 功能介绍

| 功能                              | 支持情况 |
| ------------------------------- | ---- |
| 极致优化性能和内存占用                     | ✅    |
| 面板对接 api 信息自动上报与加载              | ✅    |
| 单端口多用户                          | ✅    |
| 限制用户网速 (固定限速+动态限速)              | ✅    |
| 限制用户 tcp 连接数                    | ✅    |
| 限制用户设备数 / IP 数                  | ✅    |
| 全局限制用户 IP 数 (搭配 redis)          | ✅    |
| 审计规则、白名单规则 (可远程加载配置)            | ✅    |
| 自动申请、续签 tls 证书                  | ✅    |
| dns 解析配置                        | ✅    |
| 代理出站规则与负载均衡 (可远程加载配置)           | ✅    |
| 单实例多节点对接                        | ✅    |
| 多 ip 机器自动选择出口 ip (源进源出)         | ✅    |
| proxy protocol 获取真实用户 IP        | ✅    |
| 协议性能优化 (ss aead + VMess AEAD)   | ✅    |
| 错误密码攻击优化 (ss aead + VMess AEAD) | ✅    |

### 支持的面板

| 面板 | v2ray | trojan | ss | ssr | vless | hysteria | tuic | anytls | mieru |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| xboard | ✅ | ✅ | ✅(密码单端口) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| v2node | ✅ | ✅ | ✅(密码单端口) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| xiaoborad | ✅ | ✅ | ✅(密码单端口) | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ |
| v2board | ✅ | ✅ | ✅(密码单端口) | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ |
| ppanel | ✅ | ✅ | ✅(密码单端口) | ❌ | ✅ | ✅ | ✅ | ✅ | ❌ |
| sspanel | ✅ | ✅ | ✅(密码单端口) | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ |

- `v2node` 通过 `/api/v2/server/config` 获取节点配置，请求携带 `node_type=v2node`，节点协议由面板返回。
- `xiaoborad` 通过 `/api/v1/server/UniProxy/config` 获取原版 UniProxy 节点配置。原版 V2Board 1.7.x 也使用此类型，并需填写 `server_type`。
- `v2board` 也使用 V2 节点配置接口，由独立的 V2Board 客户端处理。

### v2ray 后端类型支持的协议

| 协议        | tcp | tls | websocket | http2 | grpc | httpupgrade | xhttp |
| --------- | --- | --- | --------- | ----- | ---- | ----------- | ----- |
| VMessMD5  | ✅   | ✅   | ✅         | ✅     | ✅    | ✅           | ✅     |
| VMessAEAD | ✅   | ✅   | ✅         | ✅     | ✅    | ✅           | ✅     |

### trojan 后端类型支持的协议

| 协议 | tls | reality | websocket | grpc | httpupgrade | xhttp |
| --- | --- | --- | --- | --- | --- | --- |
| trojan | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

### ss 后端类型支持的加密

| 加密 | 混淆 / 插件 |
| --- | --- |
| chacha20-ietf-poly1305 | simple_obfs_http / simple_obfs_tls |
| aes-128-gcm | v2ray-plugin |
| aes-192-gcm | gost-plugin |
| aes-256-gcm | ShadowTLS v3 |
| 2022-blake3-aes-128-gcm | ResTLS |
| 2022-blake3-aes-256-gcm | KCPTun (需额外安装 `kcptun-server`) |
| 2022-blake3-chacha20-poly1305 | *(单用户，SIP022/023 无 EIH)* |

### ssr 后端类型支持的加密
>混淆+协议单端口支持以下加密、协议、混淆


| 加密                      | 协议               | 混淆                 |
| ----------------------- | ---------------- | ------------------ |
| none                    | origin           | plain              |
| rc4                     | auth_aes128_md5  | http_simple        |
| rc4-md5                 | auth_aes128_sha1 | http_post          |
| aes-128-cfb             | auth_chain_a     | tls1.2_ticket_auth |
| aes-192-cfb             | auth_chain_b     | simple_obfs_http   |
| aes-256-cfb             | auth_chain_c     | simple_obfs_tls    |
| aes-128-ctr             | auth_chain_d     |                    |
| aes-192-ctr             | auth_chain_e     |                    |
| aes-256-ctr             | auth_chain_f     |                    |
| aes-128-ofb             |                  |                    |
| aes-192-ofb             |                  |                    |
| aes-256-ofb             |                  |                    |
| chacha20                |                  |                    |
| chacha20-ietf           |                  |                    |
| salsa20                 |                  |                    |
| aes-128-gcm             |                  |                    |
| aes-192-gcm             |                  |                    |
| aes-256-gcm             |                  |                    |
| chacha20-ietf-poly1305  |                  |                    |


### vless 后端类型支持的协议

| 协议 | tls | reality | websocket | http2 | grpc | httpupgrade | xhttp |
| --- | --- | --- | --- | --- | --- | --- | --- |
| vless | ✅ | ✅(xtls-rprx-vision) | ✅ | ✅ | ✅ | ✅ | ✅ |
| vless 加密 | ✅ | ✅(xtls-rprx-vision) | ✅ | ✅ | ✅ | ✅ | ✅ |

### hysteria 后端类型支持的协议

| 协议 | 支持情况 |
| --- | --- |
| hysteria v1 / v2 | ✅ |

### tuic 后端类型支持的协议

| 协议 | 支持情况 |
| --- | --- |
| tuic v4 / v5 | ✅ |

### anytls 后端类型支持的协议

| 协议 | 支持情况 |
| --- | --- |
| anytls v1+v2 | ✅ |
| anytls paddingScheme | ✅ |

### mieru 后端类型支持的协议

| 协议 | 支持情况 |
| --- | --- |
| mieru 协议 | ✅ |

### 其它协议

| 协议 | 支持情况 |
| --- | --- |
| naive | ✅（支持 HTTP/2 与 HTTP/1.1 over TLS，不支持 HTTP/3 QUIC） |
| http / socks5 | ✅（通用入站协议，面板对接表未单列） |
| ssr | ✅（仅 TCP，支持 `aes-128/192/256-cfb` + `auth_aes128_md5/sha1` + `obfs=plain`） |

---

# fucknode 安装与配置

## 一键安装

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/print520/fucknode-backend/main/scripts/install.sh)
```

## 离线包安装

从 [GitHub Releases](https://github.com/print520/fucknode-backend/releases) 下载与你的架构匹配的安装包和 SHA-256 文件。

```bash
sha256sum -c fucknode-linux-amd64.tar.gz.sha256
tar -xzf fucknode-linux-amd64.tar.gz

mkdir -p /usr/local/fucknode /etc/fucknode
install -m 755 fucknode/fucknode /usr/local/fucknode/fucknode
install -m 755 fucknode/fucknode.sh /usr/local/bin/fucknode
cp -n fucknode/example/* /etc/fucknode/

cp fucknode/fucknode.service /etc/systemd/system/fucknode.service
cp fucknode/fucknode@.service /etc/systemd/system/fucknode@.service
systemctl daemon-reload
```

### fucknode 管理命令

```text
fucknode                              - 显示管理菜单 (功能更多)
fucknode list                         - 列出已有的实例及状态
fucknode new <name> [k1=v1 ...]       - 新建实例 (继承 default 配置并叠加参数)
fucknode remove <name> [name...]      - 移除实例
fucknode rename <old_name> <new_name> - 重命名实例
fucknode start [name]                 - 启动实例
fucknode stop [name]                  - 停止实例
fucknode restart [name]               - 重启实例
fucknode enable [name]                - 设置实例开机自启
fucknode disable [name]               - 取消实例开机自启
fucknode log [name]                   - 查看实例日志 (默认 1000 行)
fucknode log [name] -f                - 持续输出实例日志
fucknode config [name]                - 查看实例配置文件
fucknode config [name] k1=v1 k2=v2    - 修改或新增配置
fucknode uninstall                    - 完全卸载 fucknode
fucknode version                      - 查看版本
```

### ① 使用 fucknode 命令自动配置

自动配置 `/etc/fucknode/fucknode.conf`，可填写任意数量的配置信息，示例：

```bash
# XBoard 对接示例
fucknode config type=xboard node_id=1 webapi_url=https://panel.example.com webapi_key=your_token_here

# v2node 对接示例 (V2 节点配置接口，自动识别协议)
fucknode config type=v2node node_id=1 webapi_url=https://panel.example.com webapi_key=your_token_here

# xiaoborad 对接示例 (原版 UniProxy 接口，必须指定 server_type)
fucknode config type=xiaoborad node_id=7 server_type=vless webapi_url=https://panel.example.com webapi_key=your_token_here

# PPanel 对接示例
fucknode config type=ppanel node_id=1 webapi_url=https://panel.example.com webapi_key=your_secret_key

# V2Board 对接示例
fucknode config type=v2board node_id=2 webapi_url=https://v2b.example.com webapi_key=v2b_key

# SSPanel 对接示例
fucknode config type=sspanel node_id=3 webapi_url=https://sspanel.example.com webapi_key=uim_key
```

### ② 手动编辑配置文件

直接编辑 `/etc/fucknode/fucknode.conf` 文件，每行一个配置，以下为示例：

```ini
type=xboard
node_id=1
webapi_url=https://xxx.com/
webapi_key=xxx
```

### 多实例管理

- 内置 `default` 实例：`/etc/fucknode/fucknode.conf`，不可移除
- 其他自定义实例 `<name>`：`/etc/fucknode/<name>/fucknode.conf`

```bash
# 新建一个名为 node2 的实例（以 default 配置为模板，叠加自定义配置）
fucknode new node2 node_id=2

# 也可以在新建时覆盖更多配置
fucknode new node3 type=xboard node_id=3 webapi_url=https://xxx.com/ webapi_key=xxx

# 启动 node2 实例
fucknode start node2

# 设置 node2 实例开机自启
fucknode enable node2

# 查看 node2 实例日志（持续输出）
fucknode log node2 -f

# 修改 node2 实例配置
fucknode config node2 node_id=3

# 查看所有实例及状态
fucknode list

# 移除 node2 实例（支持同时移除多个）
fucknode remove node2
```

---

## docker 安装

### 一、使用 docker-compose 运行

> 推荐使用 `network_mode: host`，自动映射同位端口，提升 udp nat 等级
>
> 在 `environment` 下添加、修改需要的参数，填写 `false` 或 `true` 时需加单引号

```yaml
services:
  fucknode:
    image: fucknode:local   # 或使用仓库镜像
    restart: on-failure
    network_mode: host
    environment:
      type: xboard
      node_id: 1
      webapi_url: https://xxx.com/
      webapi_key: xxxxxx
      forbidden_bit_torrent: 'true'
      # 若将 type 改为 xiaoborad，请填写对应的节点协议，例如 server_type: vless
    volumes:
      - "/etc/fucknode/:/etc/fucknode/"
```

#### docker-compose 常用命令

```bash
docker compose up                   # 前台启动，观察日志
docker compose up -d                # 后台启动
docker compose logs --tail=500      # 查看最近 500 行日志
docker compose down                 # 停止并删除容器
docker compose restart              # 重启
```

### 二、使用 docker 命令直接运行

```bash
docker run --restart=on-failure --name fucknode -d \
  -v /etc/fucknode/:/etc/fucknode/ --network host \
  -e type=xboard \
  -e node_id=1 \
  -e webapi_url=https://xxx.com/ \
  -e webapi_key=xxxxxx \
  fucknode:local
```

> 挂载空目录 `/etc/fucknode/` 时可直接通过 `-e` / `environment` 环境变量启动，无需提前准备 `fucknode.conf`。

#### docker 常用命令

```bash
docker ps                           # 查看正在运行的容器
docker ps -a                        # 查看所有容器
docker logs -f fucknode             # 持续查看日志
docker restart fucknode             # 重启容器
docker rm -f fucknode               # 删除容器
```

---

## 基础配置（必填）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `type` | `xboard` | 面板类型，可选 `xboard`、`v2board`、`v2node`、`xiaoborad`、`ppanel`、`sspanel`（兼容 `sspanel-uim`） |
| `server_type` | 无 | `xiaoborad` 必填，也可用 `node_type`。支持 `vmess`、`vless`、`trojan`、`shadowsocks`、`hysteria`、`hysteria2`、`tuic`、`anytls`、`mieru`、`naive` |
| `node_id` | `1` | 节点 id，可配置多个，以逗号分隔：`1,2,3` |

`xiaoborad` 对接多个节点时，可以为所有节点填写同一个 `server_type`，也可以按 `node_id` 顺序填写逗号分隔的协议列表。若需要单独覆盖某个节点的协议，在 `[node_节点ID]` 下设置 `server_type` 或 `node_type`。

## 对接配置（必填）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `webapi_url` | 无 | 面板 webapi 地址，一般就是主页地址 |
| `webapi_key` | 无 | webapi 通信密钥 |

## dns 配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `default_dns` | 无 | 要使用的 dns 地址，以逗号分隔；未配置 `dns.yml` 且留空时使用内置 DoT（`1.1.1.1:853,8.8.8.8:853`） |
| `dns_cache_time` | `10` | dns 缓存时间，单位分钟 |
| `dns_strategy` | `ipv4_first` | dns 解析策略，可选：`ipv4_first`、`ipv4_only`、`ipv6_first`、`ipv6_only` |
| `dns_config_url` | 无 | 从 url 中加载 dns 规则配置，并自动更新。留空则从本地 `dns.yml` 加载 |

## v2ray 特殊配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `v2ray_fallback_addr` | 无 | v2ray 回落地址，vless+tcp+tls 或 vmess+tcp+tls 下有效，若开启，则同时需设置 `tls_alpn=http/1.1` |
| `v2ray_fallback_port` | 无 | v2ray 回落端口，vless+tcp+tls 或 vmess+tcp+tls 下有效 |
| `vmess_auth_mode` | `auto` | vmess 请求头验证方式，可选值：`auto`、`md5`、`aead`，分别表示 `md5+aead`、`强制md5`、`强制aead` 三种验证方式 |
| `vmess_aead_invalid_access_enable` | `false` | 是否启用错误密码攻击优化 |
| `vmess_aead_invalid_access_count` | `30` | 错误次数 |
| `vmess_aead_invalid_access_duration` | `60` | 错误次数统计时间，单位秒 |
| `vmess_aead_invalid_access_forbidden_time` | `600` | 禁用时间，单位秒 |

## trojan 特殊配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `trojan_remote_addr` | 无 | trojan 回落地址，若开启，则同时需设置 `tls_alpn=http/1.1` |
| `trojan_remote_port` | 无 | trojan 回落端口 |

## ss 密码单端口特殊配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `ss_invalid_access_enable` | `false` | 是否启用错误密码攻击优化 |
| `ss_invalid_access_count` | `30` | 错误次数 |
| `ss_invalid_access_duration` | `60` | 错误次数统计时间，单位秒 |
| `ss_invalid_access_forbidden_time` | `600` | 禁用时间，单位秒 |

## ss 密码单端口 obfs 配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `ss_obfs_mode` | `relaxed` | 可选值：`relaxed`、`strict`、`strict_path`、`strict_host`。当设置为 `strict` 时，客户端的 path 与 host 必须与服务端一致才可连接；`strict_path` 或 `strict_host` 则表示只检查 path 或 host；设置为 `relaxed` 则不做检查。`simple_obfs_tls` 混淆没有 path，`strict` 与 `strict_host` 都只检查 host（对应客户端的 SNI），`strict_path` 等同于 `relaxed` |

## anytls 特殊配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `anytls_fallback_addr` | 无 | anytls 回落地址，若开启，则同时需设置 `tls_alpn=http/1.1` |
| `anytls_fallback_port` | 无 | anytls 回落端口 |

## mieru 特殊配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `mieru_force_user_hint` | `false` | 是否强制要求 mieru 客户端发送 user hint，开启后可大幅降低 mieru 协议验证用户时占用的 cpu。注意：开启后，不支持 user hint 的 mieru 客户端将无法连接 |

## tls 配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `tls_alpn` | 按传输自动选择 | TLS ALPN 配置，多协议以逗号分隔，如 `h2,http/1.1` 或 `http/1.1` |
| `tls_min_version` | 空 | tls 最低版本，可选：`1.0`、`1.1`、`1.2`、`1.3`（底层基于 rustls，实际最低支持 `1.2`） |
| `tls_max_version` | 空 | tls 最高版本，可选：`1.2`、`1.3` |
| `tls_prefer_server_cipher_suites` | `true` | 如果为 `true` 则使用服务器的最优选的密码套件 |
| `tls_cipher_suites` | 空 | 配置加密套件列表，以逗号分隔（如 `TLS_AES_256_GCM_SHA384,TLS_CHACHA20_POLY1305_SHA256`） |

## proxy_protocol 配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `proxy_protocol` | `false` | 是否启用 proxy protocol |
| `udp_proxy_protocol` | `false` | 是否接收 udp 数据包 proxy protocol 头，`ss` 和 `mieru` 可使用 |
| `force_proxy_protocol` | `false` | 启用 `proxy_protocol` 或 `udp_proxy_protocol` 后是否强制其接收 proxy protocol 协议，若开启，则必须使用 proxy protocol 中转，无法直连 |

## 增强限制用户 IP 数/设备数（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `redis_ip_limit_enable` | `false` | 是否开启 redis 全局限制 IP/设备数 |
| `redis_ip_limit_addr` | 无 | redis 地址，格式：`aaa.com:6379` |
| `redis_ip_limit_password` | 无 | redis 密码 |
| `redis_ip_limit_db` | `0` | redis 数据库编号，默认 0，无需更改 |
| `redis_ip_limit_tls` | `false` | 是否开启 redis tls 连接，redis 服务端需要启用 tls |
| `redis_ip_limit_expiry` | `60` | 缓存在线 IP 的时间，单位：秒 |

## 全局限制用户连接数（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `redis_tcp_limit_enable` | `false` | 是否开启 redis 全局限制用户连接数 |
| `redis_tcp_limit_addr` | 无 | redis 地址，格式：`aaa.com:6379` |
| `redis_tcp_limit_password` | 无 | redis 密码 |
| `redis_tcp_limit_db` | `0` | redis 数据库编号，默认 0，无需更改 |
| `redis_tcp_limit_tls` | `false` | 是否开启 redis tls 连接，redis 服务端需要启用 tls |

## 动态限速相关配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `dy_limit_enable` | `false` | 动态限速总开关 |
| `dy_limit_duration` | 无 | 设置启用限速的时间段，留空表示全天限速 |
| `dy_limit_trigger_time` | `60` | 触发限速时间，秒 |
| `dy_limit_trigger_speed` | `100` | 触发限速阈值，Mbps |
| `dy_limit_speed` | `30` | 触发限速后的限速值，Mbps |
| `dy_limit_time` | `600` | 触发限速后的限速时间，秒 |
| `dy_limit_white_user_id` | 无 | 动态限速用户白名单，填写用户 id，以 `,` 分隔多个用户 id，在白名单的用户永远不会被动态限速 |

## 多路由多出口负载均衡配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `routes_url` | 无 | 从 url 中加载路由配置，并自动更新。留空则从本地文件加载 |

## 审计规则配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `block_list_url` | 无 | 从 url 中加载审计规则配置，并自动更新。留空则从本地文件加载 |
| `block_list_white_user_id` | 无 | 审计规则白名单用户 ID，多个用英文逗号分隔，例如 `12345,23456`，白名单内的用户不受审计规则限制 |

## 白名单规则配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `white_list_url` | 无 | 从 url 中加载白名单规则配置，并自动更新。留空则从本地文件加载 |

## 用户 IP 缓存配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `ip_user_cache_time` | `1` | 用户 IP 缓存时间，单位：小时 |
| `ip_user_cache_save_enable` | `true` | 用户 IP 缓存是否自动保存到硬盘，可有效解决重启后缓存丢失的问题，建议开启 |
| `ip_user_cache_save_dir` | `/etc/fucknode/` | 用户 IP 缓存保存文件夹 |

## 网络配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `listen` | `0.0.0.0` | 实例级监听地址。留空或填 `all` 时使用 IPv4 通配地址。逗号列表按节点顺序分配，每个节点绑定一个地址。详见 [监听地址](docs/index.html#listen) |
| `tcp_timeout` | `300` | 空闲 tcp 连接超时时间，单位：秒，设置 `0` 表示不超时 |
| `udp_timeout` | `300` | 空闲 udp 连接超时时间，单位：秒 |
| `mptcp` | `false` | 是否开启监听 MPTCP，注意：此开关只表示开启，实际效果取决于网络和系统是否支持 |

## geo 文件配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `geo_update_enable` | `false` | 是否启用 `geosite.dat` 和 `geoip.dat` 文件自动更新 |
| `geo_update_interval` | `24` | `geosite.dat` 和 `geoip.dat` 文件更新间隔，单位：小时 |
| `geo_site_url` | 无 | `geosite.dat` 文件下载地址 |
| `geo_ip_url` | 无 | `geoip.dat` 文件下载地址 |

## 用户相关配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `user_conn_limit` | `0` | 限制每名用户正在使用的 IP 数，达到限制后该用户无法使用新的 IP 进行连接，0 表示不限制，若面板也下发相同功能的参数，则取两者的最低限制 |
| `user_tcp_limit` | `0` | 限制每名用户正在使用的 tcp 连接数，达到限制后该用户无法建立新的 tcp 连接，0 表示不限制。默认为单节点限制，所有节点合计限制参考全局限制用户连接数 |
| `user_speed_limit` | `0` | 用户限速，单位 Mbps，0 为不限制，若面板也下发相同功能的参数，则取两者的最低限制 |
| `node_speed_limit` | `0` | 节点总限速，单位 Mbps，0 为不限速，若面板也下发相同功能的参数，则取两者的最低限制 |
| `user_ip_limit_cidr_prefix_v4` | `32` | 设置用户 ipv4 cidr 前缀值，假设设置为 `24`，当用户使用 `192.168.1.0/24` 下的任意 ip 进行访问，都将被视为同一 ip `192.168.1.0`，上报 ip 也将只上报 `192.168.1.0` |
| `user_ip_limit_cidr_prefix_v6` | `64` | 设置用户 ipv6 cidr 前缀值，具体作用同上 |
| `submit_real_ip` | `false` | 当设置为 `true` 时，配置 `user_ip_limit_cidr_prefix_v4` 和 `user_ip_limit_cidr_prefix_v6` 后上报用户真实 ip 给面板，而不是掩码后的 ip |

## 访问日志配置（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `access_log_enable` | `false` | 是否记录用户访问日志 |
| `access_log_mode` | `local` | 访问日志保存模式，可选：`local` 保存到本地文件、`clickhouse` 保存到 ClickHouse |
| `access_log_dir` | `/etc/fucknode/access_log` | `local` 模式下访问日志保存的文件夹 |
| `access_log_retention_hours` | `72` | 访问日志保存小时数，超过时长的日志文件将自动删除，设置为 0 表示永久保存。仅 `local` 模式生效，`clickhouse` 模式下不生效 |

### ClickHouse 模式（可选）

`access_log_mode=clickhouse` 时生效，通过 ClickHouse 的 HTTP 接口批量写入。

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `access_log_clickhouse_addr` | `http://127.0.0.1:8123` | ClickHouse HTTP 地址，如 `127.0.0.1:8123`，不带端口时 http 默认 8123、https 默认 8443 |
| `access_log_clickhouse_tls` | `false` | 是否使用 https 连接，开启后不带端口时默认 8443 |
| `access_log_clickhouse_database` | `fucknode` | 库名 |
| `access_log_clickhouse_table` | `access_log` | 表名 |
| `access_log_clickhouse_user` | `default` | 用户名 |
| `access_log_clickhouse_password` | 空 | 密码 |
| `access_log_clickhouse_batch_size` | `1000` | 单批最大写入条数 |
| `access_log_clickhouse_auto_create` | `true` | 是否自动建库建表，关闭时需自行提前建表 |

## 其它杂项（可选）

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `check_interval` | `60` | 节点同步间隔时间，单位秒（最低 `10`） |
| `submit_interval` | `60` | 提交数据间隔时间，单位秒（最低 `10`） |
| `random_interval_range` | `10` | 随机化 `check_interval` 与 `submit_interval` 间隔时间，分散面板 webapi 压力 |
| `force_close_ssl` | `false` | 设为 `true` 可强制关闭 tls，便于使用其他工具反代 tls |
| `forbidden_bit_torrent` | `true` | 禁止 BT 下载，此项并不是万能的，请使用其它方式辅助禁止 BT 下载，例如 iptables |
| `auto_update` | `false` | 每天自动检查并更新稳定版，仅脚本安装的可自动重启，docker 需手动重启 |
| `log_level` | `info` | 日志等级：`debug`、`info`、`warn`、`error` |
| `log_file_dir` | 空 | 指定日志保存的文件夹，按天保存；留空则不保存日志到文件，只输出到控制台 |
| `log_file_retention_days` | `7` | 日志保存天数，超过天数的日志文件将自动删除 |
| `auto_out_ip` | `false` | 是否开启源进源出，在多 IP 机器上，自动识别入口 IP，并作为出口 IP 进行远程连接 |
| `domain_sniff` | `true` | 是否开启主动探测域名 |
| `sniff_redirect` | `false` | 是否开启探测域名重解析，当开启后，若客户端只传 IP 地址，则尝试探测域名并重新解析新 IP 地址进行访问 |
| `sniff_timeout` | `500` | 探测域名时等待客户端首包的超时时间，单位：毫秒，设置为 0 表示不超时 |
| `forbidden_ports` | 无 | 禁止代理的端口，支持单个端口和端口段的形式，以逗号分隔，例：`25,465,1-100,200` |
| `ban_private_ip` | `true` | 是否禁止代理内网 ip |
| `detect_packet` | `false` | 启用后使用审计规则中的正则表达式检测明文数据包（只检测每个连接的第一个数据包） |
| `detect_packet_max_len` | `4096` | `detect_packet` 最大检测长度（字节），若第一个数据包长度大于设定值，则截断进行检测 |
| `submit_alive_ip_min_traffic` | `0` | 在线 IP 阈值流量，单位 KB，一个上报周期内，若用户使用的流量低于阈值，则不上报该用户的在线 IP |
| `submit_traffic_min_traffic` | `0` | 阈值流量，单位 KB，一个上报周期内，若用户使用的流量低于阈值，则不上报该用户的流量数据 |

## 证书配置参数

### ① 自定义证书文件路径

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `cert_file` | 无 | 证书文件路径 |
| `key_file` | 无 | 密钥文件路径 |

### ② http 验证自动申请证书

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `cert_domain` | 无 | 域名 |
| `cert_mode` | 无 | 填 `http` |
| `cert_key_length` | `ec-256` | 留空默认申请 `ec-256` 证书，支持 `ec-256` 或 `ec-384` |

### ③ dns 验证自动申请证书

支持 `acme.sh` 一百多种 DNS 服务商：

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `cert_domain` | 无 | 域名 |
| `cert_mode` | `http` | 必填：`dns` |
| `cert_key_length` | 无 | 留空则申请 RSA 证书，填写 `ec-256` 或 `ec-384` 则申请 ECC 证书 |
| `dns_provider` | 无 | DNS 服务商名称（如 `dns_cf`、`dns_dp`） |
| `DNS_xxx` | 无 | 需要配置的邮箱、密钥等（区分大小写，自动去掉 `DNS_` 前缀传给 `acme.sh`） |

CloudFlare 配置示例：

```ini
cert_domain=xxx.com
cert_mode=dns
cert_key_length=ec-256
dns_provider=dns_cf

DNS_CF_Token=xxxxx
DNS_CF_Account_ID=xxxxx
```

DNSPod 配置示例：

```ini
cert_domain=xxx.com
cert_mode=dns
cert_key_length=ec-256
dns_provider=dns_dp

DNS_DP_Id=111
DNS_DP_Key=xxxxx
```

其它的 DNS 服务商均可参考：`https://github.com/acmesh-official/acme.sh/wiki/dnsapi`（将 `--dns dns_xxx` 填到 `dns_provider`，环境变量加上 `DNS_` 前缀写入配置，区分大小写，系统需已安装 `acme.sh`）。

### ④ 自签名证书

| 参数名 | 默认值 | 说明 |
| --- | --- | --- |
| `cert_domain` | 无 | 域名 |
| `cert_mode` | 无 | 必填：`self` |
