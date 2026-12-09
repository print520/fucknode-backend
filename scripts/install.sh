#!/bin/bash

GITHUB_REPO="${FUCKNODE_REPO:-print520/fucknode-backend}"

red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
plain='\033[0m'

# check root
[[ $EUID -ne 0 ]] && echo -e "${red}错误：${plain} 必须使用root用户运行此脚本！\n" && exit 1

if [[ $(uname -s) != Linux ]]; then
    echo "此安装脚本用于 Linux。" >&2
    exit 1
fi

case "$(uname -m)" in
    x86_64|amd64) arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) echo "仅支持 Linux amd64 和 arm64。" >&2; exit 1 ;;
esac

echo "架构: ${arch}"

if [ "$(getconf WORD_BIT)" != '32' ] && [ "$(getconf LONG_BIT)" != '64' ]; then
    echo "本软件不支持 32 位系统(x86)，请使用 64 位系统(x86_64)，如果检测有误，请联系作者"
    exit 2
fi

install_base() {
    if command -v yum >/dev/null 2>&1; then
        yum install epel-release -y || return 1
        yum install wget curl tar crontabs socat tzdata -y
    elif command -v apt >/dev/null 2>&1; then
        apt install wget curl tar cron socat tzdata -y
    else
        echo "此脚本支持使用 apt 或 yum 的 systemd 系统。" >&2
        return 1
    fi
}

# 0: running, 1: not running, 2: not installed
check_status() {
    if [[ ! -f /etc/systemd/system/fucknode.service ]]; then
        return 2
    fi
    temp=$(systemctl status fucknode | grep Active | awk '{print $3}' | cut -d "(" -f2 | cut -d ")" -f1)
    if [[ x"${temp}" == x"running" ]]; then
        return 0
    else
        return 1
    fi
}

install_acme() {
    curl https://get.acme.sh | sh
    /root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
}

download_release() {
    local version="${1#v}"
    local asset="fucknode-linux-${arch}.tar.gz"
    local archive="$staging_dir/$asset"
    local repo_url="https://github.com/${GITHUB_REPO}/releases"
    local download_url expected_sha actual_sha

    if [[ -z "$version" ]]; then
        download_url="$repo_url/latest/download/$asset"
        wget -O "$archive" "$download_url" || return 1
    else
        download_url="$repo_url/download/v$version/$asset"
        if ! wget -O "$archive" "$download_url"; then
            download_url="$repo_url/download/$version/$asset"
            wget -O "$archive" "$download_url" || return 1
        fi
    fi

    if ! wget -q -O "$archive.sha256" "$download_url.sha256"; then
        echo "下载 SHA-256 校验文件失败，安装已中止。" >&2
        return 1
    fi
    expected_sha=$(awk 'NR == 1 {print $1}' "$archive.sha256")
    if command -v sha256sum >/dev/null 2>&1; then
        actual_sha=$(sha256sum "$archive" | awk '{print $1}')
    elif command -v shasum >/dev/null 2>&1; then
        actual_sha=$(shasum -a 256 "$archive" | awk '{print $1}')
    else
        echo "缺少 SHA-256 校验工具。" >&2
        return 1
    fi
    if [[ -z "$expected_sha" || "$expected_sha" != "$actual_sha" ]]; then
        echo "SHA-256 校验失败，安装已中止。" >&2
        return 1
    fi
    echo -e "${green}SHA-256 校验通过${plain}"

    tar -xzf "$archive" -C "$staging_dir" || return 1
    local package="$staging_dir/fucknode"
    if [[ ! -x "$package/fucknode" || ! -f "$package/fucknode.sh" ||
          ! -f "$package/fucknode.service" || ! -f "$package/fucknode@.service" ]] ||
       [[ ! -f "$package/example/fucknode.conf" && ! -f "$package/fucknode.conf" ]]; then
        echo "Release 安装包缺少必需文件。" >&2
        return 1
    fi
}

cleanup_install() {
    if [[ -e "$staging_dir/previous" && ! -e /usr/local/fucknode ]]; then
        if ! mv "$staging_dir/previous" /usr/local/fucknode; then
            echo "原安装保存在 $staging_dir/previous。" >&2
            return
        fi
    fi
    rm -rf -- "$staging_dir"
}

install_management_script() {
    local pending_script
    pending_script=$(mktemp /usr/bin/.fucknode.XXXXXX) || return 1
    if ! install -m 755 "$1" "$pending_script" || ! mv -f "$pending_script" /usr/bin/fucknode; then
        rm -f -- "$pending_script"
        return 1
    fi
    ln -sf /usr/bin/fucknode /usr/local/bin/fucknode
}

