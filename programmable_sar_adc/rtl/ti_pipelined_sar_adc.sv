`timescale 1ns/1ps
// William Anthony: Architecture inspired by Li et al., IEEE SSCL 2026 (two-way TI pipelined-SAR ADC with RDA).
// This RTL models the digital control and background RDA loop only; analog blocks are abstracted in testbenches.
module ti_pipelined_sar_adc #(
    parameter int unsigned TI_CHANNELS = 2,
    parameter int unsigned STAGE1_BITS = 7,
    parameter int unsigned STAGE2_BITS = 7,
    parameter int unsigned REDUNDANCY_BITS = 1,
    parameter int unsigned RDA_BITS = 8,
    parameter int unsigned OUT_BITS = STAGE1_BITS + STAGE2_BITS - REDUNDANCY_BITS,
    parameter int unsigned CH_W = (TI_CHANNELS <= 1) ? 1 : $clog2(TI_CHANNELS)
) (
    input  logic                                     clk,
    input  logic                                     rst_n,
    input  logic [TI_CHANNELS-1:0]                   cmp1,
    input  logic [TI_CHANNELS-1:0]                   cmp2,
    input  logic [TI_CHANNELS-1:0]                   rda_cmp,
    output logic [OUT_BITS-1:0]                      adc_out,
    output logic                                     adc_valid,
    output logic [CH_W-1:0]                          adc_ch,
    output logic [TI_CHANNELS-1:0]                   ch_busy,
    output logic [TI_CHANNELS-1:0]                   dbg_sample,
    output logic [TI_CHANNELS-1:0]                   dbg_done,
    output logic [TI_CHANNELS-1:0] [STAGE1_BITS-1:0] dbg_sar1_code,
    output logic [TI_CHANNELS-1:0] [STAGE2_BITS-1:0] dbg_sar2_code,
    output logic [TI_CHANNELS-1:0] [STAGE1_BITS-1:0] dbg_sar1_dac,
    output logic [TI_CHANNELS-1:0] [STAGE2_BITS-1:0] dbg_sar2_dac,
    output logic [TI_CHANNELS-1:0] [RDA_BITS-1:0]    dbg_rda_code,
    output logic [TI_CHANNELS-1:0] [1:0]             dbg_rda_step,
    output logic [TI_CHANNELS-1:0]                   dbg_sar1_active,
    output logic [TI_CHANNELS-1:0]                   dbg_sar2_active,
    output logic [TI_CHANNELS-1:0]                   dbg_sar1_done,
    output logic [TI_CHANNELS-1:0]                   dbg_sar2_done
);

    logic [CH_W-1:0] rr_ptr;
    logic [TI_CHANNELS-1:0] ch_start;
    logic [TI_CHANNELS-1:0] ch_busy_i;
    logic [TI_CHANNELS-1:0] ch_done;
    logic [TI_CHANNELS-1:0] [OUT_BITS-1:0] ch_code_out;

    assign ch_busy = ch_busy_i;
    assign dbg_done = ch_done;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rr_ptr <= '0;
        end else begin
            rr_ptr <= rr_ptr + 1'b1;
        end
    end

    always_comb begin
        for (int unsigned i = 0; i < TI_CHANNELS; i = i + 1) begin
            ch_start[i] = 1'b0;
            if (rr_ptr == CH_W'(i)) begin
                ch_start[i] = ~ch_busy_i[i];
            end
        end
    end

    genvar gi;
    generate
        for (gi = 0; gi < TI_CHANNELS; gi = gi + 1) begin : gen_ch
            sar_channel #(
                .STAGE1_BITS(STAGE1_BITS),
                .STAGE2_BITS(STAGE2_BITS),
                .REDUNDANCY_BITS(REDUNDANCY_BITS),
                .RDA_BITS(RDA_BITS),
                .OUT_BITS(OUT_BITS)
            ) u_ch (
                .clk(clk),
                .rst_n(rst_n),
                .start(ch_start[gi]),
                .cmp1(cmp1[gi]),
                .cmp2(cmp2[gi]),
                .rda_cmp(rda_cmp[gi]),
                .busy(ch_busy_i[gi]),
                .done(ch_done[gi]),
                .sample_pulse(dbg_sample[gi]),
                .sar1_active(dbg_sar1_active[gi]),
                .sar2_active(dbg_sar2_active[gi]),
                .sar1_done(dbg_sar1_done[gi]),
                .sar2_done(dbg_sar2_done[gi]),
                .sar1_code(dbg_sar1_code[gi]),
                .sar2_code(dbg_sar2_code[gi]),
                .sar1_dac_code(dbg_sar1_dac[gi]),
                .sar2_dac_code(dbg_sar2_dac[gi]),
                .rda_code(dbg_rda_code[gi]),
                .rda_step(dbg_rda_step[gi]),
                .code_out(ch_code_out[gi])
            );
        end
    endgenerate

    logic [OUT_BITS-1:0] next_adc_out;
    logic [CH_W-1:0]     next_adc_ch;
    logic               next_adc_valid;

    always_comb begin
        next_adc_valid = 1'b0;
        next_adc_out   = adc_out;
        next_adc_ch    = adc_ch;
        for (int unsigned i = 0; i < TI_CHANNELS; i = i + 1) begin
            if (ch_done[i]) begin
                next_adc_valid = 1'b1;
                next_adc_out   = ch_code_out[i];
                next_adc_ch    = CH_W'(i);
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            adc_valid <= 1'b0;
            adc_out   <= '0;
            adc_ch    <= '0;
        end else begin
            adc_valid <= next_adc_valid;
            adc_out   <= next_adc_out;
            adc_ch    <= next_adc_ch;
        end
    end
endmodule
