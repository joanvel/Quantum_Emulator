library ieee;
library qemu_lib;
library cmpx_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use qemu_lib.qemu_pkg.all;
use cmpx_lib.cmpx_pkg.all;

entity qemu_qsig is
    port (
        clock_i         : in    std_logic;
        reset_i         : in    std_logic;
        q0_i            : in    unsigned(LOG2_MAX_QUBITS - 1 downto 0);
        q1_i            : in    unsigned(LOG2_MAX_QUBITS - 1 downto 0);
        q_hi_i          : in    std_logic_vector(MAX_QUBITS - 1 downto 0);
        q_lo_i          : in    std_logic_vector(MAX_QUBITS - 1 downto 0);
        tvalid_i        : in    std_logic;
        almost_full_i   : in    std_logic;
        state0_o        : out   std_logic_vector(MAX_QUBITS - 1 downto 0);
        state1_o        : out   std_logic_vector(MAX_QUBITS - 1 downto 0);
        state2_o        : out   std_logic_vector(MAX_QUBITS - 1 downto 0);
        state3_o        : out   std_logic_vector(MAX_QUBITS - 1 downto 0);
        tvalid_o        : out   std_logic;
        tready_o        : out   std_logic
        ;temp_o         : out   unsigned(MAX_QUBITS - 3 downto 0)
    );
end entity qemu_qsig;

architecture rtl of qemu_qsig is
    -- Keep Data Signals
    ----------------------------------------------------------------------------------------
    signal s_keep_cond          : std_logic;
    signal s_keep_data_q0_i     : unsigned(LOG2_MAX_QUBITS - 1 downto 0);
    signal s_keep_data_q1_i     : unsigned(LOG2_MAX_QUBITS - 1 downto 0);
    signal s_keep_data_q_hi_i   : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_keep_data_q_lo_i   : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_keep_tvalid        : std_logic;
    ----------------------------------------------------------------------------------------
    -- DEMUX Phase Signals
    ----------------------------------------------------------------------------------------
    signal s_demux_q0       : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_demux_q1       : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_demux_q_hi     : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_demux_q_lo     : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_demux_tvalid   : std_logic;
    ----------------------------------------------------------------------------------------
    -- Quantum State Index Generation Phase (QSIG Phase)
    ----------------------------------------------------------------------------------------
    -- Array of counts
    type count_array_t  is array (0 to MAX_QUBITS - 1) of unsigned(MAX_QUBITS - 3 downto 0);

    signal s_qsig_q0_i      : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_q1_i      : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_q_hi_i    : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_q_lo_i    : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_count_i   : count_array_t;
    signal s_qsig_end_i     : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_count_o   : count_array_t;
    signal s_qsig_state0_o  : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_state1_o  : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_state2_o  : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_state3_o  : std_logic_vector(MAX_QUBITS - 1 downto 0);
    signal s_qsig_end_o     : std_logic_vector(MAX_QUBITS - 1 downto 0);

    signal s_qsig_tvalid    : std_logic_vector(MAX_QUBITS - 1 downto 0);
    ----------------------------------------------------------------------------------------
    -- Counter Signals
    ----------------------------------------------------------------------------------------
    signal s_counter    : unsigned(MAX_QUBITS - 3 downto 0);
    ----------------------------------------------------------------------------------------
