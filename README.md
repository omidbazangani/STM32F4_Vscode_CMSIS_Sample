# STM32F407VETx LED Blink — Docker + VS Code + GCC

A bare-metal LED blinking project for the **STM32F407VETx** microcontroller.  
Everything compiles (and optionally flashes) inside a **Docker container** — no toolchain installation required on your host machine.

---

## Prerequisites

- **Docker** and **Docker Compose** installed on your system
- **VS Code** with the **Dev Containers**, **C/C++**, and **Cortex-Debug** extensions
- An **ST-Link** programmer (for flashing/debugging the physical board)

---

## Quick Start (Recommended — Dev Container)

When you open this project in VS Code, a notification will appear:

> **"Folder contains a Dev Container configuration file. Reopen folder to develop in a container?"**

Click **"Reopen in Container"**. VS Code will build the Docker image, install the toolchain, download CMSIS headers, and drop you into a fully configured development environment — no manual setup needed.

You can also trigger this manually: **Ctrl+Shift+P** → `Dev Containers: Reopen in Container`.

Once inside the container, build and flash from the integrated terminal:

```bash
make all              # Compile
make flash            # Flash via st-flash  (ST-Link connected)
make flash-openocd    # Flash via OpenOCD   (ST-Link connected)
make clean            # Remove build artifacts
```

---

## Quick Start (Alternative — Docker Compose from Host)

If you prefer to stay on the host and just use Docker for compilation:

```bash
# Build the firmware (first run downloads CMSIS automatically)
docker compose run --rm build

# Flash to the board (ST-Link must be connected via USB)
docker compose run --rm flash

# Or flash via OpenOCD
docker compose run --rm flash-openocd

# Clean build artifacts
docker compose run --rm clean
```

Or in VS Code: press **Ctrl+Shift+B** to build.

### How Flashing Works from Docker

The `flash` and `flash-openocd` services in `docker-compose.yml` are configured with:
- **`privileged: true`** — grants the container access to USB devices
- **`/dev/bus/usb:/dev/bus/usb`** — mounts the host's USB bus so `st-flash` / `openocd` can see the ST-Link

This means your ST-Link must be plugged into the host machine, and Docker handles the rest.

> **Tip:** If flashing fails with a permission error, make sure your user is in the `plugdev` group:
> ```bash
> sudo usermod -aG plugdev $USER
> ```
> Then log out and back in.

---

## What the Docker Container Does

When you run `docker compose run --rm build`, the following happens inside the container:

1. **Toolchain** — The image ships with `arm-none-eabi-gcc` (ARM cross-compiler), `make`, `openocd`, `stlink-tools`, and `gdb-multiarch`, all pre-installed.

