library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.globals.all;

entity MIPS is
    port (
        clk             : in  std_logic;
        rst             : in  std_logic;
        switches        : in  std_logic_vector(15 downto 0);
        Active_Digit    : out std_logic_vector(3 downto 0);
        Seven_Seg_Digit : out std_logic_vector(6 downto 0);
        Out_ALU         : out std_logic_vector(31 downto 0);  -- MEM-stage ALU
        Out_WB          : out std_logic_vector(31 downto 0);  -- data written back
        WB_WriteReg     : out std_logic_vector(4 downto 0);   -- WB dest reg
        WB_RegWrite     : out std_logic                      -- WB enable
    );
end entity MIPS;

architecture Structural of MIPS is

    -- IF
    component InstructionFetch is
        port (
            clk        : in  std_logic;
            rst        : in  std_logic;
            Instruction: out std_logic_vector(31 downto 0)
        );
    end component;

    -- ID
    component InstructionDecode is
        port(
            Instruction  : in  std_logic_vector(31 downto 0);
            clk          : in  std_logic;
            RegWriteAddr : in  std_logic_vector(4 downto 0);
            RegWriteData : in  std_logic_vector(31 downto 0);
            RegWriteEn   : in  std_logic;
            RegWrite     : out std_logic;
            MemtoReg     : out std_logic;
            MemWrite     : out std_logic;
            ALUControl   : out std_logic_vector(3 downto 0);
            ALUSrc       : out std_logic;
            RegDst       : out std_logic;
            RD1, RD2     : out std_logic_vector(31 downto 0);
            RtDest       : out std_logic_vector(4 downto 0);
            RdDest       : out std_logic_vector(4 downto 0);
            ImmOut       : out std_logic_vector(31 downto 0)
        );
    end component;

    -- EX
    component ExecuteStage is
        generic (N: integer := 32);
        port (
            RegWrite    : in std_logic;
            MemtoReg    : in std_logic;
            MemWrite    : in std_logic;
            ALUControl  : in std_logic_vector(3 downto 0);
            ALUSrc      : in std_logic;
            RegDst      : in std_logic;
            RegSrcA     : in std_logic_vector(N-1 downto 0);
            RegSrcB     : in std_logic_vector(N-1 downto 0);
            RtDest      : in std_logic_vector(4 downto 0);
            RdDest      : in std_logic_vector(4 downto 0);
            SignImm     : in std_logic_vector(N-1 downto 0);
            RegWriteOut : out std_logic;
            MemtoRegOut : out std_logic;
            MemWriteOut : out std_logic;
            ALUResult   : out std_logic_vector(N-1 downto 0);
            WriteData   : out std_logic_vector(N-1 downto 0);
            WriteReg    : out std_logic_vector(4 downto 0)
        );
    end component;

    -- MEM
    component memory_stage is
        port (
            clk           : in  std_logic;
            rst           : in  std_logic;
            RegWrite      : in  std_logic;
            MemtoReg      : in  std_logic;
            WriteReg      : in  std_logic_vector(4 downto 0);
            MemWrite      : in  std_logic;
            ALUResult     : in  std_logic_vector(31 downto 0);
            WriteData     : in  std_logic_vector(31 downto 0);
            Switches      : in  std_logic_vector(15 downto 0);
            RegWriteOut   : out std_logic;
            MemtoRegOut   : out std_logic;
            WriteRegOut   : out std_logic_vector(4 downto 0);
            MemOut        : out std_logic_vector(31 downto 0);
            ALUResultOut  : out std_logic_vector(31 downto 0);
            Active_Digit  : out std_logic_vector(3 downto 0);
            Seven_Seg_Digit: out std_logic_vector(6 downto 0)
        );
    end component;

    -- WB
    component writeback_stage is
        port (
            WriteReg   : in  std_logic_vector(4 downto 0);
            RegWrite   : in  std_logic;
            MemtoReg   : in  std_logic;
            ALUResult  : in  std_logic_vector(31 downto 0);
            ReadData   : in  std_logic_vector(31 downto 0);
            Result     : out std_logic_vector(31 downto 0);
            WriteRegOut: out std_logic_vector(4 downto 0);
            RegWriteOut: out std_logic
        );
    end component;

    -- Signals between stages (same as your previous code)
    signal Instruction_D                             : std_logic_vector(31 downto 0);
    signal RegWrite_D, MemtoReg_D, MemWrite_D       : std_logic;
    signal ALUSrc_D, RegDst_D                       : std_logic;
    signal ALUControl_D                             : std_logic_vector(3 downto 0);
    signal RD1_D, RD2_D, ImmOut_D                   : std_logic_vector(31 downto 0);
    signal RtDest_D, RdDest_D                       : std_logic_vector(4 downto 0);

    signal RegWrite_E, MemtoReg_E, MemWrite_E       : std_logic;
    signal ALUSrc_E, RegDst_E                       : std_logic;
    signal ALUControl_E                             : std_logic_vector(3 downto 0);
    signal RegSrcA_E, RegSrcB_E, SignImm_E          : std_logic_vector(31 downto 0);
    signal RtDest_E, RdDest_E                       : std_logic_vector(4 downto 0);

    signal RegWrite_M, MemtoReg_M, MemWrite_M       : std_logic;
    signal ALUResult_M, WriteData_M                 : std_logic_vector(31 downto 0);
    signal WriteReg_M                               : std_logic_vector(4 downto 0);

    signal RegWrite_M_Out, MemtoReg_M_Out           : std_logic;
    signal MemWrite_M_Out                           : std_logic;
    signal ALUResult_M_Out, WriteData_M_Out         : std_logic_vector(31 downto 0);
    signal WriteReg_M_Out                           : std_logic_vector(4 downto 0);

    signal RegWrite_W, MemtoReg_W                   : std_logic;
    signal MemOut_W, ALUResult_W                    : std_logic_vector(31 downto 0);
    signal WriteReg_W                               : std_logic_vector(4 downto 0);

    signal RegWrite_W_Out, MemtoReg_W_Out           : std_logic;
    signal MemOut_W_Out, ALUResult_W_Out            : std_logic_vector(31 downto 0);
    signal WriteReg_W_Out                           : std_logic_vector(4 downto 0);

    -- Final WB wires into RegFile
    signal WB_WriteReg_Addr                         : std_logic_vector(4 downto 0);
    signal WB_WriteData                             : std_logic_vector(31 downto 0);
    signal WB_WriteEn                               : std_logic;

