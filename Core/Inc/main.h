#ifndef __MAIN_H
#define __MAIN_H

#include "Driver_GPIO.h"

/*
 * CMSIS-Driver GPIO pin mapping:  pin = port_index * 16 + pin_number
 *   Port A = 0..15, Port B = 16..31, Port C = 32..47,
 *   Port D = 48..63, Port E = 64..79
 *
 * Common configurations for STM32F407VET6 boards:
 *   - Chinese "Black Board": LED on PA6 (pin 6) or PA7 (pin 7)
 *   - STM32F4 Discovery:    LEDs on PD12 (60), PD13 (61), PD14 (62), PD15 (63)
 *
 * Current config: PE13
 */
#define LED_PIN         ((ARM_GPIO_Pin_t)(4U * 16U + 13U))  /* PE13 */

/* GPIO driver instance */
extern ARM_DRIVER_GPIO Driver_GPIO0;

#endif /* __MAIN_H */
