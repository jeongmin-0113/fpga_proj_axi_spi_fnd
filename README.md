# FPGA AXI SPI FND Controller

MicroBlaze에서 AXI4-Lite SPI master IP로 바이트를 보내고, SPI slave 쪽 FND controller가 받은 바이트로 Basys3 FND를 자리마다 제어하는 미니 프로젝트.

> 보드: Basys3 (xc7a35tcpg236-1) · Vivado / Vitis 2020.2 · 제출: 2026-11-30 (PPT + 동작 영상)

## 구조

```mermaid
flowchart LR
    CPU[MicroBlaze<br/>Vitis C] <==>|AXI4-Lite| IF[AXI-Lite Interface<br/>SR · TDR · RDR · BRR]
    subgraph P[AXI SPI Peripheral]
        IF -->|start, tx_data, clk_div| M[SPI Master]
        M -->|rx_data, busy, done| IF
    end
    subgraph F[SPI FND Controller]
        S[SPI Slave] -->|rx_data, done| C[FND Controller FSM]
    end
    M -->|SCLK MOSI SS_n| S
    S -->|MISO| M
    C --> FND[(FND 4자리)]
```

- SPI slave는 1바이트씩 받아 FND 1자리씩 갱신
- SPI master / slave / AXI 래퍼 원본: [ai_semiconductor_bootcamp_archive/Verilog_HDL/SPI_AXI](https://github.com/jeongmin-0113/ai_semiconductor_bootcamp_archive/tree/main/Verilog_HDL/SPI_AXI) (2026-11-25)

## 할 일

- [ ] SPI master + AXI-Lite 래퍼 → AXI IP 패키징 (`ip_repo/`)
- [ ] SPI FND controller 설계 (SPI slave + FND controller FSM)
- [ ] Block Design: MicroBlaze + AXI SPI IP + FND controller (`bd/`)
- [ ] Vitis: SPI 드라이버, FND 카운터 C 프로그램 (`sw/`)
- [ ] 보드 동작 확인, PPT · 동작 영상

## 폴더

```
src/          RTL — spi_master, spi_slave, AXI-Lite 래퍼 (11/25 실습에서 가져옴)
tb/           테스트벤치 — loopback, master–slave, AXI 경유
constraints/  Basys3 XDC — FND, master JB1~4, slave JC1~4·7~8, USB UART
bd/           Block Design — MicroBlaze, AXI GPIO(FND), AXI UART Lite, spi_master_v1_0 · spi_slave (module reference)
sw/fnd_control/  Vitis C — main.c (0~9999 카운터), my_fnd (AXI GPIO FND 스캔), my_spi (SR · TDR · BRR 드라이버)
```

`bd/`의 SPI 블록은 IP 패키징 전이라 module reference로 들어가 있음 → `src/`를 프로젝트에 먼저 추가한 뒤 Block Design을 열어야 함.
