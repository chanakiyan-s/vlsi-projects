`ifndef MINI_UVM_MACROS_SVH
`define MINI_UVM_MACROS_SVH

// Factory registration. Real UVM: `uvm_component_utils and `uvm_object_utils.
`define mu_component_utils(T) \
  typedef mu_component_registry #(T, `"T`") type_id; \
  virtual function string get_type_name(); return `"T`"; endfunction

`define mu_object_utils(T) \
  typedef mu_object_registry #(T, `"T`") type_id; \
  virtual function string get_type_name(); return `"T`"; endfunction

// Reporting. The message text is only built if it will be printed.
`define mu_info(ID, MSG, VERB) \
  begin if (mu_report::enabled(VERB)) mu_report::info(ID, get_full_name(), MSG); end
`define mu_warning(ID, MSG) \
  begin mu_report::warning(ID, get_full_name(), MSG); end
`define mu_error(ID, MSG) \
  begin mu_report::error(ID, get_full_name(), MSG); end
`define mu_fatal(ID, MSG) \
  begin mu_report::fatal(ID, get_full_name(), MSG); end

`endif
