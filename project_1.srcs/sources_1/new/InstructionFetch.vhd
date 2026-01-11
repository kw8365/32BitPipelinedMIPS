library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InstructionFetch is
    port (
        clk : in std_logic;
        rst : in std_logic;
        Instruction : out std_logic_vector(31 downto 0)
    );
end InstructionFetch;

architecture Behavioral of InstructionFetch is
    -- UPDATED COMPONENT NAME
    component InstructionMemory_V2
        port (addr : in std_logic_vector(27 downto 0);
              d_out : out std_logic_vector(31 downto 0));
    end component;
    
    signal PC : std_logic_vector(27 downto 0) := (others => '0');
begin
    process(clk, rst)
    begin
        if rst = '1' then
            PC <= (others => '0');
        elsif rising_edge(clk) then
            PC <= std_logic_vector(unsigned(PC) + 4);
        end if;
    end process;
    
    -- UPDATED INSTANTIATION
    IM: InstructionMemory_V2 port map (addr => PC, d_out => Instruction);
end Behavioral;