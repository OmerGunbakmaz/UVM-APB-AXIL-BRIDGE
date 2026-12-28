class apb_agent_config extends uvm_object;
  `uvm_object_utils(apb_agent_config)
  local virtual apb_if vif;
  local uvm_active_passive_enum is_active = UVM_ACTIVE;
  local int unsigned slave_id;

  function new(string name = "apb_agent_config");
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

  function void set_vif(virtual apb_if vif);
    if (this.vif != null) `uvm_fatal("apb_agent_config", "Tried to set vif that is not null")
    this.vif = vif;
  endfunction

  function virtual apb_if get_vif();
    if (vif == null) `uvm_fatal("apb_agent_config", "vif has not been set yet")
    return vif;
  endfunction

  //id

  function void set_id(int unsigned id);
    slave_id = id;
  endfunction

  function int unsigned get_id();
    return slave_id;
  endfunction



endclass
