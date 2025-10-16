-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- Originally generated from a Xilinx RAM template, but amended in several ways:
--  1) Function 'clogb2' has been removed as it is neater to avoid needing it in the
--     first place by specifying the address width.
--  2) RAM initialisation has been stripped out.
--  3) The generate statement used for the output register has been made VHDL-2008
--     using an 'else generate' clause.
--  4) The interface has been simplified to be compatible with sp_ram.vhdl and tdp_ram.vhdl.
--
-- Reference: https://docs.amd.com/r/en-US/ug901-vivado-synthesis/RAM-Inference-Simple-Dual-Port-Record-VHDL
--
-------------------------------------------------------------------------------------

library ieee;
  use ieee.std_logic_1164.all;

entity sdp_ram is
  generic (
    addr_width_g      : integer := 10;
    data_width_g      : integer := 32;
    output_register_g : boolean := true;
    ram_style_g       : string  := ""
  );
  port (
    clk   : in  std_logic;
    we    : in  std_logic;
    ena   : in  std_logic;
    raddr : in  std_logic_vector(addr_width_g-1 downto 0);
    waddr : in  std_logic_vector(addr_width_g-1 downto 0);
    din   : in  std_logic_vector(data_width_g-1 downto 0);
    dout  : out std_logic_vector(data_width_g-1 downto 0)
  );
end entity;


library ieee;
-- Quartus Prime Ver 23.1 could not find this standard library
--  use ieee.numeric_std_unsigned.all;
  use ieee.numeric_std.all;

architecture common of sdp_ram is

  type mem_array_t is array(integer range<>) of std_logic_vector(data_width_g-1 downto 0);

  signal ram      : mem_array_t(0 to 2**addr_width_g-1);
  signal ram_data : std_logic_vector(data_width_g-1 downto 0);

  -- Intel/Altera
  attribute ramstyle  : string;
  -- Xilinx
  attribute ram_style : string;
  -- Cyclone V: "M10K", "MLAB", "logic"
  attribute ramstyle  of ram : signal is ram_style_g;
  attribute ram_style of ram : signal is ram_style_g;

begin

  process(clk)
  begin
    if rising_edge(clk) then
      if ena = '1' then
        if we = '1' then
          ram(to_integer(unsigned(waddr))) <= din;
        end if;
        ram_data <= ram(to_integer(unsigned(raddr)));
      end if;
    end if;
  end process;

  output_register : if output_register_g generate
    --  Following code generates HIGH_PERFORMANCE (use output register)
    --  Following is a 2 clock cycle read latency with improved clock-to-out timing
    process(clk)
    begin
      if rising_edge(clk) then
        dout <= ram_data;
      end if;
    end process;

  else generate
    --  Following code generates LOW_LATENCY (no output register)
    --  Following is a 1 clock cycle read latency at the cost of a longer clock-to-out timing
    dout <= ram_data;
  end generate;

end architecture;
