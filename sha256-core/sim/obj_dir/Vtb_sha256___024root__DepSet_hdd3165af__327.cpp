// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_sha256.h for the primary calling header

#include "Vtb_sha256__pch.h"
#include "Vtb_sha256___024root.h"

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__17(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__17\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[9U] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[9U] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[9U] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha;
}

extern const VlWide<8>/*255:0*/ Vtb_sha256__ConstPool__CONST_h9e67c271_0;
extern const VlWide<8>/*255:0*/ Vtb_sha256__ConstPool__CONST_hd3db6dcd_0;
extern const VlWide<8>/*255:0*/ Vtb_sha256__ConstPool__CONST_ha51a22ca_0;

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__41(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__41\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__18(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__18\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[2U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[2U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[2U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__42(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__42\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = 0x1847f3cU;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = 0x9e6afcb1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__kw;
        if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
        }
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__19(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__19\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[3U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[3U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[3U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__43(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__43\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = 0x1847f3cU;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = 0x9e6afcb1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__kw;
        if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
        }
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__20(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__20\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[6U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[6U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[6U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__44(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__44\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = 0x1847f3cU;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__base = 0xd630d438U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = 0x9e6afcb1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__base = 0x90bb1e3cU;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__kw;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__base 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__kw;
        if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
        }
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__21(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__21\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[7U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[7U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[7U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__45(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__45\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = 0x1847f3cU;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__base = 0xd630d438U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base = 0x9e6afcb1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__base = 0x90bb1e3cU;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__base 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__g_early__DOT__kw;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__base 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__g_early__DOT__kw;
        if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
        }
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__22(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__22\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[0xaU] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[0xaU] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[0xaU] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__46(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__46\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__23(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__23\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[0xbU] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[0xbU] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[0xbU] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__47(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__47\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__24(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__24\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3fU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__25(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__25\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__26(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__26\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3fU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__27(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__27\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__28(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__28\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3eU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(2U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__29(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__29\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__30(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__30\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3eU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(2U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__31(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__31\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__32(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__32\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3cU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(4U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__33(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__33\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__34(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__34\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3cU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(4U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__35(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__35\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

extern const VlUnpacked<IData/*31:0*/, 64> Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0;

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__36(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__36\n"); );
    // Init
    CData/*5:0*/ __Vtableidx3;
    __Vtableidx3 = 0;
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3fU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
    __Vtableidx3 = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx3];
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__37(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__37\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__38(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__38\n"); );
    // Init
    CData/*5:0*/ __Vtableidx4;
    __Vtableidx4 = 0;
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3fU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
    __Vtableidx4 = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx4];
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__39(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__39\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__40(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__40\n"); );
    // Init
    CData/*5:0*/ __Vtableidx9;
    __Vtableidx9 = 0;
    CData/*5:0*/ __Vtableidx10;
    __Vtableidx10 = 0;
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3eU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(2U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
    __Vtableidx9 = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx9];
    __Vtableidx10 = (1U | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx10];
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__41(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__41\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__42(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__42\n"); );
    // Init
    CData/*5:0*/ __Vtableidx11;
    __Vtableidx11 = 0;
    CData/*5:0*/ __Vtableidx12;
    __Vtableidx12 = 0;
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3eU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(2U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
    __Vtableidx11 = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx11];
    __Vtableidx12 = (1U | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx12];
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__43(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__43\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__44(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__44\n"); );
    // Init
    CData/*5:0*/ __Vtableidx21;
    __Vtableidx21 = 0;
    CData/*5:0*/ __Vtableidx22;
    __Vtableidx22 = 0;
    CData/*5:0*/ __Vtableidx23;
    __Vtableidx23 = 0;
    CData/*5:0*/ __Vtableidx24;
    __Vtableidx24 = 0;
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3cU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(4U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
    __Vtableidx21 = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx21];
    __Vtableidx22 = (1U | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx22];
    __Vtableidx23 = (2U | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx23];
    __Vtableidx24 = (3U | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx24];
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__45(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__45\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__46(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__46\n"); );
    // Init
    CData/*5:0*/ __Vtableidx25;
    __Vtableidx25 = 0;
    CData/*5:0*/ __Vtableidx26;
    __Vtableidx26 = 0;
    CData/*5:0*/ __Vtableidx27;
    __Vtableidx27 = 0;
    CData/*5:0*/ __Vtableidx28;
    __Vtableidx28 = 0;
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready 
        = ((0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
           | (((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__last_q)) 
               & (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) 
              | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
            >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next 
        = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) 
            | (0x3cU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t)))
            ? 0U : (0x3fU & ((IData)(4U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t))));
    __Vtableidx25 = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__0__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx25];
    __Vtableidx26 = (1U | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__1__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx26];
    __Vtableidx27 = (2U | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__2__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx27];
    __Vtableidx28 = (3U | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__t_next));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__g_round__BRA__3__KET____DOT__k 
        = Vtb_sha256__ConstPool__TABLE_hfa1e13c0_0[__Vtableidx28];
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__47(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__47\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__length 
        = ((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
            << 9U) | (QData)((IData)(((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__tail) 
                                      << 3U))));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & ((0U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                          | (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid)));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take 
        = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
           & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready));
}

void Vtb_sha256___024root___nba_sequent__TOP__0(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__1(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__2(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__3(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__4(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__5(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__6(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__7(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__8(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__9(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__10(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__11(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__12(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__13(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__14(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__15(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__16(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__17(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__18(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__19(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__20(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__21(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__22(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__23(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__24(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__25(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__26(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__27(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__28(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__29(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__30(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__31(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__32(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__33(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__34(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__35(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__0(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__1(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__2(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__3(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__4(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__5(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__6(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__7(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__8(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__9(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__10(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__11(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__12(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__36(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__13(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__37(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__14(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__38(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__15(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__39(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_comb__TOP__16(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___nba_sequent__TOP__40(Vtb_sha256___024root* vlSelf);

void Vtb_sha256___024root___eval_nba(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___eval_nba\n"); );
    // Body
    if ((4ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__0(vlSelf);
    }
    if ((0x20ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__1(vlSelf);
    }
    if ((0x4000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__2(vlSelf);
    }
    if ((0x20000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__3(vlSelf);
    }
    if ((0x4000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__4(vlSelf);
    }
    if ((0x20000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__5(vlSelf);
    }
    if ((0x100ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__6(vlSelf);
    }
    if ((0x800ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__7(vlSelf);
    }
    if ((0x100000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__8(vlSelf);
    }
    if ((0x800000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__9(vlSelf);
    }
    if ((0x100000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__10(vlSelf);
    }
    if ((0x800000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__11(vlSelf);
    }
    if ((1ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__12(vlSelf);
    }
    if ((8ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__13(vlSelf);
    }
    if ((0x1000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__14(vlSelf);
    }
    if ((0x8000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__15(vlSelf);
    }
    if ((0x1000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__16(vlSelf);
    }
    if ((0x8000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__17(vlSelf);
    }
    if ((0x40ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__18(vlSelf);
    }
    if ((0x200ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__19(vlSelf);
    }
    if ((0x40000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__20(vlSelf);
    }
    if ((0x200000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__21(vlSelf);
    }
    if ((0x40000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__22(vlSelf);
    }
    if ((0x200000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__23(vlSelf);
    }
    if ((2ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__24(vlSelf);
    }
    if ((0x10ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__25(vlSelf);
    }
    if ((0x2000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__26(vlSelf);
    }
    if ((0x10000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__27(vlSelf);
    }
    if ((0x2000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__28(vlSelf);
    }
    if ((0x10000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__29(vlSelf);
    }
    if ((0x80ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__30(vlSelf);
    }
    if ((0x400ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__31(vlSelf);
    }
    if ((0x80000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__32(vlSelf);
    }
    if ((0x400000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__33(vlSelf);
    }
    if ((0x80000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__34(vlSelf);
    }
    if ((0x400000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__35(vlSelf);
    }
    if ((0x1000000002ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__0(vlSelf);
    }
    if ((0x1000000010ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__1(vlSelf);
    }
    if ((0x1000002000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__2(vlSelf);
    }
    if ((0x1000010000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__3(vlSelf);
    }
    if ((0x1002000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__4(vlSelf);
    }
    if ((0x1010000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__5(vlSelf);
    }
    if ((0x1000000080ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__6(vlSelf);
    }
    if ((0x1000000400ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__7(vlSelf);
    }
    if ((0x1000080000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__8(vlSelf);
    }
    if ((0x1000400000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__9(vlSelf);
    }
    if ((0x1080000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__10(vlSelf);
    }
    if ((0x1400000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__11(vlSelf);
    }
    if ((0x1000000003ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__12(vlSelf);
    }
    if ((4ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__36(vlSelf);
    }
    if ((0x1000000018ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__13(vlSelf);
    }
    if ((0x20ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__37(vlSelf);
    }
    if ((0x1000003000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__14(vlSelf);
    }
    if ((0x4000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__38(vlSelf);
    }
    if ((0x1000018000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__15(vlSelf);
    }
    if ((0x20000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__39(vlSelf);
    }
    if ((0x1003000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__16(vlSelf);
    }
    if ((0x4000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__40(vlSelf);
    }
    if ((0x1018000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__17(vlSelf);
    }
    if ((0x20000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__41(vlSelf);
    }
    if ((0x10000000c0ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__18(vlSelf);
    }
    if ((0x100ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__42(vlSelf);
    }
    if ((0x1000000600ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__19(vlSelf);
    }
    if ((0x800ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__43(vlSelf);
    }
    if ((0x10000c0000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__20(vlSelf);
    }
    if ((0x100000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__44(vlSelf);
    }
    if ((0x1000600000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__21(vlSelf);
    }
    if ((0x800000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__45(vlSelf);
    }
    if ((0x10c0000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__22(vlSelf);
    }
    if ((0x100000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__46(vlSelf);
    }
    if ((0x1600000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__23(vlSelf);
    }
    if ((0x800000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_sequent__TOP__47(vlSelf);
    }
    if ((6ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__24(vlSelf);
    }
    if ((0x1000000006ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__25(vlSelf);
    }
    if ((0x30ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__26(vlSelf);
    }
    if ((0x1000000030ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__27(vlSelf);
    }
    if ((0x6000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__28(vlSelf);
    }
    if ((0x1000006000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__29(vlSelf);
    }
    if ((0x30000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__30(vlSelf);
    }
    if ((0x1000030000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__31(vlSelf);
    }
    if ((0x6000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__32(vlSelf);
    }
    if ((0x1006000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__33(vlSelf);
    }
    if ((0x30000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__34(vlSelf);
    }
    if ((0x1030000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__35(vlSelf);
    }
    if ((0x180ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__36(vlSelf);
    }
    if ((0x1000000180ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__37(vlSelf);
    }
    if ((0xc00ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__38(vlSelf);
    }
    if ((0x1000000c00ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__39(vlSelf);
    }
    if ((0x180000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__40(vlSelf);
    }
    if ((0x1000180000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__41(vlSelf);
    }
    if ((0xc00000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__42(vlSelf);
    }
    if ((0x1000c00000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__43(vlSelf);
    }
    if ((0x180000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__44(vlSelf);
    }
    if ((0x1180000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__45(vlSelf);
    }
    if ((0xc00000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__46(vlSelf);
    }
    if ((0x1c00000000ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_sha256___024root___nba_comb__TOP__47(vlSelf);
    }
}

void Vtb_sha256___024root___timing_resume(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___timing_resume\n"); );
    // Body
    if ((0x2000000000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_ha2bd8841__0.resume("@([changed] (tb_sha256.__Vcellout__g_u[2].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[0].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[0].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[0].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[0].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[0].g_c[1].g_on.env__done & tb_sha256.__Vcellout__g_u[0].g_p[0].g_c[0].g_on.env__done))))))))))))");
    }
    if ((2ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_h8c44074b__0.resume("@(negedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.clk)");
    }
    if ((0x10ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_hf60b7e76__0.resume("@(negedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.clk)");
    }
    if ((0x80ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_h13d420fd__0.resume("@(negedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.clk)");
    }
    if ((0x400ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_hdeff8de6__0.resume("@(negedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.clk)");
    }
    if ((0x2000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_hd00072b6__0.resume("@(negedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.clk)");
    }
    if ((0x10000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_hafb62c43__0.resume("@(negedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.clk)");
    }
    if ((0x80000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_h18be252a__0.resume("@(negedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.clk)");
    }
    if ((0x400000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_he14baffe__0.resume("@(negedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.clk)");
    }
    if ((0x2000000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_hfd72e4e8__0.resume("@(negedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.clk)");
    }
    if ((0x10000000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_h6e9fef0a__0.resume("@(negedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.clk)");
    }
    if ((0x80000000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_h69dd4b1f__0.resume("@(negedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.clk)");
    }
    if ((0x400000000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_h087e63dd__0.resume("@(negedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.clk)");
    }
    if ((0x1000000000ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VdlySched.resume();
    }
}

void Vtb_sha256___024root___timing_commit(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___timing_commit\n"); );
    // Body
    if ((! (0x2000000000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_ha2bd8841__0.commit("@([changed] (tb_sha256.__Vcellout__g_u[2].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[0].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[2].g_p[0].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[0].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[1].g_p[0].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[1].g_c[1].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[1].g_c[0].g_on.env__done & (tb_sha256.__Vcellout__g_u[0].g_p[0].g_c[1].g_on.env__done & tb_sha256.__Vcellout__g_u[0].g_p[0].g_c[0].g_on.env__done))))))))))))");
    }
    if ((! (2ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_h8c44074b__0.commit("@(negedge tb_sha256.g_u[0].g_p[0].g_c[0].g_on.env.clk)");
    }
    if ((! (0x10ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_hf60b7e76__0.commit("@(negedge tb_sha256.g_u[0].g_p[0].g_c[1].g_on.env.clk)");
    }
    if ((! (0x80ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_h13d420fd__0.commit("@(negedge tb_sha256.g_u[0].g_p[1].g_c[0].g_on.env.clk)");
    }
    if ((! (0x400ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_hdeff8de6__0.commit("@(negedge tb_sha256.g_u[0].g_p[1].g_c[1].g_on.env.clk)");
    }
    if ((! (0x2000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_hd00072b6__0.commit("@(negedge tb_sha256.g_u[1].g_p[0].g_c[0].g_on.env.clk)");
    }
    if ((! (0x10000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_hafb62c43__0.commit("@(negedge tb_sha256.g_u[1].g_p[0].g_c[1].g_on.env.clk)");
    }
    if ((! (0x80000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_h18be252a__0.commit("@(negedge tb_sha256.g_u[1].g_p[1].g_c[0].g_on.env.clk)");
    }
    if ((! (0x400000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_he14baffe__0.commit("@(negedge tb_sha256.g_u[1].g_p[1].g_c[1].g_on.env.clk)");
    }
    if ((! (0x2000000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_hfd72e4e8__0.commit("@(negedge tb_sha256.g_u[2].g_p[0].g_c[0].g_on.env.clk)");
    }
    if ((! (0x10000000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_h6e9fef0a__0.commit("@(negedge tb_sha256.g_u[2].g_p[0].g_c[1].g_on.env.clk)");
    }
    if ((! (0x80000000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_h69dd4b1f__0.commit("@(negedge tb_sha256.g_u[2].g_p[1].g_c[0].g_on.env.clk)");
    }
    if ((! (0x400000000ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_h087e63dd__0.commit("@(negedge tb_sha256.g_u[2].g_p[1].g_c[1].g_on.env.clk)");
    }
}

void Vtb_sha256___024root___eval_triggers__act(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___eval_act(Vtb_sha256___024root* vlSelf);

bool Vtb_sha256___024root___eval_phase__act(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___eval_phase__act\n"); );
    // Init
    VlTriggerVec<38> __VpreTriggered;
    CData/*0:0*/ __VactExecute;
    // Body
    Vtb_sha256___024root___eval_triggers__act(vlSelf);
    Vtb_sha256___024root___timing_commit(vlSelf);
    __VactExecute = vlSelf->__VactTriggered.any();
    if (__VactExecute) {
        __VpreTriggered.andNot(vlSelf->__VactTriggered, vlSelf->__VnbaTriggered);
        vlSelf->__VnbaTriggered.thisOr(vlSelf->__VactTriggered);
        Vtb_sha256___024root___timing_resume(vlSelf);
        Vtb_sha256___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

bool Vtb_sha256___024root___eval_phase__nba(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___eval_phase__nba\n"); );
    // Init
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = vlSelf->__VnbaTriggered.any();
    if (__VnbaExecute) {
        Vtb_sha256___024root___eval_nba(vlSelf);
        vlSelf->__VnbaTriggered.clear();
    }
    return (__VnbaExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_sha256___024root___dump_triggers__nba(Vtb_sha256___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_sha256___024root___dump_triggers__act(Vtb_sha256___024root* vlSelf);
#endif  // VL_DEBUG

void Vtb_sha256___024root___eval(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___eval\n"); );
    // Init
    IData/*31:0*/ __VnbaIterCount;
    CData/*0:0*/ __VnbaContinue;
    // Body
    __VnbaIterCount = 0U;
    __VnbaContinue = 1U;
    while (__VnbaContinue) {
        if (VL_UNLIKELY((0x64U < __VnbaIterCount))) {
#ifdef VL_DEBUG
            Vtb_sha256___024root___dump_triggers__nba(vlSelf);
#endif
            VL_FATAL_MT("tb/tb_sha256.v", 3, "", "NBA region did not converge.");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        __VnbaContinue = 0U;
        vlSelf->__VactIterCount = 0U;
        vlSelf->__VactContinue = 1U;
        while (vlSelf->__VactContinue) {
            if (VL_UNLIKELY((0x64U < vlSelf->__VactIterCount))) {
#ifdef VL_DEBUG
                Vtb_sha256___024root___dump_triggers__act(vlSelf);
#endif
                VL_FATAL_MT("tb/tb_sha256.v", 3, "", "Active region did not converge.");
            }
            vlSelf->__VactIterCount = ((IData)(1U) 
                                       + vlSelf->__VactIterCount);
            vlSelf->__VactContinue = 0U;
            if (Vtb_sha256___024root___eval_phase__act(vlSelf)) {
                vlSelf->__VactContinue = 1U;
            }
        }
        if (Vtb_sha256___024root___eval_phase__nba(vlSelf)) {
            __VnbaContinue = 1U;
        }
    }
}

#ifdef VL_DEBUG
void Vtb_sha256___024root___eval_debug_assertions(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___eval_debug_assertions\n"); );
}
#endif  // VL_DEBUG
