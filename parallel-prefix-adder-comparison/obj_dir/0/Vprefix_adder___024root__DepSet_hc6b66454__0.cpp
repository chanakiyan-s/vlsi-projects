// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vprefix_adder.h for the primary calling header

#include "Vprefix_adder__pch.h"
#include "Vprefix_adder___024root.h"

VL_INLINE_OPT void Vprefix_adder___024root___ico_sequent__TOP__0(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___ico_sequent__TOP__0\n"); );
    // Init
    QData/*63:0*/ prefix_adder__DOT__b0;
    prefix_adder__DOT__b0 = 0;
    QData/*63:0*/ prefix_adder__DOT__p;
    prefix_adder__DOT__p = 0;
    CData/*0:0*/ prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r;
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r = 0;
    QData/*63:0*/ prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__c0;
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__c0 = 0;
    QData/*63:0*/ __Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg;
    __Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg = 0;
    QData/*63:0*/ __Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp;
    __Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp = 0;
    // Body
    vlSelf->out_valid = vlSelf->in_valid;
    prefix_adder__DOT__b0 = (vlSelf->b ^ (- (QData)((IData)(vlSelf->sub))));
    prefix_adder__DOT__p = (vlSelf->a ^ prefix_adder__DOT__b0);
    vlSelf->zero = (prefix_adder__DOT__p == (VL_SHIFTL_QQI(64,64,32, 
                                                           (vlSelf->a 
                                                            | prefix_adder__DOT__b0), 1U) 
                                             | (QData)((IData)(vlSelf->cin))));
    __Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
        = prefix_adder__DOT__p;
    __Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
        = ((vlSelf->a & prefix_adder__DOT__b0) | (QData)((IData)(
                                                                 ((IData)(prefix_adder__DOT__p) 
                                                                  & (IData)(vlSelf->cin)))));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & (IData)(__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffffffeULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | (IData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 1U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 1U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffffffdULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 1U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 2U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 2U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffffffbULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 2U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 3U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 3U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffffff7ULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 3U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 4U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 4U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffffffefULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 4U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 5U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 5U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffffffdfULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 5U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 6U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 6U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffffffbfULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 6U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 7U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 7U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffffff7fULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 7U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 8U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 8U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffffeffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 8U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 9U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                              >> 9U)) 
                                     & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffffdffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 9U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0xaU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                >> 0xaU)) 
                                       & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffffbffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0xaU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0xbU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                >> 0xbU)) 
                                       & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffff7ffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0xbU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0xcU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                >> 0xcU)) 
                                       & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffffefffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0xcU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0xdU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                >> 0xdU)) 
                                       & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffffdfffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0xdU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0xeU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                >> 0xeU)) 
                                       & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffffbfffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0xeU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0xfU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                >> 0xfU)) 
                                       & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffff7fffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0xfU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x10U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x10U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffeffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x10U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x11U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x11U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffdffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x11U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x12U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x12U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffffbffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x12U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x13U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x13U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffff7ffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x13U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x14U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x14U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffefffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x14U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x15U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x15U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffdfffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x15U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x16U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x16U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffffbfffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x16U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x17U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x17U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffff7fffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x17U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x18U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x18U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffeffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x18U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x19U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x19U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffdffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x19U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x1aU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x1aU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffffbffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x1aU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x1bU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x1bU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffff7ffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x1bU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x1cU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x1cU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffefffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x1cU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x1dU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x1dU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffdfffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x1dU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x1eU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x1eU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffffbfffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x1eU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x1fU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x1fU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffff7fffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x1fU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x20U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x20U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffeffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x20U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x21U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x21U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffdffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x21U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x22U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x22U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffffbffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x22U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x23U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x23U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffff7ffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x23U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x24U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x24U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffefffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x24U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x25U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x25U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffdfffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x25U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x26U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x26U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffffbfffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x26U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x27U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x27U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffff7fffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x27U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x28U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x28U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffeffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x28U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x29U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x29U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffdffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x29U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x2aU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x2aU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffffbffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x2aU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x2bU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x2bU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffff7ffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x2bU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x2cU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x2cU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffefffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x2cU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x2dU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x2dU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffdfffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x2dU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x2eU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x2eU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffffbfffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x2eU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x2fU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x2fU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffff7fffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x2fU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x30U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x30U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffeffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x30U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x31U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x31U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffdffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x31U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x32U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x32U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfffbffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x32U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x33U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x33U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfff7ffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x33U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x34U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x34U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffefffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x34U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x35U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x35U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffdfffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x35U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x36U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x36U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xffbfffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x36U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x37U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x37U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xff7fffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x37U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x38U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x38U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfeffffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x38U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x39U)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x39U)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfdffffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x39U));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x3aU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x3aU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xfbffffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x3aU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x3bU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x3bU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xf7ffffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x3bU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x3cU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x3cU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xefffffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x3cU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x3dU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x3dU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xdfffffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x3dU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x3eU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x3eU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0xbfffffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x3eU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r 
        = (1U & ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fg 
                          >> 0x3fU)) | ((IData)((__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__fp 
                                                 >> 0x3fU)) 
                                        & (IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r))));
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout 
        = ((0x7fffffffffffffffULL & vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout) 
           | ((QData)((IData)(prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__Vstatic__r)) 
              << 0x3fU));
    prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__c0 
        = vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout;
    vlSelf->sum = (prefix_adder__DOT__p ^ ((prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__c0 
                                            << 1U) 
                                           | (QData)((IData)(vlSelf->cin))));
    vlSelf->cout = (1U & (IData)((prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__c0 
                                  >> 0x3fU)));
    vlSelf->ovf = (1U & ((IData)(vlSelf->cout) ^ (IData)(
                                                         (prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__c0 
                                                          >> 0x3eU))));
}

