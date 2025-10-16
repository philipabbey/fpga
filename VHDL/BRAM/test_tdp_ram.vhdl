-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------

entity test_tdp_ram is
end entity;


library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std_unsigned.all;
library local;
  use local.testbench_pkg.all;

architecture test of test_tdp_ram is

  constant data_width_g : integer := 32;
  constant addr_width_g : integer := 10;

  signal clk_a  : std_logic;
  signal addr_a : std_logic_vector(addr_width_g-1 downto 0);
  signal din_a  : std_logic_vector(data_width_g-1 downto 0);
  signal we_a   : std_logic := '0';
  signal ena_a  : std_logic := '0';
  signal dout_a : std_logic_vector(data_width_g-1 downto 0);
  signal clk_b  : std_logic;
  signal addr_b : std_logic_vector(addr_width_g-1 downto 0);
  signal din_b  : std_logic_vector(data_width_g-1 downto 0);
  signal we_b   : std_logic := '0';
  signal ena_b  : std_logic := '0';
  signal dout_b : std_logic_vector(data_width_g-1 downto 0);

begin

  clock(clk_a, 10 ns);
  clock(clk_b, 13 ns);

  tdp_ram1 : entity work.tdp_ram
    generic map (
      data_width_g      => data_width_g,
      addr_width_g      => addr_width_g,
      output_register_g => false
    )
    port map (
      -- Port A
      clk_a  => clk_a,
      addr_a => addr_a,
      din_a  => din_a,
      we_a   => we_a,
      ena_a  => ena_a,
      dout_a => dout_a,
      -- Port B
      clk_b  => clk_b,
      addr_b => addr_b,
      din_b  => din_b,
      we_b   => we_b,
      ena_b  => ena_b,
      dout_b => dout_b
    );

  process
    variable all_tests_pass : boolean := true;
  begin
    we_a  <= '0';
    ena_a <= '1';
    we_b  <= '0';
    ena_b <= '1';
    wait_nr_ticks(clk_a, 1);
    for i in 0 to 2**addr_width_g-1 loop
      addr_a <= to_slv(i, addr_width_g);
      din_a  <= not to_slv(i, data_width_g);
      we_a   <= '1';
      wait_nr_ticks(clk_a, 1);
    end loop;
    we_a <= '0';

    wait_nr_ticks(clk_b, 1);
    for i in 0 to 2**addr_width_g-1 loop
      addr_b <= to_slv(i, addr_width_g);
      wait_nr_ticks(clk_b, 1);
      wait for 1 ns;
      if dout_b = not to_slv(i, data_width_g) then
        --report "Data read correctly: " & to_hstring(dout_b) severity note;
      else
        report "Data read incorrectly, expected " & to_hstring(not to_slv(i, data_width_g)) & " received " & to_hstring(dout_b) severity error;
        all_tests_pass := false;
      end if;
    end loop;

    wait_nr_ticks(clk_b, 10);
    if all_tests_pass then
      report "All tests PASSED" severity note;
    else
      report "All tests FAILED" severity error;
    end if;

    std.env.stop;
    wait;
  end process;

end architecture;
