-- Modelisation  8085

library ieee;
use ieee.std_logic_1164.all;

-- package pour la definition de types
package mypack is
	subtype octet is std_logic_vector (7 DOWNTO 0);
	subtype long_octet is std_logic_vector (15 DOWNTO 0);
	type array_octet is array(natural range<>) of octet;
	type array_long_octet is array(natural range<>) of long_octet;
end mypack;


library ieee;
use ieee.std_logic_1164.all;

-- Déclaration des retards
package delay_cpu_pack is
	constant imp_mot : std_logic_vector(15 downto 0) := ('Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z','Z');
	constant tAL : time := 25 ns;
	constant tLA : time := 25 ns;
	constant tAC : time := 60 ns;
	constant tCC_RD : time := 20 ns;
	constant tCA : time := 30 ns;
	constant tCL : time := 12 ns;
	constant tWD : time := 30 ns;
end delay_cpu_pack;

library ieee;
use ieee.std_logic_1164.all;
use work.mypack.all;
package cpu_archi_pack is
	constant adr_rom : long_octet := X"0000"; 	
	constant adr_ram1 : long_octet := X"8000"; 
	constant adr_ram2 : long_octet := X"4002"; 
	constant adr_ram3 : long_octet := X"C000"; 

-- DECLARATION DES INSTRUCTIONS
-- Premiere serie liee aux passages des données
-- charge paire registres BC vers A et registre Temp
	constant LDAIX_BC : octet := X"01";
-- charge B vers A 
	constant LDAX_B : octet := X"2A";
-- charge B vers Temp 
	constant LDIX_B : octet := X"20";
-- sauvegarde A dans B 
	constant STAX_B : octet := X"02";
-- Initialise B avec une valeur --> necessite 1 octet de donnée a suivre
	constant Init_B : octet := X"13";
-- Met valeur registre B dans C
	constant MOV_B_C : octet := X"70";
-- Met valeur registre C dans B
	constant MOV_C_B : octet := X"71";
-- Met valeur registre B dans memoire -> necessite 2 octets d'adresse à suivre
	constant MOVM_B_M : octet := X"76";
-- Met valeur registre C dans memoire -> necessite 2 octets d'adresse à suivre
	constant MOVM_C_M : octet := X"77";
-- Met valeur de mémoire dans B  -> necessite 2 octets d'adresse à suivre
	constant MOVM_M_B : octet := X"7E";	
-- Met valeur de mémoire dans C  -> necessite 2 octets d'adresse à suivre
	constant MOVM_M_C : octet := X"7F";	
-- saut inconditionnel  -> necessite 2 octets d'adresse à suivre
	constant JMP : octet := X"C3";
-- saut à 0  -> necessite 2 octets d'adresse à suivre
	constant JZ : octet := X"C4";	
-- Instruction pas d'operation
	constant NOP : octet := X"FF";	

-- Seconde serie liee aux traitements dans l'ALU.
-- Incremente registres B et C
	constant INC_BC : octet := X"03";
-- Decremente registres B et C
	constant DEC_BC : octet := X"0B";
-- additionne A et Temp avec resultat en C
	constant ADX_A_I : octet := X"80";
-- additionne Temp a A et avec resultat uniquement en A
	constant ADDA_I : octet := X"81";
-- Soustrait Temp a A et  avec resultat en C
	constant SBX_A_I : octet := X"82";
-- additionne Temp a A et avec resultat uniquement en A
	constant SUBA_I : octet := X"83";
-- ET logique entre A et Temp avec resultat en C	
	constant AND_A_I : octet := X"84";
-- OU logique entre A et Temp avec resultat en C	
	constant OR_A_I : octet := X"85";
-- OU EXCLUSIF logique entre A et Temp avec resultat en C	
	constant XOR_A_I : octet := X"86";

-- Declaration du premier programme
-- Permet la validation de la premiere serie de jeux d'instructions
-- En final doit contenir la valeur AA en Ram3, et reboucle en 00
	
Constant Program_test1 : array_octet(127 downto 0) := (	0 => Init_B, 1 => X"AA", -- Init de B a AA								
							2 => LDAX_B, -- on charge A avec B
							3 => MOVM_B_M, 4 => adr_ram1(7 DOWNTO 0), 5 => adr_ram1(15 downto 8), -- met B dans Ram 1
							6 => MOVM_M_C, 7 => adr_ram1(7 DOWNTO 0), 8 => adr_ram1(15 downto 8), -- met dans C valeur de ram1 --> retrouve AA.
							9 => JMP, 10 => X"40", 11 => X"00", -- saut a l'adresse 64
							64 => MOVM_M_B, 65 => adr_ram2(7 DOWNTO 0), 66 => adr_ram2(15 downto 8), -- met dans B valeur de ram3 adresse 2.
							67 => MOV_C_B, -- met valeur C dans B
							68 => LDAIX_BC, -- charge Accu et Temp avec B C
							69 => MOV_B_C, -- met valeur B dans C
							70 => LDAX_B, -- met valeur A dans B
							71 => MOV_B_C, -- met valeur B dans C
							72 => MOVM_C_M, 73 => adr_ram3(7 DOWNTO 0), 74 => adr_ram3(15 downto 8), -- met valeur C dans ram1 adresse 0
							75 => JMP, 76 => X"00", 77 => X"00", -- saut a l'adresse 0
							others => NOP);



