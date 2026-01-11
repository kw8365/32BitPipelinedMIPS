library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InstructionMemory_V2 is
    port (
        addr  : in  std_logic_vector(27 downto 0);
        d_out : out std_logic_vector(31 downto 0)
    );
end InstructionMemory_V2;

architecture Behavioral of InstructionMemory_V2 is
begin
    process(addr)
        variable a : integer;
    begin
        a := to_integer(unsigned(addr));

        case a is
            -- PART 1: Hardware Demo
            when 0    => d_out <= X"8C0803FE"; 
            when 16   => d_out <= X"21090005"; 
            when 32   => d_out <= X"312A00FF"; 
            when 48   => d_out <= X"AC0A03FF"; 

            -- PART 2: Verification (Init)
            when 64   => d_out <= X"200B0014"; -- R11 = 20
            when 80   => d_out <= X"200C000F"; -- R12 = 15

            -- Arithmetic & Logic
            when 96   => d_out <= X"016C6820"; -- ADD
            when 112  => d_out <= X"016C7022"; -- SUB
            when 128  => d_out <= X"016C7824"; -- AND (4 -> R15)
            when 144  => d_out <= X"016C8025"; -- OR
            when 160  => d_out <= X"016C8826"; -- XOR
            
            -- Multiplication
            when 176  => d_out <= X"016C0019"; -- MULTU

            -- SLL & SRL
            when 192  => d_out <= X"016F9800"; -- SLL
            when 208  => d_out <= X"016FA002"; -- SRL

            -- SRA SETUP
            -- Load -16 (0xFFFFFFF0) into R18
            -- ADDI $18, $0, -16
            when 224  => d_out <= X"2012FFF0"; 

            -- SRA EXECUTION
            -- SRA $21, $18, $15  (Shift -16 right arithmetic by 4)
            -- 1111...10000 >> 4 = 1111...1111 (-1)
            -- Opcode 0 (R-type), Funct 3 (SRA)
            when 240  => d_out <= X"024FA883"; 

            when others => d_out <= X"00000000";
        end case;
    end process;
end Behavioral;
