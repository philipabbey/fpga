-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- Test for a basic pulse generator.
--
-- P A Abbey, 17 December 2024
--
-------------------------------------------------------------------------------------

entity test_pulse_gen is
end entity;

library ieee;
  use ieee.std_logic_1164.all;
library local;
  use local.testbench_pkg.all;

architecture test of test_pulse_gen is

  signal clk : std_logic := '0';
  signal i   : std_logic := '0';
  signal o   : std_logic;

begin

  clock(clk, 5 ns, 5 ns);

  dut : entity work.pulse_gen
    port map (
      clk => clk,
      i   => i,
      o   => o
    );

  process
  begin

    i <= '0';
    wait_nr_ticks(clk, 2);
    i <= '1';
    wait_nr_ticks(clk, 5);
    i <= '0';
    wait_nr_ticks(clk, 2);

    -- simulation stops here
    stop_clocks;
    wait;
  end process;

end architecture;