-- Declaration du second programme
-- Permet la validation de la seconde serie de jeux d'instructions
-- En final doit contenir la valeur AA en Ram3, et reboucle en 00
-- valeurs attendues en ram1 (0 : "00", 1 : "B0", 2 : "FF", 3 : "FF", 4 : "FA", 5 : "EB", 6 : "03", 7 : "FF", 8 : "FC")
	
Constant Program_test2 : array_octet(127 downto 0) := (	0 => Init_B, 1 => X"FE", -- Initialise B
							2 => MOV_B_C, -- met valeur B dans C
							3 => Init_B, 4 => X"AF", -- Initialise B
							5 => INC_BC, -- Incremente B et C simultanément avec B comme MSB
							6 => INC_BC, -- Incremente B et C simultanément avec B comme MSB
							7 => MOVM_C_M, 8 => X"00", 9 => X"80", -- sauvegarde C en ram1 adresse 0
							10 => MOVM_B_M, 11 => X"01", 12 => X"80", -- sauvegarde B en ram1 adresse 1
							13 => Init_B, 14 => X"01", -- Initialise B
							15 => MOV_B_C, -- met valeur B dans C
							16 => Init_B, 17 => X"00", -- Initialise B
							18 => DEC_BC, -- decremente B et C simultanément avec B comme MSB
							19 => DEC_BC, -- decremente B et C simultanément avec B comme MSB
							20 => MOVM_C_M, 21 => X"02", 22 => X"80", -- sauvegarde C en ram1 adresse 2
							23 => MOVM_B_M, 24 => X"03", 25 => X"80", -- sauvegarde B en ram1 adresse 3
							26 => Init_B, 27 => X"05", -- Initialise B
							28 => MOV_B_C, -- met valeur B dans C
							29 => Init_B, 30 => X"F0", -- Initialise B
							31 => LDAIX_BC, -- charge Accu et Temp avec B C
							32 => ADDA_I, -- additionne Temp a Accu
							33 => ADX_A_I, -- additionne Temp et Accu resultat dans C
							34 => MOVM_C_M, 35 => X"04", 36 => X"80", -- sauvegarde C en ram1 adresse 4
							37 => SUBA_I, -- soustrait Temp a Accu
							38 => SBX_A_I, -- soustrait Temp et Accu resultat dans C
							39 => MOVM_C_M, 40 => X"05", 41 => X"80", -- sauvegarde C en ram1 adresse 5
							42 => Init_B, 43 => X"AB", -- Initialise B
							44 => MOV_B_C, -- met valeur B dans C
							45 => Init_B, 46 => X"57", -- Initialise B
							47 => LDAIX_BC, -- charge Accu et Temp avec B C
							48 => AND_A_I, -- AND entre Accu et Temp
							49 => MOVM_C_M, 50 => X"06", 51 => X"80", -- sauvegarde C en ram1 adresse 6
							52 => OR_A_I, -- OR entre Accu et Temp
							53 => MOVM_C_M, 54 => X"07", 55 => X"80", -- sauvegarde C en ram1 adresse 7
							56 => XOR_A_I, -- XOR entre Accu et Temp
							57 => MOVM_C_M, 58 => X"08", 59 => X"80", -- sauvegarde C en ram1 adresse 8
							60 => JMP, 61 => X"00", 62 => X"00", -- saut a l'adresse 0						
							others => NOP);

-- Declaration du programme de test de JZ
	
Constant Program_test3 : array_octet(127 downto 0) := (	0 => Init_B, 1 => X"FE", -- Initialise B
							2 => MOV_B_C, -- met valeur B dans C
							3 => Init_B, 4 => X"AF", -- Initialise B
							5 => LDAIX_BC, -- charge Accu et Temp avec B C
							6 => SUBA_I, -- soustrait Temp a Accu
							7 => JZ, 8 => X"00", 9 => X"40", -- saut a l'adresse 64
							64 => Init_B, 65 => X"67",
							66 => MOV_B_C, -- met valeur B dans C
							67 => Init_B, 68 => X"66", -- Initialise B
							69 => LDAIX_BC, -- charge Accu et Temp avec B C
							70 => SUBA_I, -- soustrait Temp a Accu
							71 => JZ, 72 => X"00", 73 => X"40", -- saut a l'adresse 64
							74 => JMP, 75 => X"00", 76 => X"00", -- saut a l'adresse 0
							others => NOP);

