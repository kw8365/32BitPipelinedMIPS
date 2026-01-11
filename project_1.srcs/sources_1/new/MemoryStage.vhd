library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memory_stage is
    port (
        clk : in std_logic;
        rst : in std_logic;
        RegWrite : in std_logic;
        MemtoReg : in std_logic;
        WriteReg : in std_logic_vector(4 downto 0);
        MemWrite : in std_logic;
        ALUResult : in std_logic_vector(31 downto 0);
        WriteData : in std_logic_vector(31 downto 0);
        Switches : in std_logic_vector(15 downto 0);
        RegWriteOut : out std_logic;
        MemtoRegOut : out std_logic;
        WriteRegOut : out std_logic_vector(4 downto 0);
        MemOut : out std_logic_vector(31 downto 0);
        ALUResultOut : out std_logic_vector(31 downto 0);
        Active_Digit : out std_logic_vector(3 downto 0);
        Seven_Seg_Digit : out std_logic_vector(6 downto 0)
    );
end memory_stage;

architecture Behavioral of memory_stage is
    
    component data_memory is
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
    end component;
    
    signal mem_data_out : std_logic_vector(31 downto 0);
    signal seven_seg_data : std_logic_vector(15 downto 0);
    signal refresh_counter : unsigned(19 downto 0);
    signal led_active_counter : std_logic_vector(1 downto 0);
    signal led_bcd : std_logic_vector(3 downto 0);
    signal active_digit_reg : std_logic_vector(3 downto 0);
    signal seven_seg_reg : std_logic_vector(6 downto 0);
    
begin
    data_mem_inst: data_memory
        generic map (
            WIDTH => 32,
            ADDR_SPACE => 10
        )
        port map (
            CLK => clk,
            W_EN => MemWrite,
            ADDR => ALUResult(9 downto 0),
            D_IN => WriteData,
            SWITCHES => Switches,
            D_OUT => mem_data_out,
            SEVEN_SEG => seven_seg_data
        );
    
    RegWriteOut <= RegWrite;
    MemtoRegOut <= MemtoReg;
    WriteRegOut <= WriteReg;
    ALUResultOut <= ALUResult;
    MemOut <= mem_data_out;
    
    process(clk, rst)
    begin
        if (rst = '1') then
            refresh_counter <= (others => '0');
        elsif rising_edge(clk) then
            refresh_counter <= refresh_counter + 1;
        end if;
    end process;
    
    led_active_counter <= std_logic_vector(refresh_counter(19 downto 18));
    
    process(led_active_counter, seven_seg_data)
    begin
        case led_active_counter is
            when "00" =>
                active_digit_reg <= "0111";
                led_bcd <= seven_seg_data(15 downto 12);
            when "01" =>
                active_digit_reg <= "1011";
                led_bcd <= seven_seg_data(11 downto 8);
            when "10" =>
                active_digit_reg <= "1101";
                led_bcd <= seven_seg_data(7 downto 4);
            when others =>
                active_digit_reg <= "1110";
                led_bcd <= seven_seg_data(3 downto 0);
        end case;
    end process;
    
    process(led_bcd)
    begin
        case led_bcd is
            when "0000" => seven_seg_reg <= "1000000";  
            when "0001" => seven_seg_reg <= "1001111";  
            when "0010" => seven_seg_reg <= "0100100";  
            when "0011" => seven_seg_reg <= "0110000";  
            when "0100" => seven_seg_reg <= "0011001";  
            when "0101" => seven_seg_reg <= "0010010";  
            when "0110" => seven_seg_reg <= "0000010";  
            when "0111" => seven_seg_reg <= "1111000";  
            when "1000" => seven_seg_reg <= "0000000";  
            when "1001" => seven_seg_reg <= "0010000";  
            when "1010" => seven_seg_reg <= "0001000";  
            when "1011" => seven_seg_reg <= "0000011";  
            when "1100" => seven_seg_reg <= "1000110";  
            when "1101" => seven_seg_reg <= "0100001";  
            when "1110" => seven_seg_reg <= "0000110"; 
            when others => seven_seg_reg <= "0001110";  
        end case;
    end process;
    
    Active_Digit <= active_digit_reg;
    Seven_Seg_Digit <= seven_seg_reg;
    
end Behavioral;