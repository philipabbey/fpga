-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- Non-restoring (slow) division method using unsigned division and adding the
-- handling of sign bits.
--
-- Reference:
--  1. https://en.wikipedia.org/wiki/Division_algorithm#Non-restoring_division
--
-- P A Abbey, 7 November 2025
--
-------------------------------------------------------------------------------------

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity signed_division is
  generic (
    dividend_width_g : positive;
    divisor_width_g  : positive
  );
  port (
    clk       : in  std_logic;
    reset     : in  std_logic;
    dividend  : in  signed(dividend_width_g-1 downto 0); -- numerator
    divisor   : in  signed(divisor_width_g-1 downto 0);  -- denominator
    start     : in  std_logic;
    quotient  : out signed(dividend_width_g-1 downto 0); -- result
    remainder : out signed(divisor_width_g-1 downto 0);
    finished  : out std_logic
  );
end entity;


architecture rtl of signed_division is

  signal dividendu  : signed(dividend_width_g-1 downto 0);
  signal divisoru   : signed(divisor_width_g-1 downto 0);
  signal quotientu  : unsigned(dividend_width_g-2 downto 0);
  signal remainderu : unsigned(divisor_width_g-2 downto 0);
  signal finishedu  : std_logic;
  signal negq       : std_logic;
  signal negd       : std_logic;

begin

  -- "10..00" => "0..00" when converted to unsigned as it has one less value in the natural range.
  assert to_integer(dividend) /= -2**(dividend_width_g-1)
    report "signed_division: No unsigned natural to match dividend = " & to_string(to_integer(dividend))
    severity error;

  assert to_integer(divisor) /= -2**(divisor_width_g-1)
    report "signed_division: No unsigned natural to match divisor = " & to_string(to_integer(divisor))
    severity error;

  dividendu <= abs(dividend);
  divisoru  <= abs(divisor);

  unsigned_division_i : entity work.unsigned_division
    generic map (
      dividend_width_g => dividend_width_g-1,
      divisor_width_g  => divisor_width_g-1
    )
    port map (
      clk       => clk,
      reset     => reset,
      dividend  => unsigned(dividendu(dividend'high-1 downto 0)),
      divisor   => unsigned(divisoru(divisor'high-1 downto 0)),
      start     => start,
      quotient  => quotientu,
      remainder => remainderu,
      finished  => finishedu
    );

  process(clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        quotient  <= (others => '0');
        remainder <= (others => '0');
        finished  <= '0';
        negq      <= '0';
        negd      <= '0';
      else
        finished <= finishedu;

        -- Need to remember these in case the inputs change after start asserted
        if start = '1' then
          negq <= dividend(dividend'high) xor divisor(divisor'high);
          negd <= dividend(dividend'high);
        end if;

        if negq = '1' then
          quotient <= resize(signed('0' & quotientu) * to_signed(-1, 2), quotient'length);
        else
          quotient <= signed('0' & quotientu);
        end if;

        if negd = '1' then
          remainder <= resize(signed('0' & remainderu) * to_signed(-1, 2), remainder'length);
        else
          remainder <= signed('0' & remainderu);
        end if;
      end if;
    end if;
  end process;

end architecture;
