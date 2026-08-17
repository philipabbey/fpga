-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- Non-restoring (slow) division method for unsigned numbers only.
--
-- Reference:
--  1. https://en.wikipedia.org/wiki/Division_algorithm#Non-restoring_division
--  2. https://www.youtube.com/watch?v=l3fM0XslOS0
--
-- P A Abbey, 7 November 2025
--
-------------------------------------------------------------------------------------

--
--          {quotient, remainder}
--         -----------
-- divisor ) dividend
--
-- NB. remainder = dividend - (divisor x quotient)
--
-- Worked example:
-- Reference: https://web.ece.ucsb.edu/~parhami/pres_folder/f31-book-arith-pres-pt4.pdf
--
-- 117 / 10 = 11 rem 7
-- +10 = 01010
-- -10 = 10110
--
--   SDDDD
--    01110101 117
-- ---------------
--   01110101   2x
-- + 10110     -10
-- ---------------
--  x00100101  +ve => q(3) <= '1'
-- ---------------
--   01001010   2x
-- + 10110     -10
-- ---------------
--  x1111101   -ve => q(2) <= '0'
-- ---------------
--   111101     2x
-- + 01010     +10
-- ---------------
--  x010001    +ve => q(1) <= '1'
-- ---------------
--   10001      2x
-- + 10110     -10
-- ---------------
--   00111     +ve => q(0) <= '1' + remainder =  7
--                    q = "1011"    quotient  = 11
--
--
-- Re-worked example:
--
-- 117 / 10 = 11 rem 7
-- +10 = 01010
-- -10 = 10110
--
--    01110101 117
-- +  10110    -10
-- ---------------
--   x00100101 +ve => q(3) <= '1'
-- ---------------
--     0100101
-- +   10110   -10
-- ---------------
--    x1111101 -ve => q(2) <= '0'
-- ---------------
--      111101
-- +    01010  +10
-- ---------------
--     x010001 +ve => q(1) <= '1'
-- ---------------
--       10001
-- +     10110 -10
-- ---------------
--       00111 +ve => q(0) <= '1' + remainder =  7
--                    q = "1011"    quotient  = 11
--
-- Note this requires the arithmetic to be 8-bits instead of 5-bits.


library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity unsigned_division is
  generic (
    dividend_width_g : positive;
    divisor_width_g  : positive
  );
  port (
    clk       : in  std_logic;
    reset     : in  std_logic;
    dividend  : in  unsigned(dividend_width_g-1 downto 0); -- numerator
    divisor   : in  unsigned(divisor_width_g-1 downto 0);  -- denominator
    start     : in  std_logic;
    quotient  : out unsigned(dividend_width_g-1 downto 0); -- result
    remainder : out unsigned(divisor_width_g-1 downto 0);
    finished  : out std_logic
  );
end entity;


architecture rtl of unsigned_division is

  constant zeros : unsigned(dividend_width_g-1 downto 0) := (others => '0');

  signal enable    : std_logic;
  signal count     : natural range 0 to dividend_width_g-1;
  signal divisor_r : unsigned(divisor_width_g-1 downto 0);

begin

  process(clk)
    variable temp : unsigned(divisor_width_g+dividend_width_g downto 0);
  begin
    if rising_edge(clk) then
      if reset = '1' then
        enable    <= '0';
        finished  <= '0';
        count     <= 0;
        quotient  <= (others => '0');
        remainder <= (others => '0');
      else
        -- Default values
        finished <= '0';

        if enable = '0' then
          if start = '1' then
            count     <= dividend_width_g-1;
            remainder <= (others => '0');
            quotient  <= dividend;
            enable    <= '1';
            divisor_r <= divisor;
          end if;
        else
          -- Trial subtraction
          temp := (remainder(remainder'high downto 0) & quotient & '0') - ('0' & divisor_r & zeros);
          if temp(temp'high) = '1' then -- < 0
            -- Just shift left
            (remainder, quotient) <= remainder(remainder'high-1 downto 0) & quotient & '0';
          else
            -- Shift left and subtract, the top bit will be '0'.
            (remainder, quotient) <= temp(temp'high-1 downto 1) & '1';
          end if;

          if count = 0 then
            enable   <= '0';
            finished <= '1';
          else
            count <= count - 1;
          end if;
        end if;

      end if;
    end if;
  end process;

end architecture;
