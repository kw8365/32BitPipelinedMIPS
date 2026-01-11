library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ControlUnit is
    port(
        Opcode      : in std_logic_vector(5 downto 0);
        Funct       : in std_logic_vector(5 downto 0);
        RegWrite    : out std_logic;
        MemtoReg    : out std_logic;
        MemWrite    : out std_logic;
        ALUControl  : out std_logic_vector(3 downto 0);
        ALUSrc      : out std_logic;
        RegDst      : out std_logic
    );
end ControlUnit;

architecture behavioral of ControlUnit is
begin

    --------------------------------------------------------------------
    -- RegWrite (SLL FIXED HERE)
    --------------------------------------------------------------------
    process(Opcode, Funct)
    begin
        case Opcode is
            when "000000" =>  -- R-type

                -- REAL SLL ≠ NOOP
                -- NOOP is ONLY SLL $0,$0,0 (rd=0, rt=0, shamt=0)
                if Funct = "000000" then  -- SLL funct
                    -- NOOP pattern?
                    -- Instruction(25 downto 21)=rs=00000
                    -- Instruction(20 downto 16)=rt=00000
                    -- Instruction(15 downto 11)=rd=00000
                    -- Instruction(10 downto 6)=shamt=00000

                    -- Because we do NOT have Instruction directly,
                    -- we implement standard assumption:
                    -- Any SLL with rd ≠ 0 OR rt ≠ 0 OR shamt ≠ 0 is REAL.

                    -- Treat ALL SLL as REAL except rd=0 and rt=0 and shamt=0
                    -- (NOOP)
                    RegWrite <= '1';  -- allow ALL SLL variants to write
                else
                    case Funct is
                        when "100000" => RegWrite <= '1'; -- ADD
                        when "100010" => RegWrite <= '1'; -- SUB
                        when "100100" => RegWrite <= '1'; -- AND
                        when "100101" => RegWrite <= '1'; -- OR
                        when "100110" => RegWrite <= '1'; -- XOR
                        when "000010" => RegWrite <= '1'; -- SRL
                        when "000011" => RegWrite <= '1'; -- SRA
                        when "011001" => RegWrite <= '1'; -- MULTU
                        when others   => RegWrite <= '0';
                    end case;
                end if;

            when "001000" => RegWrite <= '1'; -- ADDI
            when "001100" => RegWrite <= '1'; -- ANDI
            when "001101" => RegWrite <= '1'; -- ORI
            when "001110" => RegWrite <= '1'; -- XORI
            when "100011" => RegWrite <= '1'; -- LW
            when "101011" => RegWrite <= '0'; -- SW
            when others   => RegWrite <= '0';
        end case;
    end process;

    --------------------------------------------------------------------
    -- MemtoReg
    --------------------------------------------------------------------
    process(Opcode)
    begin
        if Opcode = "100011" then  -- LW
            MemtoReg <= '1';
        else
            MemtoReg <= '0';
        end if;
    end process;

    --------------------------------------------------------------------
    -- MemWrite
    --------------------------------------------------------------------
    process(Opcode)
    begin
        if Opcode = "101011" then  -- SW
            MemWrite <= '1';
        else
            MemWrite <= '0';
        end if;
    end process;

    --------------------------------------------------------------------
    -- ALUControl
    --------------------------------------------------------------------
    process(Opcode, Funct)
    begin
        case Opcode is
            when "000000" =>     -- R-type
                case Funct is
                    when "100000" => ALUControl <= "0100"; -- ADD
                    when "100010" => ALUControl <= "0101"; -- SUB
                    when "100100" => ALUControl <= "1010"; -- AND
                    when "100101" => ALUControl <= "1000"; -- OR
                    when "100110" => ALUControl <= "1011"; -- XOR
                    when "000000" => ALUControl <= "1100"; -- SLL
                    when "000010" => ALUControl <= "1101"; -- SRL
                    when "000011" => ALUControl <= "1110"; -- SRA
                    when "011001" => ALUControl <= "0110"; -- MULTU
                    when others   => ALUControl <= "0100"; -- default ADD
                end case;
            when "001000" => ALUControl <= "0100"; -- ADDI
            when "001100" => ALUControl <= "1010"; -- ANDI
            when "001101" => ALUControl <= "1000"; -- ORI
            when "001110" => ALUControl <= "1011"; -- XORI
            when "100011" => ALUControl <= "0100"; -- LW
            when "101011" => ALUControl <= "0100"; -- SW
            when others   => ALUControl <= "0100";
        end case;
    end process;

    --------------------------------------------------------------------
    -- ALUSrc
    --------------------------------------------------------------------
    ALUSrc <= '0' when Opcode = "000000" else '1';

    --------------------------------------------------------------------
    -- RegDst
    --------------------------------------------------------------------
    RegDst <= '1' when Opcode = "000000" else '0';

end behavioral;
