// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table implementation internals

#include "Vprefix_adder__pch.h"
#include "Vprefix_adder.h"
#include "Vprefix_adder___024root.h"

// FUNCTIONS
Vprefix_adder__Syms::~Vprefix_adder__Syms()
{
}

Vprefix_adder__Syms::Vprefix_adder__Syms(VerilatedContext* contextp, const char* namep, Vprefix_adder* modelp)
    : VerilatedSyms{contextp}
    // Setup internal state of the Syms class
    , __Vm_modelp{modelp}
    // Setup module instances
    , TOP{this, namep}
{
    // Configure time unit / time precision
    _vm_contextp__->timeunit(-12);
    _vm_contextp__->timeprecision(-12);
    // Setup each module's pointers to their submodules
    // Setup each module's pointer back to symbol table (for public functions)
    TOP.__Vconfigure(true);
}
