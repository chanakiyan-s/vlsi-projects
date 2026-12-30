// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vprefix_adder.h for the primary calling header

#include "Vprefix_adder__pch.h"
#include "Vprefix_adder__Syms.h"
#include "Vprefix_adder___024root.h"

#ifdef VL_DEBUG
VL_ATTR_COLD void Vprefix_adder___024root___dump_triggers__stl(Vprefix_adder___024root* vlSelf);
#endif  // VL_DEBUG

VL_ATTR_COLD void Vprefix_adder___024root___eval_triggers__stl(Vprefix_adder___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vprefix_adder__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vprefix_adder___024root___eval_triggers__stl\n"); );
    // Body
    vlSelf->__VstlTriggered.set(0U, (IData)(vlSelf->__VstlFirstIteration));
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vprefix_adder___024root___dump_triggers__stl(vlSelf);
    }
#endif
}
