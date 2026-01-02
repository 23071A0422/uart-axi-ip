class uart_monitor extends uvm_monitor;
    `uvm_component_utils(uart_monitor)
    
    uvm_analysis_port #(uart_item) mon_ap;
    virtual uart_if vif;
    
    task run_phase(uvm_phase phase);
        forever begin
            // Monitor AXI bus and UART physical lines
            // Convert bit-wiggles to transactions
            uart_item item = uart_item::type_id::create("item");
            // ... (Sampling logic)
            mon_ap.write(item);
        end
    endtask
endclass