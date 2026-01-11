library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Basys3_Lab7_Top is
    Port (
        clk  : in  STD_LOGIC;                -- 100 MHz board clock (W5)
        btnC : in  STD_LOGIC;                -- reset button
        sw   : in  STD_LOGIC_VECTOR(15 downto 0);
        led  : out STD_LOGIC_VECTOR(15 downto 0);
        seg  : out STD_LOGIC_VECTOR(6 downto 0);
        an   : out STD_LOGIC_VECTOR(3 downto 0)
    );
end Basys3_Lab7_Top;

architecture Structural of Basys3_Lab7_Top is

    component clk_wiz_0 is
        port (
            clk_out1 : out std_logic;  -- generated system clock (we will sweep this)
            reset    : in  std_logic;
            locked   : out std_logic;
            clk_in1  : in  std_logic   -- 100 MHz board clock
        );
    end component;

    component MIPS is
        port (
            clk             : in  std_logic;
            rst             : in  std_logic;
            switches        : in  std_logic_vector(15 downto 0);
            Active_Digit    : out std_logic_vector(3 downto 0);
            Seven_Seg_Digit : out std_logic_vector(6 downto 0);
            Out_ALU         : out std_logic_vector(31 downto 0);
            Out_WB          : out std_logic_vector(31 downto 0);
            WB_WriteReg     : out std_logic_vector(4 downto 0);
            WB_RegWrite     : out std_logic
        );
    end component;

    -- Internal signals
    signal sys_clk  : std_logic;
    signal clk_lock : std_logic;

    signal active_digit_s : std_logic_vector(3 downto 0);
    signal seg_s          : std_logic_vector(6 downto 0);
    signal alu_out_s      : std_logic_vector(31 downto 0);
    signal wb_out_s       : std_logic_vector(31 downto 0);
    signal wb_reg_s       : std_logic_vector(4 downto 0);
    signal wb_we_s        : std_logic;

begin

    clkgen : clk_wiz_0
        port map (
            clk_out1 => sys_clk,
            reset    => '0',       
            locked   => clk_lock,
            clk_in1  => clk
        );

    U_MIPS : MIPS
        port map (
            clk             => sys_clk,
            rst             => btnC,
            switches        => sw,
            Active_Digit    => active_digit_s,
            Seven_Seg_Digit => seg_s,
            Out_ALU         => alu_out_s,
            Out_WB          => wb_out_s,
            WB_WriteReg     => wb_reg_s,
            WB_RegWrite     => wb_we_s
        );

    led <= alu_out_s(15 downto 0);  -- show low 16 bits of ALU
    an  <= active_digit_s;
    seg <= seg_s;

end Structural;
