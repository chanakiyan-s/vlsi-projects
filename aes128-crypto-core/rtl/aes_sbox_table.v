// Table S-box. Written by tools/gen_sbox.py from the FIPS-197 definition.
// inv = 0: SubBytes (FIPS-197 figure 7),  inv = 1: InvSubBytes (figure 14)
// As in the standard: the high digit of x picks a row, the low digit a column.
module aes_sbox_table (
    input  wire       inv,
    input  wire [7:0] x,
    output wire [7:0] y
);
    reg [127:0] row;
    always @(*)
        case ({inv, x[7:4]})
            5'h00: row = 128'h637c777b_f26b6fc5_3001672b_fed7ab76;
            5'h01: row = 128'hca82c97d_fa5947f0_add4a2af_9ca472c0;
            5'h02: row = 128'hb7fd9326_363ff7cc_34a5e5f1_71d83115;
            5'h03: row = 128'h04c723c3_1896059a_071280e2_eb27b275;
            5'h04: row = 128'h09832c1a_1b6e5aa0_523bd6b3_29e32f84;
            5'h05: row = 128'h53d100ed_20fcb15b_6acbbe39_4a4c58cf;
            5'h06: row = 128'hd0efaafb_434d3385_45f9027f_503c9fa8;
            5'h07: row = 128'h51a3408f_929d38f5_bcb6da21_10fff3d2;
            5'h08: row = 128'hcd0c13ec_5f974417_c4a77e3d_645d1973;
            5'h09: row = 128'h60814fdc_222a9088_46eeb814_de5e0bdb;
            5'h0a: row = 128'he0323a0a_4906245c_c2d3ac62_9195e479;
            5'h0b: row = 128'he7c8376d_8dd54ea9_6c56f4ea_657aae08;
            5'h0c: row = 128'hba78252e_1ca6b4c6_e8dd741f_4bbd8b8a;
            5'h0d: row = 128'h703eb566_4803f60e_613557b9_86c11d9e;
            5'h0e: row = 128'he1f89811_69d98e94_9b1e87e9_ce5528df;
            5'h0f: row = 128'h8ca1890d_bfe64268_41992d0f_b054bb16;
            5'h10: row = 128'h52096ad5_3036a538_bf40a39e_81f3d7fb;
            5'h11: row = 128'h7ce33982_9b2fff87_348e4344_c4dee9cb;
            5'h12: row = 128'h547b9432_a6c2233d_ee4c950b_42fac34e;
            5'h13: row = 128'h082ea166_28d924b2_765ba249_6d8bd125;
            5'h14: row = 128'h72f8f664_86689816_d4a45ccc_5d65b692;
            5'h15: row = 128'h6c704850_fdedb9da_5e154657_a78d9d84;
            5'h16: row = 128'h90d8ab00_8cbcd30a_f7e45805_b8b34506;
            5'h17: row = 128'hd02c1e8f_ca3f0f02_c1afbd03_01138a6b;
            5'h18: row = 128'h3a911141_4f67dcea_97f2cfce_f0b4e673;
            5'h19: row = 128'h96ac7422_e7ad3585_e2f937e8_1c75df6e;
            5'h1a: row = 128'h47f11a71_1d29c589_6fb7620e_aa18be1b;
            5'h1b: row = 128'hfc563e4b_c6d27920_9adbc0fe_78cd5af4;
            5'h1c: row = 128'h1fdda833_8807c731_b1121059_2780ec5f;
            5'h1d: row = 128'h60517fa9_19b54a0d_2de57a9f_93c99cef;
            5'h1e: row = 128'ha0e03b4d_ae2af5b0_c8ebbb3c_83539961;
            5'h1f: row = 128'h172b047e_ba77d626_e1691463_55210c7d;
            default: row = 128'h0;
        endcase

    assign y = row[{~x[3:0], 3'b000} +: 8];     // column 0 is the leftmost byte
endmodule
