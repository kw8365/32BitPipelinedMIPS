library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity HA is
    Port ( x, y : in STD_LOGIC;
           s, co : out STD_LOGIC);
end HA;

architecture df of HA is
begin
    s <= x xor y;
    co <= x and y;
end df;