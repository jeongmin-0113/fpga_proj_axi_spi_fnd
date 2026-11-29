/*
 * fnd.h
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */

#ifndef SRC_MY_FND_FND_H_
#define SRC_MY_FND_FND_H_

#include <stdint.h>
#include "sleep.h"
#include "xgpio.h"

#define FND_COM  1 // GPIO ch1 : 자리 선택 (an[3:0], active low)
#define FND_FONT 2 // GPIO ch2 : 숫자 모양 (seg[7:0], active low)

void FND_Init(XGpio* gpio);
void FND_Display(XGpio* gpio, uint16_t num); // 4자리 한 번씩 표시 (약 4ms)

#endif /* SRC_MY_FND_FND_H_ */
