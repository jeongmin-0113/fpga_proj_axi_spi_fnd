`timescale 1ns / 1ps

// spi_master_v1_0 (AXI) ─ SPI ─ spi_slave_v1_0 (AXI) 양방향 교환 검증
//   main.c와 같은 순서: master BRR 설정 → slave TDR 설정 → master TDR write
//   → master busy 해제 대기 → slave SR.rx_valid 폴링 → slave RDR / master RDR 비교

interface axil_if (input logic clk);
    logic [ 3:0] awaddr;
    logic [ 2:0] awprot;
    logic        awvalid, awready;
    logic [31:0] wdata;
    logic [ 3:0] wstrb;
    logic        wvalid, wready;
    logic [ 1:0] bresp;
    logic        bvalid, bready;
    logic [ 3:0] araddr;
    logic [ 2:0] arprot;
    logic        arvalid, arready;
    logic [31:0] rdata;
    logic [ 1:0] rresp;
    logic        rvalid, rready;

    task automatic init();
        awaddr = 0; awprot = 0; awvalid = 0; wdata = 0; wstrb = 0; wvalid = 0; bready = 0;
        araddr = 0; arprot = 0; arvalid = 0; rready = 0;
    endtask

    task automatic write(input logic [3:0] addr, input logic [31:0] data);
        @(posedge clk);
        awaddr <= addr; awvalid <= 1; wdata <= data; wstrb <= 4'hF; wvalid <= 1; bready <= 1;
        do @(posedge clk); while (!(awready && wready));
        awvalid <= 0; wvalid <= 0;
        do @(posedge clk); while (!bvalid);
        bready <= 0;
    endtask

    task automatic read(input logic [3:0] addr, output logic [31:0] data);
        @(posedge clk);
        araddr <= addr; arvalid <= 1; rready <= 1;
        do @(posedge clk); while (!arready);
        arvalid <= 0;
        while (!rvalid) @(posedge clk);
        data = rdata;
        @(posedge clk);
        rready <= 0;
    endtask
endinterface

module tb_spi_axi_both ();
    logic clk = 0, rstn;
    always #5 clk = ~clk;

    logic sclk, mosi, miso, ss_n;

    axil_if m (clk);  // master 쪽 AXI
    axil_if s (clk);  // slave 쪽 AXI

    spi_master_v1_0 dut_m (
        .sclk(sclk), .mosi(mosi), .miso(miso), .ss_n(ss_n),
        .s00_axi_aclk(clk), .s00_axi_aresetn(rstn),
        .s00_axi_awaddr(m.awaddr), .s00_axi_awprot(m.awprot), .s00_axi_awvalid(m.awvalid), .s00_axi_awready(m.awready),
        .s00_axi_wdata(m.wdata), .s00_axi_wstrb(m.wstrb), .s00_axi_wvalid(m.wvalid), .s00_axi_wready(m.wready),
        .s00_axi_bresp(m.bresp), .s00_axi_bvalid(m.bvalid), .s00_axi_bready(m.bready),
        .s00_axi_araddr(m.araddr), .s00_axi_arprot(m.arprot), .s00_axi_arvalid(m.arvalid), .s00_axi_arready(m.arready),
        .s00_axi_rdata(m.rdata), .s00_axi_rresp(m.rresp), .s00_axi_rvalid(m.rvalid), .s00_axi_rready(m.rready)
    );

    spi_slave_v1_0 dut_s (
        .sclk(sclk), .mosi(mosi), .miso(miso), .ss_n(ss_n),
        .s00_axi_aclk(clk), .s00_axi_aresetn(rstn),
        .s00_axi_awaddr(s.awaddr), .s00_axi_awprot(s.awprot), .s00_axi_awvalid(s.awvalid), .s00_axi_awready(s.awready),
        .s00_axi_wdata(s.wdata), .s00_axi_wstrb(s.wstrb), .s00_axi_wvalid(s.wvalid), .s00_axi_wready(s.wready),
        .s00_axi_bresp(s.bresp), .s00_axi_bvalid(s.bvalid), .s00_axi_bready(s.bready),
        .s00_axi_araddr(s.araddr), .s00_axi_arprot(s.arprot), .s00_axi_arvalid(s.arvalid), .s00_axi_arready(s.arready),
        .s00_axi_rdata(s.rdata), .s00_axi_rresp(s.rresp), .s00_axi_rvalid(s.rvalid), .s00_axi_rready(s.rready)
    );

    localparam SR = 4'h0, TDR = 4'h4, RDR = 4'h8, BRR = 4'hC;

    int pass = 0, fail = 0;

    task automatic exchange(input logic [7:0] m_tx, input logic [7:0] s_tx);
        logic [31:0] sr, m_rdr, s_rdr;
        int n;
        s.write(TDR, s_tx);                          // slave가 돌려줄 값
        m.write(TDR, m_tx);                          // 전송 시작
        do m.read(SR, sr); while (sr[0]);            // master busy 해제 대기
        n = 0;
        do begin s.read(SR, sr); n++; end while (!sr[1] && n < 100);  // slave rx_valid
        s.read(RDR, s_rdr);
        m.read(RDR, m_rdr);
        s.read(SR, sr);                              // RDR 읽은 뒤 rx_valid clear 확인
        if (s_rdr[7:0] == m_tx && m_rdr[7:0] == s_tx && sr[1] == 0) begin
            pass++;
        end else begin
            fail++;
            $display("[%0t] FAIL: m_tx %02x -> s_rdr %02x | s_tx %02x -> m_rdr %02x | rx_valid after read %b",
                     $time, m_tx, s_rdr[7:0], s_tx, m_rdr[7:0], sr[1]);
        end
    endtask

    initial begin
        m.init(); s.init();
        rstn = 0;
        repeat (5) @(posedge clk);
        rstn = 1;
        repeat (5) @(posedge clk);

        m.write(BRR, 4);  // 10MHz (TB 시간 단축, 보드는 49 = 1MHz)

        exchange(8'h00, 8'hFF);
        exchange(8'hFF, 8'h00);
        exchange(8'hA5, 8'h5A);
        exchange(8'h27, 8'h0F);  // count = 9999 = 0x270F 상위/하위
        repeat (50) exchange($urandom, $urandom);

        $display("RESULT: PASS %0d / FAIL %0d", pass, fail);
        $finish;
    end
endmodule
