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

entity SSD is
    Port ( digit0 : in STD_LOGIC_VECTOR (3 downto 0);
           digit1 : in STD_LOGIC_VECTOR (3 downto 0);
           digit2 : in STD_LOGIC_VECTOR (3 downto 0);
           digit3 : in STD_LOGIC_VECTOR (3 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0);
           an : out STD_LOGIC_VECTOR (3 downto 0);
           clk : in std_logic);
end SSD;

architecture Behavioral of SSD is
signal sel : std_logic_vector(1 downto 0);
signal mux1,mux2: std_logic_vector(3 downto 0);
signal cnt: std_logic_vector(15 downto 0):=x"0000";
begin

process(clk)
begin
if rising_edge(clk) then
 cnt<=cnt+1;
end if;
end process;

sel<=cnt(15 downto 14);

process(sel)
begin 
 case sel is
 when "00" => mux1<=digit0;
 when "01" => mux1<=digit1;
 when "10" => mux1<=digit2;
 when others => mux1<=digit3;
 end case;
end process;

process(sel)
begin
case sel is
 when "00" => mux2<="1110";
 when "01" => mux2<="1101";
 when "10" => mux2<="1011";
 when others => mux2<="0111";
 end case;
end process;

process(mux1)
begin
case mux1 is
when "0000" => Cat<="1000000";
 when "0001"=> Cat<="1111001";
         when "0010" => Cat<= "0100100"; --2
      when "0011"=> Cat<= "0110000"; --3
       when "0100" => Cat<= "0011001" ;--4
       when "0101" => Cat<= "0010010" ;--5
       when "0110" => Cat<= "0000010"; --6
        when "0111" => Cat<= "1111000"; --7
         when "1000" => Cat<= "0000000"; --8
         when "1001" => Cat<= "0010000"; --9
      when "1010" => Cat<= "0001000" ;--A
      when "1011" => Cat<= "0000011"; --b
        when "1100" => Cat<= "1000110"; --C
       when "1101" => Cat<= "0100001" ;--d
         when "1110" => Cat<= "0000110"; --E
          when "1111" => Cat<= "0001110"; --F
  end case;       
end process;

An<=mux2;

end Behavioral;
