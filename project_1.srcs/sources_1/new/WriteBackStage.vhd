library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity writeback_stage is
    port (
        WriteReg : in std_logic_vector(4 downto 0);
        RegWrite : in std_logic;
        MemtoReg : in std_logic;
        ALUResult : in std_logic_vector(31 downto 0);
        ReadData : in std_logic_vector(31 downto 0);
        Result : out std_logic_vector(31 downto 0);
        WriteRegOut : out std_logic_vector(4 downto 0);
        RegWriteOut : out std_logic
    );
end writeback_stage;

architecture Behavioral of writeback_stage is
begin
    -- Combinational process with all inputs in sensitivity list
    process(MemtoReg, ALUResult, ReadData)
    begin
        if MemtoReg = '1' then
            Result <= ReadData;
        else
            Result <= ALUResult;
        end if;
    end process;
    
    -- Direct assignments
    WriteRegOut <= WriteReg;
    RegWriteOut <= RegWrite;
    
end Behavioral;