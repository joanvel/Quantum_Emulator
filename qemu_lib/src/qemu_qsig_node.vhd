library ieee;
library qemu_lib;
library cmpx_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use qemu_lib.qemu_pkg.all;
use cmpx_lib.cmpx_pkg.all;

entity qemu_qsig_node is
    port (
        clock_i     : in    std_logic;
        reset_i     : in    std_logic;
        q0_i        : in    std_logic;
        q1_i        : in    std_logic;
        q_hi_i      : in    std_logic;
        q_lo_i      : in    std_logic;
        count_i     : in    unsigned(MAX_QUBITS - 3 downto 0);
        end_i       : in    std_logic;
        count_o     : out   unsigned(MAX_QUBITS - 3 downto 0);
        state0_o    : out   std_logic;
        state1_o    : out   std_logic;
        state2_o    : out   std_logic;
        state3_o    : out   std_logic;
        end_o       : out   std_logic
    );
end entity qemu_qsig_node;

architecture rtl of qemu_qsig_node is
begin
    -- Shift phase
    ----------------------------------------------------------------------------------------
    s_shift_proc:  process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            if ((q0_i or q1_i or q_hi_i or q_lo_i) = '0') then
                count_o <= shift_right(count_i, 1);
            else
                count_o <= count_i;
            end if;
        end if;
    end process s_shift_proc;
    ----------------------------------------------------------------------------------------
    -- State Gen Phase
    ----------------------------------------------------------------------------------------
    state_gen_proc: process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            state0_o    <= q_hi_i or (not(q_lo_i) and not(q0_i) and not(q1_i) and count_i(0));
            state1_o    <= q0_i or q_hi_i or (not(q_lo_i) and not(q1_i) and count_i(0));
            state2_o    <= q1_i or q_hi_i or (not(q_lo_i) and not(q0_i) and count_i(0));
            state3_o    <= q1_i or q0_i or q_hi_i or (not(q_lo_i) and count_i(0));
        end if;
    end process;

    -- end
    state_end_proc: process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            end_o   <= '0';
        elsif(rising_edge(clock_i)) then
            end_o       <= (q1_i or q0_i or q_hi_i or q_lo_i or count_i(0)) and end_i;  -- Tell us if the past bits alows the posibility of being near to the final state
        end if;
    end process state_end_proc;
    ----------------------------------------------------------------------------------------
end rtl;