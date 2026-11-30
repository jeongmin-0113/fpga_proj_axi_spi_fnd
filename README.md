# FPGA AXI SPI FND Controller

MicroBlaze에서 AXI4-Lite SPI master로 바이트를 보내고, 같은 보드의 AXI4-Lite SPI slave가 받은 값을 CPU가 읽어 Basys3 FND에 표시하는 미니 프로젝트.

> 보드: Basys3 (xc7a35tcpg236-1) · Vivado / Vitis 2020.2 · 제출: 2026-11-30 (PPT + 동작 영상)

## 구조

```mermaid
flowchart LR
    CPU[MicroBlaze<br/>Vitis C] <==>|AXI4-Lite| XB[AXI Interconnect]
    XB <==> MIF
    XB <==> SIF
    XB <==> G[AXI GPIO]
    subgraph PM[spi_master_v1_0 · 0x44A0_0000]
        MIF[SR · TDR · RDR · BRR] --> M[SPI Master]
    end
    subgraph PS[spi_slave_v1_0 · 0x44A1_0000]
        S[SPI Slave] --> SIF[SR · TDR · RDR]
    end
    M -->|SCLK MOSI SS_n<br/>JB → JC 점퍼| S
    S -->|MISO| M
    G --> FND[(FND 4자리)]
```

- `main.c`: 100ms마다 `count`(0~9999)를 상위·하위 byte로 master에서 전송 → slave `RDR`에서 다시 읽어 조립 → 그 값을 FND에 표시
  - FND에 보이는 숫자는 SPI를 실제로 거친 값. 점퍼가 빠지면 수신 timeout으로 FND가 멈춤
- SPI master / slave / master AXI 래퍼 원본: [ai_semiconductor_bootcamp_archive/Verilog_HDL/SPI_AXI](https://github.com/jeongmin-0113/ai_semiconductor_bootcamp_archive/tree/main/Verilog_HDL/SPI_AXI) (2026-11-25)

### 레지스터 맵

| 블록 | offset | 이름 | 내용 |
|---|---|---|---|
| master `0x44A0_0000` | `0x00` | SR | [0] busy, [1] done |
| | `0x04` | TDR | write 하면 전송 시작 |
| | `0x08` | RDR | MISO로 받은 byte |
| | `0x0C` | BRR | `clk_div` (SCLK = 100MHz / (2 × (clk_div + 1))) |
| slave `0x44A1_0000` | `0x00` | SR | [0] busy, [1] rx_valid, [2] overrun — RDR 읽으면 [1]·[2] clear |
| | `0x04` | TDR | 다음 전송 때 MISO로 보낼 byte (SS_n 하강 때 래치) |
| | `0x08` | RDR | MOSI로 받은 byte (slave `done` 때 저장) |

## 할 일

- [x] SPI slave AXI4-Lite 래퍼 (`spi_slave_v1_0`), master ↔ slave AXI TB (`tb_spi_axi_both`)
- [x] Block Design: MicroBlaze + SPI master/slave (module reference) + AXI GPIO FND
- [x] Vitis: SPI master/slave 드라이버, FND 카운터 C 프로그램
- [ ] SPI master / slave → AXI IP 패키징 (`ip_repo/`)
- [ ] 보드 동작 확인, PPT · 동작 영상

## 폴더

```
src/                     RTL — spi_master, spi_slave, AXI-Lite 래퍼 (axi_temp_v1_0*.v 안에 master · slave 래퍼 둘 다)
tb/tb_spi_master.sv      TB 3개 — loopback, master–slave, AXI master 경유 (11/25)
tb/tb_spi_axi_both.sv    master AXI ↔ slave AXI 양방향 교환 54회 (PASS 54 / FAIL 0)
constraints/             Basys3 XDC — FND, master JB1~4, slave JC1~4 (핀 순서 동일 → JB–JC 1:1 연결, GND JB5–JC5도 연결), USB UART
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

> 주의: export 전에 **Validate Design(F6)** 을 먼저 실행하세요. validate 안 된 BD에서 export 하면 module reference(SPI master/slave)의 주소 할당이 Tcl에서 빠집니다.
> export 후 `bd/design_1.tcl` 끝에 `assign_bd_address ... 0x44A00000 ... spi_master_v1_0_0`, `... 0x44A10000 ... spi_slave_v1_0_0` 두 줄이 있는지 확인.
