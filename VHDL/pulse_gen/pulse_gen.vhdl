-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- RTL for a basic pulse generator.
--
-- P A Abbey, 17 December 2024
--
-------------------------------------------------------------------------------------

library ieee;
  use ieee.std_logic_1164.all;

entity pulse_gen is
  port(
    clk : in  std_logic;
    i   : in  std_logic;
    o   : out std_logic
  );
end entity;


architecture rtl of pulse_gen is

  signal i_d : std_logic;

begin

  process(clk)
  begin
    if rising_edge(clk) then
      i_d <= i;
    end if;
  end process;

  o <= i_d and not i;

end architecture;
