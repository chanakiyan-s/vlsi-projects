# Verilated -*- Makefile -*-
# DESCRIPTION: Verilator output: Make include file with class lists
#
# This file lists generated Verilated files, for including in higher level makefiles.
# See Vtb_sha256.mk for the caller.

### Switches...
# C11 constructs required?  0/1 (always on now)
VM_C11 = 1
# Timing enabled?  0/1
VM_TIMING = 1
# Coverage output mode?  0/1 (from --coverage)
VM_COVERAGE = 0
# Parallel builds?  0/1 (from --output-split)
VM_PARALLEL_BUILDS = 1
# Tracing output mode?  0/1 (from --trace/--trace-fst)
VM_TRACE = 0
# Tracing output mode in VCD format?  0/1 (from --trace)
VM_TRACE_VCD = 0
# Tracing output mode in FST format?  0/1 (from --trace-fst)
VM_TRACE_FST = 0

### Object file lists...
# Generated module classes, fast-path, compile with highest optimization
VM_CLASSES_FAST += \
	Vtb_sha256 \
	Vtb_sha256___024root__DepSet_h22064f5c__0 \
	Vtb_sha256___024root__DepSet_hdd3165af__0 \
	Vtb_sha256___024root__DepSet_hdd3165af__1 \
	Vtb_sha256___024root__DepSet_hdd3165af__2 \
	Vtb_sha256___024root__DepSet_hdd3165af__3 \
	Vtb_sha256___024root__DepSet_hdd3165af__4 \
	Vtb_sha256___024root__DepSet_hdd3165af__5 \
	Vtb_sha256___024root__DepSet_hdd3165af__6 \
	Vtb_sha256___024root__DepSet_hdd3165af__7 \
	Vtb_sha256___024root__DepSet_hdd3165af__8 \
	Vtb_sha256___024root__DepSet_hdd3165af__9 \
	Vtb_sha256___024root__DepSet_hdd3165af__10 \
	Vtb_sha256___024root__DepSet_hdd3165af__11 \
	Vtb_sha256___024root__DepSet_hdd3165af__12 \
	Vtb_sha256___024root__DepSet_hdd3165af__13 \
	Vtb_sha256___024root__DepSet_hdd3165af__14 \
	Vtb_sha256___024root__DepSet_hdd3165af__15 \
	Vtb_sha256___024root__DepSet_hdd3165af__16 \
	Vtb_sha256___024root__DepSet_hdd3165af__17 \
	Vtb_sha256___024root__DepSet_hdd3165af__18 \
	Vtb_sha256___024root__DepSet_hdd3165af__19 \
	Vtb_sha256___024root__DepSet_hdd3165af__20 \
	Vtb_sha256___024root__DepSet_hdd3165af__21 \
	Vtb_sha256___024root__DepSet_hdd3165af__22 \
	Vtb_sha256___024root__DepSet_hdd3165af__23 \
	Vtb_sha256___024root__DepSet_hdd3165af__24 \
	Vtb_sha256___024root__DepSet_hdd3165af__25 \
	Vtb_sha256___024root__DepSet_hdd3165af__26 \
	Vtb_sha256___024root__DepSet_hdd3165af__27 \
	Vtb_sha256___024root__DepSet_hdd3165af__28 \
	Vtb_sha256___024root__DepSet_hdd3165af__29 \
	Vtb_sha256___024root__DepSet_hdd3165af__30 \
	Vtb_sha256___024root__DepSet_hdd3165af__31 \
	Vtb_sha256___024root__DepSet_hdd3165af__32 \
	Vtb_sha256___024root__DepSet_hdd3165af__33 \
	Vtb_sha256___024root__DepSet_hdd3165af__34 \
	Vtb_sha256___024root__DepSet_hdd3165af__35 \
	Vtb_sha256___024root__DepSet_hdd3165af__36 \
	Vtb_sha256___024root__DepSet_hdd3165af__37 \
	Vtb_sha256___024root__DepSet_hdd3165af__38 \
	Vtb_sha256___024root__DepSet_hdd3165af__39 \
	Vtb_sha256___024root__DepSet_hdd3165af__40 \
	Vtb_sha256___024root__DepSet_hdd3165af__41 \
	Vtb_sha256___024root__DepSet_hdd3165af__42 \
	Vtb_sha256___024root__DepSet_hdd3165af__43 \
	Vtb_sha256___024root__DepSet_hdd3165af__44 \
	Vtb_sha256___024root__DepSet_hdd3165af__45 \
	Vtb_sha256___024root__DepSet_hdd3165af__46 \
	Vtb_sha256___024root__DepSet_hdd3165af__47 \
	Vtb_sha256___024root__DepSet_hdd3165af__48 \
	Vtb_sha256___024root__DepSet_hdd3165af__49 \
	Vtb_sha256___024root__DepSet_hdd3165af__50 \
	Vtb_sha256___024root__DepSet_hdd3165af__51 \
	Vtb_sha256___024root__DepSet_hdd3165af__52 \
	Vtb_sha256___024root__DepSet_hdd3165af__53 \
	Vtb_sha256___024root__DepSet_hdd3165af__54 \
	Vtb_sha256___024root__DepSet_hdd3165af__55 \
	Vtb_sha256___024root__DepSet_hdd3165af__56 \
	Vtb_sha256___024root__DepSet_hdd3165af__57 \
	Vtb_sha256___024root__DepSet_hdd3165af__58 \
	Vtb_sha256___024root__DepSet_hdd3165af__59 \
	Vtb_sha256___024root__DepSet_hdd3165af__60 \
	Vtb_sha256___024root__DepSet_hdd3165af__61 \
	Vtb_sha256___024root__DepSet_hdd3165af__62 \
	Vtb_sha256___024root__DepSet_hdd3165af__63 \
	Vtb_sha256___024root__DepSet_hdd3165af__64 \
	Vtb_sha256___024root__DepSet_hdd3165af__65 \
	Vtb_sha256___024root__DepSet_hdd3165af__66 \
	Vtb_sha256___024root__DepSet_hdd3165af__67 \
	Vtb_sha256___024root__DepSet_hdd3165af__68 \
	Vtb_sha256___024root__DepSet_hdd3165af__69 \
	Vtb_sha256___024root__DepSet_hdd3165af__70 \
	Vtb_sha256___024root__DepSet_hdd3165af__71 \
	Vtb_sha256___024root__DepSet_hdd3165af__72 \
	Vtb_sha256___024root__DepSet_hdd3165af__73 \
	Vtb_sha256___024root__DepSet_hdd3165af__74 \
	Vtb_sha256___024root__DepSet_hdd3165af__75 \
	Vtb_sha256___024root__DepSet_hdd3165af__76 \
	Vtb_sha256___024root__DepSet_hdd3165af__77 \
	Vtb_sha256___024root__DepSet_hdd3165af__78 \
	Vtb_sha256___024root__DepSet_hdd3165af__79 \
	Vtb_sha256___024root__DepSet_hdd3165af__80 \
	Vtb_sha256___024root__DepSet_hdd3165af__81 \
	Vtb_sha256___024root__DepSet_hdd3165af__82 \
	Vtb_sha256___024root__DepSet_hdd3165af__83 \
	Vtb_sha256___024root__DepSet_hdd3165af__84 \
	Vtb_sha256___024root__DepSet_hdd3165af__85 \
	Vtb_sha256___024root__DepSet_hdd3165af__86 \
	Vtb_sha256___024root__DepSet_hdd3165af__87 \
	Vtb_sha256___024root__DepSet_hdd3165af__88 \
	Vtb_sha256___024root__DepSet_hdd3165af__89 \
	Vtb_sha256___024root__DepSet_hdd3165af__90 \
	Vtb_sha256___024root__DepSet_hdd3165af__91 \
	Vtb_sha256___024root__DepSet_hdd3165af__92 \
	Vtb_sha256___024root__DepSet_hdd3165af__93 \
	Vtb_sha256___024root__DepSet_hdd3165af__94 \
	Vtb_sha256___024root__DepSet_hdd3165af__95 \
	Vtb_sha256___024root__DepSet_hdd3165af__96 \
	Vtb_sha256___024root__DepSet_hdd3165af__97 \
	Vtb_sha256___024root__DepSet_hdd3165af__98 \
	Vtb_sha256___024root__DepSet_hdd3165af__99 \
	Vtb_sha256___024root__DepSet_hdd3165af__100 \
	Vtb_sha256___024root__DepSet_hdd3165af__101 \
	Vtb_sha256___024root__DepSet_hdd3165af__102 \
	Vtb_sha256___024root__DepSet_hdd3165af__103 \
	Vtb_sha256___024root__DepSet_hdd3165af__104 \
	Vtb_sha256___024root__DepSet_hdd3165af__105 \
	Vtb_sha256___024root__DepSet_hdd3165af__106 \
	Vtb_sha256___024root__DepSet_hdd3165af__107 \
	Vtb_sha256___024root__DepSet_hdd3165af__108 \
	Vtb_sha256___024root__DepSet_hdd3165af__109 \
	Vtb_sha256___024root__DepSet_hdd3165af__110 \
	Vtb_sha256___024root__DepSet_hdd3165af__111 \
	Vtb_sha256___024root__DepSet_hdd3165af__112 \
	Vtb_sha256___024root__DepSet_hdd3165af__113 \
	Vtb_sha256___024root__DepSet_hdd3165af__114 \
	Vtb_sha256___024root__DepSet_hdd3165af__115 \
	Vtb_sha256___024root__DepSet_hdd3165af__116 \
	Vtb_sha256___024root__DepSet_hdd3165af__117 \
	Vtb_sha256___024root__DepSet_hdd3165af__118 \
	Vtb_sha256___024root__DepSet_hdd3165af__119 \
	Vtb_sha256___024root__DepSet_hdd3165af__120 \
	Vtb_sha256___024root__DepSet_hdd3165af__121 \
	Vtb_sha256___024root__DepSet_hdd3165af__122 \
	Vtb_sha256___024root__DepSet_hdd3165af__123 \
	Vtb_sha256___024root__DepSet_hdd3165af__124 \
	Vtb_sha256___024root__DepSet_hdd3165af__125 \
	Vtb_sha256___024root__DepSet_hdd3165af__126 \
	Vtb_sha256___024root__DepSet_hdd3165af__127 \
	Vtb_sha256___024root__DepSet_hdd3165af__128 \
	Vtb_sha256___024root__DepSet_hdd3165af__129 \
	Vtb_sha256___024root__DepSet_hdd3165af__130 \
	Vtb_sha256___024root__DepSet_hdd3165af__131 \
	Vtb_sha256___024root__DepSet_hdd3165af__132 \
	Vtb_sha256___024root__DepSet_hdd3165af__133 \
	Vtb_sha256___024root__DepSet_hdd3165af__134 \
	Vtb_sha256___024root__DepSet_hdd3165af__135 \
	Vtb_sha256___024root__DepSet_hdd3165af__136 \
	Vtb_sha256___024root__DepSet_hdd3165af__137 \
	Vtb_sha256___024root__DepSet_hdd3165af__138 \
	Vtb_sha256___024root__DepSet_hdd3165af__139 \
	Vtb_sha256___024root__DepSet_hdd3165af__140 \
	Vtb_sha256___024root__DepSet_hdd3165af__141 \
	Vtb_sha256___024root__DepSet_hdd3165af__142 \
	Vtb_sha256___024root__DepSet_hdd3165af__143 \
	Vtb_sha256___024root__DepSet_hdd3165af__144 \
	Vtb_sha256___024root__DepSet_hdd3165af__145 \
	Vtb_sha256___024root__DepSet_hdd3165af__146 \
	Vtb_sha256___024root__DepSet_hdd3165af__147 \
	Vtb_sha256___024root__DepSet_hdd3165af__148 \
	Vtb_sha256___024root__DepSet_hdd3165af__149 \
	Vtb_sha256___024root__DepSet_hdd3165af__150 \
	Vtb_sha256___024root__DepSet_hdd3165af__151 \
	Vtb_sha256___024root__DepSet_hdd3165af__152 \
	Vtb_sha256___024root__DepSet_hdd3165af__153 \
	Vtb_sha256___024root__DepSet_hdd3165af__154 \
	Vtb_sha256___024root__DepSet_hdd3165af__155 \
	Vtb_sha256___024root__DepSet_hdd3165af__156 \
	Vtb_sha256___024root__DepSet_hdd3165af__157 \
	Vtb_sha256___024root__DepSet_hdd3165af__158 \
	Vtb_sha256___024root__DepSet_hdd3165af__159 \
	Vtb_sha256___024root__DepSet_hdd3165af__160 \
	Vtb_sha256___024root__DepSet_hdd3165af__161 \
	Vtb_sha256___024root__DepSet_hdd3165af__162 \
	Vtb_sha256___024root__DepSet_hdd3165af__163 \
	Vtb_sha256___024root__DepSet_hdd3165af__164 \
	Vtb_sha256___024root__DepSet_hdd3165af__165 \
	Vtb_sha256___024root__DepSet_hdd3165af__166 \
	Vtb_sha256___024root__DepSet_hdd3165af__167 \
	Vtb_sha256___024root__DepSet_hdd3165af__168 \
	Vtb_sha256___024root__DepSet_hdd3165af__169 \
	Vtb_sha256___024root__DepSet_hdd3165af__170 \
	Vtb_sha256___024root__DepSet_hdd3165af__171 \
	Vtb_sha256___024root__DepSet_hdd3165af__172 \
	Vtb_sha256___024root__DepSet_hdd3165af__173 \
	Vtb_sha256___024root__DepSet_hdd3165af__174 \
	Vtb_sha256___024root__DepSet_hdd3165af__175 \
	Vtb_sha256___024root__DepSet_hdd3165af__176 \
	Vtb_sha256___024root__DepSet_hdd3165af__177 \
	Vtb_sha256___024root__DepSet_hdd3165af__178 \
	Vtb_sha256___024root__DepSet_hdd3165af__179 \
	Vtb_sha256___024root__DepSet_hdd3165af__180 \
	Vtb_sha256___024root__DepSet_hdd3165af__181 \
	Vtb_sha256___024root__DepSet_hdd3165af__182 \
	Vtb_sha256___024root__DepSet_hdd3165af__183 \
	Vtb_sha256___024root__DepSet_hdd3165af__184 \
	Vtb_sha256___024root__DepSet_hdd3165af__185 \
	Vtb_sha256___024root__DepSet_hdd3165af__186 \
	Vtb_sha256___024root__DepSet_hdd3165af__187 \
	Vtb_sha256___024root__DepSet_hdd3165af__188 \
	Vtb_sha256___024root__DepSet_hdd3165af__189 \
	Vtb_sha256___024root__DepSet_hdd3165af__190 \
	Vtb_sha256___024root__DepSet_hdd3165af__191 \
	Vtb_sha256___024root__DepSet_hdd3165af__192 \
	Vtb_sha256___024root__DepSet_hdd3165af__193 \
	Vtb_sha256___024root__DepSet_hdd3165af__194 \
	Vtb_sha256___024root__DepSet_hdd3165af__195 \
	Vtb_sha256___024root__DepSet_hdd3165af__196 \
	Vtb_sha256___024root__DepSet_hdd3165af__197 \
	Vtb_sha256___024root__DepSet_hdd3165af__198 \
	Vtb_sha256___024root__DepSet_hdd3165af__199 \
	Vtb_sha256___024root__DepSet_hdd3165af__200 \
	Vtb_sha256___024root__DepSet_hdd3165af__201 \
	Vtb_sha256___024root__DepSet_hdd3165af__202 \
	Vtb_sha256___024root__DepSet_hdd3165af__203 \
	Vtb_sha256___024root__DepSet_hdd3165af__204 \
	Vtb_sha256___024root__DepSet_hdd3165af__205 \
	Vtb_sha256___024root__DepSet_hdd3165af__206 \
	Vtb_sha256___024root__DepSet_hdd3165af__207 \
	Vtb_sha256___024root__DepSet_hdd3165af__208 \
	Vtb_sha256___024root__DepSet_hdd3165af__209 \
	Vtb_sha256___024root__DepSet_hdd3165af__210 \
	Vtb_sha256___024root__DepSet_hdd3165af__211 \
	Vtb_sha256___024root__DepSet_hdd3165af__212 \
	Vtb_sha256___024root__DepSet_hdd3165af__213 \
	Vtb_sha256___024root__DepSet_hdd3165af__214 \
	Vtb_sha256___024root__DepSet_hdd3165af__215 \
	Vtb_sha256___024root__DepSet_hdd3165af__216 \
	Vtb_sha256___024root__DepSet_hdd3165af__217 \
	Vtb_sha256___024root__DepSet_hdd3165af__218 \
	Vtb_sha256___024root__DepSet_hdd3165af__219 \
	Vtb_sha256___024root__DepSet_hdd3165af__220 \
	Vtb_sha256___024root__DepSet_hdd3165af__221 \
	Vtb_sha256___024root__DepSet_hdd3165af__222 \
	Vtb_sha256___024root__DepSet_hdd3165af__223 \
	Vtb_sha256___024root__DepSet_hdd3165af__224 \
	Vtb_sha256___024root__DepSet_hdd3165af__225 \
	Vtb_sha256___024root__DepSet_hdd3165af__226 \
	Vtb_sha256___024root__DepSet_hdd3165af__227 \
	Vtb_sha256___024root__DepSet_hdd3165af__228 \
	Vtb_sha256___024root__DepSet_hdd3165af__229 \
	Vtb_sha256___024root__DepSet_hdd3165af__230 \
	Vtb_sha256___024root__DepSet_hdd3165af__231 \
	Vtb_sha256___024root__DepSet_hdd3165af__232 \
	Vtb_sha256___024root__DepSet_hdd3165af__233 \
	Vtb_sha256___024root__DepSet_hdd3165af__234 \
	Vtb_sha256___024root__DepSet_hdd3165af__235 \
	Vtb_sha256___024root__DepSet_hdd3165af__236 \
	Vtb_sha256___024root__DepSet_hdd3165af__237 \
	Vtb_sha256___024root__DepSet_hdd3165af__238 \
	Vtb_sha256___024root__DepSet_hdd3165af__239 \
	Vtb_sha256___024root__DepSet_hdd3165af__240 \
	Vtb_sha256___024root__DepSet_hdd3165af__241 \
	Vtb_sha256___024root__DepSet_hdd3165af__242 \
	Vtb_sha256___024root__DepSet_hdd3165af__243 \
	Vtb_sha256___024root__DepSet_hdd3165af__244 \
	Vtb_sha256___024root__DepSet_hdd3165af__245 \
	Vtb_sha256___024root__DepSet_hdd3165af__246 \
	Vtb_sha256___024root__DepSet_hdd3165af__247 \
	Vtb_sha256___024root__DepSet_hdd3165af__248 \
	Vtb_sha256___024root__DepSet_hdd3165af__249 \
	Vtb_sha256___024root__DepSet_hdd3165af__250 \
	Vtb_sha256___024root__DepSet_hdd3165af__251 \
	Vtb_sha256___024root__DepSet_hdd3165af__252 \
	Vtb_sha256___024root__DepSet_hdd3165af__253 \
	Vtb_sha256___024root__DepSet_hdd3165af__254 \
	Vtb_sha256___024root__DepSet_hdd3165af__255 \
	Vtb_sha256___024root__DepSet_hdd3165af__256 \
	Vtb_sha256___024root__DepSet_hdd3165af__257 \
	Vtb_sha256___024root__DepSet_hdd3165af__258 \
	Vtb_sha256___024root__DepSet_hdd3165af__259 \
	Vtb_sha256___024root__DepSet_hdd3165af__260 \
	Vtb_sha256___024root__DepSet_hdd3165af__261 \
	Vtb_sha256___024root__DepSet_hdd3165af__262 \
	Vtb_sha256___024root__DepSet_hdd3165af__263 \
	Vtb_sha256___024root__DepSet_hdd3165af__264 \
	Vtb_sha256___024root__DepSet_hdd3165af__265 \
	Vtb_sha256___024root__DepSet_hdd3165af__266 \
	Vtb_sha256___024root__DepSet_hdd3165af__267 \
	Vtb_sha256___024root__DepSet_hdd3165af__268 \
	Vtb_sha256___024root__DepSet_hdd3165af__269 \
	Vtb_sha256___024root__DepSet_hdd3165af__270 \
	Vtb_sha256___024root__DepSet_hdd3165af__271 \
	Vtb_sha256___024root__DepSet_hdd3165af__272 \
	Vtb_sha256___024root__DepSet_hdd3165af__273 \
	Vtb_sha256___024root__DepSet_hdd3165af__274 \
	Vtb_sha256___024root__DepSet_hdd3165af__275 \
	Vtb_sha256___024root__DepSet_hdd3165af__276 \
	Vtb_sha256___024root__DepSet_hdd3165af__277 \
	Vtb_sha256___024root__DepSet_hdd3165af__278 \
	Vtb_sha256___024root__DepSet_hdd3165af__279 \
	Vtb_sha256___024root__DepSet_hdd3165af__280 \
	Vtb_sha256___024root__DepSet_hdd3165af__281 \
	Vtb_sha256___024root__DepSet_hdd3165af__282 \
	Vtb_sha256___024root__DepSet_hdd3165af__283 \
	Vtb_sha256___024root__DepSet_hdd3165af__284 \
	Vtb_sha256___024root__DepSet_hdd3165af__285 \
	Vtb_sha256___024root__DepSet_hdd3165af__286 \
	Vtb_sha256___024root__DepSet_hdd3165af__287 \
	Vtb_sha256___024root__DepSet_hdd3165af__288 \
	Vtb_sha256___024root__DepSet_hdd3165af__289 \
	Vtb_sha256___024root__DepSet_hdd3165af__290 \
	Vtb_sha256___024root__DepSet_hdd3165af__291 \
	Vtb_sha256___024root__DepSet_hdd3165af__292 \
	Vtb_sha256___024root__DepSet_hdd3165af__293 \
	Vtb_sha256___024root__DepSet_hdd3165af__294 \
	Vtb_sha256___024root__DepSet_hdd3165af__295 \
	Vtb_sha256___024root__DepSet_hdd3165af__296 \
	Vtb_sha256___024root__DepSet_hdd3165af__297 \
	Vtb_sha256___024root__DepSet_hdd3165af__298 \
	Vtb_sha256___024root__DepSet_hdd3165af__299 \
	Vtb_sha256___024root__DepSet_hdd3165af__300 \
	Vtb_sha256___024root__DepSet_hdd3165af__301 \
	Vtb_sha256___024root__DepSet_hdd3165af__302 \
	Vtb_sha256___024root__DepSet_hdd3165af__303 \
	Vtb_sha256___024root__DepSet_hdd3165af__304 \
	Vtb_sha256___024root__DepSet_hdd3165af__305 \
	Vtb_sha256___024root__DepSet_hdd3165af__306 \
	Vtb_sha256___024root__DepSet_hdd3165af__307 \
	Vtb_sha256___024root__DepSet_hdd3165af__308 \
	Vtb_sha256___024root__DepSet_hdd3165af__309 \
	Vtb_sha256___024root__DepSet_hdd3165af__310 \
	Vtb_sha256___024root__DepSet_hdd3165af__311 \
	Vtb_sha256___024root__DepSet_hdd3165af__312 \
	Vtb_sha256___024root__DepSet_hdd3165af__313 \
	Vtb_sha256___024root__DepSet_hdd3165af__314 \
	Vtb_sha256___024root__DepSet_hdd3165af__315 \
	Vtb_sha256___024root__DepSet_hdd3165af__316 \
	Vtb_sha256___024root__DepSet_hdd3165af__317 \
	Vtb_sha256___024root__DepSet_hdd3165af__318 \
	Vtb_sha256___024root__DepSet_hdd3165af__319 \
	Vtb_sha256___024root__DepSet_hdd3165af__320 \
	Vtb_sha256___024root__DepSet_hdd3165af__321 \
	Vtb_sha256___024root__DepSet_hdd3165af__322 \
	Vtb_sha256___024root__DepSet_hdd3165af__323 \
	Vtb_sha256___024root__DepSet_hdd3165af__324 \
	Vtb_sha256___024root__DepSet_hdd3165af__325 \
	Vtb_sha256___024root__DepSet_hdd3165af__326 \
	Vtb_sha256___024root__DepSet_hdd3165af__327 \
	Vtb_sha256__main \

# Generated module classes, non-fast-path, compile with low/medium optimization
VM_CLASSES_SLOW += \
	Vtb_sha256__ConstPool_0 \
	Vtb_sha256___024root__Slow \
	Vtb_sha256___024root__DepSet_h22064f5c__0__Slow \
	Vtb_sha256___024root__DepSet_hdd3165af__0__Slow \
	Vtb_sha256___024root__DepSet_hdd3165af__1__Slow \
	Vtb_sha256___024root__DepSet_hdd3165af__2__Slow \

# Generated support classes, fast-path, compile with highest optimization
VM_SUPPORT_FAST += \

# Generated support classes, non-fast-path, compile with low/medium optimization
VM_SUPPORT_SLOW += \
	Vtb_sha256__Syms \

# Global classes, need linked once per executable, fast-path, compile with highest optimization
VM_GLOBAL_FAST += \
	verilated \
	verilated_timing \
	verilated_threads \

# Global classes, need linked once per executable, non-fast-path, compile with low/medium optimization
VM_GLOBAL_SLOW += \


# Verilated -*- Makefile -*-
