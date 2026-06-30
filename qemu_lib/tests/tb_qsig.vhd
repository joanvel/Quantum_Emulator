library ieee;
library qemu_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use qemu_lib.qemu_pkg.all;

entity tb_qsig is
end entity tb_qsig;

architecture tb of tb_qsig is
    -- Constants
    constant TIME_PERIOD    : time  := 20 ns;
    -- Component signals
    signal clock_i          : std_logic := '0';
    signal reset_i          : std_logic := '0';
    signal q0_i             : unsigned(LOG2_MAX_QUBITS - 1 downto 0)    := (others  => '0');
    signal q1_i             : unsigned(LOG2_MAX_QUBITS - 1 downto 0)    := (others  => '0');
    signal q_hi_i           : std_logic_vector(MAX_QUBITS - 1 downto 0) := (others  => '0');
    signal q_lo_i           : std_logic_vector(MAX_QUBITS - 1 downto 0) := (others  => '0');
    signal tvalid_i         : std_logic := '0';
    signal almost_full_i    : std_logic := '0';
    signal state0_o         : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal state1_o         : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal state2_o         : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal state3_o         : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal tvalid_o         : std_logic;
    signal tready_o         : std_logic;

    -- Debug signals
    signal temp_o           : unsigned(MAX_QUBITS - 3 downto 0);
begin
    -- Clock signal
    clk_proc:   process
    begin
        clock_i <=  '0';
        wait for TIME_PERIOD / 2;
        clock_i <=  '1';
        wait for TIME_PERIOD / 2;
    end process clk_proc;

    -- Reset signal
    reset_proc: process
    begin
        reset_i <= '1';
        wait for 40 ns;
        reset_i <= '0';
        wait;
    end process reset_proc;

    -- Component instantation
    qemu_qsig_inst: entity qemu_lib.qemu_qsig
        port map (
            clock_i         => clock_i,
            reset_i         => reset_i,
            q0_i            => q0_i,
            q1_i            => q1_i,
            q_hi_i          => q_hi_i,
            q_lo_i          => q_lo_i,
            tvalid_i        => tvalid_i,
            almost_full_i   => almost_full_i,
            state0_o        => state0_o,
            state1_o        => state1_o,
            state2_o        => state2_o,
            state3_o        => state3_o,
            tvalid_o        => tvalid_o,
            tready_o        => tready_o

            ,temp_o         => temp_o
        );

    -- Signal generation
    ----------------------------------------------------------------------------------------
    q0_i            <= "00000";
    q1_i            <= "00001";
    q_hi_i          <= X"00000000";
    q_lo_i          <= X"00000000";
    tvalid_i        <= '1';
    almost_full_i   <= '0';
    ----------------------------------------------------------------------------------------

end tb;