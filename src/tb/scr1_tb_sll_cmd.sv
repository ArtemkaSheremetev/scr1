module scr1_tb_sll_cmd();

logic SLL_DETECT;
logic [4:0] RD_SLL;

always_ff @(posedge scr1_top_tb_ahb.i_top.i_imem_ahb.clk) begin
    if (SLL_DETECT) 
        $display("Detect Left Shift | PC = %h", i_top.i_core_top.i_pipe_top.curr_pc);
end


assign SLL_DETECT = (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_resp == 2'b01) &&
                    (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_rdata[6:0] == 7'b0110011) &&
                    (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_rdata[14:12] == 3'b001);

assign RD_SLL = scr1_top_tb_ahb.i_top.i_imem_ahb.imem_rdata[11:7];

endmodule

/*always_ff @(posedge scr1_top_tb_ahb.i_top.i_imem_ahb.clk) begin
    if (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_resp == 2'b01) begin
        // ответ валидный
        if (
            (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_rdata[6 : 0] == 7'b0110011) &
            (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_rdata[14 : 12] == 3'b001)
        ) begin 
            // 
            $display("Detect Left Shift | PC = %h", i_top.i_core_top.i_pipe_top.curr_pc);
        end
    end
end*/