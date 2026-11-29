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
src/                     RTL — spi_master, spi_slave, AXI-Lite 래퍼 (11/25 실습에서 가져옴)
tb/tb_spi_master.sv      TB 3개 — loopback, master–slave, AXI 경유
constraints/             Basys3 XDC — FND, master JB1~4, slave JC1~4·7~8, USB UART
bd/design_1.tcl          Block Design 복원 스크립트 (write_bd_tcl)
hw/design_1_wrapper.xsa  bitstream 포함 XSA — Vitis platform 입력
sw/fnd_control/src/      Vitis 앱 소스 — main.c (0~9999 카운터), my_fnd (AXI GPIO FND 스캔), my_spi (SR · TDR · BRR)
vivado/                  create_project.tcl (프로젝트 + BD 생성), build.tcl (bitstream → XSA)
vitis/                   create_workspace.tcl (platform + 앱 생성, 빌드)
build/                   스크립트 출력 (git 제외)
```

## 다른 PC에서 실행

> 필요: Vivado / Vitis **2020.2**, Basys3 board file (`digilentinc.com:basys3:part0:1.2`, Digilent vivado-boards).
> 명령은 레포 루트에서 실행. Windows는 `vivado.bat`, `xsct.bat` 경로를 쓰거나 Vitis/Vivado 설치 폴더의 `settings64.bat` 실행 후 사용.

**보드에 바로 올리기 (Vitis만)** — 레포의 XSA 사용

```
xsct vitis/create_workspace.tcl
```

1. Vitis 실행 → workspace로 `build/vitis` 선택
2. `fnd_control` 우클릭 → Run As → Launch Hardware (bitstream 포함 XSA라 FPGA 프로그래밍까지 같이 됨)

`sw/fnd_control/src`는 앱에 **링크**로 들어가 있어서 Vitis에서 고치면 레포 파일이 바로 바뀜.

**하드웨어까지 다시 만들기**

```
vivado -mode batch -source vivado/create_project.tcl   # build/vivado/axi_spi_fnd.xpr 생성 (GUI로 열어서 작업 가능)
vivado -mode batch -source vivado/build.tcl            # 합성 → 구현 → bitstream → hw/design_1_wrapper.xsa 갱신
xsct vitis/create_workspace.tcl                        # 새 XSA로 Vitis workspace 다시 생성
```

Block Design을 GUI에서 고쳤으면 Tcl 콘솔에서 다시 export 해서 커밋:

```
write_bd_tcl -force -no_ip_version <repo>/bd/design_1.tcl
```

> 주의: SPI 블록은 IP 패키징 전이라 module reference입니다. `write_bd_tcl`이 이 블록의 주소 할당(`0x44A00000`)을 빠뜨리므로, 다시 export 하면 `bd/design_1.tcl` 끝의 `assign_bd_address ... spi_master_v1_0_0/s00_axi/reg0` 줄을 다시 넣어야 합니다.
