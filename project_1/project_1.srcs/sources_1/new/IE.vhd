----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/08/2025 10:30:46 AM
-- Design Name: 
-- Module Name: IE - Behavioral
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
use IEEE.numeric_std.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity IE is
    Port ( Rd1 : in STD_LOGIC_VECTOR (15 downto 0);
           ALUSrc : in STD_LOGIC;
           Rd2 : in STD_LOGIC_VECTOR (15 downto 0);
           Ext_imm : in STD_LOGIC_VECTOR (15 downto 0);
           sa : in STD_LOGIC;
           func : in STD_LOGIC_VECTOR (2 downto 0);
           ALUOp : in STD_LOGIC_VECTOR(2 downto 0);
           pc : in STD_LOGIC_VECTOR(15 downto 0);
           BranchAddrs : out STD_LOGIC_VECTOR (15 downto 0);
           Zero : out STD_LOGIC;
           ALURes : out STD_LOGIC_VECTOR (15 downto 0);
           MULTRes : out STD_LOGIC_VECTOR(31 downto 0));
end IE;

architecture Behavioral of IE is

signal alu_ctrl: std_logic_vector(2 downto 0):="000";
signal mux_out:std_logic_vector(15 downto 0):=x"0000";
signal shiftedExt: std_logic_vector(15 downto 0);
signal buf: std_logic_vector(15 downto 0):=x"0000";

begin

--shiftedExt<=Ext_imm(13 downto 0)&"00";

--process(pc, shiftedExt) -- adder
--begin
--BranchAddrs<=pc+"0100"+shiftedExt;
--end process;

BranchAddrs<=pc+1+Ext_imm;

process(Rd2, Ext_imm, ALUSrc) -- mux
begin
if ALUSrc='0' then
mux_out<=Rd2;
elsif ALUSrc='1' then
mux_out<=Ext_imm;
end if;
end process;

process(func, ALUOp) -- alu control
begin
case ALUOp is
when "000"=>
    case func is
    when "000" => alu_ctrl<="000"; --mult
    when "001" => alu_ctrl<="001"; --add
    when "010" => alu_ctrl<="010"; --sub
    when "011" => alu_ctrl<="011"; --sll
    when "100" => alu_ctrl<="100"; --srl
    when "101" => alu_ctrl<="101"; --and
    when "110" => alu_ctrl<="110"; --or
    when "111" => alu_ctrl<="111"; --div
    end case;
when "001" => alu_ctrl<="001"; --add
when "010" => alu_ctrl<="001"; --lw
when "011" => alu_ctrl<="001";--sw
when "100" => alu_ctrl<="010"; --beq
when "101" => alu_ctrl<="101"; --and
when "110" =>alu_ctrl<="110"; --or
when others => alu_ctrl<="000";
end case;
end process;

process(Rd1, mux_out, sa, alu_ctrl) -- alu with buf as result
begin
case alu_ctrl is
when "001" => buf<=Rd1+mux_out;
when "010" => buf<=Rd1-mux_out;
when "011" => if sa ='1' then buf<=mux_out(15 downto 1)&'0'; end if;
when "100" => if sa ='1' then buf<='0' & mux_out(14 downto 0); end if;
when "101" => buf<= Rd1 and mux_out;
when "110" => buf<=Rd1 or mux_out;
when "000" => MULTRes<=Rd1 * mux_out; --mult-- add a new 32 bit output
when "111" => MULTRes<=x"00000000"; --unsigned(Rd1) / unsigned(mux_out);
when others => buf<=x"0000";
end case;
end process;

process(buf) --zero
begin
if buf=x"0000" then Zero<='1';
else Zero<='0';
end if;
end process;

ALURes<=buf;

end Behavioral;
