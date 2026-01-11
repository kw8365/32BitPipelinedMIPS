library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity MIPS_TB is
end MIPS_TB;

architecture Behavioral of MIPS_TB is
    constant CLK_PERIOD : time := 10 ns; 
    
    component MIPS is
        port ( 
            clk : in std_logic; rst : in std_logic; 
            switches : in std_logic_vector(15 downto 0);
            Active_Digit : out std_logic_vector(3 downto 0); 
            Seven_Seg_Digit : out std_logic_vector(6 downto 0);
            Out_ALU : out std_logic_vector(31 downto 0) 
        );
    end component;

    signal clk_s, rst_s : std_logic;
    signal switches_s : std_logic_vector(15 downto 0) := X"0000";
    signal Out_ALU_s : std_logic_vector(31 downto 0);
    signal Active_Digit_s : std_logic_vector(3 downto 0);
    signal Seven_Seg_Digit_s : std_logic_vector(6 downto 0); 

    procedure check_value(signal output_sig : in std_logic_vector(31 downto 0); expected_val : in integer; test_name : in string) is
        variable timeout : integer := 0;
        variable current_val : integer;
    begin
        report "CHECKING: " & test_name;
        loop
            wait for 10 ns;
            current_val := to_integer(unsigned(output_sig));
            
            -- Cast to signed for correct negative comparison
            if signed(output_sig) = to_signed(expected_val, 32) then
                report "  [PASS] " & test_name & " Result: " & integer'image(expected_val) severity note;
                exit;
            end if;
            
            timeout := timeout + 1;
            if timeout > 100 then 
                report "  [FAIL] " & test_name & " Expected: " & integer'image(expected_val) & " but Saw: " & integer'image(current_val) severity warning;
                exit; 
            end if;
        end loop;
    end procedure;

begin
    UUT: MIPS port map (clk => clk_s, rst => rst_s, switches => switches_s, Active_Digit => Active_Digit_s, Seven_Seg_Digit => Seven_Seg_Digit_s, Out_ALU => Out_ALU_s);

    process begin loop clk_s <= '0'; wait for 5 ns; clk_s <= '1'; wait for 5 ns; end loop; end process;
    
    process begin
        rst_s <= '1'; wait for 50 ns; rst_s <= '0';
        switches_s <= X"000F"; 
        
        wait for 100 ns; 
        
        check_value(Out_ALU_s, 20, "ADDI");
        check_value(Out_ALU_s, 35, "ADD");
        check_value(Out_ALU_s, 5,  "SUB");
        check_value(Out_ALU_s, 4,  "AND");
        check_value(Out_ALU_s, 31, "OR");
        check_value(Out_ALU_s, 27, "XOR");
        check_value(Out_ALU_s, 300, "MULTU");
        check_value(Out_ALU_s, 320, "SLL");
        check_value(Out_ALU_s, 1, "SRL");
        
        -- SRA Check
        -- We wait a bit for the ADDI -16 setup instruction to pass
        wait for 40 ns; 
        
        -- Expected: -1 (0xFFFFFFFF)
        check_value(Out_ALU_s, -1, "SRA");
        
        report "ALL CHECKS DONE";
        wait;
    end process;
end Behavioral;