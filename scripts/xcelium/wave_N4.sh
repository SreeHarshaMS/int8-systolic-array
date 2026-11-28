#!/bin/bash
# =============================================================================
# wave_N4.sh -- N=4 demo simulation with an SHM waveform database, then open
#   it in SimVision on a virtual X display (Xvfb) and grab the frame buffer
#   (XWD file, converted to PNG on the client).
#   run from project root with the Cadence env loaded:
#     csh -c 'source ~/cshrc_618; bash scripts/xcelium/wave_N4.sh'
# =============================================================================
root=$(pwd)
out=$root/results_cadence/xcelium/wave_N4
mkdir -p "$out" && cd "$out"

xrun -sv "$root"/rtl/*.v "$root"/tb/tb_sa_top.v -defparam tb_sa_top.N=4 -access +rwc \
     +DEMO -input "$root"/scripts/xcelium/wave_probe.tcl -l xrun_wave_N4.log > /dev/null 2>&1
grep -E "DEMO|RESULT|ERROR" xrun_wave_N4.log

fb=$(mktemp -d /tmp/xfb_user.XXXX)
Xvfb :87 -screen 0 1920x1080x24 -fbdir "$fb" > /dev/null 2>&1 &
xpid=$!
sleep 3
DISPLAY=:87 simvision waves.shm -input "$root"/scripts/xcelium/wave_view.tcl > simvision.log 2>&1 &
spid=$!
sleep 45
cp "$fb"/Xvfb_screen0 "$out"/simvision_N4.xwd
kill $spid; sleep 2; pkill -P $spid 2>/dev/null; kill $xpid
rm -rf "$fb"
ls -la "$out"/simvision_N4.xwd
tail -5 simvision.log
