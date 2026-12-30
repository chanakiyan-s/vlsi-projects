// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table internal header
//
// Internal details; most calling programs do not need this header,
// unless using verilator public meta comments.

#ifndef VERILATED_VPREFIX_ADDER__SYMS_H_
#define VERILATED_VPREFIX_ADDER__SYMS_H_  // guard

#include "verilated.h"

// INCLUDE MODEL CLASS

#include "Vprefix_adder.h"

// INCLUDE MODULE CLASSES
#include "Vprefix_adder___024root.h"

// SYMS CLASS (contains all model state)
class alignas(VL_CACHE_LINE_BYTES)Vprefix_adder__Syms final : public VerilatedSyms {
  public:
    // INTERNAL STATE
    Vprefix_adder* const __Vm_modelp;
    VlDeleter __Vm_deleter;
    bool __Vm_didInit = false;

    // MODULE INSTANCE STATE
    Vprefix_adder___024root        TOP;

    // CONSTRUCTORS
    Vprefix_adder__Syms(VerilatedContext* contextp, const char* namep, Vprefix_adder* modelp);
    ~Vprefix_adder__Syms();

    // METHODS
    const char* name() { return TOP.name(); }
};

#endif  // guard
