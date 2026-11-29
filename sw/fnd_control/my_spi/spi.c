/*
 * spi.c
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */
#include "spi.h"

void SPI_Init(SPI_Typedef* spi, uint8_t clk_div) {
	spi->BRR = clk_div; // sclk = 100MHz / (2 * (clk_div + 1))
}

void SPI_Transmit(SPI_Typedef* spi, uint8_t tx_data) {
	while (spi->SR & (1 << 0))
		; // busy면 대기
	spi->TDR = tx_data; // tx 시작
	while (spi->SR & (1 << 0))
		; // 전송 끝날 때까지 대기
}
