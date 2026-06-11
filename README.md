# Branch Prediction Systems for Low-Latency Trading Infrastructure with a Pipelined Fetch Architecture

## Project Overview

This repository contains a Verilog implementation of a processor fetch unit that includes a Branch Target Buffer (BTB) for branch prediction and target lookup. The design is intended to demonstrate how a BTB can improve instruction fetch efficiency by predicting branches and reducing pipeline stalls while supporting financial misprediction cost analysis.

The project includes:
- `fetch_unit_with_btb.v`: main Verilog module implementing the fetch unit with BTB support.
- `tb_1loop.v`: testbench for a simple single-loop branch workload.
- `tb_4loops.v`: testbench for a more complex workload with multiple loops.
- `calc_cost.py`: Python analysis script to compute misprediction-related costs from testbench output or direct numeric inputs.

## Key Features

- BTB-enabled instruction fetch path
- Branch prediction data collection
- Output summary in CSV-compatible format for easy post-processing
- Cost estimation tool for latency and misprediction analysis

## Repository Structure

- `Final Fetch Unit with BTB and Testbenches/`
  - `fetch_unit_with_btb.v`
  - `tb_1loop.v`
  - `tb_4loops.v`
  - `tb_1loop.vcd`, `tb_1loop.vvp`, `tb_4loops.vcd`, `tb_4loops.vvp` (simulation outputs)
- `calc_cost.py`
- `Processor (trying in progress) (extra)/`
  - Additional experimental Verilog modules for a broader processor design, including `processor.v`, `decode_unit.v`, `execute_unit.v`, `memory_access_unit.v`, and `write_back_unit.v`

> Note: The main project focus is the BTB-enabled fetch unit and its testbenches. The extra processor modules are separate experimental work.

## Running Simulation

The testbenches are written for Icarus Verilog. Example steps:

```powershell
cd "Final Fetch Unit with BTB and Testbenches"
iverilog -o tb_1loop.vvp fetch_unit_with_btb.v tb_1loop.v
vvp tb_1loop.vvp
```

For the 4-loop workload:

```powershell
cd "Final Fetch Unit with BTB and Testbenches"
iverilog -o tb_4loops.vvp fetch_unit_with_btb.v tb_4loops.v
vvp tb_4loops.vvp
```

The testbench prints summary statistics and includes a line beginning with `CSV,` for automated parsing.

## Analyzing Results with `calc_cost.py`

Use `calc_cost.py` to compute latency cost, trade cost, and total cost from testbench output or direct values.

### Parse testbench output

```powershell
python ..\calc_cost.py --csv-file output.log
```

### Provide numeric inputs directly

```powershell
python ..\calc_cost.py --total-preds 120 --correct-preds 100 --penalty-cycles 50 --cycle-time-ns 5 --loss-per-mispred 0.5 --revenue-rate 10000
```

### Optional CSV output

```powershell
python ..\calc_cost.py --total-preds 120 --correct-preds 100 --output-csv cost_summary.csv
```

## Notes

- `fetch_unit_with_btb.v` is the core hardware model.
- `calc_cost.py` is a companion script for post-simulation cost estimation.
- The repository does not include a full processor pipeline integration for the BTB design in the main folder; the additional processor modules are experimental and stored separately.
