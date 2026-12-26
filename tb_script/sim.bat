@echo off
cd /d "%~dp0"
if not exist work vlib work
vlog -work work -f modelsim_filelist.f >vlog.log 2>&1 || exit /b 1
vsim -c -onfinish exit -l transcript.log work.tb -do modelsim_sim.do || exit /b 1
findstr /L /C:"[TB_ERROR]" vsim.log && exit /b 1
findstr /L /C:"[TB_INFO] Simulation Finished!" vsim.log || exit /b 1
exit /b 0