end cpu_archi_pack;	


library ieee;
use ieee.std_logic_1164.all;
use work.delay_cpu_pack.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.cpu_archi_pack.all;

-- Description des fonctions de cycles lecture et écriture
package busCyclesPack is
	CONSTANT imp_octet : std_logic_vector (7 downto 0) := (others =>'Z');
     
	procedure CycleRead(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; VARIABLE Adr_in : IN std_logic_vector (15 downto 0); 
			    SIGNAL AD : INOUT std_logic_vector (7 downto 0); VARIABLE Data_Ram : OUT std_logic_vector (7 downto 0); 
			    SIGNAL A: out std_logic_vector (7 downto 0); SIGNAL WR,ALE, RD, IO_M : OUT std_logic);

    
	procedure CycleWrite(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; VARIABLE Adr_in : IN std_logic_vector (15 downto 0); 
			    VARIABLE Data_Ram : IN std_logic_vector (7 downto 0); SIGNAL AD : INOUT std_logic_vector (7 downto 0); 
			    SIGNAL A: out std_logic_vector (7 downto 0); SIGNAL WR,ALE, RD, IO_M : OUT std_logic);
	
	procedure readOperand(signal clk, READY : in std_logic;
                      variable IM : in std_logic;
                      signal CP : inout long_octet;
                      signal AD : inout std_logic_vector(7 downto 0);
                      variable data : out octet;          
                      signal A : out octet;
                      signal WR, ALE, RD, IO_M : out std_logic);

	procedure readAddress(signal clk, READY : in std_logic;
                      variable IM : in std_logic;
                      signal CP : inout long_octet;
                      signal AD : inout std_logic_vector(7 downto 0);
                      variable addr : out long_octet;    
                      signal A : out octet;
                      signal WR, ALE, RD, IO_M : out std_logic);

end package busCyclesPack;

