/*
 * spi.h
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */

#ifndef SRC_MY_SPI_SPI_H_
#define SRC_MY_SPI_SPI_H_

#include <stdint.h>

// spi master (spi_master_v1_0)
typedef struct {
	volatile uint32_t SR;  // [0] busy, [1] done
	volatile uint32_t TDR; // tx data (write 하면 전송 시작)
	volatile uint32_t RDR; // rx data
	volatile uint32_t BRR; // clk div
} SPI_Typedef;

// spi slave (spi_slave_v1_0)
typedef struct {
	volatile uint32_t SR;  // [0] busy, [1] rx_valid, [2] overrun (RDR 읽으면 clear)
	volatile uint32_t TDR; // 다음 전송 때 MISO로 보낼 데이터
	volatile uint32_t RDR; // 마지막 수신 데이터
} SPI_Slave_Typedef;

#define SPI_SLAVE_SR_RX_VALID (1 << 1)

void SPI_Init(SPI_Typedef* spi, uint8_t clk_div);
void SPI_Transmit(SPI_Typedef* spi, uint8_t tx_data);

void SPI_Slave_SetTx(SPI_Slave_Typedef* spi, uint8_t tx_data);
int  SPI_Slave_Receive(SPI_Slave_Typedef* spi, uint8_t* rx_data); // 0: 수신, -1: timeout

#endif /* SRC_MY_SPI_SPI_H_ */
