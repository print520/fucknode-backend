#!/bin/bash

# GitHub 仓库地址（后续更换仓库只需修改此处，或通过 FUCKNODE_REPO 环境变量覆盖）
GITHUB_REPO="${FUCKNODE_REPO:-print520/fucknode-backend}"
GITHUB_RAW_BRANCH="${FUCKNODE_BRANCH:-main}"

red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
plain='\033[0m'

cur_dir=$(pwd)

# check root
[[ $EUID -ne 0 ]] && echo -e "${red}错误：${plain} 必须使用root用户运行此脚本！\n" && exit 1

# check os
if [[ -f /etc/redhat-release ]]; then
    release="centos"
elif cat /etc/issue | grep -Eqi "debian"; then
    release="debian"
elif cat /etc/issue | grep -Eqi "ubuntu"; then
    release="ubuntu"
elif cat /etc/issue | grep -Eqi "centos|red hat|redhat"; then
    release="centos"
elif cat /proc/version | grep -Eqi "debian"; then
    release="debian"
elif cat /proc/version | grep -Eqi "ubuntu"; then
    release="ubuntu"
elif cat /proc/version | grep -Eqi "centos|red hat|redhat"; then
    release="centos"
else
    echo -e "${red}未检测到系统版本，请联系脚本作者！${plain}\n" && exit 1
fi

arch=$(arch)

if [[ $arch == "x86_64" || $arch == "x64" || $arch == "amd64" ]]; then
    arch="amd64"
elif [[ $arch == "aarch64" || $arch == "arm64" ]]; then
    arch="arm64"
else
    arch="amd64"
    echo -e "${red}检测架构失败，使用默认架构: ${arch}${plain}"
fi

echo "架构: ${arch}"

if [ "$(getconf WORD_BIT)" != '32' ] && [ "$(getconf LONG_BIT)" != '64' ]; then
    echo "本软件不支持 32 位系统(x86)，请使用 64 位系统(x86_64)，如果检测有误，请联系作者"
    exit 2
fi

function is_cmd_exist() {
    local cmd="$1"
    if [ -z "$cmd" ]; then
        return 1
    fi

    which "$cmd" > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        return 0
    fi

    return 2
}

install_base() {
    if [[ x"${release}" == x"centos" ]]; then
        yum install epel-release -y
        yum install wget curl tar crontabs socat tzdata -y
    else
        apt install wget curl tar cron socat tzdata -y
    fi
}

# 0: running, 1: not running, 2: not installed
check_status() {
    if [[ ! -f /etc/systemd/system/fucknode.service ]]; then
        return 2
    fi
    if systemctl is-active --quiet fucknode; then
        return 0
    else
        return 1
    fi
}

install_acme() {
    curl https://get.acme.sh | sh
    /root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
}

verify_sha256() {
    local file="$1" checksum_file="$2"
    local expected actual
    expected="$(awk 'NR == 1 {print $1; exit}' "$checksum_file")" || return 1
    [[ "$expected" =~ ^[a-f0-9]{64}$ ]] || return 1
    if command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "$file")" || return 1
    elif command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "$file")" || return 1
    else
        return 1
    fi
    [[ "${actual%% *}" == "$expected" ]]
}

install_geo_database() (
    local config_dir="$1" filename="$2" url="$3"
    local destination="$config_dir/$filename" staging
    [[ -f "$destination" ]] && return 0
    [[ -e "$destination" || -L "$destination" ]] && return 1
    staging="$(mktemp -d "$config_dir/.geo-download.XXXXXX")" || return 1
    trap 'rm -rf -- "$staging"' EXIT

    wget -q -T 10 -t 1 -O "$staging/data" "$url" &&
        wget -q -T 10 -t 1 -O "$staging/checksum" "$url.sha256sum" &&
        verify_sha256 "$staging/data" "$staging/checksum" || return 1
    chmod 644 "$staging/data" || return 1
    # Publish only if another installer has not created the file in the meantime.
    if ln -T "$staging/data" "$destination" 2>/dev/null; then
        echo "已安装 $filename"
    else
        [[ -f "$destination" ]]
    fi
)

