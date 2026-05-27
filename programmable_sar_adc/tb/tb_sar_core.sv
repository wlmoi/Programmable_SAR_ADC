`timescale 1ns/1ps
module tb_sar_core;
    localparam int unsigned BITS = 7;

    logic clk;
    logic rst_n;
    logic start;
    logic cmp;
    logic busy;
    logic done;
    logic [BITS-1:0] code;
    logic [BITS-1:0] dac_code;
    logic phase_set;
    logic phase_eval;

    real vin;

    sar_core #(
        .BITS(BITS)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .cmp(cmp),
        .busy(busy),
        .done(done),
        .code(code),
        .dac_code(dac_code),
        .phase_set(phase_set),
        .phase_eval(phase_eval)
    );

    function real dac_from_code(input logic [BITS-1:0] code_in);
        int unsigned code_i;
        begin
            code_i = code_in;
            dac_from_code = (code_i / (1.0 * (1 << BITS))) - 0.5;
        end
    endfunction

    assign cmp = (vin >= dac_from_code(dac_code));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    function int unsigned expected_code(input real vin_in);
        real scaled;
        begin
            scaled = (vin_in + 0.5) * (1 << BITS);
            if (scaled < 0.0) begin
                expected_code = 0;
            end else if (scaled > ((1 << BITS) - 1)) begin
                expected_code = (1 << BITS) - 1;
            end else begin
                expected_code = int'(scaled);
            end
        end
    endfunction

    task automatic run_case(input real vin_in);
        int unsigned expected;
        begin
            vin = vin_in;
            start = 1'b1;
            @(posedge clk);
            start = 1'b0;
            wait (done);
            expected = expected_code(vin_in);
            if (code !== expected[BITS-1:0]) begin
                $display("FAIL vin=%f code=%0d expected=%0d", vin_in, code, expected);
                $fatal;
            end
        end
    endtask

    initial begin
        rst_n = 1'b0;
        start = 1'b0;
        vin = 0.0;
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        run_case(-0.49);
        run_case(-0.10);
        run_case(0.00);
        run_case(0.20);
        run_case(0.49);

        $display("tb_sar_core passed");
        $finish;
    end
endmodule
