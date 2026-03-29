#!/bin/bash
set -e

echo "===== Cleaning previous build ====="
make clean

echo ""
echo "===== Building firmware ====="
make all

echo ""
echo "===== Output files ====="
ls -lh build/led_blink.elf build/led_blink.bin build/led_blink.hex
