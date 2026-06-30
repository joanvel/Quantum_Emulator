library ieee;
library int_ext_lib;
library cmpx_lib;
library qemu_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use qemu_lib.qemu_pkg.all;
use int_ext_lib.int_ext_pkg.all;
use cmpx_lib.cmpx_pkg.all;

package qemu_gates_pkg is
    -- Array of integers type
    type int_vector_t       is array (0 to SIZE_ARRAY - 1) of integer range -128 to 127;
    type int_array_t        is array (0 to SIZE_ARRAY - 1) of int_vector_t;
    type gate_array_t       is array (0 to 15) of int_array_t;
    -- Constant with gates
    -- Identity Gate
    constant I_RE_RAT   :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant I_RE_IRR   :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       ),
        (0,                         0,                          0,                          2 ** (INT_EXT_WIDTH - 2))
    );
    constant I_IM_RAT   :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant I_IM_IRR   :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    -- One Qubit X gate
    constant X1_RE_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant X1_RE_IRR  :   int_array_t :=  (
        (0,                         2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         0,                          0,                          2 ** (INT_EXT_WIDTH - 2)),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       )
    );
    constant X1_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant X1_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    --Two Qubit X gate
    constant X2_RE_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant X2_RE_IRR  :   int_array_t :=  (
        (0,                         0,                          0,                          2 ** (INT_EXT_WIDTH - 2)),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       ),
        (0,                         2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       )
    );
    constant X2_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant X2_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    -- CNOT gate
    constant CX_RE_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant CX_RE_IRR  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (0,                         0,                          0,                          2 ** (INT_EXT_WIDTH - 2)),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       )
    );
    constant CX_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant CX_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    -- One qubit Z gate
    constant Z1_RE_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant Z1_RE_IRR  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         -2 ** (INT_EXT_WIDTH - 2),  0,                          0                       ),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       ),
        (0,                         0,                          0,                          -2 ** (INT_EXT_WIDTH - 2))
    );
    constant Z1_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant Z1_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    -- Two qubit Z gate
    constant Z2_RE_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant Z2_RE_IRR  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         -2 ** (INT_EXT_WIDTH - 2),  0,                          0                       ),
        (0,                         0,                          -2 ** (INT_EXT_WIDTH - 2),  0                       ),
        (0,                         0,                          0,                          2 ** (INT_EXT_WIDTH - 2))
    );
    constant Z2_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant Z2_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    -- One Qubit H gate
    constant H1_RE_RAT  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (2 ** (INT_EXT_WIDTH - 2),  -2 ** (INT_EXT_WIDTH - 2),  0,                          0                       ),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   2 ** (INT_EXT_WIDTH - 2)),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   -2 ** (INT_EXT_WIDTH - 2))
    );
    constant H1_RE_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant H1_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant H1_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    -- Two Qubit H gate
    constant H2_RE_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant H2_RE_IRR  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 3),  2 ** (INT_EXT_WIDTH - 3),   2 ** (INT_EXT_WIDTH - 3),   2 ** (INT_EXT_WIDTH - 3)),
        (2 ** (INT_EXT_WIDTH - 3),  -2 ** (INT_EXT_WIDTH - 3),  2 ** (INT_EXT_WIDTH - 3),   -2 ** (INT_EXT_WIDTH - 3)),
        (2 ** (INT_EXT_WIDTH - 3),  2 ** (INT_EXT_WIDTH - 3),   -2 ** (INT_EXT_WIDTH - 3),  -2 ** (INT_EXT_WIDTH - 3)),
        (2 ** (INT_EXT_WIDTH - 3),  -2 ** (INT_EXT_WIDTH - 3),  -2 ** (INT_EXT_WIDTH - 3),  2 ** (INT_EXT_WIDTH - 3))
    );
    constant H2_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant H2_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    -- One Qubit S gate
    constant S1_RE_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant S1_RE_IRR  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         0,                          0,                          0                       ),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       ),
        (0,                         0,                          0,                          0                       )
    );
    constant S1_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant S1_IM_IRR  :   int_array_t :=  (
        (0,                         0,                          0,                          0                       ),
        (0,                         2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (0,                         0,                          0,                          0                       ),
        (0,                         0,                          0,                          2 ** (INT_EXT_WIDTH - 2))
    );
    -- Two Qubit S gate
    constant S2_RE_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant S2_RE_IRR  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         0,                          0,                          0                       ),
        (0,                         0,                          0,                          0                       ),
        (0,                         0,                          0,                          -2 ** (INT_EXT_WIDTH - 2))
    );
    constant S2_IM_RAT  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    constant S2_IM_IRR  :   int_array_t :=  (
        (0,                         0,                          0,                          0                       ),
        (0,                         2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       ),
        (0,                         0,                          0,                          0                       )
    );
    -- One qubit T gate
    constant T1_RE_RAT  :   int_array_t :=  (
        (0,     0,                          0,      0                       ),
        (0,     2 ** (INT_EXT_WIDTH - 2),   0,      0                       ),
        (0,     0,                          0,      0                       ),
        (0,     0,                          0,      2 ** (INT_EXT_WIDTH - 2))
    );
    constant T1_RE_IRR  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         0,                          0,                          0                       ),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       ),
        (0,                         0,                          0,                          0                       )
    );
    constant T1_IM_RAT  :   int_array_t :=  (
        (0,                         0,                          0,                          0                       ),
        (0,                         2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (0,                         0,                          0,                          0                       ),
        (0,                         0,                          0,                          2 ** (INT_EXT_WIDTH - 2))
    );
    constant T1_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0),
        (0,     0,      0,      0)
    );
    -- Two Qubit T gate
    constant T2_RE_RAT  :   int_array_t :=  (
        (0,     0,                          0,                          0                       ),
        (0,     2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (0,     0,                          2 ** (INT_EXT_WIDTH - 2),   0                       ),
        (0,     0,                          0,                          0                       )
    );
    constant T2_RE_IRR  :   int_array_t :=  (
        (2 ** (INT_EXT_WIDTH - 2),  0,                          0,                          0                       ),
        (0,                         0,                          0,                          0                       ),
        (0,                         0,                          0,                          0                       ),
        (0,                         0,                          0,                          0                       )
    );
    constant T2_IM_RAT  :   int_array_t :=  (
        (0,                         0,                          0,                          0                       ),
        (0,                         2 ** (INT_EXT_WIDTH - 2),   0,                          0                       ),
        (0,                         0,                          2 ** (INT_EXT_WIDTH - 2),   0                       ),
        (0,                         0,                          0,                          0                       )
    );
    constant T2_IM_IRR  :   int_array_t :=  (
        (0,     0,      0,      0                       ),
        (0,     0,      0,      0                       ),
        (0,     0,      0,      0                       ),
        (0,     0,      0,      2 ** (INT_EXT_WIDTH - 2))
    );

    -- Array of gates
    constant GATE_RE_RAT    :   gate_array_t    :=  (
        0   =>  I_RE_RAT,
        1   =>  X1_RE_RAT,
        2   =>  X2_RE_RAT,
        3   =>  CX_RE_RAT,
        4   =>  Z1_RE_RAT,
        5   =>  Z2_RE_RAT,
        6   =>  H1_RE_RAT,
        7   =>  H2_RE_RAT,
        8   =>  S1_RE_RAT,
        9   =>  S2_RE_RAT,
        10  =>  T1_RE_RAT,
        11  =>  T2_RE_RAT,
		  others	=>	I_RE_RAT
    );
    constant GATE_RE_IRR    :   gate_array_t    :=  (
        0   =>  I_RE_IRR,
        1   =>  X1_RE_IRR,
        2   =>  X2_RE_IRR,
        3   =>  CX_RE_IRR,
        4   =>  Z1_RE_IRR,
        5   =>  Z2_RE_IRR,
        6   =>  H1_RE_IRR,
        7   =>  H2_RE_IRR,
        8   =>  S1_RE_IRR,
        9   =>  S2_RE_IRR,
        10  =>  T1_RE_IRR,
        11  =>  T2_RE_IRR,
		  others	=>	I_RE_IRR
    );
    constant GATE_IM_RAT    :   gate_array_t    :=  (
        0   =>  I_IM_RAT,
        1   =>  X1_IM_RAT,
        2   =>  X2_IM_RAT,
        3   =>  CX_IM_RAT,
        4   =>  Z1_IM_RAT,
        5   =>  Z2_IM_RAT,
        6   =>  H1_IM_RAT,
        7   =>  H2_IM_RAT,
        8   =>  S1_IM_RAT,
        9   =>  S2_IM_RAT,
        10  =>  T1_IM_RAT,
        11  =>  T2_IM_RAT,
		  others	=>	I_IM_RAT
    );
    constant GATE_IM_IRR    :   gate_array_t    :=  (
        0   =>  I_IM_IRR,
        1   =>  X1_IM_IRR,
        2   =>  X2_IM_IRR,
        3   =>  CX_IM_IRR,
        4   =>  Z1_IM_IRR,
        5   =>  Z2_IM_IRR,
        6   =>  H1_IM_IRR,
        7   =>  H2_IM_IRR,
        8   =>  S1_IM_IRR,
        9   =>  S2_IM_IRR,
        10  =>  T1_IM_IRR,
        11  =>  T2_IM_IRR,
		  others	=>	I_IM_IRR
    );
end qemu_gates_pkg;