install_fucknode() {
    if [[ -e /usr/local/fucknode ]]; then
        mv /usr/local/fucknode "$staging_dir/previous" || return 1
    fi
    mv "$staging_dir/fucknode" /usr/local/fucknode || return 1
    cd /usr/local/fucknode || return 1
    local installed_version
    installed_version=$(./fucknode --version 2>/dev/null || true)
    mkdir /etc/fucknode/ -p
    rm /etc/systemd/system/fucknode.service -f
    rm /etc/systemd/system/fucknode@.service -f
    cp -f fucknode.service /etc/systemd/system/
    cp -f fucknode@.service /etc/systemd/system/
    sed -i 's/\r$//' /etc/systemd/system/fucknode.service /etc/systemd/system/fucknode@.service 2>/dev/null || true
    if [[ -d /etc/sysctl.d ]]; then
        cat > /etc/sysctl.d/99-fucknode-quic.conf <<'SYSCTL_EOF'
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.core.rmem_default = 2097152
net.core.wmem_default = 2097152
SYSCTL_EOF
        sysctl -p /etc/sysctl.d/99-fucknode-quic.conf >/dev/null 2>&1 || true
    fi
    systemctl daemon-reload
    systemctl stop fucknode
    systemctl enable fucknode
    echo -e "${green}${installed_version:-fucknode}${plain} 安装完成，已设置开机自启"

    local example_dir="."
    if [[ -d example ]]; then
        example_dir="example"
    fi

    if [[ ! -f /etc/fucknode/fucknode.conf ]]; then
        cp "${example_dir}/fucknode.conf" /etc/fucknode/
        echo -e ""
        echo -e "全新安装，请先配置必要的内容"
    else
        systemctl start fucknode
        sleep 2
        check_status
        echo -e ""
        if [[ $? == 0 ]]; then
            echo -e "${green}fucknode 重启成功${plain}"
        else
            echo -e "${red}fucknode 可能启动失败，请稍后使用 fucknode log 查看日志信息${plain}"
        fi
    fi

    if [[ ! -f /etc/fucknode/blockList && -f "${example_dir}/blockList" ]]; then
        cp "${example_dir}/blockList" /etc/fucknode/
    fi
    if [[ ! -f /etc/fucknode/whiteList && -f "${example_dir}/whiteList" ]]; then
        cp "${example_dir}/whiteList" /etc/fucknode/
    fi
    if [[ ! -f /etc/fucknode/dns.yml && -f "${example_dir}/dns.yml" ]]; then
        cp "${example_dir}/dns.yml" /etc/fucknode/
    fi
    if [[ ! -f /etc/fucknode/routes.toml && -f "${example_dir}/routes.toml" ]]; then
        cp "${example_dir}/routes.toml" /etc/fucknode/
    fi

    install_management_script /usr/local/fucknode/fucknode.sh || return 1

    echo -e ""
    echo "fucknode 管理脚本使用方法: "
    echo "----------------------------------------------------------"
    echo "fucknode                              - 显示管理菜单 (功能更多)"
    echo "fucknode list                         - 列出已有的实例及状态"
    echo "fucknode new <name> [k1=v1 ...]       - 新建实例"
    echo "fucknode remove <name> [name...]      - 移除实例"
    echo "fucknode rename <old_name> <new_name> - 重命名实例"
    echo "fucknode start [name]                 - 启动实例"
    echo "fucknode stop [name]                  - 停止实例"
    echo "fucknode restart [name]               - 重启实例"
    echo "fucknode enable [name]                - 设置实例开机自启"
    echo "fucknode disable [name]               - 取消实例开机自启"
    echo "fucknode log [name]                   - 查看实例日志(默认 1000 行)"
    echo "fucknode log [name] -f                - 持续输出实例日志"
    echo "fucknode config [name]                - 查看实例配置文件"
    echo "fucknode config [name] k1=v1 k2=v2    - 修改或新增配置"
    echo "fucknode update [version]             - 安装/更新 fucknode"
    echo "fucknode uninstall                    - 完全卸载 fucknode"
    echo "fucknode self-update                  - 更新管理脚本"
    echo "fucknode version                      - 查看版本"
    echo "----------------------------------------------------------"
}

apply_configs() {
    local conf_file="/etc/fucknode/fucknode.conf"
    if [[ ! -f ${conf_file} ]]; then
        echo -e "${red}配置文件 ${conf_file} 不存在，跳过配置写入${plain}"
        return
    fi
    for kv in "$@"; do
        local key="${kv%%=*}"
        local value="${kv#*=}"
        if [[ -z "${key}" || "${key}" == "${kv}" ]]; then
            echo -e "${yellow}忽略无效配置参数: ${kv}${plain}"
            continue
        fi
        local esc_value
        esc_value=$(printf '%s\n' "${value}" | sed -e 's/[\/&|]/\\&/g')
        if grep -Eq "^[[:space:]]*${key}[[:space:]]*=" "${conf_file}"; then
            sed -i -E "s|^[[:space:]]*${key}[[:space:]]*=.*|${key}=${esc_value}|" "${conf_file}"
            echo -e "${green}已更新配置项 ${key}${plain}"
        else
            echo "${key}=${value}" >> "${conf_file}"
            echo -e "${green}已添加配置项 ${key}${plain}"
        fi
    done
}

if [[ "${1:-}" == "--self-update" ]]; then
    staging_dir=$(mktemp -d /usr/local/.fucknode-install.XXXXXX) || exit 1
    trap cleanup_install EXIT
    download_release "" || exit 1
    install_management_script "$staging_dir/fucknode/fucknode.sh" || exit 1
    echo -e "${green}FuckNode 管理脚本更新完成。${plain}"
    exit 0
fi

if ! command -v systemctl >/dev/null 2>&1; then
    echo "此安装入口需要 systemd。"
    exit 1
fi

version=""
configs=()
for arg in "$@"; do
    if [[ "$arg" == *=* ]]; then
        configs+=("$arg")
    elif [[ -z "$version" ]]; then
        version="$arg"
    fi
done

echo -e "${green}开始安装${plain}"
install_base || exit 1
staging_dir=$(mktemp -d /usr/local/.fucknode-install.XXXXXX) || exit 1
trap cleanup_install EXIT
download_release "$version" || exit 1
install_acme
install_fucknode || exit 1

if [[ ${#configs[@]} -gt 0 ]]; then
    echo -e "${green}开始写入配置${plain}"
    apply_configs "${configs[@]}"
    systemctl restart fucknode
    sleep 2
    check_status
    if [[ $? == 0 ]]; then
        echo -e "${green}fucknode 重启成功${plain}"
    else
        echo -e "${red}fucknode 可能启动失败，请稍后使用 fucknode log 查看日志信息${plain}"
    fi
fi
