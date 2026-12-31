# UVM AXI4-Lite to APB Bridge Verification

UVM testbench for the PULP [`axi_lite_to_apb`](https://github.com/pulp-platform/axi) bridge with two APB slaves.

> This is a supervised internship learning project that will be presented.

An AXI4-Lite master agent sends reads and writes, two instances of a reactive APB slave agent answer them, and the scoreboard compares both ends of the bridge.

**Run it online:** [EDA Playground](https://www.edaplayground.com/x/SeQf) (Cadence Xcelium, UVM 1.2)<br>
Select a test with `+UVM_TESTNAME=<test>` in Run options, add `-coverage U -covoverwrite` for coverage.

Documents: [spec.md](spec.md) (DUT behavior), [vplan.md](vplan.md) (features, coverage, out of scope). Both documents and part of the testbench were prepared with the help of an AI assistant (Claude).

## Architecture

![Testbench architecture](docs/architecture.svg)

## Design notes

- **Reactive slaves:** the APB driver waits for `PSEL`, then answers with the wait states, `PRDATA` and `PSLVERR` chosen by the slave sequence. A slave that is not selected drives random values, which the DUT must ignore.
- **Scoreboard** has no memory model: each AXI access is compared with its own APB transfer. Reads and writes have separate queues, because the bridge may reorder them. The expected slave is computed from the address map and compared with the slave that was really selected.
- **AXI driver** runs reads and writes in parallel threads, so both can be pending at the same time. It sets `item.done` when the response is taken, and the sequences wait for it.
- **Tests** share one base test; each test picks its main sequence with a factory override.

## Assertions

| Where | Count | What they check |
|---|---|---|
| `axil_if` | 11 | On all five channels `VALID` is held and the payload is stable until `READY`; no `X` on `VALID` / `READY` |
| `apb_if` | 10 | Access phase follows setup, request signals are stable during the access phase, `PSEL` is held until `PREADY`, no `X` on control signals and valid data |
| `tb_top` | 2 | At most one `PSEL` is high, `PENABLE` is never high without a `PSEL` |

Assertion failures are not counted in `UVM_ERROR`, so the log has to be checked for them too.

## Results

| Test | What it does |
|---|---|
| axil_smoke_test | One write and one read to each slave, no wait states, no errors |
| axil_error_test | Slave errors, boundary, unaligned and unmapped addresses, `WSTRB = 0` |
| axil_random_test | 500 random reads and writes in parallel, with random delays, wait states and slave errors |

| Test | Compared with APB | `DECERR` | Errors | AXI-Lite coverage | APB coverage |
|---|---|---|---|---|---|
| axil_smoke_test | 4 | 0 | 0 | 38.2% | 61.1% |
| axil_error_test | 30 | 10 | 0 | 75.0% | 100% |
| axil_random_test (seed 1) | 435 | 65 | 0 | 87.5% | 100% |

Coverage numbers are per test, not merged. Known coverage holes are listed in [vplan.md](vplan.md).

**Finding:** a write with `WSTRB = 0` gets `OKAY` without any APB transfer, even at an unmapped address where other writes get `DECERR`. The sources do not specify this case, so it is listed as an open question.

## Bug injection

`tb_top` can connect the DUT in a wrong way, so that it looks like a DUT bug while the RTL stays unmodified. Add one define to Compile options and run `axil_error_test`.

| Define | Looks like | Expected to be caught by |
|---|---|---|
| `BUG_PSLVERR` | `PSLVERR` is ignored | scoreboard, `resp` |
| `BUG_PRDATA` | `PRDATA` is always taken from slave 0 | scoreboard, `rdata` |
| `BUG_PADDR` | `PADDR` changes during a wait state | assertion in `apb_if` |

## DUT source

The RTL in `dut/` is unmodified. On EDA Playground only the `include` paths were changed, because the files are not in folders there.

| Repository | Commit | License |
|---|---|---|
| [pulp-platform/axi](https://github.com/pulp-platform/axi) | `5210dd43453c63c596d5bad32c4e751dec1396e3` | [LICENSE.axi](dut/LICENSE.axi) |
| [pulp-platform/common_cells](https://github.com/pulp-platform/common_cells) | `db42769334b4589b4b3fc671b34513bdb98be565` | [LICENSE.common_cells](dut/LICENSE.common_cells) |
