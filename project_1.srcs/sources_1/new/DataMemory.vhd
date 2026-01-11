library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity data_memory is
    generic (
        WIDTH : integer := 32;
        ADDR_SPACE : integer := 10
    );
    port (
        CLK : in std_logic;
        W_EN : in std_logic;
        ADDR : in std_logic_vector(ADDR_SPACE-1 downto 0);
        D_IN : in std_logic_vector(WIDTH-1 downto 0);
        SWITCHES : in std_logic_vector(15 downto 0);
        D_OUT : out std_logic_vector(WIDTH-1 downto 0);
        SEVEN_SEG : out std_logic_vector(15 downto 0)
    );
end data_memory;

architecture Behavioral of data_memory is
    type memory_array is array (0 to (2**ADDR_SPACE)-1) of std_logic_vector(WIDTH-1 downto 0);
    signal mips_mem : memory_array := (others => (others => '0'));
    
    signal ram_read_data : std_logic_vector(WIDTH-1 downto 0);
    
    constant SWITCHES_ADDR : std_logic_vector(ADDR_SPACE-1 downto 0) := "1111111110"; -- 1022
    constant SEVEN_SEG_ADDR : std_logic_vector(ADDR_SPACE-1 downto 0) := "1111111111"; -- 1023
    
begin

    process(CLK)
    begin
        if rising_edge(CLK) then
            if W_EN = '1' then
                if ADDR /= SWITCHES_ADDR and ADDR /= SEVEN_SEG_ADDR then
                    mips_mem(to_integer(unsigned(ADDR))) <= D_IN;
                end if;
                
                if ADDR = SEVEN_SEG_ADDR then
                    SEVEN_SEG <= D_IN(15 downto 0);
                end if;
            end if;
        end if;
    end process;
    
    ram_read_data <= mips_mem(to_integer(unsigned(ADDR)));

    process(ADDR, SWITCHES, ram_read_data)
    begin
        if ADDR = SWITCHES_ADDR then
            D_OUT <= x"0000" & SWITCHES;
        elsif ADDR = SEVEN_SEG_ADDR then
            D_OUT <= (others => '0');
        else
            D_OUT <= ram_read_data;
        end if;
    end process;

end Behavioral;