# SHM probe script for the N=4 demo run (xrun -input)
database -open waves -shm -default
probe -create tb_sa_top -all -depth all -database waves
run
exit
