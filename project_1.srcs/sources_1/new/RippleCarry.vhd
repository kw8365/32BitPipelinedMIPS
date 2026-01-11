library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity RCA_Subtractor is
    Generic(N: Integer := 32);
    Port(
        A: in std_logic_vector(N-1 downto 0);
        B: in std_logic_vector(N-1 downto 0);
        OP: in std_logic; -- '0' for Add, '1' for Subtract
        Sum: out std_logic_vector(N-1 downto 0)
    );
end RCA_Subtractor;

architecture Structural of RCA_Subtractor is
    component FullAdder is
        Port(
            Ain: in std_logic;
            Bin: in std_logic;
            Cin: in std_logic;
            Cout: out std_logic;
            Sum: out std_logic
        );
    end component;
    
    signal Carry: std_logic_vector(N downto 0);
    signal B_modified: std_logic_vector(N-1 downto 0);
    
begin
    -- Create the modified B signal (B for add, ~B for subtract)
    B_modified <= B when OP = '0' else not B;
    
    -- Set initial carry-in (0 for add, 1 for subtract)
    Carry(0) <= OP; 
    
    RCA_Chain: for i in 0 to N-1 generate
        FA_i: FullAdder
            port map(
                Ain => A(i),
                Bin => B_modified(i),
                Cin => Carry(i),
                Cout => Carry(i+1),
                Sum => Sum(i)
            );
    end generate;
end Structural;