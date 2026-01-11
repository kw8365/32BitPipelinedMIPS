library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RegisterFile is
    port(
        clk_n    : in std_logic;
        we       : in std_logic;
        Addr1    : in std_logic_vector(4 downto 0);
        Addr2    : in std_logic_vector(4 downto 0);
        Addr3    : in std_logic_vector(4 downto 0);
        wd       : in std_logic_vector(31 downto 0);
        RD1      : out std_logic_vector(31 downto 0);
        RD2      : out std_logic_vector(31 downto 0)
    );
end RegisterFile;

architecture behavioral of RegisterFile is
    type register_array is array(0 to 31) of std_logic_vector(31 downto 0);
    signal registers : register_array := (
        1 => x"12121212",  -- R1
        2 => x"12121212",  -- R2  
        3 => x"00000000",  -- R3 (for AND test)
        4 => x"00000000",  -- R4 (for LW test)
        others => (others => '0')
    );
begin
    -- Read ports (register 0 always returns 0)
    RD1 <= (others => '0') when Addr1 = "00000" else registers(to_integer(unsigned(Addr1)));
    RD2 <= (others => '0') when Addr2 = "00000" else registers(to_integer(unsigned(Addr2)));

    -- Write port (on falling edge, register 0 cannot be written)
    process(clk_n)
    begin
        if falling_edge(clk_n) then
            if we = '1' and Addr3 /= "00000" then
                registers(to_integer(unsigned(Addr3))) <= wd;
            end if;
        end if;
    end process;
end behavioral;