library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Multiplier is
    Generic(N: integer := 32);
    Port(
        A: in std_logic_vector(N/2-1 downto 0);  
        B: in std_logic_vector(N/2-1 downto 0);  
        Product: out std_logic_vector(N-1 downto 0) 
    );
end Multiplier;

architecture Structural of Multiplier is
    component HA is
        Port ( x, y : in STD_LOGIC; s, co : out STD_LOGIC);
    end component;
    
    component FullAdder is
        Port ( Ain, Bin, Cin : in STD_LOGIC; Cout, Sum : out STD_LOGIC);
    end component;

    -- Calculate sizes based on N
    constant HALF_N : integer := N/2;
    
    -- Types for partial products and intermediate results
    type t2d is array (0 to HALF_N-1) of std_logic_vector(HALF_N-1 downto 0);
    signal sand : t2d := (others => (others => '0'));  -- AND results
    signal ssum : t2d := (others => (others => '0'));  -- Sum results  
    signal scarry : t2d := (others => (others => '0')); -- Carry results

begin
    -- Generate AND gates for partial products
    G1: for col in 0 to HALF_N-1 generate
        ssum(0)(col) <= A(col) and B(0);  -- Direct AND operation
    end generate;

    -- First product bit
    Product(0) <= ssum(0)(0);

    -- Generate rows 1 to HALF_N-1
    G2: for row in 1 to HALF_N-1 generate
        G3: for col in 0 to HALF_N-1 generate
            -- AND gates for current row
            sand(row)(col) <= A(col) and B(row);
            
            -- First column in each row uses Half Adder
            G31: if col = 0 generate
                ha_col0: HA port map (
                    x => sand(row)(col), 
                    y => ssum(row-1)(col+1),
                    s => ssum(row)(col), 
                    co => scarry(row)(col)
                );
                -- Product bits from first column
                Product(row) <= ssum(row)(0);
            end generate G31;
            
            -- Middle columns use Full Adders
            G32: if col > 0 and col < HALF_N-1 generate
                fa_cols: FullAdder port map (
                    Ain => sand(row)(col),
                    Bin => ssum(row-1)(col+1), 
                    Cin => scarry(row)(col-1),
                    Sum => ssum(row)(col),
                    Cout => scarry(row)(col)
                );
            end generate G32;
            
            -- Last column uses Full Adder with carry only
            G33: if col = HALF_N-1 generate
                fa_last: FullAdder port map (
                    Ain => sand(row)(col),
                    Bin => scarry(row-1)(col),  -- Carry from previous row
                    Cin => scarry(row)(col-1),
                    Sum => ssum(row)(col),
                    Cout => scarry(row)(col)
                );
            end generate G33;
        end generate G3;
    end generate G2;

    -- Connect final outputs
    G4: for i in 0 to HALF_N-2 generate
        Product(HALF_N + i) <= ssum(HALF_N-1)(i+1);
    end generate G4;
    
    -- Final product bit
    Product(N-1) <= scarry(HALF_N-1)(HALF_N-1);
end Structural;