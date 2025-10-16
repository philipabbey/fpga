-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------

entity test_sdp_ram is
end entity;


library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std_unsigned.all;
library local;
  use local.testbench_pkg.all;

architecture test of test_sdp_ram is

  constant data_width_g : integer := 32;
  constant addr_width_g : integer := 10;

  signal clk   : std_logic;
  signal we    : std_logic := '0';
  signal ena   : std_logic := '0';
  signal raddr : std_logic_vector(addr_width_g-1 downto 0);
  signal waddr : std_logic_vector(addr_width_g-1 downto 0);
  signal din   : std_logic_vector(data_width_g-1 downto 0);
  signal dout  : std_logic_vector(data_width_g-1 downto 0);

begin

  clock(clk, 10 ns);

  sdp_ram1 : entity work.sdp_ram
    generic map (
      addr_width_g      => addr_width_g,
      data_width_g      => data_width_g,
      output_register_g => false
    )
    port map (
      clk   => clk,
      we    => we,
      ena   => ena,
      raddr => raddr,
      waddr => waddr,
      din   => din,
      dout  => dout
    );

  process
    variable all_tests_pass : boolean := true;
  begin
    we  <= '0';
    ena <= '1';
    wait_nr_ticks(clk, 1);
    for i in 0 to 2**addr_width_g-1 loop
      waddr <= to_slv(i, addr_width_g);
      din   <= not to_slv(i, data_width_g);
      we    <= '1';
      wait_nr_ticks(clk, 1);
    end loop;
    we <= '0';

    wait_nr_ticks(clk, 1);
    for i in 0 to 2**addr_width_g-1 loop
      raddr <= to_slv(i, addr_width_g);
      wait_nr_ticks(clk, 1);
      wait for 1 ns;
      if dout = not to_slv(i, data_width_g) then
        --report "Data read correctly: " & to_hstring(dout_b) severity note;
      else
        report "Data read incorrectly, expected " & to_hstring(not to_slv(i, data_width_g)) & " received " & to_hstring(dout) severity error;
        all_tests_pass := false;
      end if;
    end loop;

    wait_nr_ticks(clk, 10);
    if all_tests_pass then
      report "All tests PASSED" severity note;
    else
      report "All tests FAILED" severity error;
    end if;

    std.env.stop;
    wait;
  end process;

end architecture;
