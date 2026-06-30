library ieee;
library cmpx_lib;
library qemu_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use cmpx_lib.cmpx_pkg.all;
use qemu_lib.qemu_gates_pkg.all;

entity tb_sys_arr is
    generic (
        LOG2_NUM_GATES  : positive  := 4
    );
end entity tb_sys_arr;

architecture tb of tb_sys_arr is
    -- Constants
    constant TIME_PERIOD    : time  := 20 ns;
    -- Component signals
    signal clock_i      : std_logic     := '0';
    signal reset_i      : std_logic     := '1';
    signal vect_i       : cmpx_array_t  := (
        0      => (
                re  => ((others => '0'), to_signed(64, 8)),
                im  => ((others => '0'), (others => '0'))
        ),
        1   => (
                re  => ((others => '0'), to_signed(0, 8)),
                im  => ((others => '0'), (others => '0'))
        ),
        2   => (
                re  => ((others => '0'), to_signed(0, 8)),
                im  => ((others => '0'), (others => '0'))
        ),
        3   => (
                re  => ((others => '0'), to_signed(0, 8)),
                im  => ((others => '0'), (others => '0'))
        )
    );
    signal gate_sel_i   : unsigned(LOG2_NUM_GATES - 1 downto 0) := "0010";
    signal tvalid_i     : std_logic := '1';
    signal vect_o       : cmpx2_array_t;
    signal tvalid_o     : std_logic_vector(SIZE_ARRAY - 1 downto 0);
    signal s_result     : cmpx_array_t;
begin
    -- Clock signal
    clk_proc:   process
    begin
        clock_i <= '0';
        wait for TIME_PERIOD / 2;
        clock_i <= '1';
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
    cmpx_systolic_array_inst:   entity qemu_lib.qemu_sys_arr
        generic map (
            LOG2_NUM_GATES  => 4
        )
        port map (
            clock_i     => clock_i,
            reset_i     => reset_i,
            vect_i      => vect_i,
            gate_sel_i  => gate_sel_i,
            tvalid_i    => tvalid_i,
            vect_o      => vect_o,
            tvalid_o    => tvalid_o
        );
    
    -- Signal generation
    tvalid_i    <= '1';
    
    vect_i_proc:    process(clock_i)
    begin
        if (rising_edge(clock_i)) then
            if (reset_i = '0') then
                vect_i(0)   <= vect_i(vect_i'right);
                for i in 1 to vect_i'length - 1 loop
                    vect_i(i)   <= vect_i(i - 1);
                end loop;
            end if;
        end if;
    end process vect_i_proc;

    gate_sel_i  <= "0111";

    s_result_gen:   for i in 0 to s_result'length - 1 generate
        s_result(i)    <= resize(vect_o(i));
    end generate s_result_gen;
end tb;