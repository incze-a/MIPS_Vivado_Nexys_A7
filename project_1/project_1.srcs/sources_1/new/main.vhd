library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_arith.all;
  use ieee.std_logic_unsigned.all;

entity proba1 is
  port (
    clk : in std_logic;
    btn : in  std_logic_vector(4  downto 0);
    sw  : in  std_logic_vector(15 downto 0);
    led : out std_logic_vector(15 downto 0);
    an  : out std_logic_vector(7  downto 0);
    cat : out std_logic_vector(6  downto 0)
  );
end entity proba1;

architecture behavioral of proba1 is  

signal en: std_logic:='0';
signal cnt1: std_logic_vector(7 downto 0):=x"00";
signal DO: std_logic_vector(15 downto 0);

component mpg is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC;
           enable : out STD_LOGIC);
end component mpg;

component SSD is
    Port ( digit0 : in STD_LOGIC_VECTOR (3 downto 0);
           digit1 : in STD_LOGIC_VECTOR (3 downto 0);
           digit2 : in STD_LOGIC_VECTOR (3 downto 0);
           digit3 : in STD_LOGIC_VECTOR (3 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0);
           an : out STD_LOGIC_VECTOR (3 downto 0);
           clk : in std_logic);
end component SSD;
signal small_an:std_logic_vector(3 downto 0):="0000";

type ROM is array (0 to 255) of std_logic_vector(16-1 downto 0);
signal mem_rom : ROM:=(x"0000",x"0001",x"0020",x"0300",others=>x"0000");

component ifetch is
    Port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           rst : in STD_LOGIC;
           ja : in STD_LOGIC_VECTOR (15 downto 0);
           ba : in STD_LOGIC_VECTOR (15 downto 0);
           jump : in STD_LOGIC;
           pcsrc : in STD_LOGIC;
           instruction : out STD_LOGIC_VECTOR (15 downto 0);
           pc : out STD_LOGIC_VECTOR (15 downto 0));
end component ifetch;

signal rst: std_logic:='0';
signal display: std_logic_vector(15 downto 0):=x"0000";

--mips components start here
component ID is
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
end component ID;

component IE is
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
           MULTRes : out STD_LOGIC_VECTOR (31 downto 0));
end component IE;

component MC is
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
end component MC;

component MU is
    Port ( MemWrite : in STD_LOGIC;
           ALURes : in STD_LOGIC_VECTOR (15 downto 0);
           Rd2 : in STD_LOGIC_VECTOR (15 downto 0);
           MemData : out STD_LOGIC_VECTOR (15 downto 0);
           ALUResOut : out STD_LOGIC_VECTOR (15 downto 0);
           clk : in STD_LOGIC);
end component MU;

component reg_file is
    Port ( en1 : in STD_LOGIC;
           --en2 : in STD_LOGIC;
           ra1 : in STD_LOGIC_VECTOR (3 downto 0);
           ra2 : in STD_LOGIC_VECTOR (3 downto 0);
           wa : in STD_LOGIC_VECTOR (3 downto 0);
           wd : in STD_LOGIC_VECTOR (15 downto 0);
           clk : in STD_LOGIC;
           rd1 : out STD_LOGIC_VECTOR (15 downto 0);
           rd2 : out STD_LOGIC_VECTOR (15 downto 0));
end component reg_file;

signal instruction: std_logic_vector(15 downto 0):=x"0000";
signal branchaddr: std_logic_vector(15 downto 0):=x"0000";
signal jumpaddr: std_logic_vector(15 downto 0):=x"0000";
signal alu_res: std_logic_vector(15 downto 0):=x"0000";
signal mult_res: std_logic_vector(31 downto 0):=x"00000000";
signal write_data: std_logic_vector(15 downto 0):=x"0000";
signal mem_data: std_logic_vector(15 downto 0):=x"0000";
signal rd1: std_logic_vector(15 downto 0):=x"0000";
signal rd2: std_logic_vector(15 downto 0):=x"0000";
signal ext_imm: std_logic_vector(15 downto 0):=x"0000";
signal pc: std_logic_vector(15 downto 0):=x"0000";
signal Hi: std_logic_vector(15 downto 0):=x"0000";
signal Lo: std_logic_vector(15 downto 0):=x"0000";
signal func: std_logic_vector(2 downto 0):="000";
signal alu_op: std_logic_vector(2 downto 0):="000";
signal reg_wr: std_logic;
signal reg_dst: std_logic;
signal ext_op: std_logic;
signal jump: std_logic;
signal branch: std_logic;
signal mem_wr: std_logic;
signal mem_reg: std_logic;
signal alu_src: std_logic;
signal zero: std_logic;
signal sa: std_logic;

