# Verilog by Building — Source Code

Companion code for **"Verilog by Building: Counter, Debouncer, and a
Traffic-Light FSM"**, a short hands-on starter guide by Ren Takamine.

Three small but complete designs, simulated with the free, open-source
[Icarus Verilog](https://steveicarus.github.io/iverilog/) — no FPGA board
required. Every project ships with a self-checking testbench that prints
PASS or FAIL, so you never have to eyeball a waveform and hope.

<!-- BOOK-LINK: replace the placeholder below with the Gumroad URL once the book is published -->
> 📘 **The book:** _Verilog by Building_ (PDF, 25 pages, $9) — link to be added
> once published. This repository contains all the code from the book; the
> book adds the specifications, design walkthroughs, waveform guides,
> common-mistake sections, and exercises.

## What's inside

| File | Chapter | What it is |
| --- | --- | --- |
| `counter.v` | 2 | Parameterized up-counter with enable, synchronous reset, and a one-cycle `tick` pulse on wrap-around |
| `tb_counter.v` | 2 | Self-checking testbench: reset, counting, tick, wrap, enable hold, mid-count reset |
| `debouncer.v` | 3 | Button debouncer done properly: two-flop synchronizer, stability counter, clean rise/fall edge pulses |
| `tb_debouncer.v` | 3 | Testbench that models a real bouncy button and proves glitches are rejected |
| `traffic_light.v` | 4 | Two-road traffic-light controller as a Moore FSM, including all-red clearance states |
| `tick_gen.v` | 4 | Clock divider that emits a one-cycle pulse (e.g. 50 MHz in, 1 Hz tick out) |
| `tb_traffic_light.v` | 4 | Testbench that checks a safety invariant every cycle: both roads are never non-red at once |

## Run the simulations

You need Icarus Verilog (`iverilog` + `vvp`). Then, from this directory:

```sh
# Chapter 2 — counter
iverilog -o tb_counter.vvp counter.v tb_counter.v && vvp tb_counter.vvp

# Chapter 3 — debouncer
iverilog -o tb_debouncer.vvp debouncer.v tb_debouncer.v && vvp tb_debouncer.vvp

# Chapter 4 — traffic light
iverilog -o tb_traffic_light.vvp traffic_light.v tick_gen.v tb_traffic_light.v && vvp tb_traffic_light.vvp
```

Each testbench prints `PASS` when everything checks out. All listings were
compiled and simulated with Icarus Verilog 12.0.

Want waveforms? Add `$dumpfile`/`$dumpvars` to a testbench (or uncomment them
if present), re-run, and open the `.vcd` file in
[GTKWave](https://gtkwave.sourceforge.net/).

## Who this is for

- Students meeting Verilog/FPGA in a course and wanting working examples
- Hobbyists and software engineers curious about hardware description
- Anyone who wants to learn before spending money on a development board

## License

MIT — see [LICENSE](LICENSE). Use the code freely in your own projects,
including commercial ones.
