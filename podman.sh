#!/bin/bash

# Podman startup for this project (PHP + Apache). Optional overrides in .env.podman.
#
# Usage: ./podman.sh [--build] [--clean]

set -e
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PODMAN_DIR="${SCRIPT_DIR}/podman"
COMPOSE_FILE="${PODMAN_DIR}/compose.dev.yaml"

load_env_file() {
    local env_file="$1"
    [[ -f "$env_file" ]] || return 1
    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        [[ -z "${line// }" ]] && continue
        case "$line" in
            *=*)
                local key="${line%%=*}"
                local value="${line#*=}"
                key="${key#"${key%%[![:space:]]*}"}"
                key="${key%"${key##*[![:space:]]}"}"
                [[ -n "$key" ]] || continue
                export "${key}"="${value}"
                ;;
        esac
    done < "$env_file"
}

if [[ -f "${SCRIPT_DIR}/.env.podman" ]]; then
    load_env_file "${SCRIPT_DIR}/.env.podman"
fi

: "${COMPOSE_PROJECT_NAME:=typing_local}"
: "${APP_PORT:=8080}"
: "${SITE_DOMAIN:=127.0.0.1}"
: "${CONTAINER_NAME:=${COMPOSE_PROJECT_NAME}-web}"

export COMPOSE_PROJECT_NAME APP_PORT SITE_DOMAIN CONTAINER_NAME

compose() {
    if [[ -f "${SCRIPT_DIR}/.env.podman" ]]; then
        podman compose --env-file "${SCRIPT_DIR}/.env.podman" -f "${COMPOSE_FILE}" "$@"
    else
        podman compose -f "${COMPOSE_FILE}" "$@"
    fi
}

print_failure_debug_info() {
    local container="${CONTAINER_NAME}"
    echo "📊 Container status:"
    local status
    status=$(podman ps -a --filter "name=^${container}$" --format '{{.Status}}' 2>/dev/null | head -n 1)
    if [[ -z "$status" ]]; then
        echo "   ${container}: not found"
    else
        echo "   ${container}: ${status}"
    fi
    echo ""
    if ! podman ps --filter "name=^${container}$" --format '{{.Names}}' | grep -Fxq "${container}"; then
        echo "📜 Recent logs:"
        echo "--- ${container} (last 120 lines) ---"
        podman logs --tail 120 "${container}" 2>&1 || echo "(no logs available)"
    else
        echo "   Container appears running; check app URL or logs anyway."
    fi
    echo ""
}

if [[ -f "${SCRIPT_DIR}/.env.podman" ]]; then
    COMPOSE_PUBLIC_HINT="podman compose --env-file .env.podman -f podman/compose.dev.yaml"
else
    COMPOSE_PUBLIC_HINT="podman compose -f podman/compose.dev.yaml"
fi

unset PODMAN_COMPOSE_PROVIDER 2>/dev/null || true

echo "🚀 Podman (typing.local)"
echo "========================="
echo ""
echo "Usage: ./podman.sh [--build] [--clean]"
echo "  --build    Pull/build image before starting"
echo "  --clean    compose down -v (remove compose volumes) then start"
echo ""

OS=$(uname -s)

if ! command -v podman >/dev/null 2>&1; then
    echo "❌ Podman is not installed or not in PATH." >&2
    echo "  macOS: brew install podman" >&2
    echo "  Linux: see your distro packages" >&2
    exit 1
fi

if [ "$OS" = "Linux" ]; then
    if ! systemctl --user is-active --quiet podman 2>/dev/null; then
        echo "🔧 Podman service is not running. Starting it..."
        systemctl --user start podman 2>/dev/null || true
        echo ""
    fi
    if ! systemctl --user is-active --quiet podman.socket 2>/dev/null; then
        echo "🔧 Podman socket is not running. Starting it..."
        systemctl --user start podman.socket 2>/dev/null || true
        echo ""
    fi
fi

