# Spec: axi_lite_to_apb

DUT: PULP `axi_lite_to_apb_intf` (`dut/axi_lite_to_apb.sv`, `axi` commit `5210dd43`, `common_cells` commit `db427693`).
A bridge with one AXI4-Lite slave port and one APB4 master port that serves several APB slaves.

PULP has no separate specification for this module. Each section names its source:

- **[DUT]**: comments and port list in `axi_lite_to_apb.sv`
- **[AXI]**: Arm AMBA AXI protocol specification (AXI4-Lite)
- **[APB]**: Arm AMBA APB protocol specification (APB4)
- **[CFG]**: choice made for this project

### S1: Configuration [CFG]

| Parameter | Value |
|---|---|
| `NoApbSlaves` | 2 |
| `NoRules` | 2 |
| `AddrWidth`, `DataWidth` | 32 |
| `PipelineRequest`, `PipelineResponse` | 0 |

| Slave | Start (included) | End (not included) |
|---|---|---|
| 0 | `0x0000_0000` | `0x0000_1000` |
| 1 | `0x0000_1000` | `0x0000_2000` |

All other addresses are unmapped.

### S2: Ports [DUT]

Directions are from the DUT's point of view.

| Signal | Dir | Description |
|---|---|---|
| `clk_i` | in | Clock, shared by both sides |
| `rst_ni` | in | Asynchronous, active-low reset |
| `slv` | – | AXI4-Lite slave port (`AXI_LITE` interface: AW, W, B, AR, R channels) |
| `paddr_o[31:0]` | out | APB address, shared by all slaves |
| `pprot_o[2:0]` | out | APB protection bits |
| `pselx_o[1:0]` | out | One select bit per slave |
| `penable_o`, `pwrite_o` | out | APB control |
| `pwdata_o[31:0]`, `pstrb_o[3:0]` | out | APB write data and byte strobes |
| `pready_i[1:0]`, `pslverr_i[1:0]` | in | Ready and error, one bit per slave |
| `prdata_i[1:0][31:0]` | in | Read data, one word per slave |
| `addr_map_i` | in | Address map (S1) |

If no `pselx_o` bit is high, the other APB outputs may have any value.

### S3: AXI4-Lite handshake [AXI]

- A transfer happens on a channel at the rising clock edge where `VALID` and `READY` are both high.
- Once `VALID` is high, it stays high and the channel payload stays stable until the handshake.
- The master must not wait for `READY` before it raises `VALID`. The slave may wait for `VALID` before it raises `READY`.
- AW and W are independent: either one can arrive first, or both together.
- `VALID` signals are low during reset.

### S4: Write [AXI] [DUT]

- A write needs both its AW and its W transfer. The APB transfer starts only after both are available.
- One mapped write produces one APB write (`PWRITE = 1`) with the same data, strobes and protection bits.
- Each write gets exactly one B response, after its APB transfer has completed.
- B responses are returned in the order of the writes.

### S5: Read [AXI] [DUT]

- One mapped read produces one APB read (`PWRITE = 0`) with the same protection bits. `PSTRB` is `0` during reads.
- Each read gets exactly one R response, carrying the `PRDATA` of the selected slave.
- R responses are returned in the order of the reads.

### S6: Address [DUT]

- The address selects the slave through the address map (S1).
- `PADDR` is the AXI address aligned down to 4 bytes. For example, AXI address `0x1006` gives `PADDR = 0x1004`.
- The address is not made relative to the slave: slave 1 sees `0x1000`, not `0x0000`.

### S7: Simultaneous read and write [AXI] [APB]

- APB carries one transfer at a time, so pending reads and writes are serialized.
- AXI defines no order between a read and a write that are pending together. Either one may go first.
- Neither direction may be blocked forever by the other.

### S8: APB transfer [APB]

- Setup phase: `PSEL = 1`, `PENABLE = 0`, exactly one cycle.
- Access phase: `PSEL = 1`, `PENABLE = 1`, until `PREADY` is high. The slave may add any number of wait states.
- `PADDR`, `PWRITE`, `PWDATA`, `PSTRB`, `PPROT` and `PSEL` stay stable from setup until the end of the transfer.
- At most one `PSEL` bit is high at a time.
- `PRDATA` and `PSLVERR` are valid only in the cycle where `PSEL`, `PENABLE` and `PREADY` are all high.

### S9: Responses [DUT]

| Case | `BRESP` / `RRESP` | APB transfer |
|---|---|---|
| Mapped address, `PSLVERR = 0` | `OKAY` (`2'b00`) | Yes |
| Mapped address, `PSLVERR = 1` | `SLVERR` (`2'b10`) | Yes |
| Unmapped address | `DECERR` (`2'b11`) | No |

`RDATA` is not specified for a `DECERR` read.

### S10: Open questions

Not answered by the sources above. In a real project these go to the designer.

1. What happens on a write with `WSTRB = 0`? Is there an APB transfer, and which response is returned?
2. Is there a latency or throughput requirement?
3. How many requests can the bridge accept before the first response is taken?
4. What happens to a transfer that is in progress when reset is asserted?
