//Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2020.2 (win64) Build 3064766 Wed Nov 18 09:12:45 MST 2020
//Date        : Mon Nov 30 00:48:36 2026
//Host        : DESKTOP-7CFQ9ND running 64-bit major release  (build 9200)
//Command     : generate_target design_1_wrapper.bd
//Design      : design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module design_1_wrapper
   (busy_s,
    done_s,
    miso_m,
    miso_s,
    mosi_m,
    mosi_s,
    reset,
    sclk_m,
    sclk_s,
    seven_seg_com_tri_o,
    seven_seg_font_tri_o,
    ss_n_m,
    ss_n_s,
    sys_clock,
    usb_uart_rxd,
    usb_uart_txd);
  output busy_s;
  output done_s;
  input miso_m;
  output miso_s;
  output mosi_m;
  input mosi_s;
  input reset;
  output sclk_m;
  input sclk_s;
  output [3:0]seven_seg_com_tri_o;
  output [7:0]seven_seg_font_tri_o;
  output ss_n_m;
  input ss_n_s;
  input sys_clock;
  input usb_uart_rxd;
  output usb_uart_txd;

  wire busy_s;
  wire done_s;
  wire miso_m;
  wire miso_s;
  wire mosi_m;
  wire mosi_s;
  wire reset;
  wire sclk_m;
  wire sclk_s;
  wire [3:0]seven_seg_com_tri_o;
  wire [7:0]seven_seg_font_tri_o;
  wire ss_n_m;
  wire ss_n_s;
  wire sys_clock;
  wire usb_uart_rxd;
  wire usb_uart_txd;

  design_1 design_1_i
       (.busy_s(busy_s),
        .done_s(done_s),
        .miso_m(miso_m),
        .miso_s(miso_s),
        .mosi_m(mosi_m),
        .mosi_s(mosi_s),
        .reset(reset),
        .sclk_m(sclk_m),
        .sclk_s(sclk_s),
        .seven_seg_com_tri_o(seven_seg_com_tri_o),
        .seven_seg_font_tri_o(seven_seg_font_tri_o),
        .ss_n_m(ss_n_m),
        .ss_n_s(ss_n_s),
        .sys_clock(sys_clock),
        .usb_uart_rxd(usb_uart_rxd),
        .usb_uart_txd(usb_uart_txd));
endmodule