void Vprefix_adder___024root___eval_ico(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_ico\n"); );
    // Body
    if ((1ULL & vlSelf->__VicoTriggered.word(0U))) {
        Vprefix_adder___024root___ico_sequent__TOP__0(vlSelf);
    }
}

void Vprefix_adder___024root___eval_triggers__ico(Vprefix_adder___024root* vlSelf);

bool Vprefix_adder___024root___eval_phase__ico(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_phase__ico\n"); );
    // Init
    CData/*0:0*/ __VicoExecute;
    // Body
    Vprefix_adder___024root___eval_triggers__ico(vlSelf);
    __VicoExecute = vlSelf->__VicoTriggered.any();
    if (__VicoExecute) {
        Vprefix_adder___024root___eval_ico(vlSelf);
    }
    return (__VicoExecute);
}

void Vprefix_adder___024root___eval_act(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_act\n"); );
}

void Vprefix_adder___024root___eval_nba(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_nba\n"); );
}

void Vprefix_adder___024root___eval_triggers__act(Vprefix_adder___024root* vlSelf);

bool Vprefix_adder___024root___eval_phase__act(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_phase__act\n"); );
    // Init
    VlTriggerVec<0> __VpreTriggered;
    CData/*0:0*/ __VactExecute;
    // Body
    Vprefix_adder___024root___eval_triggers__act(vlSelf);
    __VactExecute = vlSelf->__VactTriggered.any();
    if (__VactExecute) {
        __VpreTriggered.andNot(vlSelf->__VactTriggered, vlSelf->__VnbaTriggered);
        vlSelf->__VnbaTriggered.thisOr(vlSelf->__VactTriggered);
        Vprefix_adder___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

bool Vprefix_adder___024root___eval_phase__nba(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_phase__nba\n"); );
    // Init
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = vlSelf->__VnbaTriggered.any();
    if (__VnbaExecute) {
        Vprefix_adder___024root___eval_nba(vlSelf);
        vlSelf->__VnbaTriggered.clear();
    }
    return (__VnbaExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__ico(Vprefix_adder___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__nba(Vprefix_adder___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__act(Vprefix_adder___024root* vlSelf);
#endif  // VL_DEBUG

void Vprefix_adder___024root___eval(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval\n"); );
    // Init
    IData/*31:0*/ __VicoIterCount;
    CData/*0:0*/ __VicoContinue;
    IData/*31:0*/ __VnbaIterCount;
    CData/*0:0*/ __VnbaContinue;
    // Body
    __VicoIterCount = 0U;
    vlSelf->__VicoFirstIteration = 1U;
    __VicoContinue = 1U;
    while (__VicoContinue) {
        if (VL_UNLIKELY((0x64U < __VicoIterCount))) {
#ifdef VL_DEBUG
            Vprefix_adder___024root___dump_triggers__ico(vlSelf);
#endif
            VL_FATAL_MT("rtl/prefix_adder.v", 9, "", "Input combinational region did not converge.");
        }
        __VicoIterCount = ((IData)(1U) + __VicoIterCount);
        __VicoContinue = 0U;
        if (Vprefix_adder___024root___eval_phase__ico(vlSelf)) {
            __VicoContinue = 1U;
        }
        vlSelf->__VicoFirstIteration = 0U;
    }
    __VnbaIterCount = 0U;
    __VnbaContinue = 1U;
    while (__VnbaContinue) {
        if (VL_UNLIKELY((0x64U < __VnbaIterCount))) {
#ifdef VL_DEBUG
            Vprefix_adder___024root___dump_triggers__nba(vlSelf);
#endif
            VL_FATAL_MT("rtl/prefix_adder.v", 9, "", "NBA region did not converge.");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        __VnbaContinue = 0U;
        vlSelf->__VactIterCount = 0U;
        vlSelf->__VactContinue = 1U;
        while (vlSelf->__VactContinue) {
            if (VL_UNLIKELY((0x64U < vlSelf->__VactIterCount))) {
#ifdef VL_DEBUG
                Vprefix_adder___024root___dump_triggers__act(vlSelf);
#endif
                VL_FATAL_MT("rtl/prefix_adder.v", 9, "", "Active region did not converge.");
            }
            vlSelf->__VactIterCount = ((IData)(1U) 
                                       + vlSelf->__VactIterCount);
            vlSelf->__VactContinue = 0U;
            if (Vprefix_adder___024root___eval_phase__act(vlSelf)) {
                vlSelf->__VactContinue = 1U;
            }
        }
        if (Vprefix_adder___024root___eval_phase__nba(vlSelf)) {
            __VnbaContinue = 1U;
        }
    }
}

#ifdef VL_DEBUG
void Vprefix_adder___024root___eval_debug_assertions(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_debug_assertions\n"); );
    // Body
    if (VL_UNLIKELY((vlSelf->clk & 0xfeU))) {
        Verilated::overWidthError("clk");}
    if (VL_UNLIKELY((vlSelf->rst_n & 0xfeU))) {
        Verilated::overWidthError("rst_n");}
    if (VL_UNLIKELY((vlSelf->in_valid & 0xfeU))) {
        Verilated::overWidthError("in_valid");}
    if (VL_UNLIKELY((vlSelf->cin & 0xfeU))) {
        Verilated::overWidthError("cin");}
    if (VL_UNLIKELY((vlSelf->sub & 0xfeU))) {
        Verilated::overWidthError("sub");}
}
#endif  // VL_DEBUG
