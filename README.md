# FuckNode

为使用 systemd 的 Linux amd64 和 arm64 服务器提供安装包。

以 root 身份运行以下命令安装最新稳定版。

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/print520/fucknode-backend/main/scripts/install.sh)
```

可在命令末尾传入版本标签来安装指定版本。使用 `fucknode setup` 配置默认实例，使用 `fucknode version` 查看版本，使用 `fucknode update` 升级。

离线安装包及 SHA-256 校验文件可从 [GitHub Releases](https://github.com/print520/fucknode-backend/releases) 下载。
