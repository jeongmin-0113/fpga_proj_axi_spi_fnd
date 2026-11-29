/*
 * main.c
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"
#include "xgpio.h"
#include <stdint.h>
#include "my_spi/spi.h"
#include "my_fnd/fnd.h"

#define GPIO_FND_DEV_ID XPAR_AXI_GPIO_FND_DEVICE_ID
#define SPI_MASTER ((SPI_Typedef*) XPAR_SPI_MASTER_V1_0_0_BASEADDR)

XGpio gpio_fnd;

int main() {
	uint16_t count = 0;
	uint8_t  loop = 0;

	XGpio_Initialize(&gpio_fnd, GPIO_FND_DEV_ID);
	FND_Init(&gpio_fnd);
	SPI_Init(SPI_MASTER, 49); // 100MHz / (2 * 50) = 1MHz

	while (1) {
		FND_Display(&gpio_fnd, count); // 1번 = 약 4ms

		loop++;
		if (loop == 25) { // 4ms * 25 = 100ms 마다 카운트 증가
			loop = 0;
			count++;
			if (count > 9999) count = 0;

			SPI_Transmit(SPI_MASTER, count >> 8);   // 상위 byte
			SPI_Transmit(SPI_MASTER, count & 0xFF); // 하위 byte
		}
	}

	return 0;
}
