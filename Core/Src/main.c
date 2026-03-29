#include "main.h"

static ARM_DRIVER_GPIO *gpio = &Driver_GPIO0;

static void delay(volatile uint32_t count)
{
    while (count--)
        ;
}

int main(void)
{
    /* 1. Setup GPIO pin (enables clock, resets to input defaults) */
    gpio->Setup(LED_PIN, NULL);

    /* 2. Configure LED pin as push-pull output, no pull resistor */
    gpio->SetDirection(LED_PIN, ARM_GPIO_OUTPUT);
    gpio->SetOutputMode(LED_PIN, ARM_GPIO_PUSH_PULL);
    gpio->SetPullResistor(LED_PIN, ARM_GPIO_PULL_NONE);

    /* 3. Blink loop */
    uint32_t led_state = 0;
    while (1) {
        led_state ^= 1U;
        gpio->SetOutput(LED_PIN, led_state);
        delay(800000);
    }
}
