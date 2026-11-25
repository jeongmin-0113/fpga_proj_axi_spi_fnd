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
src/          RTL (spi_master, spi_slave, AXI 래퍼, FND controller)
tb/           테스트벤치
constraints/  Basys3 XDC
ip_repo/      패키징한 AXI SPI IP
bd/           Block Design (.bd, wrapper)
sw/           Vitis 애플리케이션 소스
docs/         PPT, 이미지
```
