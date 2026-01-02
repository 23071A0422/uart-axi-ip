class uart_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(uart_scoreboard)
    
    uvm_tlm_analysis_fifo #(uart_item) tx_fifo;
    uvm_tlm_analysis_fifo #(uart_item) rx_fifo;
    
    task run_phase(uvm_phase phase);
        uart_item tx_item, rx_item;
        forever begin
            tx_fifo.get(tx_item);
            rx_fifo.get(rx_item);
            
            if (tx_item.data !== rx_item.data) begin
                `uvm_error("SCBD", $sformatf("Mismatch! TX: %h RX: %h", tx_item.data, rx_item.data))
            end else begin
                `uvm_info("SCBD", "Packet Match", UVM_LOW)
            end
        end
    endtask
endclass