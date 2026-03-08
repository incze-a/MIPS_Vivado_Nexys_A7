----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/08/2025 11:24:45 AM
-- Design Name: 
-- Module Name: MU - Behavioral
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

entity MU is
    Port ( MemWrite : in STD_LOGIC;
           ALURes : in STD_LOGIC_VECTOR (15 downto 0);
           Rd2 : in STD_LOGIC_VECTOR (15 downto 0);
           MemData : out STD_LOGIC_VECTOR (15 downto 0);
           ALUResOut : out STD_LOGIC_VECTOR (15 downto 0);
           clk : in STD_LOGIC);
end MU;

architecture Behavioral of MU is
type t_ram is array(0 to 31) of std_logic_vector(15 downto 0);
signal ram : t_ram := (
  x"0001",  
  x"0002",
  x"0003",
  others => x"0000"
);

begin

ALUResOut<=ALURes;
MemData<=ram(conv_integer(ALURes));

process(ALURes, clk, Rd2, MemWrite)
begin
if rising_edge(clk) then
if MemWrite='1' then
ram(conv_integer(ALURes))<=Rd2;
end if;
end if;
end process;

end Behavioral;
