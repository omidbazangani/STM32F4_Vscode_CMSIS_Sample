FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install ARM GCC toolchain, build tools, flashing tools, and git
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc-arm-none-eabi \
    libnewlib-arm-none-eabi \
    make \
    git \
    ca-certificates \
    openocd \
    stlink-tools \
    gdb-multiarch \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user for VS Code Dev Container
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

WORKDIR /workspace

# Download ARM CMSIS core headers
RUN git clone --depth 1 --filter=blob:none --sparse \
        https://github.com/STMicroelectronics/STM32CubeF4.git /tmp/stm32cube && \
    cd /tmp/stm32cube && \
    git sparse-checkout set Drivers/CMSIS/Include && \
    mkdir -p /opt/stm32/Drivers/CMSIS && \
    cp -r Drivers/CMSIS/Include /opt/stm32/Drivers/CMSIS/ && \
    rm -rf /tmp/stm32cube

# Download STM32F4 device headers, startup, and system files
RUN git clone --depth 1 \
        https://github.com/STMicroelectronics/cmsis_device_f4.git /tmp/cmsis_dev && \
    mkdir -p /opt/stm32/Drivers/CMSIS/Device/ST/STM32F4xx && \
    cp -r /tmp/cmsis_dev/Include /opt/stm32/Drivers/CMSIS/Device/ST/STM32F4xx/ && \
    cp -r /tmp/cmsis_dev/Source  /opt/stm32/Drivers/CMSIS/Device/ST/STM32F4xx/ && \
    rm -rf /tmp/cmsis_dev

# Download CMSIS-Driver API headers (GPIO, USART, SPI, I2C, etc.) from CMSIS v6
RUN git clone --depth 1 --filter=blob:none --sparse \
        https://github.com/ARM-software/CMSIS_6.git /tmp/cmsis6 && \
    cd /tmp/cmsis6 && \
    git sparse-checkout set CMSIS/Driver/Include && \
    mkdir -p /opt/stm32/Drivers/CMSIS/Driver && \
    cp -r CMSIS/Driver/Include /opt/stm32/Drivers/CMSIS/Driver/ && \
    rm -rf /tmp/cmsis6

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["make"]
