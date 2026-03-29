#!/bin/bash
set -e

# Always sync CMSIS files from Docker image into workspace (overwrites to stay
# in sync with the versions bundled in the Docker image)
echo "==> Syncing CMSIS libraries into workspace..."
mkdir -p /workspace/Drivers/CMSIS
cp -r /opt/stm32/Drivers/CMSIS/* /workspace/Drivers/CMSIS/
echo "==> CMSIS libraries synced to /workspace/Drivers/"

# Copy startup file if not present
STARTUP_DST="/workspace/Startup/startup_stm32f407xx.s"
if [ ! -f "$STARTUP_DST" ]; then
    echo "==> Copying startup file..."
    STARTUP_SRC=$(find /opt/stm32 -name "startup_stm32f407xx.s" -path "*/gcc/*" | head -1)
    if [ -z "$STARTUP_SRC" ]; then
        echo "ERROR: startup_stm32f407xx.s not found in /opt/stm32"
        find /opt/stm32 -name "startup_stm32f4*" 2>/dev/null
        exit 1
    fi
    mkdir -p /workspace/Startup
    cp "$STARTUP_SRC" "$STARTUP_DST"
fi

# Copy system file if not present
SYSTEM_DST="/workspace/Core/Src/system_stm32f4xx.c"
if [ ! -f "$SYSTEM_DST" ]; then
    echo "==> Copying system_stm32f4xx.c..."
    SYSTEM_SRC=$(find /opt/stm32 -name "system_stm32f4xx.c" -path "*/Templates/*" | head -1)
    if [ -z "$SYSTEM_SRC" ]; then
        echo "ERROR: system_stm32f4xx.c not found in /opt/stm32"
        exit 1
    fi
    mkdir -p /workspace/Core/Src
    cp "$SYSTEM_SRC" "$SYSTEM_DST"
fi

# If "setup" was passed, just do the setup and exit
if [ "$1" = "setup" ]; then
    echo "==> Setup complete."
    exit 0
fi

# Otherwise, run the provided command (default: make)
exec "$@"
