library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    Generic(N: integer := 32);
    Port(
        in1: in std_logic_vector(N-1 downto 0);
        in2: in std_logic_vector(N-1 downto 0);
        control: in std_logic_vector(3 downto 0);
        out1: out std_logic_vector(N-1 downto 0)
    );
end alu;

architecture Behavioral of alu is
    component Multiplier is
        Generic(N: integer := 32);
        Port(
            A: in std_logic_vector(N/2-1 downto 0);
            B: in std_logic_vector(N/2-1 downto 0);
            Product: out std_logic_vector(N-1 downto 0)
        );
    end component;
    
    signal logic_result : std_logic_vector(N-1 downto 0);
    signal shift_result : std_logic_vector(N-1 downto 0);
    signal arith_result : std_logic_vector(N-1 downto 0);
    signal mult_result : std_logic_vector(N-1 downto 0);
    signal shamt : integer range 0 to 31;
    signal mult_A, mult_B : std_logic_vector(N/2-1 downto 0);
    
begin
    -- Determine shift amount from lower 5 bits of in2
    shamt <= to_integer(unsigned(in2(4 downto 0))) when N = 32 else
             to_integer(unsigned(in2(1 downto 0))); 
    
    -- Split inputs for Multiplier (Lower half of bits)
    mult_A <= in1(N/2-1 downto 0);
    mult_B <= in2(N/2-1 downto 0);
    
    Mult_Unit: Multiplier
        generic map(N => N)
        port map(A => mult_A, B => mult_B, Product => mult_result);
    
    -- Arithmetic Process
    process(in1, in2, control)
    begin
        case control is
            when "0100" => -- ADD/ADDI
                arith_result <= std_logic_vector(unsigned(in1) + unsigned(in2)); 
            when "0101" => -- SUB 
                arith_result <= std_logic_vector(signed(in1) - signed(in2));
            when others =>
                arith_result <= (others => '0');
        end case;
    end process;
    
    -- Logic Process
    process(in1, in2, control)
    begin
        case control is
            when "1010" => logic_result <= in1 and in2;
            when "1000" => logic_result <= in1 or in2;
            when "1011" => logic_result <= in1 xor in2;
            when others => logic_result <= (others => '0');
        end case;
    end process;
    
    -- Shift Process
    process(in1, shamt, control)
    begin
        case control is
            when "1100" => shift_result <= std_logic_vector(shift_left(unsigned(in1), shamt));
            when "1101" => shift_result <= std_logic_vector(shift_right(unsigned(in1), shamt));
            when "1110" => shift_result <= std_logic_vector(shift_right(signed(in1), shamt));
            when others => shift_result <= (others => '0');
        end case;
    end process;
    
    -- Mux Process
    process(control, arith_result, logic_result, shift_result, mult_result)
    begin
        case control is
            when "0100" | "0101" => out1 <= arith_result; 
            when "0110" => out1 <= mult_result;
            when "1010" | "1000" | "1011" => out1 <= logic_result;
            when "1100" | "1101" | "1110" => out1 <= shift_result;
            when others => out1 <= (others => '0');
        end case;
    end process;
end Behavioral;