stage_release() {
    local stage_dir="$1" version="${2#v}"
    local archive="$stage_dir/fucknode.tar.gz"
    local sha_file="$archive.sha256"
    local staged_install="$stage_dir/fucknode"

    local release_url="https://github.com/${GITHUB_REPO}/releases"
    local asset="fucknode-linux-${arch}.tar.gz"
    local download_url
    if [[ -z "$version" ]]; then
        download_url="$release_url/latest/download/$asset"
        wget -O "$archive" "$download_url" || return 1
    else
        download_url="$release_url/download/v$version/$asset"
        if ! wget -O "$archive" "$download_url"; then
            download_url="$release_url/download/$version/$asset"
            wget -O "$archive" "$download_url" || return 1
        fi
    fi

    if wget -q -O "${sha_file}" "${download_url}.sha256"; then
        if ! verify_sha256 "$archive" "$sha_file"; then
            echo -e "${red}SHA-256 校验失败，安装包可能已被篡改或损坏，已中止安装！${plain}"
            return 1
        fi
        echo -e "${green}SHA-256 校验通过${plain}"
    else
        echo -e "${red}下载 SHA-256 校验文件失败 (${download_url}.sha256)，已中止安装！${plain}"
        return 1
    fi

    if ! tar -xzf "$archive" -C "$stage_dir" ||
        [[ ! -f "$staged_install/fucknode" || ! -f "$staged_install/fucknode.service" ||
           ! -f "$staged_install/fucknode@.service" ]]; then
        echo -e "${red}解包失败或安装包缺少核心文件${plain}" >&2
        return 1
    fi
}

install_management_script() {
    local pending_script
    bash -n "$1" || return 1
    pending_script=$(mktemp /usr/bin/.fucknode.XXXXXX) || return 1
    if ! install -m 755 "$1" "$pending_script" || ! mv -f -- "$pending_script" /usr/bin/fucknode; then
        rm -f -- "$pending_script"
        return 1
    fi
    ln -sf /usr/bin/fucknode /usr/local/bin/fucknode
}

cleanup_install() {
    local stage="$1" destination="$2" status="$3"
    local previous="$stage/previous"
    if [[ "$status" != 0 && ( -e "$previous" || -L "$previous" ) ]]; then
        if [[ -e "$destination" || -L "$destination" ]] || ! mv -T -- "$previous" "$destination"; then
            echo -e "${yellow}原安装文件保存在 $previous${plain}" >&2
            return
        fi
    fi
    rm -rf -- "$stage"
}

