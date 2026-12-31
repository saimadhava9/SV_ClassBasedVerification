# SystemVerilog Class-Based Verification

I used **Cadence Xcelium** to simulate three self-checking SystemVerilog projects. They demonstrate how to verify combinational logic, model a counter's previous state, and distinguish synchronous from asynchronous reset. Each project uses a generator, driver, monitor, and scoreboard built with SystemVerilog classes, mailboxes, and a virtual interface.

| Project | Design under test (DUT) | Stimulus per run | Waveform |
| --- | --- | ---: | --- |
| [8-bit ripple-carry adder](SV_Adder/) | Two 8-bit operands and a carry-in | 50 randomized additions | `wave.vcd` |
| [Asynchronous-reset counter](SV_Async_Counter/) | 4-bit up/down counter, 2–14 inclusive | 150 iterations and two reset intervals | `dump.vcd` |
| [Synchronous-reset counter](SV_Syn_Counter/) | 4-bit up/down counter, 1–10 inclusive | 150 iterations with randomized reset | `dump.vcd` |

> **Verification note:** The synchronous RTL implements 1–10. Its stimulus and reference model still need two adjustments at the range boundaries. See [Synchronous counter checks](#synchronous-counter-checks) before interpreting a failure.

[Run a project](#run-a-project) · [Verification architecture](#verification-architecture) · [Adder](#1-8-bit-ripple-carry-adder) · [Asynchronous reset](#2-updown-counter-with-asynchronous-reset) · [Synchronous reset](#3-updown-counter-with-synchronous-reset) · [Review results](#review-results)

## Run a project

### Cadence Xcelium

Use a shell with Cadence Xcelium configured and a license that supports SystemVerilog class-based verification. Run `xrun -version` to check that the simulator is on your path.

Start each example from the repository root. Run one project at a time because the folders reuse module and class names. Each `xrun` command compiles, elaborates, and runs the selected testbench. The default timescale is 1 ns / 100 ps.

**8-bit ripple-carry adder**

```sh
cd SV_Adder
xrun -sv -timescale 1ns/100ps -top testbench -svseed 42 testbench.sv
```

**Asynchronous-reset up/down counter (2–14)**

```sh
cd SV_Async_Counter
xrun -sv -timescale 1ns/100ps -top testbench -svseed 42 counter.sv testbench.sv
```

**Synchronous-reset up/down counter (1–10)**

```sh
cd SV_Syn_Counter
xrun -sv -timescale 1ns/100ps -top testbench -svseed 42 counter.sv testbench.sv
```

The adder's `testbench.sv` already includes `adder.sv`. Both counters require `counter.sv` on the command line. The testbench includes the remaining files through `test.sv` and `environment.sv`. Compiling every `*.sv` file separately can duplicate definitions or leave classes without a visible `transaction` type.

### Reproduce a test and inspect waveforms

- **Repeat a run.** Keep `-svseed 42` with the same source files and simulator version to replay the stimulus. Replace 42 with another integer to try a different sequence. Record the seed with any failure.
- **Review the transcript.** Open `xrun.log` in the project directory. Find the first failed comparison, then check the [final totals](#review-results).
- **Debug in SimVision.** On a graphical Xcelium installation, add `-gui -access +rwc` to the command. Select the DUT under `testbench.dut`, add its ports to the waveform window, and run the simulation. For a counter, display `data_in` and `data_out` in unsigned decimal to see the wrap points.

For example, from `SV_Async_Counter`, launch the same seed in SimVision with this command.

```sh
xrun -sv -timescale 1ns/100ps -top testbench -svseed 42 -gui -access +rwc counter.sv testbench.sv
```

### EDA Playground

1. Select **SystemVerilog** and **Cadence Xcelium**. If prompted, set the top module to `testbench`.
2. Paste the project's `testbench.sv` into **Testbench**. Add the included files as separate tabs using their exact filenames, including `scoreboad.sv`.
3. For either counter, paste the contents of `counter.sv` into **Design**. For the adder, put `adder.sv` in its own tab and leave a comment in **Design** because the testbench already includes the adder.
4. If the simulator needs a default timescale, add `-timescale 1ns/100ps` to the compile options. Select **Open EPWave after run** to view the VCD when available.
5. Click **Run** and check the last scoreboard summary. The adder requests `wave.vcd` and the counters request `dump.vcd`.

## Verification architecture

The **DUT** is the hardware being tested. A **transaction** is a SystemVerilog object containing one set of inputs and space for the observed outputs. Two mailboxes connect the classes.

```text
Generator  -- gen2drv -->  Driver  -->  Interface  -->  DUT
                                            ^           |
                                            +-----------+
                                            |
                                         Monitor  -- mon2sb -->  Scoreboard
```

| File | Responsibility |
| --- | --- |
| `testbench.sv` | Instantiates the interface, DUT, and test program. Starts waveform capture and generates the counter clock. |
| `test.sv` | Constructs the environment with the interface handle and calls `env.run()`. |
| `environment.sv` | Creates the mailboxes and components. Controls the number of iterations and the order of execution. |
| `transaction.sv` | Defines randomized fields, constraints, observed outputs, and display methods. |
| `generator.sv` | Creates a transaction, randomizes the inputs, and puts it into `gen2drv`. |
| `driver.sv` | Retrieves the transaction and drives the DUT through a virtual interface. |
| `interface.sv` | Groups the signals connecting the DUT and the verification classes. The counter interfaces also declare a driver clocking block. |
| `monitor.sv` | Captures DUT inputs and outputs in a fresh transaction and puts it into `mon2sb`. |
| `scoreboad.sv` | Implements the `scoreboard` class. Calculates expected results, compares them with observed outputs, and records passes and failures. |

The adder and asynchronous-reset environments call the four components sequentially in each iteration. The synchronous-reset environment uses `fork...join` inside each iteration. Its four tasks run concurrently, and the environment waits for all four to finish before starting the next iteration.

## 1. 8-bit ripple-carry adder

[RTL](SV_Adder/adder.sv) · [Testbench](SV_Adder/testbench.sv) · [Scoreboard](SV_Adder/scoreboad.sv)

The adder accepts two unsigned 8-bit operands, `a` and `b`, and a 1-bit carry-in, `c_in`. The interface calls the carry-in `c`. The outputs are an 8-bit `sum` and a 1-bit `carry`. The circuit is combinational and needs no clock or reset.

A generate loop builds eight full-adder stages. The first stage receives `result[0] = c_in`. Each stage computes a sum bit using XOR and passes a carry to the next stage. The final carry is `result[8]`.

```systemverilog
sum[i] = a[i] ^ b[i] ^ result[i];
result[i+1] = (a[i] & b[i]) | (a[i] & result[i]) | (b[i] & result[i]);
```

The monitor waits one time unit after the driver applies the inputs. The scoreboard computes a **9-bit** arithmetic result, then compares the lower eight bits with `sum` and the high bit with `carry`.

| A | B | Carry-in | Sum | Carry-out | Why it matters |
| ---: | ---: | ---: | ---: | ---: | --- |
| 0 | 0 | 0 | 0 | 0 | Zero inputs |
| 15 | 1 | 0 | 16 | 0 | Carry propagates across four bits |
| 255 | 0 | 1 | 0 | 1 | Carry propagates through all eight stages |
| 255 | 255 | 1 | 255 | 1 | Maximum result, 511 |

These examples are useful waveform checks. The built-in test randomizes 50 vectors, so any particular row may be absent from a run.

## Counter behavior shared by both projects

Both counters use a 4-bit state register. The asynchronous project has 13 legal states (2–14), and the synchronous project has 10 (1–10). The clock toggles every 5 ns, giving a 10 ns period. The following table lists operations in priority order.

| Priority | Condition | Effect on `data_out` |
| ---: | --- | --- |
| 1 | `reset_n == 0` | Reset to the lower bound (2 asynchronous, 1 synchronous) at the applicable reset event. |
| 2 | `load == 1` | Copy `data_in` at the next rising clock edge. |
| 3 | `up_down == 1` | Increment on the rising edge. Wrap 14 → 2 (asynchronous) or 10 → 1 (synchronous). |
| 4 | `up_down == 0` | Decrement on the rising edge. Wrap 2 → 14 (asynchronous) or 1 → 10 (synchronous). |

Both projects weight `load` 120:30 in favor of counting. This gives an 80% chance of counting and a 20% chance of loading per random draw. The RTL accepts any 4-bit load value directly. The range therefore depends on legal stimulus.

## 2. Up/down counter with asynchronous reset

[RTL](SV_Async_Counter/counter.sv) · [Reset stimulus](SV_Async_Counter/testbench.sv) · [Driver](SV_Async_Counter/driver.sv) · [Monitor](SV_Async_Counter/monitor.sv)

The counter reacts to `posedge clock` or `negedge reset_n`. Asserting reset forces the output to 2 without waiting for a clock edge. Releasing reset leaves the count at 2 until the next rising edge applies a load or count operation.

The top-level testbench drives reset. It starts low, releases at 10 ns, asserts again at 1252 ns, and releases at 1289 ns. The second assertion falls between rising edges at 1245 and 1255 ns.

**How to check asynchronous reset in the waveform**

1. Add `clk`, `reset_n`, `load`, `up_down`, `data_in`, and `data_out` to the viewer. Display the data buses in unsigned decimal.
2. Zoom to 1245–1255 ns. Check the value immediately before 1252 ns.
3. At 1252 ns, `data_out` should settle to 2 in the same simulation time step. If it was already 2, repeat with a known non-2 value before reset.
4. Confirm that the output stays at 2 on the 1255 ns rising edge while reset is low.

The driver waits for the clock or reset event and schedules its next inputs with nonblocking assignments. The monitor samples when the environment calls it. Inspect the waveform between clock edges to verify the timing of reset independently of the scoreboard total.

## 3. Up/down counter with synchronous reset

[RTL](SV_Syn_Counter/counter.sv) · [Interface](SV_Syn_Counter/interface.sv) · [Transaction](SV_Syn_Counter/transaction.sv) · [Scoreboard](SV_Syn_Counter/scoreboad.sv)

The counter evaluates `reset_n` only at `posedge clock`. An active reset sets the count to **1**. Counting up follows `1 → 2 → … → 10 → 1`. Counting down follows `10 → 9 → … → 1 → 10`. The driver uses the `driver_d` clocking block through the `drv` modport. The monitor waits for a rising clock edge. The generator weights reset assertion at 15 out of 150, or 10% per draw.

To compare reset timing from the same initial value, suppose both counters hold 9. Pull `reset_n` low at 12 ns and release it at 14 ns, between rising edges at 5 and 15 ns.

| Time | Asynchronous output | Synchronous output |
| --- | ---: | ---: |
| Before 12 ns | 9 | 9 |
| After reset asserts at 12 ns | 2 | 9 |
| After reset releases at 14 ns | 2 | 9 |
| After 15 ns, counting up with load disabled | 3 | 10 |

This short pulse demonstrates the difference between the two designs. It is a directed example for comparison. The synchronous project's randomized driver updates signals through its clocking block.

### Synchronous counter checks

The RTL resets and wraps at the intended limits. Two details in the verification code can affect the results.

1. **Load stimulus.** The [transaction constraint](SV_Syn_Counter/transaction.sv) currently selects 2–14. This excludes 1 and allows 11–14. Because the DUT loads the input directly, these values can take it outside its specified range. For legal-load tests, use `data_in inside {[1:10]};`.
2. **Scoreboard wraparound.** The [scoreboard](SV_Syn_Counter/scoreboad.sv) increments or decrements before checking whether it reached 10 or 1. This skips both endpoints during normal counting. Compare the previous count with the boundary before updating the expected value.

| Previous count | Direction | Expected RTL output | Current scoreboard prediction |
| ---: | --- | ---: | ---: |
| 9 | Up | 10 | 1 |
| 10 | Up | 1 | 11 |
| 2 | Down | 1 | 10 |
| 1 | Down | 10 | 0 |

For an independent reference model, keep the existing reset and load branches and use these expressions for the two count branches. The checks use the previous expected value.

```systemverilog
else if (trans.up_down)
    data = (data == 4'd10) ? 4'd1 : data + 4'd1;
else
    data = (data == 4'd1) ? 4'd10 : data - 4'd1;
```

For a directed check, load 9 and count up twice. Expect `9 → 10 → 1`. Next, load 2 and count down twice. Expect `2 → 1 → 10`. Also check that reset overrides load at a rising edge.

## Review results

Read the **last** summary in the transcript. The scoreboard prints running totals, and a mismatch can still end with a normal simulator exit.

| Project | Expected final totals for a passing run |
| --- | --- |
| Adder | `RESULT: passed=50 failed=0` |
| Asynchronous-reset counter | `Total test PASS = 150, Total test FAIL = 0` |
| Synchronous-reset counter | `Total PASS = 150, FAIL = 0` |

The generator prints transactions before the monitor samples the DUT. Inspect the monitor or scoreboard record for actual outputs. If the result looks one cycle behind, compare the values present **before** the rising edge with the output **after** the nonblocking update. The synchronous driver uses zero output skew on the rising edge, so a newly driven value applies to the following count operation.

### Checks performed on this revision

| Check | Result |
| --- | --- |
| Slang compilation and elaboration | All three `testbench` tops passed with `--timescale 1ns/100ps`. |
| Adder RTL simulation | All 131,072 combinations of `a`, `b`, and `c_in` matched the 9-bit arithmetic reference. |
| Counter RTL simulations | Both passed every legal load (2–14 asynchronous, 1–10 synchronous), up and down from each loaded state, both wraps, reset priority, reset release, and a reset assertion between clock edges. |

The table records independent checks with Slang and Icarus Verilog. For the class-based results, check the final scoreboard summary in the Xcelium transcript. To repeat the compile check, run `slang --timescale 1ns/100ps --top testbench testbench.sv` in the adder folder or `slang --timescale 1ns/100ps --top testbench counter.sv testbench.sv` in either counter folder.

### Troubleshooting

| Symptom | What to check |
| --- | --- |
| Duplicate module or class | Start a fresh build for each directory. Both counters define `counter` and all projects reuse class names. Compile only the files listed in the run commands. |
| Missing scoreboard file | The source filename is `scoreboad.sv` in all three directories. The class name is `scoreboard`. |
| Missing timescale | Supply the default timescale shown above. Each counter RTL declares its own timescale, while the included testbench files rely on a default. |
| Interface signals missing in the waveform | Use `-gui -access +rwc` and add the DUT ports in SimVision. In a VCD viewer, check the filename and the scope selected by `$dumpvars`. |
| Synchronous failures near 1 or 10 | Compare the expected and actual counts using the [boundary examples](#synchronous-counter-checks). |
