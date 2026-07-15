#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Typograf - Control Script
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

COMPOSE_CMD="docker compose"

case "${1:-help}" in
    start)
        echo "Starting Typograf..."
        $COMPOSE_CMD up -d
        ;;
    stop)
        echo "Stopping Typograf..."
        $COMPOSE_CMD down
        ;;
    restart)
        echo "Restarting Typograf (reloads fonts)..."
        $COMPOSE_CMD restart
        ;;
    status)
        $COMPOSE_CMD ps
        ;;
    logs)
        $COMPOSE_CMD logs -f --tail=100
        ;;
    update)
        echo "Pulling the latest image..."
        $COMPOSE_CMD pull
        $COMPOSE_CMD up -d
        echo "Updated."
        ;;
    *)
        echo "Usage: ./ctl.sh {start|stop|restart|status|logs|update}"
        ;;
esac
