-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- Test the AXI-Stream pipelined quick and dirty log base 2 function for FPGAs.
--
-- P A Abbey, 28 June 2026
--
-------------------------------------------------------------------------------------

entity test_axis_quick_log2 is
end entity;


library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use ieee.fixed_pkg.all;
library local;
  use local.testbench_pkg.all;

architecture test of test_axis_quick_log2 is

  constant data_width_c : positive := 16;
  constant frac_width_c : positive := 8;
  constant max_loops_c  : positive := 128;

  signal clk          : std_logic;
  signal s_axi_data   : std_logic_vector(data_width_c-1 downto 0)                             := (others => '0');
  signal s_axi_valid  : std_logic                                                             := '0';
  signal s_axi_ready  : std_logic                                                             := '0';
  -- QuestaSim has a ufixed radix representation error where the value is correctly interpreted
  -- without a sign bit, but the analogue waveform is wrong when the MSB is high. Hence the
  -- guard bit used here.
  signal m_axi_data   : ufixed(local.math_pkg.ceil_log(data_width_c, 2) downto -frac_width_c) := (others => '0');
  signal m_axi_valid  : std_logic                                                             := '0';
  signal m_axi_ready  : std_logic                                                             := '0';
  signal give         : std_logic;
  signal take         : std_logic;

begin

  clkgen : clock(clk, 10 ns);


  axis_quick_log2_i : entity work.axis_quick_log2
    generic map (
      data_width_g => data_width_c,
      frac_width_g => frac_width_c
    )
    port map (
      clk         => clk,
      s_axi_data  => s_axi_data,
      s_axi_valid => s_axi_valid,
      s_axi_ready => s_axi_ready,
      m_axi_data  => m_axi_data(m_axi_data'high-1 downto m_axi_data'low),
      m_axi_valid => m_axi_valid,
      m_axi_ready => m_axi_ready
    );


  source : process
  begin
    s_axi_data  <= (others => '1');
    s_axi_valid <= '0';
    wait_nr_ticks(clk, 1);

    for i in 1 to 2**data_width_c-1 loop
      s_axi_valid <= '0';
      wait_rndr_ticks(clk, 0.25);
      s_axi_valid <= '1';
      s_axi_data  <= std_logic_vector(to_unsigned(i, s_axi_data'length));
      wait_nf_ticks(clk, 1);
      wait_until(s_axi_ready, '1');
      wait_nr_ticks(clk, 1);
    end loop;
    s_axi_valid <= '0';
    wait_nr_ticks(clk, 1);

    wait;
  end process;

  give <= s_axi_valid and s_axi_ready;
  take <= m_axi_valid and m_axi_ready;

  sink : process

    -- These are measured from simulation
    type err_arr_t is array (1 to 8) of real;
    constant err_arr_c : err_arr_t := (
      -- Accommodate a rounding error in each of these
      0.5849 + 0.0001,
      0.3349 + 0.0001,
      0.1969 + 0.0001,
      0.1074 + 0.0001,
      0.0562 + 0.0001,
      0.0287 + 0.0001,
      0.0145 + 0.0001,
      0.0073 + 0.0001
    );

    variable exp_v        : real;
    variable tests_passed : boolean := true;

  begin
    report "Using error bound of " & to_string(err_arr_c(frac_width_c), 4);
    m_axi_ready <= '0';
    wait_nr_ticks(clk, 10);

    for i in 1 to 2**data_width_c-1 loop
      m_axi_ready <= '0';
      wait_rndr_ticks(clk, 0.1);
      m_axi_ready <= '1';
      exp_v := ieee.math_real.log2(real(i));
      wait for 0 ns;
      wait_until(m_axi_valid, '1');
      wait_nf_ticks(clk, 1);
      --report "Data read, expected: " & to_string(ieee.math_real.log2(real(i))) & " got: " & to_string(to_real(m_axi_data));
      if abs(exp_v - to_real(m_axi_data)) > err_arr_c(frac_width_c) then
        report "Incorrect data read, expected: " & to_string(ieee.math_real.log2(real(i)), 4) & " got: " & to_string(to_real(m_axi_data), 4) & " error = " & to_string(abs(exp_v - to_real(m_axi_data)), 4);
        tests_passed := false;
      end if;
      wait_nr_ticks(clk, 1);
    end loop;
    m_axi_ready <= '0';
    wait_nr_ticks(clk, 1);

    if tests_passed then
      report "All tests PASSED";
    else
      report "At least one test FAILED";
    end if;

    stop_clocks;
    wait;
  end process;

end architecture;
