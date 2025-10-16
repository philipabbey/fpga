onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /test_tdp_ram/addr_width_g
add wave -noupdate /test_tdp_ram/data_width_g
add wave -noupdate -expand -group {Port A} /test_tdp_ram/clk_a
add wave -noupdate -expand -group {Port A} /test_tdp_ram/addr_a
add wave -noupdate -expand -group {Port A} /test_tdp_ram/din_a
add wave -noupdate -expand -group {Port A} /test_tdp_ram/we_a
add wave -noupdate -expand -group {Port A} /test_tdp_ram/dout_a
add wave -noupdate -expand -group {Port B} /test_tdp_ram/clk_b
add wave -noupdate -expand -group {Port B} /test_tdp_ram/addr_b
add wave -noupdate -expand -group {Port B} /test_tdp_ram/din_b
add wave -noupdate -expand -group {Port B} /test_tdp_ram/we_b
add wave -noupdate -expand -group {Port B} /test_tdp_ram/dout_b
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {1335 ps}
