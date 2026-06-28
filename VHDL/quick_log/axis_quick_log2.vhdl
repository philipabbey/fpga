-------------------------------------------------------------------------------------
--
-- Distributed under MIT Licence
--   See https://github.com/philipabbey/fpga/blob/main/LICENCE.
--
-------------------------------------------------------------------------------------
--
-- AXI-Stream pipelined quick and dirty log base 2 function for FPGAs.
--
-- References:
--  * https://dspguru.com/dsp/tricks/quick-and-dirty-logarithms/
--  * https://www.youtube.com/watch?v=yZW6kDNSre0
--  * https://www.dsprelated.com/showthread/comp.dsp/7074-1.php
--
-- P A Abbey, 27 June 2026
--
-------------------------------------------------------------------------------------

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.fixed_pkg.all;
library local;

entity axis_quick_log2 is
  generic(
    data_width_g : positive := 16;
    frac_width_g : positive := 4
  );
  port (
    clk         : in  std_logic;
    s_axi_data  : in  std_logic_vector(data_width_g-1 downto 0); -- linear
    s_axi_valid : in  std_logic;
    s_axi_ready : out std_logic;
    -- Should probably be std_logic_vector, but the meaning is lost.
    -- Convert as you see fit.
    m_axi_data  : out ufixed(local.math_pkg.ceil_log(data_width_g, 2)-1 downto -frac_width_g) := (others => '0'); -- log
    m_axi_valid : out std_logic                                                               := '0';
    m_axi_ready : in  std_logic
  );
end entity;


library ieee;
  use ieee.numeric_std_unsigned.all;

architecture rtl of axis_quick_log2 is

  type lut_t is array (0 to 2**frac_width_g-1) of std_logic_vector(frac_width_g-1 downto 0);

  function log2_lut return lut_t is
    use ieee.math_real.log2;
    use ieee.math_real.round;
    variable ret : lut_t;
  begin
    for i in lut_t'range loop
      ret(i) := to_slv(
        integer(round(real(2**frac_width_g) * log2(real(1.0 + real(i)/real(2**frac_width_g))))),
        ret(i)'length
      );
    end loop;
    return ret;
  end function;

  constant log2_frac_lut_c : lut_t := log2_lut;

  function get_msb_pos(val : std_logic_vector) return integer is
  begin
    for i in val'range loop
      if val(i) = '1' then
        return i;
      end if;
    end loop;
    return 0;
  end function;

  signal valid_reg   : std_logic_vector(3 downto 1)              := (others => '0');
  signal ready_stage : std_logic_vector(3 downto 0)              := (others => '0');
  signal linear      : std_logic_vector(data_width_g-1 downto 0) := (others => '0');
  signal msb_idx     : integer range 0 to data_width_g-1         := 0;
  signal msb_idx_d1  : integer range 0 to data_width_g-1         := 0;
  signal msb_idx_d2  : integer range 0 to data_width_g-1         := 0;
  signal mantissa    : std_logic_vector(frac_width_g-1 downto 0) := (others => '0');
  signal fraction    : std_logic_vector(frac_width_g-1 downto 0) := (others => '0');

begin

  process(clk)
  begin
    if rising_edge(clk) then
      if ready_stage(3) = '1' then
        -- Find MSB position (Integer part)
        msb_idx      <= get_msb_pos(s_axi_data);
        linear       <= s_axi_data;
        valid_reg(3) <= s_axi_valid;
      end if;

      if ready_stage(2) = '1' then
        -- Extract fractional bits directly following the leading '1'
        -- Handles boundary cases where remaining bits are fewer than frac_width_g
        mantissa <= (others => '0');
        for j in 0 to frac_width_g-1 loop
          if (msb_idx - 1 - j) >= 0 then
            mantissa(frac_width_g - 1 - j) <= linear(msb_idx - 1 - j); -- XXX s_axi_data delayed by one cycle
          else
            mantissa(frac_width_g - 1 - j) <= '0';
          end if;
        end loop;
        valid_reg(2) <= valid_reg(3);
        msb_idx_d1   <= msb_idx;
      end if;

      if ready_stage(1) = '1' then
        -- Look up fractional bits
        fraction <= log2_frac_lut_c(to_integer(mantissa));
        valid_reg(1) <= valid_reg(2);
        msb_idx_d2   <= msb_idx_d1;
      end if;

      if ready_stage(0) = '1' then
        -- Combined 8-bit result in unsigned fixed point Qm.f format where:
        --  * m = log2(data_width_g)-1
        --  * f = frac_width_g
        m_axi_data  <= to_ufixed(to_slv(msb_idx_d2, local.math_pkg.ceil_log(data_width_g, 2)) & fraction, m_axi_data);
        m_axi_valid <= valid_reg(1);
      end if;

    end if;
  end process;

  ready_gen : for i in 3 downto 1 generate
    ready_stage(i) <= ready_stage(i-1) or not valid_reg(i);
  end generate;

  ready_stage(0) <= m_axi_ready or not m_axi_valid;
  s_axi_ready    <= ready_stage(ready_stage'high);

end architecture;