signal signals: std_logic_vector(15 downto 0):=x"0000";
signal ctrl: std_logic_vector(2 downto 0);
signal led_code: std_logic_vector(15 downto 0):=x"0000";

--pipeline starts here
--if/id
signal IFID_instr, IFID_pc: std_logic_vector(15 downto 0);
--id/ex
signal IDEX_rd1, IDEX_rd2, IDEX_ext_imm,IDEX_pc: std_logic_vector(15 downto 0);
signal IDEX_func, IDEX_rs, IDEX_rt, IDEX_rd, IDEX_alu_op: std_logic_vector(2 downto 0);
signal IDEX_reg_dst, IDEX_alu_src, IDEX_mem_read, IDEX_mem_write, IDEX_mem_reg, IDEX_reg_write: std_logic;
--ex/mem
signal EXMEM_alu_res, EXMEM_write_data: std_logic_vector(15 downto 0);
signal EXMEM_write_reg:std_logic_vector(2 downto 0);
signal EXMEM_mem_write, EXMEM_mem_reg, EXMEM_reg_write: std_logic;
--mem/wb
signal MEMWB_mem_data, MEMWB_alu_res: std_logic_vector(15 downto 0);
signal MEMWB_write_reg:std_logic_vector(2 downto 0);
signal MEMWB_mem_reg, MEMWB_reg_write: std_logic;
begin

--pipeline procs
--ifid procs
process(clk, rst)
begin
if rst='1' then
IFID_instr<=x"0000";
IFID_pc<=x"0000";
elsif rising_edge(clk) then
IFID_instr<=instruction;
IFID_pc<=pc;
end if;
end process;
--idex proc
process(rst, clk)
begin
  if rst = '1' then
  IDEX_rd1        <= (others => '0');
  IDEX_rd2        <= (others => '0');
  IDEX_ext_imm       <= (others => '0');
  IDEX_pc         <= (others => '0');
  IDEX_rs         <= (others => '0');
  IDEX_rt         <= (others => '0');
  IDEX_rd         <= (others => '0');
  IDEX_reg_dst    <= '0';
  IDEX_alu_src    <= '0';
  IDEX_alu_op     <= (others => '0');
  IDEX_mem_write  <= '0';
  IDEX_mem_reg <= '0';
  IDEX_reg_write  <= '0';
elsif rising_edge(clk) then
  IDEX_rd1        <= rd1;
  IDEX_rd2        <= rd2;
  IDEX_ext_imm        <= ext_imm;
  IDEX_pc         <= IFID_pc;
  IDEX_rs         <= instruction(12 downto 10);
  IDEX_rt         <= instruction(9 downto 7);
  IDEX_rd         <= instruction(6 downto 4);
  IDEX_reg_dst    <= reg_dst;
  IDEX_alu_src    <= alu_src;
  IDEX_alu_op     <= alu_op;
  IDEX_mem_write  <= mem_wr;
  IDEX_mem_reg <= mem_reg;
  IDEX_reg_write  <= reg_wr;
end if;
end process;
--exmem proc
process(clk,rst)
begin
  if rst = '1' then
  EXMEM_alu_res <= (others => '0');
  EXMEM_write_data <= (others => '0');
  EXMEM_write_reg  <= (others => '0');
  EXMEM_mem_write  <= '0';
  EXMEM_mem_reg <= '0';
  EXMEM_reg_write  <= '0';
elsif rising_edge(clk) then
  EXMEM_alu_res <= alu_res;
  EXMEM_write_data <= IDEX_rd2;
  if(IDEX_reg_dst='1') then EXMEM_write_reg<=IDEX_rd;
  else EXMEM_write_reg<=IDEX_rt;
  end if;
  EXMEM_mem_write  <= IDEX_mem_write;
  EXMEM_mem_reg <= IDEX_mem_reg;
  EXMEM_reg_write  <= IDEX_reg_write;
