#!/usr/bin/env python3
"""
calc_cost.py

Parses CSV output from the testbenches or accepts numeric inputs and computes
misprediction-related costs (latency cost, per-trade P&L cost, total cost).

Usage examples:
  - Parse CSV output saved from running a testbench:
      python calc_cost.py --csv-file "Final Fetch Unit with BTB and Testbenches/output.log"

  - Provide counts / params directly:
      python calc_cost.py --total-preds 120 --correct-preds 100 --penalty-cycles 50 \
          --cycle-time-ns 5 --loss-per-mispred 0.5 --revenue-rate 10000

If a CSV line produced by the TB is present (line starts with "CSV,"), the script
will prefer parsing that line.
"""
import argparse
import sys
import re
from pathlib import Path

CSV_HEADER = ['CSV','TotalInstr','TotalBranch','TotalPreds','CorrectPreds','Mispreds','TotalCycles','LatencyCost','TradeCost','TotalCost']


def parse_csv_line(line):
    parts = line.strip().split(',')
    if len(parts) < len(CSV_HEADER):
        return None
    if parts[0] != 'CSV':
        return None
    # Map known positions
    try:
        vals = {
            'total_instr': int(parts[1]),
            'total_branch': int(parts[2]),
            'total_preds': int(parts[3]),
            'correct_preds': int(parts[4]),
            'mispreds': int(parts[5]),
            'total_cycles': int(parts[6]),
            'latency_cost_reported': float(parts[7]),
            'trade_cost_reported': float(parts[8]),
            'total_cost_reported': float(parts[9]),
        }
        return vals
    except Exception:
        return None


def find_csv_in_file(path: Path):
    with path.open('r', encoding='utf-8', errors='ignore') as f:
        for line in f:
            if line.startswith('CSV,'):
                parsed = parse_csv_line(line)
                if parsed:
                    return parsed
    return None


def compute_costs(total_preds, correct_preds, penalty_cycles, cycle_time_ns, loss_per_mispred, revenue_rate_per_s):
    mispreds = total_preds - correct_preds
    latency_cost = mispreds * penalty_cycles * (cycle_time_ns * 1e-9) * revenue_rate_per_s
    trade_cost = mispreds * loss_per_mispred
    total_cost = latency_cost + trade_cost
    return {
        'mispreds': mispreds,
        'latency_cost': latency_cost,
        'trade_cost': trade_cost,
        'total_cost': total_cost
    }


def main():
    p = argparse.ArgumentParser(description='Compute finance costs from BTB testbench outputs or numeric inputs')
    p.add_argument('--csv-file', help='Path to a file containing TB output (looks for a line starting with "CSV,")')
    p.add_argument('--csv-line', help='Provide the CSV line directly (starting with "CSV,")')
    p.add_argument('--total-preds', type=int, help='Total predictions (from testbench)')
    p.add_argument('--correct-preds', type=int, help='Correct predictions (from testbench)')
    p.add_argument('--penalty-cycles', type=int, default=50, help='Penalty cycles per misprediction')
    p.add_argument('--cycle-time-ns', type=float, default=5.0, help='Cycle time in nanoseconds')
    p.add_argument('--loss-per-mispred', type=float, default=0.50, help='Loss per misprediction in USD')
    p.add_argument('--revenue-rate', type=float, default=10000.0, help='Revenue rate in USD per second (for latency cost)')
    p.add_argument('--output-csv', help='Optional path to write a single-line CSV summary')
    args = p.parse_args()

    parsed = None
    if args.csv_line:
        parsed = parse_csv_line(args.csv_line)
    elif args.csv_file:
        pth = Path(args.csv_file)
        if pth.exists():
            parsed = find_csv_in_file(pth)
        else:
            print(f'CSV file not found: {args.csv_file}', file=sys.stderr)
            sys.exit(2)

    if parsed:
        total_preds = parsed['total_preds']
        correct_preds = parsed['correct_preds']
        penalty_cycles = args.penalty_cycles
        cycle_time_ns = args.cycle_time_ns
        loss_per_mispred = args.loss_per_mispred
        revenue_rate = args.revenue_rate
        computed = compute_costs(total_preds, correct_preds, penalty_cycles, cycle_time_ns, loss_per_mispred, revenue_rate)
        # Print combining reported and recomputed values
        print('Parsed CSV values (reported)')
        print(f"  total_preds: {total_preds}")
        print(f"  correct_preds: {correct_preds}")
        print(f"  mispreds (reported): {parsed['mispreds']}")
        print(f"  latency_cost_reported: ${parsed['latency_cost_reported']}")
        print(f"  trade_cost_reported: ${parsed['trade_cost_reported']}")
        print(f"  total_cost_reported: ${parsed['total_cost_reported']}")
        print('\nRecomputed values (using provided parameters)')
        print(f"  mispreds: {computed['mispreds']}")
        print(f"  latency_cost: ${computed['latency_cost']:.6f}")
        print(f"  trade_cost: ${computed['trade_cost']:.2f}")
        print(f"  total_cost: ${computed['total_cost']:.6f}")

        if args.output_csv:
            out = Path(args.output_csv)
            out.write_text(f"{computed['mispreds']},{computed['latency_cost']:.6f},{computed['trade_cost']:.2f},{computed['total_cost']:.6f}\n")
            print(f'Wrote CSV summary to {out}')
        return

    # Otherwise require numeric inputs
    if args.total_preds is None or args.correct_preds is None:
        print('Either provide --csv-file/--csv-line or both --total-preds and --correct-preds', file=sys.stderr)
        p.print_help()
        sys.exit(2)

    computed = compute_costs(args.total_preds, args.correct_preds, args.penalty_cycles, args.cycle_time_ns, args.loss_per_mispred, args.revenue_rate)
    print('Computed values')
    print(f"  total_preds: {args.total_preds}")
    print(f"  correct_preds: {args.correct_preds}")
    print(f"  mispreds: {computed['mispreds']}")
    print(f"  latency_cost: ${computed['latency_cost']:.6f}")
    print(f"  trade_cost: ${computed['trade_cost']:.2f}")
    print(f"  total_cost: ${computed['total_cost']:.6f}")

    if args.output_csv:
        out = Path(args.output_csv)
        out.write_text(f"{computed['mispreds']},{computed['latency_cost']:.6f},{computed['trade_cost']:.2f},{computed['total_cost']:.6f}\n")
        print(f'Wrote CSV summary to {out}')


if __name__ == '__main__':
    main()
