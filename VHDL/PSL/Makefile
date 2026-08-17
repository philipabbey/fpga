####################################################################################
#
# Type 'make formal' to run formal verification.
#
# Reference:
#  1. https://vhdlwhiz.com/formal-verification-in-vhdl-using-psl/
#
####################################################################################

DUT  = signed_division
SRC += unsigned_division.vhdl $(DUT).vhdl

#######################
# Formal verification
#######################

.PHONY: formal
formal: $(DUT)_cover/PASS $(DUT)_bmc/PASS
$(DUT)_cover/PASS: $(DUT).sby $(DUT).psl $(SRC)
	# This is the main command line to run the formal verification
	sby --yosys "yosys -m ghdl" -f $(DUT).sby

show_prove:
	[ -e $(DUT)_prove/engine_0/trace.vcd ] && gtkwave $(DUT)_prove/engine_0/trace.vcd $(DUT).gtkw &

show_induction_prove:
	[ -e $(DUT)_prove/engine_0/trace_induct.vcd ] && gtkwave $(DUT)_prove/engine_0/trace_induct.vcd $(DUT).gtkw &

#######################
# Cleanup
#######################

.PHONY: clean
clean:
	rm -rf $(DUT)_cover/
	rm -rf $(DUT)_bmc/
