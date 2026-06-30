library ieee;
library qemu_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use qemu_lib.qemu_pkg.all;

entity qemu_bttfly_gen is
    port (
        clock_i         : in    std_logic;
        reset_i         : in    std_logic;
        qubit_index_i   : in    qubit_index_t;
        control_i       : in    control_t;
        tvalid_i        : in    std_logic;
        addr_o          : out   bfly_block_t;
        tvalid_o        : out   std_logic_vector(3 downto 0);
        tlast_o         : out   std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of qemu_bttfly_gen is
    -- Size of the Or tree
    constant OR_TREE_SIZE   : positive  := positive(ceil(log2(real(QUBITS_PER_CORE + 2))));
    -- Number of or tree inputs
    constant OR_TREE_NUM_INPUTS             : positive  := 2 ** OR_TREE_SIZE;

    type state_t        is array (0 to OR_TREE_NUM_INPUTS - 1) of unsigned(MAX_QUBITS - 1 downto 0);
    -- Demux Phase Signals
    ---------------------------------------------------------------------------
    signal  s_demux_state   : state_t;
    signal  s_demux_tvalid  : std_logic;
    ---------------------------------------------------------------------------
    -- OR Phase signals
    ---------------------------------------------------------------------------
    type or_tree_t  is array (0 to OR_TREE_SIZE - 1)  of state_t;

    signal s_or_tree    : or_tree_t;
    signal s_or_tvalid  : std_logic_vector(OR_TREE_SIZE - 1 downto 0);
    ---------------------------------------------------------------------------
    -- Add phase signals
    ---------------------------------------------------------------------------
    signal s_add_or     : unsigned(MAX_QUBITS - 1 downto 0);
    signal s_add_add    : unsigned(MAX_QUBITS - 1 downto 0);

    signal s_add_or_tvalid  : std_logic;
    signal s_add_add_tvalid : std_logic;
    ---------------------------------------------------------------------------
    -- Addr gen signals
    ---------------------------------------------------------------------------
    signal s_tvalid_o   : std_logic_vector(SIZE_ARRAY - 1 downto 0);
    signal s_tlast_o    : std_logic_vector(SIZE_ARRAY - 1 downto 0);
    ---------------------------------------------------------------------------
begin
    -- Demux Phase
    ---------------------------------------------------------------------------
    -- We register the result of demux and the control signals
    demux_state_reg:    process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            s_demux_state   <= (
                others  => (
                    others  => '0'
                )
            );
            for i in 0 to qubit_index_i'length - 1 loop
                s_demux_state(i)(to_integer(qubit_index_i(i)))  <= '1';
            end loop;
            s_demux_state(qubit_index_i'length)     <= control_i.high;
            s_demux_state(qubit_index_i'length + 1) <= control_i.low;
        end if;
    end process demux_state_reg;

    demux_tvalid_reg:   process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_demux_tvalid  <= '0';
        elsif (rising_edge(clock_i)) then
            s_demux_tvalid  <= tvalid_i;
        end if;
    end process demux_tvalid_reg;
    ---------------------------------------------------------------------------
    -- OR Tree Phase
    ---------------------------------------------------------------------------
    or_tree_lvl_gen:    for i in 0 to OR_TREE_SIZE - 1 generate
        or_tree_brnch_gen:  for j in 0 to (OR_TREE_NUM_INPUTS / (2 ** (i + 1)) - 1) generate
            or_tree_in_gen: if (i = 0) generate
                or_tree_proc:   process(clock_i)
                begin
                    if (rising_edge(clock_i)) then
                        s_or_tree(i)(j) <= s_demux_state(2 * j) or s_demux_state(2 * j + 1);
                    end if;
                end process or_tree_proc;
                tvalid_or_tree_reg: process(clock_i, reset_i)
                begin
                    s_or_tvalid(i) <= s_demux_tvalid;
                end process tvalid_or_tree_reg;
            end generate or_tree_in_gen;
            or_tree_gen:    if (i > 0) generate
                or_tree_proc:   process(clock_i)
                begin
                    if (rising_edge(clock_i)) then
                        s_or_tree(i)(j) <= s_or_tree(i - 1)(2 * j) or s_or_tree(i - 1)(2 * j + 1);
                    end if;
                end process or_tree_proc;
                tvalid_or_tree_reg: process(clock_i, reset_i)
                begin
                    s_or_tvalid(i) <= s_or_tvalid(i - 1);
                end process tvalid_or_tree_reg;
            end generate or_tree_gen;
        end generate;
    end generate;
    ---------------------------------------------------------------------------
    -- Adder Phase
    ---------------------------------------------------------------------------
    -- OR
    add_or_proc:   process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            if (s_add_add_tvalid = '1') then
                s_add_or    <= s_or_tree(s_or_tree'length - 1)(0) or s_add_add;
            else
                s_add_or    <= s_or_tree(s_or_tree'length - 1)(0);
            end if;
        end if;
    end process add_or_proc;
    -- Or tvalid
    add_or_tvalid_reg:  process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_add_or_tvalid <= '0';
        elsif (rising_edge(clock_i)) then
            s_add_or_tvalid <= s_or_tvalid(s_or_tvalid'length - 1);
        end if;
    end process;
    -- Add
    add_add_proc:   process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            s_add_add   <= s_add_add + "1";
        end if;
    end process;
    -- Add tvalid
    add_add_tvalid_reg: process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_add_add_tvalid    <= '0';
        elsif (rising_edge(clock_i)) then
            s_add_add_tvalid    <= s_add_or_tvalid;
        end if;
    end process add_add_tvalid_reg;
    ---------------------------------------------------------------------------
    -- Addres generation phase (These will need to be changed if the number of qubits change)
    ---------------------------------------------------------------------------
    addr_gen_proc:   process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            -- 00
            addr_o(0)   <= s_add_or and not(s_demux_state(qubit_index_i'length + 1)) and 
                            not(s_demux_state(qubit_index_i'length - 1)) and
                            not(s_demux_state(qubit_index_i'length - 2));
            -- 01
            addr_o(1)   <= s_add_or and not(s_demux_state(qubit_index_i'length + 1)) and
                            not(s_demux_state(qubit_index_i'length - 1));
            -- 10
            addr_o(2)   <= s_add_or and not(s_demux_state(qubit_index_i'length + 1)) and
                            not(s_demux_state(qubit_index_i'length - 2));
            -- 11
            addr_o(3)   <= s_add_or and not(s_demux_state(qubit_index_i'length + 1));
        end if;
    end process;

    -- tvalid
    addr_gen_tvalid_reg:    process(clock_i, reset_i)
        variable v_temp : std_logic := '0';
    begin
        if (reset_i = '1') then
            s_tvalid_o  <= (
                others  => '0'
            );
            s_tlast_o   <= (
                others  => '0'
            );
        elsif (rising_edge(clock_i)) then
            s_tvalid_o(0)   <= s_add_or_tvalid;
            for i in 0 to s_tlast_o(0)'length - 1 loop
                v_temp  := v_temp or s_add_or(i);
            end loop;
            s_tlast_o(0)    <= v_temp;
        end if;
    end process;

    -- tlast

    ---------------------------------------------------------------------------

    -- Debug (remove later)
    ---------------------------------------------------------------------------
    addr_o(0)   <= s_or_tree(s_or_tree'length - 1)(0);
    ---------------------------------------------------------------------------
end rtl;