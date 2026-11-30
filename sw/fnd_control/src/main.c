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
#define SPI_SLAVE  ((SPI_Slave_Typedef*) XPAR_SPI_SLAVE_V1_0_0_BASEADDR)

XGpio gpio_fnd;

// master → (JB ─ 점퍼 ─ JC) → slave 로 1byte 보내고, slave가 받은 값을 돌려줌
static int SPI_Loop(uint8_t tx_data, uint8_t* rx_data) {
	SPI_Transmit(SPI_MASTER, tx_data);
	return SPI_Slave_Receive(SPI_SLAVE, rx_data);
}

int main() {
	uint16_t count = 0; // master가 보내는 값
	uint16_t disp = 0;  // slave가 받은 값 → FND
	uint8_t  loop = 0;
	uint8_t  hi, lo;

	XGpio_Initialize(&gpio_fnd, GPIO_FND_DEV_ID);
	FND_Init(&gpio_fnd);
	SPI_Init(SPI_MASTER, 49); // 100MHz / (2 * 50) = 1MHz

	while (1) {
		FND_Display(&gpio_fnd, disp); // 1번 = 약 4ms

		loop++;
		if (loop == 25) { // 4ms * 25 = 100ms 마다 카운트 증가
			loop = 0;
			count++;
			if (count > 9999) count = 0;

			// 상위 byte → 하위 byte 순서로 전송, slave 수신값으로 다시 조립
			if (SPI_Loop(count >> 8, &hi) == 0 && SPI_Loop(count & 0xFF, &lo) == 0) {
				disp = ((uint16_t) hi << 8) | lo;
			}
			// 수신 실패하면 disp 유지 → FND가 멈춤 (점퍼 연결 확인용)
		}
	}

	return 0;
}
