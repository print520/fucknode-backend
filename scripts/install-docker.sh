#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    echo '用法: bash install-docker.sh [vX.Y.Z]'
    exit 0
fi

repo="${FUCKNODE_REPO:-print520/fucknode-backend}"
deployment="${FUCKNODE_DOCKER_DIR:-/opt/fucknode-docker}"
if [[ $# -gt 1 || ! "$repo" =~ ^[a-zA-Z0-9_.-]+/[a-zA-Z0-9_.-]+$ ]]; then
    echo '用法: bash install-docker.sh [vX.Y.Z]' >&2
    exit 1
fi
if [[ "$(uname -s)" != "Linux" ]]; then
    echo 'Docker 安装脚本请在 Linux 服务器上运行。' >&2
    exit 1
fi
case "$(uname -m)" in
    x86_64) arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) echo "不支持的架构: $(uname -m)" >&2; exit 1 ;;
esac
for tool in curl docker flock sha256sum; do
    command -v "$tool" >/dev/null || { echo "缺少依赖: $tool" >&2; exit 1; }
done
docker info >/dev/null
docker compose version >/dev/null

release_url="https://github.com/$repo/releases"
if [[ $# -eq 1 ]]; then
    tag="v${1#v}"
else
    latest="$(curl --proto '=https' -fsSL --retry 2 -o /dev/null -w '%{url_effective}' "$release_url/latest")"
    tag="${latest##*/}"
fi
if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "无效的版本标签: $tag" >&2
    exit 1
fi

mkdir -p "$deployment"
deployment="$(cd "$deployment" && pwd -P)"
exec 9>"$deployment/.install.lock"
flock -n 9 || { echo '已有另一个 Docker 安装进程正在运行。' >&2; exit 1; }

stage="$(mktemp -d "$deployment/.install.XXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
asset="fucknode-docker-$arch.tar.gz"
download="$release_url/download/$tag"
curl --proto '=https' -fsSL --retry 2 "$download/$asset.sha256" -o "$stage/checksum"
curl --proto '=https' -fsSL --retry 2 "$download/$asset" -o "$stage/$asset"
read -r expected _ < "$stage/checksum"
[[ "$expected" =~ ^[a-f0-9]{64}$ ]] || { echo '镜像校验文件格式错误。' >&2; exit 1; }
printf '%s  %s\n' "$expected" "$stage/$asset" | sha256sum -c -- -

image="print520/fucknode-backend:$tag"
docker load -i "$stage/$asset"
[[ "$(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$image")" == "linux/$arch" ]]
[[ "$(docker run --rm --network none "$image" --version)" == "fucknode ${tag#v}" ]]

config="$deployment/config"
compose="$deployment/compose.fucknode.yaml"
mkdir -p "$config" "$stage/example"
templates=(fucknode.conf routes.toml dns.yml blockList whiteList)
docker run --rm --network none --entrypoint tar "$image" \
    -cf - -C /etc/fucknode "${templates[@]}" | tar -xf - -C "$stage/example"

fresh=false
[[ -f "$config/fucknode.conf" ]] || fresh=true
for template in "${templates[@]}"; do
    if [[ ! -e "$config/$template" && ! -L "$config/$template" ]]; then
        install -m 600 "$stage/example/$template" "$config/$template"
    fi
done
[[ -f "$config/fucknode.conf" ]] || { echo "无法读取 $config/fucknode.conf" >&2; exit 1; }

cat > "$stage/compose.yaml" <<EOF
services:
  fucknode:
    image: $image
    pull_policy: never
    network_mode: host
    restart: unless-stopped
    stop_grace_period: 30s
    volumes:
      - type: bind
        source: ./config
        target: /etc/fucknode
        bind:
          create_host_path: false
EOF

compose_run=(docker compose --project-directory "$deployment")
"${compose_run[@]}" -f "$stage/compose.yaml" config -q
if [[ "$fresh" == true ]]; then
    mv -f -- "$stage/compose.yaml" "$compose"
    printf '镜像 %s 已安装。请编辑 %s，再启动容器。\n' "$tag" "$config/fucknode.conf"
    printf 'docker compose -f %q up -d\n' "$compose"
    exit 0
fi

if "${compose_run[@]}" -f "$stage/compose.yaml" up -d --wait --wait-timeout 30; then
    mv -f -- "$stage/compose.yaml" "$compose"
    printf 'FuckNode %s 已启动。\n' "$tag"
else
    echo '容器启动失败，请查看 Compose 日志。' >&2
    "${compose_run[@]}" -f "$stage/compose.yaml" logs --tail 40 >&2 || true
    if [[ -f "$compose" ]]; then
        "${compose_run[@]}" -f "$compose" up -d || true
    fi
    exit 1
fi
