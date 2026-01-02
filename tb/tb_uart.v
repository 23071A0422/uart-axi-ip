`timescale 1ns/1ps

module tb_uart();
    reg clk = 0;
    reg rst_n = 0;
    
    // AXI Signals
    reg [3:0] awaddr; reg awvalid; wire awready;
    reg [31:0] wdata; reg wvalid; wire wready;
    wire [1:0] bresp; wire bvalid; reg bready;
    reg [3:0] araddr; reg arvalid; wire arready;
    wire [31:0] rdata; wire [1:0] rresp; wire rvalid; reg rready;
    
    // UART Physical
    wire loopback;
    
    // Instantiate DUT
    uart_top dut (
        .clk(clk), .rst_n(rst_n),
        .s_axi_awaddr(awaddr), .s_axi_awvalid(awvalid), .s_axi_awready(awready),
        .s_axi_wdata(wdata), .s_axi_wstrb(4'b1111), .s_axi_wvalid(wvalid), .s_axi_wready(wready),
        .s_axi_bresp(bresp), .s_axi_bvalid(bvalid), .s_axi_bready(bready),
        .s_axi_araddr(araddr), .s_axi_arvalid(arvalid), .s_axi_arready(arready),
        .s_axi_rdata(rdata), .s_axi_rresp(rresp), .s_axi_rvalid(rvalid), .s_axi_rready(rready),
        .rx(loopback), .tx(loopback), .interrupt()
    );

    always #5 clk = ~clk; // 100MHz

    // AXI Write Task
    task axi_write(input [3:0] addr, input [31:0] data);
        begin
            @(posedge clk);
            awaddr <= addr; awvalid <= 1;
            wdata <= data; wvalid <= 1; bready <= 1;
            wait(awready && wready);
            @(posedge clk);
            awvalid <= 0; wvalid <= 0;
            wait(bvalid);
            @(posedge clk);
            bready <= 0;
        end
    endtask

    // AXI Read Task
    task axi_read(input [3:0] addr, output [31:0] data);
        begin
            @(posedge clk);
            araddr <= addr; arvalid <= 1; rready <= 1;
            wait(arready);
            @(posedge clk);
            arvalid <= 0;
            wait(rvalid);
            data = rdata;
            @(posedge clk);
            rready <= 0;
        end
    endtask

    reg [31:0] read_val;

    initial begin
        $dumpfile("uart.vcd");
        $dumpvars(0, tb_uart);
        
        #20 rst_n = 1;
        $display("--- Starting S+ UART Verification ---");
        
        // 1. Setup Baud Rate (Divisor = 2 for ultra-fast sim)
        axi_write(4'h3, 32'h80); 
        axi_write(4'h0, 32'h10); 
        axi_write(4'h1, 32'h00); 
        axi_write(4'h3, 32'h03); // 8N1 mode
        
        // 2. Transmit 'A'
        $display("[TEST] Sending Character 'A' (0x41)");
        axi_write(4'h0, 32'h41); 

        // 3. SMART POLLING: Wait for Data Ready (LSR[0])
        read_val = 0;
        while (read_val[0] == 0) begin
            axi_read(4'h5, read_val);
            #100; // Poll every 100ns
        end
        
        $display("[PASS] LSR indicates Data Ready. Val: %h", read_val);
        
        // 4. Read and Verify
        axi_read(4'h0, read_val);
        if (read_val[7:0] == 8'h41) begin
            $display("[PASS] Received Correct Data: 0x41");
        end else begin
            $display("[FAIL] Received Wrong Data: %h", read_val);
        end
        
        $display("--- S+ UART VERIFICATION COMPLETE ---");
        $finish;
    end

endmodule