----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/10/2025 12:27:56 PM
-- Design Name: 
-- Module Name: ID - Behavioral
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

entity ID is
    Port ( clk : in STD_LOGIC;
           instr : in STD_LOGIC_VECTOR (15 downto 0);
           reg_wr : in STD_LOGIC;
           reg_dst : in STD_LOGIC;
           write_data : in STD_LOGIC_VECTOR (15 downto 0);
           ext_op : in STD_LOGIC;
           rd1 : out STD_LOGIC_VECTOR (15 downto 0);
           rd2 : out STD_LOGIC_VECTOR (15 downto 0);
           ext_imm : out STD_LOGIC_VECTOR (15 downto 0);
           func : out STD_LOGIC_VECTOR (2 downto 0);
           sa : out STD_LOGIC);
end ID;

architecture Behavioral of ID is

--reg file signals
signal ra1: std_logic_vector(2 downto 0):="000";
signal ra2: std_logic_vector(2 downto 0):="000";
signal wa: std_logic_vector(2 downto 0):="000";
signal wd: std_logic_vector(15 downto 0):=x"0000";
type reg_array is array (0 to 7) of std_logic_vector(15 downto 0);
signal reg_file : reg_array:=(others=>x"0000");
--end of reg file signals

begin

ra1<=instr(12 downto 10);
ra2<=instr(9 downto 7);

process(ext_op) -- ext unit
begin
case (ext_op) is
when '0' => ext_imm<=x"00"&'0'&instr(6 downto 0);
when '1' => 
if instr(6) = '1' then ext_imm <= x"FF"&'1'&instr(6 downto 0);
else ext_imm<=x"00"&'0'&instr(6 downto 0); 
end if;
when others=> ext_imm<=x"0000";
end case;
end process;

process(reg_dst) -- mux
begin
case(reg_dst) is
when '0' => wa<= instr(9 downto 7);
when '1' => wa<= instr(6 downto 4);
when others => wa<="000";
end case;
end process;

process(clk) -- reg file
begin
if falling_edge(clk) then
if reg_wr = '1' then
reg_file(conv_integer(wa)) <= wd;
end if;
end if;
end process;
rd1<=reg_file(conv_integer(ra1));
rd2<=reg_file(conv_integer(ra2));

--
sa<=instr(3);
func<=instr(2 downto 0);

end Behavioral;
