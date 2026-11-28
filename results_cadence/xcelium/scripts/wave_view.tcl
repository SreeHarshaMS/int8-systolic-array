# SimVision view script: waveform window for the N=4 demo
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
waveform add -using $w -signals {tb_sa_top.out_data}
waveform xview limits -using $w 40ns 330ns
