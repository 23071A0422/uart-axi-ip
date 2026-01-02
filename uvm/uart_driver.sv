class uart_driver extends uvm_driver #(uart_item);
    `uvm_component_utils(uart_driver)
    
    virtual uart_if vif;
    
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        forever begin
            seq_item_port.get_next_item(req);
            drive_item(req);
            seq_item_port.item_done();
        end
    endtask
    
    task drive_item(uart_item item);
        // Drive AXI Lite bus based on transaction type
        if (item.rw == WRITE) begin
            vif.awaddr <= item.addr;
            vif.wdata <= item.data;
            // ... (Handshake logic)
        end
    endtask
endclass