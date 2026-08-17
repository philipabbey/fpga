-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- Test non-restoring (slow) division method.
--
-- Reference:
--  1. https://en.wikipedia.org/wiki/Division_algorithm#Non-restoring_division
--  2. https://www.youtube.com/watch?v=l3fM0XslOS0
--
-- P A Abbey, 7 November 2025
--
-------------------------------------------------------------------------------------

entity test_division is
end entity;


library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
library local;
  use local.testbench_pkg.all;

architecture unsigned_div of test_division is

  constant dividend_width_c : positive := 7; -- +117 needs 7 bit + sign = 8
  constant divisor_width_c  : positive := 5; -- ceil(log(divisor, 2))+1 (sign bit)

  signal clk       : std_logic;
  signal reset     : std_logic := '1';
  signal dividend  : unsigned(dividend_width_c-1 downto 0);
  signal divisor   : unsigned(divisor_width_c-1 downto 0);
  signal start     : std_logic;
  signal quotient  : unsigned(dividend_width_c-1 downto 0);
  signal remainder : unsigned(divisor_width_c-1 downto 0);
  signal finished  : std_logic;

begin

  clock(clk, 5 ns, 5 ns);

  dut : entity work.unsigned_division
    generic map (
      dividend_width_g => dividend_width_c,
      divisor_width_g  => divisor_width_c
    )
    port map (
      clk       => clk,
      reset     => reset,
      dividend  => dividend,
      divisor   => divisor,
      start     => start,
      quotient  => quotient,
      remainder => remainder,
      finished  => finished
    );


  stimulus : process

    variable tests_failed : natural := 0;

    procedure calc_div(
      numerator   : unsigned(dividend_width_c-1 downto 0);
      denominator : unsigned( divisor_width_c-1 downto 0);
      res_quot    : unsigned(dividend_width_c-1 downto 0);
      res_rem     : unsigned( divisor_width_c-1 downto 0)
    ) is
    begin
      dividend <= numerator;
      divisor  <= denominator;
      start    <= '1';
      wait_nr_ticks(clk, 1);
      start    <= '0';
      wait until finished = '1';
      wait_nf_ticks(clk, 1);
      if quotient = res_quot and remainder = res_rem then
        report "Result: (" & to_string(to_integer(numerator)) & " / " & to_string(to_integer(denominator)) & ") = " & to_string(to_integer(quotient)) & " remainder " & to_string(to_integer(remainder)) severity note;
      else
        report "Result: (" & to_string(to_integer(numerator)) & " / " & to_string(to_integer(denominator)) & ") /= " & to_string(to_integer(quotient)) & " remainder " & to_string(to_integer(remainder)) & ", should be " & to_string(to_integer(res_quot)) & " remainder " & to_string(to_integer(res_rem)) severity error;
        tests_failed := tests_failed + 1;
      end if;
      wait_nr_ticks(clk, 1);
    end procedure;

  begin
    reset    <= '1';
    start    <= '0';
    dividend <= to_unsigned(0, dividend_width_c);
    divisor  <= to_unsigned(0, divisor_width_c);
    wait_nr_ticks(clk, 4);
    reset    <= '0';

    for i in 0 to 2**(dividend_width_c)-1 loop
      for j in 1 to 2**(divisor_width_c)-1 loop
--        report "Integer:  " & to_string(i) & " / " & to_string(j) & " = " & to_string(i/j) & " rem " & to_string(i mod j) severity note;
--        report "Unsigned: " & to_string(to_integer(to_unsigned(i, dividend_width_c))) & " / " & to_string(to_integer(to_unsigned(j, divisor_width_c))) & " = " & to_string(to_integer(to_unsigned(i/j, dividend_width_c))) & " rem " & to_string(to_integer(to_unsigned(i mod j, divisor_width_c))) severity note;
        calc_div(
          numerator   => to_unsigned(   i   , dividend_width_c),
          denominator => to_unsigned(   j   , divisor_width_c),
          res_quot    => to_unsigned(  i/j  , dividend_width_c),
          res_rem     => to_unsigned(i mod j, divisor_width_c)
        );
      end loop;
    end loop;

    if tests_failed = 0 then
      report "Testbench PASSED" severity note;
    else
      report "Testbench FAILED - " & to_string(tests_failed) & " failed tests" severity error;
    end if;

    std.env.stop;
    wait;
  end process;