if [ "$OS" = "Darwin" ]; then
    MACHINE_STATUS=$(podman machine info --format '{{.Host.MachineState}}' 2>/dev/null || echo "unknown")
    if [ "$MACHINE_STATUS" != "Running" ]; then
        echo "🔧 Podman machine is not running. Starting it..."
        podman machine start
        echo "✅ Podman machine started"
        echo ""
    fi
fi

BUILD_FLAG=false
CLEAN_FLAG=false
for arg in "$@"; do
    if [ "$arg" = "--build" ]; then
        BUILD_FLAG=true
    elif [ "$arg" = "--clean" ]; then
        CLEAN_FLAG=true
    fi
done

echo "🛑 Stopping this project's compose stack..."
if [ "$CLEAN_FLAG" = true ]; then
    echo "🧹 (with volume removal)"
    compose down -v 2>/dev/null || true
else
    compose down 2>/dev/null || true
fi
echo "✅ Stopped"
echo ""

recover_podman_overlay_io_error() {
    echo ""
    echo "⚠️  Detected container storage/overlay issue. Running recovery, then retrying once..."
    echo ""
    podman builder prune -af 2>/dev/null || true
    if [ "$OS" = "Darwin" ]; then
        echo "🔄 Restarting Podman machine..."
        podman machine stop 2>/dev/null || true
        sleep 2
        podman machine start
        echo "✅ Podman machine restarted"
    elif [ "$OS" = "Linux" ]; then
        systemctl --user restart podman 2>/dev/null || true
        systemctl --user restart podman.socket 2>/dev/null || true
        echo "✅ Podman service restarted"
    fi
    echo ""
}

compose_log_suggests_storage_recovery() {
    local logfile="$1"
    grep -qE \
        'input/output error|creating overlay mount.*: input/output error|mounting new container:.*input/output error|overlay/l: invalid argument|readlink .*/overlay/l: invalid argument' \
        "$logfile" 2>/dev/null
}

COMPOSE_LOG=$(mktemp)
trap 'rm -f "$COMPOSE_LOG"' EXIT

compose_up() {
    if [ "$BUILD_FLAG" = true ]; then
        compose up -d --build
    else
        compose up -d
    fi
}

COMPOSE_RETRIED=false
while true; do
    if [ "$BUILD_FLAG" = true ]; then
        echo "📦 Starting containers (with build/pull)..."
    else
        echo "🚀 Starting containers..."
    fi
    if compose_up 2>&1 | tee "$COMPOSE_LOG"; then
        break
    fi
    if [ "$COMPOSE_RETRIED" = true ] || ! compose_log_suggests_storage_recovery "$COMPOSE_LOG"; then
        echo ""
        echo "❌ podman compose failed." >&2
        exit 1
    fi
    recover_podman_overlay_io_error
    COMPOSE_RETRIED=true
    : >"$COMPOSE_LOG"
done

echo ""
echo "⏳ Waiting for Apache..."
sleep 3

if podman ps --filter "name=^${CONTAINER_NAME}$" --format '{{.Names}}' | grep -Fxq "${CONTAINER_NAME}"; then
    echo ""
    echo "✅ Ready."
    echo ""
    echo "📍 Open: http://${SITE_DOMAIN}:${APP_PORT}/"
    echo ""
    echo "🔧 Useful commands:"
    echo "   Logs:     podman logs -f ${CONTAINER_NAME}"
    echo "   Shell:    podman exec -it ${CONTAINER_NAME} bash"
    echo "   Stop:     (cd \"${SCRIPT_DIR}\" && ${COMPOSE_PUBLIC_HINT} stop)"
    echo "   Restart:  (cd \"${SCRIPT_DIR}\" && ${COMPOSE_PUBLIC_HINT} restart)"
    echo ""
    echo "   ./podman.sh              Start"
    echo "   ./podman.sh --build      Pull/rebuild, then start"
    echo "   ./podman.sh --clean      Down with volumes, then start"
    echo ""
else
    echo ""
    echo "❌ Container did not stay running." >&2
    echo ""
    print_failure_debug_info
    echo "Try: ./podman.sh --build" >&2
    exit 1
fi
