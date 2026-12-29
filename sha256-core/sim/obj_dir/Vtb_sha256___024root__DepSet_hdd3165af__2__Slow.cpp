// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_sha256.h for the primary calling header

#include "Vtb_sha256__pch.h"
#include "Vtb_sha256___024root.h"

VL_ATTR_COLD void Vtb_sha256___024root___stl_sequent__TOP__0(Vtb_sha256___024root* vlSelf);

VL_ATTR_COLD void Vtb_sha256___024root___eval_stl(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___eval_stl\n"); );
    // Body
    if ((1ULL & vlSelf->__VstlTriggered.word(0U))) {
        Vtb_sha256___024root___stl_sequent__TOP__0(vlSelf);
    }
}

VL_ATTR_COLD void Vtb_sha256___024root___eval_triggers__stl(Vtb_sha256___024root* vlSelf);

VL_ATTR_COLD bool Vtb_sha256___024root___eval_phase__stl(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___eval_phase__stl\n"); );
    // Init
    CData/*0:0*/ __VstlExecute;
    // Body
    Vtb_sha256___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = vlSelf->__VstlTriggered.any();
    if (__VstlExecute) {
        Vtb_sha256___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_sha256___024root___dump_triggers__act(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VactTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 0 is active: @(posedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((2ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 1 is active: @(negedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((4ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 2 is active: @(posedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.rst_n)\n");
    }
    if ((8ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 3 is active: @(posedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x10ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 4 is active: @(negedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x20ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 5 is active: @(posedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x40ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 6 is active: @(posedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x80ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 7 is active: @(negedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x100ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 8 is active: @(posedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x200ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 9 is active: @(posedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x400ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 10 is active: @(negedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x800ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 11 is active: @(posedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x1000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 12 is active: @(posedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((0x2000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 13 is active: @(negedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((0x4000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 14 is active: @(posedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x8000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 15 is active: @(posedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x10000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 16 is active: @(negedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x20000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 17 is active: @(posedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x40000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 18 is active: @(posedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x80000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 19 is active: @(negedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x100000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 20 is active: @(posedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x200000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 21 is active: @(posedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x400000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 22 is active: @(negedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x800000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 23 is active: @(posedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x1000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 24 is active: @(posedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((0x2000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 25 is active: @(negedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((0x4000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 26 is active: @(posedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x8000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 27 is active: @(posedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x10000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 28 is active: @(negedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x20000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 29 is active: @(posedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x40000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 30 is active: @(posedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x80000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 31 is active: @(negedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x100000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 32 is active: @(posedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x200000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 33 is active: @(posedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x400000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 34 is active: @(negedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x800000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 35 is active: @(posedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x1000000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 36 is active: @([true] __VdlySched.awaitingCurrentTime())\n");
    }
    if ((0x2000000000ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 37 is active: @([changed] (tb_sha256.__Vcellout__g_u[2].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[0].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[0].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[0].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[0].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[0].g_c[1].g_on.env__done & tb_sha256.__Vcellout__g_u[0].g_p[0].g_c[0].g_on.env__done))))))))))))\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_sha256___024root___dump_triggers__nba(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___dump_triggers__nba\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VnbaTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 0 is active: @(posedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((2ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 1 is active: @(negedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((4ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 2 is active: @(posedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.rst_n)\n");
    }
    if ((8ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 3 is active: @(posedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x10ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 4 is active: @(negedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x20ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 5 is active: @(posedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x40ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 6 is active: @(posedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x80ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 7 is active: @(negedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x100ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 8 is active: @(posedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x200ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 9 is active: @(posedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x400ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 10 is active: @(negedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x800ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 11 is active: @(posedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x1000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 12 is active: @(posedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((0x2000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 13 is active: @(negedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((0x4000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 14 is active: @(posedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x8000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 15 is active: @(posedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x10000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 16 is active: @(negedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x20000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 17 is active: @(posedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x40000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 18 is active: @(posedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x80000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 19 is active: @(negedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x100000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 20 is active: @(posedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x200000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 21 is active: @(posedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x400000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 22 is active: @(negedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x800000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 23 is active: @(posedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x1000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 24 is active: @(posedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((0x2000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 25 is active: @(negedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.clk)\n");
    }
    if ((0x4000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 26 is active: @(posedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x8000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 27 is active: @(posedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x10000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 28 is active: @(negedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.clk)\n");
    }
    if ((0x20000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 29 is active: @(posedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x40000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 30 is active: @(posedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x80000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 31 is active: @(negedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.clk)\n");
    }
    if ((0x100000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 32 is active: @(posedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.clk or negedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.rst_n)\n");
    }
    if ((0x200000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 33 is active: @(posedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x400000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 34 is active: @(negedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.clk)\n");
    }
    if ((0x800000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 35 is active: @(posedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.clk or negedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.rst_n)\n");
    }
    if ((0x1000000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 36 is active: @([true] __VdlySched.awaitingCurrentTime())\n");
    }
    if ((0x2000000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 37 is active: @([changed] (tb_sha256.__Vcellout__g_u[2].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[0].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[0].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[0].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[0].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[0].g_c[1].g_on.env__done & tb_sha256.__Vcellout__g_u[0].g_p[0].g_c[0].g_on.env__done))))))))))))\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtb_sha256___024root___ctor_var_reset(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___ctor_var_reset\n"); );
    // Body
    for (int __Vi0 = 0; __Vi0 < 12; ++__Vi0) {
        vlSelf->tb_sha256__DOT__checks[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 12; ++__Vi0) {
        vlSelf->tb_sha256__DOT__errors[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 12; ++__Vi0) {
        vlSelf->tb_sha256__DOT__hashes[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 2; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 3; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 3; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 3; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__base = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 3; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__base = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 5; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 5; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 5; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early_kw__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early_kw__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__g_early_kw__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__g_early_kw__DOT__kw = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep = VL_RAND_RESET_I(4);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig[__Vi0]);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224[__Vi0] = VL_RAND_RESET_I(1);
    }
    for (int __Vi0 = 0; __Vi0 < 16; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__next_id = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec = 0;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__gap = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dbl_end = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stop_cyc = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__const_a = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__p = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__r = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__junk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drive__Vstatic__m = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vi = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__model);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__drain__Vstatic__guard = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__i = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__n = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__len = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__c0 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__pick = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__kb[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__db[__Vi0] = VL_RAND_RESET_I(8);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__Vstatic__kl = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__t4__DOT__base = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__1 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hafa6a229__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_h2019efc3__0 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__2 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT____Vlvbound_hb8a8e860__3 = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__buffer);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail = VL_RAND_RESET_I(6);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t = VL_RAND_RESET_I(6);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__s);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum);
    VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain);
    VL_RAND_RESET_W(512, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__w_next);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next = VL_RAND_RESET_I(6);
    for (int __Vi0 = 0; __Vi0 < 5; ++__Vi0) {
        VL_RAND_RESET_W(256, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__v[__Vi0]);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early_kw__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early_kw__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__g_early_kw__DOT__kw = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__k = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__g_early_kw__DOT__kw = VL_RAND_RESET_I(32);
    for (int __Vi0 = 0; __Vi0 < 4224; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__msg[__Vi0] = VL_RAND_RESET_I(8);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__K[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV256[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__IV224[__Vi0] = VL_RAND_RESET_I(32);
    }
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__target);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__r);
    VL_RAND_RESET_W(128, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__cbrt_frac__Vstatic__c);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__target);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__r);
    VL_RAND_RESET_W(160, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__c);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__sqrt_frac__Vstatic__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__q = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__isprime = VL_RAND_RESET_I(1);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__root = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 8; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__H[__Vi0] = VL_RAND_RESET_I(32);
    }
    for (int __Vi0 = 0; __Vi0 < 64; ++__Vi0) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__W[__Vi0] = VL_RAND_RESET_I(32);
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__a = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__b = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__c = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__d = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__e = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__f = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__g = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__h = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T1 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__T2 = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__bits = VL_RAND_RESET_Q(64);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__by = VL_RAND_RESET_I(8);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__blk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__nblk = VL_RAND_RESET_I(32);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__pos = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__11__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__12__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__12__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__13__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__13__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__46__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__47__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__47__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__48__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__48__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__81__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__82__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__82__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__83__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__83__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__116__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__117__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__117__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__118__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__118__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__152__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__153__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__153__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__154__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__154__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__187__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__188__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__188__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__189__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__189__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__223__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__224__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__224__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__225__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__225__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__258__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__259__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__259__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__260__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__260__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__426__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__426__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__427__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__427__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__672__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__672__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__672__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__706__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__706__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__707__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__707__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__739__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__739__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__740__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__740__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__774__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__774__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__774__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__808__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__808__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__809__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__809__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__841__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__841__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__842__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__842__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__876__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__876__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__876__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__910__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__910__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__911__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__911__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__943__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__943__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__944__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__944__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__977__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__977__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__978__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__978__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__1010__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__1010__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1011__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1011__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__1078__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1079__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1079__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1080__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1080__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__1113__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1114__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1114__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1115__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1115__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__1148__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1149__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1149__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1150__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1150__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__1183__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1184__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1184__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1185__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1185__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__1219__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1220__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1220__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1221__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1221__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__1254__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1255__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1255__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1256__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1256__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__1290__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1291__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1291__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1292__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1292__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__1325__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1326__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1326__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1327__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1327__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1493__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1493__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1494__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1494__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1739__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1739__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1739__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1773__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1773__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1774__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1774__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1806__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1806__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1807__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1807__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1841__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1841__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1841__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1875__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1875__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1876__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1876__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1908__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1908__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1909__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1909__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1943__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1943__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__1943__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1977__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__1977__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1978__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__1978__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__2010__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__2010__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2011__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2011__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__2044__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__2044__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2045__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2045__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__2077__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__2077__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2078__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2078__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__2136__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__2136__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__2136__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__2136__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__2137__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__2137__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__2137__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__2137__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__2140__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__2140__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__2140__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__2140__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__2141__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__2141__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__2141__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__2141__r = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__2155__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2156__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2156__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2157__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2157__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__2190__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2191__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2191__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2192__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2192__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__2225__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2226__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2226__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2227__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2227__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__2260__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2261__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2261__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2262__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2262__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__2296__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2297__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2297__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2298__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2298__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__2331__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2332__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2332__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2333__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2333__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__2367__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2368__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2368__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2369__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2369__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__2402__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2403__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2403__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2404__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2404__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2570__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2570__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2571__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2571__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__2816__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__2816__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__2816__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2850__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2850__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2851__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2851__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2883__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2883__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2884__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2884__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__2918__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__2918__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__2918__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2952__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2952__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2953__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2953__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2985__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__2985__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2986__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__2986__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__3020__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__3020__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__3020__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__3054__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__3054__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3055__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3055__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__3087__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__3087__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3088__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3088__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__3121__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__3121__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3122__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3122__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__3154__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__3154__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3155__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3155__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__3222__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3223__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3223__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3224__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3224__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__3257__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3258__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3258__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3259__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3259__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__3292__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3293__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3293__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3294__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3294__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__3327__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3328__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3328__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3329__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3329__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__3363__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3364__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3364__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3365__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3365__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__3398__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3399__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3399__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3400__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3400__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__3434__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3435__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3435__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3436__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3436__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__3469__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3470__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3470__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3471__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3471__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3637__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3637__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3638__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3638__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__3883__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__3883__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__3883__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3917__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3917__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3918__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3918__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3950__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__3950__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3951__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__3951__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__3985__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__3985__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__3985__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4019__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4019__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4020__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4020__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4052__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4052__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4053__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4053__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__4087__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__4087__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__4087__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4121__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4121__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4122__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4122__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4154__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4154__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4155__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4155__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4188__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4188__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4189__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4189__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4221__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__4221__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4222__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4222__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__4280__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__4280__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__4280__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__4280__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__4281__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__4281__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__4281__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__4281__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__4284__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__4284__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__4284__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__4284__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__4285__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__4285__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__4285__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__4285__r = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__4299__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4300__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4300__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4301__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4301__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__4334__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4335__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4335__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4336__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4336__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__4369__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4370__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4370__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4371__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4371__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__4404__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4405__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4405__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4406__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4406__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__4440__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4441__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4441__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4442__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4442__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__4475__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4476__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4476__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4477__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4477__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__4511__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4512__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4512__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4513__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4513__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__4546__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4547__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4547__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4548__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4548__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4714__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4714__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4715__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4715__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__4960__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__4960__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__4960__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4994__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__4994__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4995__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__4995__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5027__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5027__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5028__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5028__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__5062__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__5062__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__5062__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5096__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5096__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5097__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5097__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5129__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5129__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5130__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5130__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__5164__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__5164__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__5164__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5198__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5198__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5199__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5199__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5231__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5231__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5232__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5232__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5265__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5265__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5266__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5266__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5298__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__5298__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5299__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5299__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__5366__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5367__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5367__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5368__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5368__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__5401__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5402__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5402__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5403__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5403__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__5436__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5437__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5437__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5438__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5438__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__5471__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5472__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5472__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5473__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5473__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__5507__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5508__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5508__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5509__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5509__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__5542__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5543__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5543__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5544__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5544__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__5578__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5579__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5579__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5580__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5580__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__5613__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5614__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5614__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5615__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5615__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5781__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__5781__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5782__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__5782__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6027__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6027__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6027__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6061__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6061__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6062__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6062__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6094__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6094__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6095__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6095__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6129__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6129__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6129__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6163__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6163__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6164__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6164__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6196__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6196__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6197__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6197__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6231__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6231__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__6231__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6265__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6265__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6266__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6266__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6298__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6298__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6299__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6299__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6332__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6332__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6333__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6333__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6365__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__6365__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6366__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6366__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__6424__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__6424__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__6424__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__6424__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__6425__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__6425__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__6425__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__6425__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__6428__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__6428__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__6428__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__6428__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__6429__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__6429__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__6429__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__6429__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__6434__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__6434__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__6434__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__6434__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__6435__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__6435__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__6435__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__6435__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__6438__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__6438__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__6438__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__6438__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__6439__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__6439__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__6439__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__6439__r = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__6453__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6454__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6454__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6455__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6455__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__6488__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6489__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6489__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6490__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6490__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__6523__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6524__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6524__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6525__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6525__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__6558__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6559__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6559__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6560__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6560__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__6594__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6595__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6595__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6596__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6596__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__6629__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6630__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6630__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6631__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6631__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__6665__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6666__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6666__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6667__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6667__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__6700__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6701__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6701__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6702__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6702__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6868__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__6868__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6869__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__6869__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7114__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7114__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7114__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7148__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7148__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7149__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7149__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7181__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7181__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7182__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7182__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7216__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7216__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7216__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7250__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7250__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7251__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7251__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7283__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7283__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7284__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7284__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7318__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7318__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__7318__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7352__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7352__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7353__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7353__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7385__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7385__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7386__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7386__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7419__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7419__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7420__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7420__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7452__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__7452__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7453__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7453__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__7520__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7521__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7521__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7522__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7522__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__7555__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7556__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7556__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7557__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7557__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__7590__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7591__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7591__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7592__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7592__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__7625__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7626__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7626__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7627__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7627__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__7661__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7662__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7662__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7663__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7663__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__7696__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7697__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7697__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7698__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7698__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__7732__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7733__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7733__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7734__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7734__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__7767__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7768__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7768__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7769__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7769__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7935__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__7935__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7936__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__7936__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8181__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8181__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8181__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8215__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8215__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8216__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8216__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8248__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8248__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8249__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8249__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8283__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8283__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8283__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8317__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8317__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8318__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8318__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8350__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8350__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8351__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8351__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8385__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8385__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__8385__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8419__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8419__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8420__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8420__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8452__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8452__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8453__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8453__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8486__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8486__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8487__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8487__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8519__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__8519__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8520__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8520__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__8578__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__8578__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__8578__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__8578__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__8579__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__8579__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__8579__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__8579__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__8582__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__8582__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__8582__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__8582__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__8583__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__8583__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__8583__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__8583__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__8588__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__8588__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__8588__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__8588__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__8589__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__8589__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__8589__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__8589__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__8592__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__8592__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__8592__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__8592__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__8593__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__8593__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__8593__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__8593__r = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__8607__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8608__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8608__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8609__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8609__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__8642__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8643__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8643__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8644__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8644__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__8677__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8678__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8678__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8679__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8679__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__8712__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8713__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8713__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8714__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8714__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__8748__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8749__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8749__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8750__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8750__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__8783__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8784__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8784__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8785__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8785__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__8819__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8820__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8820__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8821__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8821__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__8854__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8855__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__8855__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8856__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__8856__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9022__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9022__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9023__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9023__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9268__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9268__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9268__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9302__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9302__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9303__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9303__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9335__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9335__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9336__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9336__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9370__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9370__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9370__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9404__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9404__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9405__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9405__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9437__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9437__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9438__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9438__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9472__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9472__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__9472__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9506__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9506__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9507__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9507__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9539__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9539__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9540__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9540__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9573__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9573__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9574__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9574__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9606__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__9606__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9607__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9607__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__9674__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9675__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9675__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9676__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9676__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__9709__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9710__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9710__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9711__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9711__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__9744__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9745__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9745__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9746__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9746__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__9779__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9780__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9780__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9781__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9781__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__9815__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9816__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9816__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9817__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9817__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__9850__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9851__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9851__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9852__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9852__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__9886__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9887__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9887__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9888__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9888__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__9921__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9922__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__9922__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9923__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__9923__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10089__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10089__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10090__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10090__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10335__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10335__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10335__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10369__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10369__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10370__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10370__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10402__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10402__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10403__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10403__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10437__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10437__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10437__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10471__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10471__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10472__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10472__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10504__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10504__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10505__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10505__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10539__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10539__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__10539__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10573__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10573__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10574__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10574__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10606__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10606__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10607__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10607__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10640__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10640__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10641__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10641__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10673__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__10673__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10674__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10674__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__10732__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__10732__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__10732__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__10732__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__10733__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__10733__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__10733__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__10733__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__10736__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__10736__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__10736__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__10736__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__10737__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__10737__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__10737__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__10737__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__10742__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__10742__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__10742__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__10742__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__10743__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__10743__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__10743__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__10743__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__10746__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__10746__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__10746__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__10746__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__10747__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__10747__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__10747__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__10747__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__10752__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__10752__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__10752__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__10752__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__10753__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__10753__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__10753__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__10753__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__10756__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__10756__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__10756__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__10756__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__10757__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__10757__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__10757__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__10757__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__10762__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__10762__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__10762__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__10762__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__10763__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__10763__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__10763__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__10763__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__10766__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__10766__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__10766__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__10766__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__10767__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__10767__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__10767__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__10767__r = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__10781__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10782__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10782__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10783__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10783__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__10816__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10817__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10817__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10818__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10818__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__10851__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10852__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10852__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10853__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10853__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__10886__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10887__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10887__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10888__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10888__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__10922__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10923__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10923__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10924__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10924__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__10957__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10958__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10958__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10959__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10959__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__10993__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10994__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__10994__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10995__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__10995__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__known__11028__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11029__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11029__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11030__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11030__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11196__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11196__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11197__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11197__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11442__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11442__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11442__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11476__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11476__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11477__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11477__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11509__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11509__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11510__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11510__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11544__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11544__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11544__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11578__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11578__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11579__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11579__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11611__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11611__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11612__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11612__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11646__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11646__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hmac__11646__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11680__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11680__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11681__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11681__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11713__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11713__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11714__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11714__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11747__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11747__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11748__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11748__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11780__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__send__11780__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11781__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11781__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__11848__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11849__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11849__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11850__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11850__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__11883__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11884__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11884__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11885__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11885__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__11918__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11919__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11919__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11920__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11920__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__11953__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11954__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11954__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11955__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11955__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__11989__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11990__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__11990__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11991__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__11991__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__12024__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12025__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12025__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12026__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12026__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__12060__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12061__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12061__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12062__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12062__is224 = VL_RAND_RESET_I(1);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__known__12095__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12096__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12096__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12097__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12097__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12263__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12263__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12264__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12264__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12509__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12509__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12509__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12543__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12543__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12544__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12544__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12576__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12576__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12577__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12577__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12611__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12611__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12611__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12645__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12645__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12646__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12646__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12678__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12678__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12679__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12679__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12713__klen = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12713__dlen = VL_RAND_RESET_I(32);
    VL_RAND_RESET_W(256, vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hmac__12713__want);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12747__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12747__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12748__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12748__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12780__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12780__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12781__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12781__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12814__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12814__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12815__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12815__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12847__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__send__12847__m224 = VL_RAND_RESET_I(1);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12848__len = VL_RAND_RESET_I(32);
    vlSelf->__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__ref_model__DOT__hash__12848__is224 = VL_RAND_RESET_I(1);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__12906__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__12906__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__12906__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__12906__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__12907__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__12907__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__12907__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__12907__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__12910__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__12910__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__12910__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_s__12910__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__12911__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__12911__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__12911__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__u_round__DOT__csa_c__12911__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__12916__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__12916__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__12916__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__12916__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__12917__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__12917__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__12917__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__12917__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__12920__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__12920__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__12920__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_s__12920__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__12921__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__12921__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__12921__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__u_round__DOT__csa_c__12921__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__12926__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__12926__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__12926__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__12926__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__12927__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__12927__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__12927__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__12927__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__12930__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__12930__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__12930__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_s__12930__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__12931__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__12931__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__12931__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__u_round__DOT__csa_c__12931__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__12936__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__12936__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__12936__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__12936__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__12937__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__12937__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__12937__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__12937__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__12940__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__12940__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__12940__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_s__12940__r = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__12941__Vfuncout = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__12941__p = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__12941__q = VL_RAND_RESET_I(32);
    vlSelf->__Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__u_round__DOT__csa_c__12941__r = VL_RAND_RESET_I(32);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = VL_RAND_RESET_Q(55);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = VL_RAND_RESET_I(2);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = VL_RAND_RESET_I(5);
    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm = VL_RAND_RESET_I(2);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr_h430a4e2f__0 = VL_RAND_RESET_I(1);
    vlSelf->__VactDidInit = 0;
}