end architecture;


library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
library local;
  use local.testbench_pkg.all;

architecture signed_div of test_division is

  constant dividend_width_c : positive := 7; -- +117 needs 7 bit + sign = 8
  constant divisor_width_c  : positive := 5; -- ceil(log(divisor, 2))+1 (sign bit)

  signal clk       : std_logic;
  signal reset     : std_logic := '1';
  signal dividend  : signed(dividend_width_c-1 downto 0);
  signal divisor   : signed(divisor_width_c-1 downto 0);
  signal start     : std_logic;
  signal quotient  : signed(dividend_width_c-1 downto 0);
  signal remainder : signed(divisor_width_c-1 downto 0);
  signal finished  : std_logic;

begin

  clock(clk, 5 ns, 5 ns);

  dut : entity work.signed_division
    generic map (
      dividend_width_g => dividend_width_c,
      divisor_width_g  => divisor_width_c
    )
    port map (
      clk       => clk,
      reset     => reset,
      dividend  => dividend,
      divisor   => divisor,
      start     => start,
      quotient  => quotient,
      remainder => remainder,
      finished  => finished
    );


  stimulus : process

    variable tests_failed : natural := 0;

    procedure calc_div(
      numerator   : signed(dividend_width_c-1 downto 0);
      denominator : signed( divisor_width_c-1 downto 0);
      res_quot    : signed(dividend_width_c-1 downto 0);
      res_rem     : signed( divisor_width_c-1 downto 0)
    ) is
    begin
      dividend <= numerator;
      divisor  <= denominator;
      start    <= '1';
      wait_nr_ticks(clk, 1);
      start    <= '0';
      -- Change this when 'start' goes low.
      dividend <= (others => '0');
      divisor  <= (others => '0');
      wait until finished = '1';
      wait_nf_ticks(clk, 1);
      if quotient = res_quot and remainder = res_rem then
--        report "Result: (" & to_string(to_integer(numerator)) & " / " & to_string(to_integer(denominator)) & ") = " & to_string(to_integer(quotient)) & " remainder " & to_string(to_integer(remainder)) severity note;
      else
        report "Result: (" & to_string(to_integer(numerator)) & " / " & to_string(to_integer(denominator)) & ") /= " & to_string(to_integer(quotient)) & " remainder " & to_string(to_integer(remainder)) & ", should be " & to_string(to_integer(res_quot)) & " remainder " & to_string(to_integer(res_rem)) severity error;
        tests_failed := tests_failed + 1;
      end if;
      wait_nr_ticks(clk, 1);
    end procedure;

  begin
    reset    <= '1';
    start    <= '0';
    dividend <= to_signed(0, dividend_width_c);
    divisor  <= to_signed(0, divisor_width_c);
    wait_nr_ticks(clk, 4);
    reset    <= '0';

    for i in -2**(dividend_width_c-1)+1 to 2**(dividend_width_c-1)-1 loop
      for j in -2**(divisor_width_c-1)+1 to 2**(divisor_width_c-1)-1 loop
        if j = 0 then
          -- Do not divide by zero!
          next;
        end if;
--        report "Integer: " & to_string(i) & " / " & to_string(j) & " = " & to_string(i/j) & " rem " & to_string(i rem j) severity note;
--        report "Signed:  " & to_string(to_integer(to_signed(i, dividend_width_c))) & " / " & to_string(to_integer(to_signed(j, divisor_width_c))) & " = " & to_string(to_integer(to_signed(i/j, dividend_width_c))) & " rem " & to_string(to_integer(to_signed(i rem j, divisor_width_c))) severity note;
        calc_div(
          numerator   => to_signed(   i   , dividend_width_c),
          denominator => to_signed(   j   , divisor_width_c),
          res_quot    => to_signed(  i/j  , dividend_width_c),
          res_rem     => to_signed(i rem j, divisor_width_c)
        );
      end loop;
    end loop;

    wait_nr_ticks(clk, 4);

    if tests_failed = 0 then
      report "Testbench PASSED" severity note;
    else
      report "Testbench FAILED - " & to_string(tests_failed) & " failed tests" severity error;
    end if;

    std.env.stop;
    wait;
  end process;

end architecture;