install_fucknode() (
    install_dir="/usr/local/fucknode"
    stage_dir=$(mktemp -d "/usr/local/.fucknode-install.XXXXXX") || exit 1
    trap 'cleanup_install "$stage_dir" "$install_dir" "$?"' EXIT
    stage_release "$stage_dir" "${1:-}" || exit 1

    local staged_install="$stage_dir/fucknode"
    local previous_install="$stage_dir/previous"
    local last_version
    if [[ ! -f "$staged_install/example/fucknode.conf" && ! -f "$staged_install/fucknode.conf" ]]; then
        echo -e "${red}安装包缺少配置模板${plain}" >&2
        exit 1
    fi
    if [[ ! -f "$staged_install/fucknode.sh" ]]; then
        if ! wget -O "$staged_install/fucknode.sh" "https://raw.githubusercontent.com/${GITHUB_REPO}/${GITHUB_RAW_BRANCH}/scripts/fucknode.sh"; then
            echo -e "${red}下载 fucknode 管理脚本失败${plain}" >&2
            exit 1
        fi
    fi
    bash -n "$staged_install/fucknode.sh" || exit 1
    chmod +x "$staged_install/fucknode" || exit 1
    if ! last_version="$("$staged_install/fucknode" --version 2>/dev/null ||
        "$staged_install/fucknode" -v 2>/dev/null)"; then
        echo -e "${red}无法执行安装包中的核心程序${plain}" >&2
        exit 1
    fi

    if [[ -e "$install_dir" || -L "$install_dir" ]]; then
        mv -T -- "$install_dir" "$previous_install" || exit 1
    fi
    mv -T -- "$staged_install" "$install_dir" || exit 1
    cd "$install_dir" || exit 1
    mkdir -p /etc/fucknode/ || exit 1
    if ! install_geo_database /etc/fucknode geoip.dat \
        https://github.com/v2fly/geoip/releases/latest/download/geoip.dat; then
        echo -e "${yellow}暂未安装 geoip.dat，可稍后重试安装或手动放入 /etc/fucknode。${plain}" >&2
    fi
    if ! install_geo_database /etc/fucknode geosite.dat \
        https://github.com/v2fly/domain-list-community/releases/latest/download/dlc.dat; then
        echo -e "${yellow}暂未安装 geosite.dat，可稍后重试安装或手动放入 /etc/fucknode。${plain}" >&2
    fi
    cp -f fucknode.service fucknode@.service /etc/systemd/system/ || exit 1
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
    systemctl daemon-reload || exit 1
    systemctl stop fucknode || exit 1
    systemctl enable fucknode || exit 1

    local example_dir="."
    if [[ -d example ]]; then
        example_dir="example"
    fi

    local fresh_install=false
    if [[ ! -f /etc/fucknode/fucknode.conf ]]; then
        cp "${example_dir}/fucknode.conf" /etc/fucknode/ || exit 1
        fresh_install=true
    fi
    if [[ ! -f /etc/fucknode/blockList && -f "${example_dir}/blockList" ]]; then
        cp "${example_dir}/blockList" /etc/fucknode/ || exit 1
    fi
    if [[ ! -f /etc/fucknode/whiteList && -f "${example_dir}/whiteList" ]]; then
        cp "${example_dir}/whiteList" /etc/fucknode/ || exit 1
    fi
    if [[ ! -f /etc/fucknode/dns.yml && -f "${example_dir}/dns.yml" ]]; then
        cp "${example_dir}/dns.yml" /etc/fucknode/ || exit 1
    fi
    if [[ ! -f /etc/fucknode/routes.toml && -f "${example_dir}/routes.toml" ]]; then
        cp "${example_dir}/routes.toml" /etc/fucknode/ || exit 1
    fi
    install_management_script "$install_dir/fucknode.sh" || exit 1
    if [[ "$fresh_install" == true ]]; then
        echo -e "全新安装，请先配置必要的内容"
    else
        systemctl start fucknode || exit 1
        sleep 2
        if ! check_status; then
            echo -e "${red}fucknode 未运行，请使用 fucknode log 查看日志${plain}" >&2
            exit 1
        fi
        echo -e "${green}fucknode 重启成功${plain}"
    fi
    echo -e "${green}${last_version}${plain} 安装完成，已设置开机自启"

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
)

if [[ "${1:-}" == "--self-update" ]]; then
    stage_dir=$(mktemp -d "/usr/local/.fucknode-install.XXXXXX") || exit 1
    trap 'rm -rf -- "$stage_dir"' EXIT
    stage_release "$stage_dir" "" || exit 1
    install_management_script "$stage_dir/fucknode/fucknode.sh" || exit 1
    echo -e "${green}FuckNode 管理脚本更新完成。${plain}"
    exit 0
fi

is_cmd_exist "systemctl"
if [[ $? != 0 ]]; then
    echo "systemctl 命令不存在，请使用较新版本的系统，例如 Ubuntu 18+、Debian 9+"
    exit 1
fi

version=""
configs=()
for arg in "$@"; do
    if [[ "${arg}" == *"="* ]]; then
        configs+=("${arg}")
    elif [[ -z "${version}" ]]; then
        version="${arg}"
    fi
done

echo -e "${green}开始安装${plain}"
install_base || exit 1
install_acme
install_fucknode "$version" || exit 1

if [[ ${#configs[@]} -gt 0 ]]; then
    echo -e "${green}开始写入配置${plain}"
    /usr/bin/fucknode config "${configs[@]}" >/dev/null || exit 1
    systemctl restart fucknode || exit 1
    sleep 2
    if check_status; then
        echo -e "${green}fucknode 重启成功${plain}"
    else
        echo -e "${red}fucknode 可能启动失败，请稍后使用 fucknode log 查看日志信息${plain}"
        exit 1
    fi
fi
