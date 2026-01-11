library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InstructionDecode is
    port(
        Instruction    : in std_logic_vector(31 downto 0);
        clk            : in std_logic;
        RegWriteAddr   : in std_logic_vector(4 downto 0);
        RegWriteData   : in std_logic_vector(31 downto 0);
        RegWriteEn     : in std_logic;
        RegWrite       : out std_logic;
        MemtoReg       : out std_logic;
        MemWrite       : out std_logic;
        ALUControl     : out std_logic_vector(3 downto 0);
        ALUSrc         : out std_logic;
        RegDst         : out std_logic;
        RD1, RD2       : out std_logic_vector(31 downto 0);
        RtDest         : out std_logic_vector(4 downto 0);
        RdDest         : out std_logic_vector(4 downto 0);
        ImmOut         : out std_logic_vector(31 downto 0)
    );
end InstructionDecode;

architecture Structural of InstructionDecode is
    component ControlUnit is
        port (Opcode : in std_logic_vector(5 downto 0); Funct : in std_logic_vector(5 downto 0); RegWrite : out std_logic;
              MemtoReg : out std_logic; MemWrite : out std_logic; ALUControl : out std_logic_vector(3 downto 0);
              ALUSrc : out std_logic; RegDst : out std_logic);
    end component;

    component RegisterFile is
        port(clk_n : in std_logic; we : in std_logic; Addr1, Addr2, Addr3 : in std_logic_vector(4 downto 0);
             wd : in std_logic_vector(31 downto 0); RD1, RD2 : out std_logic_vector(31 downto 0));
    end component;

    signal Opcode, Funct : std_logic_vector(5 downto 0);
    signal Rs, Rt, Rd : std_logic_vector(4 downto 0);
    signal Imm : std_logic_vector(15 downto 0);

begin
    Opcode <= Instruction(31 downto 26);
    Rs     <= Instruction(25 downto 21);
    Rt     <= Instruction(20 downto 16);
    Rd     <= Instruction(15 downto 11);
    Funct  <= Instruction(5 downto 0);
    Imm    <= Instruction(15 downto 0);
    RtDest <= Rt;
    RdDest <= Rd;

    process(Imm) begin
        if Imm(15) = '1' then ImmOut <= X"FFFF" & Imm; else ImmOut <= X"0000" & Imm; end if;
    end process;

    CU_inst : ControlUnit port map (Opcode => Opcode, Funct => Funct, RegWrite => RegWrite, MemtoReg => MemtoReg,
            MemWrite => MemWrite, ALUControl => ALUControl, ALUSrc => ALUSrc, RegDst => RegDst);

    RF_inst : RegisterFile port map (clk_n => clk, we => RegWriteEn, Addr1 => Rs, Addr2 => Rt, 
            Addr3 => RegWriteAddr, wd => RegWriteData, RD1 => RD1, RD2 => RD2);
end Structural;