library ieee;
library cmpx_lib;
library qemu_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use cmpx_lib.cmpx_pkg.all;
use qemu_lib.qemu_gates_pkg.all;

entity qemu_sys_arr is
    generic (
        LOG2_NUM_GATES  : positive  := 4
    );
    port (
        clock_i     : in    std_logic;
        reset_i     : in    std_logic;
        vect_i      : in    cmpx_array_t;
        gate_sel_i  : in    unsigned(LOG2_NUM_GATES - 1 downto 0);
        tvalid_i    : in    std_logic;
        vect_o      : out   cmpx2_array_t;
        tvalid_o    : out   std_logic_vector(SIZE_ARRAY - 1 downto 0)
    );
end entity qemu_sys_arr;

architecture rtl of qemu_sys_arr is
    -- Allign phase signals
    ---------------------------------------------------------------------------
    -- Number of clock cycles required for an input sample entering the first
    -- Systolic node to reach the last node in its corresponding col of the array before processing it.
    constant COL_ARRAY_TRAVERSAL_LATENCY    : integer  := vect_i'length - 1;
    constant TOTAL_TVALID_LATENCY   : positive  := MULT_LATENCY + 2 * vect_i'length;
    type allign_reg_t   is array (0 to COL_ARRAY_TRAVERSAL_LATENCY - 1) of cmpx_t;
    type allign_array_t is array (0 to vect_i'length - 1) of allign_reg_t;

    signal s_allign_reg     : allign_array_t;
    signal s_allign_tvalid  : std_logic_vector(TOTAL_TVALID_LATENCY - 1 downto 0);
    ---------------------------------------------------------------------------
    -- Systolic Array phase signals
    ---------------------------------------------------------------------------
    type gate_sel_row_t is array (0 to vect_i'length - 1) of unsigned(LOG2_NUM_GATES - 1 downto 0);
    type gate_sel_t     is array (0 to vect_i'length - 1) of gate_sel_row_t;

    signal s_sys_arr_data_i     : cmpx_matrix_t;
    signal s_sys_arr_gate_sel_i : gate_sel_t;
    signal s_sys_arr_mac_i      : cmpx2_matrix_t;
    signal s_sys_arr_data_o     : cmpx_matrix_t;
    signal s_sys_arr_mac_o      : cmpx2_matrix_t;
    signal s_sys_arr_gate_sel_o : gate_sel_t;
    ---------------------------------------------------------------------------
begin
    -- Allign phase
    ---------------------------------------------------------------------------
    s_allign_reg(0)(s_allign_reg(0)'length - 1)    <= vect_i(0);
    allign_tvalid_proc: process(clock_i, reset_i)
    begin
        if (reset_i = '1') then
            s_allign_tvalid <= (
                others  => '0'
            );
        elsif (rising_edge(clock_i)) then
            s_allign_tvalid(0)  <= tvalid_i;
            for i in 1 to s_allign_tvalid'length - 1 loop
                s_allign_tvalid(i)  <= s_allign_tvalid(i - 1);
            end loop;
        end if;
    end process allign_tvalid_proc;
    allign_row_gen: for i in 1 to s_allign_reg'length - 1 generate
        allign_reg_proc:    process(clock_i)
        begin
            if (rising_edge(clock_i)) then
                s_allign_reg(i)(s_allign_reg(i)'length - i) <= vect_i(i);
            end if;
        end process allign_reg_proc;
        allign_col_gen: for j in (s_allign_reg(i)'length - i + 1) to (s_allign_reg(0)'length - 1) generate
            allign_reg_proc:    process(clock_i)
            begin
                if (rising_edge(clock_i)) then
                    s_allign_reg(i)(j) <= s_allign_reg(i)(j - 1);
                end if;
            end process allign_reg_proc;
        end generate allign_col_gen;
    end generate allign_row_gen;
    ---------------------------------------------------------------------------
    -- Systolic Array phase
    ---------------------------------------------------------------------------
    sys_arr_row_gen:    for i in 0 to vect_i'length - 1 generate
        sys_arr_col_gen:    for j in 0 to vect_i'length - 1 generate
            -- Firs Col receives the input vector
            frst_col_gen:   if (j = 0) generate
                s_sys_arr_data_i(i)(j)  <= s_allign_reg(i)(s_allign_reg(i)'length - 1);
                -- First node receives the gate input
                node_00_gen:    if (i = 0) generate
                    s_sys_arr_gate_sel_i(i)(j)  <= gate_sel_i;
                end generate node_00_gen;
            end generate frst_col_gen;
            -- The other cols recives the output from the left node
            no_frst_col_gen:    if (j > 0) generate
                s_sys_arr_data_i(i)(j)  <= s_sys_arr_data_o(i)(j - 1);
                -- First row receive the gate input from the left node
                frst_row_gen:   if (i = 0) generate
                    s_sys_arr_gate_sel_i(i)(j)  <= s_sys_arr_gate_sel_o(i)(j - 1);
                end generate frst_row_gen;
            end generate no_frst_col_gen;
            -- All the nodes, except the ones in the first row,
            -- receives the mac output from the top node as a mac input
            no_frst_row_gen:   if (i > 0) generate
                s_sys_arr_mac_i(i)(j)   <= s_sys_arr_mac_o(i - 1)(j);
                -- They also receive the gate input from the top node
                s_sys_arr_gate_sel_i(i)(j)  <= s_sys_arr_gate_sel_o(i - 1)(j);
            end generate no_frst_row_gen;
            qemu_sys_node_inst: entity qemu_lib.qemu_sys_node
                    generic map (
                        LOG2_NUM_GATES  => LOG2_NUM_GATES,
                        ROW_POS         => i,
                        COL_POS         => j
                    )
                    port map (
                        clock_i     => clock_i,
                        data_i      => s_sys_arr_data_i(i)(j),
                        gate_sel_i  => s_sys_arr_gate_sel_i(i)(j),
                        mac_i       => s_sys_arr_mac_i(i)(j),
                        data_o      => s_sys_arr_data_o(i)(j),
                        mac_o       => s_sys_arr_mac_o(i)(j),
                        gate_sel_o  => s_sys_arr_gate_sel_o(i)(j)
                    );
        end generate sys_arr_col_gen;
    end generate sys_arr_row_gen;
    ---------------------------------------------------------------------------
    -- Output Interface
    ---------------------------------------------------------------------------
    vect_o      <= s_sys_arr_mac_o(s_sys_arr_mac_o'length - 1);
    tvalid_o    <= s_allign_tvalid(s_allign_tvalid'length - 1 downto s_allign_tvalid'length - vect_o'length);
    ---------------------------------------------------------------------------
end rtl;