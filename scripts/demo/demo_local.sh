#!/usr/bin/env bash
# demo_local.sh -- offline live demo (no Cadence licence needed)
#
#   bash scripts/demo/demo_local.sh [N] [--nogui]
#
# Needs Icarus Verilog + GTKWave (e.g. OSS CAD Suite, or apt install iverilog gtkwave).
# Simulates an N x N array (default 4) on 3 back-to-back tiles, checks every
# result against the golden model, then opens the waveform with a ready-made layout.
set -euo pipefail
N=${1:-4}
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
[ -d "$HOME/oss-cad-suite/bin" ] && export PATH="$HOME/oss-cad-suite/bin:$PATH"
WORK=$(mktemp -d /tmp/sa_demo.XXXX)
cd "$WORK"
echo "== compiling N=$N in $WORK"
iverilog -g2012 -o sim -P tb_sa_top.N="$N" "$ROOT"/rtl/pe.v "$ROOT"/rtl/sa_top.v "$ROOT"/tb/tb_sa_top.v
echo "== running (+DEMO +WAVE)"
vvp -n sim +DEMO +WAVE | tee sim.log
grep -q "data errors 0" sim.log && echo "== RESULT: PASS" || { echo "== RESULT: FAIL"; exit 1; }
if [ "${2:-}" != "--nogui" ]; then
  LAYOUT="$ROOT/scripts/demo/demo_N4.gtkw"
  [ "$N" = 4 ] && gtkwave sa_wave.vcd "$LAYOUT" || gtkwave sa_wave.vcd
fi
