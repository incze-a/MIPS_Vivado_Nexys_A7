----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03/11/2025 08:33:24 PM
-- Design Name: 
-- Module Name: mpg - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_unsigned.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity mpg is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC;
           enable : out STD_LOGIC);
end mpg;

architecture Behavioral of mpg is

signal en: std_logic:='0';
signal cnt: std_logic_vector(15 downto 0):=x"0000";
signal q1: std_logic:='0';
signal q2: std_logic:='0';
signal q3: std_logic:='0';

begin

process(clk)
begin
if rising_edge(clk) then
cnt<=cnt+1;
end if;
end process;

process(clk, btn)
begin
if rising_edge(clk) then
if cnt=x"FFFF" then
q1<=btn;
end if;
q2<=q1;
q3<=q2;
end if;
end process;

enable<=q2 and (not q3);

end Behavioral;
