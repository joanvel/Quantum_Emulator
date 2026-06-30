library ieee;
library cmpx_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use cmpx_lib.cmpx_pkg.all;

package qemu_pkg is
    -- Latency of a column of nodes
    constant COL_NODE_LATENCY   : positive  := SIZE_ARRAY * (MULT_LATENCY + 1) - 1;
    -- Number of qubits processed per processing core (log2 of local state space)
    constant QUBITS_PER_CORE    : positive  :=  LOG2_SIZE_ARRAY;
    -- Maximum number of qubits emulated by the system
    constant MAX_QUBITS :   positive :=  32;
    -- log2(MAX_QUBITS) is also a constant used
    constant LOG2_MAX_QUBITS    :   positive :=  positive(ceil(log2(real(MAX_QUBITS))));
    -- Number of cores
    constant NUM_CORES  :   positive    :=  2;
    -- Number of blocks (Must be at least NUM_CORES)
    constant N_BFLY_BLOCKS  :   positive    :=  2;
    -- Word widdth (for FIFO)
    constant WORD_WIDTH : positive := 36;
    

    -- Types
    subtype qstate_array_t is cmpx_array_t; 
    -- Quantum processor input and output type
    type qemu_qpu_inout_t is array (0 to NUM_CORES - 1) of qstate_array_t;
    -- Array of Qubit indexes
    type qemu_qubit_array_t is array (0 to QUBITS_PER_CORE - 1) of unsigned(LOG2_MAX_QUBITS - 1 downto 0);
    -- Arrays that stores the states to be processed
    type bfly_block_t is array (0 to SIZE_ARRAY - 1) of unsigned(MAX_QUBITS - 1 downto 0);
    -- A vector with the output of every fifo
    type fifo_array_t is array (0 to SIZE_ARRAY - 1) of std_logic_vector(WORD_WIDTH - 1 downto 0);

    -- Array of Qubit Indexes
    type qubit_index_t  is array (0 to QUBITS_PER_CORE - 1) of unsigned(LOG2_MAX_QUBITS - 1 downto 0);
    type control_t      is record
        high    : unsigned(MAX_QUBITS - 1 downto 0);
        low     : unsigned(MAX_QUBITS - 1 downto 0);
    end record;
end package qemu_pkg;