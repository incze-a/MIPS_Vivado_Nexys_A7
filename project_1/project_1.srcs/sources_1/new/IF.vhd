----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03/25/2025 10:27:19 AM
-- Design Name: 
-- Module Name: IF - Behavioral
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

entity ifetch is
    Port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           rst : in STD_LOGIC;
           ja : in STD_LOGIC_VECTOR (15 downto 0);
           ba : in STD_LOGIC_VECTOR (15 downto 0);
           jump : in STD_LOGIC;
           pcsrc : in STD_LOGIC;
           instruction : out STD_LOGIC_VECTOR (15 downto 0);
           pc : out STD_LOGIC_VECTOR (15 downto 0));
end ifetch;

architecture Behavioral of ifetch is

type rom is array(0 to 255) of std_logic_vector(16-1 downto 0);
signal mem_rom: rom:=(
"0010000010000101",
"0010000100001010",
"0010000110000010",
"0000010101000000",
"0001000011010010",
"0000010110000000",
"0000000011111011",
"0000000101001100",
"0000010101010101",
"0000010101100110",
"1010011110000011",
"1101000100000111",
"0110001000000000",
"0100001100000000",
--"1001001100000000",
"1110000000000000",
others=>x"0000");

signal address: std_logic_vector(15 downto 0):=x"0000";
signal pc_in: std_logic_vector(15 downto 0):=x"0000";
signal adder_output: std_logic_vector(15 downto 0):=x"0000";
signal mux1: std_logic_vector(15 downto 0):=x"0000";
signal mux2: std_logic_vector(15 downto 0):=x"0000";

begin

--pc and rom
process(clk,en,rst)
begin
if rising_edge(clk) then
if rst='1' then address<=x"0000";
elsif en='1' then
address<=pc_in;
end if;
end if;
end process;
instruction<=mem_rom(conv_integer(address(7 downto 0)));
--end pc and rom part

--adder
adder_output<=address+x"0001";

--mux1
process(pcsrc)
begin
if pcsrc='0' then
mux1<=adder_output;
else mux1<=ba;
end if;
end process;

--mux2
process(jump)
begin
if jump='1' then
mux2<=ja;
else mux2<=mux1;
end if;
end process;

pc_in<=mux2;
pc<=adder_output;

end Behavioral;
