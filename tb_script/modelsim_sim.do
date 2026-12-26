onerror {quit -code 1}
vcd file wave.vcd
vcd add /tb/*
run -all
vcd flush
quit -code 0
