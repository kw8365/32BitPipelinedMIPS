library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ExecuteStage is
    Generic(N: integer := 32);  
    Port ( 
        RegWrite     : in std_logic; --declaring the control signals from the decode stage
        MemtoReg     : in std_logic;
        MemWrite     : in std_logic;
        ALUControl   : in std_logic_vector(3 downto 0);
        ALUSrc       : in std_logic;
        RegDst       : in std_logic;
        
        RegSrcA      : in std_logic_vector(N-1 downto 0);  --declaring the data from the decode stage
        RegSrcB      : in std_logic_vector(N-1 downto 0);  
        RtDest       : in std_logic_vector(4 downto 0);
        RdDest       : in std_logic_vector(4 downto 0);
        SignImm      : in std_logic_vector(N-1 downto 0);  
        
        RegWriteOut  : out std_logic; --the outputs to go to memory stage
        MemtoRegOut  : out std_logic;
        MemWriteOut  : out std_logic;
        ALUResult    : out std_logic_vector(N-1 downto 0); 
        WriteData    : out std_logic_vector(N-1 downto 0);  
        WriteReg     : out std_logic_vector(4 downto 0)
    );
end ExecuteStage;

architecture Behavioral of ExecuteStage is
    component alu is
        Generic(N: integer := 32);
        Port (
            in1     : in std_logic_vector(N-1 downto 0);
            in2     : in std_logic_vector(N-1 downto 0);
            control : in std_logic_vector(3 downto 0);
            out1    : out std_logic_vector(N-1 downto 0)
        );
    end component;
    
    signal ALUInput2 : std_logic_vector(N-1 downto 0);  
begin
    ALUInput2 <= SignImm when ALUSrc = '1' else RegSrcB;
    
    ALU_Unit: alu
        generic map(N => N)  
        port map (
            in1 => RegSrcA,
            in2 => ALUInput2,
            control => ALUControl,
            out1 => ALUResult
        );
    
    WriteReg <= RdDest when RegDst = '1' else RtDest;
    
    RegWriteOut <= RegWrite;
    MemtoRegOut <= MemtoReg;
    MemWriteOut <= MemWrite;
    
    WriteData <= RegSrcB;
end Behavioral;
