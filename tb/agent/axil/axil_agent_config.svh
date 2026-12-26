class axil_agent_config extends uvm_object;
  `uvm_object_utils(axil_agent_config)
  local virtual axil_if vif;
  local uvm_active_passive_enum is_active = UVM_ACTIVE;

  function new(string name = "axil_agent_config");
    super.new(name);
  endfunction

  //is_active

  function void set_is_active(uvm_active_passive_enum value);
    is_active = value;
  endfunction

  function uvm_active_passive_enum get_is_active();
    return is_active;
  endfunction

  //vif

  function void set_vif(virtual axil_if vif);
    if (this.vif != null) `uvm_fatal("axil_agent_config", "Tried to set vif that is not null")
    this.vif = vif;
  endfunction

  function virtual axil_if get_vif();
    if (vif == null) `uvm_fatal("axil_agent_config", "vif has not been set yet")
    return vif;
  endfunction


endclass