begin
    -- Keep data
    ----------------------------------------------------------------------------------------
    keep_proc:  process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            if (s_keep_cond = '1') then
                s_keep_data_q0_i    <= q0_i;
                s_keep_data_q1_i    <= q1_i;
                s_keep_data_q_hi_i  <= q_hi_i;
                s_keep_data_q_lo_i  <= q_lo_i;
            end if;
        end if;
    end process keep_proc;
    -- tvalid
    keep_tvalid:    process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_keep_tvalid   <= '0';
        elsif (rising_edge(clock_i)) then
            if (s_keep_cond = '1') then
                s_keep_tvalid       <= tvalid_i;
            else
                s_keep_tvalid       <= s_keep_tvalid and not(s_qsig_end_o(s_qsig_end_o'length - 1));
            end if;
        end if;
    end process keep_tvalid;
    tready_o    <= s_keep_cond; -- If we take data from the input, we will ask for another inmediatly
    -- Keep Condition
    keep_cond_proc: process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_keep_cond <= '1';
        elsif (rising_edge(clock_i)) then
            s_keep_cond <= (s_keep_cond and not(tvalid_i)) or s_qsig_end_o(s_qsig_end_o'length - 1);
        end if;
    end process keep_cond_proc;
    ----------------------------------------------------------------------------------------
    -- DEMUX Phase
    ----------------------------------------------------------------------------------------
    demux_proc: process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            s_demux_q0  <= (
                others                          => '0'
            );
            s_demux_q0(to_integer(s_keep_data_q0_i))    <= '1';
            s_demux_q1  <= (
                others                          => '0'
            );
            s_demux_q1(to_integer(s_keep_data_q1_i))    <= '1';
            s_demux_q_hi    <= s_keep_data_q_hi_i;
            s_demux_q_lo    <= s_keep_data_q_lo_i;
        end if; 
    end process;
    -- tvalid
    demux_tvalid_proc:  process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_demux_tvalid  <= '0';
        elsif (rising_edge(clock_i)) then
            s_demux_tvalid  <= s_keep_tvalid and not(almost_full_i) and not(s_qsig_end_o(s_qsig_end_o'length - 1)); -- Check later
        end if;
    end process;
    ----------------------------------------------------------------------------------------
    -- Quantum State Index Generation Phase (QSIG Phase)
    ----------------------------------------------------------------------------------------
    -- QSIG
    s_qsig_q0_i                                     <= s_demux_q0;
    s_qsig_q1_i                                     <= s_demux_q1;
    s_qsig_q_hi_i                                   <= s_demux_q_hi;
    s_qsig_q_lo_i                                   <= s_demux_q_lo;
    s_qsig_count_i(0)                               <= s_counter;
    s_qsig_count_i(1 to s_qsig_count_i'length - 1)  <= s_qsig_count_o(0 to s_qsig_count_o'length - 2);
    s_qsig_end_i(0)                                 <= '1';
    s_qsig_end_i(s_qsig_end_i'length - 1 downto 1)  <= s_qsig_end_o(s_qsig_end_i'length - 2 downto 0);
    qsig_gen:   for i in 0 to q_hi_i'length - 1 generate
        qsig_node_inst: entity qemu_lib.qemu_qsig_node
            port map (
                clock_i     => clock_i,
                reset_i     => reset_i,
                q0_i        => s_qsig_q0_i(i),
                q1_i        => s_qsig_q1_i(i),
                q_hi_i      => s_qsig_q_hi_i(i),
                q_lo_i      => s_qsig_q_lo_i(i),
                count_i     => s_qsig_count_i(i),
                end_i       => s_qsig_end_i(i),
                count_o     => s_qsig_count_o(i),
                state0_o    => s_qsig_state0_o(i),
                state1_o    => s_qsig_state1_o(i),
                state2_o    => s_qsig_state2_o(i),
                state3_o    => s_qsig_state3_o(i),
                end_o       => s_qsig_end_o(i)
            );
    end generate qsig_gen;
    -- tvalid logic
    qsig_tvalid_proc:   process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_qsig_tvalid   <= (
                others  => '0'
            );
        elsif (rising_edge(clock_i)) then
            s_qsig_tvalid(0)    <=  s_demux_tvalid;
            for i in 1 to s_qsig_tvalid'length - 2 loop
                s_qsig_tvalid(i)    <= s_qsig_tvalid(i - 1) and not(s_qsig_end_o(s_qsig_end_o'length - 1));
            end loop;
            s_qsig_tvalid(s_qsig_tvalid'length - 1) <= s_qsig_tvalid(s_qsig_tvalid'length - 2);
        end if;
    end process;
    ----------------------------------------------------------------------------------------
    -- Allign Phase
    ----------------------------------------------------------------------------------------
    state3_o(state3_o'length - 1)   <= s_qsig_state3_o(s_qsig_state3_o'length - 1);
    state2_o(state2_o'length - 1)   <= s_qsig_state2_o(s_qsig_state2_o'length - 1);
    state1_o(state1_o'length - 1)   <= s_qsig_state1_o(s_qsig_state1_o'length - 1);
    state0_o(state0_o'length - 1)   <= s_qsig_state0_o(s_qsig_state0_o'length - 1);
    allign_gen: for i in 0 to state3_o'length - 2 generate
        signal s_allign_reg0    : std_logic_vector(state0_o'length - 2 - i downto 0);
        signal s_allign_reg1    : std_logic_vector(state1_o'length - 2 - i downto 0);
        signal s_allign_reg2    : std_logic_vector(state2_o'length - 2 - i downto 0);
        signal s_allign_reg3    : std_logic_vector(state3_o'length - 2 - i downto 0);
    begin
        allign_proc:    process(clock_i)
        begin
            if (rising_edge(clock_i)) then
                s_allign_reg0(0)    <= s_qsig_state0_o(i);
                s_allign_reg1(0)    <= s_qsig_state1_o(i);
                s_allign_reg2(0)    <= s_qsig_state2_o(i);
                s_allign_reg3(0)    <= s_qsig_state3_o(i);
                for j in 1 to s_allign_reg0'length - 1 loop
                    s_allign_reg0(j)    <= s_allign_reg0(j - 1);
                    s_allign_reg1(j)    <= s_allign_reg1(j - 1);
                    s_allign_reg2(j)    <= s_allign_reg2(j - 1);
                    s_allign_reg3(j)    <= s_allign_reg3(j - 1);
                end loop;
            end if;
        end process allign_proc;
        state3_o(i) <= s_allign_reg3(s_allign_reg3'length - 1);
        state2_o(i) <= s_allign_reg2(s_allign_reg2'length - 1);
        state1_o(i) <= s_allign_reg1(s_allign_reg1'length - 1);
        state0_o(i) <= s_allign_reg0(s_allign_reg0'length - 1);
    end generate allign_gen;
    tvalid_o    <= s_qsig_tvalid(s_qsig_tvalid'length - 1);

    ----------------------------------------------------------------------------------------
    -- Counting Phase
    ----------------------------------------------------------------------------------------
    counter_proc:   process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_counter   <= (
                others  => '0'
            );
        elsif (rising_edge(clock_i)) then
            if (s_qsig_end_o(s_qsig_end_o'length - 1) = '1') then
                s_counter   <= (
                    others  => '0'
                );
            elsif (almost_full_i = '1' or s_demux_tvalid = '0') then
                s_counter   <= s_counter;
            else
                s_counter <= s_counter + "1";
            end if;
        end if;
    end process counter_proc;
    ----------------------------------------------------------------------------------------

    -- Debug
    temp_o  <= s_counter;
end rtl;