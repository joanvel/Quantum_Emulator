-- When has mac input, latency equal to 4 cycles
-- When not, 3 Cycles
-- Passing the data input to the next node has just 1 cycle of latency

library ieee;
library cmpx_lib;
library int_ext_lib;
library qemu_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use cmpx_lib.cmpx_pkg.all;
use qemu_lib.qemu_gates_pkg.all;
use int_ext_lib.int_ext_pkg.INT_EXT_WIDTH;

entity qemu_sys_node is
    generic(
        LOG2_NUM_GATES  : positive  := 4;
        ROW_POS         : integer range 0 to SIZE_ARRAY - 1 := 3;
        COL_POS         : integer range 0 to SIZE_ARRAY - 1 := 3
    );
    port (
        clock_i         : in    std_logic;
        data_i          : in    cmpx_t;
        gate_sel_i      : in    unsigned(LOG2_NUM_GATES - 1 downto 0);
        mac_i           : in    cmpx2_t;
        data_o          : out   cmpx_t;
        mac_o           : out   cmpx2_t;
        gate_sel_o      : out   unsigned(LOG2_NUM_GATES - 1 downto 0)
    );
end entity qemu_sys_node;

architecture rtl of qemu_sys_node is
    -- Data and Gate register
    ---------------------------------------------------------------------------
    signal s_reg_coeff  : cmpx_t;
    signal s_reg_data_i : cmpx_t;
    ---------------------------------------------------------------------------
    -- Multiplication Phase signals
    ---------------------------------------------------------------------------

    signal s_mult_result    : cmpx2_t;
    ---------------------------------------------------------------------------
    -- Acumulation phase
    ---------------------------------------------------------------------------
    signal s_ac_result  : cmpx2_t;
    ---------------------------------------------------------------------------
begin
    -- Data and Gate register (1 Cycle)
    ---------------------------------------------------------------------------
    data_n_gate_reg:    process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            -- We get the coefficient of the gate
            s_reg_coeff <= (
                re  => (
                    to_signed(GATE_RE_RAT(to_integer(gate_sel_i))(ROW_POS)(COL_POS), INT_EXT_WIDTH),
                    to_signed(GATE_RE_IRR(to_integer(gate_sel_i))(ROW_POS)(COL_POS), INT_EXT_WIDTH)
                ),
                im  => (
                    to_signed(GATE_IM_RAT(to_integer(gate_sel_i))(ROW_POS)(COL_POS), INT_EXT_WIDTH),
                    to_signed(GATE_IM_IRR(to_integer(gate_sel_i))(ROW_POS)(COL_POS), INT_EXT_WIDTH)
                )
            );
            s_reg_data_i    <= data_i;
        end if;
    end process data_n_gate_reg;
    ---------------------------------------------------------------------------
    -- Multiplication phase (3 Cycles)
    ---------------------------------------------------------------------------
    cmpx_mult_inst: entity cmpx_lib.cmpx_mult
        port map (
            clock_i     => clock_i,
            a_i         => s_reg_data_i,
            b_i         => s_reg_coeff,
            result_o    => s_mult_result
        );
    ---------------------------------------------------------------------------
    -- Acumulation phase
    ---------------------------------------------------------------------------
    -- All the rows, except the first row has an adder
    ac_mac_gen: if (ROW_POS > 0) generate
        ac_mac_proc:    process(clock_i)
        begin
            if (rising_edge(clock_i)) then
                s_ac_result <= s_mult_result + mac_i;
            end if;
        end process ac_mac_proc;
    end generate ac_mac_gen;
    ac_mac_0x_gen:  if (ROW_POS = 0) generate
        ac_mac_proc:    process (clock_i)
        begin
            if (rising_edge(clock_i)) then
                s_ac_result <= s_mult_result;
            end if;
        end process ac_mac_proc;
    end generate ac_mac_0x_gen;
    ---------------------------------------------------------------------------
    -- Output Interface
    ---------------------------------------------------------------------------
    data_o  <= s_reg_data_i;
    mac_o   <= s_ac_result;
    -- gate_sel_o has one cycle of latency
    gate_sel0_o_proc:   process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            gate_sel_o <= gate_sel_i;
        end if;
    end process gate_sel0_o_proc;
    ---------------------------------------------------------------------------
end rtl;