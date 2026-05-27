`timescale 1ns/1ps
module sar_core #(
    parameter int unsigned BITS = 7
) (
    input  logic                 clk,
    input  logic                 rst_n,
    input  logic                 start,
    input  logic                 cmp,
    output logic                 busy,
    output logic                 done,
    output logic [BITS-1:0]       code,
    output logic [BITS-1:0]       dac_code,
    output logic                 phase_set,
    output logic                 phase_eval
);

    localparam int unsigned IDX_W = (BITS <= 1) ? 1 : $clog2(BITS);

    typedef enum logic [1:0] {S_IDLE, S_SET, S_EVAL, S_DONE} state_t;
    state_t state;

    logic [IDX_W-1:0] idx;
    logic [BITS-1:0]  trial_code;
    logic [BITS-1:0]  bit_mask;

    always_comb begin
        bit_mask = '0;
        if (state == S_SET || state == S_EVAL) begin
            bit_mask[idx] = 1'b1;
        end
    end

    assign phase_set  = (state == S_SET);
    assign phase_eval = (state == S_EVAL);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= S_IDLE;
            busy       <= 1'b0;
            done       <= 1'b0;
            code       <= '0;
            trial_code <= '0;
            dac_code   <= '0;
            idx        <= '0;
        end else begin
            done <= 1'b0;
            case (state)
                S_IDLE: begin
                    busy <= 1'b0;
                    if (start) begin
                        code       <= '0;
                        trial_code <= '0;
                        dac_code   <= '0;
                        idx        <= IDX_W'(BITS - 1);
                        state      <= S_SET;
                        busy       <= 1'b1;
                    end
                end
                S_SET: begin
                    trial_code <= code | bit_mask;
                    dac_code   <= code | bit_mask;
                    state      <= S_EVAL;
                end
                S_EVAL: begin
                    if (cmp) begin
                        code <= trial_code;
                    end else begin
                        code <= trial_code & ~bit_mask;
                    end
                    dac_code <= trial_code;
                    if (idx == '0) begin
                        state <= S_DONE;
                    end else begin
                        idx   <= idx - 1'b1;
                        state <= S_SET;
                    end
                end
                S_DONE: begin
                    busy  <= 1'b0;
                    done  <= 1'b1;
                    state <= S_IDLE;
                end
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
