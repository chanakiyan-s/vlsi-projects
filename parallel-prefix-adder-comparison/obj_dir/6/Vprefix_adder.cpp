// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vprefix_adder__pch.h"

//============================================================
// Constructors

Vprefix_adder::Vprefix_adder(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vprefix_adder__Syms(contextp(), _vcname__, this)}
    , clk{vlSymsp->TOP.clk}
    , rst_n{vlSymsp->TOP.rst_n}
    , in_valid{vlSymsp->TOP.in_valid}
    , cin{vlSymsp->TOP.cin}
    , sub{vlSymsp->TOP.sub}
    , out_valid{vlSymsp->TOP.out_valid}
    , cout{vlSymsp->TOP.cout}
    , ovf{vlSymsp->TOP.ovf}
    , zero{vlSymsp->TOP.zero}
    , a{vlSymsp->TOP.a}
    , b{vlSymsp->TOP.b}
    , sum{vlSymsp->TOP.sum}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

Vprefix_adder::Vprefix_adder(const char* _vcname__)
    : Vprefix_adder(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

Vprefix_adder::~Vprefix_adder() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void Vprefix_adder___024root___eval_debug_assertions(Vprefix_adder___024root* vlSelf);
#endif  // VL_DEBUG
void Vprefix_adder___024root___eval_static(Vprefix_adder___024root* vlSelf);
void Vprefix_adder___024root___eval_initial(Vprefix_adder___024root* vlSelf);
void Vprefix_adder___024root___eval_settle(Vprefix_adder___024root* vlSelf);
void Vprefix_adder___024root___eval(Vprefix_adder___024root* vlSelf);

void Vprefix_adder::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vprefix_adder::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    Vprefix_adder___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        vlSymsp->__Vm_didInit = true;
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        Vprefix_adder___024root___eval_static(&(vlSymsp->TOP));
        Vprefix_adder___024root___eval_initial(&(vlSymsp->TOP));
        Vprefix_adder___024root___eval_settle(&(vlSymsp->TOP));
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    Vprefix_adder___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

//============================================================
// Events and timing
bool Vprefix_adder::eventsPending() { return false; }

uint64_t Vprefix_adder::nextTimeSlot() {
    VL_FATAL_MT(__FILE__, __LINE__, "", "%Error: No delays in the design");
    return 0;
}

//============================================================
// Utilities

const char* Vprefix_adder::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void Vprefix_adder___024root___eval_final(Vprefix_adder___024root* vlSelf);

VL_ATTR_COLD void Vprefix_adder::final() {
    Vprefix_adder___024root___eval_final(&(vlSymsp->TOP));
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* Vprefix_adder::hierName() const { return vlSymsp->name(); }
const char* Vprefix_adder::modelName() const { return "Vprefix_adder"; }
unsigned Vprefix_adder::threads() const { return 1; }
void Vprefix_adder::prepareClone() const { contextp()->prepareClone(); }
void Vprefix_adder::atClone() const {
    contextp()->threadPoolpOnClone();
}

//============================================================
// Trace configuration

VL_ATTR_COLD void Vprefix_adder::trace(VerilatedVcdC* tfp, int levels, int options) {
    vl_fatal(__FILE__, __LINE__, __FILE__,"'Vprefix_adder::trace()' called on model that was Verilated without --trace option");
}
