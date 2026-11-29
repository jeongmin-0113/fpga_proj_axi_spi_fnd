/*
 * fnd.c
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */
#include "fnd.h"

// 0 ~ 9 font (common anode -> 0이 켜짐)
uint8_t font[10] = { 0xC0, 0xF9, 0xA4, 0xB0, 0x99, 0x92, 0x82, 0xF8, 0x80, 0x90 };

void FND_Init(XGpio* gpio) {
	XGpio_SetDataDirection(gpio, FND_COM, 0x0);  // output
	XGpio_SetDataDirection(gpio, FND_FONT, 0x0); // output
}

void FND_Display(XGpio* gpio, uint16_t num) {
	uint8_t digit[4];
	digit[0] = num % 10;        // 1의 자리
	digit[1] = num / 10 % 10;   // 10의 자리
	digit[2] = num / 100 % 10;  // 100의 자리
	digit[3] = num / 1000 % 10; // 1000의 자리

	for (int i = 0; i < 4; i++) {
		XGpio_DiscreteWrite(gpio, FND_COM, 0xF);            // 전부 끄고 (잔상 방지)
		XGpio_DiscreteWrite(gpio, FND_FONT, font[digit[i]]); // 숫자 쓰고
		XGpio_DiscreteWrite(gpio, FND_COM, ~(1 << i) & 0xF); // i번째 자리 켜기
		usleep(1000);                                         // 1ms 유지
	}
}
