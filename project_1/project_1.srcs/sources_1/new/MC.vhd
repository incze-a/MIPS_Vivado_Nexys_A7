----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/10/2025 12:30:31 PM
-- Design Name: 
-- Module Name: MC - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity MC is
    Port ( instr : in STD_LOGIC_VECTOR (2 downto 0); -- op code
           reg_wr : out STD_LOGIC;
           reg_dst : out STD_LOGIC;
           ext_op : out STD_LOGIC;
           jump : out STD_LOGIC;
           branch : out STD_LOGIC;
           mem_wr : out STD_LOGIC;
           mem_reg : out STD_LOGIC;
           alu_src : out STD_LOGIC;
           alu_op : out STD_LOGIC_VECTOR (2 downto 0));
end MC;

architecture Behavioral of MC is

begin

process(instr)
begin
--initialize with 0
reg_wr<='0';
reg_dst<='0';
ext_op<='0';
jump<='0';
branch<='0';
mem_wr<='0';
mem_reg<='0';
alu_src<='0';
alu_op<="000";

case(instr) is
when "000" => --op code 0 means R type instr
reg_dst<='1'; reg_wr<='1'; alu_op<="000";
when "001" => -- addi
reg_wr<='1'; ext_op<='1'; alu_src<='1'; alu_op<="001";
when "010" => -- load word
ext_op<='1'; alu_src<='1'; reg_wr<='1'; alu_op<="010"; mem_reg<='1';
when "011" => -- store word
ext_op<='1'; mem_wr<='1'; alu_src<='1'; alu_op<="011";
when "100" => -- beq
ext_op<='1'; branch<='1'; alu_op<="100";
when "101" => -- andi
alu_op<="101"; alu_src<='1'; reg_wr<='1';
when "110" => --ori
alu_op<="110"; alu_src<='1';  reg_wr<='1';
when "111" => -- jump
alu_op<="111"; jump<='1';
when others => alu_op<="000";
end case;
end process;

end Behavioral;
