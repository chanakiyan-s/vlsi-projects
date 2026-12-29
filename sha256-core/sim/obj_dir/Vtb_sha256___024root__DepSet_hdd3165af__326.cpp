// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_sha256.h for the primary calling header

#include "Vtb_sha256__pch.h"
#include "Vtb_sha256___024root.h"

extern const VlWide<12>/*383:0*/ Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0;
extern const VlWide<8>/*255:0*/ Vtb_sha256__ConstPool__CONST_h9e67c271_0;
extern const VlWide<12>/*383:0*/ Vtb_sha256__ConstPool__CONST_hd203090a_0;
extern const VlWide<12>/*383:0*/ Vtb_sha256__ConstPool__CONST_h5be0823a_0;
extern const VlWide<12>/*383:0*/ Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0;
extern const VlWide<12>/*383:0*/ Vtb_sha256__ConstPool__CONST_hd110d783_0;
extern const VlWide<12>/*383:0*/ Vtb_sha256__ConstPool__CONST_h89a78704_0;
extern const VlWide<12>/*383:0*/ Vtb_sha256__ConstPool__CONST_h4134e05d_0;
extern const VlWide<12>/*383:0*/ Vtb_sha256__ConstPool__CONST_hec6dab86_0;

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__14(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__14\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U2 P0 C0 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4288__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4289__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4290__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4291__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4292__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec,"D 200_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x21U, (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P0 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4293__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x21U == (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P0 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4294__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P0 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__4295__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__15(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__15\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U2 P0 C1 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5355__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5356__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5357__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5358__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5359__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec,"D 201_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x21U, (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P0 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5360__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x21U == (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P0 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5361__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P0 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__5362__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__16(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__16\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U4 P0 C0 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8596__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8597__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8598__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8599__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8600__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec,"D 400_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x11U, (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P0 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8601__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x11U == (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P0 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8602__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P0 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__8603__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__17(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__17\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U4 P0 C1 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9663__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9664__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9665__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9666__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P0 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9667__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec,"D 401_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x11U, (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P0 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9668__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x11U == (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P0 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9669__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P0 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__9670__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__18(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__18\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U1 P1 C0 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2144__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2145__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2146__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2147__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2148__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec,"D 110_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x41U, (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U1 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2149__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x41U == (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U1 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2150__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U1 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__2151__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__19(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__19\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U1 P1 C1 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3211__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3212__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3213__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3214__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U1 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3215__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec,"D 111_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x41U, (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U1 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3216__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x41U == (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U1 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3217__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U1 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__3218__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__20(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__20\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U2 P1 C0 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6442__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6443__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6444__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6445__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6446__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec,"D 210_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x21U, (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6447__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x21U == (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6448__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__6449__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__21(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__21\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U2 P1 C1 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7509__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7510__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7511__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7512__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U2 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7513__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec,"D 211_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x21U, (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7514__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x21U == (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7515__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U2 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__7516__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__22(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__22\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U4 P1 C0 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10770__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10771__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10772__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10773__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C0 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10774__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__vec,"D 410_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x11U, (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10775__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x11U == (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10776__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P1 C0 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__check__10777__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__23(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__23\n"); );
    // Init
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what);
    CData/*0:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__ok;
    __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__ok = 0;
    VlWide<12>/*383:0*/ __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what;
    VL_ZERO_W(384, __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what);
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc = 0;
    IData/*31:0*/ __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet = 0;
    // Body
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc);
    __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready)) 
            | ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)))
            ? 0U : ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet));
    if (VL_UNLIKELY(((0x7530U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet) 
                     & (~ (IData)(vlSelf->tb_sha256__DOT____Vcellout__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__done))))) {
        VL_WRITEF("  ERROR U4 P1 C1 t=%0t design hangs\nTEST FAILED\n",
                  64,VL_TIME_UNITED_Q(1000),-9);
        VL_FINISH_MT("tb/tb_env.v", 72, "");
    }
    if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) 
         & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear)))) {
        if ((3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hcbc7d2eb_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__ok 
                = (0U == ((((((((Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U]) 
                                | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U])) 
                               | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U])) 
                              | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U])) 
                             | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U])) 
                            | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U])) 
                           | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U])) 
                          | (Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11837__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd203090a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__ok 
                = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                   & (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U]) 
                                   | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                      ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U])) 
                                  | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                     ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U])) 
                                 | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                    ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U])) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U]))));
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11838__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h5be0823a_0[0xbU];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__ok 
                = (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__wp 
                   != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11839__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
        }
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held 
            = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
               & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready)));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held_dig[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
        if (((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready))) {
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[0U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[1U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[2U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[3U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[4U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[5U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[6U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[7U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[8U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[9U] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_h4f5b7bb4_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__ok 
                = (0U == ((((((((vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][0U]) 
                                | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
                                   ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][1U])) 
                               | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
                                  ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                  [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][2U])) 
                              | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
                                 ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                 [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][3U])) 
                             | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
                                ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                                [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][4U])) 
                            | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
                               ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                               [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][5U])) 
                           | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
                              ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                              [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][6U])) 
                          | (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
                             ^ vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_dig
                             [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))][7U])));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ha);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11840__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[0U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[1U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[2U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[3U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[4U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[5U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[6U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__last_dig[7U] 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[0U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[1U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[1U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[2U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[2U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[3U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[3U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[4U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[4U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[5U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[5U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[6U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[6U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[7U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[7U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[8U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[8U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[9U] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[9U];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[0xaU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xaU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what[0xbU] 
                = Vtb_sha256__ConstPool__CONST_hd110d783_0[0xbU];
            __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__ok 
                = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q) 
                   == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_224
                   [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))]);
            if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__ok)))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                    VL_WRITEF("  ERROR U4 P1 C1 t=%0t %0s\n",
                              64,VL_TIME_UNITED_Q(1000),
                              -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11841__what.data());
                }
                if (VL_UNLIKELY(VL_TESTPLUSARGS_I(std::string{"stop"}))) {
                    VL_WRITEF("TEST FAILED\n");
                    VL_FINISH_MT("tb/tb_env.v", 48, "");
                }
            }
            if (VL_UNLIKELY((0U != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec))) {
                VL_FWRITEF(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__vec,"D 411_%0d %x\n",
                           32,vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__exp_id
                           [(0xfU & VL_MODDIVS_III(32, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp, (IData)(0x10U)))],
                           256,vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest.data());
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp 
                = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rp);
        }
        if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_valid) 
             & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready))) {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__first_take 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            }
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
        }
        if ((0U != vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy)) {
            if (VL_GTS_III(32, 0x11U, (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                       - vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h89a78704_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__ok 
                    = ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready)) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11842__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else if ((0x11U == (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
                                  - vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc))) {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_h4134e05d_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__ok 
                    = (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready) 
                        == (1U & (~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last)))) 
                       & (3U != (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11843__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
            } else {
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[0U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[1U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[1U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[2U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[2U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[3U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[3U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[4U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[4U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[5U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[5U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[6U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[6U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[7U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[7U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[8U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[8U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[9U] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[9U];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[0xaU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xaU];
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what[0xbU] 
                    = Vtb_sha256__ConstPool__CONST_hec6dab86_0[0xbU];
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck 
                    = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__ck);
                __Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__ok 
                    = ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm)) 
                       == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last));
                if ((1U & (~ (IData)(__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__ok)))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er 
                        = ((IData)(1U) + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er);
                    if (VL_UNLIKELY(VL_GTES_III(32, 5U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__er))) {
                        VL_WRITEF("  ERROR U4 P1 C1 t=%0t %0s\n",
                                  64,VL_TIME_UNITED_Q(1000),
                                  -9,384,__Vtask_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__check__11844__what.data());
                    }
                    if (VL_UNLIKELY(VL_TESTPLUSARGS_I(
                                                      std::string{"stop"}))) {
                        VL_WRITEF("TEST FAILED\n");
                        VL_FINISH_MT("tb/tb_env.v", 48, "");
                    }
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
            }
        }
        if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
              >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__load_cyc 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 1U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__was_last 
                = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__held = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__busy = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__sop = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc 
        = __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__cyc;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet 
        = __Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__quiet;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__24(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__24\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__9__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__9__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__9__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0xc3U));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__9__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__25(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__25\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__1075__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__1075__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__1076__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__1076__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__1075__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__1075__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__1076__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0xc3U));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__1076__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__26(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__26\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__4296__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__4296__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__4297__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__4297__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__4296__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__4296__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__4297__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0x63U));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__4297__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__27(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__27\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__5363__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__5363__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__5364__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__5364__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__5363__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__5363__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__5364__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0x63U));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__5364__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__28(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__28\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8604__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8604__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8605__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8605__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8604__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8604__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8605__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0x33U));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__8605__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__29(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__29\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__9671__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__9671__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__9672__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__9672__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__9671__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__9671__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__9672__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0x33U));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__9672__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__30(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__30\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__2152__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__2152__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__2153__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__2153__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__2152__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__2152__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__2153__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0xc3U));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__2153__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__31(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__31\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__3219__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__3219__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__3220__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__3220__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__3219__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__3219__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__3220__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0xc3U));
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__3220__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__32(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__32\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__6450__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__6450__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__6451__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__6451__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__6450__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__6450__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__6451__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0x63U));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__6451__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__33(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__33\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__7517__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__7517__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__7518__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__7518__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__7517__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__7517__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__7518__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0x63U));
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__7518__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__34(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__34\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__10778__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__10778__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__10779__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__10779__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__10778__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__10778__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__10779__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0x33U));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rnd__10779__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__35(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__35\n"); );
    // Init
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__11845__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__11845__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__11846__Vfuncout;
    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__11846__Vfuncout = 0;
    // Body
    if ((0U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
    } else if ((1U == vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__stall_mode)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready 
            = (0U == ([&]() {
                    __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__11845__Vfuncout 
                        = (1U & VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed));
                }(), __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__11845__Vfuncout));
    } else if (VL_LTS_III(32, 0U, vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold)) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
               - (IData)(1U));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 0U;
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dig_ready = 1U;
        __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__11846__Vfuncout 
            = VL_MODDIV_III(32, (IData)(VL_RANDOM_SEEDED_II(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__seed)), (IData)(0x33U));
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__hold 
            = __Vfunc_tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rnd__11846__Vfuncout;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__0(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__0\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__1(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__1\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__2(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__2\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__3(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__3\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__4(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__4\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__5(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__5\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__6(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__6\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__7(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__7\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__8(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__8\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__9(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__9\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__10(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__10\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__11(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__11\n"); );
    // Body
    if ((8U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
        if ((4U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
            if ((2U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data;
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
                } else {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                        = (0x80U | (0xffffff00U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 3U;
                }
            } else {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                    = (0x8000U | (0xffff0000U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 2U;
            }
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked 
                = (0x800000U | (0xff000000U & vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_data));
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 1U;
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__masked = 0x80000000U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__1__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__nbytes = 0U;
    }
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__12(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__12\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[0U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[0U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[0U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha;
}

extern const VlWide<8>/*255:0*/ Vtb_sha256__ConstPool__CONST_hd3db6dcd_0;
extern const VlWide<8>/*255:0*/ Vtb_sha256__ConstPool__CONST_ha51a22ca_0;

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__36(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__36\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__13(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__13\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[1U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[1U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[1U] = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__37(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__37\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__0__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__14(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__14\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[4U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[4U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[4U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__38(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__38\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__15(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__15\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[5U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[5U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[5U] = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__39(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__39\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__1__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__1__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_comb__TOP__16(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_comb__TOP__16\n"); );
    // Body
    vlSelf->tb_sha256__DOT__checks[8U] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ck;
    vlSelf->tb_sha256__DOT__errors[8U] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__er;
    vlSelf->tb_sha256__DOT__hashes[8U] = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__ha;
}

VL_INLINE_OPT void Vtb_sha256___024root___nba_sequent__TOP__40(Vtb_sha256___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_sha256__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_sha256___024root___nba_sequent__TOP__40\n"); );
    // Body
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__rst_n) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__clear) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
        } else {
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__load) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224;
                }
            }
            if (((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full) 
                 & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
                    = (0x1fU & ((IData)(1U) + (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)));
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = ((0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))
                            ? 1U : (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after));
                }
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__push) {
                if (((1U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)) 
                     || (2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after;
                } else if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st))) {
                    if ((1U & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) {
                        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
                        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 1U;
                    }
                }
            }
            if ((((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                  >> 4U) & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_ready))) {
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
            }
            if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__take) {
                if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start) {
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 1U;
                    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 
                        = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_sha224;
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
                }
                if (((0xfU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt))) 
                     & ((~ (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last)) 
                        | (0xfU == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_keep))))) {
                    vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
                        = (0x7fffffffffffffULL & (1ULL 
                                                  + vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks));
                }
                vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start 
                    = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_last;
            }
        }
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_last = 0U;
        vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks = 0ULL;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224 = 0U;
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__start = 1U;
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st;
    if ((3U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__sha224_q)
                ? 0U : vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U]);
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[0U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[1U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[2U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[3U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[4U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[5U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[6U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__digest[7U] 
            = Vtb_sha256__ConstPool__CONST_h9e67c271_0[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__blocks;
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt 
        = vlSelf->__Vdly__tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt;
    if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_first) {
        if (vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__blk_sha224) {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_hd3db6dcd_0[7U];
        } else {
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[0U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[1U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[2U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[3U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[4U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[5U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[6U];
            vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
                = Vtb_sha256__ConstPool__CONST_ha51a22ca_0[7U];
        }
    } else if ((2U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__fsm))) {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash_sum[7U];
    } else {
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[0U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[0U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[1U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[1U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[2U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[2U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[3U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[3U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[4U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[4U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[5U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[5U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[6U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[6U];
        vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__chain[7U] 
            = vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_core__DOT__hash[7U];
    }
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__full 
        = (1U & ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
                 >> 4U));
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st_after 
        = ((0xdU == (0xfU & (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt)))
            ? 3U : 2U);
    vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__in_ready 
        = ((~ ((IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__cnt) 
               >> 4U)) & (0U == (IData)(vlSelf->tb_sha256__DOT__g_u__BRA__2__KET____DOT__g_p__BRA__0__KET____DOT__g_c__BRA__0__KET____DOT__g_on__DOT__env__DOT__dut__DOT__u_pad__DOT__st)));
}
