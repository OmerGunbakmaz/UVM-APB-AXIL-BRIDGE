# Verification Plan: axi_lite_to_apb

DUT: PULP `axi_lite_to_apb_intf` (`dut/axi_lite_to_apb.sv`, `axi` commit `5210dd43`).
Spec: [spec.md](spec.md). Features below refer to spec items as `S1`, `S2`, ...

Testbench: UVM 1.2. AXI-Lite master agent (active), two instances of a reactive APB slave agent (one per slave), scoreboard, functional coverage, and SVA in the interfaces.

## 1. Features

| ID | Feature | Spec | How it is checked | Coverage | Test(s) |
|---|---|---|---|---|---|
| F1 | Write to a mapped address | S4 | Scoreboard: every AXI write appears once on APB with the same data, strobes and protection bits, and gets one B response | access = write, `WSTRB` | smoke, random |
| F2 | Read from a mapped address | S5 | Scoreboard: every AXI read appears once on APB, and `RDATA` equals the `PRDATA` given by the slave | access = read | smoke, random |
| F3 | Address decode and alignment | S1, S6 | Scoreboard computes the expected slave and the aligned `PADDR` from the address map, compares with the slave ID and address seen by the APB monitor | address region, unaligned address | error, random |
| F4 | Unmapped address | S9 | Scoreboard: response is `DECERR` and no APB transfer is seen; `RDATA` is not compared | region = unmapped × access | error, random |
| F5 | Slave error | S9 | Scoreboard: `PSLVERR = 1` gives `SLVERR`, `PSLVERR = 0` gives `OKAY`, on the right transaction | response × access × slave | error, random |
| F6 | Response comes from the selected slave | S5, S9 | The slave that is not selected drives random `PRDATA`, `PREADY` and `PSLVERR`; the scoreboard compares with the selected slave only | slave 0 and slave 1 both accessed | all |
| F7 | AW and W arrive in any order | S3, S4 | Scoreboard pairs the n-th AW with the n-th W | AW first, W first, same cycle | random |
| F8 | Read and write pending together | S7 | Scoreboard keeps separate read and write queues and expects no order between them; both queues must be empty at the end of the test | read and write pending together | random |
| F9 | Late `BREADY` / `RREADY` | S3 | SVA: response stays valid and stable until the handshake. Scoreboard: no response is lost or repeated | ready delay | random |
| F10 | APB protocol and wait states | S8 | SVA in `apb_if`; at most one `PSEL` high (SVA in `tb_top`) | number of wait states | all |
| F11 | AXI-Lite protocol | S3 | SVA in `axil_if`: `VALID` and payload stable until `READY`, no `X` on `VALID` / `READY` after reset | Assertion pass | all |
| F12 | Write with `WSTRB = 0` | S10 | Behavior is not specified: run it in a directed test and document the result | `WSTRB = 0` | error |

A test fails on any `UVM_ERROR`, on an assertion failure, or on a timeout.

## 2. Coverage model

### `axil_coverage` (sampled from the AXI-Lite monitor)

| Coverpoint | Bins |
|---|---|
| access | write, read |
| address region | slave 0, slave 1, unmapped |
| boundary address | `0x0000`, `0x0FFC`, `0x1000`, `0x1FFC`, `0x2000` |
| address alignment | aligned, unaligned |
| response | `OKAY`, `SLVERR`, `DECERR` |
| `WSTRB` | none, one byte, partial, all |
| AW / W order | AW first, W first, same cycle |
| `BREADY` / `RREADY` delay | 0, 1–3, 4+ cycles |
| read and write pending together | yes |
| Cross | access × region × response (impossible combinations ignored) |

### `apb_coverage` (sampled from the APB monitors)

| Coverpoint | Bins |
|---|---|
| slave | 0, 1 |
| access | write, read |
| wait states | 0, 1–3, 4+ |
| `PSLVERR` | 0, 1 |
| Cross | slave × access × `PSLVERR`, slave × wait states |

### Known coverage holes

- Exact boundary addresses and `WSTRB = 0` are hit only by `axil_error_test`; AW / W order and pending read + write only by `axil_random_test`. No single test reaches 100%, the results have to be merged.
- `BREADY` / `RREADY` rise only after the request handshake, so "ready long before valid" is not covered (driver limitation).
- The driver has at most one outstanding write and one outstanding read, so back-to-back requests in the same direction before the response are not covered.

## 3. Test list

| Test | Description | Features |
|---|---|---|
| `axil_smoke_test` | One write and one read to each slave, no delays, no errors | F1, F2 |
| `axil_error_test` | Boundary, unaligned and unmapped addresses; three writes in a row with `PSLVERR` only on the second, the same for reads; `WSTRB = 0` | F3, F4, F5, F12 |
| `axil_random_test` | Many random reads and writes running in parallel, with random delays, wait states and errors | F1–F5, F7–F9 |

F6, F10 and F11 are active in all tests.

### Bug injection

To show that the testbench can find bugs, `tb_top` can connect the DUT in a wrong way. From the outside this looks like a DUT bug, and the DUT stays unmodified. Each bug is enabled with a compile option, and at least one test must fail for each.

| Compile option | Looks like | Expected to be caught by |
|---|---|---|
| `+define+BUG_PSLVERR` | `PSLVERR` is ignored, response is always `OKAY` | Scoreboard (F5) |
| `+define+BUG_PRDATA` | `PRDATA` is always taken from slave 0 | Scoreboard (F6) |
| `+define+BUG_PADDR` | `PADDR` changes during a wait state | SVA (F10) |

## 4. Out of scope

- `PipelineRequest = 1`, `PipelineResponse = 1`, more than two slaves, other data widths.
- Overlapping address rules, address map changing at run time.
- `common_cells` modules on their own.
- Reset during a transfer.
- Latency and throughput.
- Protocol violations by the AXI-Lite master.

## 5. Open questions

See [spec.md](spec.md), section S10.

Observed for F12 (`WSTRB = 0`) in `axil_error_test`: the bridge returns `OKAY` and makes no APB transfer. It does the same for an unmapped address, where any other write gets `DECERR`. Whether this is intended is a question for the designer; the scoreboard reports these writes but does not check them.