2. **CMSIS download** — During image build, the Dockerfile clones two ST repositories:
   - [STM32CubeF4](https://github.com/STMicroelectronics/STM32CubeF4) (sparse checkout) → ARM CMSIS core headers (`core_cm4.h`, `cmsis_gcc.h`, etc.)
   - [cmsis_device_f4](https://github.com/STMicroelectronics/cmsis_device_f4) → STM32F4-specific device headers, startup assembly, and system init source

   These get stored in `/opt/stm32/` inside the image.

3. **Entrypoint setup** — On first run, `entrypoint.sh` copies the CMSIS headers, startup file, and system file from `/opt/stm32/` into your workspace (so your editor can see them for IntelliSense). Subsequent runs skip this step if the files already exist.

4. **Compilation** — `make all` cross-compiles the project, producing `build/led_blink.elf`, `.bin`, and `.hex`.

---

## Project Structure

```
LED_Blinking_vscode/
│
├── .devcontainer/
│   ├── devcontainer.json     # VS Code Dev Container config (triggers "Reopen in Container")
│   ├── Dockerfile            # Defines the build environment (toolchain + CMSIS)
│   ├── entrypoint.sh         # Copies CMSIS/startup files into workspace on first run
│   └── .dockerignore         # Excludes build artifacts from Docker context
│
├── .vscode/
│   ├── c_cpp_properties.json # IntelliSense: include paths and MCU defines
│   ├── tasks.json            # Build, clean, and flash tasks (all via Docker)
│   └── launch.json           # Debug configuration for Cortex-Debug + OpenOCD
│
├── Core/
│   ├── Inc/
│   │   └── main.h            # LED pin configuration (port, pin number, clock)
│   └── Src/
│       ├── main.c            # Application code — GPIO init + blink loop
│       └── system_stm32f4xx.c  # [auto-generated] SystemInit() — clock setup
│
├── Startup/
│   └── startup_stm32f407xx.s   # [auto-generated] Vector table + Reset_Handler
│
├── Drivers/
│   └── CMSIS/                  # [auto-generated] ARM and ST header files
│       ├── Include/            #   ARM Cortex-M4 core definitions
│       └── Device/ST/STM32F4xx/
│           └── Include/        #   STM32F407xx register definitions
│
├── build/                    # [auto-generated] Compiled output (.elf, .bin, .hex, .map)
├── docker-compose.yml        # Service definitions: build, clean, flash, setup
├── Makefile                  # Build rules for arm-none-eabi-gcc
├── STM32F407VETx_FLASH.ld    # Linker script (memory layout: 512K Flash, 128K RAM)
├── .gitignore
└── README.md
```

Items marked **[auto-generated]** are created automatically by the Docker entrypoint on first build. You don't need to provide them.

---

## File Descriptions

### `.devcontainer/devcontainer.json`
This is what makes VS Code offer to **"Reopen in Container"** when you open the project. It tells VS Code which Docker Compose service to use (`build`), which extensions to install inside the container (C/C++, Cortex-Debug), and runs the entrypoint setup after creating the container.

### `.devcontainer/Dockerfile`
Builds an Ubuntu 22.04 image with:
- `gcc-arm-none-eabi` — the ARM cross-compilation toolchain
- `openocd` — on-chip debugger for flashing and debugging via ST-Link
- `stlink-tools` — ST-Link flashing utility (`st-flash`)
- `gdb-multiarch` — debugger supporting ARM targets
- CMSIS and device files cloned from ST's official GitHub repositories

### `.devcontainer/entrypoint.sh`
Runs before every container command. Checks if `Drivers/`, `Startup/`, and `system_stm32f4xx.c` exist in the workspace; if not, copies them from the Docker image's `/opt/stm32/` directory. This keeps your workspace self-contained for IDE IntelliSense.

### `Makefile`
Standard GNU Make build system. Key targets:
- `make all` — compile and link, produces `build/led_blink.elf`, `.bin`, `.hex`
- `make clean` — remove `build/` directory
- `make flash` — flash via `st-flash` (ST-Link)
- `make flash-openocd` — flash via OpenOCD

### `STM32F407VETx_FLASH.ld`
Linker script defining the MCU's memory regions:
- **FLASH**: 512 KB at `0x08000000` (where your program lives)
- **RAM**: 128 KB at `0x20000000` (variables, stack, heap)
- **CCMRAM**: 64 KB at `0x10000000` (core-coupled RAM)

### `Core/Src/main.c`
The application entry point. Does three things:
1. Enables the GPIO clock via `RCC->AHB1ENR`
2. Configures the LED pin as a push-pull output via `GPIOx->MODER`
3. Toggles the pin in an infinite loop with a delay

### `Core/Inc/main.h`
Configures which GPIO pin drives the LED. Edit `LED_PORT`, `LED_PIN`, and `LED_RCC_EN` to match your board. Default: **PA6**.

---

## Docker Compose Services

| Service | Command | Description |
|---------|---------|-------------|
| `build` | `docker compose run --rm build` | Compile the firmware |
| `clean` | `docker compose run --rm clean` | Delete build artifacts |
| `flash` | `docker compose run --rm flash` | Flash via `st-flash` (needs ST-Link) |
| `flash-openocd` | `docker compose run --rm flash-openocd` | Flash via OpenOCD (needs ST-Link) |
| `setup` | `docker compose run --rm setup` | Only copy CMSIS files, don't build |

> **Note:** The `flash` and `flash-openocd` services run in **privileged** mode with access to `/dev/bus/usb` so they can communicate with the ST-Link programmer.

---

## Changing the LED Pin

Edit [Core/Inc/main.h](Core/Inc/main.h):

```c
// Example: change to PD12 (STM32F4 Discovery green LED)
#define LED_PORT        GPIOD
#define LED_PIN         12
#define LED_RCC_EN      RCC_AHB1ENR_GPIODEN
```

Common boards:
| Board | LED Pin | `LED_RCC_EN` |
|-------|---------|-------------|
| Black Board (VET6) | PA6 or PA7 | `RCC_AHB1ENR_GPIOAEN` |
| STM32F4 Discovery | PD12–PD15 | `RCC_AHB1ENR_GPIODEN` |

---

## Debugging

1. Install `openocd` **on your host** (Docker can't easily share USB for interactive debugging)
2. Install the **Cortex-Debug** VS Code extension
3. Connect your ST-Link and press **F5** — the `launch.json` is pre-configured

---

## How This Project Was Made

1. Created the Docker image based on Ubuntu 22.04, installing the ARM GCC toolchain and flash tools via `apt`
2. Added Docker build steps that clone CMSIS core headers and STM32F4 device files from ST's official GitHub repos
3. Wrote an entrypoint script that copies those files into the mounted workspace on first run
4. Created a standard `Makefile` targeting `arm-none-eabi-gcc` with Cortex-M4 FPU flags
5. Wrote a minimal linker script matching the STM32F407VETx memory layout
6. Added bare-metal C code that directly accesses GPIO registers to blink an LED
7. Configured VS Code's IntelliSense, build tasks, and debug launch to work with the Docker-based toolchain
8. Added `devcontainer.json` so VS Code automatically detects the project as a Dev Container and prompts to reopen