package body busCyclesPack is
	procedure CycleRead(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; VARIABLE Adr_in : IN std_logic_vector (15 downto 0); 
			    SIGNAL AD : INOUT std_logic_vector (7 downto 0); VARIABLE Data_Ram : OUT std_logic_vector (7 downto 0); 
			    SIGNAL A: out std_logic_vector (7 downto 0); SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is

		alias adr_haut : std_logic_vector (7 downto 0) is Adr_in(15 downto 8);
		alias adr_bas : std_logic_vector (7 downto 0) is Adr_in (7 downto 0);
	begin
		WR <= '0';
		IO_M <= IM;
		A <= adr_haut;
		AD <= adr_bas, imp_octet after tAL + tLA;
		ALE <= '0', '1' after tAL;
		RD <= '0';
-- front montant de T1
		wait on clk until clk='1';

-- front montant de T2
		wait on clk until clk='1';

-- generation de temps d'attente
		while READY = '1' loop
			wait on clk until clk = '1';
		end loop;

-- front descendant de T2
		wait on clk until clk ='0';
		ALE <= '0' after tCC_RD;
		RD <= '1' after tCC_RD + tCL;

-- -- front montant de T3
		wait on clk until clk='1';
		Data_Ram := AD;
		RD <= '0' after tCC_RD;
		
-- front descendant de T3
		wait on clk until clk='0';
-- Mise en haute impedance des sorties et entrees/sorties
		RD <= 'Z'; 
		WR <= 'Z';
		IO_M <= 'Z';
		ALE <= 'Z';
		A <= imp_octet;
	end CycleRead;


	procedure CycleWrite(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; VARIABLE Adr_in : IN std_logic_vector (15 downto 0); 
			    VARIABLE Data_Ram : IN std_logic_vector (7 downto 0); SIGNAL AD : INOUT std_logic_vector (7 downto 0); 
			    SIGNAL A: out std_logic_vector (7 downto 0); SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is

		alias adr_haut : std_logic_vector (7 downto 0) is Adr_in(15 downto 8);
		alias adr_bas : std_logic_vector (7 downto 0) is Adr_in (7 downto 0);
	begin
		RD <= '0';
		IO_M <= IM;
		A <= adr_haut;
		AD <= adr_bas, Data_Ram after tAL + tLA;
		ALE <= '0', '1' after tAL;
		WR <= '0';
-- front montant de T1
		wait on clk until clk='1';

-- front montant de T2
		wait on clk until clk='1';

-- generation de temps d'attente
		while READY = '1' loop
			wait on clk until clk = '1';
		end loop;

-- front descendant de T2
		wait on clk until clk ='0';
--		WR <= '1' after tCC_RD;
		ALE <= '0' after tCC_RD;
		WR <= '1' after tCC_RD + tCL;
-- -- front montant de T3
		wait on clk until clk='1';
		WR <= '0' after tCC_RD;
		
-- front descendant de T3
		wait on clk until clk='0';
-- Mise en haute impedance des sorties et entrees/sorties
		RD <= 'Z'; 
		WR <= 'Z';
		IO_M <= 'Z';
		ALE <= 'Z';
		A <= imp_octet;
		AD <= imp_octet;
	end CycleWrite;

	procedure readOperand(signal clk, READY : in std_logic;
                      variable IM : in std_logic;
                      signal CP : inout long_octet;
                      signal AD : inout std_logic_vector(7 downto 0);
                      variable data : out octet;
                      signal A : out octet;
                      signal WR, ALE, RD, IO_M : out std_logic) is
	
	variable adrIn : long_octet;
	begin
		adrIn := CP;
		CycleRead(clk, READY, IM, adrIn, AD, data, A, WR, ALE, RD, IO_M);
		CP <= std_logic_vector(unsigned(CP) + 1);
		wait on clk until clk = '1';
	end readOperand;


	procedure readAddress(signal clk, READY : in std_logic;
                      variable IM : in std_logic;
                      signal CP : inout long_octet;
                      signal AD : inout std_logic_vector(7 downto 0);
                      variable addr : out long_octet;
                      signal A : out octet;
                      signal WR, ALE, RD, IO_M : out std_logic) is

	variable lsb, msb : octet;
	begin
		readOperand(clk, READY, IM, CP, AD, lsb, A, WR, ALE, RD, IO_M);
		readOperand(clk, READY, IM, CP, AD, msb, A, WR, ALE, RD, IO_M);
		addr := msb & lsb;
	end readAddress;
end package body;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.delay_cpu_pack.all;
use work.cpu_archi_pack.all;
use work.busCyclesPack.all;

-- Package regroupant les instructions réalisant des transferts avec la mémoire
package instructionsMemoryPack is 
	procedure Exec_MOVM_B_M(signal clk, READY : in std_logic;
							variable IM : in std_logic;
							signal CP : inout long_octet;
							signal AD : inout std_logic_vector(7 downto 0);
							signal B : in octet;
							signal A : out octet;
							signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_MOVM_C_M(signal clk, READY : in std_logic;
							variable IM : in std_logic;
							signal CP : inout long_octet;
							signal AD : inout std_logic_vector(7 downto 0);
							signal C : in octet;
							signal A : out octet;
							signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_MOVM_M_B(signal clk, READY : in std_logic;
							variable IM : in std_logic;
							signal CP : inout long_octet;
							signal AD : inout std_logic_vector(7 downto 0);
							signal B : out octet;
							signal A : out octet;
							signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_MOVM_M_C(signal clk, READY : in std_logic;
							variable IM : in std_logic;
							signal CP : inout long_octet;
							signal AD : inout std_logic_vector(7 downto 0);
							signal C : out octet;
							signal A : out octet;
							signal WR, ALE, RD, IO_M : out std_logic);
end instructionsMemoryPack;

package body instructionsMemoryPack is
		procedure Exec_MOVM_B_M(signal clk, READY : in std_logic;
							variable IM : in std_logic;
							signal CP : inout long_octet;
							signal AD : inout std_logic_vector(7 downto 0);
							signal B : in octet;
							signal A : out octet;
							signal WR, ALE, RD, IO_M : out std_logic) is
	
	variable addr_dest : long_octet;
	variable val : octet;
	begin
		val := B;
		-- reading the address
		readAddress(clk, READY, IM, CP, AD, addr_dest, A, WR, ALE, RD, IO_M);
		-- Writing data to memory
		CycleWrite(clk, READY, IM, addr_dest, val, AD, A, WR, ALE, RD, IO_M);

	end Exec_MOVM_B_M;


	procedure Exec_MOVM_C_M(signal clk, READY : in std_logic;
							variable IM : in std_logic;
							signal CP : inout long_octet;
							signal AD : inout std_logic_vector(7 downto 0);
							signal C : in octet;
							signal A : out octet;
							signal WR, ALE, RD, IO_M : out std_logic) is
	
	variable addr_dest : long_octet;
	variable val : octet;
	begin
		val := C;
		-- reading the address
		readAddress(clk, READY, IM, CP, AD, addr_dest, A, WR, ALE, RD, IO_M);
		-- Writing data to memory
		CycleWrite(clk, READY, IM, addr_dest, val, AD, A, WR, ALE, RD, IO_M);

	end Exec_MOVM_C_M;


	procedure Exec_MOVM_M_B(signal clk, READY : in std_logic;
							variable IM : in std_logic;
							signal CP : inout long_octet;
							signal AD : inout std_logic_vector(7 downto 0);
							signal B : out octet;
							signal A : out octet;
							signal WR, ALE, RD, IO_M : out std_logic) is
	variable addr_src : long_octet;
	variable val : octet;
	begin
		readAddress(clk, READY, IM, CP, AD, addr_src, A, WR, ALE, RD, IO_M);
		CycleRead(clk, READY, IM, addr_src, AD, val, A, WR, ALE, RD, IO_M);
		B <= val;
	end Exec_MOVM_M_B;


	procedure Exec_MOVM_M_C(signal clk, READY : in std_logic;
							variable IM : in std_logic;
							signal CP : inout long_octet;
							signal AD : inout std_logic_vector(7 downto 0);
							signal C : out octet;
							signal A : out octet;
							signal WR, ALE, RD, IO_M : out std_logic) is
	variable addr_src : long_octet;
	variable val : octet;
	begin
		readAddress(clk, READY, IM, CP, AD, addr_src, A, WR, ALE, RD, IO_M);
		CycleRead(clk, READY, IM, addr_src, AD, val, A, WR, ALE, RD, IO_M);
		C <= val;
	end Exec_MOVM_M_C;

end package body;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.delay_cpu_pack.all;
use work.cpu_archi_pack.all;
use work.busCyclesPack.all;

-- Package regroupant les instructions réalisant des initialisations 
-- ou transferts internes de données
package instructionsDataTransferPack is

	procedure Exec_INIT_B(
		signal clk, READY : in std_logic;
		variable IM : in std_logic;
		signal CP : inout long_octet;
		signal AD : inout std_logic_vector(7 downto 0);
		signal B : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_MOV_B_C(signal clk: in std_logic;
		signal B, C : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_MOV_C_B(signal clk: in std_logic;
		signal B, C : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);
	
	procedure Exec_LDAX_B(
		signal clk : in std_logic;
		signal B, Accu : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_LDIX_B(
		signal clk : in std_logic;
		signal B, Temp : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);
	
	procedure Exec_STAX_B(
		signal clk : in std_logic;
		signal Accu, B : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);

	
	procedure Exec_LDAIX_BC(
		signal clk : in std_logic;
		signal B, C, Accu, Temp : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);
	
end instructionsDataTransferPack;

package body instructionsDataTransferPack is
	procedure Exec_Init_B(
		signal clk, READY : in std_logic;
		variable IM : in std_logic;
		signal CP : inout long_octet;
		signal AD : inout std_logic_vector(7 downto 0);
		signal B : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic) is

		variable data : octet;
	begin
		-- Read the immediate data following the instruction
		readOperand(clk, READY, IM, CP, AD, data, A, WR, ALE, RD, IO_M);

		-- Load data into register B
		B <= data;
		--wait on clk until clk = '1';

		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_Init_B;

	procedure Exec_LDAX_B(
		signal clk : in std_logic;
		signal B, Accu : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic)is
	begin
		wait on clk until clk = '1';

		-- Load B into Accumulator
		Accu <= B;
		wait on clk until clk = '1';

		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_LDAX_B;

	procedure Exec_LDIX_B(
		signal clk : in std_logic;
		signal B, Temp : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic)is
	begin
		wait on clk until clk = '1';

		-- Load B into Temporary register
		Temp <= B;
		wait on clk until clk = '1';

		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_LDIX_B;

	procedure Exec_STAX_B(
		signal clk : in std_logic;
		signal Accu, B : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic)is
	begin
		wait on clk until clk = '1';

		-- Load Accu into B
		B <= Accu;
		wait on clk until clk = '1';

		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_STAX_B;

	procedure Exec_MOV_B_C(signal clk: in std_logic;
						signal B, C : inout octet;
						signal A : out octet;
						signal WR, ALE, RD, IO_M : out std_logic)is

	begin
		wait on clk until clk='1';
		C <= B;
		wait on clk until clk='1';
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_MOV_B_C;


	procedure Exec_MOV_C_B(signal clk: in std_logic;
						signal B, C : inout octet;
						signal A : out octet;
						signal WR, ALE, RD, IO_M : out std_logic)is

	begin
		wait on clk until clk='1';
		B <= C;
		wait on clk until clk='1';
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_MOV_C_B;


	procedure Exec_LDAIX_BC(
		signal clk : in std_logic;
		signal B, C, Accu, Temp : inout octet;
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic)is
	begin
		wait on clk until clk = '1';

		-- Load B into Accu
		Accu <= B;

		-- Load C into Temp
		Temp <= C;
		wait on clk until clk = '1';

		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_LDAIX_BC;

end instructionsDataTransferPack;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.delay_cpu_pack.all;
use work.cpu_archi_pack.all;
use work.busCyclesPack.all;

-- Package regroupant les instructions réalisant des initialisations 
-- ou transferts internes de données
package instructionsALUPack is
	procedure Exec_INC_BC(signal clk: in std_logic;
		signal B, C : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_DEC_BC(signal clk: in std_logic;
		signal B, C : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_ADX_A_I(signal clk: in std_logic;
		signal Temp, Accu, C : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_ADDA_I(signal clk: in std_logic;
		signal Temp, Accu : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic);


	procedure Exec_SBX_A_I(signal clk: in std_logic;
		signal Temp, Accu, C : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_SUBA_I(signal clk: in std_logic;
		signal Temp, Accu : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_AND(signal clk: in std_logic;
						signal Accu, Temp : in octet;
						signal C : inout octet;
						signal A : out octet;
						signal Z : out std_logic;
						signal WR, ALE, RD, IO_M : out std_logic);
	
	procedure Exec_OR(signal clk: in std_logic;
						signal Accu, Temp : in octet;
						signal C : inout octet;
						signal A : out octet;
						signal Z : out std_logic;
						signal WR, ALE, RD, IO_M : out std_logic);
	
	procedure Exec_XOR(signal clk: in std_logic;
						signal Accu, Temp : in octet;
						signal C : inout octet;
						signal A : out octet;
						signal Z : out std_logic;
						signal WR, ALE, RD, IO_M : out std_logic);
end instructionsALUPack;

package body instructionsALUPack is
	
	procedure Exec_INC_BC(signal clk: in std_logic;
		signal B, C : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic)is

		variable BC : std_logic_vector(15 DOWNTO 0);
	begin
		wait on clk until clk='1';
		BC (7 DOWNTO 0) := C;
		BC (15 DOWNTO 8) := B;
		BC := std_logic_vector(unsigned (BC)+1);
		C <= BC (7 DOWNTO 0);
		B <= BC (15 DOWNTO 8);
		wait on clk until clk='1';
		if BC = x"0000" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_INC_BC;

	procedure Exec_DEC_BC(signal clk: in std_logic;
		signal B, C : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic)is

		variable BC : std_logic_vector(15 DOWNTO 0);
	begin
		wait on clk until clk='1';
		BC (7 DOWNTO 0) := C;
		BC (15 DOWNTO 8) := B;
		BC := std_logic_vector(unsigned (BC)-1);
		C <= BC (7 DOWNTO 0);
		B <= BC (15 DOWNTO 8);
		wait on clk until clk='1';
		if BC = x"0000" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_DEC_BC;

	procedure Exec_ADX_A_I(signal clk: in std_logic;
		signal Temp, Accu, C : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic)is

	begin
		wait on clk until clk='1';
		C <= std_logic_vector(unsigned(Temp) + unsigned(Accu));
		wait on clk until clk='1';
		if C = x"00" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_ADX_A_I;

	procedure Exec_ADDA_I(signal clk: in std_logic;
		signal Temp, Accu : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic)is

	begin
		wait on clk until clk='1';
		Accu <= std_logic_vector(unsigned(Accu) + unsigned(Temp));
		wait on clk until clk='1';
		if Accu = x"00" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_ADDA_I;
	
	procedure Exec_SUBA_I(signal clk: in std_logic;
		signal Temp, Accu : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic)is

	begin
		wait on clk until clk='1';
		Accu <= std_logic_vector(unsigned(Accu) - unsigned(Temp));
		wait on clk until clk='1';
		if Accu = x"00" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_SUBA_I;
	
	procedure Exec_SBX_A_I(signal clk: in std_logic;
		signal Temp, Accu, C : inout octet;
		signal A : out octet;
		signal Z : out std_logic;
		signal WR, ALE, RD, IO_M : out std_logic)is

	begin
		wait on clk until clk='1';
		C <= std_logic_vector(unsigned(Accu) - unsigned(Temp));
		wait on clk until clk='1';
		if C = x"00" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_SBX_A_I;

	procedure Exec_AND(signal clk: in std_logic;
						signal Accu, Temp : in octet;
						signal C : inout octet;
						signal A : out octet;
						signal Z : out std_logic;
						signal WR, ALE, RD, IO_M : out std_logic) is
	begin
		wait on clk until clk='1';
		C <= Accu and Temp;
		wait on clk until clk='1';
		if C = x"00" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_AND;


	procedure Exec_OR(signal clk: in std_logic;
						signal Accu, Temp : in octet;
						signal C : inout octet;
						signal A : out octet;
						signal Z : out std_logic;
						signal WR, ALE, RD, IO_M : out std_logic) is
	
	begin
		wait on clk until clk='1';
		C <= Accu or Temp;
		wait on clk until clk='1';
		if C = x"00" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_OR;

	procedure Exec_XOR(signal clk: in std_logic;
						signal Accu, Temp : in octet;
						signal C : inout octet;
						signal A : out octet;
						signal Z : out std_logic;
						signal WR, ALE, RD, IO_M : out std_logic) is
	
	begin
		wait on clk until clk='1';
		C <= Accu xor Temp;
		wait on clk until clk='1';
		if C = x"00" then
			Z <= '1';
		else
			Z <= '0';
		end if;
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_XOR;

end package body;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.delay_cpu_pack.all;
use work.cpu_archi_pack.all;
use work.busCyclesPack.all;


package instructionsJumpPack is 
	procedure Exec_JMP(
		signal clk, READY : in std_logic;
		variable IM : in std_logic;
		signal CP : inout long_octet;
		signal AD : inout std_logic_vector(7 downto 0);
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_JZ(
		signal clk, READY : in std_logic;
		variable IM : in std_logic;
		signal CP : inout long_octet;
		signal Z : in std_logic;
		signal AD : inout std_logic_vector(7 downto 0);
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);

	procedure Exec_NOP(
		signal clk : in std_logic; signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic);
end instructionsJumpPack;

package body instructionsJumpPack is
	procedure Exec_JMP(
		signal clk, READY : in std_logic;
		variable IM : in std_logic;
		signal CP : inout long_octet;
		signal AD : inout std_logic_vector(7 downto 0);
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic)is

		variable addr : long_octet;
	begin
		-- Read jump address (LSB then MSB)
		readAddress(clk, READY, IM, CP, AD, addr, A, WR, ALE, RD, IO_M);

		-- Update Program Counter
		CP <= addr;
		--wait on clk until clk = '1';

		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_JMP;

	procedure Exec_JZ(
		signal clk, READY : in std_logic;
		variable IM : in std_logic;
		signal CP : inout long_octet;
		signal Z : in std_logic;
		signal AD : inout std_logic_vector(7 downto 0);
		signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic)is
	
		variable addr : long_octet;
	begin
		-- Read jump address (LSB then MSB)
		readAddress(clk, READY, IM, CP, AD, addr, A, WR, ALE, RD, IO_M);

		if (Z = '1') then
			-- Update Program Counter
			CP <= addr;
			--wait on clk until clk = '1';
		end if;

		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_JZ;

	procedure Exec_NOP(
		signal clk : in std_logic; signal A : out octet;
		signal WR, ALE, RD, IO_M : out std_logic) is 
	begin
		wait on clk until clk = '1';
		wait on clk until clk = '1';
		-- High Z out --> unused data bus
		A <= imp_octet;
		WR <= 'Z';
		ALE <= 'Z';
		RD <= 'Z';
		IO_M <= 'Z';
	end Exec_NOP;
end package body;

-- Description des étapes de base du cycle Von Neumann
library ieee;
use ieee.std_logic_1164.all;
use work.delay_cpu_pack.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.cpu_archi_pack.all;
use work.busCyclesPack.all;
use work.instructionsDataTransferPack.all;
use work.instructionsALUPack.all;
use work.instructionsMemoryPack.all;
use work.instructionsJumpPack.all;

package CPUpack is
	procedure Fetch(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
			SIGNAL ADR_CP : INOUT long_octet; SIGNAL AD : INOUT std_logic_vector (7 downto 0);
			SIGNAL INSTR: out octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic);

	procedure Decode(SIGNAL clk: IN std_logic);

	procedure Execute(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
		SIGNAL ADR_CP : INOUT long_octet;  SIGNAL Accu, Temp, B, C : INOUT octet;
		SIGNAL AD : INOUT std_logic_vector (7 downto 0); SIGNAL Z : inout std_logic;
		SIGNAL INSTR: in octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic);

	
end CPUpack;

package body CPUpack is
	-- procedure de Fetch
	procedure Fetch(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
		SIGNAL ADR_CP : INOUT long_octet; SIGNAL AD : INOUT std_logic_vector (7 downto 0);
		SIGNAL INSTR: out octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is 

		variable Adr_in : long_octet;
		variable Data_ram : octet;
	begin
		Adr_in := ADR_CP;
		CycleRead(clk, READY , IM, Adr_in, AD, Data_Ram, A, WR, ALE, RD, IO_M);
		INSTR <= Data_ram;
		ADR_CP <= std_logic_vector(Unsigned(ADR_CP) + 1);
	end Fetch;

-- procedure de Decode
	procedure Decode(SIGNAL clk : IN std_logic) is 
	begin 
		wait on clk until clk='1';
		wait on clk until clk='1';
	end Decode;
	
	-- procedure de Execute
	procedure Execute(SIGNAL clk, READY : IN std_logic; VARIABLE IM : IN std_logic; 
		SIGNAL ADR_CP : INOUT long_octet;  SIGNAL Accu, Temp, B, C : INOUT octet;
		SIGNAL AD : INOUT std_logic_vector (7 downto 0); SIGNAL Z : inout std_logic;
		SIGNAL INSTR: in octet; SIGNAL A: out octet; SIGNAL WR,ALE, RD, IO_M : OUT std_logic) is
	begin
		case INSTR is
			when MOV_B_C    => Exec_MOV_B_C(clk, B, C, A, WR, ALE, RD, IO_M);
			when MOV_C_B    => Exec_MOV_C_B(clk, B, C, A, WR, ALE, RD, IO_M);
			when MOVM_B_M   => Exec_MOVM_B_M(clk, READY, IM, ADR_CP, AD, B, A, WR, ALE, RD, IO_M);
			when MOVM_C_M   => Exec_MOVM_C_M(clk, READY, IM, ADR_CP, AD, C, A, WR, ALE, RD, IO_M);
			when MOVM_M_B   => Exec_MOVM_M_B(clk, READY, IM, ADR_CP, AD, B, A, WR, ALE, RD, IO_M);
			when MOVM_M_C   => Exec_MOVM_M_C(clk, READY, IM, ADR_CP, AD, C, A, WR, ALE, RD, IO_M);
			when INIT_B     => Exec_Init_B(clk, READY, IM, ADR_CP, AD, B, A, WR, ALE, RD, IO_M);
			when LDAX_B     => Exec_LDAX_B(clk, B, Accu, A, WR, ALE, RD, IO_M);
			when LDIX_B     => Exec_LDIX_B(clk, B, Temp, A, WR, ALE, RD, IO_M);
			when STAX_B     => Exec_STAX_B(clk, Accu, B, A, WR, ALE, RD, IO_M);
			when LDAIX_BC   => Exec_LDAIX_BC(clk, B, C, Accu, Temp, A, WR, ALE, RD, IO_M);
			when JMP        => Exec_JMP(clk, READY, IM, ADR_CP, AD, A, WR, ALE, RD, IO_M);
			when JZ         => Exec_JZ(clk, READY, IM, ADR_CP, Z, AD, A, WR, ALE, RD, IO_M);
			when NOP        => Exec_NOP(clk, A, WR, ALE, RD, IO_M);
			when INC_BC     => Exec_INC_BC(clk, B, C, A, Z, WR, ALE, RD, IO_M);
			when DEC_BC     => Exec_DEC_BC(clk, B, C, A, Z,  WR, ALE, RD, IO_M);
			when ADX_A_I    => Exec_ADX_A_I(clk, Temp, Accu, C, A, Z, WR, ALE, RD, IO_M);
			when ADDA_I     => Exec_ADDA_I(clk, Temp, Accu, A, Z, WR, ALE, RD, IO_M);
			when SBX_A_I    => Exec_SBX_A_I(clk, Temp, Accu, C, A, Z, WR, ALE, RD, IO_M);
			when SUBA_I     => Exec_SUBA_I(clk, Temp, Accu, A, Z, WR, ALE, RD, IO_M);
			when AND_A_I    => Exec_AND(clk, Accu, Temp, C, A, Z, WR, ALE, RD, IO_M);
			when OR_A_I     => Exec_OR(clk, Accu, Temp, C, A, Z, WR, ALE, RD, IO_M);
			when XOR_A_I    => Exec_XOR(clk, Accu, Temp, C, A, Z, WR, ALE, RD, IO_M);
			when others     => NULL;
		end case;
	end Execute;

end CPUpack;

library ieee;
use ieee.std_logic_1164.all;
use work.CPUpack.all;
use work.delay_cpu_pack.all;
use ieee.numeric_std.all;
use work.mypack.all;
use work.cpu_archi_pack.all;

entity CPU_archi is
	port (clk, READY : IN std_logic; AD : INOUT std_logic_vector (7 downto 0); A: out std_logic_vector (7 downto 0); WR,ALE, RD, IO_M : OUT std_logic);
end CPU_archi;

architecture read_write_arch of CPU_archi is
		--signal DataR : octet:= X"FF";
-- declaration des registres d'adresse
		signal CP : long_octet := X"0000";
-- declaration des registres de données
		signal B, C, Temp, Accu, RI  : octet := X"00";
		TYPE CPU_state_type IS (Fetch, Decode, Execute);
		signal CPU_state : CPU_state_type;
-- FLAG Zero  
		signal Z : std_logic := '0';  

begin
	
	process 
	
		variable AdrIn : std_logic_vector(15 downto 0):= "0000000000000000"; 
		-- variable DataRam: std_logic_vector(7 downto 0):= X"FF"; 
		variable IO: std_logic := '0'; 
		
	begin
 
-- on realise un FETCH
	
	
		ALE <= '0';
		RD <= '0';
		
		AdrIn := adr_rom; IO := '0';
		CPU_state <= Fetch;
		Fetch(clk, READY , IO, CP, AD, RI, A, WR, ALE, RD, IO_M);

-- Doit être complete par operations Decode et Execute
 		CPU_state <= Decode;

		Decode(clk);

		CPU_state <= Execute;		
		
		Execute(clk, READY , IO, CP, Accu, Temp, B, C, AD, Z, RI, A, WR, ALE, RD, IO_M);
		
	end process;
end read_write_arch;


