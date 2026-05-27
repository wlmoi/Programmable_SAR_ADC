`timescale 1ns/1ps
module tb_ti_pipelined_sar_adc;
    localparam int unsigned TI_CHANNELS = 2;
    localparam int unsigned STAGE1_BITS = 7;
    localparam int unsigned STAGE2_BITS = 7;
    localparam int unsigned REDUNDANCY_BITS = 1;
    localparam int unsigned RDA_BITS = 8;
    localparam int unsigned OUT_BITS = STAGE1_BITS + STAGE2_BITS - REDUNDANCY_BITS;
    localparam int unsigned CH_W = (TI_CHANNELS <= 1) ? 1 : $clog2(TI_CHANNELS);

    logic clk;
    logic rst_n;

    logic [TI_CHANNELS-1:0] cmp1;
    logic [TI_CHANNELS-1:0] cmp2;
    logic [TI_CHANNELS-1:0] rda_cmp;

    logic [OUT_BITS-1:0] adc_out;
    logic adc_valid;
    logic [CH_W-1:0] adc_ch;

    logic [TI_CHANNELS-1:0] dbg_sample;
    logic [TI_CHANNELS-1:0] dbg_done;
    logic [TI_CHANNELS-1:0][STAGE1_BITS-1:0] dbg_sar1_code;
    logic [TI_CHANNELS-1:0][STAGE2_BITS-1:0] dbg_sar2_code;
    logic [TI_CHANNELS-1:0][STAGE1_BITS-1:0] dbg_sar1_dac;
    logic [TI_CHANNELS-1:0][STAGE2_BITS-1:0] dbg_sar2_dac;
    logic [TI_CHANNELS-1:0][RDA_BITS-1:0] dbg_rda_code;
    logic [TI_CHANNELS-1:0][1:0] dbg_rda_step;
    logic [TI_CHANNELS-1:0] dbg_sar1_active;
    logic [TI_CHANNELS-1:0] dbg_sar2_active;
    logic [TI_CHANNELS-1:0] dbg_sar1_done;
    logic [TI_CHANNELS-1:0] dbg_sar2_done;

    real vin_sampled [TI_CHANNELS];
    real residue [TI_CHANNELS];
    real res_amp [TI_CHANNELS];
    real res_comp [TI_CHANNELS];
    int unsigned sample_count [TI_CHANNELS];

    real gain_ideal;
    real gain_error;
    real gain;
    real rda_lsb;
    real ramp_step;

    ti_pipelined_sar_adc #(
        .TI_CHANNELS(TI_CHANNELS),
        .STAGE1_BITS(STAGE1_BITS),
        .STAGE2_BITS(STAGE2_BITS),
        .REDUNDANCY_BITS(REDUNDANCY_BITS),
        .RDA_BITS(RDA_BITS),
        .OUT_BITS(OUT_BITS),
        .CH_W(CH_W)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .cmp1(cmp1),
        .cmp2(cmp2),
        .rda_cmp(rda_cmp),
        .adc_out(adc_out),
        .adc_valid(adc_valid),
        .adc_ch(adc_ch),
        .ch_busy(),
        .dbg_sample(dbg_sample),
        .dbg_done(dbg_done),
        .dbg_sar1_code(dbg_sar1_code),
        .dbg_sar2_code(dbg_sar2_code),
        .dbg_sar1_dac(dbg_sar1_dac),
        .dbg_sar2_dac(dbg_sar2_dac),
        .dbg_rda_code(dbg_rda_code),
        .dbg_rda_step(dbg_rda_step),
        .dbg_sar1_active(dbg_sar1_active),
        .dbg_sar2_active(dbg_sar2_active),
        .dbg_sar1_done(dbg_sar1_done),
        .dbg_sar2_done(dbg_sar2_done)
    );

    function real dac1_from_code(input logic [STAGE1_BITS-1:0] code_in);
        int unsigned code_i;
        begin
            code_i = code_in;
            dac1_from_code = (code_i / (1.0 * (1 << STAGE1_BITS))) - 0.5;
        end
    endfunction

    function real dac2_from_code(input logic [STAGE2_BITS-1:0] code_in);
        int unsigned code_i;
        begin
            code_i = code_in;
            dac2_from_code = (code_i / (1.0 * (1 << STAGE2_BITS))) - 0.5;
        end
    endfunction

    function real rda_correction(input logic [RDA_BITS-1:0] code_in);
        int signed code_i;
        int signed center_i;
        begin
            code_i = code_in;
            center_i = 1 << (RDA_BITS - 1);
            rda_correction = (code_i - center_i) * rda_lsb;
        end
    endfunction

    always_comb begin
        cmp1 = '0;
        cmp2 = '0;
        rda_cmp = '0;
        for (int unsigned i = 0; i < TI_CHANNELS; i = i + 1) begin
            if (dbg_sar1_active[i]) begin
                cmp1[i] = (vin_sampled[i] >= dac1_from_code(dbg_sar1_dac[i]));
            end
            if (dbg_sar2_active[i]) begin
                cmp2[i] = (res_comp[i] >= dac2_from_code(dbg_sar2_dac[i]));
            end
            if (dbg_rda_step[i] == 2'd1) begin
                rda_cmp[i] = (res_amp[i] >= 0.0);
            end else if (dbg_rda_step[i] == 2'd3) begin
                rda_cmp[i] = (res_comp[i] >= 0.0);
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int unsigned i = 0; i < TI_CHANNELS; i = i + 1) begin
                vin_sampled[i] <= 0.0;
                residue[i] <= 0.0;
                res_amp[i] <= 0.0;
                res_comp[i] <= 0.0;
                sample_count[i] <= 0;
            end
        end else begin
            for (int unsigned i = 0; i < TI_CHANNELS; i = i + 1) begin
                if (dbg_sample[i]) begin
                    real vin_calc;
                    vin_calc = -0.49 + (sample_count[i] * ramp_step);
                    if (vin_calc > 0.49) begin
                        vin_calc = -0.49;
                        sample_count[i] <= 0;
                    end else begin
                        sample_count[i] <= sample_count[i] + 1;
                    end
                    vin_sampled[i] <= vin_calc;
                end
                if (dbg_sar1_done[i]) begin
                    residue[i] <= vin_sampled[i] - dac1_from_code(dbg_sar1_code[i]);
                    res_amp[i] <= (vin_sampled[i] - dac1_from_code(dbg_sar1_code[i])) * gain;
                end
                if (dbg_rda_step[i] == 2'd2) begin
                    res_comp[i] <= res_amp[i] + rda_correction(dbg_rda_code[i]);
                end
            end
        end
    end

    always_ff @(posedge clk) begin
        if (adc_valid) begin
            int unsigned ch_index;
            logic [OUT_BITS-1:0] expected;
            ch_index = adc_ch;
            expected = {dbg_sar1_code[ch_index], dbg_sar2_code[ch_index][STAGE2_BITS-REDUNDANCY_BITS-1:0]};
            if (adc_out !== expected) begin
                $display("ADC output mismatch ch=%0d out=%0d exp=%0d", ch_index, adc_out, expected);
                $fatal;
            end
        end
    end

    initial begin
        clk = 1'b0;
        forever #2.5 clk = ~clk;
    end

    initial begin
        gain_ideal = 32.0;
        gain_error = 0.02;
        gain = gain_ideal * (1.0 + gain_error);
        rda_lsb = 0.0005;
        ramp_step = 0.98 / 128.0;

        rst_n = 1'b0;
        repeat (10) @(posedge clk);
        rst_n = 1'b1;

        repeat (2000) @(posedge clk);

        for (int unsigned i = 0; i < TI_CHANNELS; i = i + 1) begin
            if (dbg_rda_code[i] < 8'h60 || dbg_rda_code[i] > 8'hA0) begin
                $display("RDA code out of expected range ch=%0d code=0x%0h", i, dbg_rda_code[i]);
                $fatal;
            end
        end

        $display("tb_ti_pipelined_sar_adc passed");
        $finish;
    end
endmodule
