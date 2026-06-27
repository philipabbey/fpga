-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- Test the quick and dirty log base 2 function for FPGAs.
--
-- References:
--  * https://dspguru.com/dsp/tricks/quick-and-dirty-logarithms/
--  * https://www.youtube.com/watch?v=yZW6kDNSre0
--  * https://www.dsprelated.com/showthread/comp.dsp/7074-1.php
--
-- P A Abbey, 26 June 2026
--
-------------------------------------------------------------------------------------

entity test_quick_log2 is
end entity;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std_unsigned.all;
  use ieee.fixed_pkg.all;
  use ieee.math_real.all;
library std;
  use std.textio.all;
library local;
  use local.testbench_pkg.all;

architecture test of test_quick_log2 is

  -- Clock period definition
  constant clk_period_c : time     := 10 ns;
  constant data_width_c : positive := 16;
  constant frac_width_c : positive := 8;
  constant use_lut_c    : boolean  := false;
  constant step_c       : positive := 1;

  -- Signals
  signal clk    : std_logic                                 := '0';
  signal linear : std_logic_vector(data_width_c-1 downto 0) := (others => '0');
  -- QuestaSim has a ufixed radix representation error where the value is correctly interpreted
  -- without a sign bit, but the analogue waveform is wrong when the MSB is high. Hence the
  -- guard bit used here.
  signal log    : ufixed(4 downto -frac_width_c)            := (others => '0');

begin

  clock(clk, clk_period_c);

  dut: entity work.quick_log2
    generic map (
      data_width_g => data_width_c,
      frac_width_g => frac_width_c,
      use_lut_g    => use_lut_c
    )
    port map (
      clk    => clk,
      linear => linear,
      log    => log(log'high-1 downto log'low)
    );

  stim_proc: process

    variable msg_line_v  : line;
    variable exp_real_v  : real;
    variable error_v     : real := 0.0;
    variable max_error_v : real := 0.0;

  begin
    -- Hold reset state / initialization
    wait_nr_ticks(clk, 2);

    for i in 1 to (2**linear'length-1)/step_c loop
      linear <= to_slv(i*step_c, linear'length);
      wait_nr_ticks(clk, 1);
      -- Need a delta delay for the output assignment.
      wait for 0 ps;
      exp_real_v := log2(real(i*step_c));
      error_v    := to_real(log) - exp_real_v;
      write(
        msg_line_v,
        to_string(now, ns) &
        " log2(" & to_string(to_integer(linear)) &
        ") = " & to_string(exp_real_v, 4) &
        ", calculated: " & to_string(to_real(log), 4) &
        ", error: " & to_string(error_v, 4)
      );
      writeline(output, msg_line_v);
      error_v := abs(error_v);
      if error_v > max_error_v then
        max_error_v := error_v;
      end if;
    end loop;

    -- End simulation
    write(msg_line_v, "Maximum error: " & to_string(max_error_v, 4));
    writeline(output, msg_line_v);

--    -- Based on an upper bound of the contribution of each bit of fraction
--    if use_lut_c then
--      write(
--        msg_line_v,
--        "For LUT, expected maximum error: " &
--        to_string(1.0/real(2**(frac_width_c)), 4)
--      );
--      writeline(output, msg_line_v);
--    end if;

    stop_clocks;
    wait;
  end process;

end architecture;
