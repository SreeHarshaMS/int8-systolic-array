database -open waves -shm -default
probe -create tb_sa_top -all -depth all -database waves
run
exit
EOT
xrun -sv $root/rtl/*.v $root/tb/tb_sa_top.v -defparam tb_sa_top.N=4 -access +rwc \
     +DEMO -input probe.tcl -l xrun_wave_N4.log >& /dev/null
grep -E "DEMO|RESULT|ERROR" xrun_wave_N4.log

cat > view.tcl <<'EOT'
database open waves.shm -name waves
set w [waveform new -name sa_top_N4]
window geometry $w 1900x1060+0+0
waveform add -using $w -signals {
  tb_sa_top.clk tb_sa_top.rst_n
  tb_sa_top.in_valid tb_sa_top.in_first tb_sa_top.in_last
  tb_sa_top.a_in tb_sa_top.b_in
  tb_sa_top.dut.g_r[0].g_c[0].u_pe.acc
  tb_sa_top.dut.g_r[3].g_c[3].u_pe.acc
  tb_sa_top.dut.row_done
  tb_sa_top.out_valid tb_sa_top.out_row
}
waveform add -using $w -signals {tb_sa_top.out_data} -radix %d
waveform format -using $w -radix %x tb_sa_top.a_in tb_sa_top.b_in
waveform format -using $w -radix %d tb_sa_top.dut.g_r[0].g_c[0].u_pe.acc tb_sa_top.dut.g_r[3].g_c[3].u_pe.acc
waveform xview limits -using $w 40ns 330ns
EOT

set fb = /tmp/xfb_user_$$
mkdir -p $fb
Xvfb :87 -screen 0 1920x1080x24 -fbdir $fb >& /dev/null &
set xpid = $!
sleep 3
setenv DISPLAY :87
simvision waves.shm -input view.tcl >& simvision.log &
set spid = $!
sleep 40
cp $fb/Xvfb_screen0 $out/simvision_N4.xwd
kill $spid >& /dev/null
sleep 2
kill $xpid >& /dev/null
rm -rf $fb
ls -la $out/simvision_N4.xwd