end if;
end process;
--memwb proc
process(clk, rst)
begin
  if rst = '1' then
    MEMWB_mem_data   <= (others => '0');
    MEMWB_alu_res <= (others => '0');
    MEMWB_write_reg  <= (others => '0');
    MEMWB_mem_reg <= '0';
    MEMWB_reg_write  <= '0';
  elsif rising_edge(clk) then
    MEMWB_mem_data   <= mem_data;
    MEMWB_alu_res <= EXMEM_alu_res;
    MEMWB_write_reg  <= EXMEM_write_reg;
    MEMWB_mem_reg <= EXMEM_mem_reg;
    MEMWB_reg_write  <= EXMEM_reg_write;
  end if;
end process;

--final proc
process
begin
if MEMWB_mem_reg='1' then
write_data<=MEMWB_mem_data;
else write_data<=MEMWB_alu_res;
end if;
end process;
--final FINL proc
process(clk)
begin
if rising_edge(clk) then
    if MEMWB_reg_write='1' then
    --uhh how do i put this in mu
    end if;
    end if;
    end process;

--rom
process(clk,en)
begin
if rising_edge(clk) then
if en='1' then
cnt1<=cnt1+1;
end if;
end if;
end process;

DO<=mem_rom(conv_integer(cnt1));
jumpaddr<="000"&instruction(12 downto 0);
--end of rom

mpg1: mpg port map(clk=>clk,btn=>btn(0),enable=>en);
mpg2: mpg port map(clk=>clk,btn=>btn(1),enable=>rst);
if1: ifetch port map(clk=>clk,en=>en,rst=>rst,ja=>jumpaddr,
ba=>branchaddr, jump=>jump, pcsrc=>branch, instruction=>instruction, pc=>pc); --smth here to fix
ssd1: ssd port map(digit0=>display(3 downto 0),
digit1=>display(7 downto 4),
digit2=>display(11 downto 8),
digit3=>display(15 downto 12),cat=>cat,an=>small_an,clk=>clk);
an<="1111"&small_an;

--mips port maps
id1: ID port map (clk=>clk, instr=>IFID_instr, reg_wr=>reg_wr, reg_dst=>reg_dst,
write_data=>write_data, ext_op=>ext_op, rd1=>rd1, rd2=>rd2, ext_imm=>ext_imm, func=>func, sa=>sa);
mc1: MC port map (instr=>IFID_instr(15 downto 13), reg_wr=>reg_wr, reg_dst=>reg_dst, ext_op=>ext_op,
jump=>jump, branch=>branch, mem_wr=>mem_wr, mem_reg=>mem_reg, alu_src=>alu_src, alu_op=>alu_op);
ie1: IE port map (Rd1=>IDEX_rd1, ALUSrc=>IDEX_alu_src, Rd2=>IDEX_rd2, Ext_imm=>IDEX_ext_imm, sa=>sa, func=>IDEX_func,
ALUOp=>IDEX_alu_op, pc=>IDEX_pc, BranchAddrs=>branchaddr, Zero=>zero, ALURes=>alu_res, MULTRes=>mult_res);
mu1: MU port map (MemWrite=>mem_wr, ALURes=>alu_res, Rd2=>rd2, MemData=>mem_data, ALUResOut=>alu_res, clk=>clk);
Hi<=mult_res(31 downto 16);
Lo<=mult_res(15 downto 0);

--write data mux
process(mem_reg)
begin
if mem_reg='1' then
    write_data<=mem_data;
    else write_data<=alu_res;
end if;
end process;

--disp pc or instr
ctrl<=sw(7 downto 5);
process(ctrl)
begin
case (ctrl) is
when "000" => display<=instruction;
when "001" => display<=pc; -- pc+1?
when "010" => display<=rd1;
when "011" => display<=rd2;
when "100" => display<=ext_imm;
when "101" => display<=alu_res;
when "110" => display<=mem_data;
when "111" => display<=write_data;
when others => display<=x"0000";
end case;
end process;

signals<="00000000" & reg_dst & ext_op & alu_src & branch & jump & mem_wr & mem_reg & reg_wr;
led_code<=alu_op&"0000000000000";

process(sw(0)) --leds
begin
if sw(0)='1' then
led<=led_code;
else
led<=signals;
end if;
end process;

end architecture behavioral; 