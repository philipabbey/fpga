-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- Reference: https://www.intel.com/content/www/us/en/docs/programmable/683082/24-2/true-dual-port-synchronous-ram.html
--
-- Modified from true dual port (single clock) as given to be a simpler single port RAM.
--
-------------------------------------------------------------------------------------

library ieee;
  use ieee.std_logic_1164.all;

entity sp_ram_intel is
  generic(
    DATA_WIDTH : natural := 8;
    ADDR_WIDTH : natural := 6
  );
  port(
    clk  : in  std_logic;
    addr : in  natural range 0 to 2**ADDR_WIDTH - 1;
    data : in  std_logic_vector((DATA_WIDTH-1) downto 0);
    we   : in  std_logic := '1';
    q    : out std_logic_vector((DATA_WIDTH -1) downto 0)
  );
end entity;


architecture rtl of sp_ram_intel is

  -- Build a 2-D array type for the RAM
  subtype word_t is std_logic_vector((DATA_WIDTH-1) downto 0);
  type memory_t is array(2**ADDR_WIDTH-1 downto 0) of word_t;

  -- Declare the RAM signal.  
  signal ram : memory_t;

  -- Register to hold the address 
  signal addr_reg : natural range 0 to 2**ADDR_WIDTH-1;

  -- Intel/Altera
  attribute ramstyle : string;
  -- Cyclone V: "M10K", "MLAB", "logic"
  attribute ramstyle of ram : signal is "no_rw_check, MLAB";

begin

  process(clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        ram(addr) <= data;
      end if;

      -- Register the address for reading
      addr_reg <= addr;
    end if;
  end process;

  q <= ram(addr_reg);

end architecture;
