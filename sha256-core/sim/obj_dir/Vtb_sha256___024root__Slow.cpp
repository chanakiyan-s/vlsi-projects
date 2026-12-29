// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_sha256.h for the primary calling header

#include "Vtb_sha256__pch.h"
#include "Vtb_sha256__Syms.h"
#include "Vtb_sha256___024root.h"

void Vtb_sha256___024root___ctor_var_reset(Vtb_sha256___024root* vlSelf);

Vtb_sha256___024root::Vtb_sha256___024root(Vtb_sha256__Syms* symsp, const char* v__name)
    : VerilatedModule{v__name}
    , __VdlySched{*symsp->_vm_contextp__}
    , vlSymsp{symsp}
 {
    // Reset structure values
    Vtb_sha256___024root___ctor_var_reset(this);
}

void Vtb_sha256___024root::__Vconfigure(bool first) {
    if (false && first) {}  // Prevent unused
}

Vtb_sha256___024root::~Vtb_sha256___024root() {
}
