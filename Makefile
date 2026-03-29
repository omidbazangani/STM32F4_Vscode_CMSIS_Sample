######################################################################
# STM32F407VETx LED Blink - Makefile
######################################################################

# Toolchain
PREFIX  = arm-none-eabi-
CC      = $(PREFIX)gcc
AS      = $(PREFIX)gcc -x assembler-with-cpp
LD      = $(PREFIX)gcc
OBJCOPY = $(PREFIX)objcopy
OBJDUMP = $(PREFIX)objdump
SIZE    = $(PREFIX)size

# Target
TARGET = led_blink

# MCU flags (Cortex-M4 with FPU)
MCU = -mcpu=cortex-m4 -mthumb -mfpu=fpv4-sp-d16 -mfloat-abi=hard

# Defines
DEFS = -DSTM32F407xx

# Include paths
INCS = \
    -ICore/Inc \
    -IDrivers/CMSIS/Include \
    -IDrivers/CMSIS/Device/ST/STM32F4xx/Include \
    -IDrivers/CMSIS/Driver/Include

# Source files
C_SRCS = \
    Core/Src/main.c \
    Core/Src/system_stm32f4xx.c \
    Drivers/GPIO/GPIO_STM32F4xx.c

ASM_SRCS = \
    Startup/startup_stm32f407xx.s

# Build directory
BUILD_DIR = build

# Linker script
LDSCRIPT = STM32F407VETx_FLASH.ld

# Compiler flags
CFLAGS  = $(MCU) $(DEFS) $(INCS) -Wall -Og -g -gdwarf-2
CFLAGS += -ffunction-sections -fdata-sections -fno-common
CFLAGS += -std=c11

# Assembler flags
ASFLAGS = $(MCU) -Wall

# Linker flags
LDFLAGS  = $(MCU) -T$(LDSCRIPT)
LDFLAGS += -Wl,--gc-sections
LDFLAGS += -specs=nosys.specs -specs=nano.specs
LDFLAGS += -Wl,-Map=$(BUILD_DIR)/$(TARGET).map,--cref

# Generate object file paths
C_OBJS   = $(addprefix $(BUILD_DIR)/, $(notdir $(C_SRCS:.c=.o)))
ASM_OBJS = $(addprefix $(BUILD_DIR)/, $(notdir $(ASM_SRCS:.s=.o)))
OBJS     = $(C_OBJS) $(ASM_OBJS)

# vpath for source file lookup
vpath %.c $(sort $(dir $(C_SRCS)))
vpath %.s $(sort $(dir $(ASM_SRCS)))

######################################################################
# Build rules
######################################################################

all: $(BUILD_DIR)/$(TARGET).elf $(BUILD_DIR)/$(TARGET).bin $(BUILD_DIR)/$(TARGET).hex
	@echo "===== Build complete ====="

$(BUILD_DIR)/%.o: %.c | $(BUILD_DIR)
	echo "CC  $<"
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/%.o: %.s | $(BUILD_DIR)
	echo "AS  $<"
	$(AS) $(ASFLAGS) -c $< -o $@

$(BUILD_DIR)/$(TARGET).elf: $(OBJS)
	echo "LD  $@"
	$(LD) $(OBJS) $(LDFLAGS) -o $@
	$(SIZE) $@

$(BUILD_DIR)/$(TARGET).bin: $(BUILD_DIR)/$(TARGET).elf
	$(OBJCOPY) -O binary $< $@

$(BUILD_DIR)/$(TARGET).hex: $(BUILD_DIR)/$(TARGET).elf
	$(OBJCOPY) -O ihex $< $@

$(BUILD_DIR):
	mkdir -p $@

clean:
	rm -rf $(BUILD_DIR)

# Flash using st-flash (run on host with ST-Link connected)
flash: $(BUILD_DIR)/$(TARGET).bin
	st-flash write $< 0x08000000

# Flash using OpenOCD (run on host with ST-Link connected)
flash-openocd: $(BUILD_DIR)/$(TARGET).elf
	openocd -f interface/stlink-v2.cfg -f target/stm32f4x.cfg \
	    -c "program $< verify reset exit"

.PHONY: all clean flash flash-openocd
