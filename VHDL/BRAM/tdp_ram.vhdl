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
--  4) The interface has been simplified to be compatible with sp_ram.vhdl and sdp_ram.vhdl.
--
-- Reference: https://docs.amd.com/r/en-US/ug901-vivado-synthesis/RAM-Inference-True-Dual-Port-Record-VHDL
--
-- Note:
-- -----
--
-- (vcom-1236) Shared variables must be of a protected type.
-- [Synth 8-4747] shared variables must be of a protected type
--
-- The shared variable usage cannot be replaced by a protected type as Vivado
-- complains during synthesis.
--
-- [Synth 8-6750] Unsupported VHDL type protected. This is not suited for Synthesis
--
-- Therefore this aspect of the VHDL code cannot be updated to VHDL-2008.
--
-------------------------------------------------------------------------------------

library ieee;
  use ieee.std_logic_1164.all;

entity tdp_ram is
  generic (
    data_width_g      : integer := 8;
    addr_width_g      : integer := 4;
    output_register_g : boolean := true
    --ram_style_g       : string  := ""
  );
  port (
    clk_a  : in  std_logic;
    addr_a : in  std_logic_vector(addr_width_g-1 downto 0);
    din_a  : in  std_logic_vector(data_width_g-1 downto 0);
    we_a   : in  std_logic;
    ena_a  : in  std_logic;
    dout_a : out std_logic_vector(data_width_g-1 downto 0) := (others => '0');

    clk_b  : in  std_logic;
    addr_b : in  std_logic_vector(addr_width_g-1 downto 0);
    din_b  : in  std_logic_vector(data_width_g-1 downto 0);
    we_b   : in  std_logic;
    ena_b  : in  std_logic;
    dout_b : out std_logic_vector(data_width_g-1 downto 0) := (others => '0')
  );
end entity;


library ieee;
-- Quartus Prime Ver 23.1 could not find this standard library
--  use ieee.numeric_std_unsigned.all;
  use ieee.numeric_std.all;

architecture vivado_only of tdp_ram is
  -- Taken from:
  -- https://adaptivesupport.amd.com/s/question/0D54U00007gr80iSAA/how-to-simulate-inferred-dual-port-dual-clock-block-rams?language=en_US

  -- Define the memory array type
  type mem_array_t is array (0 to 2**addr_width_g-1) of std_logic_vector(data_width_g-1 downto 0);
  -- Declare the signal for the RAM
  signal ram : mem_array_t := (others => (others => '0'));

  signal ram_data_a : std_logic_vector(data_width_g-1 downto 0);
  signal ram_data_b : std_logic_vector(data_width_g-1 downto 0);

begin

  -- Single process for concurrent access
  process (clk_a, clk_b)
  begin
    -- Clock A port operations
    if rising_edge(clk_a) then
      if ena_a = '1' then
        if we_a = '1' then
          ram(to_integer(unsigned(addr_a))) <= din_a;  -- Write operation
        end if;
        ram_data_a <= ram(to_integer(unsigned(addr_a))); -- Read operation (can read previous cycle's data)
      end if;
    end if;

    -- Clock B port operations
    if rising_edge(clk_b) then
      if ena_a = '1' then
        if we_b = '1' then
          ram(to_integer(unsigned(addr_b))) <= din_b;  -- Write operation
        end if;
        ram_data_b <= ram(to_integer(unsigned(addr_b))); -- Read operation (can read previous cycle's data)
      end if;
    end if;
  end process;

  output_register : if output_register_g generate
    --  Following code generates HIGH_PERFORMANCE (use output register)
    --  Following is a 2 clock cycle read latency with improved clock-to-out timing
    process(clk_a)
    begin
      if rising_edge(clk_a) then
        dout_a <= ram_data_a;
      end if;
    end process;

    process(clk_b)
    begin
      if rising_edge(clk_b) then
        dout_b <= ram_data_b;
      end if;
    end process;
  else generate
      --  Following code generates LOW_LATENCY (no output register)
      --  Following is a 1 clock cycle read latency at the cost of a longer clock-to-out timing
      dout_a <= ram_data_a;
      dout_b <= ram_data_b;
  end generate;

end architecture;


library ieee;
-- Quartus Prime Ver 23.1 could not find this standard library
--  use ieee.numeric_std_unsigned.all;
  use ieee.numeric_std.all;

architecture shdvar of tdp_ram is

  --  Xilinx True Dual Port RAM No Change Dual Clock
  --  This code implements a parameterizable true dual port memory (both ports can read and write).
  --  This is a no change RAM which retains the last read value on the output during writes
  --  which is the most power efficient mode.
  --  If a reset or enable is not necessary, it may be tied off or removed from the code.

  signal ram_data_a : std_logic_vector(data_width_g-1 downto 0);
  signal ram_data_b : std_logic_vector(data_width_g-1 downto 0);

  -- Define the memory array type
  type mem_array_t is array (0 to 2**addr_width_g-1) of std_logic_vector(data_width_g-1 downto 0);
  -- Define RAM - Do not use VHDL Protected types for synthesis!
  -- ERROR: [Synth 8-6750] Unsupported VHDL type protected. This is not suited for Synthesis [.../inferred_ram.vhdl:xx]
  -- WARNING: [Synth 8-4747] shared variables must be of a protected type [.../inferred_ram.vhdl:xx]
  shared variable ram : mem_array_t := (others => (others => '0'));

begin

  process(clk_a)
  begin
    if rising_edge(clk_a) then
      if ena_a = '1' then
        if we_a = '1' then
          ram(to_integer(unsigned(addr_a))) := din_a;
        else
          ram_data_a <= ram(to_integer(unsigned(addr_a)));
        end if;
      end if;
    end if;
  end process;

  process(clk_b)
  begin
    if rising_edge(clk_b) then
      if ena_b = '1' then
        if we_b = '1' then
          ram(to_integer(unsigned(addr_b))) := din_b;
        else
          ram_data_b <= ram(to_integer(unsigned(addr_b)));
        end if;
      end if;
    end if;
  end process;

  output_register : if output_register_g generate
    --  Following code generates HIGH_PERFORMANCE (use output register)
    --  Following is a 2 clock cycle read latency with improved clock-to-out timing
    process(clk_a)
    begin
      if rising_edge(clk_a) then
        dout_a <= ram_data_a;
      end if;
    end process;

    process(clk_b)
    begin
      if rising_edge(clk_b) then
        dout_b <= ram_data_b;
      end if;
    end process;
  else generate
    --  Following code generates LOW_LATENCY (no output register)
    --  Following is a 1 clock cycle read latency at the cost of a longer clock-to-out timing
    dout_a <= ram_data_a;
    dout_b <= ram_data_b;
  end generate;

end architecture;
