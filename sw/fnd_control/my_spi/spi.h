/*
 * spi.h
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */

#ifndef SRC_MY_SPI_SPI_H_
#define SRC_MY_SPI_SPI_H_

#include <stdint.h>

typedef struct {
	volatile uint32_t SR;  // [0] busy, [1] done
	volatile uint32_t TDR; // tx data (write 하면 전송 시작)
	volatile uint32_t RDR; // rx data
	volatile uint32_t BRR; // clk div
} SPI_Typedef;

void SPI_Init(SPI_Typedef* spi, uint8_t clk_div);
void SPI_Transmit(SPI_Typedef* spi, uint8_t tx_data);

#endif /* SRC_MY_SPI_SPI_H_ */
