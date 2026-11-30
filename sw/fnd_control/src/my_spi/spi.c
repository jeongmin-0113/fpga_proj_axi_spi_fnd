/*
 * spi.c
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */
#include "spi.h"

#define SPI_SLAVE_TIMEOUT 10000 // 1byte @1MHz = 8us, 넉넉하게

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

void SPI_Slave_SetTx(SPI_Slave_Typedef* spi, uint8_t tx_data) {
	spi->TDR = tx_data; // 다음 SS 하강 때 slave가 래치
}

int SPI_Slave_Receive(SPI_Slave_Typedef* spi, uint8_t* rx_data) {
	// master 전송이 끝나도 slave done은 동기화 지연만큼 늦게 옴 → rx_valid 폴링
	for (uint32_t i = 0; i < SPI_SLAVE_TIMEOUT; i++) {
		if (spi->SR & SPI_SLAVE_SR_RX_VALID) {
			*rx_data = (uint8_t) spi->RDR; // RDR 읽으면 rx_valid clear
			return 0;
		}
	}
	return -1; // 점퍼 빠짐 등으로 수신 없음
}
