// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vprefix_adder.h for the primary calling header

#include "Vprefix_adder__pch.h"
#include "Vprefix_adder___024root.h"

VL_ATTR_COLD void Vprefix_adder___024root___eval_static(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_static\n"); );
}

VL_ATTR_COLD void Vprefix_adder___024root___eval_initial(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_initial\n"); );
}

VL_ATTR_COLD void Vprefix_adder___024root___eval_final(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_final\n"); );
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__stl(Vprefix_adder___024root* vlSelf);
#endif  // VL_DEBUG
VL_ATTR_COLD bool Vprefix_adder___024root___eval_phase__stl(Vprefix_adder___024root* vlSelf);

VL_ATTR_COLD void Vprefix_adder___024root___eval_settle(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_settle\n"); );
    // Init
    IData/*31:0*/ __VstlIterCount;
    CData/*0:0*/ __VstlContinue;
    // Body
    __VstlIterCount = 0U;
    vlSelf->__VstlFirstIteration = 1U;
    __VstlContinue = 1U;
    while (__VstlContinue) {
        if (VL_UNLIKELY((0x64U < __VstlIterCount))) {
#ifdef VL_DEBUG
            Vprefix_adder___024root___dump_triggers__stl(vlSelf);
#endif
            VL_FATAL_MT("rtl/prefix_adder.v", 9, "", "Settle region did not converge.");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
        __VstlContinue = 0U;
        if (Vprefix_adder___024root___eval_phase__stl(vlSelf)) {
            __VstlContinue = 1U;
        }
        vlSelf->__VstlFirstIteration = 0U;
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__stl(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VstlTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelf->__VstlTriggered.word(0U))) {
        VL_DBG_MSGF("         'stl' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

void Vprefix_adder___024root___ico_sequent__TOP__0(Vprefix_adder___024root* vlSelf);

VL_ATTR_COLD void Vprefix_adder___024root___eval_stl(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_stl\n"); );
    // Body
    if ((1ULL & vlSelf->__VstlTriggered.word(0U))) {
        Vprefix_adder___024root___ico_sequent__TOP__0(vlSelf);
    }
}

VL_ATTR_COLD void Vprefix_adder___024root___eval_triggers__stl(Vprefix_adder___024root* vlSelf);

VL_ATTR_COLD bool Vprefix_adder___024root___eval_phase__stl(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_phase__stl\n"); );
    // Init
    CData/*0:0*/ __VstlExecute;
    // Body
    Vprefix_adder___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = vlSelf->__VstlTriggered.any();
    if (__VstlExecute) {
        Vprefix_adder___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__ico(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___dump_triggers__ico\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VicoTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelf->__VicoTriggered.word(0U))) {
        VL_DBG_MSGF("         'ico' region trigger index 0 is active: Internal 'ico' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__act(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VactTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__nba(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___dump_triggers__nba\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VnbaTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vprefix_adder___024root___ctor_var_reset(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___ctor_var_reset\n"); );
    // Body
    vlSelf->clk = VL_RAND_RESET_I(1);
    vlSelf->rst_n = VL_RAND_RESET_I(1);
    vlSelf->in_valid = VL_RAND_RESET_I(1);
    vlSelf->a = VL_RAND_RESET_Q(64);
    vlSelf->b = VL_RAND_RESET_Q(64);
    vlSelf->cin = VL_RAND_RESET_I(1);
    vlSelf->sub = VL_RAND_RESET_I(1);
    vlSelf->out_valid = VL_RAND_RESET_I(1);
    vlSelf->sum = VL_RAND_RESET_Q(64);
    vlSelf->cout = VL_RAND_RESET_I(1);
    vlSelf->ovf = VL_RAND_RESET_I(1);
    vlSelf->zero = VL_RAND_RESET_I(1);
    vlSelf->prefix_adder__DOT__g_simple__DOT__u_net__DOT__n = VL_RAND_RESET_Q(64);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__0__KET____DOT__blk__BRA__0__KET____DOT__ripple__0__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__1__KET____DOT__blk__BRA__1__KET____DOT__ripple__1__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__1__KET____DOT__blk__BRA__1__KET____DOT__ripple__2__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__2__KET____DOT__blk__BRA__2__KET____DOT__ripple__3__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__2__KET____DOT__blk__BRA__2__KET____DOT__ripple__4__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__3__KET____DOT__blk__BRA__3__KET____DOT__ripple__5__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__3__KET____DOT__blk__BRA__3__KET____DOT__ripple__6__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__4__KET____DOT__blk__BRA__4__KET____DOT__ripple__7__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__4__KET____DOT__blk__BRA__4__KET____DOT__ripple__8__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__5__KET____DOT__blk__BRA__5__KET____DOT__ripple__9__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__5__KET____DOT__blk__BRA__5__KET____DOT__ripple__10__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__6__KET____DOT__blk__BRA__6__KET____DOT__ripple__11__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__6__KET____DOT__blk__BRA__6__KET____DOT__ripple__12__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__7__KET____DOT__blk__BRA__7__KET____DOT__ripple__13__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__7__KET____DOT__blk__BRA__7__KET____DOT__ripple__14__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__8__KET____DOT__blk__BRA__8__KET____DOT__ripple__15__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__8__KET____DOT__blk__BRA__8__KET____DOT__ripple__16__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__9__KET____DOT__blk__BRA__9__KET____DOT__ripple__17__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__9__KET____DOT__blk__BRA__9__KET____DOT__ripple__18__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__10__KET____DOT__blk__BRA__10__KET____DOT__ripple__19__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__10__KET____DOT__blk__BRA__10__KET____DOT__ripple__20__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__11__KET____DOT__blk__BRA__11__KET____DOT__ripple__21__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__11__KET____DOT__blk__BRA__11__KET____DOT__ripple__22__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__12__KET____DOT__blk__BRA__12__KET____DOT__ripple__23__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__12__KET____DOT__blk__BRA__12__KET____DOT__ripple__24__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__13__KET____DOT__blk__BRA__13__KET____DOT__ripple__25__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__13__KET____DOT__blk__BRA__13__KET____DOT__ripple__26__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__14__KET____DOT__blk__BRA__14__KET____DOT__ripple__27__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__14__KET____DOT__blk__BRA__14__KET____DOT__ripple__28__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__15__KET____DOT__blk__BRA__15__KET____DOT__ripple__29__Vfuncout = VL_RAND_RESET_I(4);
    vlSelf->__Vfunc_prefix_adder__DOT__g_simple__DOT__u_net__DOT__blk__BRA__15__KET____DOT__blk__BRA__15__KET____DOT__ripple__30__Vfuncout = VL_RAND_RESET_I(4);
}
