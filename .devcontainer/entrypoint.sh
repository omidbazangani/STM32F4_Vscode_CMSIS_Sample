#!/bin/bash

# Sync CMSIS files from Docker image into workspace
if [ -d "/opt/stm32/Drivers/CMSIS" ]; then
    echo "==> Syncing CMSIS libraries into workspace..."
    mkdir -p /workspace/Drivers/CMSIS
    cp -rf /opt/stm32/Drivers/CMSIS/* /workspace/Drivers/CMSIS/ 2>/dev/null || \
        sudo cp -rf /opt/stm32/Drivers/CMSIS/* /workspace/Drivers/CMSIS/ 2>/dev/null || \
        echo "WARN: Could not copy CMSIS files (may need manual copy)"
    echo "==> CMSIS libraries synced to /workspace/Drivers/"
fi

# Copy startup file if not present
STARTUP_DST="/workspace/Startup/startup_stm32f407xx.s"
if [ ! -f "$STARTUP_DST" ]; then
    echo "==> Copying startup file..."
    STARTUP_SRC=$(find /opt/stm32 -name "startup_stm32f407xx.s" -path "*/gcc/*" 2>/dev/null | head -1)
    if [ -n "$STARTUP_SRC" ]; then
        mkdir -p /workspace/Startup
        cp "$STARTUP_SRC" "$STARTUP_DST" 2>/dev/null || \
            sudo cp "$STARTUP_SRC" "$STARTUP_DST" 2>/dev/null || \
            echo "WARN: Could not copy startup file"
    else
        echo "WARN: startup_stm32f407xx.s not found in /opt/stm32"
    fi
fi

# Copy system file if not present
SYSTEM_DST="/workspace/Core/Src/system_stm32f4xx.c"
if [ ! -f "$SYSTEM_DST" ]; then
    echo "==> Copying system_stm32f4xx.c..."
    SYSTEM_SRC=$(find /opt/stm32 -name "system_stm32f4xx.c" -path "*/Templates/*" 2>/dev/null | head -1)
    if [ -n "$SYSTEM_SRC" ]; then
        mkdir -p /workspace/Core/Src
        cp "$SYSTEM_SRC" "$SYSTEM_DST" 2>/dev/null || \
            sudo cp "$SYSTEM_SRC" "$SYSTEM_DST" 2>/dev/null || \
            echo "WARN: Could not copy system file"
    else
        echo "WARN: system_stm32f4xx.c not found in /opt/stm32"
    fi
fi

# If "setup" was passed, just do the setup and exit
if [ "$1" = "setup" ]; then
    echo "==> Setup complete."
    exit 0
fi

# Otherwise, run the provided command (default: make)
exec "$@"
