// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vtb_sha256__pch.h"

//============================================================
// Constructors

Vtb_sha256::Vtb_sha256(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vtb_sha256__Syms(contextp(), _vcname__, this)}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

Vtb_sha256::Vtb_sha256(const char* _vcname__)
    : Vtb_sha256(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

Vtb_sha256::~Vtb_sha256() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void Vtb_sha256___024root___eval_debug_assertions(Vtb_sha256___024root* vlSelf);
#endif  // VL_DEBUG
void Vtb_sha256___024root___eval_static(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___eval_initial(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___eval_settle(Vtb_sha256___024root* vlSelf);
void Vtb_sha256___024root___eval(Vtb_sha256___024root* vlSelf);

void Vtb_sha256::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vtb_sha256::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    Vtb_sha256___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        vlSymsp->__Vm_didInit = true;
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        Vtb_sha256___024root___eval_static(&(vlSymsp->TOP));
        Vtb_sha256___024root___eval_initial(&(vlSymsp->TOP));
        Vtb_sha256___024root___eval_settle(&(vlSymsp->TOP));
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    Vtb_sha256___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

//============================================================
// Events and timing
bool Vtb_sha256::eventsPending() { return !vlSymsp->TOP.__VdlySched.empty(); }

uint64_t Vtb_sha256::nextTimeSlot() { return vlSymsp->TOP.__VdlySched.nextTimeSlot(); }

//============================================================
// Utilities

const char* Vtb_sha256::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void Vtb_sha256___024root___eval_final(Vtb_sha256___024root* vlSelf);

VL_ATTR_COLD void Vtb_sha256::final() {
    Vtb_sha256___024root___eval_final(&(vlSymsp->TOP));
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* Vtb_sha256::hierName() const { return vlSymsp->name(); }
const char* Vtb_sha256::modelName() const { return "Vtb_sha256"; }
unsigned Vtb_sha256::threads() const { return 1; }
void Vtb_sha256::prepareClone() const { contextp()->prepareClone(); }
void Vtb_sha256::atClone() const {
    contextp()->threadPoolpOnClone();
}

//============================================================
// Trace configuration

VL_ATTR_COLD void Vtb_sha256::trace(VerilatedVcdC* tfp, int levels, int options) {
    vl_fatal(__FILE__, __LINE__, __FILE__,"'Vtb_sha256::trace()' called on model that was Verilated without --trace option");
}