begin

    -- IF
    IF_Stage : InstructionFetch
        port map (
            clk        => clk,
            rst        => rst,
            Instruction=> Instruction_D
        );

    -- ID
    ID_Stage : InstructionDecode
        port map (
            Instruction  => Instruction_D,
            clk          => clk,
            RegWriteAddr => WB_WriteReg_Addr,
            RegWriteData => WB_WriteData,
            RegWriteEn   => WB_WriteEn,
            RegWrite     => RegWrite_D,
            MemtoReg     => MemtoReg_D,
            MemWrite     => MemWrite_D,
            ALUControl   => ALUControl_D,
            ALUSrc       => ALUSrc_D,
            RegDst       => RegDst_D,
            RD1          => RD1_D,
            RD2          => RD2_D,
            RtDest       => RtDest_D,
            RdDest       => RdDest_D,
            ImmOut       => ImmOut_D
        );

    -- EX
    EX_Stage : ExecuteStage
        generic map (N => 32)
        port map (
            RegWrite    => RegWrite_E,
            MemtoReg    => MemtoReg_E,
            MemWrite    => MemWrite_E,
            ALUControl  => ALUControl_E,
            ALUSrc      => ALUSrc_E,
            RegDst      => RegDst_E,
            RegSrcA     => RegSrcA_E,
            RegSrcB     => RegSrcB_E,
            RtDest      => RtDest_E,
            RdDest      => RdDest_E,
            SignImm     => SignImm_E,
            RegWriteOut => RegWrite_M,
            MemtoRegOut => MemtoReg_M,
            MemWriteOut => MemWrite_M,
            ALUResult   => ALUResult_M,
            WriteData   => WriteData_M,
            WriteReg    => WriteReg_M
        );

    -- MEM
    MEM_Stage : memory_stage
        port map (
            clk           => clk,
            rst           => rst,
            RegWrite      => RegWrite_M_Out,
            MemtoReg      => MemtoReg_M_Out,
            WriteReg      => WriteReg_M_Out,
            MemWrite      => MemWrite_M_Out,
            ALUResult     => ALUResult_M_Out,
            WriteData     => WriteData_M_Out,
            Switches      => switches,
            RegWriteOut   => RegWrite_W,
            MemtoRegOut   => MemtoReg_W,
            WriteRegOut   => WriteReg_W,
            MemOut        => MemOut_W,
            ALUResultOut  => ALUResult_W,
            Active_Digit  => Active_Digit,
            Seven_Seg_Digit => Seven_Seg_Digit
        );

    -- WB
    WB_Stage : writeback_stage
        port map (
            WriteReg    => WriteReg_W_Out,
            RegWrite    => RegWrite_W_Out,
            MemtoReg    => MemtoReg_W_Out,
            ALUResult   => ALUResult_W_Out,
            ReadData    => MemOut_W_Out,
            Result      => WB_WriteData,
            WriteRegOut => WB_WriteReg_Addr,
            RegWriteOut => WB_WriteEn
        );

    -- External taps
    Out_ALU     <= ALUResult_M;        -- as before: EX/MEM ALU result
    Out_WB      <= WB_WriteData;       -- final WB value into RegFile
    WB_WriteReg <= WB_WriteReg_Addr;   -- WB dest register
    WB_RegWrite <= WB_WriteEn;         -- WB enable

    ----------------------------------------------------------------
    -- PIPELINE REGISTERS
    ----------------------------------------------------------------

    -- ID/EX
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                RegWrite_E <= '0';
                MemtoReg_E <= '0';
                MemWrite_E <= '0';
                ALUControl_E <= (others => '0');
                ALUSrc_E <= '0';
                RegDst_E <= '0';
            else
                RegWrite_E <= RegWrite_D;
                MemtoReg_E <= MemtoReg_D;
                MemWrite_E <= MemWrite_D;
                ALUControl_E <= ALUControl_D;
                ALUSrc_E <= ALUSrc_D;
                RegDst_E <= RegDst_D;
                RegSrcA_E <= RD1_D;
                RegSrcB_E <= RD2_D;
                SignImm_E <= ImmOut_D;
                RtDest_E  <= RtDest_D;
                RdDest_E  <= RdDest_D;
            end if;
        end if;
    end process;

    -- EX/MEM
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                RegWrite_M_Out <= '0';
                MemtoReg_M_Out <= '0';
                MemWrite_M_Out <= '0';
            else
                RegWrite_M_Out <= RegWrite_M;
                MemtoReg_M_Out <= MemtoReg_M;
                MemWrite_M_Out <= MemWrite_M;
                ALUResult_M_Out <= ALUResult_M;
                WriteData_M_Out  <= WriteData_M;
                WriteReg_M_Out   <= WriteReg_M;
            end if;
        end if;
    end process;

    -- MEM/WB
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                RegWrite_W_Out <= '0';
                MemtoReg_W_Out <= '0';
            else
                RegWrite_W_Out <= RegWrite_W;
                MemtoReg_W_Out <= MemtoReg_W;
                MemOut_W_Out   <= MemOut_W;
                ALUResult_W_Out <= ALUResult_W;
                WriteReg_W_Out  <= WriteReg_W;
            end if;
        end if;
    end process;

end Structural;