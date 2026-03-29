/*
 * CMSIS-Driver GPIO implementation for STM32F4xx
 *
 * Pin mapping: pin = port_index * 16 + pin_number
 *   Port A = 0..15, Port B = 16..31, ... Port E = 64..79, etc.
 *
 * SPDX-License-Identifier: Apache-2.0
 */

#include "Driver_GPIO.h"
#include "stm32f4xx.h"

/* Number of GPIO ports on STM32F407 (A..I = 9) */
#define GPIO_PORT_COUNT     9U
#define GPIO_PINS_PER_PORT  16U

/* Map port index to GPIO peripheral base */
static GPIO_TypeDef * const gpio_base[GPIO_PORT_COUNT] = {
    GPIOA, GPIOB, GPIOC, GPIOD, GPIOE,
    GPIOF, GPIOG, GPIOH, GPIOI
};

/* Map port index to RCC AHB1ENR enable bit */
static const uint32_t gpio_rcc_bit[GPIO_PORT_COUNT] = {
    RCC_AHB1ENR_GPIOAEN, RCC_AHB1ENR_GPIOBEN, RCC_AHB1ENR_GPIOCEN,
    RCC_AHB1ENR_GPIODEN, RCC_AHB1ENR_GPIOEEN, RCC_AHB1ENR_GPIOFEN,
    RCC_AHB1ENR_GPIOGEN, RCC_AHB1ENR_GPIOHEN, RCC_AHB1ENR_GPIOIEN
};

static inline uint32_t PIN_PORT(ARM_GPIO_Pin_t pin) { return pin / GPIO_PINS_PER_PORT; }
static inline uint32_t PIN_NUM (ARM_GPIO_Pin_t pin) { return pin % GPIO_PINS_PER_PORT; }

static int32_t GPIO_Setup(ARM_GPIO_Pin_t pin, ARM_GPIO_SignalEvent_t cb_event) {
    (void)cb_event;

    uint32_t port = PIN_PORT(pin);
    if (port >= GPIO_PORT_COUNT) return ARM_GPIO_ERROR_PIN;

    /* Enable port clock */
    RCC->AHB1ENR |= gpio_rcc_bit[port];
    /* Read-back to ensure clock is enabled before accessing GPIO registers */
    (void)RCC->AHB1ENR;

    /* Default: input, no pull, no event */
    GPIO_TypeDef *gpio = gpio_base[port];
    uint32_t num = PIN_NUM(pin);

    gpio->MODER   &= ~(0x3UL << (num * 2));  /* Input mode   */
    gpio->PUPDR   &= ~(0x3UL << (num * 2));  /* No pull      */
    gpio->OTYPER  &= ~(0x1UL << num);        /* Push-pull    */
    gpio->OSPEEDR &= ~(0x3UL << (num * 2));  /* Low speed    */

    return ARM_DRIVER_OK;
}

static int32_t GPIO_SetDirection(ARM_GPIO_Pin_t pin, ARM_GPIO_DIRECTION direction) {
    uint32_t port = PIN_PORT(pin);
    if (port >= GPIO_PORT_COUNT) return ARM_GPIO_ERROR_PIN;

    GPIO_TypeDef *gpio = gpio_base[port];
    uint32_t num = PIN_NUM(pin);

    gpio->MODER &= ~(0x3UL << (num * 2));
    if (direction == ARM_GPIO_OUTPUT) {
        gpio->MODER |= (0x1UL << (num * 2));  /* 01 = GP output */
    }
    return ARM_DRIVER_OK;
}

static int32_t GPIO_SetOutputMode(ARM_GPIO_Pin_t pin, ARM_GPIO_OUTPUT_MODE mode) {
    uint32_t port = PIN_PORT(pin);
    if (port >= GPIO_PORT_COUNT) return ARM_GPIO_ERROR_PIN;

    GPIO_TypeDef *gpio = gpio_base[port];
    uint32_t num = PIN_NUM(pin);

    if (mode == ARM_GPIO_OPEN_DRAIN) {
        gpio->OTYPER |=  (0x1UL << num);
    } else {
        gpio->OTYPER &= ~(0x1UL << num);
    }
    return ARM_DRIVER_OK;
}

static int32_t GPIO_SetPullResistor(ARM_GPIO_Pin_t pin, ARM_GPIO_PULL_RESISTOR resistor) {
    uint32_t port = PIN_PORT(pin);
    if (port >= GPIO_PORT_COUNT) return ARM_GPIO_ERROR_PIN;

    GPIO_TypeDef *gpio = gpio_base[port];
    uint32_t num = PIN_NUM(pin);

    gpio->PUPDR &= ~(0x3UL << (num * 2));
    if (resistor == ARM_GPIO_PULL_UP) {
        gpio->PUPDR |= (0x1UL << (num * 2));  /* 01 = Pull-up   */
    } else if (resistor == ARM_GPIO_PULL_DOWN) {
        gpio->PUPDR |= (0x2UL << (num * 2));  /* 10 = Pull-down */
    }
    return ARM_DRIVER_OK;
}

static int32_t GPIO_SetEventTrigger(ARM_GPIO_Pin_t pin, ARM_GPIO_EVENT_TRIGGER trigger) {
    (void)pin;
    (void)trigger;
    /* Event triggers (EXTI) not implemented in this minimal driver */
    return ARM_DRIVER_ERROR_UNSUPPORTED;
}

static void GPIO_SetOutput(ARM_GPIO_Pin_t pin, uint32_t val) {
    uint32_t port = PIN_PORT(pin);
    if (port >= GPIO_PORT_COUNT) return;

    GPIO_TypeDef *gpio = gpio_base[port];
    uint32_t num = PIN_NUM(pin);

    if (val) {
        gpio->BSRR = (1UL << num);          /* Set   */
    } else {
        gpio->BSRR = (1UL << (num + 16));   /* Reset */
    }
}

static uint32_t GPIO_GetInput(ARM_GPIO_Pin_t pin) {
    uint32_t port = PIN_PORT(pin);
    if (port >= GPIO_PORT_COUNT) return 0;

    GPIO_TypeDef *gpio = gpio_base[port];
    uint32_t num = PIN_NUM(pin);

    return (gpio->IDR >> num) & 0x1UL;
}

/* CMSIS-Driver GPIO access struct – exported as Driver_GPIO0 */
ARM_DRIVER_GPIO Driver_GPIO0 = {
    GPIO_Setup,
    GPIO_SetDirection,
    GPIO_SetOutputMode,
    GPIO_SetPullResistor,
    GPIO_SetEventTrigger,
    GPIO_SetOutput,
    GPIO_GetInput
};
