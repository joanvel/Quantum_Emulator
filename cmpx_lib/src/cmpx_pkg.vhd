library ieee;
library int_ext_lib;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use int_ext_lib.int_ext_pkg.all;

package cmpx_pkg is

    -- Constant definitions
    constant LOG2_SIZE_ARRAY    : positive  := 2;
    constant SIZE_ARRAY         : positive  := 2 ** LOG2_SIZE_ARRAY;   -- Size of an array of complex numbers
    constant MULT_LATENCY       : positive  := 3;   -- Number of cycles until the multiplication gives a valid result

    -- Type Definitions
    -- Integer type definitions
    subtype int_t is int_ext_t;        -- Standard integer type
    subtype int2_t is int_ext2_t;      -- Double width integer type
    -- Complex number type definition
    type cmpx_t is record
        re : int_t;  -- Real part
        im : int_t;  -- Imaginary part
    end record;
    -- Complex number type definition with double width
    type cmpx2_t is record
        re : int2_t;  -- Real part
        im : int2_t;  -- Imaginary part
    end record;
    -- Complex arrays
    type cmpx_array_t is array (0 to SIZE_ARRAY - 1) of cmpx_t;
    type cmpx2_array_t is array (0 to SIZE_ARRAY - 1) of cmpx2_t;
    type cmpx_matrix_t is array (0 to SIZE_ARRAY - 1) of cmpx_array_t;
    type cmpx2_matrix_t is array (0 to SIZE_ARRAY - 1) of cmpx2_array_t;

    -- tuser interface
    type tuser_t    is record
        tvalid  : std_logic;
        tlast   : std_logic;
    end record;
    type tuser_array_t is array (0 to SIZE_ARRAY - 1) of tuser_t;

    -- Function definitions
    function "+" (a, b : cmpx_t) return cmpx_t;     -- Addition
    function "-" (a, b : cmpx_t) return cmpx_t;     -- Substraction
    function "+" (a, b : cmpx2_t) return cmpx2_t;   -- Addition double width
    function "-" (a, b : cmpx2_t) return cmpx2_t;   -- Substraction double width
    function "*" (a, b : cmpx_t) return cmpx2_t;    -- Multiplication

    function resize (a  : cmpx2_t) return cmpx_t;   -- transforms the double width format into single width format
    function cmpx2std (a    : cmpx_t) return std_logic_vector;  -- Transforms the format into std_logic_vector
    function std2cmpx (a    : std_logic_vector) return cmpx_t;  -- Transforms std_logic_vector into the format
end package cmpx_pkg;

package body cmpx_pkg is
    -- Adding function
    function "+" (a, b : cmpx_t) return cmpx_t is
        variable v_result   :   cmpx_t;
    begin
        v_result    :=  (
            re  =>  a.re + b.re,
            im  =>  a.im + b.im
        );
        return v_result;
    end function;
    -- Sub function
    function "-" (a, b : cmpx_t) return cmpx_t is
        variable v_result   :   cmpx_t;
    begin
        v_result    :=  (
            re  =>  a.re - b.re,
            im  =>  a.im - b.im
        );
        return v_result;
    end function;
    -- Addition double width
    function "+" (a, b : cmpx2_t) return cmpx2_t is
        variable v_result   :   cmpx2_t;
    begin
        v_result    :=  (
            re  =>  a.re + b.re,
            im  =>  a.im + b.im
        );
        return v_result;
    end function;
    -- Substraction double width
    function "-" (a, b : cmpx2_t) return cmpx2_t is
        variable v_result   :   cmpx2_t;
    begin
        v_result    :=  (
            re  =>  a.re - b.re,
            im  =>  a.im - b.im
        );
        return v_result;
    end function;
    -- Multiplication
    function "*" (a, b : cmpx_t) return cmpx2_t is
        variable v_result   :   cmpx2_t;
    begin
        v_result    :=  (
            re  =>  a.re * b.re - a.im * b.im,
            im  =>  a.re * b.im + a.im * b.re
        );
        return v_result;
    end function;
    -- transforms the double width format into single width format
    function resize (a    : cmpx2_t)  return cmpx_t   is
        variable v_result   : cmpx_t;
    begin
        v_result    := (
            re  => (
                q   => a.re.i(v_result.re.i'length + 5 downto 6),
                i   => a.re.q(v_result.re.i'length + 6 downto 7)
            ),
            im  => (
                q   => a.im.i(v_result.re.i'length + 5 downto 6),
                i   => a.im.q(v_result.re.i'length + 6 downto 7)
            )
        );
        return v_result;
    end function;
    -- Transforms the format into std_logic_vector
    function cmpx2std (a    : cmpx_t)   return std_logic_vector is
        -- Constant definitions
        constant TOTAL_WIDTH : positive  := a.re.q'length + a.re.i'length + a.im.q'length + a.im.i'length;

        variable v_result   : std_logic_vector(TOTAL_WIDTH - 1 downto 0);
    begin
        v_result    := std_logic_vector(a.re.q & a.re.i & a.im.q & a.im.i);
        return v_result;
    end function;
    -- Transforms std_logic_vector into the format
    function std2cmpx (a    : std_logic_vector) return cmpx_t is
        variable v_result   : cmpx_t;

        -- Constant definitions
        constant INIT_IM_Q  : positive  := v_result.im.i'length;                -- Where the imaginary rational component starts
        constant INIT_RE    : positive  := INIT_IM_Q + v_result.im.q'length;    -- Where the real component starts
        constant INIT_RE_Q  : positive  := INIT_RE + v_result.re.i'length;      -- Where the real rational component starts
    begin
        v_result    := (
            re  => (
                q   => signed(a(a'length - 1   downto INIT_RE_Q)),
                i   => signed(a(a'length - INIT_RE_Q - 1   downto INIT_RE))
            ),
            im  => (
                q   => signed(a(a'length - INIT_RE - 1 downto INIT_IM_Q)),
                i   => signed(a(a'length - INIT_IM_Q - 1   downto 0))
            )
        );
        return v_result;
    end function;
end package body;