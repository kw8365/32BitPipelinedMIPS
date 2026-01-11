-- FullAdder.vhd
-- Purpose: Performs 1-bit binary addition with correct carry logic.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity FullAdder is
    Port(
        Ain: in std_logic;
        Bin: in std_logic;
        Cin: in std_logic;
        Cout: out std_logic;
        Sum: out std_logic
    );
end FullAdder;

architecture Behavioral of FullAdder is
begin
    Sum <= Ain XOR Bin XOR Cin;
    Cout <= (Ain AND Bin) OR (Cin AND (Ain XOR Bin));
end Behavioral;-- FullAdder.vhd
-- Purpose: Performs 1-bit binary addition with correct carry logic.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity FullAdder is
    Port(
        Ain: in std_logic;
        Bin: in std_logic;
        Cin: in std_logic;
        Cout: out std_logic;
        Sum: out std_logic
    );
end FullAdder;

architecture Behavioral of FullAdder is
begin
    Sum <= Ain XOR Bin XOR Cin;
    Cout <= (Ain AND Bin) OR (Cin AND (Ain XOR Bin));
end Behavioral;