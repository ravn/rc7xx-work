; rc750-6.0.asm — genereret af tasks/rc759-bootprom/tools/disassemble_rom.py
; kilde: RC750_ROM_v6.0-ROE114-ROE115.rom
; kilde-URL: https://rc700.dk/software/RC750_ROM_v6.0_ROE114-ROE115/files/RC750_ROM_v6.0-ROE114-ROE115.rom
; crc32=32d220c0  size=32768  EPROM: ROE114 + ROE115
; reset-stub fil-offset: 32640   pointer-seeds: 381
; nåede 15832/17941 instruktionsoffset (88.2%) i 124 nåede blokke
;
; DOMME er STATISTISKE, ikke beviser. [DATA] kan alligevel indeholde kode
; (indirekte JMP/CALL[tab] følges ikke statisk); [UKLAR] kræver håndtjek.
; Nåelsemærke foran en instruktion: R = nået fra reset-vektoren (bevis),
; P = kun pointer-gæt (svagt), ;? = ikke nået (kan være data ELLER kode).
; Målte klassetal og tærskler: kommentaren over run_stats() i denne fil.
; ASM86/RASM86-konvention: tasks/rc75x-ccpm/ASSEMBLER_COMPATIBILITY.md

; --- [KODE] 0000h-001Fh  (fysisk F8000h-F801Fh, 32 B)  intet nået  MOV=0% CTRL=7% DB=0% 1B=7% sjelden=0% FF=6% top=9% dist=69% ascii=31% memMOV=0% avgL=2.3 R=0% n=14 [statistik over 0000h-001Fh] ---
0000h  2d 6c 18 14 47 05 28 02 40 01 17 03 41 10 ff 18 ? |-l..G.(.@...A...|
0010h  14 4c 05 68 02 30 01 13 03 c1 10 ff 01 00 00 20 ? |.L.h.0......... |

; --- [DATA] 0020h-038Fh  (fysisk F8020h-F838Fh, 880 B)  nået R=0 P=360  MOV=0% CTRL=0% DB=16% 1B=28% sjelden=0% FF=12% top=29% dist=44% ascii=25% memMOV=0% avgL=1.9 R=0% n=25 [statistik over 0010h-003Fh] ---
0020h  0f 00 61 01 04 40 00 50 00 54 20 0f 00 58 20 0f |..a..@.P.T ..X .|
0030h  00 00 20 0f 00 00 00 00 00 02 00 ff ff ff ff ff |.. .............|
0040h  ff 26 20 0f 00 00 50 0f 00 02 08 05 38 33 06 33 |.& ...P.....83.3|
0050h  06 01 00 0d 00 0d 00 06 00 0d 07 0d 0c 0d 00 0d |................|
0060h  0d 00 00 79 01 04 00 16 00 5d 01 00 00 00 00 01 |...y.....]......|
0070h  47 03 47 00 fe fd ff 00 30 0f 00 00 40 0f 00 2a |G.G.....0...@..*|
0080h  00 00 00 00 00 22 14 7f 14 22 00 00 00 00 00 00 |....."..."......|
0090h  2b 00 00 00 00 00 08 08 3e 08 08 00 00 00 00 00 |+.......>.......|
00A0h  00 2c 00 00 00 00 00 00 00 00 00 00 08 04 08 10 |.,..............|
00B0h  00 00 2d 00 00 00 00 00 00 00 3e 00 00 00 00 00 |..-.......>.....|
00C0h  00 00 00 2e 00 00 00 00 00 00 00 00 00 00 00 08 |................|
00D0h  08 00 00 00 2f 00 00 00 01 01 02 04 08 10 20 40 |..../......... @|
00E0h  40 00 00 00 00 30 00 00 1c 22 41 41 49 49 41 41 |@....0..."AAIIAA|
00F0h  22 1c 00 00 00 00 31 00 00 08 18 28 08 08 08 08 |".....1....(....|
0100h  08 08 08 00 00 00 00 32 00 00 1e 21 41 01 02 04 |.......2...!A...|
0110h  08 10 20 7f 00 00 00 00 33 00 00 3f 01 02 04 0c |.. .....3..?....|
0120h  02 01 01 42 3c 00 00 00 00 34 00 00 06 0a 12 22 |...B<....4....."|
0130h  42 42 7f 02 02 02 00 00 00 00 35 00 00 7f 40 40 |BB........5...@@|
0140h  7c 02 01 01 01 02 7c 00 00 00 00 36 00 00 10 20 ||.....|....6... |
0150h  40 40 5c 62 41 41 22 1c 00 00 00 00 37 00 00 7f |@@\bAA".....7...|
0160h  01 02 04 08 10 10 10 10 10 00 00 00 00 38 00 00 |.............8..|
0170h  1c 22 22 22 1c 22 41 41 22 1c 00 00 00 00 39 00 |."""."AA".....9.|
0180h  00 1c 22 41 41 23 1d 01 01 02 04 00 00 00 00 3a |.."AA#.........:|
0190h  00 00 00 00 00 08 08 00 00 00 08 08 00 00 00 00 |................|
01A0h  3c 00 00 00 00 00 03 0c 30 40 30 0c 03 00 00 00 |<.......0@0.....|
01B0h  00 3d 00 00 00 00 00 00 00 3e 00 3e 00 00 00 00 |.=.......>.>....|
01C0h  00 00 3e 00 00 00 00 00 60 18 06 01 06 18 60 00 |..>.....`.....`.|
01D0h  00 00 00 3f 00 00 00 1c 22 02 04 08 08 00 00 08 |...?....".......|
01E0h  00 00 00 00 41 00 00 00 1c 22 41 41 7f 41 41 41 |....A...."AA.AAA|
01F0h  41 00 00 00 00 42 00 00 00 7e 41 41 41 7e 41 41 |A....B...~AAA~AA|
0200h  41 7e 00 00 00 00 43 00 00 00 1e 21 40 40 40 40 |A~....C....!@@@@|
0210h  40 21 1e 00 00 00 00 44 00 00 00 7c 42 41 41 41 |@!.....D...|BAAA|
0220h  41 41 42 7c 00 00 00 00 45 00 00 00 7f 40 40 40 |AAB|....E....@@@|
0230h  7c 40 40 40 7f 00 00 00 00 46 00 00 00 7f 40 40 ||@@@.....F....@@|
0240h  40 7c 40 40 40 40 00 00 00 00 47 00 00 00 1e 21 |@|@@@@....G....!|
0250h  40 40 4f 41 41 23 1d 00 00 00 00 48 00 00 00 41 |@@OAA#.....H...A|
0260h  41 41 41 7f 41 41 41 41 00 00 00 00 49 00 00 00 |AAA.AAAA....I...|
0270h  3e 08 08 08 08 08 08 08 3e 00 00 00 00 4a 00 00 |>.......>....J..|
0280h  00 3e 04 04 04 04 04 04 24 18 00 00 00 00 4b 00 |.>......$.....K.|
0290h  00 00 41 42 44 48 50 68 44 42 41 00 00 00 00 4c |..ABDHPhDBA....L|
02A0h  00 00 00 40 40 40 40 40 40 40 40 7f 00 00 00 00 |...@@@@@@@@.....|
02B0h  4d 00 00 00 41 41 63 55 49 49 41 41 41 00 00 00 |M...AAcUIIAAA...|
02C0h  00 4e 00 00 00 41 41 61 51 49 45 43 41 41 00 00 |.N...AAaQIECAA..|
02D0h  00 00 4f 00 00 00 1c 22 41 41 41 41 41 22 1c 00 |..O...."AAAAA"..|
02E0h  00 00 00 50 00 00 00 7e 41 41 41 7e 40 40 40 40 |...P...~AAA~@@@@|
02F0h  00 00 00 00 51 00 00 00 1c 22 41 41 41 41 4d 22 |....Q...."AAAAM"|
0300h  1d 00 00 00 00 52 00 00 00 7e 41 41 41 7e 48 44 |.....R...~AAA~HD|
0310h  42 41 00 00 00 00 53 00 00 00 3e 41 40 40 3e 01 |BA....S...>A@@>.|
0320h  01 41 3e 00 00 00 00 54 00 00 00 7f 08 08 08 08 |.A>....T........|
0330h  08 08 08 08 00 00 00 00 55 00 00 00 41 41 41 41 |........U...AAAA|
0340h  41 41 41 41 3e 00 00 00 00 56 00 00 00 41 41 41 |AAAA>....V...AAA|
0350h  41 22 22 14 14 08 00 00 00 00 57 00 00 00 41 41 |A"".......W...AA|
0360h  41 41 49 49 49 55 22 00 00 00 00 58 00 00 00 41 |AAIIIU"....X...A|
0370h  41 22 14 08 14 22 41 41 00 00 00 00 59 00 00 00 |A"..."AA....Y...|
0380h  41 41 22 14 08 08 08 08 08 00 00 00 00 5a 00 00 |AA"..........Z..|

; --- [KODE] 0390h-03BFh  (fysisk F8390h-F83BFh, 48 B)  nået R=0 P=15  MOV=0% CTRL=8% DB=16% 1B=24% sjelden=0% FF=4% top=35% dist=42% ascii=12% memMOV=0% avgL=2.0 R=0% n=25 [statistik over 0380h-03AFh] ---
0391h  7f 01                F839h:0001h    P JG 0394
0393h  02 04                F839h:0003h    P ADD AL, BYTE [SI]
0395h  08 10                F839h:0005h    P OR BYTE [BX+SI], DL
0397h  20 40 7f             F839h:0007h    P AND BYTE [BX+SI+7F], AL
039Ah  00 00                F839h:000Ah    P ADD BYTE [BX+SI], AL
039Ch  00 00                F839h:000Ch    P ADD BYTE [BX+SI], AL
039Eh  80 00 00             F839h:000Eh    P ADD BYTE [BX+SI], 00
03A1h  00 df                F83Ah:0001h    P ADD BH, BL
03A3h  ff e0                F83Ah:0003h    P JMP AX
03A5h  cf df d8 d8 df cf 00 00 ff 00 81 00 00 00 7f 7f ? |................|
03B5h  01 03 0c 18 18 18 18 00 00 ff 00                ? |...........|

; --- [DATA] 03C0h-057Fh  (fysisk F83C0h-F857Fh, 448 B)  intet nået  MOV=0% CTRL=0% DB=18% 1B=23% sjelden=0% FF=4% top=35% dist=27% ascii=21% memMOV=0% avgL=2.0 R=0% n=22 [statistik over 03B0h-03DFh] ---
03C0h  82 00 00 00 7f 7f 60 7e 7f 03 03 7f 3e 00 00 ff |......`~....>...|
03D0h  00 83 00 00 00 3e 7f 63 63 63 63 63 7f 3e 00 00 |.....>.ccccc.>..|
03E0h  ff 00 90 00 00 00 00 00 18 20 7f 20 18 00 00 00 |......... . ....|
03F0h  00 00 00 91 00 00 00 00 00 0c 02 7f 02 0c 00 00 |................|
0400h  00 00 00 00 92 00 00 00 00 08 2a 49 49 08 08 00 |..........*II...|
0410h  00 00 00 00 00 93 00 00 00 00 08 08 49 49 2a 08 |............II*.|
0420h  00 00 00 00 00 00 00 39 20 1c 0d 60 0d 0e 58 33 |.......9 ..`..X3|
0430h  2c 0b 30 02 31 03 32 04 33 05 34 06 35 07 36 08 |,.0.1.2.3.4.5.6.|
0440h  37 09 38 0a 39 61 30 5d 31 5e 32 5f 33 58 34 59 |7.8.9a0]1^2_3X4Y|
0450h  35 5a 36 53 37 54 38 55 39 1e 41 30 42 2e 43 20 |5Z6S7T8U9.A0B.C |
0460h  44 12 45 21 46 22 47 23 48 24 4a 17 49 25 4b 26 |D.E!F"G#H$J.I%K&|
0470h  4c 32 4d 31 4e 18 4f 19 50 10 51 13 52 1f 53 14 |L2M1N.O.P.Q.R.S.|
0480h  54 16 55 2f 56 11 57 2d 58 15 59 2c 59 00 15 20 |T.U/V.W-X.Y,Y.. |
0490h  50 72 6f 6d 20 63 68 65 63 6b 73 75 6d 20 65 72 |Prom checksum er|
04A0h  72 6f 72 20 03 11 52 41 4d 20 6d 65 6d 6f 72 79 |ror ..RAM memory|
04B0h  20 65 72 72 6f 72 20 06 3a 4d 65 6d 6f 72 79 20 | error .:Memory |
04C0h  74 65 73 74 20 3a 11 69 6c 6c 65 67 61 6c 20 69 |test :.illegal i|
04D0h  6e 74 65 72 72 75 70 74 04 18 3e 3e 20 69 6e 73 |nterrupt..>> ins|
04E0h  74 72 75 63 74 69 6f 6e 20 65 78 63 65 70 74 69 |truction excepti|
04F0h  6f 6e ff 10 63 72 74 20 73 74 61 74 75 73 20 65 |on..crt status e|
0500h  72 72 6f 72 03 3c 0c 61 f9 3c 0c 61 f9 48 0c 61 |rror.<.a.<.a.H.a|
0510h  f9 3c 0c 61 f9 3c 0c 61 f9 3c 0c 61 f9 3c 0c 61 |.<.a.<.a.<.a.<.a|
0520h  f9 3c 0c 61 f9 5e 0c 61 f9 42 0c 61 f9 5e 0c 61 |.<.a.^.a.B.a.^.a|
0530h  f9 5e 0c 61 f9 5e 0c 61 f9 5e 0c 61 f9 5e 0c 61 |.^.a.^.a.^.a.^.a|
0540h  f9 5e 0c 61 f9 42 0c 61 f9 42 0c 61 f9 5e 0c 61 |.^.a.B.a.B.a.^.a|
0550h  f9 5e 0c 61 f9 5e 0c 61 f9 bb 04 61 f9 5e 0c 61 |.^.a.^.a...a.^.a|
0560h  f9 5e 0c 61 f9 e7 0b 61 f9 5e 0c 61 f9 5e 0c 61 |.^.a...a.^.a.^.a|
0570h  f9 5e 0c 61 f9 78 0b 61 f9 86 0b 61 f9 4b 05 61 |.^.a.x.a...a.K.a|

; --- [UKLAR] 0580h-05AFh  (fysisk F8580h-F85AFh, 48 B)  intet nået  MOV=7% CTRL=0% DB=3% 1B=60% sjelden=0% FF=0% top=21% dist=48% ascii=46% memMOV=50% avgL=1.6 R=0% n=30 [statistik over 0570h-059Fh] ---
0580h  f9 94 0b 61 f9 b7 0b 61 f9 cd 0b 61 f9 db 0b 61 ? |...a...a...a...a|
0590h  f9 a0 0b 61 f9 3e 3e 20 53 6e 6f 6f 70 65 72 0d ? |...a.>> Snooper.|
05A0h  0a 3e 3e 20 45 6e 64 20 6f 66 20 73 6e 6f 6f 70 ? |.>> End of snoop|

; --- [DATA] 05B0h-08AFh  (fysisk F85B0h-F88AFh, 768 B)  nået R=0 P=330  MOV=0% CTRL=0% DB=4% 1B=30% sjelden=0% FF=0% top=17% dist=40% ascii=85% memMOV=0% avgL=2.1 R=0% n=23 [statistik over 05A0h-05CFh] ---
05B0h  65 72 0d 0a 0d 0a 3c 4f 3e 20 3a 20 6f 75 74 70 |er....<O> : outp|
05C0h  75 74 20 74 6f 20 70 6f 72 74 0d 0a 3c 49 3e 20 |ut to port..<I> |
05D0h  3a 20 69 6e 70 75 74 20 66 72 6f 6d 20 70 6f 72 |: input from por|
05E0h  74 0d 0a 3c 4e 3e 20 3a 20 73 75 62 73 74 69 74 |t..<N> : substit|
05F0h  75 74 65 20 77 6f 72 64 0d 0a 3c 4d 3e 20 3a 20 |ute word..<M> : |
0600h  64 69 73 70 6c 61 79 20 6d 65 6d 6f 72 79 0d 0a |display memory..|
0610h  3c 2c 3e 20 3a 20 63 6f 6e 74 69 6e 75 65 20 73 |<,> : continue s|
0620h  65 6c 65 63 74 65 64 0d 0a 3c 58 3e 20 3a 20 65 |elected..<X> : e|
0630h  78 69 74 20 66 72 6f 6d 20 73 6e 6f 6f 70 65 72 |xit from snooper|
0640h  0d 0a ff 70 6f 72 74 20 3a 20 64 61 74 61 20 3a |...port : data :|
0650h  73 65 67 6d 2e 3a 52 43 37 35 30 20 2a 2a 2a 20 |segm.:RC750 *** |
0660h  80 20 54 45 53 54 2c 20 56 2e 36 2e 30 20 2a 2a |. TEST, V.6.0 **|
0670h  2a 0d 2a 2a 2a 20 80 2c 20 50 43 2c 20 53 65 6c |*.*** ., PC, Sel|
0680h  66 74 65 73 74 2c 20 56 2e 36 2e 30 20 2a 2a 2a |ftest, V.6.0 ***|
0690h  0d 0a 20 65 72 72 6f 72 20 0d 0a 45 4e 44 0d 0a |.. error ..END..|
06A0h  2c 20 61 64 64 72 2e 3a 20 2c 20 65 78 70 2e 3a |, addr.: , exp.:|
06B0h  20 2c 20 72 65 63 2e 3a 20 2c 20 6c 65 76 2e 3a | , rec.: , lev.:|
06C0h  20 2c 20 72 65 67 2e 3a 2c 20 73 65 67 6d 2e 3a | , reg.:, segm.:|
06D0h  2c 20 73 74 61 74 20 3a 20 20 64 72 69 76 65 3a |, stat :  drive:|
06E0h  20 3f 20 3c 59 2f 4e 3e 2c 20 3e 20 50 61 72 61 | ? <Y/N>, > Para|
06F0h  6d 65 74 65 72 73 20 3c 0d 0a 68 61 6c 74 20 6f |meters <..halt o|
0700h  6e 20 65 72 72 6f 72 20 20 20 20 20 20 20 20 6c |n error        l|
0710h  6f 6f 70 20 69 6e 20 74 65 73 74 20 20 20 20 20 |oop in test     |
0720h  20 20 20 20 62 6f 6f 74 20 61 66 74 65 72 20 74 |    boot after t|
0730h  65 73 74 20 20 20 20 20 20 73 75 70 70 72 65 73 |est      suppres|
0740h  73 20 73 74 61 74 75 73 20 63 68 65 63 6b 73 75 |s status checksu|
0750h  70 70 72 65 73 73 20 64 61 74 61 20 63 68 65 63 |ppress data chec|
0760h  6b 20 20 12 74 65 73 74 20 6e 6f 2e 3a 20 74 6f |k  .test no.: to|
0770h  6f 20 62 69 67 21 ff 2d 2d 48 41 4c 54 45 44 2d |o big!.--HALTED-|
0780h  2d 0d 0a 2a 2a 2a 2a 20 70 61 73 73 20 3a 0d 0a |-..**** pass :..|
0790h  2d 2d 2d 2d 20 4d 45 4e 55 20 2d 2d 2d 2d 0d 0a |---- MENU ----..|
07A0h  3c 30 3e 3a 20 70 72 6f 63 65 65 64 20 74 65 73 |<0>: proceed tes|
07B0h  74 0d 0a 3c 31 3e 3a 20 6c 69 73 74 20 6f 66 20 |t..<1>: list of |
07C0h  74 65 73 74 73 0d 0a 3c 32 3e 3a 20 65 6e 74 65 |tests..<2>: ente|
07D0h  72 20 73 6e 6f 6f 70 65 72 0d 0a 3c 33 3e 3a 20 |r snooper..<3>: |
07E0h  63 68 61 6e 67 65 20 70 61 72 61 6d 65 74 65 72 |change parameter|
07F0h  73 0d 0a 3c 34 3e 3a 20 73 68 6f 77 20 68 61 72 |s..<4>: show har|
0800h  64 77 61 72 65 20 63 6f 6e 66 69 67 75 72 61 74 |dware configurat|
0810h  69 6f 6e 0d 0a 0d 0a 53 45 4c 45 43 54 20 46 52 |ion....SELECT FR|
0820h  4f 4d 20 4d 45 4e 55 20 3a ff 52 41 4d 20 73 69 |OM MENU :.RAM si|
0830h  7a 65 2c 20 4e 45 54 2c 20 44 69 73 6b 65 74 74 |ze, NET, Diskett|
0840h  65 73 2c 20 53 43 53 49 20 63 6f 6e 74 72 6f 6c |es, SCSI control|
0850h  6c 65 72 0d 0a 20 4b 42 20 20 59 45 53 20 20 20 |ler.. KB  YES   |
0860h  20 20 4b 42 20 20 4e 4f 20 20 20 20 20 a0 06 00 |  KB  NO     ...|
0870h  00 02 a8 06 02 00 03 b0 06 04 00 ff b8 06 00 00 |................|
0880h  ff c0 06 00 00 02 c8 06 06 00 01 d0 06 04 00 ff |................|
0890h  2b 06 dc 16 e4 19 7b 1a 42 1a 36 17 99 18 58 19 |+.....{.B.6...X.|
08A0h  12 19 bc 19 9d 1b 95 1e a1 20 39 22 2e 23 5e 09 |......... 9".#^.|

; --- [UKLAR] 08B0h-092Fh  (fysisk F88B0h-F892Fh, 128 B)  nået R=0 P=66  MOV=11% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=17% dist=58% ascii=15% memMOV=50% avgL=2.7 R=0% n=18 [statistik over 08A0h-08CFh] ---
08B1h  00 83 0a 0a          F88Bh:0001h    P ? ADD BYTE [BP+DI+0A0A], AL
08B5h  00 c7                F88Bh:0005h    P ? ADD BH, AL
08B7h  0a 15                F88Bh:0007h    P ? OR DL, BYTE [DI]
08B9h  00 9e 0a 15          F88Bh:0009h    P ? ADD BYTE [BP+150A], BL
08BDh  00 7f 09             F88Bh:000Dh    P ? ADD BYTE [BX+09], BH
08C0h  14 00                F88Ch:0000h    P ? ADC AL, 00
08C2h  a3 09 12             F88Ch:0002h    P ? MOV [1209], AX
08C5h  00 f0                F88Ch:0005h    P ? ADD AL, DH
08C7h  09 18                F88Ch:0007h    P ? OR WORD [BX+SI], BX
08C9h  00 db                F88Ch:0009h    P ? ADD BL, BL
08CBh  09 15                F88Ch:000Bh    P ? OR WORD [DI], DX
08CDh  00 58 0a             F88Ch:000Dh    P ? ADD BYTE [BX+SI+0A], BL
08D0h  0a 00                F88Dh:0000h    P ? OR AL, BYTE [BX+SI]
08D2h  03 0b                F88Dh:0002h    P ? ADD CX, WORD [BP+DI]
08D4h  0b 00                F88Dh:0004h    P ? OR AX, WORD [BX+SI]
08D6h  ec                   F88Dh:0006h    P ? IN AL, DX
08D7h  0b 0a                F88Dh:0007h    P ? OR CX, WORD [BP+SI]
08D9h  00 bc 0c 0e          F88Dh:0009h    P ? ADD BYTE [SI+0E0C], BH
08DDh  00 e6                F88Dh:000Dh    P ? ADD DH, AH
08DFh  0c 0f                F88Dh:000Fh    P ? OR AL, 0F
08E1h  00 54 0d             F88Eh:0001h    P ? ADD BYTE [SI+0D], DL
08E4h  11 00                F88Eh:0004h    P ? ADC WORD [BX+SI], AX
08E6h  07                   F88Eh:0006h    P ? POP ES
08E7h  63                   F88Eh:0007h    P ? DB 63
08E8h  07                   F88Eh:0008h    P ? POP ES
08E9h  01 8e 04 02          F88Eh:0009h    P ? ADD WORD [BP+0204], CX
08EDh  a5                   F88Eh:000Dh    P ? MOVSW
08EEh  04 03                F88Eh:000Eh    P ? ADD AL, 03
08F0h  b5 09                F88Fh:0000h    P ? MOV CH, 09
08F2h  04 c1                F88Fh:0002h    P ? ADD AL, C1
08F4h  09 05                F88Fh:0004h    P ? OR WORD [DI], AX
08F6h  c6 04 06             F88Fh:0006h    P ? MOV BYTE [SI], 06
08F9h  08 0a                F88Fh:0009h    P ? OR BYTE [BP+SI], CL
08FBh  08 d9                F88Fh:000Bh    P ? OR CL, BL
08FDh  04 09                F88Fh:000Dh    P ? ADD AL, 09
08FFh  70 09                F88Fh:000Fh    P ? JO 090A
0901h  0a 93 09 0b          F890h:0001h    P ? OR DL, BYTE [BP+DI+0B09]
0905h  1b 0a                F890h:0005h    P ? SBB CX, WORD [BP+SI]
0907h  0c 37                F890h:0007h    P ? OR AL, 37
0909h  0a 0d                F890h:0009h    P ? OR CL, BYTE [DI]
090Bh  40                   F890h:000Bh    P ? INC AX
090Ch  0a 0e 0d 0c          F890h:000Ch    P ? OR CL, BYTE [0C0D]
0910h  0f                   F891h:0000h    P ? POP CS
0911h  20 0c                F891h:0001h    P ? AND BYTE [SI], CL
0913h  10 f3                F891h:0003h    P ? ADC BL, DH
0915h  04 11                F891h:0005h    P ? ADD AL, 11
0917h  62 0a                F891h:0007h    P ? BOUND CX, WORD [BP+SI]
0919h  12 8d 0a 13          F891h:0009h    P ? ADC CL, BYTE [DI+130A]
091Dh  b3 0a                F891h:000Dh    P ? MOV BL, 0A
091Fh  14 34                F891h:000Fh    P ? ADC AL, 34
0921h  0c 15                F892h:0001h    P ? OR AL, 15
0923h  4c                   F892h:0003h    P ? DEC SP
0924h  0c 16                F892h:0004h    P ? OR AL, 16
0926h  5e                   F892h:0006h    P ? POP SI
0927h  0c 17                F892h:0007h    P ? OR AL, 17
0929h  70 0c                F892h:0009h    P ? JO 0937
092Bh  18 dc                F892h:000Bh    P ? SBB AH, BL
092Dh  0a 19                F892h:000Dh    P ? OR BL, BYTE [BX+DI]
092Fh  ed                   F892h:000Fh    P ? IN AX, DX

; --- [DATA] 0930h-0EEFh  (fysisk F8930h-F8EEFh, 1472 B)  nået R=0 P=1001  MOV=0% CTRL=0% DB=0% 1B=18% sjelden=0% FF=0% top=21% dist=69% ascii=27% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 0920h-094Fh] ---
0930h  0a 1a f5 0c 1b 01 0d 1c 0d 0d 1d 20 0d 1e 2d 0d |........... ..-.|
0940h  1f 65 0d 20 79 0d 21 90 0d 22 9f 0d 23 ab 0d 24 |.e. y.!.."..#..$|
0950h  25 0b 25 3c 0b 26 53 0b 27 69 0b 28 7c 0b 52 41 |%.%<.&S.'i.(|.RA|
0960h  4d 20 72 65 66 72 65 73 68 20 74 65 73 74 20 3a |M refresh test :|
0970h  0d 6e 6f 74 20 72 65 66 72 65 73 68 65 64 01 69 |.not refreshed.i|
0980h  41 50 58 31 38 36 20 54 69 6d 65 72 20 74 65 73 |APX186 Timer tes|
0990h  74 20 3a 0e 63 6f 75 6e 74 69 6e 67 20 65 72 72 |t :.counting err|
09A0h  6f 72 05 69 41 50 58 31 38 36 20 44 4d 41 20 74 |or.iAPX186 DMA t|
09B0h  65 73 74 20 3a 0a 64 61 74 61 20 65 72 72 6f 72 |est :.data error|
09C0h  01 14 74 72 61 6e 73 66 65 72 20 63 6f 75 6e 74 |..transfer count|
09D0h  20 65 72 72 6f 72 05 09 19 61 f9 38 32 35 39 20 | error...a.8259 |
09E0h  69 6e 74 65 72 72 75 70 74 20 74 65 73 74 20 3a |interrupt test :|
09F0h  69 41 50 58 31 38 36 20 69 6e 74 65 72 72 75 70 |iAPX186 interrup|
0A00h  74 20 74 65 73 74 20 3a 11 69 6e 74 65 72 72 75 |t test :.interru|
0A10h  70 74 20 74 69 6d 65 6f 75 74 ff 1a 69 6c 6c 65 |pt timeout..ille|
0A20h  67 61 6c 20 69 6e 74 65 72 72 75 70 74 20 73 65 |gal interrupt se|
0A30h  72 76 69 63 65 64 04 07 74 69 6d 65 6f 75 74 ff |rviced..timeout.|
0A40h  16 69 6c 6c 65 67 61 6c 20 6c 65 76 65 6c 20 73 |.illegal level s|
0A50h  65 72 76 69 63 65 64 04 4b 65 79 62 6f 61 72 64 |erviced.Keyboard|
0A60h  20 3a 0b 54 65 73 74 20 72 65 73 75 6c 74 03 6e | :.Test result.n|
0A70h  6f 20 72 65 73 75 6c 74 20 72 65 63 65 69 76 65 |o result receive|
0A80h  64 2c 20 50 50 49 20 38 32 35 35 20 3a 0f 70 6f |d, PPI 8255 :.po|
0A90h  72 74 2c 20 62 69 74 20 65 72 72 6f 72 02 4e 6f |rt, bit error.No|
0AA0h  6e 20 76 6f 6c 61 74 69 6c 65 20 6d 65 6d 6f 72 |n volatile memor|
0AB0h  79 20 3a 12 49 6e 63 6f 72 72 65 63 74 20 63 68 |y :.Incorrect ch|
0AC0h  65 63 6b 73 75 6d 03 43 65 6e 74 72 6f 6e 69 63 |ecksum.Centronic|
0AD0h  20 49 6e 74 65 72 66 61 63 65 20 3a 0f 63 6f 6e | Interface :.con|
0AE0h  74 72 6f 6c 20 73 69 67 6e 61 6c 73 02 0c 64 61 |trol signals..da|
0AF0h  74 61 20 73 69 67 6e 61 6c 73 02 00 00 01 20 05 |ta signals.... .|
0B00h  60 00 00 4c 41 4e 20 38 32 35 38 36 20 3a 4e 6f |`..LAN 82586 :No|
0B10h  20 4e 65 74 77 6f 72 6b 20 43 6f 6e 74 72 6f 6c | Network Control|
0B20h  6c 65 72 0d 0a 15 53 65 6c 66 20 44 69 61 67 6e |ler...Self Diagn|
0B30h  6f 73 74 69 63 20 65 72 72 6f 72 07 15 54 72 61 |ostic error..Tra|
0B40h  6e 73 6d 69 74 20 53 74 61 74 75 73 20 65 72 72 |nsmit Status err|
0B50h  6f 72 07 14 4c 6f 6f 70 20 42 61 63 6b 20 44 61 |or..Loop Back Da|
0B60h  74 61 20 65 72 72 6f 72 02 11 4d 69 73 73 69 6e |ta error..Missin|
0B70h  67 20 69 6e 74 65 72 72 75 70 74 ff 14 52 65 63 |g interrupt..Rec|
0B80h  65 69 76 65 20 53 74 61 74 75 73 20 65 72 72 6f |eive Status erro|
0B90h  72 07 00 00 00 00 1a 64 4c 64 00 00 00 00 00 00 |r......dLd......|
0BA0h  00 00 00 00 02 e0 00 00 0c 08 00 66 00 60 00 f2 |...........f.`..|
0BB0h  01 00 10 00 00 00 04 e0 00 00 38 64 ff ff ff ff |..........8d....|
0BC0h  ff ff 00 00 10 80 38 64 00 04 00 00 00 00 00 c0 |......8d........|
0BD0h  00 00 62 64 00 00 00 00 00 00 00 00 00 00 00 00 |..bd............|
0BE0h  00 00 00 00 62 64 00 24 00 00 10 80 53 49 4f 20 |....bd.$....SIO |
0BF0h  38 32 37 34 20 3a 55 73 65 20 74 65 73 74 63 61 |8274 :Use testca|
0C00h  62 6c 65 20 4b 42 4c 20 35 38 30 0d 0a 11 38 32 |ble KBL 580...82|
0C10h  37 34 20 70 61 72 69 74 79 20 65 72 72 6f 72 04 |74 parity error.|
0C20h  12 38 32 37 34 20 6f 76 65 72 72 75 6e 20 65 72 |.8274 overrun er|
0C30h  72 6f 72 04 16 45 72 72 6f 72 20 69 6e 20 72 65 |ror..Error in re|
0C40h  63 65 69 76 65 64 20 64 61 74 61 01 10 58 32 31 |ceived data..X21|
0C50h  20 73 74 61 74 75 73 20 65 72 72 6f 72 05 10 56 | status error..V|
0C60h  32 34 20 73 74 61 74 75 73 20 65 72 72 6f 72 05 |24 status error.|
0C70h  07 74 69 6d 65 6f 75 74 04 68 00 e8 08 ea 28 00 |.timeout.h....(.|
0C80h  04 0c 78 0b 61 f9 28 1e 61 f9 4b 05 61 f9 d1 1d |..x.a.(.a.K.a...|
0C90h  61 f9 61 1e 61 f9 01 1e 61 f9 2f 1e 61 f9 d8 1d |a.a.a...a./.a...|
0CA0h  61 f9 18 14 4c 05 ea 02 40 01 17 03 c1 10 ff 18 |a...L...@.......|
0CB0h  14 4c 05 ea 02 30 01 13 03 c1 10 ff 44 69 73 70 |.L...0......Disp|
0CC0h  6c 61 79 20 74 65 73 74 20 3a 74 79 70 65 20 3c |lay test :type <|
0CD0h  31 3e 20 3a 20 74 6f 20 66 72 65 65 7a 65 20 70 |1> : to freeze p|
0CE0h  69 63 74 75 72 65 46 6c 65 78 69 62 6c 65 20 64 |ictureFlexible d|
0CF0h  69 73 6b 20 3a 0a 44 61 74 61 20 6c 6f 73 74 20 |isk :.Data lost |
0D00h  07 0a 43 52 43 20 65 72 72 6f 72 20 07 11 52 65 |..CRC error ..Re|
0D10h  63 6f 72 64 20 6e 6f 74 20 66 6f 75 6e 64 20 07 |cord not found .|
0D20h  0b 53 65 65 6b 20 65 72 72 6f 72 20 07 0a 4e 4f |.Seek error ..NO|
0D30h  54 20 52 45 41 44 59 20 07 00 01 00 46 07 01 22 |T READY ....F.."|
0D40h  03 00 4b 06 01 4c 05 00 14 02 01 23 04 00 00 02 |..K..L.....#....|
0D50h  01 4c 01 01 57 69 6e 63 68 65 73 74 65 72 20 64 |.L..Winchester d|
0D60h  69 73 6b 20 3a 12 64 72 69 76 65 20 73 74 61 74 |isk :.drive stat|
0D70h  75 73 20 65 72 72 6f 72 07 15 43 6f 6e 74 72 6f |us error..Contro|
0D80h  6c 6c 65 72 2f 64 61 74 61 20 65 72 72 6f 72 07 |ller/data error.|
0D90h  0d 43 6f 6d 6d 61 6e 64 20 65 72 72 6f 72 07 0a |.Command error..|
0DA0h  4d 49 53 43 20 65 72 72 6f 72 07 14 49 6e 63 6f |MISC error..Inco|
0DB0h  72 72 65 63 74 20 53 43 53 49 20 73 74 61 74 65 |rrect SCSI state|
0DC0h  ff 10 27 c4 09 4c 1d 88 13 80 20 42 4f 4f 54 4c |..'..L.... BOOTL|
0DD0h  4f 41 44 45 52 20 20 76 65 72 73 69 6f 6e 20 36 |OADER  version 6|
0DE0h  2e 30 20 20 20 20 20 20 20 20 20 20 20 20 0d 0a |.0            ..|
0DF0h  4e 4f 4e 20 45 58 49 53 54 49 4e 47 20 4d 45 44 |NON EXISTING MED|
0E00h  49 55 4d 49 4e 53 45 52 54 20 44 49 53 4b 45 54 |IUMINSERT DISKET|
0E10h  54 45 44 49 53 4b 45 54 54 45 20 4e 4f 54 20 46 |TEDISKETTE NOT F|
0E20h  4f 52 4d 41 54 54 45 44 44 49 53 4b 20 4e 4f 54 |ORMATTEDDISK NOT|
0E30h  20 46 4f 52 4d 41 54 54 45 44 50 52 45 53 53 20 | FORMATTEDPRESS |
0E40h  52 45 53 45 54 4c 4f 41 44 45 52 20 45 52 52 4f |RESETLOADER ERRO|
0E50h  52 43 4f 4e 4e 45 43 54 49 4e 47 20 54 4f 20 53 |RCONNECTING TO S|
0E60h  45 52 56 45 52 20 4e 4f 44 45 20 20 20 20 20 20 |ERVER NODE      |
0E70h  2d 20 20 52 45 54 52 49 45 53 20 3a 20 30 30 30 |-  RETRIES : 000|
0E80h  30 30 4c 4f 41 44 49 4e 47 20 46 52 4f 4d 20 53 |00LOADING FROM S|
0E90h  45 52 56 45 52 20 4e 4f 44 45 20 20 20 20 20 20 |ERVER NODE      |
0EA0h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
0EB0h  20 20 20 43 4f 4d 4d 55 4e 49 43 41 54 49 4f 4e |   COMMUNICATION|
0EC0h  20 45 52 52 4f 52 4e 4f 54 20 45 4e 4f 55 47 48 | ERRORNOT ENOUGH|
0ED0h  20 4d 45 4d 4f 52 59 20 20 4c 4f 41 44 4d 45 44 | MEMORY  LOADMED|
0EE0h  49 55 4d 3a 20 53 45 4c 45 43 54 20 4c 4f 41 44 |IUM: SELECT LOAD|

; --- [UKLAR] 0EF0h-0F1Fh  (fysisk F8EF0h-F8F1Fh, 48 B)  nået R=0 P=37  MOV=3% CTRL=0% DB=0% 1B=76% sjelden=0% FF=0% top=17% dist=50% ascii=71% memMOV=100% avgL=1.4 R=0% n=34 [statistik over 0EE0h-0F0Fh] ---
0EF0h  4d                   F8EFh:0000h    P ? DEC BP
0EF1h  45                   F8EFh:0001h    P ? INC BP
0EF2h  44                   F8EFh:0002h    P ? INC SP
0EF3h  49                   F8EFh:0003h    P ? DEC CX
0EF4h  55                   F8EFh:0004h    P ? PUSH BP
0EF5h  4d                   F8EFh:0005h    P ? DEC BP
0EF6h  3a 20                F8EFh:0006h    P ? CMP AH, BYTE [BX+SI]
0EF8h  0d 0a 0a             F8EFh:0008h    P ? OR AX, 0A0A
0EFBh  0f                   F8EFh:000Bh    P ? POP CS
0EFCh  25 0f 40             F8EFh:000Ch    P ? AND AX, 400F
0EFFh  0f                   F8EFh:000Fh    P ? POP CS
0F00h  5b                   F8F0h:0000h    P ? POP BX
0F01h  0f                   F8F0h:0001h    P ? POP CS
0F02h  76 0f                F8F0h:0002h    P ? JBE 0F13
0F04h  ac                   F8F0h:0004h    P ? LODSB
0F05h  0f                   F8F0h:0005h    P ? POP CS
0F06h  91                   F8F0h:0006h    P ? XCHG AX, CX
0F07h  0f                   F8F0h:0007h    P ? POP CS
0F08h  c7 0f 41 3a          F8F0h:0008h    P ? MOV WORD [BX], 3A41
0F0Ch  20 44 52             F8F0h:000Ch    P ? AND BYTE [SI+52], AL
0F0Fh  49                   F8F0h:000Fh    P ? DEC CX
0F10h  56                   F8F1h:0000h    P ? PUSH SI
0F11h  45                   F8F1h:0001h    P ? INC BP
0F12h  20 41 20             F8F1h:0002h    P ? AND BYTE [BX+DI+20], AL
0F15h  20 20                F8F1h:0005h    P ? AND BYTE [BX+SI], AH
0F17h  20 20                F8F1h:0007h    P ? AND BYTE [BX+SI], AH
0F19h  20 20                F8F1h:0009h    P ? AND BYTE [BX+SI], AH
0F1Bh  20 20                F8F1h:000Bh    P ? AND BYTE [BX+SI], AH
0F1Dh  20 20                F8F1h:000Dh    P ? AND BYTE [BX+SI], AH
0F1Fh  20 20                F8F1h:000Fh    P ? AND BYTE [BX+SI], AH

; --- [DATA] 0F20h-0FFFh  (fysisk F8F20h-F8FFFh, 224 B)  nået R=0 P=143  MOV=0% CTRL=0% DB=0% 1B=27% sjelden=0% FF=0% top=69% dist=23% ascii=92% memMOV=0% avgL=1.9 R=0% n=26 [statistik over 0F10h-0F3Fh] ---
0F20h  20 20 20 0d 0a 42 3a 20 44 52 49 56 45 20 42 20 |   ..B: DRIVE B |
0F30h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 0d 0a |              ..|
0F40h  43 3a 20 44 52 49 56 45 20 43 20 20 20 20 20 20 |C: DRIVE C      |
0F50h  20 20 20 20 20 20 20 20 20 0d 0a 44 3a 20 44 52 |         ..D: DR|
0F60h  49 56 45 20 44 20 20 20 20 20 20 20 20 20 20 20 |IVE D           |
0F70h  20 20 20 20 0d 0a 45 3a 20 44 52 49 56 45 20 45 |    ..E: DRIVE E|
0F80h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 0d |               .|
0F90h  0a 4e 3a 20 44 4f 57 4e 4c 49 4e 45 20 4c 4f 41 |.N: DOWNLINE LOA|
0FA0h  44 20 20 20 20 20 20 20 20 20 0d 0a 50 3a 20 53 |D         ..P: S|
0FB0h  49 4f 20 43 48 41 4e 4e 45 4c 20 41 20 20 20 20 |IO CHANNEL A    |
0FC0h  20 20 20 20 20 0d 0a 4b 3a 20 43 4f 4e 46 49 47 |     ..K: CONFIG|
0FD0h  55 52 41 54 49 4f 4e 20 4f 46 20 4e 45 54 20 50 |URATION OF NET P|
0FE0h  41 52 41 4d 45 54 45 52 53 0d 0a 53 45 4c 45 43 |ARAMETERS..SELEC|
0FF0h  54 3a 20 03 00 00 00 00 00 01 00 9a 01 00 00 00 |T: .............|

; --- [KODE] 1000h-100Fh  (fysisk F9000h-F900Fh, 16 B)  nået R=0 P=8  MOV=0% CTRL=4% DB=0% 1B=24% sjelden=0% FF=4% top=56% dist=31% ascii=27% memMOV=0% avgL=1.9 R=0% n=25 [statistik over 0FF0h-101Fh] ---
1000h  00 00                F900h:0000h    P ADD BYTE [BX+SI], AL
1002h  00 00                F900h:0002h    P ADD BYTE [BX+SI], AL
1004h  00 00                F900h:0004h    P ADD BYTE [BX+SI], AL
1006h  00 02                F900h:0006h    P ADD BYTE [BP+SI], AL
1008h  00 ff                F900h:0008h    P ADD BH, BH
100Ah  ff 00                F900h:000Ah    P INC WORD [BX+SI]
100Ch  00 00                F900h:000Ch    P ADD BYTE [BX+SI], AL
100Eh  00 00                F900h:000Eh    P ADD BYTE [BX+SI], AL

; --- [DATA] 1010h-161Fh  (fysisk F9010h-F961Fh, 1552 B)  nået R=6 P=999  MOV=0% CTRL=0% DB=0% 1B=22% sjelden=0% FF=4% top=69% dist=21% ascii=23% memMOV=0% avgL=1.8 R=0% n=27 [statistik over 1000h-102Fh] ---
1010h  00 00 00 00 1e 00 43 43 50 4d 20 20 20 20 53 59 |......CCPM    SY|
1020h  53 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 |S...............|
1030h  00 00 00 00 00 00 00 00 00 65 72 72 6f 72 3a 20 |.........error: |
1040h  34 32 20 20 20 20 6c 6f 67 6f 6e 20 65 72 72 6f |42    logon erro|
1050h  72 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |r               |
1060h  20 20 20 20 20 20 0d 0a 65 72 72 6f 72 3a 20 34 |      ..error: 4|
1070h  32 20 20 20 20 4e 44 4f 53 20 65 72 72 6f 72 20 |2    NDOS error |
1080h  28 6d 75 6c 74 69 73 65 63 74 6f 72 29 20 20 20 |(multisector)   |
1090h  20 20 20 20 20 0d 0a 65 72 72 6f 72 3a 20 34 32 |     ..error: 42|
10A0h  20 20 20 20 6f 70 65 6e 66 69 6c 65 20 65 72 72 |    openfile err|
10B0h  6f 72 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |or              |
10C0h  20 20 20 20 0d 0a 65 72 72 6f 72 3a 20 34 32 20 |    ..error: 42 |
10D0h  20 20 20 72 65 61 64 66 69 6c 65 20 65 72 72 6f |   readfile erro|
10E0h  72 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |r               |
10F0h  20 20 20 0d 0a 65 72 72 6f 72 3a 20 34 32 20 20 |   ..error: 42  |
1100h  20 20 63 6c 6f 73 65 66 69 6c 65 20 65 72 72 6f |  closefile erro|
1110h  72 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |r               |
1120h  20 20 0d 0a 65 72 72 6f 72 3a 20 34 31 20 20 20 |  ..error: 41   |
1130h  20 74 72 61 6e 73 6d 69 73 73 69 6f 6e 20 65 72 | transmission er|
1140h  72 6f 72 20 20 20 20 20 20 20 20 20 20 20 20 20 |ror             |
1150h  20 0d 0a 65 72 72 6f 72 3a 20 34 33 20 20 20 20 | ..error: 43    |
1160h  6e 6f 64 65 20 20 63 6f 6e 66 6c 69 63 74 20 65 |node  conflict e|
1170h  72 72 6f 72 20 20 20 20 20 20 20 20 20 20 20 20 |rror            |
1180h  0d 0a 65 72 72 6f 72 3a 20 34 34 20 20 20 20 6e |..error: 44    n|
1190h  6f 20 63 6f 6e 6e 65 63 74 69 6f 6e 20 74 6f 20 |o connection to |
11A0h  73 65 72 76 65 72 20 20 20 20 20 20 20 20 20 0d |server         .|
11B0h  0a 65 72 72 6f 72 3a 20 34 35 20 20 20 20 6e 6f |.error: 45    no|
11C0h  20 4e 44 4f 53 2d 61 6e 73 77 65 72 20 66 72 6f | NDOS-answer fro|
11D0h  6d 20 73 65 72 76 65 72 20 20 20 20 20 20 0d 0a |m server      ..|
11E0h  65 72 72 6f 72 3a 20 34 32 20 20 20 20 4e 44 4f |error: 42    NDO|
11F0h  53 20 65 72 72 6f 72 20 28 62 75 66 73 69 7a 65 |S error (bufsize|
1200h  29 20 20 20 20 20 20 20 20 20 20 20 20 0d 0a 65 |)            ..e|
1210h  72 72 6f 72 3a 20 34 36 20 20 20 20 45 74 68 65 |rror: 46    Ethe|
1220h  72 6e 65 74 20 63 6f 6e 74 72 6f 6c 6c 65 72 20 |rnet controller |
1230h  69 6e 69 74 69 61 6c 69 7a 61 74 69 6f 6e 20 65 |initialization e|
1240h  72 72 6f 72 0d 0a 65 72 72 6f 72 3a 20 34 37 20 |rror..error: 47 |
1250h  20 20 20 4f 70 65 72 61 74 69 6e 67 20 53 79 73 |   Operating Sys|
1260h  74 65 6d 20 74 6f 6f 20 62 69 67 20 20 20 20 20 |tem too big     |
1270h  20 20 20 0d 0a 20 20 4c 4f 41 44 4d 45 44 49 55 |   ..  LOADMEDIU|
1280h  4d 3a 20 44 52 49 56 45 20 42 41 44 20 46 49 4c |M: DRIVE BAD FIL|
1290h  45 20 48 45 41 44 45 52 20 49 4e 20 46 49 4c 45 |E HEADER IN FILE|
12A0h  3a 20 43 43 50 4d 2e 53 59 53 0d 0a 46 4c 4f 50 |: CCPM.SYS..FLOP|
12B0h  50 59 20 43 4f 4e 54 52 4f 4c 4c 45 52 20 45 52 |PY CONTROLLER ER|
12C0h  52 4f 52 0d 0a 4e 4f 54 20 45 4e 4f 55 47 48 20 |ROR..NOT ENOUGH |
12D0h  4d 45 4d 4f 52 59 0d 0a 4e 4f 20 46 49 4c 45 20 |MEMORY..NO FILE |
12E0h  3d 20 43 43 50 4d 2e 53 59 53 0d 0a 4f 45 4d 20 |= CCPM.SYS..OEM |
12F0h  45 52 52 4f 52 2c 20 42 41 44 20 44 49 53 4b 20 |ERROR, BAD DISK |
1300h  46 4f 52 4d 41 54 0d 0a 43 43 50 4d 20 20 20 20 |FORMAT..CCPM    |
1310h  53 59 53 52 63 20 44 6f 73 20 58 ff 00 00 00 00 |SYSRc Dos X.....|
1320h  00 00 66 00 47 aa 17 61 60 47 aa 17 61 10 a1 0a |..f.G..a`G..a...|
1330h  00 00 00 00 41 02 00 00 00 00 00 02 02 50 41 53 |....A........PAS|
1340h  53 57 4f 52 44 02 43 43 50 4d 20 20 20 20 00 00 |SWORD.CCPM    ..|
1350h  00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 |................|
1360h  00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 |................|
1370h  00 00 00 00 00 00 00 00 00 00 00 1d ff 3c 31 3e |.............<1>|
1380h  20 4c 6f 63 61 6c 20 6e 6f 64 65 20 69 64 2e 20 | Local node id. |
1390h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
13A0h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
13B0h  20 20 20 0d 0a 00 31 1e ff 3c 32 3e 20 53 65 72 |   ...1..<2> Ser|
13C0h  76 65 72 20 6e 6f 64 65 20 69 64 2e 20 20 20 20 |ver node id.    |
13D0h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
13E0h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 0d |               .|
13F0h  0a 00 32 19 ff 3c 33 3e 20 4c 6f 61 64 20 6d 65 |..2..<3> Load me|
1400h  64 69 75 6d 20 20 3c 73 65 65 20 62 65 6c 6f 77 |dium  <see below|
1410h  3e 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |>               |
1420h  20 20 20 20 20 20 20 20 20 20 20 0d 0a 06 33 0b |           ...3.|
1430h  ff 3c 34 3e 20 44 6f 77 6e 6c 69 6e 65 2d 6c 6f |.<4> Downline-lo|
1440h  61 64 20 66 69 6c 65 6e 61 6d 65 20 3c 74 79 70 |ad filename <typ|
1450h  65 20 69 73 3a 20 2e 53 59 53 3e 20 20 20 20 20 |e is: .SYS>     |
1460h  20 20 20 20 20 20 20 0d 0a 02 34 01 ff 3c 35 3e |       ...4..<5>|
1470h  20 4d 61 63 68 69 6e 65 20 69 64 65 6e 74 69 66 | Machine identif|
1480h  69 63 61 74 69 6f 6e 20 20 20 20 20 20 20 20 20 |ication         |
1490h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 4b 42 |              KB|
14A0h  4e 3a 20 0d 0a 03 35 05 ff 3c 36 3e 20 6d 61 63 |N: ...5..<6> mac|
14B0h  68 69 6e 65 20 53 65 72 69 61 6c 20 4e 75 6d 62 |hine Serial Numb|
14C0h  65 72 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |er              |
14D0h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 0d |               .|
14E0h  0a 04 36 4e ff 3c 37 3e 20 6e 65 77 20 6d 75 6c |..6N.<7> new mul|
14F0h  74 69 63 61 73 74 20 61 64 64 72 65 73 73 20 76 |ticast address v|
1500h  61 6c 75 65 20 20 20 20 20 20 20 20 20 20 20 20 |alue            |
1510h  20 20 20 20 20 20 20 20 20 20 20 0d 0a 01 37 0f |           ...7.|
1520h  0f 3c 45 3e 20 45 78 69 74 20 61 6e 64 20 55 70 |.<E> Exit and Up|
1530h  64 61 74 65 20 20 20 20 20 20 20 20 20 20 20 20 |date            |
1540h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
1550h  20 20 20 20 20 20 20 0d 0a 05 45 ff 43 6f 6e 66 |       ...E.Conf|
1560h  69 67 75 72 61 74 69 6f 6e 20 6f 66 20 4e 65 74 |iguration of Net|
1570h  20 50 61 72 61 6d 65 74 65 72 73 3a 0d 0a 59 0d | Parameters:..Y.|
1580h  0a 4e 0d 0a 20 43 43 50 4d 0d 0a 53 65 6c 65 63 |.N.. CCPM..Selec|
1590h  74 3a 20 20 0d 0a 54 79 70 65 20 6e 65 77 20 76 |t:  ..Type new v|
15A0h  61 6c 75 65 20 61 6e 64 20 70 72 65 73 73 20 3c |alue and press <|
15B0h  52 45 54 55 52 4e 3e 0d 0a 20 20 20 41 76 61 69 |RETURN>..   Avai|
15C0h  6c 61 62 6c 65 20 6c 6f 61 64 6d 65 64 69 61 3a |lable loadmedia:|
15D0h  20 20 20 20 20 20 20 20 20 20 20 20 20 0d 0a 20 |             .. |
15E0h  20 20 44 6f 77 6e 6c 69 6e 65 2d 6c 6f 61 64 3a |  Downline-load:|
15F0h  20 4e 20 20 20 20 20 20 20 20 20 0d 0a 20 20 20 | N         ..   |
1600h  44 69 73 6b 73 3a 20 20 20 20 20 20 20 20 20 ff |Disks:         .|
1610h  00 f8 00 00 ba 38 ff b8 3f 00 ef ba 3a ff ef ba |.....8..?...:...|

; --- [KODE] 1620h-164Fh  (fysisk F9620h-F964Fh, 48 B)  nået R=19 P=2  MOV=56% CTRL=0% DB=0% 1B=36% sjelden=0% FF=6% top=15% dist=46% ascii=12% memMOV=0% avgL=1.9 R=92% n=25 [statistik over 1610h-163Fh] ---
1622h  b8 cd 00             F962h:0002h    R MOV AX, 00CD
1625h  ef                   F962h:0005h    R OUT DX, AX
1626h  ba 76 00             F962h:0006h    R MOV DX, 0076
1629h  b0 82                F962h:0009h    R MOV AL, 82
162Bh  ee                   F962h:000Bh    R OUT DX, AL
162Ch  b0 0d                F962h:000Ch    R MOV AL, 0D
162Eh  ee                   F962h:000Eh    R OUT DX, AL
162Fh  b0 0f                F962h:000Fh    R MOV AL, 0F
1631h  ee                   F963h:0001h    R OUT DX, AL
1632h  b0 08                F963h:0002h    R MOV AL, 08
1634h  ee                   F963h:0004h    R OUT DX, AL
1635h  b0 0b                F963h:0005h    R MOV AL, 0B
1637h  ee                   F963h:0007h    R OUT DX, AL
1638h  ba 70 00             F963h:0008h    R MOV DX, 0070
163Bh  b0 1b                F963h:000Bh    R MOV AL, 1B
163Dh  ee                   F963h:000Dh    R OUT DX, AL
163Eh  b0 9f                F963h:000Eh    R MOV AL, 9F
1640h  bf 35 00             F964h:0000h    R MOV DI, 0035
1643h  eb 15                F964h:0003h    R JMPS 165A
1645h  b0 bf bf 3c 00 eb 0e b0 df bf 43                ? |...<......C|

; --- [DATA] 1650h-165Fh  (fysisk F9650h-F965Fh, 16 B)  nået R=3 P=3  MOV=48% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=17% dist=50% ascii=15% memMOV=0% avgL=2.3 R=56% n=21 [statistik over 1640h-166Fh] ---
1650h  00 eb 07 b0 ff bf 6e 00 eb 00 86 e0 e4 56 b9 1e |......n......V..|

; --- [KODE] 1660h-167Fh  (fysisk F9660h-F967Fh, 32 B)  nået R=13 P=1  MOV=38% CTRL=0% DB=0% 1B=0% sjelden=0% FF=4% top=17% dist=44% ascii=10% memMOV=0% avgL=2.3 R=75% n=21 [statistik over 1650h-167Fh] ---
1661h  e2 fe                F966h:0001h    R LOOP 1661
1663h  b0 00                F966h:0003h    R MOV AL, 00
1665h  e6 5c                F966h:0005h    R OUT 5C, AL
1667h  b9 1e 00             F966h:0007h    R MOV CX, 001E
166Ah  e2 fe                F966h:000Ah    R LOOP 166A
166Ch  86 e0                F966h:000Ch    R XCHG AL, AH
166Eh  e6 5a                F966h:000Eh    R OUT 5A, AL
1670h  b9 1e 00             F967h:0000h    R MOV CX, 001E
1673h  e2 fe                F967h:0003h    R LOOP 1673
1675h  e6 56                F967h:0005h    R OUT 56, AL
1677h  b9 1e 00             F967h:0007h    R MOV CX, 001E
167Ah  e2 fe                F967h:000Ah    R LOOP 167A
167Ch  ff e7                F967h:000Ch    R JMP DI
167Eh  ba 10                                           ? |..|

; --- [DATA] 1680h-16AFh  (fysisk F9680h-F96AFh, 48 B)  intet nået  MOV=54% CTRL=0% DB=0% 1B=29% sjelden=0% FF=4% top=17% dist=46% ascii=8% memMOV=0% avgL=2.0 R=29% n=24 [statistik over 1670h-169Fh] ---
1680h  02 b0 47 ee b0 19 ba 00 00 ee b0 20 ba 02 00 ee |..G........ ....|
1690h  b0 00 ee b0 1d ee b0 ed ee ba 50 ff b8 00 00 ef |..........P.....|
16A0h  83 c2 02 b8 a0 0f ef 83 c2 02 ef 83 c2 02 b0 30 |...............0|

; --- [UKLAR] 16B0h-16BFh  (fysisk F96B0h-F96BFh, 16 B)  intet nået  MOV=30% CTRL=0% DB=0% 1B=17% sjelden=0% FF=4% top=8% dist=54% ascii=19% memMOV=0% avgL=2.1 R=0% n=23 [statistik over 16A0h-16CFh] ---
16B0h  e6 46 b0 ff e6 40 b8 02 c0 ef b0 7f e6 40 ba 56 ? |.F...@.......@.V|

; --- [KODE] 16C0h-16EFh  (fysisk F96C0h-F96EFh, 48 B)  intet nået  MOV=36% CTRL=0% DB=0% 1B=9% sjelden=0% FF=6% top=8% dist=60% ascii=25% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 16B0h-16DFh] ---
16C0h  ff ed a9 20 00 74 fa b0 00 e6 46 e4 40 86 c4 e4 ? |... .t....F.@...|
16D0h  40 86 c4 8b d8 b8 ff 7f 2b c3 bb 08 00 3d b8 24 ? |@.......+....=.$|
16E0h  72 03 bb 06 00 b9 1a 00 83 fb 08 74 03 b9 14 00 ? |r..........t....|

; --- [DATA] 16F0h-174Fh  (fysisk F96F0h-F974Fh, 96 B)  intet nået  MOV=43% CTRL=0% DB=0% 1B=29% sjelden=0% FF=4% top=15% dist=50% ascii=10% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 16E0h-170Fh] ---
16F0h  ba 50 ff b8 00 00 ef 83 c2 02 8b c1 ef 83 c2 02 |.P..............|
1700h  48 ef 83 c2 02 b8 03 c0 ef ba 58 ff b8 00 00 ef |H.........X.....|
1710h  83 c2 02 b8 e8 03 ef 83 c2 02 ef 83 c2 02 b8 02 |................|
1720h  c0 ef b0 36 ba 46 00 ee b0 76 ee b0 b2 ee ba 40 |...6.F...v.....@|
1730h  00 b0 1a ee b0 00 ee ba 42 00 b0 1a ee b0 00 ee |........B.......|
1740h  ba 44 00 b8 50 c3 ee 86 c4 ee bb 73 01 e9 00 00 |.D..P......s....|

; --- [UKLAR] 1750h-176Fh  (fysisk F9750h-F976Fh, 32 B)  nået R=0 P=14  MOV=55% CTRL=0% DB=0% 1B=20% sjelden=0% FF=2% top=21% dist=69% ascii=21% memMOV=18% avgL=2.4 R=0% n=20 [statistik over 1740h-176Fh] ---
1750h  2e a1 00 00          F975h:0000h    P ? MOV AX, [CS:0000]
1754h  8e c0                F975h:0004h    P ? MOV ES, AX
1756h  bf 02 00             F975h:0006h    P ? MOV DI, 0002
1759h  ba 36 00             F975h:0009h    P ? MOV DX, 0036
175Ch  b9 02 00             F975h:000Ch    P ? MOV CX, 0002
175Fh  26 8a 05             F975h:000Fh    P ? MOV AL, BYTE [ES:DI]
1762h  3c ff                F976h:0002h    P ? CMP AL, FF
1764h  74 04                F976h:0004h    P ? JZ 176A
1766h  ee                   F976h:0006h    P ? OUT DX, AL
1767h  47                   F976h:0007h    P ? INC DI
1768h  eb f5                F976h:0008h    P ? JMPS 175F
176Ah  bf 0f 00             F976h:000Ah    P ? MOV DI, 000F
176Dh  ba 34 00             F976h:000Dh    P ? MOV DX, 0034

; --- [KODE] 1770h-178Fh  (fysisk F9770h-F978Fh, 32 B)  nået R=0 P=12  MOV=41% CTRL=0% DB=0% 1B=18% sjelden=0% FF=4% top=12% dist=71% ascii=15% memMOV=0% avgL=2.1 R=0% n=22 [statistik over 1760h-178Fh] ---
1770h  e2 ed                F977h:0000h    P LOOP 175F
1772h  e4 72                F977h:0002h    P IN AL, 72
1774h  a8 80                F977h:0004h    P TEST AL, 80
1776h  75 09                F977h:0006h    P JNZ 1781
1778h  ba 36 00             F977h:0008h    P MOV DX, 0036
177Bh  b0 05                F977h:000Bh    P MOV AL, 05
177Dh  ee                   F977h:000Dh    P OUT DX, AL
177Eh  b0 aa                F977h:000Eh    P MOV AL, AA
1780h  ee                   F978h:0000h    P OUT DX, AL
1781h  ff e3                F978h:0001h    P JMP BX
1783h  bb 00 00 b9 10 00 b0 f0                         ? |........|
178Bh  ba 80 01             F978h:000Bh    P MOV DX, 0180
178Eh  03 d3                F978h:000Eh    P ADD DX, BX

; --- [UKLAR] 1790h-17CFh  (fysisk F9790h-F97CFh, 64 B)  nået R=0 P=28  MOV=41% CTRL=0% DB=0% 1B=18% sjelden=0% FF=2% top=17% dist=75% ascii=10% memMOV=11% avgL=2.3 R=0% n=22 [statistik over 1780h-17AFh] ---
1790h  ee                   F979h:0000h    P ? OUT DX, AL
1791h  f6 d0                F979h:0001h    P ? NOT AL
1793h  43                   F979h:0003h    P ? INC BX
1794h  43                   F979h:0004h    P ? INC BX
1795h  e2 f4                F979h:0005h    P ? LOOP 178B
1797h  f7 c5 00 02          F979h:0007h    P ? TEST BP, 0200
179Bh  75 17                F979h:000Bh    P ? JNZ 17B4
179Dh  b8 00 00             F979h:000Dh    P ? MOV AX, 0000
17A0h  8b d8                F97Ah:0000h    P ? MOV BX, AX
17A2h  b9 08 00             F97Ah:0002h    P ? MOV CX, 0008
17A5h  8e c0                F97Ah:0005h    P ? MOV ES, AX
17A7h  26 89 07             F97Ah:0007h    P ? MOV WORD [ES:BX], AX
17AAh  e2 fb                F97Ah:000Ah    P ? LOOP 17A7
17ACh  05 00 10             F97Ah:000Ch    P ? ADD AX, 1000
17AFh  3d 00 00             F97Ah:000Fh    P ? CMP AX, 0000
17B2h  75 ee                F97Bh:0002h    P ? JNZ 17A2
17B4h  2e a1 00 00          F97Bh:0004h    P ? MOV AX, [CS:0000]
17B8h  8e d8                F97Bh:0008h    P ? MOV DS, AX
17BAh  bb 71 06             F97Bh:000Ah    P ? MOV BX, 0671
17BDh  b9 ff ff             F97Bh:000Dh    P ? MOV CX, FFFF
17C0h  bf d8 05             F97Ch:0000h    P ? MOV DI, 05D8
17C3h  e9 00 00             F97Ch:0003h    P ? JMPN 17C6
17C6h  e4 72                F97Ch:0006h    P ? IN AL, 72
17C8h  a8 80                F97Ch:0008h    P ? TEST AL, 80
17CAh  75 1e                F97Ch:000Ah    P ? JNZ 17EA
17CCh  ba 36 00             F97Ch:000Ch    P ? MOV DX, 0036
17CFh  b0 10                F97Ch:000Fh    P ? MOV AL, 10

; --- [KODE] 17D0h-180Fh  (fysisk F97D0h-F980Fh, 64 B)  nået R=0 P=32  MOV=29% CTRL=0% DB=0% 1B=21% sjelden=0% FF=0% top=10% dist=67% ascii=31% memMOV=14% avgL=2.0 R=0% n=24 [statistik over 17C0h-17EFh] ---
17D1h  ee                   F97Dh:0001h    P OUT DX, AL
17D2h  ec                   F97Dh:0002h    P IN AL, DX
17D3h  a8 08                F97Dh:0003h    P TEST AL, 08
17D5h  74 13                F97Dh:0005h    P JZ 17EA
17D7h  24 24                F97Dh:0007h    P AND AL, 24
17D9h  3c 24                F97Dh:0009h    P CMP AL, 24
17DBh  75 f2                F97Dh:000Bh    P JNZ 17CF
17DDh  ba 32 00             F97Dh:000Dh    P MOV DX, 0032
17E0h  8a 07                F97Eh:0000h    P MOV AL, BYTE [BX]
17E2h  ee                   F97Eh:0002h    P OUT DX, AL
17E3h  3c 0a                F97Eh:0003h    P CMP AL, 0A
17E5h  74 03                F97Eh:0005h    P JZ 17EA
17E7h  43                   F97Eh:0007h    P INC BX
17E8h  e2 dc                F97Eh:0008h    P LOOP 17C6
17EAh  ba 36 00             F97Eh:000Ah    P MOV DX, 0036
17EDh  b0 28                F97Eh:000Dh    P MOV AL, 28
17EFh  ee                   F97Eh:000Fh    P OUT DX, AL
17F0h  ff e7                F97Fh:0000h    P JMP DI
17F2h  e4 72                F97Fh:0002h    P IN AL, 72
17F4h  a8 80                F97Fh:0004h    P TEST AL, 80
17F6h  75 43                F97Fh:0006h    P JNZ 183B
17F8h  b4 02                F97Fh:0008h    P MOV AH, 02
17FAh  b7 03                F97Fh:000Ah    P MOV BH, 03
17FCh  8a dd                F97Fh:000Ch    P MOV BL, CH
17FEh  d0 c5                F97Fh:000Eh    P ROL CH, 1
1800h  d0 c5                F980h:0000h    P ROL CH, 1
1802h  d0 c5                F980h:0002h    P ROL CH, 1
1804h  d0 c5                F980h:0004h    P ROL CH, 1
1806h  fe cf                F980h:0006h    P DEC BH
1808h  74 2b                F980h:0008h    P JZ 1835
180Ah  80 e5 0f             F980h:000Ah    P AND CH, 0F
180Dh  80 fd 0a             F980h:000Dh    P CMP CH, 0A

; --- [UKLAR] 1810h-181Fh  (fysisk F9810h-F981Fh, 16 B)  nået R=0 P=7  MOV=18% CTRL=0% DB=0% 1B=9% sjelden=0% FF=0% top=12% dist=69% ascii=27% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 1800h-182Fh] ---
1810h  73 05                F981h:0000h    P ? JNC 1817
1812h  80 c5 30             F981h:0002h    P ? ADD CH, 30
1815h  eb 03                F981h:0005h    P ? JMPS 181A
1817h  80 c5 37             F981h:0007h    P ? ADD CH, 37
181Ah  ba 36 00             F981h:000Ah    P ? MOV DX, 0036
181Dh  b0 10                F981h:000Dh    P ? MOV AL, 10
181Fh  ee                   F981h:000Fh    P ? OUT DX, AL

; --- [KODE] 1820h-197Fh  (fysisk F9820h-F997Fh, 352 B)  nået R=0 P=181  MOV=35% CTRL=0% DB=0% 1B=13% sjelden=0% FF=0% top=6% dist=65% ascii=29% memMOV=0% avgL=2.1 R=0% n=23 [statistik over 1810h-183Fh] ---
1820h  ec                   F982h:0000h    P IN AL, DX
1821h  a8 08                F982h:0001h    P TEST AL, 08
1823h  74 16                F982h:0003h    P JZ 183B
1825h  24 24                F982h:0005h    P AND AL, 24
1827h  3c 24                F982h:0007h    P CMP AL, 24
1829h  75 ef                F982h:0009h    P JNZ 181A
182Bh  8a c5                F982h:000Bh    P MOV AL, CH
182Dh  ba 32 00             F982h:000Dh    P MOV DX, 0032
1830h  ee                   F983h:0000h    P OUT DX, AL
1831h  8a eb                F983h:0001h    P MOV CH, BL
1833h  eb d1                F983h:0003h    P JMPS 1806
1835h  8a e9                F983h:0005h    P MOV CH, CL
1837h  fe cc                F983h:0007h    P DEC AH
1839h  75 bf                F983h:0009h    P JNZ 17FA
183Bh  ba 36 00             F983h:000Bh    P MOV DX, 0036
183Eh  b0 28                F983h:000Eh    P MOV AL, 28
1840h  ee                   F984h:0000h    P OUT DX, AL
1841h  ff e7                F984h:0001h    P JMP DI
1843h  50                   F984h:0003h    P PUSH AX
1844h  52                   F984h:0004h    P PUSH DX
1845h  86 c4                F984h:0005h    P XCHG AH, AL
1847h  e4 72                F984h:0007h    P IN AL, 72
1849h  a8 80                F984h:0009h    P TEST AL, 80
184Bh  75 17                F984h:000Bh    P JNZ 1864
184Dh  ba 36 00             F984h:000Dh    P MOV DX, 0036
1850h  b0 10                F985h:0000h    P MOV AL, 10
1852h  ee                   F985h:0002h    P OUT DX, AL
1853h  ec                   F985h:0003h    P IN AL, DX
1854h  a8 08                F985h:0004h    P TEST AL, 08
1856h  74 0c                F985h:0006h    P JZ 1864
1858h  24 24                F985h:0008h    P AND AL, 24
185Ah  3c 24                F985h:000Ah    P CMP AL, 24
185Ch  75 ef                F985h:000Ch    P JNZ 184D
185Eh  86 c4                F985h:000Eh    P XCHG AH, AL
1860h  ba 32 00             F986h:0000h    P MOV DX, 0032
1863h  ee                   F986h:0003h    P OUT DX, AL
1864h  ba 36 00             F986h:0004h    P MOV DX, 0036
1867h  b0 28                F986h:0007h    P MOV AL, 28
1869h  ee                   F986h:0009h    P OUT DX, AL
186Ah  5a                   F986h:000Ah    P POP DX
186Bh  58                   F986h:000Bh    P POP AX
186Ch  c3                   F986h:000Ch    P RETN
186Dh  52                   F986h:000Dh    P PUSH DX
186Eh  ba 36 00             F986h:000Eh    P MOV DX, 0036
1871h  ec                   F987h:0001h    P IN AL, DX
1872h  a8 01                F987h:0002h    P TEST AL, 01
1874h  74 fb                F987h:0004h    P JZ 1871
1876h  ba 32 00             F987h:0006h    P MOV DX, 0032
1879h  ec                   F987h:0009h    P IN AL, DX
187Ah  24 7f                F987h:000Ah    P AND AL, 7F
187Ch  3c 61                F987h:000Ch    P CMP AL, 61
187Eh  72 02                F987h:000Eh    P JC 1882
1880h  2c 20                F988h:0000h    P SUB AL, 20
1882h  5a                   F988h:0002h    P POP DX
1883h  c3                   F988h:0003h    P RETN
1884h  50                   F988h:0004h    P PUSH AX
1885h  53                   F988h:0005h    P PUSH BX
1886h  52                   F988h:0006h    P PUSH DX
1887h  06                   F988h:0007h    P PUSH ES
1888h  a1 3c 01             F988h:0008h    P MOV AX, [013C]
188Bh  8e c0                F988h:000Bh    P MOV ES, AX
188Dh  bb 00 20             F988h:000Dh    P MOV BX, 2000
1890h  b0 01                F989h:0000h    P MOV AL, 01
1892h  f0 26 86 07          F989h:0002h    P LOCK XCHG BYTE [ES:BX], AL
1896h  3c 01                F989h:0006h    P CMP AL, 01
1898h  74 f6                F989h:0008h    P JZ 1890
189Ah  43                   F989h:000Ah    P INC BX
189Bh  26 c6 07 01          F989h:000Bh    P MOV BYTE [ES:BX], 01
189Fh  43                   F989h:000Fh    P INC BX
18A0h  b0 40                F98Ah:0000h    P MOV AL, 40
18A2h  f7 06 2d 01 00 20    F98Ah:0002h    P TEST WORD [012D], 2000
18A8h  74 02                F98Ah:0008h    P JZ 18AC
18AAh  b0 c0                F98Ah:000Ah    P MOV AL, C0
18ACh  26 88 07             F98Ah:000Ch    P MOV BYTE [ES:BX], AL
18AFh  ba 40 02             F98Ah:000Fh    P MOV DX, 0240
18B2h  ef                   F98Bh:0002h    P OUT DX, AX
18B3h  07                   F98Bh:0003h    P POP ES
18B4h  5a                   F98Bh:0004h    P POP DX
18B5h  5b                   F98Bh:0005h    P POP BX
18B6h  58                   F98Bh:0006h    P POP AX
18B7h  c3                   F98Bh:0007h    P RETN
18B8h  50                   F98Bh:0008h    P PUSH AX
18B9h  51                   F98Bh:0009h    P PUSH CX
18BAh  56                   F98Bh:000Ah    P PUSH SI
18BBh  57                   F98Bh:000Bh    P PUSH DI
18BCh  06                   F98Bh:000Ch    P PUSH ES
18BDh  1e                   F98Bh:000Dh    P PUSH DS
18BEh  55                   F98Bh:000Eh    P PUSH BP
18BFh  2e a1 02 00          F98Bh:000Fh    P MOV AX, [CS:0002]
18C3h  8e d8                F98Ch:0003h    P MOV DS, AX
18C5h  bd 37 01             F98Ch:0005h    P MOV BP, 0137
18C8h  3e 8b 46 00          F98Ch:0008h    P MOV AX, WORD [DS:BP+00]
18CCh  80 fc 18             F98Ch:000Ch    P CMP AH, 18
18CFh  73 28                F98Ch:000Fh    P JNC 18F9
18D1h  80 fc 17             F98Dh:0001h    P CMP AH, 17
18D4h  72 4e                F98Dh:0004h    P JC 1924
18D6h  fe cc                F98Dh:0006h    P DEC AH
18D8h  3e 89 46 00          F98Dh:0008h    P MOV WORD [DS:BP+00], AX
18DCh  be 44 31             F98Dh:000Ch    P MOV SI, 3144
18DFh  bf a4 30             F98Dh:000Fh    P MOV DI, 30A4
18E2h  b9 df 06             F98Eh:0002h    P MOV CX, 06DF
18E5h  fc                   F98Eh:0005h    P CLD
18E6h  a1 3c 01             F98Eh:0006h    P MOV AX, [013C]
18E9h  8e c0                F98Eh:0009h    P MOV ES, AX
18EBh  8e d8                F98Eh:000Bh    P MOV DS, AX
18EDh  eb 00                F98Eh:000Dh    P JMPS 18EF
18EFh  f3 a5                F98Eh:000Fh    P REP MOVSW
18F1h  b0 20                F98Fh:0001h    P MOV AL, 20
18F3h  26 88 47 04          F98Fh:0003h    P MOV BYTE [ES:BX+04], AL
18F7h  eb 2b                F98Fh:0007h    P JMPS 1924
18F9h  80 fc 2f             F98Fh:0009h    P CMP AH, 2F
18FCh  72 26                F98Fh:000Ch    P JC 1924
18FEh  80 fc 30             F98Fh:000Eh    P CMP AH, 30
1901h  73 21                F990h:0001h    P JNC 1924
1903h  fe cc                F990h:0003h    P DEC AH
1905h  3e 89 46 00          F990h:0005h    P MOV WORD [DS:BP+00], AX
1909h  be 44 41             F990h:0009h    P MOV SI, 4144
190Ch  bf a4 40             F990h:000Ch    P MOV DI, 40A4
190Fh  b9 df 06             F990h:000Fh    P MOV CX, 06DF
1912h  fc                   F991h:0002h    P CLD
1913h  a1 3c 01             F991h:0003h    P MOV AX, [013C]
1916h  8e c0                F991h:0006h    P MOV ES, AX
1918h  8e d8                F991h:0008h    P MOV DS, AX
191Ah  eb 00                F991h:000Ah    P JMPS 191C
191Ch  f3 a5                F991h:000Ch    P REP MOVSW
191Eh  b0 20                F991h:000Eh    P MOV AL, 20
1920h  26 88 47 04          F992h:0000h    P MOV BYTE [ES:BX+04], AL
1924h  5d                   F992h:0004h    P POP BP
1925h  1f                   F992h:0005h    P POP DS
1926h  07                   F992h:0006h    P POP ES
1927h  5f                   F992h:0007h    P POP DI
1928h  5e                   F992h:0008h    P POP SI
1929h  59                   F992h:0009h    P POP CX
192Ah  58                   F992h:000Ah    P POP AX
192Bh  c3                   F992h:000Bh    P RETN
192Ch  1e                   F992h:000Ch    P PUSH DS
192Dh  55                   F992h:000Dh    P PUSH BP
192Eh  2e a1 02 00          F992h:000Eh    P MOV AX, [CS:0002]
1932h  8e d8                F993h:0002h    P MOV DS, AX
1934h  bd 37 01             F993h:0004h    P MOV BP, 0137
1937h  3e 8b 46 00          F993h:0007h    P MOV AX, WORD [DS:BP+00]
193Bh  5d                   F993h:000Bh    P POP BP
193Ch  1f                   F993h:000Ch    P POP DS
193Dh  c3                   F993h:000Dh    P RETN
193Eh  53                   F993h:000Eh    P PUSH BX
193Fh  1e                   F993h:000Fh    P PUSH DS
1940h  55                   F994h:0000h    P PUSH BP
1941h  3c 50                F994h:0001h    P CMP AL, 50
1943h  72 06                F994h:0003h    P JC 194B
1945h  2c 50                F994h:0005h    P SUB AL, 50
1947h  fe c4                F994h:0007h    P INC AH
1949h  eb f6                F994h:0009h    P JMPS 1941
194Bh  2e 8b 1e 02 00       F994h:000Bh    P MOV BX, WORD [CS:0002]
1950h  8e db                F995h:0000h    P MOV DS, BX
1952h  bd 37 01             F995h:0002h    P MOV BP, 0137
1955h  3e 89 46 00          F995h:0005h    P MOV WORD [DS:BP+00], AX
1959h  5d                   F995h:0009h    P POP BP
195Ah  1f                   F995h:000Ah    P POP DS
195Bh  5b                   F995h:000Bh    P POP BX
195Ch  c3                   F995h:000Ch    P RETN
195Dh  50                   F995h:000Dh    P PUSH AX
195Eh  53                   F995h:000Eh    P PUSH BX
195Fh  52                   F995h:000Fh    P PUSH DX
1960h  1e                   F996h:0000h    P PUSH DS
1961h  06                   F996h:0001h    P PUSH ES
1962h  55                   F996h:0002h    P PUSH BP
1963h  2e 8b 1e 02 00       F996h:0003h    P MOV BX, WORD [CS:0002]
1968h  8e db                F996h:0008h    P MOV DS, BX
196Ah  8b 1e 3c 01          F996h:000Ah    P MOV BX, WORD [013C]
196Eh  8e c3                F996h:000Eh    P MOV ES, BX
1970h  bd 37 01             F997h:0000h    P MOV BP, 0137
1973h  bb 00 30             F997h:0003h    P MOV BX, 3000
1976h  3e 8b 56 00          F997h:0006h    P MOV DX, WORD [DS:BP+00]
197Ah  80 fe 30             F997h:000Ah    P CMP DH, 30
197Dh  75 07                F997h:000Dh    P JNZ 1986
197Fh  bb 00 50             F997h:000Fh    P MOV BX, 5000

; --- [UKLAR] 1980h-198Fh  (fysisk F9980h-F998Fh, 16 B)  nået R=0 P=6  MOV=38% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=15% dist=52% ascii=27% memMOV=17% avgL=3.1 R=0% n=16 [statistik over 1970h-199Fh] ---
1982h  b6 00                F998h:0002h    P ? MOV DH, 00
1984h  eb 0b                F998h:0004h    P ? JMPS 1991
1986h  80 fe 18             F998h:0006h    P ? CMP DH, 18
1989h  72 06                F998h:0009h    P ? JC 1991
198Bh  bb 00 40             F998h:000Bh    P ? MOV BX, 4000
198Eh  80 ee 18             F998h:000Eh    P ? SUB DH, 18

; --- [KODE] 1990h-1A3Fh  (fysisk F9990h-F9A3Fh, 176 B)  nået R=0 P=74  MOV=12% CTRL=12% DB=0% 1B=0% sjelden=0% FF=0% top=12% dist=58% ascii=25% memMOV=0% avgL=3.0 R=0% n=16 [statistik over 1980h-19AFh] ---
1991h  f7 06 2d 01 00 01    F999h:0001h    P TEST WORD [012D], 0100
1997h  75 12                F999h:0007h    P JNZ 19AB
1999h  f7 06 2d 01 00 80    F999h:0009h    P TEST WORD [012D], 8000
199Fh  75 07                F999h:000Fh    P JNZ 19A8
19A1h  80 3e 20 01 00       F99Ah:0001h    P CMP BYTE [0120], 00
19A6h  74 03                F99Ah:0006h    P JZ 19AB
19A8h  e8 98 fe             F99Ah:0008h    P CALL 1843
19ABh  3c 0a                F99Ah:000Bh    P CMP AL, 0A
19ADh  75 0c                F99Ah:000Dh    P JNZ 19BB
19AFh  e8 7a ff             F99Ah:000Fh    P CALL 192C
19B2h  32 c0                F99Bh:0002h    P XOR AL, AL
19B4h  fe c4                F99Bh:0004h    P INC AH
19B6h  e8 85 ff             F99Bh:0006h    P CALL 193E
19B9h  eb 30                F99Bh:0009h    P JMPS 19EB
19BBh  02 da                F99Bh:000Bh    P ADD BL, DL
19BDh  02 da                F99Bh:000Dh    P ADD BL, DL
19BFh  81 c3 a0 00          F99Bh:000Fh    P ADD BX, 00A0
19C3h  fe ce                F99Ch:0003h    P DEC DH
19C5h  80 fe 00             F99Ch:0005h    P CMP DH, 00
19C8h  7d f5                F99Ch:0008h    P JGE 19BF
19CAh  81 eb a0 00          F99Ch:000Ah    P SUB BX, 00A0
19CEh  8a e0                F99Ch:000Eh    P MOV AH, AL
19D0h  80 e4 7f             F99Dh:0000h    P AND AH, 7F
19D3h  80 fc 61             F99Dh:0003h    P CMP AH, 61
19D6h  72 05                F99Dh:0006h    P JC 19DD
19D8h  80 ec 20             F99Dh:0008h    P SUB AH, 20
19DBh  8a c4                F99Dh:000Bh    P MOV AL, AH
19DDh  26 88 47 04          F99Dh:000Dh    P MOV BYTE [ES:BX+04], AL
19E1h  e8 48 ff             F99Eh:0001h    P CALL 192C
19E4h  40                   F99Eh:0004h    P INC AX
19E5h  e8 56 ff             F99Eh:0005h    P CALL 193E
19E8h  e8 cd fe             F99Eh:0008h    P CALL 18B8
19EBh  5d                   F99Eh:000Bh    P POP BP
19ECh  07                   F99Eh:000Ch    P POP ES
19EDh  1f                   F99Eh:000Dh    P POP DS
19EEh  5a                   F99Eh:000Eh    P POP DX
19EFh  5b                   F99Eh:000Fh    P POP BX
19F0h  58                   F99Fh:0000h    P POP AX
19F1h  c3                   F99Fh:0001h    P RETN
19F2h  50                   F99Fh:0002h    P PUSH AX
19F3h  53                   F99Fh:0003h    P PUSH BX
19F4h  51                   F99Fh:0004h    P PUSH CX
19F5h  8b c8                F99Fh:0005h    P MOV CX, AX
19F7h  b4 02                F99Fh:0007h    P MOV AH, 02
19F9h  b7 03                F99Fh:0009h    P MOV BH, 03
19FBh  8a dd                F99Fh:000Bh    P MOV BL, CH
19FDh  d0 c5                F99Fh:000Dh    P ROL CH, 1
19FFh  d0 c5                F99Fh:000Fh    P ROL CH, 1
1A01h  d0 c5                F9A0h:0001h    P ROL CH, 1
1A03h  d0 c5                F9A0h:0003h    P ROL CH, 1
1A05h  fe cf                F9A0h:0005h    P DEC BH
1A07h  74 19                F9A0h:0007h    P JZ 1A22
1A09h  80 e5 0f             F9A0h:0009h    P AND CH, 0F
1A0Ch  80 fd 0a             F9A0h:000Ch    P CMP CH, 0A
1A0Fh  73 05                F9A0h:000Fh    P JNC 1A16
1A11h  80 c5 30             F9A1h:0001h    P ADD CH, 30
1A14h  eb 03                F9A1h:0004h    P JMPS 1A19
1A16h  80 c5 37             F9A1h:0006h    P ADD CH, 37
1A19h  8a c5                F9A1h:0009h    P MOV AL, CH
1A1Bh  e8 3f ff             F9A1h:000Bh    P CALL 195D
1A1Eh  8a eb                F9A1h:000Eh    P MOV CH, BL
1A20h  eb e3                F9A2h:0000h    P JMPS 1A05
1A22h  8a e9                F9A2h:0002h    P MOV CH, CL
1A24h  fe cc                F9A2h:0004h    P DEC AH
1A26h  75 d1                F9A2h:0006h    P JNZ 19F9
1A28h  59                   F9A2h:0008h    P POP CX
1A29h  5b                   F9A2h:0009h    P POP BX
1A2Ah  58                   F9A2h:000Ah    P POP AX
1A2Bh  c3                   F9A2h:000Bh    P RETN
1A2Ch  10 27 e8 03 64 00 0a 00 01 00 00 00 53 52       ? |.'..d.......SR|
1A3Ah  56                   F9A3h:000Ah    P PUSH SI
1A3Bh  be 00 00             F9A3h:000Bh    P MOV SI, 0000
1A3Eh  2b d2                F9A3h:000Eh    P SUB DX, DX

; --- [UKLAR] 1A40h-1A4Fh  (fysisk F9A40h-F9A4Fh, 16 B)  nået R=0 P=7  MOV=19% CTRL=8% DB=0% 1B=42% sjelden=0% FF=2% top=15% dist=75% ascii=35% memMOV=20% avgL=1.9 R=0% n=26 [statistik over 1A30h-1A5Fh] ---
1A40h  2e f7 bc 1c 04       F9A4h:0000h    P ? IDIV WORD [CS:SI+041C]
1A45h  b3 30                F9A4h:0005h    P ? MOV BL, 30
1A47h  02 c3                F9A4h:0007h    P ? ADD AL, BL
1A49h  e8 11 ff             F9A4h:0009h    P ? CALL 195D
1A4Ch  46                   F9A4h:000Ch    P ? INC SI
1A4Dh  46                   F9A4h:000Dh    P ? INC SI
1A4Eh  8b c2                F9A4h:000Eh    P ? MOV AX, DX

; --- [KODE] 1A50h-1B9Fh  (fysisk F9A50h-F9B9Fh, 336 B)  nået R=0 P=70  MOV=23% CTRL=12% DB=0% 1B=42% sjelden=0% FF=2% top=4% dist=81% ascii=31% memMOV=33% avgL=1.9 R=0% n=26 [statistik over 1A40h-1A6Fh] ---
1A50h  83 fe 0a             F9A5h:0000h    P CMP SI, +0A
1A53h  75 e9                F9A5h:0003h    P JNZ 1A3E
1A55h  5e                   F9A5h:0005h    P POP SI
1A56h  5a                   F9A5h:0006h    P POP DX
1A57h  5b                   F9A5h:0007h    P POP BX
1A58h  c3                   F9A5h:0008h    P RETN
1A59h  50                   F9A5h:0009h    P PUSH AX
1A5Ah  53                   F9A5h:000Ah    P PUSH BX
1A5Bh  51                   F9A5h:000Bh    P PUSH CX
1A5Ch  1e                   F9A5h:000Ch    P PUSH DS
1A5Dh  8b d8                F9A5h:000Dh    P MOV BX, AX
1A5Fh  2e a1 00 00          F9A5h:000Fh    P MOV AX, [CS:0000]
1A63h  8e d8                F9A6h:0003h    P MOV DS, AX
1A65h  8a 07                F9A6h:0005h    P MOV AL, BYTE [BX]
1A67h  e8 f3 fe             F9A6h:0007h    P CALL 195D
1A6Ah  3c 0a                F9A6h:000Ah    P CMP AL, 0A
1A6Ch  74 03                F9A6h:000Ch    P JZ 1A71
1A6Eh  43                   F9A6h:000Eh    P INC BX
1A6Fh  e2 f4                F9A6h:000Fh    P LOOP 1A65
1A71h  1f                   F9A7h:0001h    P POP DS
1A72h  59                   F9A7h:0002h    P POP CX
1A73h  5b                   F9A7h:0003h    P POP BX
1A74h  58                   F9A7h:0004h    P POP AX
1A75h  c3                   F9A7h:0005h    P RETN
1A76h  1e                   F9A7h:0006h    P PUSH DS
1A77h  06                   F9A7h:0007h    P PUSH ES
1A78h  2e 8e 1e 02 00       F9A7h:0008h    P MOV DS, WORD [CS:0002]
1A7Dh  2e 8e 06 00 00       F9A7h:000Dh    P MOV ES, WORD [CS:0000]
1A82h  80 3e 32 01 ff       F9A8h:0002h    P CMP BYTE [0132], FF
1A87h  74 05                F9A8h:0007h    P JZ 1A8E
1A89h  fb                   F9A8h:0009h    P STI
1A8Ah  f4                   F9A8h:000Ah    P HLT
1A8Bh  fa eb f4                                        ? |...|
1A8Eh  c6 06 32 01 00       F9A8h:000Eh    P MOV BYTE [0132], 00
1A93h  a0 33 01             F9A9h:0003h    P MOV AL, [0133]
1A96h  07                   F9A9h:0006h    P POP ES
1A97h  1f                   F9A9h:0007h    P POP DS
1A98h  c3                   F9A9h:0008h    P RETN
1A99h  3c 0e 75 0d 80 3e 2f 01 02 72 06 e8 f2 07 e9 51 ? |<.u..>/..r.....Q|
1AA9h  0a 3c 1d 75 04 fe 06 2f 01 3c 9d 75 04 fe 0e 2f ? |.<.u.../.<.u.../|
1AB9h  01 3c 37 75 04 fe 06 2f 01 3c b7 75 04 fe 0e 2f ? |.<7u.../.<.u.../|
1AC9h  01 c3 1e 06 50 53 52 2e a1 02 00 8e d8 2e a1 00 ? |....PSR.........|
1AD9h  00 8e c0 ba 20 00 ec a2 34 01 80 3e 3b 01 ff 74 ? |.... ...4..>;..t|
1AE9h  58 e8 ac ff 80 3e 65 00 aa 75 07 f6 d0 a2 65 00 ? |X....>e..u....e.|
1AF9h  eb 0a 80 3e 66 00 ff 75 0d a2 66 00 c6 06 32 01 ? |...>f..u..f...2.|
1B09h  00 e8 3e 00 eb 33 bb 27 04 26 8a 27 80 fc 00 75 ? |..>..3.'.&.'...u|
1B19h  05 e8 2e 00 eb 23 3a c4 74 04 43 43 eb eb 43 26 ? |.....#:.t.CC..C&|
1B29h  8a 07 a2 33 01 f7 06 2d 01 00 20 75 07 3c 20 74 ? |...3...-.. u.< t|
1B39h  03 a2 67 00 c6 06 32 01 ff e8 54 07 5a 5b 58 07 ? |..g...2...T.Z[X.|
1B49h  1f cf 3c 80 72 05 3c e4 73 01 c3 b8 a0 0f e8 1a ? |..<.r.<.s.......|
1B59h  00 c3                                           ? |..|
1B5Bh  50                   F9B5h:000Bh    P PUSH AX
1B5Ch  e8 0e fd             F9B5h:000Ch    P CALL 186D
1B5Fh  50                   F9B5h:000Fh    P PUSH AX
1B60h  e4 72                F9B6h:0000h    P IN AL, 72
1B62h  a8 80                F9B6h:0002h    P TEST AL, 80
1B64h  58                   F9B6h:0004h    P POP AX
1B65h  75 08                F9B6h:0005h    P JNZ 1B6F
1B67h  c6 06 32 01 ff       F9B6h:0007h    P MOV BYTE [0132], FF
1B6Ch  a2 33 01             F9B6h:000Ch    P MOV [0133], AL
1B6Fh  e8 0a 07             F9B6h:000Fh    P CALL 227C
1B72h  58                   F9B7h:0002h    P POP AX
1B73h  cf                   F9B7h:0003h    P IRET
1B74h  50                   F9B7h:0004h    P PUSH AX
1B75h  52                   F9B7h:0005h    P PUSH DX
1B76h  50                   F9B7h:0006h    P PUSH AX
1B77h  ba 58 ff             F9B7h:0007h    P MOV DX, FF58
1B7Ah  b8 00 00             F9B7h:000Ah    P MOV AX, 0000
1B7Dh  ef                   F9B7h:000Dh    P OUT DX, AX
1B7Eh  83 c2 02             F9B7h:000Eh    P ADD DX, +02
1B81h  58                   F9B8h:0001h    P POP AX
1B82h  ef                   F9B8h:0002h    P OUT DX, AX
1B83h  83 c2 02             F9B8h:0003h    P ADD DX, +02
1B86h  ef                   F9B8h:0006h    P OUT DX, AX
1B87h  83 c2 02             F9B8h:0007h    P ADD DX, +02
1B8Ah  b8 03 c0             F9B8h:000Ah    P MOV AX, C003
1B8Dh  ef                   F9B8h:000Dh    P OUT DX, AX
1B8Eh  b8 10 27             F9B8h:000Eh    P MOV AX, 2710
1B91h  e8 eb 07             F9B9h:0001h    P CALL 237F
1B94h  b8 02 c0             F9B9h:0004h    P MOV AX, C002
1B97h  ef                   F9B9h:0007h    P OUT DX, AX
1B98h  5a                   F9B9h:0008h    P POP DX
1B99h  58                   F9B9h:0009h    P POP AX
1B9Ah  c3                   F9B9h:000Ah    P RETN
1B9Bh  03 00 e0 00 e0                                  ? |.....|

; --- [DATA] 1BA0h-1BBFh  (fysisk F9BA0h-F9BBFh, 32 B)  nået R=0 P=13  MOV=7% CTRL=7% DB=0% 1B=48% sjelden=0% FF=0% top=27% dist=58% ascii=25% memMOV=0% avgL=1.7 R=0% n=27 [statistik over 1B90h-1BBFh] ---
1BA0h  00 e0 02 00 e0 00 d0 00 b0 01 00 b0 00 90 00 70 |...............p|
1BB0h  00 00 70 00 50 00 30 50 53 51 57 06 9c fd 32 c0 |..p.P.0PSQW...2.|

; --- [UKLAR] 1BC0h-1BCFh  (fysisk F9BC0h-F9BCFh, 16 B)  nået R=0 P=8  MOV=18% CTRL=0% DB=0% 1B=50% sjelden=0% FF=8% top=12% dist=62% ascii=23% memMOV=0% avgL=1.7 R=0% n=28 [statistik over 1BB0h-1BDFh] ---
1BC0h  bf ff ff             F9BCh:0000h    P ? MOV DI, FFFF
1BC3h  8e c2                F9BCh:0003h    P ? MOV ES, DX
1BC5h  b9 10 00             F9BCh:0005h    P ? MOV CX, 0010
1BC8h  aa                   F9BCh:0008h    P ? STOSB
1BC9h  fe c0                F9BCh:0009h    P ? INC AL
1BCBh  e2 fb                F9BCh:000Bh    P ? LOOP 1BC8
1BCDh  32 c0                F9BCh:000Dh    P ? XOR AL, AL
1BCFh  bf ff ff             F9BCh:000Fh    P ? MOV DI, FFFF

; --- [KODE] 1BD0h-1C2Fh  (fysisk F9BD0h-F9C2Fh, 96 B)  nået R=0 P=27  MOV=29% CTRL=4% DB=0% 1B=46% sjelden=0% FF=10% top=10% dist=65% ascii=12% memMOV=0% avgL=1.8 R=0% n=28 [statistik over 1BC0h-1BEFh] ---
1BD2h  b9 10 00             F9BDh:0002h    P MOV CX, 0010
1BD5h  ae                   F9BDh:0005h    P SCASB
1BD6h  75 0c                F9BDh:0006h    P JNZ 1BE4
1BD8h  fe c0                F9BDh:0008h    P INC AL
1BDAh  e2 f9                F9BDh:000Ah    P LOOP 1BD5
1BDCh  9d                   F9BDh:000Ch    P POPF
1BDDh  f8                   F9BDh:000Dh    P CLC
1BDEh  07                   F9BDh:000Eh    P POP ES
1BDFh  5f                   F9BDh:000Fh    P POP DI
1BE0h  59                   F9BEh:0000h    P POP CX
1BE1h  5b                   F9BEh:0001h    P POP BX
1BE2h  58                   F9BEh:0002h    P POP AX
1BE3h  c3                   F9BEh:0003h    P RETN
1BE4h  9d                   F9BEh:0004h    P POPF
1BE5h  f9                   F9BEh:0005h    P STC
1BE6h  eb f6                F9BEh:0006h    P JMPS 1BDE
1BE8h  fa b8 00 f0 8e c0 bb ff ff b8 00 40 d1 e0 48 8b ? |...........@..H.|
1BF8h  d3 2b d0 4b 33 c0 8b c8 26 8b 0f 02 e5 02 c1 4b ? |.+.K3...&......K|
1C08h  4b 3b da 73 f3 3d 00 00                         ? |K;.s.=..|
1C10h  74 4d                F9C1h:0000h    P JZ 1C5F
1C12h  8b c8                F9C1h:0002h    P MOV CX, AX
1C14h  2e a1 02 00          F9C1h:0004h    P MOV AX, [CS:0002]
1C18h  8e d8                F9C1h:0008h    P MOV DS, AX
1C1Ah  89 0e 25 01          F9C1h:000Ah    P MOV WORD [0125], CX
1C1Eh  c6 06 20 01 01       F9C1h:000Eh    P MOV BYTE [0120], 01
1C23h  2e a1 00 00          F9C2h:0003h    P MOV AX, [CS:0000]
1C27h  8e d8                F9C2h:0007h    P MOV DS, AX
1C29h  bf 1f 06             F9C2h:0009h    P MOV DI, 061F
1C2Ch  e9 c3 fb             F9C2h:000Ch    P JMPN 17F2
1C2Fh  bb                                              ? |.|

; --- [UKLAR] 1C30h-1C3Fh  (fysisk F9C30h-F9C3Fh, 16 B)  intet nået  MOV=65% CTRL=0% DB=0% 1B=6% sjelden=6% FF=4% top=10% dist=65% ascii=19% memMOV=27% avgL=2.8 R=0% n=17 [statistik over 1C20h-1C4Fh] ---
1C30h  8f 04 b9 ff ff bf 7e 07 e9 8b fb fa a1 3c 01 8e ? |......~......<..|

; --- [KODE] 1C40h-1C4Fh  (fysisk F9C40h-F9C4Fh, 16 B)  intet nået  MOV=59% CTRL=0% DB=0% 1B=18% sjelden=6% FF=4% top=12% dist=75% ascii=27% memMOV=40% avgL=2.7 R=0% n=17 [statistik over 1C30h-1C5Fh] ---
1C40h  c0 bb 00 20 b0 01 f0 26 86 07 3c 01 74 f6 26 c6 ? |... ...&..<.t.&.|

; --- [UKLAR] 1C50h-1C5Fh  (fysisk F9C50h-F9C5Fh, 16 B)  nået R=0 P=1  MOV=61% CTRL=0% DB=0% 1B=11% sjelden=6% FF=0% top=10% dist=75% ascii=25% memMOV=27% avgL=2.7 R=0% n=18 [statistik over 1C40h-1C6Fh] ---
1C50h  47 01 03 ba 40 02 ef 8b 2e 2d 01 8b 26 30 01    ? |G...@....-..&0.|
1C5Fh  fd                   F9C5h:000Fh    P ? STD

; --- [KODE] 1C60h-1C7Fh  (fysisk F9C60h-F9C7Fh, 32 B)  nået R=0 P=16  MOV=40% CTRL=0% DB=0% 1B=25% sjelden=0% FF=6% top=6% dist=67% ascii=19% memMOV=25% avgL=2.3 R=0% n=20 [statistik over 1C50h-1C7Fh] ---
1C60h  b8 aa 55             F9C6h:0000h    P MOV AX, 55AA
1C63h  b1 02                F9C6h:0003h    P MOV CL, 02
1C65h  ba 00 f0             F9C6h:0005h    P MOV DX, F000
1C68h  8e c2                F9C6h:0008h    P MOV ES, DX
1C6Ah  bf fe 7f             F9C6h:000Ah    P MOV DI, 7FFE
1C6Dh  f7 d0                F9C6h:000Dh    P NOT AX
1C6Fh  f7 d0                F9C6h:000Fh    P NOT AX
1C71h  ab                   F9C7h:0001h    P STOSW
1C72h  83 ff fe             F9C7h:0002h    P CMP DI, -02
1C75h  73 0e                F9C7h:0005h    P JNC 1C85
1C77h  ab                   F9C7h:0007h    P STOSW
1C78h  83 ff fe             F9C7h:0008h    P CMP DI, -02
1C7Bh  73 08                F9C7h:000Bh    P JNC 1C85
1C7Dh  ab                   F9C7h:000Dh    P STOSW
1C7Eh  83 ff fe             F9C7h:000Eh    P CMP DI, -02

; --- [UKLAR] 1C80h-1CBFh  (fysisk F9C80h-F9CBFh, 64 B)  nået R=0 P=30  MOV=18% CTRL=0% DB=0% 1B=18% sjelden=0% FF=6% top=12% dist=60% ascii=19% memMOV=0% avgL=2.1 R=0% n=22 [statistik over 1C70h-1C9Fh] ---
1C81h  73 02                F9C8h:0001h    P ? JNC 1C85
1C83h  eb ea                F9C8h:0003h    P ? JMPS 1C6F
1C85h  8e da                F9C8h:0005h    P ? MOV DS, DX
1C87h  be fe 7f             F9C8h:0007h    P ? MOV SI, 7FFE
1C8Ah  b8 aa 55             F9C8h:000Ah    P ? MOV AX, 55AA
1C8Dh  80 f9 02             F9C8h:000Dh    P ? CMP CL, 02
1C90h  74 02                F9C9h:0000h    P ? JZ 1C94
1C92h  f7 d0                F9C9h:0002h    P ? NOT AX
1C94h  8b d0                F9C9h:0004h    P ? MOV DX, AX
1C96h  ad                   F9C9h:0006h    P ? LODSW
1C97h  3b c2                F9C9h:0007h    P ? CMP AX, DX
1C99h  75 2e                F9C9h:0009h    P ? JNZ 1CC9
1C9Bh  83 fe fe             F9C9h:000Bh    P ? CMP SI, -02
1C9Eh  73 18                F9C9h:000Eh    P ? JNC 1CB8
1CA0h  ad                   F9CAh:0000h    P ? LODSW
1CA1h  3b c2                F9CAh:0001h    P ? CMP AX, DX
1CA3h  75 24                F9CAh:0003h    P ? JNZ 1CC9
1CA5h  83 fe fe             F9CAh:0005h    P ? CMP SI, -02
1CA8h  73 0e                F9CAh:0008h    P ? JNC 1CB8
1CAAh  ad                   F9CAh:000Ah    P ? LODSW
1CABh  3b c2                F9CAh:000Bh    P ? CMP AX, DX
1CADh  75 1a                F9CAh:000Dh    P ? JNZ 1CC9
1CAFh  83 fe fe             F9CAh:000Fh    P ? CMP SI, -02
1CB2h  73 04                F9CBh:0002h    P ? JNC 1CB8
1CB4h  f7 d2                F9CBh:0004h    P ? NOT DX
1CB6h  eb de                F9CBh:0006h    P ? JMPS 1C96
1CB8h  fe c9                F9CBh:0008h    P ? DEC CL
1CBAh  80 f9 00             F9CBh:000Ah    P ? CMP CL, 00
1CBDh  74 07                F9CBh:000Dh    P ? JZ 1CC6
1CBFh  b8 aa 55             F9CBh:000Fh    P ? MOV AX, 55AA

; --- [KODE] 1CC0h-1D0Fh  (fysisk F9CC0h-F9D0Fh, 80 B)  nået R=0 P=13  MOV=40% CTRL=0% DB=0% 1B=10% sjelden=0% FF=0% top=10% dist=71% ascii=12% memMOV=12% avgL=2.4 R=0% n=20 [statistik over 1CB0h-1CDFh] ---
1CC2h  f7 d0                F9CCh:0002h    P NOT AX
1CC4h  eb 9f                F9CCh:0004h    P JMPS 1C65
1CC6h  e9 ba 00             F9CCh:0006h    P JMPN 1D83
1CC9h  46                   F9CCh:0009h    P INC SI
1CCAh  46                   F9CCh:000Ah    P INC SI
1CCBh  8e d2                F9CCh:000Bh    P MOV SS, DX
1CCDh  8e c0                F9CCh:000Dh    P MOV ES, AX
1CCFh  2e a1 00 00          F9CCh:000Fh    P MOV AX, [CS:0000]
1CD3h  8e d8                F9CDh:0003h    P MOV DS, AX
1CD5h  bb a6 04             F9CDh:0005h    P MOV BX, 04A6
1CD8h  b9 11 00             F9CDh:0008h    P MOV CX, 0011
1CDBh  bf d1 06             F9CDh:000Bh    P MOV DI, 06D1
1CDEh  e9 e5 fa             F9CDh:000Eh    P JMPN 17C6
1CE1h  bb a0 06 b9 08 00 bf dd 06 e9 d9 fa b9 00 f0 2e ? |................|
1CF1h  a1 02 00 8e d8 89 0e 27 01 c6 06 20 01 02 2e a1 ? |.......'... ....|
1D01h  00 00 8e d8 bf fb 06 e9 e7 fa bb b8 04 b9 01    ? |...............|

; --- [UKLAR] 1D10h-1D1Fh  (fysisk F9D10h-F9D1Fh, 16 B)  intet nået  MOV=81% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=12% dist=54% ascii=6% memMOV=23% avgL=2.9 R=0% n=16 [statistik over 1D00h-1D2Fh] ---
1D10h  00 bf 07 07 e9 af fa 8b ce 2e a1 02 00 8e d8 89 ? |................|

; --- [KODE] 1D20h-1DEFh  (fysisk F9D20h-F9DEFh, 208 B)  nået R=0 P=50  MOV=81% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=10% dist=56% ascii=10% memMOV=31% avgL=3.0 R=0% n=16 [statistik over 1D10h-1D3Fh] ---
1D20h  0e 21 01 2e a1 00 00 8e d8 bf 1f 07 e9 c3 fa bb ? |.!..............|
1D30h  a8 06 b9 08 00 bf 2b 07 e9 8b fa 8c d1 2e a1 02 ? |......+.........|
1D40h  00 8e d8 89 0e 23 01 2e a1 00 00 8e d8 bf 43 07 ? |.....#........C.|
1D50h  e9 9f fa bb b0 06 b9 08 00 bf 4f 07 e9 67 fa 8c ? |..........O..g..|
1D60h  c1 2e a1 02 00 8e d8 89 0e 25 01 2e a1 00 00 8e ? |.........%......|
1D70h  d8 bf 67 07 e9 7b fa bb 90 06 b9 ff ff bf 7e 07 ? |..g..{........~.|
1D80h  e9 43 fa                                        ? |.C.|
1D83h  2e a1 02 00          F9D8h:0003h    P MOV AX, [CS:0002]
1D87h  8e d8                F9D8h:0007h    P MOV DS, AX
1D89h  c6 06 20 01 00       F9D8h:0009h    P MOV BYTE [0120], 00
1D8Eh  2e a1 02 00          F9D8h:000Eh    P MOV AX, [CS:0002]
1D92h  8e d8                F9D9h:0002h    P MOV DS, AX
1D94h  b8 00 f0             F9D9h:0004h    P MOV AX, F000
1D97h  8e c0                F9D9h:0007h    P MOV ES, AX
1D99h  33 ff                F9D9h:0009h    P XOR DI, DI
1D9Bh  33 f6                F9D9h:000Bh    P XOR SI, SI
1D9Dh  b9 00 40             F9D9h:000Dh    P MOV CX, 4000
1DA0h  33 c0                F9DAh:0000h    P XOR AX, AX
1DA2h  26 89 05             F9DAh:0002h    P MOV WORD [ES:DI], AX
1DA5h  8b 04                F9DAh:0005h    P MOV AX, WORD [SI]
1DA7h  46                   F9DAh:0007h    P INC SI
1DA8h  46                   F9DAh:0008h    P INC SI
1DA9h  47                   F9DAh:0009h    P INC DI
1DAAh  47                   F9DAh:000Ah    P INC DI
1DABh  e2 f3                F9DAh:000Bh    P LOOP 1DA0
1DADh  8b dc                F9DAh:000Dh    P MOV BX, SP
1DAFh  8b d5                F9DAh:000Fh    P MOV DX, BP
1DB1h  b8 00 f0             F9DBh:0001h    P MOV AX, F000
1DB4h  8e d0                F9DBh:0004h    P MOV SS, AX
1DB6h  bc 00 80             F9DBh:0006h    P MOV SP, 8000
1DB9h  bd f8 7f             F9DBh:0009h    P MOV BP, 7FF8
1DBCh  52                   F9DBh:000Ch    P PUSH DX
1DBDh  53                   F9DBh:000Dh    P PUSH BX
1DBEh  a0 20 01             F9DBh:000Eh    P MOV AL, [0120]
1DC1h  50                   F9DCh:0001h    P PUSH AX
1DC2h  e8 1a 05             F9DCh:0002h    P CALL 22DF
1DC5h  2e a1 00 00          F9DCh:0005h    P MOV AX, [CS:0000]
1DC9h  8e d8                F9DCh:0009h    P MOV DS, AX
1DCBh  bb 7f 00             F9DCh:000Bh    P MOV BX, 007F
1DCEh  b1 05                F9DCh:000Eh    P MOV CL, 05
1DD0h  32 e4                F9DDh:0000h    P XOR AH, AH
1DD2h  8a 07                F9DDh:0002h    P MOV AL, BYTE [BX]
1DD4h  d3 e0                F9DDh:0004h    P SHL AX, CL
1DD6h  8b f8                F9DDh:0006h    P MOV DI, AX
1DD8h  b9 10 00             F9DDh:0008h    P MOV CX, 0010
1DDBh  43                   F9DDh:000Bh    P INC BX
1DDCh  8a 27                F9DDh:000Ch    P MOV AH, BYTE [BX]
1DDEh  b0 00                F9DDh:000Eh    P MOV AL, 00
1DE0h  26 89 05             F9DEh:0000h    P MOV WORD [ES:DI], AX
1DE3h  47                   F9DEh:0003h    P INC DI
1DE4h  47                   F9DEh:0004h    P INC DI
1DE5h  e2 f4                F9DEh:0005h    P LOOP 1DDB
1DE7h  43                   F9DEh:0007h    P INC BX
1DE8h  80 3f 00             F9DEh:0008h    P CMP BYTE [BX], 00
1DEBh  75 e1                F9DEh:000Bh    P JNZ 1DCE
1DEDh  bf 00 30             F9DEh:000Dh    P MOV DI, 3000

; --- [UKLAR] 1DF0h-1DFFh  (fysisk F9DF0h-F9DFFh, 16 B)  nået R=0 P=7  MOV=41% CTRL=0% DB=0% 1B=23% sjelden=0% FF=0% top=12% dist=52% ascii=27% memMOV=11% avgL=2.2 R=0% n=22 [statistik over 1DE0h-1E0Fh] ---
1DF0h  b8 00 8e             F9DFh:0000h    P ? MOV AX, 8E00
1DF3h  ab                   F9DFh:0003h    P ? STOSW
1DF4h  33 c0                F9DFh:0004h    P ? XOR AX, AX
1DF6h  b9 d0 07             F9DFh:0006h    P ? MOV CX, 07D0
1DF9h  f3 ab                F9DFh:0009h    P ? REP STOSW
1DFBh  bf 00 40             F9DFh:000Bh    P ? MOV DI, 4000
1DFEh  b8 00 8e             F9DFh:000Eh    P ? MOV AX, 8E00

; --- [DATA] 1E00h-1E0Fh  (fysisk F9E00h-F9E0Fh, 16 B)  nået R=0 P=7  MOV=58% CTRL=0% DB=0% 1B=11% sjelden=0% FF=2% top=15% dist=44% ascii=17% memMOV=9% avgL=2.5 R=0% n=19 [statistik over 1DF0h-1E1Fh] ---
1E00h  8e ab 33 c0 b9 d0 07 f3 ab 33 c0 bf 00 50 b9 50 |..3......3...P.P|

; --- [UKLAR] 1E10h-1E4Fh  (fysisk F9E10h-F9E4Fh, 64 B)  nået R=0 P=24  MOV=71% CTRL=0% DB=0% 1B=6% sjelden=0% FF=2% top=17% dist=52% ascii=19% memMOV=25% avgL=2.8 R=0% n=17 [statistik over 1E00h-1E2Fh] ---
1E11h  f3 ab                F9E1h:0001h    P ? REP STOSW
1E13h  bb ff 0f             F9E1h:0003h    P ? MOV BX, 0FFF
1E16h  8e c3                F9E1h:0006h    P ? MOV ES, BX
1E18h  bb 0e 00             F9E1h:0008h    P ? MOV BX, 000E
1E1Bh  26 c7 07 00 60       F9E1h:000Bh    P ? MOV WORD [ES:BX], 6000
1E20h  26 c7 47 02 0f 00    F9E2h:0000h    P ? MOV WORD [ES:BX+02], 000F
1E26h  b8 00 f0             F9E2h:0006h    P ? MOV AX, F000
1E29h  8e c0                F9E2h:0009h    P ? MOV ES, AX
1E2Bh  2e a1 00 00          F9E2h:000Bh    P ? MOV AX, [CS:0000]
1E2Fh  8e d8                F9E2h:000Fh    P ? MOV DS, AX
1E31h  bf 00 60             F9E3h:0001h    P ? MOV DI, 6000
1E34h  be 1c 00             F9E3h:0004h    P ? MOV SI, 001C
1E37h  b9 07 00             F9E3h:0007h    P ? MOV CX, 0007
1E3Ah  fc                   F9E3h:000Ah    P ? CLD
1E3Bh  eb 00                F9E3h:000Bh    P ? JMPS 1E3D
1E3Dh  f3 a4                F9E3h:000Dh    P ? REP MOVSB
1E3Fh  b8 00 f0             F9E3h:000Fh    P ? MOV AX, F000
1E42h  8e c0                F9E4h:0002h    P ? MOV ES, AX
1E44h  bf 00 20             F9E4h:0004h    P ? MOV DI, 2000
1E47h  be 23 00             F9E4h:0007h    P ? MOV SI, 0023
1E4Ah  b9 5c 00             F9E4h:000Ah    P ? MOV CX, 005C
1E4Dh  fc                   F9E4h:000Dh    P ? CLD
1E4Eh  eb 00                F9E4h:000Eh    P ? JMPS 1E50

; --- [KODE] 1E50h-1E5Fh  (fysisk F9E50h-F9E5Fh, 16 B)  nået R=0 P=8  MOV=45% CTRL=0% DB=0% 1B=30% sjelden=0% FF=0% top=10% dist=56% ascii=42% memMOV=44% avgL=2.3 R=0% n=20 [statistik over 1E40h-1E6Fh] ---
1E50h  f3 a4                F9E5h:0000h    P REP MOVSB
1E52h  e4 72                F9E5h:0002h    P IN AL, 72
1E54h  a8 40                F9E5h:0004h    P TEST AL, 40
1E56h  75 3f                F9E5h:0006h    P JNZ 1E97
1E58h  bf 26 20             F9E5h:0008h    P MOV DI, 2026
1E5Bh  47                   F9E5h:000Bh    P INC DI
1E5Ch  47                   F9E5h:000Ch    P INC DI
1E5Dh  26 c6 05 05          F9E5h:000Dh    P MOV BYTE [ES:DI], 05

; --- [UKLAR] 1E60h-1E9Fh  (fysisk F9E60h-F9E9Fh, 64 B)  nået R=0 P=24  MOV=45% CTRL=0% DB=0% 1B=35% sjelden=0% FF=0% top=17% dist=42% ascii=52% memMOV=78% avgL=2.5 R=0% n=20 [statistik over 1E50h-1E7Fh] ---
1E61h  47                   F9E6h:0001h    P ? INC DI
1E62h  26 c6 05 3d          F9E6h:0002h    P ? MOV BYTE [ES:DI], 3D
1E66h  47                   F9E6h:0006h    P ? INC DI
1E67h  26 c6 05 3a          F9E6h:0007h    P ? MOV BYTE [ES:DI], 3A
1E6Bh  47                   F9E6h:000Bh    P ? INC DI
1E6Ch  26 c6 05 0d          F9E6h:000Ch    P ? MOV BYTE [ES:DI], 0D
1E70h  47                   F9E7h:0000h    P ? INC DI
1E71h  26 c6 05 3c          F9E7h:0001h    P ? MOV BYTE [ES:DI], 3C
1E75h  47                   F9E7h:0005h    P ? INC DI
1E76h  26 c6 05 0b          F9E7h:0006h    P ? MOV BYTE [ES:DI], 0B
1E7Ah  bf 40 20             F9E7h:000Ah    P ? MOV DI, 2040
1E7Dh  26 c7 05 ae 01       F9E7h:000Dh    P ? MOV WORD [ES:DI], 01AE
1E82h  47                   F9E8h:0002h    P ? INC DI
1E83h  47                   F9E8h:0003h    P ? INC DI
1E84h  26 c7 05 06 00       F9E8h:0004h    P ? MOV WORD [ES:DI], 0006
1E89h  47                   F9E8h:0009h    P ? INC DI
1E8Ah  47                   F9E8h:000Ah    P ? INC DI
1E8Bh  26 c7 05 30 00       F9E8h:000Bh    P ? MOV WORD [ES:DI], 0030
1E90h  47                   F9E9h:0000h    P ? INC DI
1E91h  47                   F9E9h:0001h    P ? INC DI
1E92h  26 c7 05 80 01       F9E9h:0002h    P ? MOV WORD [ES:DI], 0180
1E97h  b9 02 00             F9E9h:0007h    P ? MOV CX, 0002
1E9Ah  8b 46 06             F9E9h:000Ah    P ? MOV AX, WORD [BP+06]
1E9Dh  a9 00 02             F9E9h:000Dh    P ? TEST AX, 0200

; --- [KODE] 1EA0h-1ECFh  (fysisk F9EA0h-F9ECFh, 48 B)  nået R=0 P=14  MOV=75% CTRL=0% DB=0% 1B=12% sjelden=0% FF=0% top=12% dist=56% ascii=35% memMOV=67% avgL=3.3 R=0% n=16 [statistik over 1E90h-1EBFh] ---
1EA0h  74 23                F9EAh:0000h    P JZ 1EC5
1EA2h  2e a1 02 00          F9EAh:0002h    P MOV AX, [CS:0002]
1EA6h  8e c0                F9EAh:0006h    P MOV ES, AX
1EA8h  bf 58 00             F9EAh:0008h    P MOV DI, 0058
1EABh  26 8b 1d             F9EAh:000Bh    P MOV BX, WORD [ES:DI]
1EAEh  26 8b 55 02          F9EAh:000Eh    P MOV DX, WORD [ES:DI+02]
1EB2h  8e c2                F9EBh:0002h    P MOV ES, DX
1EB4h  26 c6 47 01 05       F9EBh:0004h    P MOV BYTE [ES:BX+01], 05
1EB9h  26 c7 47 0e 00 20    F9EBh:0009h    P MOV WORD [ES:BX+0E], 2000
1EBFh  26 c7 47 10 0f 00    F9EBh:000Fh    P MOV WORD [ES:BX+10], 000F
1EC5h  2e a1 02 00          F9ECh:0005h    P MOV AX, [CS:0002]
1EC9h  8e d8                F9ECh:0009h    P MOV DS, AX
1ECBh  a1 3c 01             F9ECh:000Bh    P MOV AX, [013C]
1ECEh  8e c0                F9ECh:000Eh    P MOV ES, AX

; --- [UKLAR] 1ED0h-1EDFh  (fysisk F9ED0h-F9EDFh, 16 B)  nået R=0 P=7  MOV=65% CTRL=0% DB=0% 1B=12% sjelden=6% FF=0% top=10% dist=65% ascii=23% memMOV=27% avgL=2.5 R=0% n=17 [statistik over 1EC0h-1EEFh] ---
1ED0h  bb 00 20             F9EDh:0000h    P ? MOV BX, 2000
1ED3h  e2 df                F9EDh:0003h    P ? LOOP 1EB4
1ED5h  b8 00 f0             F9EDh:0005h    P ? MOV AX, F000
1ED8h  8e c0                F9EDh:0008h    P ? MOV ES, AX
1EDAh  ba 40 02             F9EDh:000Ah    P ? MOV DX, 0240
1EDDh  ef                   F9EDh:000Dh    P ? OUT DX, AX
1EDEh  bb 00 20             F9EDh:000Eh    P ? MOV BX, 2000

; --- [DATA] 1EE0h-1EEFh  (fysisk F9EE0h-F9EEFh, 16 B)  nået R=0 P=6  MOV=43% CTRL=0% DB=0% 1B=24% sjelden=10% FF=0% top=8% dist=52% ascii=29% memMOV=11% avgL=2.3 R=0% n=21 [statistik over 1ED0h-1EFFh] ---
1EE0h  20 b0 01 f0 26 86 07 3c 01 74 f6 43 26 c6 07 06 | ...&..<.t.C&...|

; --- [UKLAR] 1EF0h-1EFFh  (fysisk F9EF0h-F9EFFh, 16 B)  nået R=0 P=8  MOV=40% CTRL=0% DB=0% 1B=30% sjelden=10% FF=0% top=10% dist=50% ascii=33% memMOV=50% avgL=2.4 R=0% n=20 [statistik over 1EE0h-1F0Fh] ---
1EF0h  ba 40 02             F9EFh:0000h    P ? MOV DX, 0240
1EF3h  ef                   F9EFh:0003h    P ? OUT DX, AX
1EF4h  4b                   F9EFh:0004h    P ? DEC BX
1EF5h  b0 01                F9EFh:0005h    P ? MOV AL, 01
1EF7h  f0 26 86 07          F9EFh:0007h    P ? LOCK XCHG BYTE [ES:BX], AL
1EFBh  3c 01                F9EFh:000Bh    P ? CMP AL, 01
1EFDh  74 f6                F9EFh:000Dh    P ? JZ 1EF5
1EFFh  43                   F9EFh:000Fh    P ? INC BX

; --- [KODE] 1F00h-1FCFh  (fysisk F9F00h-F9FCFh, 208 B)  nået R=0 P=88  MOV=45% CTRL=0% DB=0% 1B=32% sjelden=5% FF=0% top=10% dist=69% ascii=27% memMOV=40% avgL=2.2 R=0% n=22 [statistik over 1EF0h-1F1Fh] ---
1F00h  26 c6 07 01          F9F0h:0000h    P MOV BYTE [ES:BX], 01
1F04h  ba 40 02             F9F0h:0004h    P MOV DX, 0240
1F07h  ef                   F9F0h:0007h    P OUT DX, AX
1F08h  8b 56 02             F9F0h:0008h    P MOV DX, WORD [BP+02]
1F0Bh  1e                   F9F0h:000Bh    P PUSH DS
1F0Ch  2e a1 02 00          F9F0h:000Ch    P MOV AX, [CS:0002]
1F10h  8e d8                F9F1h:0000h    P MOV DS, AX
1F12h  88 16 20 01          F9F1h:0002h    P MOV BYTE [0120], DL
1F16h  1f                   F9F1h:0006h    P POP DS
1F17h  ba 20 02             F9F1h:0007h    P MOV DX, 0220
1F1Ah  ec                   F9F1h:000Ah    P IN AL, DX
1F1Bh  24 c0                F9F1h:000Bh    P AND AL, C0
1F1Dh  f6 d0                F9F1h:000Dh    P NOT AL
1F1Fh  b1 06                F9F1h:000Fh    P MOV CL, 06
1F21h  d2 e8                F9F2h:0001h    P SHR AL, CL
1F23h  bb 8b 05             F9F2h:0003h    P MOV BX, 058B
1F26h  2e 8a 8f 00 00       F9F2h:0006h    P MOV CL, BYTE [CS:BX+0000]
1F2Bh  3a c8                F9F2h:000Bh    P CMP CL, AL
1F2Dh  74 0a                F9F2h:000Dh    P JZ 1F39
1F2Fh  80 f9 00             F9F2h:000Fh    P CMP CL, 00
1F32h  74 05                F9F3h:0002h    P JZ 1F39
1F34h  83 c3 07             F9F3h:0004h    P ADD BX, +07
1F37h  eb ed                F9F3h:0007h    P JMPS 1F26
1F39h  b9 02 00             F9F3h:0009h    P MOV CX, 0002
1F3Ch  43                   F9F3h:000Ch    P INC BX
1F3Dh  2e 8b 97 00 00       F9F3h:000Dh    P MOV DX, WORD [CS:BX+0000]
1F42h  e8 72 fc             F9F4h:0002h    P CALL 1BB7
1F45h  73 05                F9F4h:0005h    P JNC 1F4C
1F47h  83 c3 02             F9F4h:0007h    P ADD BX, +02
1F4Ah  e2 f1                F9F4h:000Ah    P LOOP 1F3D
1F4Ch  2e 8b 97 00 00       F9F4h:000Ch    P MOV DX, WORD [CS:BX+0000]
1F51h  52                   F9F5h:0001h    P PUSH DX
1F52h  ba 20 00             F9F5h:0002h    P MOV DX, 0020
1F55h  ec                   F9F5h:0005h    P IN AL, DX
1F56h  8b 5e 06             F9F5h:0006h    P MOV BX, WORD [BP+06]
1F59h  f7 c3 00 02          F9F5h:0009h    P TEST BX, 0200
1F5Dh  74 03                F9F5h:000Dh    P JZ 1F62
1F5Fh  e9 03 02             F9F5h:000Fh    P JMPN 2165
1F62h  b8 40 9c             F9F6h:0002h    P MOV AX, 9C40
1F65h  e8 17 04             F9F6h:0005h    P CALL 237F
1F68h  b8 00 f0             F9F6h:0008h    P MOV AX, F000
1F6Bh  8e d8                F9F6h:000Bh    P MOV DS, AX
1F6Dh  bf 04 30             F9F6h:000Dh    P MOV DI, 3004
1F70h  2e a1 00 00          F9F7h:0000h    P MOV AX, [CS:0000]
1F74h  8e c0                F9F7h:0004h    P MOV ES, AX
1F76h  be 5c 06             F9F7h:0006h    P MOV SI, 065C
1F79h  b9 15 00             F9F7h:0009h    P MOV CX, 0015
1F7Ch  32 e4                F9F7h:000Ch    P XOR AH, AH
1F7Eh  26 8a 04             F9F7h:000Eh    P MOV AL, BYTE [ES:SI]
1F81h  89 05                F9F8h:0001h    P MOV WORD [DI], AX
1F83h  46                   F9F8h:0003h    P INC SI
1F84h  47                   F9F8h:0004h    P INC DI
1F85h  47                   F9F8h:0005h    P INC DI
1F86h  e2 f6                F9F8h:0006h    P LOOP 1F7E
1F88h  2e a1 02 00          F9F8h:0008h    P MOV AX, [CS:0002]
1F8Ch  8e d8                F9F8h:000Ch    P MOV DS, AX
1F8Eh  80 3e 20 01 00       F9F8h:000Eh    P CMP BYTE [0120], 00
1F93h  74 03                F9F9h:0003h    P JZ 1F98
1F95h  e9 cd 01             F9F9h:0005h    P JMPN 2165
1F98h  fd                   F9F9h:0008h    P STD
1F99h  b8 aa 55             F9F9h:0009h    P MOV AX, 55AA
1F9Ch  b1 02                F9F9h:000Ch    P MOV CL, 02
1F9Eh  8b 56 00             F9F9h:000Eh    P MOV DX, WORD [BP+00]
1FA1h  8e c2                F9FAh:0001h    P MOV ES, DX
1FA3h  bf ff ff             F9FAh:0003h    P MOV DI, FFFF
1FA6h  4f                   F9FAh:0006h    P DEC DI
1FA7h  bb fe ff             F9FAh:0007h    P MOV BX, FFFE
1FAAh  f7 d0                F9FAh:000Ah    P NOT AX
1FACh  f7 d0                F9FAh:000Ch    P NOT AX
1FAEh  ab                   F9FAh:000Eh    P STOSW
1FAFh  3b fb                F9FAh:000Fh    P CMP DI, BX
1FB1h  74 0c                F9FBh:0001h    P JZ 1FBF
1FB3h  ab                   F9FBh:0003h    P STOSW
1FB4h  3b fb                F9FBh:0004h    P CMP DI, BX
1FB6h  74 25                F9FBh:0006h    P JZ 1FDD
1FB8h  ab                   F9FBh:0008h    P STOSW
1FB9h  3b fb                F9FBh:0009h    P CMP DI, BX
1FBBh  74 3e                F9FBh:000Bh    P JZ 1FFB
1FBDh  eb ed                F9FBh:000Dh    P JMPS 1FAC
1FBFh  8a e8                F9FBh:000Fh    P MOV CH, AL
1FC1h  8c c0                F9FCh:0001h    P MOV AX, ES
1FC3h  3d 00 10             F9FCh:0003h    P CMP AX, 1000
1FC6h  75 03                F9FCh:0006h    P JNZ 1FCB
1FC8h  bb 0a 00             F9FCh:0008h    P MOV BX, 000A
1FCBh  3d 00 00             F9FCh:000Bh    P CMP AX, 0000
1FCEh  74 49                F9FCh:000Eh    P JZ 2019

; --- [DATA] 1FD0h-1FFFh  (fysisk F9FD0h-F9FFFh, 48 B)  nået R=0 P=23  MOV=40% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=21% dist=46% ascii=25% memMOV=0% avgL=2.4 R=0% n=20 [statistik over 1FC0h-1FEFh] ---
1FD0h  2d 00 10 8e c0 8a c5 8a e0 f6 d4 eb d6 8a e8 8c |-...............|
1FE0h  c0 3d 00 10 75 03 bb 0a 00 3d 00 00 74 2b 2d 00 |.=..u....=..t+-.|
1FF0h  10 8e c0 8a c5 8a e0 f6 d4 eb bd 8a e8 8c c0 3d |...............=|

; --- [UKLAR] 2000h-200Fh  (fysisk FA000h-FA00Fh, 16 B)  nået R=0 P=6  MOV=57% CTRL=0% DB=0% 1B=0% sjelden=0% FF=4% top=10% dist=54% ascii=10% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 1FF0h-201Fh] ---
2002h  75 03                FA00h:0002h    P ? JNZ 2007
2004h  bb 0a 00             FA00h:0004h    P ? MOV BX, 000A
2007h  3d 00 00             FA00h:0007h    P ? CMP AX, 0000
200Ah  74 0d                FA00h:000Ah    P ? JZ 2019
200Ch  2d 00 10             FA00h:000Ch    P ? SUB AX, 1000
200Fh  8e c0                FA00h:000Fh    P ? MOV ES, AX

; --- [KODE] 2010h-202Fh  (fysisk FA010h-FA02Fh, 32 B)  nået R=0 P=15  MOV=43% CTRL=0% DB=0% 1B=10% sjelden=0% FF=6% top=10% dist=73% ascii=17% memMOV=0% avgL=2.2 R=0% n=21 [statistik over 2000h-202Fh] ---
2011h  8a c5                FA01h:0001h    P MOV AL, CH
2013h  8a e0                FA01h:0003h    P MOV AH, AL
2015h  f6 d4                FA01h:0005h    P NOT AH
2017h  eb a4                FA01h:0007h    P JMPS 1FBD
2019h  bb fe ff             FA01h:0009h    P MOV BX, FFFE
201Ch  8e da                FA01h:000Ch    P MOV DS, DX
201Eh  be ff ff             FA01h:000Eh    P MOV SI, FFFF
2021h  b8 aa 55             FA02h:0001h    P MOV AX, 55AA
2024h  4e                   FA02h:0004h    P DEC SI
2025h  80 f9 02             FA02h:0005h    P CMP CL, 02
2028h  74 02                FA02h:0008h    P JZ 202C
202Ah  f7 d0                FA02h:000Ah    P NOT AX
202Ch  8b d0                FA02h:000Ch    P MOV DX, AX
202Eh  ad                   FA02h:000Eh    P LODSW
202Fh  3b c2                FA02h:000Fh    P CMP AX, DX

; --- [UKLAR] 2030h-204Fh  (fysisk FA030h-FA04Fh, 32 B)  nået R=0 P=17  MOV=12% CTRL=0% DB=0% 1B=16% sjelden=0% FF=2% top=12% dist=60% ascii=44% memMOV=0% avgL=2.0 R=0% n=25 [statistik over 2020h-204Fh] ---
2031h  75 6b                FA03h:0001h    P ? JNZ 209E
2033h  3b f3                FA03h:0003h    P ? CMP SI, BX
2035h  74 16                FA03h:0005h    P ? JZ 204D
2037h  ad                   FA03h:0007h    P ? LODSW
2038h  3b c2                FA03h:0008h    P ? CMP AX, DX
203Ah  75 62                FA03h:000Ah    P ? JNZ 209E
203Ch  3b f3                FA03h:000Ch    P ? CMP SI, BX
203Eh  74 23                FA03h:000Eh    P ? JZ 2063
2040h  ad                   FA04h:0000h    P ? LODSW
2041h  3b c2                FA04h:0001h    P ? CMP AX, DX
2043h  75 59                FA04h:0003h    P ? JNZ 209E
2045h  3b f3                FA04h:0005h    P ? CMP SI, BX
2047h  74 30                FA04h:0007h    P ? JZ 2079
2049h  f7 d2                FA04h:0009h    P ? NOT DX
204Bh  eb e1                FA04h:000Bh    P ? JMPS 202E
204Dh  8c d8                FA04h:000Dh    P ? MOV AX, DS
204Fh  3d 00 10             FA04h:000Fh    P ? CMP AX, 1000

; --- [DATA] 2050h-207Fh  (fysisk FA050h-FA07Fh, 48 B)  nået R=0 P=19  MOV=24% CTRL=0% DB=0% 1B=5% sjelden=0% FF=0% top=19% dist=50% ascii=31% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 2040h-206Fh] ---
2050h  00 10 75 03 bb 0a 00 3d 00 00 74 33 2d 00 10 8e |..u....=..t3-...|
2060h  d8 eb d4 8c d8 3d 00 10 75 03 bb 0a 00 3d 00 00 |.....=..u....=..|
2070h  74 1d 2d 00 10 8e d8 eb c7 8c d8 3d 00 10 75 03 |t.-........=..u.|

; --- [UKLAR] 2080h-209Fh  (fysisk FA080h-FA09Fh, 32 B)  nået R=0 P=16  MOV=24% CTRL=0% DB=0% 1B=10% sjelden=0% FF=2% top=17% dist=62% ascii=23% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 2070h-209Fh] ---
2080h  bb 0a 00             FA08h:0000h    P ? MOV BX, 000A
2083h  3d 00 00             FA08h:0003h    P ? CMP AX, 0000
2086h  74 07                FA08h:0006h    P ? JZ 208F
2088h  2d 00 10             FA08h:0008h    P ? SUB AX, 1000
208Bh  8e d8                FA08h:000Bh    P ? MOV DS, AX
208Dh  eb ba                FA08h:000Dh    P ? JMPS 2049
208Fh  fe c9                FA08h:000Fh    P ? DEC CL
2091h  80 f9 00             FA09h:0001h    P ? CMP CL, 00
2094h  74 0c                FA09h:0004h    P ? JZ 20A2
2096h  b8 aa 55             FA09h:0006h    P ? MOV AX, 55AA
2099h  f7 d0                FA09h:0009h    P ? NOT AX
209Bh  e9 00 ff             FA09h:000Bh    P ? JMPN 1F9E
209Eh  46                   FA09h:000Eh    P ? INC SI
209Fh  46                   FA09h:000Fh    P ? INC SI

; --- [KODE] 20A0h-22EFh  (fysisk FA0A0h-FA2EFh, 592 B)  nået R=0 P=129  MOV=35% CTRL=4% DB=0% 1B=30% sjelden=0% FF=2% top=15% dist=79% ascii=19% memMOV=25% avgL=2.1 R=0% n=23 [statistik over 2090h-20BFh] ---
20A0h  eb 05                FA0Ah:0000h    P JMPS 20A7
20A2h  b0 00                FA0Ah:0002h    P MOV AL, 00
20A4h  e9 b3 00             FA0Ah:0004h    P JMPN 215A
20A7h  50                   FA0Ah:0007h    P PUSH AX
20A8h  52                   FA0Ah:0008h    P PUSH DX
20A9h  56                   FA0Ah:0009h    P PUSH SI
20AAh  1e                   FA0Ah:000Ah    P PUSH DS
20ABh  2e a1 00 00          FA0Ah:000Bh    P MOV AX, [CS:0000]
20AFh  8e d8                FA0Ah:000Fh    P MOV DS, AX
20B1h  bb a6 04             FA0Bh:0001h    P MOV BX, 04A6
20B4h  b9 11 00             FA0Bh:0004h    P MOV CX, 0011
20B7h  8a 07                FA0Bh:0007h    P MOV AL, BYTE [BX]
20B9h  e8 87 f7             FA0Bh:0009h    P CALL 1843
20BCh  43                   FA0Bh:000Ch    P INC BX
20BDh  e2 f8                FA0Bh:000Dh    P LOOP 20B7
20BFh  bb a0 06             FA0Bh:000Fh    P MOV BX, 06A0
20C2h  b9 08 00             FA0Ch:0002h    P MOV CX, 0008
20C5h  8a 07                FA0Ch:0005h    P MOV AL, BYTE [BX]
20C7h  e8 79 f7             FA0Ch:0007h    P CALL 1843
20CAh  43                   FA0Ch:000Ah    P INC BX
20CBh  e2 f8                FA0Ch:000Bh    P LOOP 20C5
20CDh  59                   FA0Ch:000Dh    P POP CX
20CEh  2e a1 02 00          FA0Ch:000Eh    P MOV AX, [CS:0002]
20D2h  8e d8                FA0Dh:0002h    P MOV DS, AX
20D4h  89 0e 27 01          FA0Dh:0004h    P MOV WORD [0127], CX
20D8h  2e a1 00 00          FA0Dh:0008h    P MOV AX, [CS:0000]
20DCh  8e d8                FA0Dh:000Ch    P MOV DS, AX
20DEh  bf d4 0a             FA0Dh:000Eh    P MOV DI, 0AD4
20E1h  e9 0e f7             FA0Eh:0001h    P JMPN 17F2
20E4h  b0 3a e8 5a f7 59 2e a1 02 00 8e d8 89 0e 21 01 ? |.:.Z.Y........!.|
20F4h  2e a1 00 00 8e d8 bf f0 0a e9 f2 f6 bb a8 06 b9 ? |................|
2104h  08 00 8a 07 e8 38 f7 43 e2 f8 59 2e a1 02 00 8e ? |.....8.C..Y.....|
2114h  d8 89 0e 23 01 2e a1 00 00 8e d8 bf 15 0b e9 cd ? |...#............|
2124h  f6 bb b0 06 b9 08 00 8a 07 e8 13 f7 43 e2 f8 59 ? |............C..Y|
2134h  2e a1 02 00 8e d8 89 0e 25 01 2e a1 00 00 8e d8 ? |........%.......|
2144h  bf 3a 0b e9 a8 f6 bb 90 06 b9 02 00 8a 07 e8 ee ? |.:..............|
2154h  f6 43 e2 f8 b0 02                               ? |.C....|
215Ah  50                   FA15h:000Ah    P PUSH AX
215Bh  2e a1 02 00          FA15h:000Bh    P MOV AX, [CS:0002]
215Fh  8e d8                FA15h:000Fh    P MOV DS, AX
2161h  58                   FA16h:0001h    P POP AX
2162h  a2 20 01             FA16h:0002h    P MOV [0120], AL
2165h  2e a1 02 00          FA16h:0005h    P MOV AX, [CS:0002]
2169h  8e d8                FA16h:0009h    P MOV DS, AX
216Bh  8b 46 00             FA16h:000Bh    P MOV AX, WORD [BP+00]
216Eh  b1 0c                FA16h:000Eh    P MOV CL, 0C
2170h  d3 e8                FA17h:0000h    P SHR AX, CL
2172h  40                   FA17h:0002h    P INC AX
2173h  bb 50 00             FA17h:0003h    P MOV BX, 0050
2176h  89 47 02             FA17h:0006h    P MOV WORD [BX+02], AX
2179h  8b 46 04             FA17h:0009h    P MOV AX, WORD [BP+04]
217Ch  a3 30 01             FA17h:000Ch    P MOV [0130], AX
217Fh  8b 46 06             FA17h:000Fh    P MOV AX, WORD [BP+06]
2182h  a3 2d 01             FA18h:0002h    P MOV [012D], AX
2185h  e9 10 02             FA18h:0005h    P JMPN 2398
2188h  50                   FA18h:0008h    P PUSH AX
2189h  52                   FA18h:0009h    P PUSH DX
218Ah  ba 36 00             FA18h:000Ah    P MOV DX, 0036
218Dh  b0 28                FA18h:000Dh    P MOV AL, 28
218Fh  ee                   FA18h:000Fh    P OUT DX, AL
2190h  e8 e9 00             FA19h:0000h    P CALL 227C
2193h  5a                   FA19h:0003h    P POP DX
2194h  58                   FA19h:0004h    P POP AX
2195h  cf                   FA19h:0005h    P IRET
2196h  50 52 ba 36 00 b0 10 ee e8 db 00 5a 58 cf 50 52 ? |PR.6.......ZX.PR|
21A6h  ba 32 00 ec ec ba 36 00 eb 0a 50 52 ba 30 00 ec ? |.2....6...PR.0..|
21B6h  ec ba 34 00 b0 01 ee ec b0 30 ee e8 b8 00 5a 58 ? |..4......0....ZX|
21C6h  cf 50 52 ba 34 00 b0 28 ee e8 aa 00             ? |.PR.4..(....|
21D2h  c6 06 20 01 05       FA1Dh:0002h    P MOV BYTE [0120], 05
21D7h  a3 21 01             FA1Dh:0007h    P MOV [0121], AX
21DAh  5a                   FA1Dh:000Ah    P POP DX
21DBh  58                   FA1Dh:000Bh    P POP AX
21DCh  cf                   FA1Dh:000Ch    P IRET
21DDh  50 52 ba 34 00 b0 10 ee e8 94 00 5a 58          ? |PR.4.......ZX|
21EAh  cf                   FA1Eh:000Ah    P IRET
21EBh  50 52 ba 30 00 ed e8 88 00 5a 58 cf 50 53 52 56 ? |PR.0.....ZX.PSRV|
21FBh  06 1e 2e a1 02 00 8e d8 a1 3c 01 8e c0 bb 00 20 ? |.........<..... |
220Bh  b0 01 f0 26 86 07 3c 01 74 f6 43 26 c6 07 08 ba ? |...&..<.t.C&....|
221Bh  40 02 ef 4b be 14 00 26 8b 00 a9 64 00 75 09 a1 ? |@..K...&...d.u..|
222Bh  35 01 40 a3 35 01 eb 08 a3 25 01 c6 06 20 01 10 ? |5.@.5....%... ..|
223Bh  ba 30 02 ef e8 57 00 a3 39 01 1f 07 5e 5a 5b 58 ? |.0...W..9...^Z[X|
224Bh  cf c6 06 20 01 08 cf 50 e8 43 00 58 cf 50 51 b9 ? |... ...P.C.X.PQ.|
225Bh  02 00 b8 e8 03 e8 11 f9 b8 50 c3 e8 16 01 e2 f2 ? |.........P......|
226Bh  59 58 cf 50 e8 27 00 a3 21 01 c6 06 20 01 05 58 ? |YX.P.'..!... ..X|
227Bh  cf                                              ? |.|
227Ch  52                   FA27h:000Ch    P PUSH DX
227Dh  ba 36 00             FA27h:000Dh    P MOV DX, 0036
2280h  b0 02                FA28h:0000h    P MOV AL, 02
2282h  ee                   FA28h:0002h    P OUT DX, AL
2283h  b4 40                FA28h:0003h    P MOV AH, 40
2285h  ec                   FA28h:0005h    P IN AL, DX
2286h  24 07                FA28h:0006h    P AND AL, 07
2288h  02 c4                FA28h:0008h    P ADD AL, AH
228Ah  32 e4                FA28h:000Ah    P XOR AH, AH
228Ch  50                   FA28h:000Ch    P PUSH AX
228Dh  ba 34 00             FA28h:000Dh    P MOV DX, 0034
2290h  b0 38                FA29h:0000h    P MOV AL, 38
2292h  ee                   FA29h:0002h    P OUT DX, AL
2293h  e8 03 00             FA29h:0003h    P CALL 2299
2296h  58                   FA29h:0006h    P POP AX
2297h  5a                   FA29h:0007h    P POP DX
2298h  c3                   FA29h:0008h    P RETN
2299h  51                   FA29h:0009h    P PUSH CX
229Ah  52                   FA29h:000Ah    P PUSH DX
229Bh  ba 00 00             FA29h:000Bh    P MOV DX, 0000
229Eh  b0 0b                FA29h:000Eh    P MOV AL, 0B
22A0h  ee                   FA2Ah:0000h    P OUT DX, AL
22A1h  ec                   FA2Ah:0001h    P IN AL, DX
22A2h  b4 ff                FA2Ah:0002h    P MOV AH, FF
22A4h  fe c4                FA2Ah:0004h    P INC AH
22A6h  80 fc 08             FA2Ah:0006h    P CMP AH, 08
22A9h  74 10                FA2Ah:0009h    P JZ 22BB
22ABh  d0 e8                FA2Ah:000Bh    P SHR AL, 1
22ADh  73 f5                FA2Ah:000Dh    P JNC 22A4
22AFh  b5 00                FA2Ah:000Fh    P MOV CH, 00
22B1h  8a cc                FA2Bh:0001h    P MOV CL, AH
22B3h  80 c1 20             FA2Bh:0003h    P ADD CL, 20
22B6h  b0 20                FA2Bh:0006h    P MOV AL, 20
22B8h  ee                   FA2Bh:0008h    P OUT DX, AL
22B9h  eb 18                FA2Bh:0009h    P JMPS 22D3
22BBh  ba 2c ff             FA2Bh:000Bh    P MOV DX, FF2C
22BEh  ed                   FA2Bh:000Eh    P IN AX, DX
22BFh  b4 ff                FA2Bh:000Fh    P MOV AH, FF
22C1h  fe c4                FA2Ch:0001h    P INC AH
22C3h  80 fc 08             FA2Ch:0003h    P CMP AH, 08
22C6h  74 04                FA2Ch:0006h    P JZ 22CC
22C8h  d0 e8                FA2Ch:0008h    P SHR AL, 1
22CAh  73 f5                FA2Ch:000Ah    P JNC 22C1
22CCh  b5 00                FA2Ch:000Ch    P MOV CH, 00
22CEh  8a cc                FA2Ch:000Eh    P MOV CL, AH
22D0h  80 c1 08             FA2Dh:0000h    P ADD CL, 08
22D3h  ba 22 ff             FA2Dh:0003h    P MOV DX, FF22
22D6h  b8 00 80             FA2Dh:0006h    P MOV AX, 8000
22D9h  ef                   FA2Dh:0009h    P OUT DX, AX
22DAh  5a                   FA2Dh:000Ah    P POP DX
22DBh  8b c1                FA2Dh:000Bh    P MOV AX, CX
22DDh  59                   FA2Dh:000Dh    P POP CX
22DEh  c3                   FA2Dh:000Eh    P RETN
22DFh  50                   FA2Dh:000Fh    P PUSH AX
22E0h  51                   FA2Eh:0000h    P PUSH CX
22E1h  56                   FA2Eh:0001h    P PUSH SI
22E2h  57                   FA2Eh:0002h    P PUSH DI
22E3h  1e                   FA2Eh:0003h    P PUSH DS
22E4h  06                   FA2Eh:0004h    P PUSH ES
22E5h  2e a1 00 00          FA2Eh:0005h    P MOV AX, [CS:0000]
22E9h  8e d8                FA2Eh:0009h    P MOV DS, AX
22EBh  fc                   FA2Eh:000Bh    P CLD
22ECh  be 05 05             FA2Eh:000Ch    P MOV SI, 0505
22EFh  bf 00 00             FA2Eh:000Fh    P MOV DI, 0000

; --- [DATA] 22F0h-230Fh  (fysisk FA2F0h-FA30Fh, 32 B)  nået R=0 P=12  MOV=55% CTRL=0% DB=0% 1B=27% sjelden=0% FF=0% top=21% dist=52% ascii=19% memMOV=8% avgL=2.2 R=0% n=22 [statistik over 22E0h-230Fh] ---
22F0h  00 00 8e c7 b9 50 00 eb 00 f3 a4 be 55 05 bf 80 |.....P......U...|
2300h  00 b9 20 00 eb 00 f3 a4 be 75 05 bf 00 01 b9 20 |.. ......u..... |

; --- [KODE] 2310h-231Fh  (fysisk FA310h-FA31Fh, 16 B)  nået R=0 P=13  MOV=25% CTRL=7% DB=0% 1B=54% sjelden=0% FF=0% top=15% dist=67% ascii=25% memMOV=14% avgL=1.7 R=0% n=28 [statistik over 2300h-232Fh] ---
2311h  eb 00                FA31h:0001h    P JMPS 2313
2313h  f3 a4                FA31h:0003h    P REP MOVSB
2315h  07                   FA31h:0005h    P POP ES
2316h  1f                   FA31h:0006h    P POP DS
2317h  5f                   FA31h:0007h    P POP DI
2318h  5e                   FA31h:0008h    P POP SI
2319h  59                   FA31h:0009h    P POP CX
231Ah  58                   FA31h:000Ah    P POP AX
231Bh  c3                   FA31h:000Bh    P RETN
231Ch  06                   FA31h:000Ch    P PUSH ES
231Dh  57                   FA31h:000Dh    P PUSH DI
231Eh  fc                   FA31h:000Eh    P CLD
231Fh  8b f8                FA31h:000Fh    P MOV DI, AX

; --- [UKLAR] 2320h-233Fh  (fysisk FA320h-FA33Fh, 32 B)  nået R=0 P=18  MOV=19% CTRL=6% DB=0% 1B=61% sjelden=0% FF=0% top=8% dist=52% ascii=27% memMOV=33% avgL=1.5 R=0% n=31 [statistik over 2310h-233Fh] ---
2321h  2e a1 02 00          FA32h:0001h    P ? MOV AX, [CS:0002]
2325h  8e c0                FA32h:0005h    P ? MOV ES, AX
2327h  33 c0                FA32h:0007h    P ? XOR AX, AX
2329h  ab                   FA32h:0009h    P ? STOSW
232Ah  40                   FA32h:000Ah    P ? INC AX
232Bh  e2 fc                FA32h:000Bh    P ? LOOP 2329
232Dh  5f                   FA32h:000Dh    P ? POP DI
232Eh  07                   FA32h:000Eh    P ? POP ES
232Fh  c3                   FA32h:000Fh    P ? RETN
2330h  06                   FA33h:0000h    P ? PUSH ES
2331h  57                   FA33h:0001h    P ? PUSH DI
2332h  fc                   FA33h:0002h    P ? CLD
2333h  8b f8                FA33h:0003h    P ? MOV DI, AX
2335h  2e a1 02 00          FA33h:0005h    P ? MOV AX, [CS:0002]
2339h  8e c0                FA33h:0009h    P ? MOV ES, AX
233Bh  33 c0                FA33h:000Bh    P ? XOR AX, AX
233Dh  f3 ab                FA33h:000Dh    P ? REP STOSW
233Fh  5f                   FA33h:000Fh    P ? POP DI

; --- [KODE] 2340h-23AFh  (fysisk FA340h-FA3AFh, 112 B)  nået R=0 P=54  MOV=36% CTRL=4% DB=0% 1B=40% sjelden=0% FF=0% top=10% dist=62% ascii=21% memMOV=22% avgL=2.0 R=0% n=25 [statistik over 2330h-235Fh] ---
2340h  07                   FA34h:0000h    P POP ES
2341h  c3                   FA34h:0001h    P RETN
2342h  57                   FA34h:0002h    P PUSH DI
2343h  56                   FA34h:0003h    P PUSH SI
2344h  8b f0                FA34h:0004h    P MOV SI, AX
2346h  8b fb                FA34h:0006h    P MOV DI, BX
2348h  06                   FA34h:0008h    P PUSH ES
2349h  b0 00                FA34h:0009h    P MOV AL, 00
234Bh  f7 06 2d 01 00 04    FA34h:000Bh    P TEST WORD [012D], 0400
2351h  75 28                FA35h:0001h    P JNZ 237B
2353h  2e a1 02 00          FA35h:0003h    P MOV AX, [CS:0002]
2357h  8e c0                FA35h:0007h    P MOV ES, AX
2359h  fc                   FA35h:0009h    P CLD
235Ah  f3 a7                FA35h:000Ah    P REP CMPSW
235Ch  b0 00                FA35h:000Ch    P MOV AL, 00
235Eh  83 f9 00             FA35h:000Eh    P CMP CX, +00
2361h  74 18                FA36h:0001h    P JZ 237B
2363h  83 ef 02             FA36h:0003h    P SUB DI, +02
2366h  83 ee 02             FA36h:0006h    P SUB SI, +02
2369h  8b 05                FA36h:0009h    P MOV AX, WORD [DI]
236Bh  a3 25 01             FA36h:000Bh    P MOV [0125], AX
236Eh  8b 04                FA36h:000Eh    P MOV AX, WORD [SI]
2370h  a3 23 01             FA37h:0000h    P MOV [0123], AX
2373h  2b fb                FA37h:0003h    P SUB DI, BX
2375h  89 3e 21 01          FA37h:0005h    P MOV WORD [0121], DI
2379h  b0 ff                FA37h:0009h    P MOV AL, FF
237Bh  07                   FA37h:000Bh    P POP ES
237Ch  5e                   FA37h:000Ch    P POP SI
237Dh  5f                   FA37h:000Dh    P POP DI
237Eh  c3                   FA37h:000Eh    P RETN
237Fh  51                   FA37h:000Fh    P PUSH CX
2380h  b1 f0                FA38h:0000h    P MOV CL, F0
2382h  d2 e9                FA38h:0002h    P SHR CL, CL
2384h  48                   FA38h:0004h    P DEC AX
2385h  75 f9                FA38h:0005h    P JNZ 2380
2387h  59                   FA38h:0007h    P POP CX
2388h  c3                   FA38h:0008h    P RETN
2389h  c7 06 35 01 00 00    FA38h:0009h    P MOV WORD [0135], 0000
238Fh  fb                   FA38h:000Fh    P STI
2390h  3b 06 35 01          FA39h:0000h    P CMP AX, WORD [0135]
2394h  77 fa                FA39h:0004h    P JA 2390
2396h  fa                   FA39h:0006h    P CLI
2397h  c3                   FA39h:0007h    P RETN
2398h  fa                   FA39h:0008h    P CLI
2399h  b8 00 10             FA39h:0009h    P MOV AX, 1000
239Ch  8e d0                FA39h:000Ch    P MOV SS, AX
239Eh  bc 20 03             FA39h:000Eh    P MOV SP, 0320
23A1h  8b ec                FA3Ah:0001h    P MOV BP, SP
23A3h  2e a1 02 00          FA3Ah:0003h    P MOV AX, [CS:0002]
23A7h  8e d8                FA3Ah:0007h    P MOV DS, AX
23A9h  a1 52 00             FA3Ah:0009h    P MOV AX, [0052]
23ACh  48                   FA3Ah:000Ch    P DEC AX
23ADh  b1 0c                FA3Ah:000Dh    P MOV CL, 0C
23AFh  d3 e0                FA3Ah:000Fh    P SHL AX, CL

; --- [UKLAR] 23B0h-23CFh  (fysisk FA3B0h-FA3CFh, 32 B)  nået R=0 P=13  MOV=75% CTRL=0% DB=0% 1B=10% sjelden=0% FF=0% top=17% dist=60% ascii=17% memMOV=27% avgL=2.4 R=0% n=20 [statistik over 23A0h-23CFh] ---
23B1h  a3 3c 01             FA3Bh:0001h    P ? MOV [013C], AX
23B4h  a1 3c 01             FA3Bh:0004h    P ? MOV AX, [013C]
23B7h  8e c0                FA3Bh:0007h    P ? MOV ES, AX
23B9h  b8 00 f0             FA3Bh:0009h    P ? MOV AX, F000
23BCh  8e d8                FA3Bh:000Ch    P ? MOV DS, AX
23BEh  be 00 20             FA3Bh:000Eh    P ? MOV SI, 2000
23C1h  bf 00 20             FA3Ch:0001h    P ? MOV DI, 2000
23C4h  b9 00 20             FA3Ch:0004h    P ? MOV CX, 2000
23C7h  fc                   FA3Ch:0007h    P ? CLD
23C8h  eb 00                FA3Ch:0008h    P ? JMPS 23CA
23CAh  f3 a5                FA3Ch:000Ah    P ? REP MOVSW
23CCh  b8 00 f0             FA3Ch:000Ch    P ? MOV AX, F000
23CFh  8e c0                FA3Ch:000Fh    P ? MOV ES, AX

; --- [DATA] 23D0h-23DFh  (fysisk FA3D0h-FA3DFh, 16 B)  nået R=0 P=6  MOV=63% CTRL=0% DB=0% 1B=11% sjelden=5% FF=0% top=17% dist=58% ascii=21% memMOV=8% avgL=2.6 R=0% n=19 [statistik over 23C0h-23EFh] ---
23D0h  c0 bb 00 20 b0 01 f0 26 86 07 3c 01 74 f6 26 c6 |... ...&..<.t.&.|

; --- [UKLAR] 23E0h-23EFh  (fysisk FA3E0h-FA3EFh, 16 B)  nået R=0 P=6  MOV=63% CTRL=0% DB=0% 1B=16% sjelden=5% FF=0% top=10% dist=69% ascii=27% memMOV=33% avgL=2.6 R=0% n=19 [statistik over 23D0h-23FFh] ---
23E3h  ba 40 02             FA3Eh:0003h    P ? MOV DX, 0240
23E6h  ef                   FA3Eh:0006h    P ? OUT DX, AX
23E7h  b8 00 f0             FA3Eh:0007h    P ? MOV AX, F000
23EAh  8e c0                FA3Eh:000Ah    P ? MOV ES, AX
23ECh  bf 00 00             FA3Eh:000Ch    P ? MOV DI, 0000
23EFh  b9 00 10             FA3Eh:000Fh    P ? MOV CX, 1000

; --- [KODE] 23F0h-257Fh  (fysisk FA3F0h-FA57Fh, 400 B)  nået R=0 P=147  MOV=74% CTRL=0% DB=0% 1B=21% sjelden=0% FF=0% top=15% dist=67% ascii=23% memMOV=36% avgL=2.4 R=0% n=19 [statistik over 23E0h-240Fh] ---
23F2h  26 8b 05             FA3Fh:0002h    P MOV AX, WORD [ES:DI]
23F5h  b0 3f                FA3Fh:0005h    P MOV AL, 3F
23F7h  26 89 05             FA3Fh:0007h    P MOV WORD [ES:DI], AX
23FAh  47                   FA3Fh:000Ah    P INC DI
23FBh  47                   FA3Fh:000Bh    P INC DI
23FCh  e2 f4                FA3Fh:000Ch    P LOOP 23F2
23FEh  2e a1 02 00          FA3Fh:000Eh    P MOV AX, [CS:0002]
2402h  8e d8                FA40h:0002h    P MOV DS, AX
2404h  a1 52 00             FA40h:0004h    P MOV AX, [0052]
2407h  48                   FA40h:0007h    P DEC AX
2408h  8b 1e 3c 01          FA40h:0008h    P MOV BX, WORD [013C]
240Ch  8e db                FA40h:000Ch    P MOV DS, BX
240Eh  bb 00 20             FA40h:000Eh    P MOV BX, 2000
2411h  89 47 08             FA41h:0001h    P MOV WORD [BX+08], AX
2414h  89 47 0c             FA41h:0004h    P MOV WORD [BX+0C], AX
2417h  89 47 10             FA41h:0007h    P MOV WORD [BX+10], AX
241Ah  89 47 20             FA41h:000Ah    P MOV WORD [BX+20], AX
241Dh  89 47 24             FA41h:000Dh    P MOV WORD [BX+24], AX
2420h  83 c3 54             FA42h:0000h    P ADD BX, +54
2423h  89 47 02             FA42h:0003h    P MOV WORD [BX+02], AX
2426h  89 47 06             FA42h:0006h    P MOV WORD [BX+06], AX
2429h  bb 00 20             FA42h:0009h    P MOV BX, 2000
242Ch  26 89 47 10          FA42h:000Ch    P MOV WORD [ES:BX+10], AX
2430h  b0 01                FA43h:0000h    P MOV AL, 01
2432h  f0 26 86 07          FA43h:0002h    P LOCK XCHG BYTE [ES:BX], AL
2436h  3c 01                FA43h:0006h    P CMP AL, 01
2438h  74 f6                FA43h:0008h    P JZ 2430
243Ah  26 c6 47 01 05       FA43h:000Ah    P MOV BYTE [ES:BX+01], 05
243Fh  ba 40 02             FA43h:000Fh    P MOV DX, 0240
2442h  ef                   FA44h:0002h    P OUT DX, AX
2443h  2e a1 02 00          FA44h:0003h    P MOV AX, [CS:0002]
2447h  8e d8                FA44h:0007h    P MOV DS, AX
2449h  a1 3c 01             FA44h:0009h    P MOV AX, [013C]
244Ch  8e c0                FA44h:000Ch    P MOV ES, AX
244Eh  b0 01                FA44h:000Eh    P MOV AL, 01
2450h  f0 26 86 07          FA45h:0000h    P LOCK XCHG BYTE [ES:BX], AL
2454h  3c 01                FA45h:0004h    P CMP AL, 01
2456h  74 f6                FA45h:0006h    P JZ 244E
2458h  26 c6 47 01 01       FA45h:0008h    P MOV BYTE [ES:BX+01], 01
245Dh  ba 40 02             FA45h:000Dh    P MOV DX, 0240
2460h  ef                   FA46h:0000h    P OUT DX, AX
2461h  ba 34 00             FA46h:0001h    P MOV DX, 0034
2464h  b0 10                FA46h:0004h    P MOV AL, 10
2466h  ee                   FA46h:0006h    P OUT DX, AL
2467h  ec                   FA46h:0007h    P IN AL, DX
2468h  e8 11 fe             FA46h:0008h    P CALL 227C
246Bh  2e a1 02 00          FA46h:000Bh    P MOV AX, [CS:0002]
246Fh  8e d8                FA46h:000Fh    P MOV DS, AX
2471h  2e a1 00 00          FA47h:0001h    P MOV AX, [CS:0000]
2475h  8e c0                FA47h:0005h    P MOV ES, AX
2477h  e8 65 fe             FA47h:0007h    P CALL 22DF
247Ah  e8 4f 05             FA47h:000Ah    P CALL 29CC
247Dh  c6 06 2f 01 00       FA47h:000Dh    P MOV BYTE [012F], 00
2482h  c6 06 32 01 00       FA48h:0002h    P MOV BYTE [0132], 00
2487h  c6 06 65 00 aa       FA48h:0007h    P MOV BYTE [0065], AA
248Ch  c6 06 66 00 ff       FA48h:000Ch    P MOV BYTE [0066], FF
2491h  c6 06 3b 01 00       FA49h:0001h    P MOV BYTE [013B], 00
2496h  f7 06 2d 01 00 02    FA49h:0006h    P TEST WORD [012D], 0200
249Ch  75 57                FA49h:000Ch    P JNZ 24F5
249Eh  b0 00                FA49h:000Eh    P MOV AL, 00
24A0h  b4 18                FA4Ah:0000h    P MOV AH, 18
24A2h  e8 99 f4             FA4Ah:0002h    P CALL 193E
24A5h  b8 71 06             FA4Ah:0005h    P MOV AX, 0671
24A8h  b9 ff ff             FA4Ah:0008h    P MOV CX, FFFF
24ABh  e8 ab f5             FA4Ah:000Bh    P CALL 1A59
24AEh  b8 b9 04             FA4Ah:000Eh    P MOV AX, 04B9
24B1h  b9 0d 00             FA4Bh:0001h    P MOV CX, 000D
24B4h  e8 a2 f5             FA4Bh:0004h    P CALL 1A59
24B7h  e8 ca f3             FA4Bh:0007h    P CALL 1884
24BAh  e8 8f 06             FA4Bh:000Ah    P CALL 2B4C
24BDh  b8 00 04             FA4Bh:000Dh    P MOV AX, 0400
24C0h  b9 00 10             FA4Ch:0000h    P MOV CX, 1000
24C3h  e8 56 fe             FA4Ch:0003h    P CALL 231C
24C6h  e8 7e 07             FA4Ch:0006h    P CALL 2C47
24C9h  b8 06 00             FA4Ch:0009h    P MOV AX, 0006
24CCh  e8 ba fe             FA4Ch:000Ch    P CALL 2389
24CFh  c6 06 20 01 00       FA4Ch:000Fh    P MOV BYTE [0120], 00
24D4h  fb                   FA4Dh:0004h    P STI
24D5h  90                   FA4Dh:0005h    P NOP
24D6h  fa                   FA4Dh:0006h    P CLI
24D7h  a1 2d 01             FA4Dh:0007h    P MOV AX, [012D]
24DAh  a9 00 40             FA4Dh:000Ah    P TEST AX, 4000
24DDh  75 2e                FA4Dh:000Dh    P JNZ 250D
24DFh  fe c0                FA4Dh:000Fh    P INC AL
24E1h  3c 0b                FA4Eh:0001h    P CMP AL, 0B
24E3h  72 28                FA4Eh:0003h    P JC 250D
24E5h  a9 00 10             FA4Eh:0005h    P TEST AX, 1000
24E8h  75 0b                FA4Eh:0008h    P JNZ 24F5
24EAh  ba 0f 00             FA4Eh:000Ah    P MOV DX, 000F
24EDh  3a c2                FA4Eh:000Dh    P CMP AL, DL
24EFh  72 1c                FA4Eh:000Fh    P JC 250D
24F1h  32 c0                FA4Fh:0001h    P XOR AL, AL
24F3h  eb 18                FA4Fh:0003h    P JMPS 250D
24F5h  b8 06 00             FA4Fh:0005h    P MOV AX, 0006
24F8h  e8 8e fe             FA4Fh:0008h    P CALL 2389
24FBh  b8 00 90             FA4Fh:000Bh    P MOV AX, 9000
24FEh  0d 00 01             FA4Fh:000Eh    P OR AX, 0100
2501h  a3 2d 01             FA50h:0001h    P MOV [012D], AX
2504h  e8 7d f3             FA50h:0004h    P CALL 1884
2507h  e8 24 07             FA50h:0007h    P CALL 2C2E
250Ah  e9 95 15             FA50h:000Ah    P JMPN 3AA2
250Dh  a3 2d 01             FA50h:000Dh    P MOV [012D], AX
2510h  e8 e7 03             FA51h:0000h    P CALL 28FA
2513h  e8 58 07             FA51h:0003h    P CALL 2C6E
2516h  e8 33 06             FA51h:0006h    P CALL 2B4C
2519h  eb b9                FA51h:0009h    P JMPS 24D4
251Bh  30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46 ? |0123456789ABCDEF|
252Bh  53                   FA52h:000Bh    P PUSH BX
252Ch  51                   FA52h:000Ch    P PUSH CX
252Dh  52                   FA52h:000Dh    P PUSH DX
252Eh  56                   FA52h:000Eh    P PUSH SI
252Fh  bf ff ff             FA52h:000Fh    P MOV DI, FFFF
2532h  b5 04                FA53h:0002h    P MOV CH, 04
2534h  b1 04                FA53h:0004h    P MOV CL, 04
2536h  ba 00 00             FA53h:0006h    P MOV DX, 0000
2539h  bb 0b 0f             FA53h:0009h    P MOV BX, 0F0B
253Ch  52                   FA53h:000Ch    P PUSH DX
253Dh  e8 36 f5             FA53h:000Dh    P CALL 1A76
2540h  be 00 00             FA54h:0000h    P MOV SI, 0000
2543h  b2 00                FA54h:0003h    P MOV DL, 00
2545h  3c 58                FA54h:0005h    P CMP AL, 58
2547h  75 0e                FA54h:0007h    P JNZ 2557
2549h  5a                   FA54h:0009h    P POP DX
254Ah  d3 ea                FA54h:000Ah    P SHR DX, CL
254Ch  81 e2 f0 ff          FA54h:000Ch    P AND DX, FFF0
2550h  fe c5                FA55h:0000h    P INC CH
2552h  e8 08 f4             FA55h:0002h    P CALL 195D
2555h  eb e5                FA55h:0005h    P JMPS 253C
2557h  2e 8a b0 00 00       FA55h:0007h    P MOV DH, BYTE [CS:BX+SI+0000]
255Ch  3a c6                FA55h:000Ch    P CMP AL, DH
255Eh  74 1b                FA55h:000Eh    P JZ 257B
2560h  46                   FA56h:0000h    P INC SI
2561h  fe c2                FA56h:0001h    P INC DL
2563h  80 fa 10             FA56h:0003h    P CMP DL, 10
2566h  75 ef                FA56h:0006h    P JNZ 2557
2568h  8a e5                FA56h:0008h    P MOV AH, CH
256Ah  8b f8                FA56h:000Ah    P MOV DI, AX
256Ch  b0 20                FA56h:000Ch    P MOV AL, 20
256Eh  e8 ec f3             FA56h:000Eh    P CALL 195D
2571h  fe cd                FA57h:0001h    P DEC CH
2573h  75 f9                FA57h:0003h    P JNZ 256E
2575h  5a                   FA57h:0005h    P POP DX
2576h  d3 ea                FA57h:0006h    P SHR DX, CL
2578h  e9 10 00             FA57h:0008h    P JMPN 258B
257Bh  e8 df f3             FA57h:000Bh    P CALL 195D
257Eh  8a c2                FA57h:000Eh    P MOV AL, DL

; --- [UKLAR] 2580h-258Fh  (fysisk FA580h-FA58Fh, 16 B)  nået R=0 P=10  MOV=14% CTRL=7% DB=0% 1B=52% sjelden=0% FF=0% top=6% dist=83% ascii=31% memMOV=0% avgL=1.6 R=0% n=29 [statistik over 2570h-259Fh] ---
2580h  5a                   FA58h:0000h    P ? POP DX
2581h  02 d0                FA58h:0001h    P ? ADD DL, AL
2583h  fe cd                FA58h:0003h    P ? DEC CH
2585h  74 04                FA58h:0005h    P ? JZ 258B
2587h  d3 e2                FA58h:0007h    P ? SHL DX, CL
2589h  eb b1                FA58h:0009h    P ? JMPS 253C
258Bh  8b c2                FA58h:000Bh    P ? MOV AX, DX
258Dh  5e                   FA58h:000Dh    P ? POP SI
258Eh  5a                   FA58h:000Eh    P ? POP DX
258Fh  59                   FA58h:000Fh    P ? POP CX

; --- [KODE] 2590h-269Fh  (fysisk FA590h-FA69Fh, 272 B)  nået R=0 P=119  MOV=18% CTRL=11% DB=0% 1B=50% sjelden=0% FF=2% top=4% dist=92% ascii=33% memMOV=20% avgL=1.7 R=0% n=28 [statistik over 2580h-25AFh] ---
2590h  5b                   FA59h:0000h    P POP BX
2591h  c3                   FA59h:0001h    P RETN
2592h  1e                   FA59h:0002h    P PUSH DS
2593h  50                   FA59h:0003h    P PUSH AX
2594h  53                   FA59h:0004h    P PUSH BX
2595h  51                   FA59h:0005h    P PUSH CX
2596h  52                   FA59h:0006h    P PUSH DX
2597h  56                   FA59h:0007h    P PUSH SI
2598h  57                   FA59h:0008h    P PUSH DI
2599h  55                   FA59h:0009h    P PUSH BP
259Ah  b8 95 05             FA59h:000Ah    P MOV AX, 0595
259Dh  b9 0c 00             FA59h:000Dh    P MOV CX, 000C
25A0h  e8 b6 f4             FA5Ah:0000h    P CALL 1A59
25A3h  bb b4 05             FA5Ah:0003h    P MOV BX, 05B4
25A6h  26 8a 07             FA5Ah:0006h    P MOV AL, BYTE [ES:BX]
25A9h  3c ff                FA5Ah:0009h    P CMP AL, FF
25ABh  74 06                FA5Ah:000Bh    P JZ 25B3
25ADh  e8 ad f3             FA5Ah:000Dh    P CALL 195D
25B0h  43                   FA5Bh:0000h    P INC BX
25B1h  eb f3                FA5Bh:0001h    P JMPS 25A6
25B3h  e8 c0 f4             FA5Bh:0003h    P CALL 1A76
25B6h  e8 a4 f3             FA5Bh:0006h    P CALL 195D
25B9h  8b f0                FA5Bh:0009h    P MOV SI, AX
25BBh  3c 4e                FA5Bh:000Bh    P CMP AL, 4E
25BDh  74 61                FA5Bh:000Dh    P JZ 2620
25BFh  3c 4d                FA5Bh:000Fh    P CMP AL, 4D
25C1h  74 5d                FA5Ch:0001h    P JZ 2620
25C3h  3c 49                FA5Ch:0003h    P CMP AL, 49
25C5h  74 0b                FA5Ch:0005h    P JZ 25D2
25C7h  3c 4f                FA5Ch:0007h    P CMP AL, 4F
25C9h  74 07                FA5Ch:0009h    P JZ 25D2
25CBh  3c 58                FA5Ch:000Bh    P CMP AL, 58
25CDh  75 d4                FA5Ch:000Dh    P JNZ 25A3
25CFh  e9 71 01             FA5Ch:000Fh    P JMPN 2743
25D2h  b8 90 06             FA5Dh:0002h    P MOV AX, 0690
25D5h  b9 ff ff             FA5Dh:0005h    P MOV CX, FFFF
25D8h  e8 7e f4             FA5Dh:0008h    P CALL 1A59
25DBh  b8 43 06             FA5Dh:000Bh    P MOV AX, 0643
25DEh  b9 06 00             FA5Dh:000Eh    P MOV CX, 0006
25E1h  e8 75 f4             FA5Eh:0001h    P CALL 1A59
25E4h  e8 44 ff             FA5Eh:0004h    P CALL 252B
25E7h  8b cf                FA5Eh:0007h    P MOV CX, DI
25E9h  80 fd 04             FA5Eh:0009h    P CMP CH, 04
25ECh  74 2f                FA5Eh:000Ch    P JZ 261D
25EEh  8b d0                FA5Eh:000Eh    P MOV DX, AX
25F0h  b8 49 06             FA5Fh:0000h    P MOV AX, 0649
25F3h  b9 07 00             FA5Fh:0003h    P MOV CX, 0007
25F6h  e8 60 f4             FA5Fh:0006h    P CALL 1A59
25F9h  8b c6                FA5Fh:0009h    P MOV AX, SI
25FBh  3c 49                FA5Fh:000Bh    P CMP AL, 49
25FDh  74 0d                FA5Fh:000Dh    P JZ 260C
25FFh  e8 29 ff             FA5Fh:000Fh    P CALL 252B
2602h  8b cf                FA60h:0002h    P MOV CX, DI
2604h  80 fd 04             FA60h:0004h    P CMP CH, 04
2607h  74 14                FA60h:0007h    P JZ 261D
2609h  ef                   FA60h:0009h    P OUT DX, AX
260Ah  eb 04                FA60h:000Ah    P JMPS 2610
260Ch  ed                   FA60h:000Ch    P IN AX, DX
260Dh  e8 e2 f3             FA60h:000Dh    P CALL 19F2
2610h  e8 63 f4             FA61h:0000h    P CALL 1A76
2613h  e8 47 f3             FA61h:0003h    P CALL 195D
2616h  3c 2c                FA61h:0006h    P CMP AL, 2C
2618h  74 b8                FA61h:0008h    P JZ 25D2
261Ah  e9 9c ff             FA61h:000Ah    P JMPN 25B9
261Dh  e9 83 ff             FA61h:000Dh    P JMPN 25A3
2620h  b8 90 06             FA62h:0000h    P MOV AX, 0690
2623h  b9 ff ff             FA62h:0003h    P MOV CX, FFFF
2626h  e8 30 f4             FA62h:0006h    P CALL 1A59
2629h  b8 50 06             FA62h:0009h    P MOV AX, 0650
262Ch  b9 06 00             FA62h:000Ch    P MOV CX, 0006
262Fh  e8 27 f4             FA62h:000Fh    P CALL 1A59
2632h  e8 f6 fe             FA63h:0002h    P CALL 252B
2635h  8b cf                FA63h:0005h    P MOV CX, DI
2637h  80 fd 04             FA63h:0007h    P CMP CH, 04
263Ah  74 e1                FA63h:000Ah    P JZ 261D
263Ch  8e d8                FA63h:000Ch    P MOV DS, AX
263Eh  b8 a0 06             FA63h:000Eh    P MOV AX, 06A0
2641h  b9 08 00             FA64h:0001h    P MOV CX, 0008
2644h  e8 12 f4             FA64h:0004h    P CALL 1A59
2647h  e8 e1 fe             FA64h:0007h    P CALL 252B
264Ah  8b cf                FA64h:000Ah    P MOV CX, DI
264Ch  80 fd 04             FA64h:000Ch    P CMP CH, 04
264Fh  74 cc                FA64h:000Fh    P JZ 261D
2651h  8b d8                FA65h:0001h    P MOV BX, AX
2653h  b6 14                FA65h:0003h    P MOV DH, 14
2655h  b8 90 06             FA65h:0005h    P MOV AX, 0690
2658h  b9 ff ff             FA65h:0008h    P MOV CX, FFFF
265Bh  e8 fb f3             FA65h:000Bh    P CALL 1A59
265Eh  b8 90 06             FA65h:000Eh    P MOV AX, 0690
2661h  b9 ff ff             FA66h:0001h    P MOV CX, FFFF
2664h  e8 f2 f3             FA66h:0004h    P CALL 1A59
2667h  bd 00 64             FA66h:0007h    P MOV BP, 6400
266Ah  8c d8                FA66h:000Ah    P MOV AX, DS
266Ch  e8 83 f3             FA66h:000Ch    P CALL 19F2
266Fh  b0 3a                FA66h:000Fh    P MOV AL, 3A
2671h  e8 e9 f2             FA67h:0001h    P CALL 195D
2674h  8b c3                FA67h:0004h    P MOV AX, BX
2676h  e8 79 f3             FA67h:0006h    P CALL 19F2
2679h  b0 3d                FA67h:0009h    P MOV AL, 3D
267Bh  e8 df f2             FA67h:000Bh    P CALL 195D
267Eh  b2 05                FA67h:000Eh    P MOV DL, 05
2680h  f0 8a 07             FA68h:0000h    P LOCK MOV AL, BYTE [BX]
2683h  f0 8a 67 01          FA68h:0003h    P LOCK MOV AH, BYTE [BX+01]
2687h  50                   FA68h:0007h    P PUSH AX
2688h  e8 67 f3             FA68h:0008h    P CALL 19F2
268Bh  b0 2f                FA68h:000Bh    P MOV AL, 2F
268Dh  e8 cd f2             FA68h:000Dh    P CALL 195D
2690h  58                   FA69h:0000h    P POP AX
2691h  3c 7f                FA69h:0001h    P CMP AL, 7F
2693h  73 04                FA69h:0003h    P JNC 2699
2695h  3c 20                FA69h:0005h    P CMP AL, 20
2697h  73 02                FA69h:0007h    P JNC 269B
2699h  b0 2e                FA69h:0009h    P MOV AL, 2E
269Bh  1e                   FA69h:000Bh    P PUSH DS
269Ch  2e 8b 0e 02 00       FA69h:000Ch    P MOV CX, WORD [CS:0002]

; --- [UKLAR] 26A0h-26AFh  (fysisk FA6A0h-FA6AFh, 16 B)  nået R=0 P=8  MOV=36% CTRL=0% DB=0% 1B=23% sjelden=0% FF=0% top=8% dist=46% ascii=42% memMOV=50% avgL=2.2 R=0% n=22 [statistik over 2690h-26BFh] ---
26A1h  8e d9                FA6Ah:0001h    P ? MOV DS, CX
26A3h  3e 88 46 00          FA6Ah:0003h    P ? MOV BYTE [DS:BP+00], AL
26A7h  45                   FA6Ah:0007h    P ? INC BP
26A8h  1f                   FA6Ah:0008h    P ? POP DS
26A9h  86 e0                FA6Ah:0009h    P ? XCHG AL, AH
26ABh  3c 7f                FA6Ah:000Bh    P ? CMP AL, 7F
26ADh  73 04                FA6Ah:000Dh    P ? JNC 26B3
26AFh  3c 20                FA6Ah:000Fh    P ? CMP AL, 20

; --- [KODE] 26B0h-29CFh  (fysisk FA6B0h-FA9CFh, 800 B)  nået R=0 P=355  MOV=41% CTRL=5% DB=0% 1B=23% sjelden=0% FF=0% top=10% dist=60% ascii=35% memMOV=33% avgL=2.2 R=0% n=22 [statistik over 26A0h-26CFh] ---
26B1h  73 02                FA6Bh:0001h    P JNC 26B5
26B3h  b0 2e                FA6Bh:0003h    P MOV AL, 2E
26B5h  1e                   FA6Bh:0005h    P PUSH DS
26B6h  2e 8b 0e 02 00       FA6Bh:0006h    P MOV CX, WORD [CS:0002]
26BBh  8e d9                FA6Bh:000Bh    P MOV DS, CX
26BDh  3e 88 46 00          FA6Bh:000Dh    P MOV BYTE [DS:BP+00], AL
26C1h  45                   FA6Ch:0001h    P INC BP
26C2h  1f                   FA6Ch:0002h    P POP DS
26C3h  b0 20                FA6Ch:0003h    P MOV AL, 20
26C5h  b9 06 00             FA6Ch:0005h    P MOV CX, 0006
26C8h  e8 92 f2             FA6Ch:0008h    P CALL 195D
26CBh  8b c6                FA6Ch:000Bh    P MOV AX, SI
26CDh  3c 4e                FA6Ch:000Dh    P CMP AL, 4E
26CFh  75 2a                FA6Ch:000Fh    P JNZ 26FB
26D1h  e8 57 fe             FA6Dh:0001h    P CALL 252B
26D4h  8b cf                FA6Dh:0004h    P MOV CX, DI
26D6h  80 fd 04             FA6Dh:0006h    P CMP CH, 04
26D9h  74 0c                FA6Dh:0009h    P JZ 26E7
26DBh  f0 88 07             FA6Dh:000Bh    P LOCK MOV BYTE [BX], AL
26DEh  f0 88 67 01          FA6Dh:000Eh    P LOCK MOV BYTE [BX+01], AH
26E2h  80 f9 ff             FA6Eh:0002h    P CMP CL, FF
26E5h  74 06                FA6Eh:0005h    P JZ 26ED
26E7h  8b c1                FA6Eh:0007h    P MOV AX, CX
26E9h  3c 2c                FA6Eh:0009h    P CMP AL, 2C
26EBh  75 53                FA6Eh:000Bh    P JNZ 2740
26EDh  b0 20                FA6Eh:000Dh    P MOV AL, 20
26EFh  e8 6b f2             FA6Eh:000Fh    P CALL 195D
26F2h  43                   FA6Fh:0002h    P INC BX
26F3h  43                   FA6Fh:0003h    P INC BX
26F4h  fe ca                FA6Fh:0004h    P DEC DL
26F6h  75 88                FA6Fh:0006h    P JNZ 2680
26F8h  e9 63 ff             FA6Fh:0008h    P JMPN 265E
26FBh  b0 20                FA6Fh:000Bh    P MOV AL, 20
26FDh  e2 c9                FA6Fh:000Dh    P LOOP 26C8
26FFh  43                   FA6Fh:000Fh    P INC BX
2700h  43                   FA70h:0000h    P INC BX
2701h  fe ca                FA70h:0001h    P DEC DL
2703h  74 03                FA70h:0003h    P JZ 2708
2705h  e9 78 ff             FA70h:0005h    P JMPN 2680
2708h  b0 20                FA70h:0008h    P MOV AL, 20
270Ah  e8 50 f2             FA70h:000Ah    P CALL 195D
270Dh  b0 3c                FA70h:000Dh    P MOV AL, 3C
270Fh  e8 4b f2             FA70h:000Fh    P CALL 195D
2712h  1e                   FA71h:0002h    P PUSH DS
2713h  2e a1 02 00          FA71h:0003h    P MOV AX, [CS:0002]
2717h  8e d8                FA71h:0007h    P MOV DS, AX
2719h  b9 0a 00             FA71h:0009h    P MOV CX, 000A
271Ch  bd 00 64             FA71h:000Ch    P MOV BP, 6400
271Fh  3e 8a 46 00          FA71h:000Fh    P MOV AL, BYTE [DS:BP+00]
2723h  e8 37 f2             FA72h:0003h    P CALL 195D
2726h  45                   FA72h:0006h    P INC BP
2727h  e2 f6                FA72h:0007h    P LOOP 271F
2729h  1f                   FA72h:0009h    P POP DS
272Ah  b0 3e                FA72h:000Ah    P MOV AL, 3E
272Ch  e8 2e f2             FA72h:000Ch    P CALL 195D
272Fh  fe ce                FA72h:000Fh    P DEC DH
2731h  75 c5                FA73h:0001h    P JNZ 26F8
2733h  e8 40 f3             FA73h:0003h    P CALL 1A76
2736h  e8 24 f2             FA73h:0006h    P CALL 195D
2739h  3c 2c                FA73h:0009h    P CMP AL, 2C
273Bh  75 03                FA73h:000Bh    P JNZ 2740
273Dh  e9 13 ff             FA73h:000Dh    P JMPN 2653
2740h  e9 76 fe             FA74h:0000h    P JMPN 25B9
2743h  b8 90 06             FA74h:0003h    P MOV AX, 0690
2746h  b9 ff ff             FA74h:0006h    P MOV CX, FFFF
2749h  e8 0d f3             FA74h:0009h    P CALL 1A59
274Ch  b8 a1 05             FA74h:000Ch    P MOV AX, 05A1
274Fh  b9 ff ff             FA74h:000Fh    P MOV CX, FFFF
2752h  e8 04 f3             FA75h:0002h    P CALL 1A59
2755h  5d                   FA75h:0005h    P POP BP
2756h  5f                   FA75h:0006h    P POP DI
2757h  5e                   FA75h:0007h    P POP SI
2758h  5a                   FA75h:0008h    P POP DX
2759h  59                   FA75h:0009h    P POP CX
275Ah  5b                   FA75h:000Ah    P POP BX
275Bh  58                   FA75h:000Bh    P POP AX
275Ch  1f                   FA75h:000Ch    P POP DS
275Dh  c3                   FA75h:000Dh    P RETN
275Eh  0a 00                                           ? |..|
2760h  52                   FA76h:0000h    P PUSH DX
2761h  53                   FA76h:0001h    P PUSH BX
2762h  e8 f4 f2             FA76h:0002h    P CALL 1A59
2765h  8b c3                FA76h:0005h    P MOV AX, BX
2767h  e8 ce f2             FA76h:0007h    P CALL 1A38
276Ah  b0 2f                FA76h:000Ah    P MOV AL, 2F
276Ch  e8 ee f1             FA76h:000Ch    P CALL 195D
276Fh  ba 00 00             FA76h:000Fh    P MOV DX, 0000
2772h  8b ca                FA77h:0002h    P MOV CX, DX
2774h  e8 ff f2             FA77h:0004h    P CALL 1A76
2777h  3c 0d                FA77h:0007h    P CMP AL, 0D
2779h  74 3a                FA77h:0009h    P JZ 27B5
277Bh  e8 df f1             FA77h:000Bh    P CALL 195D
277Eh  3c 58                FA77h:000Eh    P CMP AL, 58
2780h  75 0d                FA78h:0000h    P JNZ 278F
2782h  8b c1                FA78h:0002h    P MOV AX, CX
2784h  2e f7 36 4e 11       FA78h:0004h    P DIV WORD [CS:114E]
2789h  8b c8                FA78h:0009h    P MOV CX, AX
278Bh  8b d8                FA78h:000Bh    P MOV BX, AX
278Dh  eb e5                FA78h:000Dh    P JMPS 2774
278Fh  3c 30                FA78h:000Fh    P CMP AL, 30
2791h  72 e1                FA79h:0001h    P JC 2774
2793h  3c 3a                FA79h:0003h    P CMP AL, 3A
2795h  73 dd                FA79h:0005h    P JNC 2774
2797h  50                   FA79h:0007h    P PUSH AX
2798h  8b c1                FA79h:0008h    P MOV AX, CX
279Ah  2e f7 26 4e 11       FA79h:000Ah    P MUL WORD [CS:114E]
279Fh  8b c8                FA79h:000Fh    P MOV CX, AX
27A1h  58                   FA7Ah:0001h    P POP AX
27A2h  72 09                FA7Ah:0002h    P JC 27AD
27A4h  2c 30                FA7Ah:0004h    P SUB AL, 30
27A6h  98                   FA7Ah:0006h    P CBW
27A7h  03 c8                FA7Ah:0007h    P ADD CX, AX
27A9h  8b d9                FA7Ah:0009h    P MOV BX, CX
27ABh  73 c7                FA7Ah:000Bh    P JNC 2774
27ADh  bb ff ff             FA7Ah:000Dh    P MOV BX, FFFF
27B0h  b0 3f                FA7Bh:0000h    P MOV AL, 3F
27B2h  e8 a8 f1             FA7Bh:0002h    P CALL 195D
27B5h  b8 90 06             FA7Bh:0005h    P MOV AX, 0690
27B8h  b9 ff ff             FA7Bh:0008h    P MOV CX, FFFF
27BBh  e8 9b f2             FA7Bh:000Bh    P CALL 1A59
27BEh  8b c3                FA7Bh:000Eh    P MOV AX, BX
27C0h  5b                   FA7Ch:0000h    P POP BX
27C1h  5a                   FA7Ch:0001h    P POP DX
27C2h  c3                   FA7Ch:0002h    P RETN
27C3h  e8 93 f2             FA7Ch:0003h    P CALL 1A59
27C6h  b8 e0 06             FA7Ch:0006h    P MOV AX, 06E0
27C9h  b9 0a 00             FA7Ch:0009h    P MOV CX, 000A
27CCh  e8 8a f2             FA7Ch:000Ch    P CALL 1A59
27CFh  a1 2d 01             FA7Ch:000Fh    P MOV AX, [012D]
27D2h  b0 59                FA7Dh:0002h    P MOV AL, 59
27D4h  22 e7                FA7Dh:0004h    P AND AH, BH
27D6h  75 02                FA7Dh:0006h    P JNZ 27DA
27D8h  b0 4e                FA7Dh:0008h    P MOV AL, 4E
27DAh  e8 80 f1             FA7Dh:000Ah    P CALL 195D
27DDh  b0 2f                FA7Dh:000Dh    P MOV AL, 2F
27DFh  e8 7b f1             FA7Dh:000Fh    P CALL 195D
27E2h  e8 91 f2             FA7Eh:0002h    P CALL 1A76
27E5h  e8 75 f1             FA7Eh:0005h    P CALL 195D
27E8h  8b 0e 2d 01          FA7Eh:0008h    P MOV CX, WORD [012D]
27ECh  3c 59                FA7Eh:000Ch    P CMP AL, 59
27EEh  75 04                FA7Eh:000Eh    P JNZ 27F4
27F0h  0a ef                FA7Fh:0000h    P OR CH, BH
27F2h  eb 08                FA7Fh:0002h    P JMPS 27FC
27F4h  3c 4e                FA7Fh:0004h    P CMP AL, 4E
27F6h  75 08                FA7Fh:0006h    P JNZ 2800
27F8h  f6 d7                FA7Fh:0008h    P NOT BH
27FAh  22 ef                FA7Fh:000Ah    P AND CH, BH
27FCh  89 0e 2d 01          FA7Fh:000Ch    P MOV WORD [012D], CX
2800h  b8 90 06             FA80h:0000h    P MOV AX, 0690
2803h  b9 ff ff             FA80h:0003h    P MOV CX, FFFF
2806h  e8 50 f2             FA80h:0006h    P CALL 1A59
2809h  c3                   FA80h:0009h    P RETN
280Ah  50                   FA80h:000Ah    P PUSH AX
280Bh  53                   FA80h:000Bh    P PUSH BX
280Ch  51                   FA80h:000Ch    P PUSH CX
280Dh  b8 ea 06             FA80h:000Dh    P MOV AX, 06EA
2810h  b9 ff ff             FA81h:0000h    P MOV CX, FFFF
2813h  e8 43 f2             FA81h:0003h    P CALL 1A59
2816h  b8 fa 06             FA81h:0006h    P MOV AX, 06FA
2819h  b9 15 00             FA81h:0009h    P MOV CX, 0015
281Ch  bb 00 80             FA81h:000Ch    P MOV BX, 8000
281Fh  e8 a1 ff             FA81h:000Fh    P CALL 27C3
2822h  b8 0f 07             FA82h:0002h    P MOV AX, 070F
2825h  b9 15 00             FA82h:0005h    P MOV CX, 0015
2828h  bb 00 40             FA82h:0008h    P MOV BX, 4000
282Bh  e8 95 ff             FA82h:000Bh    P CALL 27C3
282Eh  b8 24 07             FA82h:000Eh    P MOV AX, 0724
2831h  b9 15 00             FA83h:0001h    P MOV CX, 0015
2834h  bb 00 10             FA83h:0004h    P MOV BX, 1000
2837h  e8 89 ff             FA83h:0007h    P CALL 27C3
283Ah  b8 39 07             FA83h:000Ah    P MOV AX, 0739
283Dh  b9 15 00             FA83h:000Dh    P MOV CX, 0015
2840h  bb 00 08             FA84h:0000h    P MOV BX, 0800
2843h  e8 7d ff             FA84h:0003h    P CALL 27C3
2846h  b8 4e 07             FA84h:0006h    P MOV AX, 074E
2849h  b9 15 00             FA84h:0009h    P MOV CX, 0015
284Ch  bb 00 04             FA84h:000Ch    P MOV BX, 0400
284Fh  e8 71 ff             FA84h:000Fh    P CALL 27C3
2852h  8b 1e 2d 01          FA85h:0002h    P MOV BX, WORD [012D]
2856h  53                   FA85h:0006h    P PUSH BX
2857h  81 e3 ff 00          FA85h:0007h    P AND BX, 00FF
285Bh  b8 64 07             FA85h:000Bh    P MOV AX, 0764
285Eh  b9 0a 00             FA85h:000Eh    P MOV CX, 000A
2861h  e8 fc fe             FA86h:0001h    P CALL 2760
2864h  5b                   FA86h:0004h    P POP BX
2865h  3d 0f 00             FA86h:0005h    P CMP AX, 000F
2868h  72 07                FA86h:0008h    P JC 2871
286Ah  b0 07                FA86h:000Ah    P MOV AL, 07
286Ch  e8 12 00             FA86h:000Ch    P CALL 2881
286Fh  eb e1                FA86h:000Fh    P JMPS 2852
2871h  8a d8                FA87h:0001h    P MOV BL, AL
2873h  89 1e 2d 01          FA87h:0003h    P MOV WORD [012D], BX
2877h  c7 06 30 01 00 00    FA87h:0007h    P MOV WORD [0130], 0000
287Dh  59                   FA87h:000Dh    P POP CX
287Eh  5b                   FA87h:000Eh    P POP BX
287Fh  58                   FA87h:000Fh    P POP AX
2880h  c3                   FA88h:0000h    P RETN
2881h  53                   FA88h:0001h    P PUSH BX
2882h  51                   FA88h:0002h    P PUSH CX
2883h  55                   FA88h:0003h    P PUSH BP
2884h  56                   FA88h:0004h    P PUSH SI
2885h  bb e6 08             FA88h:0005h    P MOV BX, 08E6
2888h  be 03 00             FA88h:0008h    P MOV SI, 0003
288Bh  26 3a 07             FA88h:000Bh    P CMP AL, BYTE [ES:BX]
288Eh  74 04                FA88h:000Eh    P JZ 2894
2890h  03 de                FA89h:0000h    P ADD BX, SI
2892h  eb f7                FA89h:0002h    P JMPS 288B
2894h  43                   FA89h:0004h    P INC BX
2895h  26 8b 2f             FA89h:0005h    P MOV BP, WORD [ES:BX]
2898h  b5 00                FA89h:0008h    P MOV CH, 00
289Ah  26 8a 4e 00          FA89h:000Ah    P MOV CL, BYTE [ES:BP+00]
289Eh  8b f1                FA89h:000Eh    P MOV SI, CX
28A0h  45                   FA8Ah:0000h    P INC BP
28A1h  8b c5                FA8Ah:0001h    P MOV AX, BP
28A3h  e8 b3 f1             FA8Ah:0003h    P CALL 1A59
28A6h  26 8a 02             FA8Ah:0006h    P MOV AL, BYTE [ES:BP+SI]
28A9h  3c ff                FA8Ah:0009h    P CMP AL, FF
28ABh  74 03                FA8Ah:000Bh    P JZ 28B0
28ADh  e8 0e 00             FA8Ah:000Dh    P CALL 28BE
28B0h  5e                   FA8Bh:0000h    P POP SI
28B1h  b8 90 06             FA8Bh:0001h    P MOV AX, 0690
28B4h  b9 ff ff             FA8Bh:0004h    P MOV CX, FFFF
28B7h  e8 9f f1             FA8Bh:0007h    P CALL 1A59
28BAh  5d                   FA8Bh:000Ah    P POP BP
28BBh  59                   FA8Bh:000Bh    P POP CX
28BCh  5b                   FA8Bh:000Ch    P POP BX
28BDh  c3                   FA8Bh:000Dh    P RETN
28BEh  55                   FA8Bh:000Eh    P PUSH BP
28BFh  53                   FA8Bh:000Fh    P PUSH BX
28C0h  51                   FA8Ch:0000h    P PUSH CX
28C1h  56                   FA8Ch:0001h    P PUSH SI
28C2h  32 e4                FA8Ch:0002h    P XOR AH, AH
28C4h  8b c8                FA8Ch:0004h    P MOV CX, AX
28C6h  bb 6d 08             FA8Ch:0006h    P MOV BX, 086D
28C9h  be 05 00             FA8Ch:0009h    P MOV SI, 0005
28CCh  03 de                FA8Ch:000Ch    P ADD BX, SI
28CEh  e2 fc                FA8Ch:000Eh    P LOOP 28CC
28D0h  2b de                FA8Dh:0000h    P SUB BX, SI
28D2h  26 8b 07             FA8Dh:0002h    P MOV AX, WORD [ES:BX]
28D5h  b9 08 00             FA8Dh:0005h    P MOV CX, 0008
28D8h  e8 7e f1             FA8Dh:0008h    P CALL 1A59
28DBh  83 c3 02             FA8Dh:000Bh    P ADD BX, +02
28DEh  26 8b 37             FA8Dh:000Eh    P MOV SI, WORD [ES:BX]
28E1h  8d 2e 21 01          FA8Eh:0001h    P LEA BP, WORD [0121]
28E5h  3e 8b 02             FA8Eh:0005h    P MOV AX, WORD [DS:BP+SI]
28E8h  e8 07 f1             FA8Eh:0008h    P CALL 19F2
28EBh  83 c3 02             FA8Eh:000Bh    P ADD BX, +02
28EEh  26 8a 07             FA8Eh:000Eh    P MOV AL, BYTE [ES:BX]
28F1h  3c ff                FA8Fh:0001h    P CMP AL, FF
28F3h  75 cd                FA8Fh:0003h    P JNZ 28C2
28F5h  5e                   FA8Fh:0005h    P POP SI
28F6h  59                   FA8Fh:0006h    P POP CX
28F7h  5b                   FA8Fh:0007h    P POP BX
28F8h  5d                   FA8Fh:0008h    P POP BP
28F9h  c3                   FA8Fh:0009h    P RETN
28FAh  50                   FA8Fh:000Ah    P PUSH AX
28FBh  53                   FA8Fh:000Bh    P PUSH BX
28FCh  51                   FA8Fh:000Ch    P PUSH CX
28FDh  80 3e 32 01 ff       FA8Fh:000Dh    P CMP BYTE [0132], FF
2902h  75 58                FA90h:0002h    P JNZ 295C
2904h  a0 33 01             FA90h:0004h    P MOV AL, [0133]
2907h  3c 20                FA90h:0007h    P CMP AL, 20
2909h  75 51                FA90h:0009h    P JNZ 295C
290Bh  81 0e 2d 01 00 20    FA90h:000Bh    P OR WORD [012D], 2000
2911h  e8 70 ef             FA91h:0001h    P CALL 1884
2914h  3c 34                FA91h:0004h    P CMP AL, 34
2916h  75 03                FA91h:0006h    P JNZ 291B
2918h  e8 b3 01             FA91h:0008h    P CALL 2ACE
291Bh  3c 33                FA91h:000Bh    P CMP AL, 33
291Dh  75 03                FA91h:000Dh    P JNZ 2922
291Fh  e8 e8 fe             FA91h:000Fh    P CALL 280A
2922h  3c 32                FA92h:0002h    P CMP AL, 32
2924h  75 03                FA92h:0004h    P JNZ 2929
2926h  e8 69 fc             FA92h:0006h    P CALL 2592
2929h  3c 31                FA92h:0009h    P CMP AL, 31
292Bh  75 03                FA92h:000Bh    P JNZ 2930
292Dh  e8 35 00             FA92h:000Dh    P CALL 2965
2930h  3c 30                FA93h:0000h    P CMP AL, 30
2932h  74 28                FA93h:0002h    P JZ 295C
2934h  bb 8e 07             FA93h:0004h    P MOV BX, 078E
2937h  26 8a 07             FA93h:0007h    P MOV AL, BYTE [ES:BX]
293Ah  3c ff                FA93h:000Ah    P CMP AL, FF
293Ch  74 06                FA93h:000Ch    P JZ 2944
293Eh  e8 1c f0             FA93h:000Eh    P CALL 195D
2941h  43                   FA94h:0001h    P INC BX
2942h  eb f3                FA94h:0002h    P JMPS 2937
2944h  c6 06 32 01 00       FA94h:0004h    P MOV BYTE [0132], 00
2949h  e8 2a f1             FA94h:0009h    P CALL 1A76
294Ch  e8 0e f0             FA94h:000Ch    P CALL 195D
294Fh  50                   FA94h:000Fh    P PUSH AX
2950h  b8 90 06             FA95h:0000h    P MOV AX, 0690
2953h  b9 ff ff             FA95h:0003h    P MOV CX, FFFF
2956h  e8 00 f1             FA95h:0006h    P CALL 1A59
2959h  58                   FA95h:0009h    P POP AX
295Ah  eb b8                FA95h:000Ah    P JMPS 2914
295Ch  c6 06 32 01 00       FA95h:000Ch    P MOV BYTE [0132], 00
2961h  59                   FA96h:0001h    P POP CX
2962h  5b                   FA96h:0002h    P POP BX
2963h  58                   FA96h:0003h    P POP AX
2964h  c3                   FA96h:0004h    P RETN
2965h  50                   FA96h:0005h    P PUSH AX
2966h  51                   FA96h:0006h    P PUSH CX
2967h  53                   FA96h:0007h    P PUSH BX
2968h  52                   FA96h:0008h    P PUSH DX
2969h  55                   FA96h:0009h    P PUSH BP
296Ah  56                   FA96h:000Ah    P PUSH SI
296Bh  b8 b8 07             FA96h:000Bh    P MOV AX, 07B8
296Eh  b9 ff ff             FA96h:000Eh    P MOV CX, FFFF
2971h  e8 e5 f0             FA97h:0001h    P CALL 1A59
2974h  b9 0e 00             FA97h:0004h    P MOV CX, 000E
2977h  8b c1                FA97h:0007h    P MOV AX, CX
2979h  e8 bc f0             FA97h:0009h    P CALL 1A38
297Ch  b0 3d                FA97h:000Ch    P MOV AL, 3D
297Eh  e8 dc ef             FA97h:000Eh    P CALL 195D
2981h  83 f9 00             FA98h:0001h    P CMP CX, +00
2984h  74 36                FA98h:0004h    P JZ 29BC
2986h  51                   FA98h:0006h    P PUSH CX
2987h  bb ae 08             FA98h:0007h    P MOV BX, 08AE
298Ah  be 04 00             FA98h:000Ah    P MOV SI, 0004
298Dh  03 de                FA98h:000Dh    P ADD BX, SI
298Fh  e2 fc                FA98h:000Fh    P LOOP 298D
2991h  2b de                FA99h:0001h    P SUB BX, SI
2993h  26 8b 07             FA99h:0003h    P MOV AX, WORD [ES:BX]
2996h  26 8b 4f 02          FA99h:0006h    P MOV CX, WORD [ES:BX+02]
299Ah  49                   FA99h:000Ah    P DEC CX
299Bh  e8 bb f0             FA99h:000Bh    P CALL 1A59
299Eh  59                   FA99h:000Eh    P POP CX
299Fh  51                   FA99h:000Fh    P PUSH CX
29A0h  d1 d9                FA9Ah:0000h    P RCR CX, 1
29A2h  73 0b                FA9Ah:0002h    P JNC 29AF
29A4h  b8 90 06             FA9Ah:0004h    P MOV AX, 0690
29A7h  b9 ff ff             FA9Ah:0007h    P MOV CX, FFFF
29AAh  e8 ac f0             FA9Ah:000Ah    P CALL 1A59
29ADh  eb 08                FA9Ah:000Dh    P JMPS 29B7
29AFh  e8 7a ef             FA9Ah:000Fh    P CALL 192C
29B2h  b0 28                FA9Bh:0002h    P MOV AL, 28
29B4h  e8 87 ef             FA9Bh:0004h    P CALL 193E
29B7h  59                   FA9Bh:0007h    P POP CX
29B8h  49                   FA9Bh:0008h    P DEC CX
29B9h  e9 bb ff             FA9Bh:0009h    P JMPN 2977
29BCh  b8 b9 04             FA9Bh:000Ch    P MOV AX, 04B9
29BFh  b9 0c 00             FA9Bh:000Fh    P MOV CX, 000C
29C2h  e8 94 f0             FA9Ch:0002h    P CALL 1A59
29C5h  5e                   FA9Ch:0005h    P POP SI
29C6h  5d                   FA9Ch:0006h    P POP BP
29C7h  5a                   FA9Ch:0007h    P POP DX
29C8h  5b                   FA9Ch:0008h    P POP BX
29C9h  59                   FA9Ch:0009h    P POP CX
29CAh  58                   FA9Ch:000Ah    P POP AX
29CBh  c3                   FA9Ch:000Bh    P RETN
29CCh  50                   FA9Ch:000Ch    P PUSH AX
29CDh  53                   FA9Ch:000Dh    P PUSH BX
29CEh  51                   FA9Ch:000Eh    P PUSH CX
29CFh  52                   FA9Ch:000Fh    P PUSH DX

; --- [UKLAR] 29D0h-29FFh  (fysisk FA9D0h-FA9FFh, 48 B)  nået R=0 P=26  MOV=29% CTRL=7% DB=0% 1B=64% sjelden=0% FF=0% top=17% dist=62% ascii=40% memMOV=62% avgL=1.7 R=0% n=28 [statistik over 29C0h-29EFh] ---
29D0h  bb 54 00             FA9Dh:0000h    P ? MOV BX, 0054
29D3h  b9 11 00             FA9Dh:0003h    P ? MOV CX, 0011
29D6h  c6 07 00             FA9Dh:0006h    P ? MOV BYTE [BX], 00
29D9h  43                   FA9Dh:0009h    P ? INC BX
29DAh  e2 fa                FA9Dh:000Ah    P ? LOOP 29D6
29DCh  bb 50 00             FA9Dh:000Ch    P ? MOV BX, 0050
29DFh  c7 07 00 00          FA9Dh:000Fh    P ? MOV WORD [BX], 0000
29E3h  43                   FA9Eh:0003h    P ? INC BX
29E4h  43                   FA9Eh:0004h    P ? INC BX
29E5h  8b 17                FA9Eh:0005h    P ? MOV DX, WORD [BX]
29E7h  43                   FA9Eh:0007h    P ? INC BX
29E8h  43                   FA9Eh:0008h    P ? INC BX
29E9h  c7 07 00 80          FA9Eh:0009h    P ? MOV WORD [BX], 8000
29EDh  43                   FA9Eh:000Dh    P ? INC BX
29EEh  43                   FA9Eh:000Eh    P ? INC BX
29EFh  89 17                FA9Eh:000Fh    P ? MOV WORD [BX], DX
29F1h  43                   FA9Fh:0001h    P ? INC BX
29F2h  43                   FA9Fh:0002h    P ? INC BX
29F3h  c7 07 00 20          FA9Fh:0003h    P ? MOV WORD [BX], 2000
29F7h  43                   FA9Fh:0007h    P ? INC BX
29F8h  43                   FA9Fh:0008h    P ? INC BX
29F9h  4a                   FA9Fh:0009h    P ? DEC DX
29FAh  89 17                FA9Fh:000Ah    P ? MOV WORD [BX], DX
29FCh  43                   FA9Fh:000Ch    P ? INC BX
29FDh  43                   FA9Fh:000Dh    P ? INC BX
29FEh  ba 20 02             FA9Fh:000Eh    P ? MOV DX, 0220

; --- [KODE] 2A00h-2D9Fh  (fysisk FAA00h-FAD9Fh, 928 B)  nået R=0 P=352  MOV=36% CTRL=0% DB=0% 1B=40% sjelden=0% FF=2% top=15% dist=65% ascii=33% memMOV=44% avgL=1.9 R=0% n=25 [statistik over 29F0h-2A1Fh] ---
2A01h  ec                   FAA0h:0001h    P IN AL, DX
2A02h  b2 20                FAA0h:0002h    P MOV DL, 20
2A04h  84 c2                FAA0h:0004h    P TEST DL, AL
2A06h  75 03                FAA0h:0006h    P JNZ 2A0B
2A08h  c6 07 ff             FAA0h:0008h    P MOV BYTE [BX], FF
2A0Bh  43                   FAA0h:000Bh    P INC BX
2A0Ch  d0 da                FAA0h:000Ch    P RCR DL, 1
2A0Eh  73 f4                FAA0h:000Eh    P JNC 2A04
2A10h  ba 72 00             FAA1h:0000h    P MOV DX, 0072
2A13h  ec                   FAA1h:0003h    P IN AL, DX
2A14h  b1 05                FAA1h:0004h    P MOV CL, 05
2A16h  d2 e8                FAA1h:0006h    P SHR AL, CL
2A18h  24 03                FAA1h:0008h    P AND AL, 03
2A1Ah  a2 62 00             FAA1h:000Ah    P MOV [0062], AL
2A1Dh  ba 10 02             FAA1h:000Dh    P MOV DX, 0210
2A20h  b0 47                FAA2h:0000h    P MOV AL, 47
2A22h  ee                   FAA2h:0002h    P OUT DX, AL
2A23h  b9 02 00             FAA2h:0003h    P MOV CX, 0002
2A26h  ba 00 02             FAA2h:0006h    P MOV DX, 0200
2A29h  ec                   FAA2h:0009h    P IN AL, DX
2A2Ah  a8 80                FAA2h:000Ah    P TEST AL, 80
2A2Ch  75 06                FAA2h:000Ch    P JNZ 2A34
2A2Eh  fe 06 63 00          FAA2h:000Eh    P INC BYTE [0063]
2A32h  eb 07                FAA3h:0002h    P JMPS 2A3B
2A34h  51                   FAA3h:0004h    P PUSH CX
2A35h  e8 11 2e             FAA3h:0005h    P CALL 5849
2A38h  59                   FAA3h:0008h    P POP CX
2A39h  73 f3                FAA3h:0009h    P JNC 2A2E
2A3Bh  ba 10 02             FAA3h:000Bh    P MOV DX, 0210
2A3Eh  b0 46                FAA3h:000Eh    P MOV AL, 46
2A40h  ee                   FAA4h:0000h    P OUT DX, AL
2A41h  e2 e3                FAA4h:0001h    P LOOP 2A26
2A43h  b0 00                FAA4h:0003h    P MOV AL, 00
2A45h  e6 10                FAA4h:0005h    P OUT 10, AL
2A47h  b0 06                FAA4h:0007h    P MOV AL, 06
2A49h  e6 76                FAA4h:0009h    P OUT 76, AL
2A4Bh  b0 01                FAA4h:000Bh    P MOV AL, 01
2A4Dh  e6 76                FAA4h:000Dh    P OUT 76, AL
2A4Fh  b3 ff                FAA4h:000Fh    P MOV BL, FF
2A51h  fe cb                FAA5h:0001h    P DEC BL
2A53h  0a db                FAA5h:0003h    P OR BL, BL
2A55h  75 fa                FAA5h:0005h    P JNZ 2A51
2A57h  b0 00                FAA5h:0007h    P MOV AL, 00
2A59h  e6 76                FAA5h:0009h    P OUT 76, AL
2A5Bh  b4 01                FAA5h:000Bh    P MOV AH, 01
2A5Dh  b9 08 00             FAA5h:000Dh    P MOV CX, 0008
2A60h  50                   FAA6h:0000h    P PUSH AX
2A61h  b8 10 27             FAA6h:0001h    P MOV AX, 2710
2A64h  e8 18 f9             FAA6h:0004h    P CALL 237F
2A67h  58                   FAA6h:0007h    P POP AX
2A68h  49                   FAA6h:0008h    P DEC CX
2A69h  b3 ff                FAA6h:0009h    P MOV BL, FF
2A6Bh  fe cb                FAA6h:000Bh    P DEC BL
2A6Dh  0a db                FAA6h:000Dh    P OR BL, BL
2A6Fh  75 07                FAA6h:000Fh    P JNZ 2A78
2A71h  c6 06 20 01 23       FAA7h:0001h    P MOV BYTE [0120], 23
2A76h  eb 51                FAA7h:0006h    P JMPS 2AC9
2A78h  e4 72                FAA7h:0008h    P IN AL, 72
2A7Ah  24 08                FAA7h:000Ah    P AND AL, 08
2A7Ch  75 ed                FAA7h:000Ch    P JNZ 2A6B
2A7Eh  8a c4                FAA7h:000Eh    P MOV AL, AH
2A80h  e6 10                FAA8h:0000h    P OUT 10, AL
2A82h  b0 07                FAA8h:0002h    P MOV AL, 07
2A84h  e6 76                FAA8h:0004h    P OUT 76, AL
2A86h  bb ff ff             FAA8h:0006h    P MOV BX, FFFF
2A89h  4b                   FAA8h:0009h    P DEC BX
2A8Ah  0b db                FAA8h:000Ah    P OR BX, BX
2A8Ch  74 2b                FAA8h:000Ch    P JZ 2AB9
2A8Eh  e4 72                FAA8h:000Eh    P IN AL, 72
2A90h  24 08                FAA9h:0000h    P AND AL, 08
2A92h  74 f5                FAA9h:0002h    P JZ 2A89
2A94h  8a 16 64 00          FAA9h:0004h    P MOV DL, BYTE [0064]
2A98h  0a d4                FAA9h:0008h    P OR DL, AH
2A9Ah  88 16 64 00          FAA9h:000Ah    P MOV BYTE [0064], DL
2A9Eh  b0 06                FAA9h:000Eh    P MOV AL, 06
2AA0h  e6 76                FAAAh:0000h    P OUT 76, AL
2AA2h  d0 e4                FAAAh:0002h    P SHL AH, 1
2AA4h  b0 01                FAAAh:0004h    P MOV AL, 01
2AA6h  e6 76                FAAAh:0006h    P OUT 76, AL
2AA8h  b3 ff                FAAAh:0008h    P MOV BL, FF
2AAAh  fe cb                FAAAh:000Ah    P DEC BL
2AACh  0a db                FAAAh:000Ch    P OR BL, BL
2AAEh  75 fa                FAAAh:000Eh    P JNZ 2AAA
2AB0h  b0 00                FAABh:0000h    P MOV AL, 00
2AB2h  e6 76                FAABh:0002h    P OUT 76, AL
2AB4h  e3 13                FAABh:0004h    P JCXZ 2AC9
2AB6h  e9 a7 ff             FAABh:0006h    P JMPN 2A60
2AB9h  8a c4                FAABh:0009h    P MOV AL, AH
2ABBh  f6 d0                FAABh:000Bh    P NOT AL
2ABDh  8a 16 64 00          FAABh:000Dh    P MOV DL, BYTE [0064]
2AC1h  22 d0                FAACh:0001h    P AND DL, AL
2AC3h  88 16 64 00          FAACh:0003h    P MOV BYTE [0064], DL
2AC7h  eb d5                FAACh:0007h    P JMPS 2A9E
2AC9h  5a                   FAACh:0009h    P POP DX
2ACAh  59                   FAACh:000Ah    P POP CX
2ACBh  5b                   FAACh:000Bh    P POP BX
2ACCh  58                   FAACh:000Ch    P POP AX
2ACDh  c3                   FAACh:000Dh    P RETN
2ACEh  50                   FAACh:000Eh    P PUSH AX
2ACFh  53                   FAACh:000Fh    P PUSH BX
2AD0h  51                   FAADh:0000h    P PUSH CX
2AD1h  b8 2a 08             FAADh:0001h    P MOV AX, 082A
2AD4h  b9 ff ff             FAADh:0004h    P MOV CX, FFFF
2AD7h  e8 7f ef             FAADh:0007h    P CALL 1A59
2ADAh  b9 29 00             FAADh:000Ah    P MOV CX, 0029
2ADDh  b0 2d                FAADh:000Dh    P MOV AL, 2D
2ADFh  e8 7b ee             FAADh:000Fh    P CALL 195D
2AE2h  e2 f9                FAAEh:0002h    P LOOP 2ADD
2AE4h  b8 90 06             FAAEh:0004h    P MOV AX, 0690
2AE7h  b9 ff ff             FAAEh:0007h    P MOV CX, FFFF
2AEAh  e8 6c ef             FAAEh:000Ah    P CALL 1A59
2AEDh  bb 54 00             FAAEh:000Dh    P MOV BX, 0054
2AF0h  8b 47 02             FAAFh:0000h    P MOV AX, WORD [BX+02]
2AF3h  b1 06                FAAFh:0003h    P MOV CL, 06
2AF5h  d3 e0                FAAFh:0005h    P SHL AX, CL
2AF7h  8b 17                FAAFh:0007h    P MOV DX, WORD [BX]
2AF9h  b1 0a                FAAFh:0009h    P MOV CL, 0A
2AFBh  d3 ea                FAAFh:000Bh    P SHR DX, CL
2AFDh  03 c2                FAAFh:000Dh    P ADD AX, DX
2AFFh  e8 36 ef             FAAFh:000Fh    P CALL 1A38
2B02h  b8 55 08             FAB0h:0002h    P MOV AX, 0855
2B05h  b9 0c 00             FAB0h:0005h    P MOV CX, 000C
2B08h  80 3e 5d 00 ff       FAB0h:0008h    P CMP BYTE [005D], FF
2B0Dh  74 02                FAB0h:000Dh    P JZ 2B11
2B0Fh  03 c1                FAB0h:000Fh    P ADD AX, CX
2B11h  e8 45 ef             FAB1h:0001h    P CALL 1A59
2B14h  b4 00                FAB1h:0004h    P MOV AH, 00
2B16h  a0 63 00             FAB1h:0006h    P MOV AL, [0063]
2B19h  e8 1c ef             FAB1h:0009h    P CALL 1A38
2B1Ch  b9 06 00             FAB1h:000Ch    P MOV CX, 0006
2B1Fh  b0 20                FAB1h:000Fh    P MOV AL, 20
2B21h  e8 39 ee             FAB2h:0001h    P CALL 195D
2B24h  e2 f9                FAB2h:0004h    P LOOP 2B1F
2B26h  b9 08 00             FAB2h:0006h    P MOV CX, 0008
2B29h  a0 64 00             FAB2h:0009h    P MOV AL, [0064]
2B2Ch  d0 e0                FAB2h:000Ch    P SHL AL, 1
2B2Eh  73 0d                FAB2h:000Eh    P JNC 2B3D
2B30h  50                   FAB3h:0000h    P PUSH AX
2B31h  8b c1                FAB3h:0001h    P MOV AX, CX
2B33h  48                   FAB3h:0003h    P DEC AX
2B34h  e8 bb ee             FAB3h:0004h    P CALL 19F2
2B37h  b0 20                FAB3h:0007h    P MOV AL, 20
2B39h  e8 21 ee             FAB3h:0009h    P CALL 195D
2B3Ch  58                   FAB3h:000Ch    P POP AX
2B3Dh  e2 ed                FAB3h:000Dh    P LOOP 2B2C
2B3Fh  b8 90 06             FAB3h:000Fh    P MOV AX, 0690
2B42h  b9 ff ff             FAB4h:0002h    P MOV CX, FFFF
2B45h  e8 11 ef             FAB4h:0005h    P CALL 1A59
2B48h  59                   FAB4h:0008h    P POP CX
2B49h  5b                   FAB4h:0009h    P POP BX
2B4Ah  58                   FAB4h:000Ah    P POP AX
2B4Bh  c3                   FAB4h:000Bh    P RETN
2B4Ch  50                   FAB4h:000Ch    P PUSH AX
2B4Dh  51                   FAB4h:000Dh    P PUSH CX
2B4Eh  52                   FAB4h:000Eh    P PUSH DX
2B4Fh  e8 dc 00             FAB4h:000Fh    P CALL 2C2E
2B52h  a0 20 01             FAB5h:0002h    P MOV AL, [0120]
2B55h  3c 00                FAB5h:0005h    P CMP AL, 00
2B57h  75 0c                FAB5h:0007h    P JNZ 2B65
2B59h  b8 9b 06             FAB5h:0009h    P MOV AX, 069B
2B5Ch  b9 ff ff             FAB5h:000Ch    P MOV CX, FFFF
2B5Fh  e8 f7 ee             FAB5h:000Fh    P CALL 1A59
2B62h  e9 8f 00             FAB6h:0002h    P JMPN 2BF4
2B65h  e8 19 fd             FAB6h:0005h    P CALL 2881
2B68h  e8 c1 ed             FAB6h:0008h    P CALL 192C
2B6Bh  50                   FAB6h:000Bh    P PUSH AX
2B6Ch  06                   FAB6h:000Ch    P PUSH ES
2B6Dh  53                   FAB6h:000Dh    P PUSH BX
2B6Eh  a1 3c 01             FAB6h:000Eh    P MOV AX, [013C]
2B71h  8e c0                FAB7h:0001h    P MOV ES, AX
2B73h  bb 00 50             FAB7h:0003h    P MOV BX, 5000
2B76h  26 c7 07 00 8e       FAB7h:0006h    P MOV WORD [ES:BX], 8E00
2B7Bh  26 c7 47 02 00 04    FAB7h:000Bh    P MOV WORD [ES:BX+02], 0400
2B81h  5b                   FAB8h:0001h    P POP BX
2B82h  07                   FAB8h:0002h    P POP ES
2B83h  b0 00                FAB8h:0003h    P MOV AL, 00
2B85h  b4 30                FAB8h:0005h    P MOV AH, 30
2B87h  e8 b4 ed             FAB8h:0007h    P CALL 193E
2B8Ah  b8 92 06             FAB8h:000Ah    P MOV AX, 0692
2B8Dh  b9 07 00             FAB8h:000Dh    P MOV CX, 0007
2B90h  e8 c6 ee             FAB9h:0000h    P CALL 1A59
2B93h  b4 00                FAB9h:0003h    P MOV AH, 00
2B95h  a0 20 01             FAB9h:0005h    P MOV AL, [0120]
2B98h  e8 9d ee             FAB9h:0008h    P CALL 1A38
2B9Bh  b0 0d                FAB9h:000Bh    P MOV AL, 0D
2B9Dh  e8 bd ed             FAB9h:000Dh    P CALL 195D
2BA0h  b0 0a                FABAh:0000h    P MOV AL, 0A
2BA2h  e8 b8 ed             FABAh:0002h    P CALL 195D
2BA5h  58                   FABAh:0005h    P POP AX
2BA6h  e8 95 ed             FABAh:0006h    P CALL 193E
2BA9h  a1 2d 01             FABAh:0009h    P MOV AX, [012D]
2BACh  25 00 80             FABAh:000Ch    P AND AX, 8000
2BAFh  74 43                FABAh:000Fh    P JZ 2BF4
2BB1h  b8 77 07             FABBh:0001h    P MOV AX, 0777
2BB4h  b9 ff ff             FABBh:0004h    P MOV CX, FFFF
2BB7h  e8 9f ee             FABBh:0007h    P CALL 1A59
2BBAh  fb                   FABBh:000Ah    P STI
2BBBh  e8 3f 00             FABBh:000Bh    P CALL 2BFD
2BBEh  fa                   FABBh:000Eh    P CLI
2BBFh  c7 06 35 01 00 00    FABBh:000Fh    P MOV WORD [0135], 0000
2BC5h  fb                   FABCh:0005h    P STI
2BC6h  81 3e 35 01 58 02    FABCh:0006h    P CMP WORD [0135], 0258
2BCCh  fa                   FABCh:000Ch    P CLI
2BCDh  73 eb                FABCh:000Dh    P JNC 2BBA
2BCFh  a0 32 01             FABCh:000Fh    P MOV AL, [0132]
2BD2h  3c ff                FABDh:0002h    P CMP AL, FF
2BD4h  75 ef                FABDh:0004h    P JNZ 2BC5
2BD6h  80 3e 33 01 20       FABDh:0006h    P CMP BYTE [0133], 20
2BDBh  75 e8                FABDh:000Bh    P JNZ 2BC5
2BDDh  e8 1a fd             FABDh:000Dh    P CALL 28FA
2BE0h  a1 2d 01             FABEh:0000h    P MOV AX, [012D]
2BE3h  a9 00 40             FABEh:0003h    P TEST AX, 4000
2BE6h  75 0c                FABEh:0006h    P JNZ 2BF4
2BE8h  83 3e 30 01 00       FABEh:0008h    P CMP WORD [0130], +00
2BEDh  75 05                FABEh:000Dh    P JNZ 2BF4
2BEFh  fe c8                FABEh:000Fh    P DEC AL
2BF1h  a3 2d 01             FABFh:0001h    P MOV [012D], AX
2BF4h  c6 06 20 01 00       FABFh:0004h    P MOV BYTE [0120], 00
2BF9h  5a                   FABFh:0009h    P POP DX
2BFAh  59                   FABFh:000Ah    P POP CX
2BFBh  58                   FABFh:000Bh    P POP AX
2BFCh  c3                   FABFh:000Ch    P RETN
2BFDh  50                   FABFh:000Dh    P PUSH AX
2BFEh  53                   FABFh:000Eh    P PUSH BX
2BFFh  51                   FABFh:000Fh    P PUSH CX
2C00h  b5 00                FAC0h:0000h    P MOV CH, 00
2C02h  8a 0e 20 01          FAC0h:0002h    P MOV CL, BYTE [0120]
2C06h  b3 01                FAC0h:0006h    P MOV BL, 01
2C08h  80 3e 32 01 ff       FAC0h:0008h    P CMP BYTE [0132], FF
2C0Dh  74 1b                FAC0h:000Dh    P JZ 2C2A
2C0Fh  b8 e8 03             FAC0h:000Fh    P MOV AX, 03E8
2C12h  80 e3 03             FAC1h:0002h    P AND BL, 03
2C15h  75 03                FAC1h:0005h    P JNZ 2C1A
2C17h  05 e8 03             FAC1h:0007h    P ADD AX, 03E8
2C1Ah  9c                   FAC1h:000Ah    P PUSHF
2C1Bh  fa                   FAC1h:000Bh    P CLI
2C1Ch  e8 55 ef             FAC1h:000Ch    P CALL 1B74
2C1Fh  9d                   FAC1h:000Fh    P POPF
2C20h  fe c3                FAC2h:0000h    P INC BL
2C22h  b8 50 c3             FAC2h:0002h    P MOV AX, C350
2C25h  e8 57 f7             FAC2h:0005h    P CALL 237F
2C28h  e2 de                FAC2h:0008h    P LOOP 2C08
2C2Ah  59                   FAC2h:000Ah    P POP CX
2C2Bh  5b                   FAC2h:000Bh    P POP BX
2C2Ch  58                   FAC2h:000Ch    P POP AX
2C2Dh  c3                   FAC2h:000Dh    P RETN
2C2Eh  06                   FAC2h:000Eh    P PUSH ES
2C2Fh  50                   FAC2h:000Fh    P PUSH AX
2C30h  51                   FAC3h:0000h    P PUSH CX
2C31h  57                   FAC3h:0001h    P PUSH DI
2C32h  fc                   FAC3h:0002h    P CLD
2C33h  a1 3c 01             FAC3h:0003h    P MOV AX, [013C]
2C36h  8e c0                FAC3h:0006h    P MOV ES, AX
2C38h  bf 00 50             FAC3h:0008h    P MOV DI, 5000
2C3Bh  b9 50 00             FAC3h:000Bh    P MOV CX, 0050
2C3Eh  33 c0                FAC3h:000Eh    P XOR AX, AX
2C40h  f3 ab                FAC4h:0000h    P REP STOSW
2C42h  5f                   FAC4h:0002h    P POP DI
2C43h  59                   FAC4h:0003h    P POP CX
2C44h  58                   FAC4h:0004h    P POP AX
2C45h  07                   FAC4h:0005h    P POP ES
2C46h  c3                   FAC4h:0006h    P RETN
2C47h  a1 2d 01             FAC4h:0007h    P MOV AX, [012D]
2C4Ah  50                   FAC4h:000Ah    P PUSH AX
2C4Bh  0d 00 80             FAC4h:000Bh    P OR AX, 8000
2C4Eh  a3 2d 01             FAC4h:000Eh    P MOV [012D], AX
2C51h  b8 83 07             FAC5h:0001h    P MOV AX, 0783
2C54h  b9 0b 00             FAC5h:0004h    P MOV CX, 000B
2C57h  e8 ff ed             FAC5h:0007h    P CALL 1A59
2C5Ah  a1 30 01             FAC5h:000Ah    P MOV AX, [0130]
2C5Dh  e8 d8 ed             FAC5h:000Dh    P CALL 1A38
2C60h  b8 90 06             FAC6h:0000h    P MOV AX, 0690
2C63h  b9 ff ff             FAC6h:0003h    P MOV CX, FFFF
2C66h  e8 f0 ed             FAC6h:0006h    P CALL 1A59
2C69h  58                   FAC6h:0009h    P POP AX
2C6Ah  a3 2d 01             FAC6h:000Ah    P MOV [012D], AX
2C6Dh  c3                   FAC6h:000Dh    P RETN
2C6Eh  50                   FAC6h:000Eh    P PUSH AX
2C6Fh  53                   FAC6h:000Fh    P PUSH BX
2C70h  51                   FAC7h:0000h    P PUSH CX
2C71h  57                   FAC7h:0001h    P PUSH DI
2C72h  56                   FAC7h:0002h    P PUSH SI
2C73h  8b 0e 2d 01          FAC7h:0003h    P MOV CX, WORD [012D]
2C77h  e8 b2 ec             FAC7h:0007h    P CALL 192C
2C7Ah  50                   FAC7h:000Ah    P PUSH AX
2C7Bh  8a c1                FAC7h:000Bh    P MOV AL, CL
2C7Dh  fe c8                FAC7h:000Dh    P DEC AL
2C7Fh  b4 02                FAC7h:000Fh    P MOV AH, 02
2C81h  e8 ba ec             FAC8h:0001h    P CALL 193E
2C84h  b0 2a                FAC8h:0004h    P MOV AL, 2A
2C86h  e8 d4 ec             FAC8h:0006h    P CALL 195D
2C89h  58                   FAC8h:0009h    P POP AX
2C8Ah  e8 b1 ec             FAC8h:000Ah    P CALL 193E
2C8Dh  f7 c1 ff 00          FAC8h:000Dh    P TEST CX, 00FF
2C91h  75 09                FAC9h:0001h    P JNZ 2C9C
2C93h  ff 06 30 01          FAC9h:0003h    P INC WORD [0130]
2C97h  e8 ad ff             FAC9h:0007h    P CALL 2C47
2C9Ah  eb 06                FAC9h:000Ah    P JMPS 2CA2
2C9Ch  f7 c1 00 40          FAC9h:000Ch    P TEST CX, 4000
2CA0h  75 f1                FACAh:0000h    P JNZ 2C93
2CA2h  8b 0e 2d 01          FACAh:0002h    P MOV CX, WORD [012D]
2CA6h  81 e1 ff 00          FACAh:0006h    P AND CX, 00FF
2CAAh  8b f9                FACAh:000Ah    P MOV DI, CX
2CACh  80 f9 00             FACAh:000Ch    P CMP CL, 00
2CAFh  74 23                FACAh:000Fh    P JZ 2CD4
2CB1h  bb ae 08             FACBh:0001h    P MOV BX, 08AE
2CB4h  be 04 00             FACBh:0004h    P MOV SI, 0004
2CB7h  03 de                FACBh:0007h    P ADD BX, SI
2CB9h  e2 fc                FACBh:0009h    P LOOP 2CB7
2CBBh  2b de                FACBh:000Bh    P SUB BX, SI
2CBDh  26 8b 07             FACBh:000Dh    P MOV AX, WORD [ES:BX]
2CC0h  26 8b 4f 02          FACCh:0000h    P MOV CX, WORD [ES:BX+02]
2CC4h  e8 92 ed             FACCh:0004h    P CALL 1A59
2CC7h  d1 e7                FACCh:0007h    P SHL DI, 1
2CC9h  26 ff 95 90 08       FACCh:0009h    P CALL WORD [ES:DI+0890]
2CCEh  5e                   FACCh:000Eh    P POP SI
2CCFh  5f                   FACCh:000Fh    P POP DI
2CD0h  59                   FACDh:0000h    P POP CX
2CD1h  5b                   FACDh:0001h    P POP BX
2CD2h  58                   FACDh:0002h    P POP AX
2CD3h  c3                   FACDh:0003h    P RETN
2CD4h  52                   FACDh:0004h    P PUSH DX
2CD5h  50                   FACDh:0005h    P PUSH AX
2CD6h  ba 76 00             FACDh:0006h    P MOV DX, 0076
2CD9h  b0 0e                FACDh:0009h    P MOV AL, 0E
2CDBh  ee                   FACDh:000Bh    P OUT DX, AL
2CDCh  b8 78 00             FACDh:000Ch    P MOV AX, 0078
2CDFh  e8 a7 f6             FACDh:000Fh    P CALL 2389
2CE2h  ba 76 00             FACEh:0002h    P MOV DX, 0076
2CE5h  b0 0f                FACEh:0005h    P MOV AL, 0F
2CE7h  ee                   FACEh:0007h    P OUT DX, AL
2CE8h  58                   FACEh:0008h    P POP AX
2CE9h  5a                   FACEh:0009h    P POP DX
2CEAh  eb dd                FACEh:000Ah    P JMPS 2CC9
2CECh  8d 06 00 04 b9 00 10 e8 26 f6 b9 02 00 f7 06 2d ? |........&......-|
2CFCh  01 00 40 74 03 b9 3c 00 b8 50 c3 e8 75 f6 e2 f8 ? |..@t..<..P..u...|
2D0Ch  f7 06 2d 01 00 04 75 1e b9 64 00 51 8d 1e 00 04 ? |..-...u..d.Q....|
2D1Ch  b9 00 10 be 00 00 b8 00 00 3b 00 75 0a 83 c6 02 ? |.........;.u....|
2D2Ch  40 e2 f6 59 e2 e5 c3 59 89 36 21 01 a3 23 01 8b ? |@..Y...Y.6!..#..|
2D3Ch  00 a3 25 01 c6 06 20 01 09 c3 ba 60 ff b8 00 00 ? |..%... ....`....|
2D4Ch  ef ba 62 ff b8 10 27 a3 23 01 ef ba 66 ff b8 00 ? |..b...'.#...f...|
2D5Ch  c0 ef bb e8 03 ed a9 20 00 75 0d b1 f0 d2 e9 ed ? |....... .u......|
2D6Ch  a9 20 00 75 1d 4b 75 f3                         ? |. .u.Ku.|
2D74h  f7 06 2d 01 00 08    FAD7h:0004h    P TEST WORD [012D], 0800
2D7Ah  75 10                FAD7h:000Ah    P JNZ 2D8C
2D7Ch  c6 06 20 01 0a       FAD7h:000Ch    P MOV BYTE [0120], 0A
2D81h  83 ea 06             FAD8h:0001h    P SUB DX, +06
2D84h  89 16 21 01          FAD8h:0004h    P MOV WORD [0121], DX
2D88h  ed                   FAD8h:0008h    P IN AX, DX
2D89h  a3 25 01             FAD8h:0009h    P MOV [0125], AX
2D8Ch  eb 4b                FAD8h:000Ch    P JMPS 2DD9
2D8Eh  ba 58 ff             FAD8h:000Eh    P MOV DX, FF58
2D91h  b8 00 00             FAD9h:0001h    P MOV AX, 0000
2D94h  ef                   FAD9h:0004h    P OUT DX, AX
2D95h  ba 5a ff             FAD9h:0005h    P MOV DX, FF5A
2D98h  b8 05 00             FAD9h:0008h    P MOV AX, 0005
2D9Bh  a3 23 01             FAD9h:000Bh    P MOV [0123], AX
2D9Eh  ef                   FAD9h:000Eh    P OUT DX, AX
2D9Fh  ba 5e ff             FAD9h:000Fh    P MOV DX, FF5E

; --- [DATA] 2DA0h-2DAFh  (fysisk FADA0h-FADAFh, 16 B)  nået R=0 P=7  MOV=65% CTRL=0% DB=0% 1B=30% sjelden=0% FF=12% top=15% dist=38% ascii=17% memMOV=8% avgL=2.4 R=0% n=20 [statistik over 2D90h-2DBFh] ---
2DA0h  5e ff b8 08 c0 ef ba 60 ff b8 00 00 ef ba 62 ff |^......`......b.|

; --- [KODE] 2DB0h-2DDFh  (fysisk FADB0h-FADDFh, 48 B)  nået R=0 P=22  MOV=48% CTRL=0% DB=0% 1B=29% sjelden=0% FF=10% top=10% dist=56% ascii=19% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 2DA0h-2DCFh] ---
2DB0h  b8 10 27             FADBh:0000h    P MOV AX, 2710
2DB3h  ef                   FADBh:0003h    P OUT DX, AX
2DB4h  ba 66 ff             FADBh:0004h    P MOV DX, FF66
2DB7h  b8 00 c0             FADBh:0007h    P MOV AX, C000
2DBAh  05 01 00             FADBh:000Ah    P ADD AX, 0001
2DBDh  ef                   FADBh:000Dh    P OUT DX, AX
2DBEh  ba 5e ff             FADBh:000Eh    P MOV DX, FF5E
2DC1h  bb 50 c3             FADCh:0001h    P MOV BX, C350
2DC4h  ed                   FADCh:0004h    P IN AX, DX
2DC5h  a9 20 00             FADCh:0005h    P TEST AX, 0020
2DC8h  75 aa                FADCh:0008h    P JNZ 2D74
2DCAh  b1 f0                FADCh:000Ah    P MOV CL, F0
2DCCh  d2 e9                FADCh:000Ch    P SHR CL, CL
2DCEh  ed                   FADCh:000Eh    P IN AX, DX
2DCFh  a9 20 00             FADCh:000Fh    P TEST AX, 0020
2DD2h  75 05                FADDh:0002h    P JNZ 2DD9
2DD4h  4b                   FADDh:0004h    P DEC BX
2DD5h  75 f3                FADDh:0005h    P JNZ 2DCA
2DD7h  eb 9b                FADDh:0007h    P JMPS 2D74
2DD9h  ba 60 ff             FADDh:0009h    P MOV DX, FF60
2DDCh  b8 00 00             FADDh:000Ch    P MOV AX, 0000
2DDFh  ef                   FADDh:000Fh    P OUT DX, AX

; --- [DATA] 2DE0h-2DEFh  (fysisk FADE0h-FADEFh, 16 B)  nået R=0 P=7  MOV=43% CTRL=0% DB=0% 1B=33% sjelden=0% FF=8% top=12% dist=50% ascii=19% memMOV=0% avgL=2.2 R=0% n=21 [statistik over 2DD0h-2DFFh] ---
2DE0h  ba 62 ff b8 10 27 ef ba 66 ff b8 00 c0 ef ba 58 |.b...'..f......X|

; --- [KODE] 2DF0h-2E2Fh  (fysisk FADF0h-FAE2Fh, 64 B)  nået R=0 P=13  MOV=41% CTRL=9% DB=0% 1B=41% sjelden=0% FF=6% top=12% dist=44% ascii=17% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 2DE0h-2E0Fh] ---
2DF1h  b8 00 00             FADFh:0001h    P MOV AX, 0000
2DF4h  ef                   FADFh:0004h    P OUT DX, AX
2DF5h  83 c2 02             FADFh:0005h    P ADD DX, +02
2DF8h  b8 e8 03             FADFh:0008h    P MOV AX, 03E8
2DFBh  ef                   FADFh:000Bh    P OUT DX, AX
2DFCh  83 c2 02             FADFh:000Ch    P ADD DX, +02
2DFFh  ef                   FADFh:000Fh    P OUT DX, AX
2E00h  83 c2 02             FAE0h:0000h    P ADD DX, +02
2E03h  b8 02 c0             FAE0h:0003h    P MOV AX, C002
2E06h  ef                   FAE0h:0006h    P OUT DX, AX
2E07h  b8 50 c3             FAE0h:0007h    P MOV AX, C350
2E0Ah  e8 72 f5             FAE0h:000Ah    P CALL 237F
2E0Dh  c3                   FAE0h:000Dh    P RETN
2E0Eh  50 53 51 52 ba c0 ff b1 04 8c db 81 e3 ff 0f d3 ? |PSQR............|
2E1Eh  e3 b8 00 04 03 c3 ef 8c d8 25 00 f0 86 c4 d2 e8 ? |.........%......|
2E2Eh  83 c2                                           ? |..|

; --- [DATA] 2E30h-2E3Fh  (fysisk FAE30h-FAE3Fh, 16 B)  intet nået  MOV=19% CTRL=0% DB=0% 1B=19% sjelden=0% FF=0% top=10% dist=44% ascii=6% memMOV=0% avgL=2.2 R=0% n=21 [statistik over 2E20h-2E4Fh] ---
2E30h  02 ef b8 00 24 03 c3 83 c2 02 ef 8c d8 25 00 f0 |....$........%..|

; --- [KODE] 2E40h-2E6Fh  (fysisk FAE40h-FAE6Fh, 48 B)  intet nået  MOV=32% CTRL=0% DB=0% 1B=23% sjelden=0% FF=2% top=10% dist=60% ascii=4% memMOV=0% avgL=2.3 R=0% n=22 [statistik over 2E30h-2E5Fh] ---
2E40h  86 c4 d2 e8 83 c2 02 ef b8 00 10 d1 e0 83 c2 02 ? |................|
2E50h  ef b8 06 b6 83 c2 02 ef ba d0 ff b1 04 8c db 81 ? |................|
2E60h  e3 ff 0f d3 e3 b8 00 04 05 ff 1f 03 c3 ef 8c d8 ? |................|

; --- [DATA] 2E70h-2E7Fh  (fysisk FAE70h-FAE7Fh, 16 B)  intet nået  MOV=20% CTRL=0% DB=0% 1B=15% sjelden=0% FF=6% top=8% dist=50% ascii=6% memMOV=0% avgL=2.2 R=0% n=20 [statistik over 2E60h-2E8Fh] ---
2E70h  25 00 f0 86 c4 d2 e8 83 c2 02 ef b8 00 44 05 ff |%............D..|

; --- [UKLAR] 2E80h-2E8Fh  (fysisk FAE80h-FAE8Fh, 16 B)  intet nået  MOV=19% CTRL=0% DB=0% 1B=19% sjelden=0% FF=2% top=8% dist=52% ascii=6% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 2E70h-2E9Fh] ---
2E80h  1f 03 c3 83 c2 02 ef 8c d8 25 00 f0 86 c4 d2 e8 ? |.........%......|

; --- [KODE] 2E90h-2F5Fh  (fysisk FAE90h-FAF5Fh, 208 B)  intet nået  MOV=21% CTRL=8% DB=0% 1B=38% sjelden=0% FF=0% top=8% dist=58% ascii=12% memMOV=0% avgL=2.0 R=0% n=24 [statistik over 2E80h-2EAFh] ---
2E90h  83 c2 02 ef b8 00 10 d1 e0 83 c2 02 ef b8 06 da ? |................|
2EA0h  83 c2 02 ef 5a 59 5b 58 c3 b8 00 24 b9 00 10 e8 ? |....ZY[X...$....|
2EB0h  7e f4 b8 00 44 b9 00 10 e8 75 f4 e8 50 ff b8 d0 ? |~...D....u..P...|
2EC0h  07 e8 bb f4 ba c8 ff ed 3d 00 00 75 09 ba d8 ff ? |........=..u....|
2ED0h  ed 3d 00 00 74 1b f7 06 2d 01 00 08 75 12 c6 06 ? |.=..t...-...u...|
2EE0h  20 01 04 89 16 21 01 c7 06 23 01 00 00 a3 25 01 ? | ....!...#....%.|
2EF0h  c3 b8 00 04 bb 00 24 b9 00 10 e8 45 f4 3c 00 74 ? |......$....E.<.t|
2F00h  06 c6 06 20 01 03 c3 b8 00 04 bb 00 44 b9 00 10 ? |... ........D...|
2F10h  e8 2f f4 3c 00 74 ef eb e8 50 e8 7c f3 a3 39 01 ? |./.<.t...P.|..9.|
2F20h  58 cf fb b8 50 c3 e8 56 f4 fa f7 06 2d 01 00 08 ? |X...P..V....-...|
2F30h  75 1b a1 39 01 3d ff ff 75 06 c6 06 20 01 06 c3 ? |u..9.=..u... ...|
2F40h  3d 24 00 74 08 c6 06 20 01 0b a3 21 01 c3 52 50 ? |=$.t... ...!..RP|
2F50h  ba 60 ff b8 00 00 ef ba 62 ff b8 01 00 ef ba 66 ? |.`......b......f|

; --- [UKLAR] 2F60h-2F7Fh  (fysisk FAF60h-FAF7Fh, 32 B)  intet nået  MOV=62% CTRL=5% DB=0% 1B=38% sjelden=0% FF=10% top=17% dist=56% ascii=17% memMOV=15% avgL=2.3 R=0% n=21 [statistik over 2F50h-2F7Fh] ---
2F60h  ff b8 00 e0 ef 58 5a c3 1e 06 c7 06 39 01 ff ff ? |.....XZ.....9...|
2F70h  2e a1 00 00 8e d8 b8 00 00 8e c0 be d7 09 bf 4c ? |...............L|

; --- [KODE] 2F80h-300Fh  (fysisk FAF80h-FB00Fh, 144 B)  nået R=0 P=25  MOV=43% CTRL=9% DB=0% 1B=39% sjelden=0% FF=4% top=17% dist=71% ascii=10% memMOV=10% avgL=2.1 R=0% n=23 [statistik over 2F70h-2F9Fh] ---
2F80h  00 b9 04 00 fc eb 00 f3 a4 07 1f ba 28 ff ed 50 ? |............(..P|
2F90h  b8 fc 00 ef e8 b7 ff fb b8 a0 0f e8 e1 f3 fa    ? |...............|
2F9Fh  58                   FAF9h:000Fh    P POP AX
2FA0h  ba 28 ff             FAFAh:0000h    P MOV DX, FF28
2FA3h  ef                   FAFAh:0003h    P OUT DX, AX
2FA4h  e8 38 f3             FAFAh:0004h    P CALL 22DF
2FA7h  f7 06 2d 01 00 08    FAFAh:0007h    P TEST WORD [012D], 0800
2FADh  75 0d                FAFAh:000Dh    P JNZ 2FBC
2FAFh  a1 39 01             FAFAh:000Fh    P MOV AX, [0139]
2FB2h  3d ff ff             FAFBh:0002h    P CMP AX, FFFF
2FB5h  75 06                FAFBh:0005h    P JNZ 2FBD
2FB7h  c6 06 20 01 0c       FAFBh:0007h    P MOV BYTE [0120], 0C
2FBCh  c3                   FAFBh:000Ch    P RETN
2FBDh  3d 08 00             FAFBh:000Dh    P CMP AX, 0008
2FC0h  74 09                FAFCh:0000h    P JZ 2FCB
2FC2h  c6 06 20 01 0d       FAFCh:0002h    P MOV BYTE [0120], 0D
2FC7h  a3 21 01             FAFCh:0007h    P MOV [0121], AX
2FCAh  c3                   FAFCh:000Ah    P RETN
2FCBh  c3                   FAFCh:000Bh    P RETN
2FCCh  f7 06 2d 01 00 08 75 1f a0 65 00 3c aa 75 0a b8 ? |..-...u..e.<.u..|
2FDCh  6f 0a b9 14 00 e8 75 ea c3 3c 00 74 0a c6 06 20 ? |o.....u..<.t... |
2FECh  01 11 b4 00 a3 25 01 c3 ba 76 00 b0 0b ee ba 70 ? |.....%...v.....p|
2FFCh  00 ec 50 b3 00                                  ? |..P..|
3001h  8a c3                FB00h:0001h    P MOV AL, BL
3003h  ee                   FB00h:0003h    P OUT DX, AL
3004h  f6 d0                FB00h:0004h    P NOT AL
3006h  ec                   FB00h:0006h    P IN AL, DX
3007h  3a c3                FB00h:0007h    P CMP AL, BL
3009h  75 2d                FB00h:0009h    P JNZ 3038
300Bh  80 fb 00             FB00h:000Bh    P CMP BL, 00
300Eh  75 04                FB00h:000Eh    P JNZ 3014

; --- [DATA] 3010h-301Fh  (fysisk FB010h-FB01Fh, 16 B)  nået R=0 P=9  MOV=20% CTRL=0% DB=0% 1B=16% sjelden=0% FF=4% top=8% dist=50% ascii=19% memMOV=0% avgL=1.9 R=0% n=25 [statistik over 3000h-302Fh] ---
3010h  b3 01 eb ed d0 e3 73 e9 b3 ff 8a c3 ee f6 d0 ec |......s.........|

; --- [KODE] 3020h-339Fh  (fysisk FB020h-FB39Fh, 896 B)  nået R=0 P=282  MOV=21% CTRL=4% DB=0% 1B=25% sjelden=0% FF=4% top=6% dist=67% ascii=19% memMOV=0% avgL=2.0 R=0% n=24 [statistik over 3010h-303Fh] ---
3020h  3a c3                FB02h:0000h    P CMP AL, BL
3022h  75 14                FB02h:0002h    P JNZ 3038
3024h  80 fb ff             FB02h:0004h    P CMP BL, FF
3027h  75 04                FB02h:0007h    P JNZ 302D
3029h  b3 fe                FB02h:0009h    P MOV BL, FE
302Bh  eb ed                FB02h:000Bh    P JMPS 301A
302Dh  d0 e3                FB02h:000Dh    P SHL BL, 1
302Fh  72 e9                FB02h:000Fh    P JC 301A
3031h  58                   FB03h:0001h    P POP AX
3032h  ee                   FB03h:0002h    P OUT DX, AL
3033h  ba 30 02             FB03h:0003h    P MOV DX, 0230
3036h  ef                   FB03h:0006h    P OUT DX, AX
3037h  c3                   FB03h:0007h    P RETN
3038h  f7 06 2d 01 00 04    FB03h:0008h    P TEST WORD [012D], 0400
303Eh  75 f1                FB03h:000Eh    P JNZ 3031
3040h  c6 06 20 01 12       FB04h:0000h    P MOV BYTE [0120], 12
3045h  b4 00                FB04h:0005h    P MOV AH, 00
3047h  b7 00                FB04h:0007h    P MOV BH, 00
3049h  89 1e 23 01          FB04h:0009h    P MOV WORD [0123], BX
304Dh  a3 25 01             FB04h:000Dh    P MOV [0125], AX
3050h  eb df                FB05h:0000h    P JMPS 3031
3052h  b8 00 00 b3 00 b7 03 b9 20 00                   ? |........ .|
305Ch  50                   FB05h:000Ch    P PUSH AX
305Dh  e8 0b 2d             FB05h:000Dh    P CALL 5D6B
3060h  02 d8                FB06h:0000h    P ADD BL, AL
3062h  58                   FB06h:0002h    P POP AX
3063h  fe c0                FB06h:0003h    P INC AL
3065h  e2 f5                FB06h:0005h    P LOOP 305C
3067h  fe c4                FB06h:0007h    P INC AH
3069h  b0 00                FB06h:0009h    P MOV AL, 00
306Bh  b9 20 00             FB06h:000Bh    P MOV CX, 0020
306Eh  fe cf                FB06h:000Eh    P DEC BH
3070h  75 ea                FB07h:0000h    P JNZ 305C
3072h  80 fb aa             FB07h:0002h    P CMP BL, AA
3075h  74 13                FB07h:0005h    P JZ 308A
3077h  f7 06 2d 01 00 04    FB07h:0007h    P TEST WORD [012D], 0400
307Dh  75 0b                FB07h:000Dh    P JNZ 308A
307Fh  c6 06 20 01 13       FB07h:000Fh    P MOV BYTE [0120], 13
3084h  b7 00                FB08h:0004h    P MOV BH, 00
3086h  89 1e 25 01          FB08h:0006h    P MOV WORD [0125], BX
308Ah  c3                   FB08h:000Ah    P RETN
308Bh  f7 06 2d 01 00 10 75 1f ba 60 02 bb fb 0a b9 04 ? |..-...u..`......|
309Bh  00 26 8a 07 ee b8 0f 00 e8 e3 f2 43 ec 24 60 26 ? |.&.........C.$`&|
30ABh  3a 07 75 41 43 e2 ea ba 50 02 b3 00 8a c3 ee a1 ? |:.uAC...P.......|
30BBh  35 01 ec 3a c3 75 42 80 fb 00 75 04 b3 01 eb ec ? |5..:.uB...u.....|
30CBh  d0 e3 73 e8 b3 ff                               ? |..s...|
30D1h  8a c3                FB0Dh:0001h    P MOV AL, BL
30D3h  ee                   FB0Dh:0003h    P OUT DX, AL
30D4h  a1 35 01             FB0Dh:0004h    P MOV AX, [0135]
30D7h  ec                   FB0Dh:0007h    P IN AL, DX
30D8h  3a c3                FB0Dh:0008h    P CMP AL, BL
30DAh  75 28                FB0Dh:000Ah    P JNZ 3104
30DCh  80 fb ff             FB0Dh:000Ch    P CMP BL, FF
30DFh  75 04                FB0Dh:000Fh    P JNZ 30E5
30E1h  b3 fe                FB0Eh:0001h    P MOV BL, FE
30E3h  eb ec                FB0Eh:0003h    P JMPS 30D1
30E5h  d0 e3                FB0Eh:0005h    P SHL BL, 1
30E7h  72 e8                FB0Eh:0007h    P JC 30D1
30E9h  ba 60 02             FB0Eh:0009h    P MOV DX, 0260
30ECh  32 c0                FB0Eh:000Ch    P XOR AL, AL
30EEh  ee                   FB0Eh:000Eh    P OUT DX, AL
30EFh  c3                   FB0Eh:000Fh    P RETN
30F0h  f7 06 2d 01 00 08 75 ba 26 8a 27 8a dc c6 06 20 ? |..-...u.&.'.... |
3100h  01 18 eb 0d                                     ? |....|
3104h  f7 06 2d 01 00 04    FB10h:0004h    P TEST WORD [012D], 0400
310Ah  75 dd                FB10h:000Ah    P JNZ 30E9
310Ch  c6 06 20 01 19       FB10h:000Ch    P MOV BYTE [0120], 19
3111h  32 e4                FB11h:0001h    P XOR AH, AH
3113h  32 ff                FB11h:0003h    P XOR BH, BH
3115h  89 1e 23 01          FB11h:0005h    P MOV WORD [0123], BX
3119h  a3 25 01             FB11h:0009h    P MOV [0125], AX
311Ch  eb cb                FB11h:000Ch    P JMPS 30E9
311Eh  50 1e 2e 8e 1e 02 00 60 c6 06 78 64 ff bb 0a 64 ? |P......`..xd...d|
312Eh  80 3e 78 64 01 74 12 b8 70 07 b9 ff ff 85 47 02 ? |.>xd.t..p.....G.|
313Eh  74 07 e2 f9 c6 06 78 64 00 8b 07 a3 76 64 25 00 ? |t.....xd....vd%.|
314Eh  f0 8b 4f 02 0b c1 89 47 02 ba 00 01 ec 8b 47 02 ? |..O....G......G.|
315Eh  0b c0 75 f9 e8 34 f1 61 1f 58 cf                ? |..u..4.a.X.|
3169h  c6 06 78 64 00       FB16h:0009h    P MOV BYTE [6478], 00
316Eh  ba 00 01             FB16h:000Eh    P MOV DX, 0100
3171h  ec                   FB17h:0001h    P IN AL, DX
3172h  b9 ff ff             FB17h:0002h    P MOV CX, FFFF
3175h  fb                   FB17h:0005h    P STI
3176h  80 3e 78 64 ff       FB17h:0006h    P CMP BYTE [6478], FF
317Bh  fa                   FB17h:000Bh    P CLI
317Ch  74 0a                FB17h:000Ch    P JZ 3188
317Eh  e2 f5                FB17h:000Eh    P LOOP 3175
3180h  c6 06 20 01 27       FB18h:0000h    P MOV BYTE [0120], 27
3185h  b0 ff                FB18h:0005h    P MOV AL, FF
3187h  c3                   FB18h:0007h    P RETN
3188h  b0 00                FB18h:0008h    P MOV AL, 00
318Ah  c3                   FB18h:000Ah    P RETN
318Bh  c7 07 00 00          FB18h:000Bh    P MOV WORD [BX], 0000
318Fh  c7 47 02 80 00       FB18h:000Fh    P MOV WORD [BX+02], 0080
3194h  ba 00 01             FB19h:0004h    P MOV DX, 0100
3197h  ec                   FB19h:0007h    P IN AL, DX
3198h  b9 e8 03             FB19h:0008h    P MOV CX, 03E8
319Bh  e2 fe                FB19h:000Bh    P LOOP 319B
319Dh  bb 0a 64             FB19h:000Dh    P MOV BX, 640A
31A0h  c7 07 00 00          FB1Ah:0000h    P MOV WORD [BX], 0000
31A4h  c7 47 02 00 00       FB1Ah:0004h    P MOV WORD [BX+02], 0000
31A9h  e8 bd ff             FB1Ah:0009h    P CALL 3169
31ACh  c3                   FB1Ah:000Ch    P RETN
31ADh  ba 20 02 ec f6 d0 a8 10 75 0a b8 0e 0b b9 ff ff ? |. ......u.......|
31BDh  e8 99 e8 c3 1e 06 b8 00 30 8e d8 bb f6 ff c7 07 ? |........0.......|
31CDh  00 00 c7 47 06 e0 ff c7 47 08 03 00 bb e0 ff    ? |...G....G......|
31DCh  2e a1 02 00          FB1Dh:000Ch    P MOV AX, [CS:0002]
31E0h  50                   FB1Eh:0000h    P PUSH AX
31E1h  b1 0c                FB1Eh:0001h    P MOV CL, 0C
31E3h  d3 e8                FB1Eh:0003h    P SHR AX, CL
31E5h  89 47 06             FB1Eh:0005h    P MOV WORD [BX+06], AX
31E8h  58                   FB1Eh:0008h    P POP AX
31E9h  b1 04                FB1Eh:0009h    P MOV CL, 04
31EBh  d3 e0                FB1Eh:000Bh    P SHL AX, CL
31EDh  89 47 04             FB1Eh:000Dh    P MOV WORD [BX+04], AX
31F0h  c7 47 02 0a 64       FB1Fh:0000h    P MOV WORD [BX+02], 640A
31F5h  c7 07 01 00          FB1Fh:0005h    P MOV WORD [BX], 0001
31F9h  83 fb e0             FB1Fh:0009h    P CMP BX, -20
31FCh  75 0a                FB1Fh:000Ch    P JNZ 3208
31FEh  bb 00 60             FB1Fh:000Eh    P MOV BX, 6000
3201h  b8 00 f0             FB20h:0001h    P MOV AX, F000
3204h  8e d8                FB20h:0004h    P MOV DS, AX
3206h  eb d4                FB20h:0006h    P JMPS 31DC
3208h  2e a1 02 00          FB20h:0008h    P MOV AX, [CS:0002]
320Ch  8e c0                FB20h:000Ch    P MOV ES, AX
320Eh  2e a1 00 00          FB20h:000Eh    P MOV AX, [CS:0000]
3212h  8e d8                FB21h:0002h    P MOV DS, AX
3214h  bf 0a 64             FB21h:0004h    P MOV DI, 640A
3217h  be 92 0b             FB21h:0007h    P MOV SI, 0B92
321Ah  b9 10 00             FB21h:000Ah    P MOV CX, 0010
321Dh  fc                   FB21h:000Dh    P CLD
321Eh  f3 a4                FB21h:000Eh    P REP MOVSB
3220h  33 c0                FB22h:0000h    P XOR AX, AX
3222h  8e c0                FB22h:0002h    P MOV ES, AX
3224h  bf 94 00             FB22h:0004h    P MOV DI, 0094
3227h  b8 0e 1b             FB22h:0007h    P MOV AX, 1B0E
322Ah  ab                   FB22h:000Ah    P STOSW
322Bh  8c c8                FB22h:000Bh    P MOV AX, CS
322Dh  ab                   FB22h:000Dh    P STOSW
322Eh  07                   FB22h:000Eh    P POP ES
322Fh  1f                   FB22h:000Fh    P POP DS
3230h  ba 02 00             FB23h:0000h    P MOV DX, 0002
3233h  ec                   FB23h:0003h    P IN AL, DX
3234h  50                   FB23h:0004h    P PUSH AX
3235h  b0 df                FB23h:0005h    P MOV AL, DF
3237h  ee                   FB23h:0007h    P OUT DX, AL
3238h  b8 00 24             FB23h:0008h    P MOV AX, 2400
323Bh  b9 08 00             FB23h:000Bh    P MOV CX, 0008
323Eh  e8 ef f0             FB23h:000Eh    P CALL 2330
3241h  c6 06 78 64 01       FB24h:0001h    P MOV BYTE [6478], 01
3246h  ba 00 01             FB24h:0006h    P MOV DX, 0100
3249h  ec                   FB24h:0009h    P IN AL, DX
324Ah  b9 ff ff             FB24h:000Ah    P MOV CX, FFFF
324Dh  e8 25 ff             FB24h:000Dh    P CALL 3175
3250h  3c ff                FB25h:0000h    P CMP AL, FF
3252h  75 03                FB25h:0002h    P JNZ 3257
3254h  e9 02 01             FB25h:0004h    P JMPN 3359
3257h  1e                   FB25h:0007h    P PUSH DS
3258h  06                   FB25h:0008h    P PUSH ES
3259h  1f                   FB25h:0009h    P POP DS
325Ah  07                   FB25h:000Ah    P POP ES
325Bh  bf 1a 64             FB25h:000Bh    P MOV DI, 641A
325Eh  be a2 0b             FB25h:000Eh    P MOV SI, 0BA2
3261h  b9 12 00             FB26h:0001h    P MOV CX, 0012
3264h  f3 a4                FB26h:0004h    P REP MOVSB
3266h  1e                   FB26h:0006h    P PUSH DS
3267h  06                   FB26h:0007h    P PUSH ES
3268h  1f                   FB26h:0008h    P POP DS
3269h  07                   FB26h:0009h    P POP ES
326Ah  bb 0a 64             FB26h:000Ah    P MOV BX, 640A
326Dh  c7 07 00 00          FB26h:000Dh    P MOV WORD [BX], 0000
3271h  c7 47 02 00 01       FB27h:0001h    P MOV WORD [BX+02], 0100
3276h  e8 f0 fe             FB27h:0006h    P CALL 3169
3279h  3c ff                FB27h:0009h    P CMP AL, FF
327Bh  75 03                FB27h:000Bh    P JNZ 3280
327Dh  e9 d9 00             FB27h:000Dh    P JMPN 3359
3280h  bb 1a 64             FB28h:0000h    P MOV BX, 641A
3283h  c7 07 00 00          FB28h:0003h    P MOV WORD [BX], 0000
3287h  c7 47 02 07 e0       FB28h:0007h    P MOV WORD [BX+02], E007
328Ch  c7 47 04 00 00       FB28h:000Ch    P MOV WORD [BX+04], 0000
3291h  bb 0a 64             FB29h:0001h    P MOV BX, 640A
3294h  c7 07 00 00          FB29h:0004h    P MOV WORD [BX], 0000
3298h  c7 47 02 00 01       FB29h:0008h    P MOV WORD [BX+02], 0100
329Dh  e8 c9 fe             FB29h:000Dh    P CALL 3169
32A0h  3c ff                FB2Ah:0000h    P CMP AL, FF
32A2h  75 03                FB2Ah:0002h    P JNZ 32A7
32A4h  e9 b2 00             FB2Ah:0004h    P JMPN 3359
32A7h  bb 1a 64             FB2Ah:0007h    P MOV BX, 641A
32AAh  8b 07                FB2Ah:000Ah    P MOV AX, WORD [BX]
32ACh  a9 00 20             FB2Ah:000Ch    P TEST AX, 2000
32AFh  75 03                FB2Ah:000Fh    P JNZ 32B4
32B1h  e9 ce 00             FB2Bh:0001h    P JMPN 3382
32B4h  bb 0a 64             FB2Bh:0004h    P MOV BX, 640A
32B7h  e8 d1 fe             FB2Bh:0007h    P CALL 318B
32BAh  3c ff                FB2Bh:000Ah    P CMP AL, FF
32BCh  75 03                FB2Bh:000Ch    P JNZ 32C1
32BEh  e9 98 00             FB2Bh:000Eh    P JMPN 3359
32C1h  1e                   FB2Ch:0001h    P PUSH DS
32C2h  06                   FB2Ch:0002h    P PUSH ES
32C3h  1f                   FB2Ch:0003h    P POP DS
32C4h  07                   FB2Ch:0004h    P POP ES
32C5h  bf 1a 64             FB2Ch:0005h    P MOV DI, 641A
32C8h  be a2 0b             FB2Ch:0008h    P MOV SI, 0BA2
32CBh  b9 12 00             FB2Ch:000Bh    P MOV CX, 0012
32CEh  f3 a4                FB2Ch:000Eh    P REP MOVSB
32D0h  1e                   FB2Dh:0000h    P PUSH DS
32D1h  06                   FB2Dh:0001h    P PUSH ES
32D2h  1f                   FB2Dh:0002h    P POP DS
32D3h  07                   FB2Dh:0003h    P POP ES
32D4h  e4 72                FB2Dh:0004h    P IN AL, 72
32D6h  a8 80                FB2Dh:0006h    P TEST AL, 80
32D8h  75 07                FB2Dh:0008h    P JNZ 32E1
32DAh  bb 1a 64             FB2Dh:000Ah    P MOV BX, 641A
32DDh  c6 47 09 52          FB2Dh:000Dh    P MOV BYTE [BX+09], 52
32E1h  bb 0a 64             FB2Eh:0001h    P MOV BX, 640A
32E4h  c7 07 00 00          FB2Eh:0004h    P MOV WORD [BX], 0000
32E8h  c7 47 02 00 01       FB2Eh:0008h    P MOV WORD [BX+02], 0100
32EDh  e8 79 fe             FB2Eh:000Dh    P CALL 3169
32F0h  3c ff                FB2Fh:0000h    P CMP AL, FF
32F2h  74 65                FB2Fh:0002h    P JZ 3359
32F4h  1e                   FB2Fh:0004h    P PUSH DS
32F5h  06                   FB2Fh:0005h    P PUSH ES
32F6h  1f                   FB2Fh:0006h    P POP DS
32F7h  07                   FB2Fh:0007h    P POP ES
32F8h  bf 4c 64             FB2Fh:0008h    P MOV DI, 644C
32FBh  be cc 0b             FB2Fh:000Bh    P MOV SI, 0BCC
32FEh  b9 20 00             FB2Fh:000Eh    P MOV CX, 0020
3301h  f3 a4                FB30h:0001h    P REP MOVSB
3303h  bf 1a 64             FB30h:0003h    P MOV DI, 641A
3306h  be b4 0b             FB30h:0006h    P MOV SI, 0BB4
3309h  b9 10 00             FB30h:0009h    P MOV CX, 0010
330Ch  f3 a4                FB30h:000Ch    P REP MOVSB
330Eh  bf 38 64             FB30h:000Eh    P MOV DI, 6438
3311h  be c4 0b             FB31h:0001h    P MOV SI, 0BC4
3314h  b9 08 00             FB31h:0004h    P MOV CX, 0008
3317h  f3 a4                FB31h:0007h    P REP MOVSB
3319h  1e                   FB31h:0009h    P PUSH DS
331Ah  06                   FB31h:000Ah    P PUSH ES
331Bh  1f                   FB31h:000Bh    P POP DS
331Ch  07                   FB31h:000Ch    P POP ES
331Dh  bb 0a 64             FB31h:000Dh    P MOV BX, 640A
3320h  c7 07 00 00          FB32h:0000h    P MOV WORD [BX], 0000
3324h  c7 47 02 10 01       FB32h:0004h    P MOV WORD [BX+02], 0110
3329h  e8 3d fe             FB32h:0009h    P CALL 3169
332Ch  3c ff                FB32h:000Ch    P CMP AL, FF
332Eh  74 29                FB32h:000Eh    P JZ 3359
3330h  bb 1a 64             FB33h:0000h    P MOV BX, 641A
3333h  8b 07                FB33h:0003h    P MOV AX, WORD [BX]
3335h  a9 00 20             FB33h:0005h    P TEST AX, 2000
3338h  74 5b                FB33h:0008h    P JZ 3395
333Ah  bb 4c 64             FB33h:000Ah    P MOV BX, 644C
333Dh  8b 07                FB33h:000Dh    P MOV AX, WORD [BX]
333Fh  a9 00 20             FB33h:000Fh    P TEST AX, 2000
3342h  74 64                FB34h:0002h    P JZ 33A8
3344h  b8 00 04             FB34h:0004h    P MOV AX, 0400
3347h  bb 00 24             FB34h:0007h    P MOV BX, 2400
334Ah  b9 08 00             FB34h:000Ah    P MOV CX, 0008
334Dh  e8 f2 ef             FB34h:000Dh    P CALL 2342
3350h  3c 00                FB35h:0000h    P CMP AL, 00
3352h  74 05                FB35h:0002h    P JZ 3359
3354h  c6 06 20 01 26       FB35h:0004h    P MOV BYTE [0120], 26
3359h  bb 0a 64             FB35h:0009h    P MOV BX, 640A
335Ch  c7 07 00 00          FB35h:000Ch    P MOV WORD [BX], 0000
3360h  c7 47 02 80 00       FB36h:0000h    P MOV WORD [BX+02], 0080
3365h  ba 00 01             FB36h:0005h    P MOV DX, 0100
3368h  ec                   FB36h:0008h    P IN AL, DX
3369h  fb                   FB36h:0009h    P STI
336Ah  b9 e8 03             FB36h:000Ah    P MOV CX, 03E8
336Dh  e2 fe                FB36h:000Dh    P LOOP 336D
336Fh  fa                   FB36h:000Fh    P CLI
3370h  80 3e 20 01 05       FB37h:0000h    P CMP BYTE [0120], 05
3375h  75 05                FB37h:0005h    P JNZ 337C
3377h  c6 06 20 01 00       FB37h:0007h    P MOV BYTE [0120], 00
337Ch  ba 02 00             FB37h:000Ch    P MOV DX, 0002
337Fh  58                   FB37h:000Fh    P POP AX
3380h  ee                   FB38h:0000h    P OUT DX, AL
3381h  c3                   FB38h:0001h    P RETN
3382h  f7 06 2d 01 00 08    FB38h:0002h    P TEST WORD [012D], 0800
3388h  75 cf                FB38h:0008h    P JNZ 3359
338Ah  c6 06 20 01 24       FB38h:000Ah    P MOV BYTE [0120], 24
338Fh  a3 25 01             FB38h:000Fh    P MOV [0125], AX
3392h  e9 c4 ff             FB39h:0002h    P JMPN 3359
3395h  f7 06 2d 01 00 08    FB39h:0005h    P TEST WORD [012D], 0800
339Bh  75 bc                FB39h:000Bh    P JNZ 3359
339Dh  c6 06 20 01 25       FB39h:000Dh    P MOV BYTE [0120], 25

; --- [UKLAR] 33A0h-33AFh  (fysisk FB3A0h-FB3AFh, 16 B)  nået R=0 P=4  MOV=25% CTRL=0% DB=0% 1B=31% sjelden=0% FF=6% top=15% dist=50% ascii=31% memMOV=100% avgL=2.9 R=0% n=16 [statistik over 3390h-33BFh] ---
33A2h  a3 25 01             FB3Ah:0002h    P ? MOV [0125], AX
33A5h  e9 b1 ff             FB3Ah:0005h    P ? JMPN 3359
33A8h  f7 06 2d 01 00 08    FB3Ah:0008h    P ? TEST WORD [012D], 0800
33AEh  75 a9                FB3Ah:000Eh    P ? JNZ 3359

; --- [KODE] 33B0h-33CFh  (fysisk FB3B0h-FB3CFh, 32 B)  nået R=0 P=15  MOV=47% CTRL=0% DB=0% 1B=32% sjelden=0% FF=4% top=10% dist=67% ascii=25% memMOV=44% avgL=2.5 R=0% n=19 [statistik over 33A0h-33CFh] ---
33B0h  c6 06 20 01 28       FB3Bh:0000h    P MOV BYTE [0120], 28
33B5h  a3 25 01             FB3Bh:0005h    P MOV [0125], AX
33B8h  e9 9e ff             FB3Bh:0008h    P JMPN 3359
33BBh  50                   FB3Bh:000Bh    P PUSH AX
33BCh  51                   FB3Bh:000Ch    P PUSH CX
33BDh  56                   FB3Bh:000Dh    P PUSH SI
33BEh  57                   FB3Bh:000Eh    P PUSH DI
33BFh  1e                   FB3Bh:000Fh    P PUSH DS
33C0h  06                   FB3Ch:0000h    P PUSH ES
33C1h  2e a1 00 00          FB3Ch:0001h    P MOV AX, [CS:0000]
33C5h  8e d8                FB3Ch:0005h    P MOV DS, AX
33C7h  b8 00 00             FB3Ch:0007h    P MOV AX, 0000
33CAh  8e c0                FB3Ch:000Ah    P MOV ES, AX
33CCh  be 82 0c             FB3Ch:000Ch    P MOV SI, 0C82
33CFh  bf 00 01             FB3Ch:000Fh    P MOV DI, 0100

; --- [UKLAR] 33D0h-33EFh  (fysisk FB3D0h-FB3EFh, 32 B)  nået R=0 P=20  MOV=37% CTRL=4% DB=0% 1B=52% sjelden=0% FF=0% top=19% dist=71% ascii=25% memMOV=10% avgL=1.8 R=0% n=27 [statistik over 33C0h-33EFh] ---
33D2h  b9 20 00             FB3Dh:0002h    P ? MOV CX, 0020
33D5h  fc                   FB3Dh:0005h    P ? CLD
33D6h  eb 00                FB3Dh:0006h    P ? JMPS 33D8
33D8h  f3 a4                FB3Dh:0008h    P ? REP MOVSB
33DAh  07                   FB3Dh:000Ah    P ? POP ES
33DBh  1f                   FB3Dh:000Bh    P ? POP DS
33DCh  5f                   FB3Dh:000Ch    P ? POP DI
33DDh  5e                   FB3Dh:000Dh    P ? POP SI
33DEh  59                   FB3Dh:000Eh    P ? POP CX
33DFh  58                   FB3Dh:000Fh    P ? POP AX
33E0h  c3                   FB3Eh:0000h    P ? RETN
33E1h  50                   FB3Eh:0001h    P ? PUSH AX
33E2h  52                   FB3Eh:0002h    P ? PUSH DX
33E3h  ba 36 00             FB3Eh:0003h    P ? MOV DX, 0036
33E6h  eb 05                FB3Eh:0006h    P ? JMPS 33ED
33E8h  50                   FB3Eh:0008h    P ? PUSH AX
33E9h  52                   FB3Eh:0009h    P ? PUSH DX
33EAh  ba 34 00             FB3Eh:000Ah    P ? MOV DX, 0034
33EDh  b0 01                FB3Eh:000Dh    P ? MOV AL, 01
33EFh  ee                   FB3Eh:000Fh    P ? OUT DX, AL

; --- [KODE] 33F0h-35BFh  (fysisk FB3F0h-FB5BFh, 464 B)  nået R=0 P=111  MOV=29% CTRL=8% DB=0% 1B=42% sjelden=0% FF=0% top=8% dist=62% ascii=33% memMOV=43% avgL=2.0 R=0% n=24 [statistik over 33E0h-340Fh] ---
33F0h  ec                   FB3Fh:0000h    P IN AL, DX
33F1h  a8 10                FB3Fh:0001h    P TEST AL, 10
33F3h  74 07                FB3Fh:0003h    P JZ 33FC
33F5h  c6 06 20 01 0e       FB3Fh:0005h    P MOV BYTE [0120], 0E
33FAh  eb 09                FB3Fh:000Ah    P JMPS 3405
33FCh  a8 20                FB3Fh:000Ch    P TEST AL, 20
33FEh  74 05                FB3Fh:000Eh    P JZ 3405
3400h  c6 06 20 01 0f       FB40h:0000h    P MOV BYTE [0120], 0F
3405h  b0 30                FB40h:0005h    P MOV AL, 30
3407h  ee                   FB40h:0007h    P OUT DX, AL
3408h  e8 71 ee             FB40h:0008h    P CALL 227C
340Bh  a3 21 01             FB40h:000Bh    P MOV [0121], AX
340Eh  5a                   FB40h:000Eh    P POP DX
340Fh  58                   FB40h:000Fh    P POP AX
3410h  cf                   FB41h:0000h    P IRET
3411h  50                   FB41h:0001h    P PUSH AX
3412h  52                   FB41h:0002h    P PUSH DX
3413h  ba 34 00             FB41h:0003h    P MOV DX, 0034
3416h  b0 10                FB41h:0006h    P MOV AL, 10
3418h  ee                   FB41h:0008h    P OUT DX, AL
3419h  ec                   FB41h:0009h    P IN AL, DX
341Ah  24 28                FB41h:000Ah    P AND AL, 28
341Ch  3c 28                FB41h:000Ch    P CMP AL, 28
341Eh  74 12                FB41h:000Eh    P JZ 3432
3420h  c6 06 20 01 16       FB42h:0000h    P MOV BYTE [0120], 16
3425h  89 16 21 01          FB42h:0005h    P MOV WORD [0121], DX
3429h  c7 06 23 01 28 00    FB42h:0009h    P MOV WORD [0123], 0028
342Fh  a3 25 01             FB42h:000Fh    P MOV [0125], AX
3432h  e8 47 ee             FB43h:0002h    P CALL 227C
3435h  5a                   FB43h:0005h    P POP DX
3436h  58                   FB43h:0006h    P POP AX
3437h  cf                   FB43h:0007h    P IRET
3438h  50                   FB43h:0008h    P PUSH AX
3439h  52                   FB43h:0009h    P PUSH DX
343Ah  ba 36 00             FB43h:000Ah    P MOV DX, 0036
343Dh  eb d7                FB43h:000Dh    P JMPS 3416
343Fh  50                   FB43h:000Fh    P PUSH AX
3440h  53                   FB44h:0000h    P PUSH BX
3441h  52                   FB44h:0001h    P PUSH DX
3442h  8b 1e 7c 64          FB44h:0002h    P MOV BX, WORD [647C]
3446h  ba 30 00             FB44h:0006h    P MOV DX, 0030
3449h  ec                   FB44h:0009h    P IN AL, DX
344Ah  88 07                FB44h:000Ah    P MOV BYTE [BX], AL
344Ch  43                   FB44h:000Ch    P INC BX
344Dh  89 1e 7c 64          FB44h:000Dh    P MOV WORD [647C], BX
3451h  ff 06 7e 64          FB45h:0001h    P INC WORD [647E]
3455h  e8 24 ee             FB45h:0005h    P CALL 227C
3458h  8b 1e 7a 64          FB45h:0008h    P MOV BX, WORD [647A]
345Ch  43                   FB45h:000Ch    P INC BX
345Dh  89 1e 7a 64          FB45h:000Dh    P MOV WORD [647A], BX
3461h  81 fb 00 24          FB46h:0001h    P CMP BX, 2400
3465h  73 10                FB46h:0005h    P JNC 3477
3467h  ba 30 00             FB46h:0007h    P MOV DX, 0030
346Ah  8a 07                FB46h:000Ah    P MOV AL, BYTE [BX]
346Ch  ee                   FB46h:000Ch    P OUT DX, AL
346Dh  5a                   FB46h:000Dh    P POP DX
346Eh  5b                   FB46h:000Eh    P POP BX
346Fh  58                   FB46h:000Fh    P POP AX
3470h  cf                   FB47h:0000h    P IRET
3471h  50                   FB47h:0001h    P PUSH AX
3472h  53                   FB47h:0002h    P PUSH BX
3473h  52                   FB47h:0003h    P PUSH DX
3474h  e8 05 ee             FB47h:0004h    P CALL 227C
3477h  ba 34 00             FB47h:0007h    P MOV DX, 0034
347Ah  b0 28                FB47h:000Ah    P MOV AL, 28
347Ch  ee                   FB47h:000Ch    P OUT DX, AL
347Dh  5a                   FB47h:000Dh    P POP DX
347Eh  5b                   FB47h:000Eh    P POP BX
347Fh  58                   FB47h:000Fh    P POP AX
3480h  cf                   FB48h:0000h    P IRET
3481h  50 51 52 ba 60 02 b0 06 ee b9 08 00 b0 0a ee b8 ? |PQR.`...........|
3491h  0a 00 e8 e9 ee b0 06 ee b8 0a 00 e8 e0 ee e2 ec ? |................|
34A1h  5a 59 58 c3 ba 60 02 b0 00 ee ec a8 10 75 08 b0 ? |ZYX..`.......u..|
34B1h  02 ee ec a8 10 75 12 b8 f6 0b b9 ff ff e8 98 e5 ? |.....u..........|
34C1h  b8 5a 00 e8 c2 ee e9 c1 01 2e a1 00 00 8e c0 bf ? |.Z..............|
34D1h  a2 0c ba 36 00 b9 02 00 26 8a 05 3c ff 74 04 ee ? |...6....&..<.t..|
34E1h  47 eb f5 bf af 0c ba 34 00 e2 ed e8 92 ff ba 30 ? |G......4.......0|
34F1h  00 b0 55 ee ba 34 00 b0 10 ee ee ec 24 29 c7 06 ? |..U..4......$)..|
3501h  23 01 28 00 b9 ff ff e2 fe a8 20 74 74 b0 05 ee ? |#.(....... tt...|
3511h  b0 6a ee e8 6a ff ba 30 00 b0 55 ee ba 34 00 b0 ? |.j..j..0..U..4..|
3521h  10 ee ee ec 24 29 c7 06 23 01 01 00 b9 ff ff e2 ? |....$)..#.......|
3531h  fe a8 28 75 4c a8 01 74 48 ba 30 00 ec ba 34 00 ? |..(uL..tH.0...4.|
3541h  b0 05 ee b0 68 ee e8 37 ff e8 34 ff b0 10 ee ee ? |....h..7..4.....|
3551h  ec 24 29 c7 06 23 01 09 00 b9 ff ff e2 fe a8 08 ? |.$)..#..........|
3561h  74 1f ba 60 02 b0 04 ee                         ? |t..`....|
3569h  ba 34 00             FB56h:0009h    P MOV DX, 0034
356Ch  b0 10                FB56h:000Ch    P MOV AL, 10
356Eh  ee                   FB56h:000Eh    P OUT DX, AL
356Fh  ee                   FB56h:000Fh    P OUT DX, AL
3570h  b0 30                FB57h:0000h    P MOV AL, 30
3572h  ee                   FB57h:0002h    P OUT DX, AL
3573h  ba 30 00             FB57h:0003h    P MOV DX, 0030
3576h  ec                   FB57h:0006h    P IN AL, DX
3577h  b9 ff ff             FB57h:0007h    P MOV CX, FFFF
357Ah  e2 fe                FB57h:000Ah    P LOOP 357A
357Ch  ec                   FB57h:000Ch    P IN AL, DX
357Dh  e8 fc ec             FB57h:000Dh    P CALL 227C
3580h  eb 1b                FB58h:0000h    P JMPS 359D
3582h  f7 06 2d 01 00 08 75 13                         ? |..-...u.|
358Ah  c6 06 20 01 15       FB58h:000Ah    P MOV BYTE [0120], 15
358Fh  89 16 21 01          FB58h:000Fh    P MOV WORD [0121], DX
3593h  32 e4                FB59h:0003h    P XOR AH, AH
3595h  24 29                FB59h:0005h    P AND AL, 29
3597h  a3 25 01             FB59h:0007h    P MOV [0125], AX
359Ah  e9 ee 00             FB59h:000Ah    P JMPN 368B
359Dh  ba 34 00             FB59h:000Dh    P MOV DX, 0034
35A0h  bb 7f 0c             FB5Ah:0000h    P MOV BX, 0C7F
35A3h  bd 79 0c             FB5Ah:0003h    P MOV BP, 0C79
35A6h  b9 03 00             FB5Ah:0006h    P MOV CX, 0003
35A9h  b0 05                FB5Ah:0009h    P MOV AL, 05
35ABh  ee                   FB5Ah:000Bh    P OUT DX, AL
35ACh  26 8a 46 00          FB5Ah:000Ch    P MOV AL, BYTE [ES:BP+00]
35B0h  ee                   FB5Bh:0000h    P OUT DX, AL
35B1h  b0 10                FB5Bh:0001h    P MOV AL, 10
35B3h  ee                   FB5Bh:0003h    P OUT DX, AL
35B4h  ec                   FB5Bh:0004h    P IN AL, DX
35B5h  24 28                FB5Bh:0005h    P AND AL, 28
35B7h  45                   FB5Bh:0007h    P INC BP
35B8h  26 3a 46 00          FB5Bh:0008h    P CMP AL, BYTE [ES:BP+00]
35BCh  75 13                FB5Bh:000Ch    P JNZ 35D1
35BEh  52                   FB5Bh:000Eh    P PUSH DX
35BFh  ba 10 02             FB5Bh:000Fh    P MOV DX, 0210

; --- [UKLAR] 35C0h-35CFh  (fysisk FB5C0h-FB5CFh, 16 B)  nået R=0 P=9  MOV=17% CTRL=0% DB=0% 1B=39% sjelden=0% FF=0% top=6% dist=71% ascii=46% memMOV=50% avgL=2.2 R=0% n=23 [statistik over 35B0h-35DFh] ---
35C2h  ec                   FB5Ch:0002h    P ? IN AL, DX
35C3h  5a                   FB5Ch:0003h    P ? POP DX
35C4h  24 0c                FB5Ch:0004h    P ? AND AL, 0C
35C6h  26 3a 07             FB5Ch:0006h    P ? CMP AL, BYTE [ES:BX]
35C9h  75 29                FB5Ch:0009h    P ? JNZ 35F4
35CBh  45                   FB5Ch:000Bh    P ? INC BP
35CCh  43                   FB5Ch:000Ch    P ? INC BX
35CDh  e2 da                FB5Ch:000Dh    P ? LOOP 35A9
35CFh  eb 28                FB5Ch:000Fh    P ? JMPS 35F9

; --- [KODE] 35D0h-364Fh  (fysisk FB5D0h-FB64Fh, 128 B)  nået R=0 P=41  MOV=28% CTRL=0% DB=0% 1B=22% sjelden=0% FF=0% top=8% dist=79% ascii=40% memMOV=100% avgL=2.6 R=0% n=18 [statistik over 35C0h-35EFh] ---
35D1h  26 8a 4e 00          FB5Dh:0001h    P MOV CL, BYTE [ES:BP+00]
35D5h  f7 06 2d 01 00 08    FB5Dh:0005h    P TEST WORD [012D], 0800
35DBh  75 1c                FB5Dh:000Bh    P JNZ 35F9
35DDh  c6 06 20 01 16       FB5Dh:000Dh    P MOV BYTE [0120], 16
35E2h  89 16 21 01          FB5Eh:0002h    P MOV WORD [0121], DX
35E6h  32 e4                FB5Eh:0006h    P XOR AH, AH
35E8h  a3 25 01             FB5Eh:0008h    P MOV [0125], AX
35EBh  32 ed                FB5Eh:000Bh    P XOR CH, CH
35EDh  89 0e 23 01          FB5Eh:000Dh    P MOV WORD [0123], CX
35F1h  e9 97 00             FB5Fh:0001h    P JMPN 368B
35F4h  26 8a 0f             FB5Fh:0004h    P MOV CL, BYTE [ES:BX]
35F7h  eb dc                FB5Fh:0007h    P JMPS 35D5
35F9h  b8 00 24             FB5Fh:0009h    P MOV AX, 2400
35FCh  b9 00 10             FB5Fh:000Ch    P MOV CX, 1000
35FFh  e8 2e ed             FB5Fh:000Fh    P CALL 2330
3602h  e8 b6 fd             FB60h:0002h    P CALL 33BB
3605h  b8 00 04             FB60h:0005h    P MOV AX, 0400
3608h  a3 7a 64             FB60h:0008h    P MOV [647A], AX
360Bh  b8 00 24             FB60h:000Bh    P MOV AX, 2400
360Eh  a3 7c 64             FB60h:000Eh    P MOV [647C], AX
3611h  c7 06 7e 64 00 00    FB61h:0001h    P MOV WORD [647E], 0000
3617h  8b 1e 7a 64          FB61h:0007h    P MOV BX, WORD [647A]
361Bh  8a 07                FB61h:000Bh    P MOV AL, BYTE [BX]
361Dh  ba 30 00             FB61h:000Dh    P MOV DX, 0030
3620h  ee                   FB62h:0000h    P OUT DX, AL
3621h  c7 06 35 01 00 00    FB62h:0001h    P MOV WORD [0135], 0000
3627h  fb                   FB62h:0007h    P STI
3628h  bb 00 44             FB62h:0008h    P MOV BX, 4400
362Bh  a1 7c 64             FB62h:000Bh    P MOV AX, [647C]
362Eh  3b c3                FB62h:000Eh    P CMP AX, BX
3630h  72 19                FB63h:0000h    P JC 364B
3632h  fa                   FB63h:0002h    P CLI
3633h  b8 00 04             FB63h:0003h    P MOV AX, 0400
3636h  bb 00 24             FB63h:0006h    P MOV BX, 2400
3639h  b9 00 10             FB63h:0009h    P MOV CX, 1000
363Ch  e8 03 ed             FB63h:000Ch    P CALL 2342
363Fh  3c 00                FB63h:000Fh    P CMP AL, 00
3641h  74 05                FB64h:0001h    P JZ 3648
3643h  c6 06 20 01 14       FB64h:0003h    P MOV BYTE [0120], 14
3648h  e9 40 00             FB64h:0008h    P JMPN 368B
364Bh  80 3e 20 01 00       FB64h:000Bh    P CMP BYTE [0120], 00

; --- [UKLAR] 3650h-365Fh  (fysisk FB650h-FB65Fh, 16 B)  nået R=0 P=5  MOV=21% CTRL=0% DB=0% 1B=14% sjelden=0% FF=0% top=12% dist=54% ascii=33% memMOV=100% avgL=3.6 R=0% n=14 [statistik over 3640h-366Fh] ---
3650h  74 0e                FB65h:0000h    P ? JZ 3660
3652h  fa                   FB65h:0002h    P ? CLI
3653h  f7 06 2d 01 00 08    FB65h:0003h    P ? TEST WORD [012D], 0800
3659h  74 ed                FB65h:0009h    P ? JZ 3648
365Bh  c6 06 20 01 00       FB65h:000Bh    P ? MOV BYTE [0120], 00

; --- [KODE] 3660h-38BFh  (fysisk FB660h-FB8BFh, 608 B)  nået R=0 P=232  MOV=33% CTRL=7% DB=0% 1B=13% sjelden=0% FF=0% top=12% dist=65% ascii=33% memMOV=60% avgL=3.2 R=0% n=15 [statistik over 3650h-367Fh] ---
3660h  fa                   FB66h:0000h    P CLI
3661h  83 3e 35 01 3c       FB66h:0001h    P CMP WORD [0135], +3C
3666h  72 bf                FB66h:0006h    P JC 3627
3668h  c7 06 21 01 46 00    FB66h:0008h    P MOV WORD [0121], 0046
366Eh  83 3e 7e 64 00       FB66h:000Eh    P CMP WORD [647E], +00
3673h  74 11                FB67h:0003h    P JZ 3686
3675h  b0 2a                FB67h:0005h    P MOV AL, 2A
3677h  e8 e3 e2             FB67h:0007h    P CALL 195D
367Ah  b8 00 00             FB67h:000Ah    P MOV AX, 0000
367Dh  a3 35 01             FB67h:000Dh    P MOV [0135], AX
3680h  a3 7e 64             FB68h:0000h    P MOV [647E], AX
3683h  e9 a1 ff             FB68h:0003h    P JMPN 3627
3686h  c6 06 20 01 17       FB68h:0006h    P MOV BYTE [0120], 17
368Bh  ba 34 00             FB68h:000Bh    P MOV DX, 0034
368Eh  b0 28                FB68h:000Eh    P MOV AL, 28
3690h  ee                   FB69h:0000h    P OUT DX, AL
3691h  ee                   FB69h:0001h    P OUT DX, AL
3692h  bb 88 20             FB69h:0002h    P MOV BX, 2088
3695h  e9 b8 e0             FB69h:0005h    P JMPN 1750
3698h  e8 44 ec c3                                     ? |.D..|
369Ch  b9 0a 00             FB69h:000Ch    P MOV CX, 000A
369Fh  fb                   FB69h:000Fh    P STI
36A0h  b8 50 c3             FB6Ah:0000h    P MOV AX, C350
36A3h  e8 d9 ec             FB6Ah:0003h    P CALL 237F
36A6h  fa                   FB6Ah:0006h    P CLI
36A7h  e2 f6                FB6Ah:0007h    P LOOP 369F
36A9h  80 3e 33 01 31       FB6Ah:0009h    P CMP BYTE [0133], 31
36AEh  74 ec                FB6Ah:000Eh    P JZ 369C
36B0h  c3                   FB6Bh:0000h    P RETN
36B1h  a1 2d 01 50 25 ff 7f a3 2d 01 e8 70 f5 e8 6b e2 ? |.-.P%...-..p..k.|
36C1h  50 b0 00 b4 30 e8 75 e2 b8 ca 0c b9 1c 00 e8 87 ? |P...0.u.........|
36D1h  e3 58 e8 68 e2 b9 f0 00 bb 7f 00 be 11 00 26 8a ? |.X.h..........&.|
36E1h  07 3c 00 74 07 e8 74 e2 03 de eb f2 e2 ea e8 aa ? |.<.t..t.........|
36F1h  ff b9 12 08 b0 48 e8 63 e2 e2 fb e8 9d ff bb 00 ? |.....H.c........|
3701h  00 b9 20 00 b0 f0                               ? |.. ...|
3707h  ba 80 01             FB70h:0007h    P MOV DX, 0180
370Ah  03 d3                FB70h:000Ah    P ADD DX, BX
370Ch  ee                   FB70h:000Ch    P OUT DX, AL
370Dh  fe c0                FB70h:000Dh    P INC AL
370Fh  43                   FB70h:000Fh    P INC BX
3710h  43                   FB71h:0000h    P INC BX
3711h  2c 10                FB71h:0001h    P SUB AL, 10
3713h  e2 f2                FB71h:0003h    P LOOP 3707
3715h  b9 1a 00             FB71h:0005h    P MOV CX, 001A
3718h  51                   FB71h:0008h    P PUSH CX
3719h  b8 90 06             FB71h:0009h    P MOV AX, 0690
371Ch  b9 ff ff             FB71h:000Ch    P MOV CX, FFFF
371Fh  e8 37 e3             FB71h:000Fh    P CALL 1A59
3722h  59                   FB72h:0002h    P POP CX
3723h  e2 f3                FB72h:0003h    P LOOP 3718
3725h  06                   FB72h:0005h    P PUSH ES
3726h  a1 3c 01             FB72h:0006h    P MOV AX, [013C]
3729h  8e c0                FB72h:0009h    P MOV ES, AX
372Bh  bb 00 40             FB72h:000Bh    P MOV BX, 4000
372Eh  81 c3 80 02          FB72h:000Eh    P ADD BX, 0280
3732h  32 e4                FB73h:0002h    P XOR AH, AH
3734h  b9 20 00             FB73h:0004h    P MOV CX, 0020
3737h  51                   FB73h:0007h    P PUSH CX
3738h  b9 04 00             FB73h:0008h    P MOV CX, 0004
373Bh  51                   FB73h:000Bh    P PUSH CX
373Ch  b0 30                FB73h:000Ch    P MOV AL, 30
373Eh  b9 0a 00             FB73h:000Eh    P MOV CX, 000A
3741h  26 89 47 04          FB74h:0001h    P MOV WORD [ES:BX+04], AX
3745h  fe c0                FB74h:0005h    P INC AL
3747h  43                   FB74h:0007h    P INC BX
3748h  43                   FB74h:0008h    P INC BX
3749h  e2 f6                FB74h:0009h    P LOOP 3741
374Bh  59                   FB74h:000Bh    P POP CX
374Ch  e2 ed                FB74h:000Ch    P LOOP 373B
374Eh  80 c4 04             FB74h:000Eh    P ADD AH, 04
3751h  59                   FB75h:0001h    P POP CX
3752h  e2 e3                FB75h:0002h    P LOOP 3737
3754h  07                   FB75h:0004h    P POP ES
3755h  e8 44 ff             FB75h:0005h    P CALL 369C
3758h  06                   FB75h:0008h    P PUSH ES
3759h  a1 3c 01             FB75h:0009h    P MOV AX, [013C]
375Ch  8e c0                FB75h:000Ch    P MOV ES, AX
375Eh  bf 00 40             FB75h:000Eh    P MOV DI, 4000
3761h  81 c7 a0 00          FB76h:0001h    P ADD DI, 00A0
3765h  b9 30 07             FB76h:0005h    P MOV CX, 0730
3768h  33 c0                FB76h:0008h    P XOR AX, AX
376Ah  fc                   FB76h:000Ah    P CLD
376Bh  f3 ab                FB76h:000Bh    P REP STOSW
376Dh  07                   FB76h:000Dh    P POP ES
376Eh  b9 d0 07             FB76h:000Eh    P MOV CX, 07D0
3771h  b0 80                FB77h:0001h    P MOV AL, 80
3773h  3c 83                FB77h:0003h    P CMP AL, 83
3775h  77 fa                FB77h:0005h    P JA 3771
3777h  e8 e3 e1             FB77h:0007h    P CALL 195D
377Ah  fe c0                FB77h:000Ah    P INC AL
377Ch  e2 f5                FB77h:000Ch    P LOOP 3773
377Eh  e8 1b ff             FB77h:000Eh    P CALL 369C
3781h  ba 76 00             FB78h:0001h    P MOV DX, 0076
3784h  b0 0c                FB78h:0004h    P MOV AL, 0C
3786h  ee                   FB78h:0006h    P OUT DX, AL
3787h  e8 12 ff             FB78h:0007h    P CALL 369C
378Ah  b9 1a 00             FB78h:000Ah    P MOV CX, 001A
378Dh  51                   FB78h:000Dh    P PUSH CX
378Eh  b8 90 06             FB78h:000Eh    P MOV AX, 0690
3791h  b9 ff ff             FB79h:0001h    P MOV CX, FFFF
3794h  e8 c2 e2             FB79h:0004h    P CALL 1A59
3797h  59                   FB79h:0007h    P POP CX
3798h  e2 f3                FB79h:0008h    P LOOP 378D
379Ah  e8 ff fe             FB79h:000Ah    P CALL 369C
379Dh  ba 76 00             FB79h:000Dh    P MOV DX, 0076
37A0h  b0 0d                FB7Ah:0000h    P MOV AL, 0D
37A2h  ee                   FB7Ah:0002h    P OUT DX, AL
37A3h  e8 88 f4             FB7Ah:0003h    P CALL 2C2E
37A6h  bb 00 00             FB7Ah:0006h    P MOV BX, 0000
37A9h  b9 10 00             FB7Ah:0009h    P MOV CX, 0010
37ACh  b0 f0                FB7Ah:000Ch    P MOV AL, F0
37AEh  ba 80 01             FB7Ah:000Eh    P MOV DX, 0180
37B1h  03 d3                FB7Bh:0001h    P ADD DX, BX
37B3h  ee                   FB7Bh:0003h    P OUT DX, AL
37B4h  f6 d0                FB7Bh:0004h    P NOT AL
37B6h  43                   FB7Bh:0006h    P INC BX
37B7h  43                   FB7Bh:0007h    P INC BX
37B8h  e2 f4                FB7Bh:0008h    P LOOP 37AE
37BAh  58                   FB7Bh:000Ah    P POP AX
37BBh  a3 2d 01             FB7Bh:000Bh    P MOV [012D], AX
37BEh  c3                   FB7Bh:000Eh    P RETN
37BFh  50 53 51 52 56 bb 80 64 be 00 00 ba 10 02 b0 46 ? |PSQRV..d.......F|
37CFh  ee b9 02 00                                     ? |....|
37D3h  c6 00 00             FB7Dh:0003h    P MOV BYTE [BX+SI], 00
37D6h  ba 00 02             FB7Dh:0006h    P MOV DX, 0200
37D9h  ec                   FB7Dh:0009h    P IN AL, DX
37DAh  a8 80                FB7Dh:000Ah    P TEST AL, 80
37DCh  75 03                FB7Dh:000Ch    P JNZ 37E1
37DEh  c6 00 ff             FB7Dh:000Eh    P MOV BYTE [BX+SI], FF
37E1h  ba 10 02             FB7Eh:0001h    P MOV DX, 0210
37E4h  b0 47                FB7Eh:0004h    P MOV AL, 47
37E6h  ee                   FB7Eh:0006h    P OUT DX, AL
37E7h  46                   FB7Eh:0007h    P INC SI
37E8h  e2 e9                FB7Eh:0008h    P LOOP 37D3
37EAh  5e                   FB7Eh:000Ah    P POP SI
37EBh  5a                   FB7Eh:000Bh    P POP DX
37ECh  59                   FB7Eh:000Ch    P POP CX
37EDh  5b                   FB7Eh:000Dh    P POP BX
37EEh  58                   FB7Eh:000Eh    P POP AX
37EFh  c3                   FB7Eh:000Fh    P RETN
37F0h  53                   FB7Fh:0000h    P PUSH BX
37F1h  51                   FB7Fh:0001h    P PUSH CX
37F2h  52                   FB7Fh:0002h    P PUSH DX
37F3h  1e                   FB7Fh:0003h    P PUSH DS
37F4h  ba 00 3a             FB7Fh:0004h    P MOV DX, 3A00
37F7h  8e da                FB7Fh:0007h    P MOV DS, DX
37F9h  8a 1e 32 00          FB7Fh:0009h    P MOV BL, BYTE [0032]
37FDh  b0 46                FB7Fh:000Dh    P MOV AL, 46
37FFh  80 fb 00             FB7Fh:000Fh    P CMP BL, 00
3802h  74 02                FB80h:0002h    P JZ 3806
3804h  b0 47                FB80h:0004h    P MOV AL, 47
3806h  ba 10 02             FB80h:0006h    P MOV DX, 0210
3809h  ee                   FB80h:0009h    P OUT DX, AL
380Ah  b0 1c                FB80h:000Ah    P MOV AL, 1C
380Ch  a2 03 00             FB80h:000Ch    P MOV [0003], AL
380Fh  e8 58 20             FB80h:000Fh    P CALL 586A
3812h  72 26                FB81h:0002h    P JC 383A
3814h  2e a1 02 00          FB81h:0004h    P MOV AX, [CS:0002]
3818h  bb 00 24             FB81h:0008h    P MOV BX, 2400
381Bh  e8 35 25             FB81h:000Bh    P CALL 5D53
381Eh  06                   FB81h:000Eh    P PUSH ES
381Fh  b8 00 00             FB81h:000Fh    P MOV AX, 0000
3822h  8e c0                FB82h:0002h    P MOV ES, AX
3824h  26 8b 1e 6b 00       FB82h:0004h    P MOV BX, WORD [ES:006B]
3829h  07                   FB82h:0009h    P POP ES
382Ah  8a 16 01 00          FB82h:000Ah    P MOV DL, BYTE [0001]
382Eh  d0 e2                FB82h:000Eh    P SHL DL, 1
3830h  b0 8c                FB83h:0000h    P MOV AL, 8C
3832h  a2 03 00             FB83h:0002h    P MOV [0003], AL
3835h  0a c2                FB83h:0005h    P OR AL, DL
3837h  e8 68 20             FB83h:0007h    P CALL 58A2
383Ah  1f                   FB83h:000Ah    P POP DS
383Bh  5a                   FB83h:000Bh    P POP DX
383Ch  59                   FB83h:000Ch    P POP CX
383Dh  5b                   FB83h:000Dh    P POP BX
383Eh  c3                   FB83h:000Eh    P RETN
383Fh  b8 2e 0d             FB83h:000Fh    P MOV AX, 0D2E
3842h  b9 0a 00             FB84h:0002h    P MOV CX, 000A
3845h  e8 11 e2             FB84h:0005h    P CALL 1A59
3848h  c3                   FB84h:0008h    P RETN
3849h  e8 73 ff                                        ? |.s.|
384Ch  bd 80 64             FB84h:000Ch    P MOV BP, 6480
384Fh  b8 00 24             FB84h:000Fh    P MOV AX, 2400
3852h  b9 00 10             FB85h:0002h    P MOV CX, 1000
3855h  e8 d8 ea             FB85h:0005h    P CALL 2330
3858h  3e 83 7e 00 00       FB85h:0008h    P CMP WORD [DS:BP+00], +00
385Dh  74 e0                FB85h:000Dh    P JZ 383F
385Fh  b9 02 00             FB85h:000Fh    P MOV CX, 0002
3862h  8b c1                FB86h:0002h    P MOV AX, CX
3864h  48                   FB86h:0004h    P DEC AX
3865h  8b f0                FB86h:0005h    P MOV SI, AX
3867h  3e 80 3a 00          FB86h:0007h    P CMP BYTE [DS:BP+SI], 00
386Bh  74 42                FB86h:000Bh    P JZ 38AF
386Dh  51                   FB86h:000Dh    P PUSH CX
386Eh  50                   FB86h:000Eh    P PUSH AX
386Fh  b8 d8 06             FB86h:000Fh    P MOV AX, 06D8
3872h  b9 08 00             FB87h:0002h    P MOV CX, 0008
3875h  e8 e1 e1             FB87h:0005h    P CALL 1A59
3878h  58                   FB87h:0008h    P POP AX
3879h  50                   FB87h:0009h    P PUSH AX
387Ah  04 41                FB87h:000Ah    P ADD AL, 41
387Ch  e8 de e0             FB87h:000Ch    P CALL 195D
387Fh  b0 20                FB87h:000Fh    P MOV AL, 20
3881h  e8 d9 e0             FB88h:0001h    P CALL 195D
3884h  58                   FB88h:0004h    P POP AX
3885h  59                   FB88h:0005h    P POP CX
3886h  1e                   FB88h:0006h    P PUSH DS
3887h  ba 00 3a             FB88h:0007h    P MOV DX, 3A00
388Ah  8e da                FB88h:000Ah    P MOV DS, DX
388Ch  a2 32 00             FB88h:000Ch    P MOV [0032], AL
388Fh  c6 06 03 00 1c       FB88h:000Fh    P MOV BYTE [0003], 1C
3894h  51                   FB89h:0004h    P PUSH CX
3895h  06                   FB89h:0005h    P PUSH ES
3896h  ba 00 00             FB89h:0006h    P MOV DX, 0000
3899h  8e c2                FB89h:0009h    P MOV ES, DX
389Bh  e8 8e e0             FB89h:000Bh    P CALL 192C
389Eh  50                   FB89h:000Eh    P PUSH AX
389Fh  e8 6c 1e             FB89h:000Fh    P CALL 570E
38A2h  91                   FB8Ah:0002h    P XCHG AX, CX
38A3h  58                   FB8Ah:0003h    P POP AX
38A4h  9c                   FB8Ah:0004h    P PUSHF
38A5h  e8 96 e0             FB8Ah:0005h    P CALL 193E
38A8h  9d                   FB8Ah:0008h    P POPF
38A9h  91                   FB8Ah:0009h    P XCHG AX, CX
38AAh  07                   FB8Ah:000Ah    P POP ES
38ABh  59                   FB8Ah:000Bh    P POP CX
38ACh  1f                   FB8Ah:000Ch    P POP DS
38ADh  72 45                FB8Ah:000Dh    P JC 38F4
38AFh  bb 39 0d             FB8Ah:000Fh    P MOV BX, 0D39
38B2h  1e                   FB8Bh:0002h    P PUSH DS
38B3h  ba 00 3a             FB8Bh:0003h    P MOV DX, 3A00
38B6h  8e da                FB8Bh:0006h    P MOV DS, DX
38B8h  26 8a 07             FB8Bh:0008h    P MOV AL, BYTE [ES:BX]
38BBh  a2 00 00             FB8Bh:000Bh    P MOV [0000], AL
38BEh  43                   FB8Bh:000Eh    P INC BX
38BFh  26 8a 07             FB8Bh:000Fh    P MOV AL, BYTE [ES:BX]

; --- [UKLAR] 38C0h-38CFh  (fysisk FB8C0h-FB8CFh, 16 B)  nået R=0 P=8  MOV=59% CTRL=0% DB=0% 1B=32% sjelden=0% FF=0% top=15% dist=50% ascii=27% memMOV=54% avgL=2.2 R=0% n=22 [statistik over 38B0h-38DFh] ---
38C2h  a2 02 00             FB8Ch:0002h    P ? MOV [0002], AL
38C5h  43                   FB8Ch:0005h    P ? INC BX
38C6h  26 8a 07             FB8Ch:0006h    P ? MOV AL, BYTE [ES:BX]
38C9h  a2 01 00             FB8Ch:0009h    P ? MOV [0001], AL
38CCh  43                   FB8Ch:000Ch    P ? INC BX
38CDh  1f                   FB8Ch:000Dh    P ? POP DS
38CEh  8b c1                FB8Ch:000Eh    P ? MOV AX, CX

; --- [KODE] 38D0h-3C3Fh  (fysisk FB8D0h-FBC3Fh, 880 B)  nået R=0 P=322  MOV=38% CTRL=5% DB=0% 1B=29% sjelden=0% FF=2% top=10% dist=71% ascii=25% memMOV=50% avgL=2.2 R=0% n=21 [statistik over 38C0h-38EFh] ---
38D0h  48                   FB8Dh:0000h    P DEC AX
38D1h  8b f0                FB8Dh:0001h    P MOV SI, AX
38D3h  3e 80 3a 00          FB8Dh:0003h    P CMP BYTE [DS:BP+SI], 00
38D7h  74 0f                FB8Dh:0007h    P JZ 38E8
38D9h  1e                   FB8Dh:0009h    P PUSH DS
38DAh  ba 00 3a             FB8Dh:000Ah    P MOV DX, 3A00
38DDh  8e da                FB8Dh:000Dh    P MOV DS, DX
38DFh  a2 32 00             FB8Dh:000Fh    P MOV [0032], AL
38E2h  1f                   FB8Eh:0002h    P POP DS
38E3h  e8 0a ff             FB8Eh:0003h    P CALL 37F0
38E6h  72 0c                FB8Eh:0006h    P JC 38F4
38E8h  81 fb 54 0d          FB8Eh:0008h    P CMP BX, 0D54
38ECh  72 c4                FB8Eh:000Ch    P JC 38B2
38EEh  e2 01                FB8Eh:000Eh    P LOOP 38F1
38F0h  c3                   FB8Fh:0000h    P RETN
38F1h  e9 6e ff             FB8Fh:0001h    P JMPN 3862
38F4h  32 e4                FB8Fh:0004h    P XOR AH, AH
38F6h  a3 25 01             FB8Fh:0006h    P MOV [0125], AX
38F9h  f7 06 2d 01 00 08    FB8Fh:0009h    P TEST WORD [012D], 0800
38FFh  75 ef                FB8Fh:000Fh    P JNZ 38F0
3901h  1e                   FB90h:0001h    P PUSH DS
3902h  ba 00 3a             FB90h:0002h    P MOV DX, 3A00
3905h  8e da                FB90h:0005h    P MOV DS, DX
3907h  80 3e 03 00 1c       FB90h:0007h    P CMP BYTE [0003], 1C
390Ch  1f                   FB90h:000Ch    P POP DS
390Dh  75 07                FB90h:000Dh    P JNZ 3916
390Fh  c6 06 20 01 1d       FB90h:000Fh    P MOV BYTE [0120], 1D
3914h  eb da                FB91h:0004h    P JMPS 38F0
3916h  a8 1c                FB91h:0006h    P TEST AL, 1C
3918h  74 1d                FB91h:0008h    P JZ 3937
391Ah  a8 04                FB91h:000Ah    P TEST AL, 04
391Ch  74 05                FB91h:000Ch    P JZ 3923
391Eh  c6 06 20 01 1a       FB91h:000Eh    P MOV BYTE [0120], 1A
3923h  a8 08                FB92h:0003h    P TEST AL, 08
3925h  74 05                FB92h:0005h    P JZ 392C
3927h  c6 06 20 01 1b       FB92h:0007h    P MOV BYTE [0120], 1B
392Ch  a8 10                FB92h:000Ch    P TEST AL, 10
392Eh  74 c0                FB92h:000Eh    P JZ 38F0
3930h  c6 06 20 01 1c       FB93h:0000h    P MOV BYTE [0120], 1C
3935h  eb b9                FB93h:0005h    P JMPS 38F0
3937h  c6 06 20 01 1e       FB93h:0007h    P MOV BYTE [0120], 1E
393Ch  eb b2                FB93h:000Ch    P JMPS 38F0
393Eh  1e ba 00 3a 8e da 06 b8 00 00 8e c0 e8 b4 1c 07 ? |...:............|
394Eh  1f a0 86 64 04 41 80 3e 64 00 00 74 41 f7 06 2d ? |...d.A.>d..tA..-|
395Eh  01 00 40 75 07 a0 63 00 04 41 eb 43 83 3e 30 01 ? |..@u..c..A.C.>0.|
396Eh  01 77 3c b8 17 08 b9 07 00                      ? |.w<......|
3977h  e8 df e0             FB97h:0007h    P CALL 1A59
397Ah  b8 d8 06             FB97h:000Ah    P MOV AX, 06D8
397Dh  b9 08 00             FB97h:000Dh    P MOV CX, 0008
3980h  e8 d6 e0             FB98h:0000h    P CALL 1A59
3983h  e8 f0 e0             FB98h:0003h    P CALL 1A76
3986h  e8 d4 df             FB98h:0006h    P CALL 195D
3989h  50                   FB98h:0009h    P PUSH AX
398Ah  b8 90 06             FB98h:000Ah    P MOV AX, 0690
398Dh  b9 ff ff             FB98h:000Dh    P MOV CX, FFFF
3990h  e8 c6 e0             FB99h:0000h    P CALL 1A59
3993h  58                   FB99h:0003h    P POP AX
3994h  3c 41                FB99h:0004h    P CMP AL, 41
3996h  72 04                FB99h:0006h    P JC 399C
3998h  3c 50                FB99h:0008h    P CMP AL, 50
399Ah  76 11                FB99h:000Ah    P JBE 39AD
399Ch  b8 f0 0d             FB99h:000Ch    P MOV AX, 0DF0
399Fh  b9 13 00             FB99h:000Fh    P MOV CX, 0013
39A2h  e8 b4 e0             FB9Ah:0002h    P CALL 1A59
39A5h  b0 20                FB9Ah:0005h    P MOV AL, 20
39A7h  e8 b3 df             FB9Ah:0007h    P CALL 195D
39AAh  e9 ab 00             FB9Ah:000Ah    P JMPN 3A58
39ADh  2c 41                FB9Ah:000Dh    P SUB AL, 41
39AFh  a2 86 64             FB9Ah:000Fh    P MOV [6486], AL
39B2h  1e                   FB9Bh:0002h    P PUSH DS
39B3h  ba 00 3a             FB9Bh:0003h    P MOV DX, 3A00
39B6h  8e da                FB9Bh:0006h    P MOV DS, DX
39B8h  a2 32 00             FB9Bh:0008h    P MOV [0032], AL
39BBh  32 e4                FB9Bh:000Bh    P XOR AH, AH
39BDh  8b f0                FB9Bh:000Dh    P MOV SI, AX
39BFh  bb 2d 00             FB9Bh:000Fh    P MOV BX, 002D
39C2h  8a 00                FB9Ch:0002h    P MOV AL, BYTE [BX+SI]
39C4h  1f                   FB9Ch:0004h    P POP DS
39C5h  3c 00                FB9Ch:0005h    P CMP AL, 00
39C7h  74 d3                FB9Ch:0007h    P JZ 399C
39C9h  3c 10                FB9Ch:0009h    P CMP AL, 10
39CBh  75 cf                FB9Ch:000Bh    P JNZ 399C
39CDh  ba 02 00             FB9Ch:000Dh    P MOV DX, 0002
39D0h  b0 fb                FB9Dh:0000h    P MOV AL, FB
39D2h  ee                   FB9Dh:0002h    P OUT DX, AL
39D3h  b8 00 24             FB9Dh:0003h    P MOV AX, 2400
39D6h  b9 00 10             FB9Dh:0006h    P MOV CX, 1000
39D9h  e8 54 e9             FB9Dh:0009h    P CALL 2330
39DCh  1e                   FB9Dh:000Ch    P PUSH DS
39DDh  ba 00 3a             FB9Dh:000Dh    P MOV DX, 3A00
39E0h  8e da                FB9Eh:0000h    P MOV DS, DX
39E2h  c6 06 07 00 00       FB9Eh:0002h    P MOV BYTE [0007], 00
39E7h  b8 d8 06             FB9Eh:0007h    P MOV AX, 06D8
39EAh  b9 08 00             FB9Eh:000Ah    P MOV CX, 0008
39EDh  e8 69 e0             FB9Eh:000Dh    P CALL 1A59
39F0h  a0 32 00             FB9Fh:0000h    P MOV AL, [0032]
39F3h  04 41                FB9Fh:0003h    P ADD AL, 41
39F5h  e8 65 df             FB9Fh:0005h    P CALL 195D
39F8h  b0 20                FB9Fh:0008h    P MOV AL, 20
39FAh  e8 60 df             FB9Fh:000Ah    P CALL 195D
39FDh  06                   FB9Fh:000Dh    P PUSH ES
39FEh  b8 00 00             FB9Fh:000Eh    P MOV AX, 0000
3A01h  8e c0                FBA0h:0001h    P MOV ES, AX
3A03h  fc                   FBA0h:0003h    P CLD
3A04h  bf 88 00             FBA0h:0004h    P MOV DI, 0088
3A07h  b8 33 44             FBA0h:0007h    P MOV AX, 4433
3A0Ah  ab                   FBA0h:000Ah    P STOSW
3A0Bh  8c c8                FBA0h:000Bh    P MOV AX, CS
3A0Dh  ab                   FBA0h:000Dh    P STOSW
3A0Eh  fb                   FBA0h:000Eh    P STI
3A0Fh  e8 2f 1f             FBA0h:000Fh    P CALL 5941
3A12h  07                   FBA1h:0002h    P POP ES
3A13h  1f                   FBA1h:0003h    P POP DS
3A14h  72 4a                FBA1h:0004h    P JC 3A60
3A16h  bd c1 0d             FBA1h:0006h    P MOV BP, 0DC1
3A19h  1e                   FBA1h:0009h    P PUSH DS
3A1Ah  ba 00 3a             FBA1h:000Ah    P MOV DX, 3A00
3A1Dh  8e da                FBA1h:000Dh    P MOV DS, DX
3A1Fh  bb 00 24             FBA1h:000Fh    P MOV BX, 2400
3A22h  2e a1 02 00          FBA2h:0002h    P MOV AX, [CS:0002]
3A26h  e8 2a 23             FBA2h:0006h    P CALL 5D53
3A29h  b8 10 00             FBA2h:0009h    P MOV AX, 0010
3A2Ch  b9 00 20             FBA2h:000Ch    P MOV CX, 2000
3A2Fh  e8 ad 22             FBA2h:000Fh    P CALL 5CDF
3A32h  bf 08 00             FBA3h:0002h    P MOV DI, 0008
3A35h  b0 00                FBA3h:0005h    P MOV AL, 00
3A37h  88 45 01             FBA3h:0007h    P MOV BYTE [DI+01], AL
3A3Ah  26 8b 46 00          FBA3h:000Ah    P MOV AX, WORD [ES:BP+00]
3A3Eh  88 65 02             FBA3h:000Eh    P MOV BYTE [DI+02], AH
3A41h  88 45 03             FBA4h:0001h    P MOV BYTE [DI+03], AL
3A44h  b8 10 00             FBA4h:0004h    P MOV AX, 0010
3A47h  88 45 04             FBA4h:0007h    P MOV BYTE [DI+04], AL
3A4Ah  e8 06 21             FBA4h:000Ah    P CALL 5B53
3A4Dh  1f                   FBA4h:000Dh    P POP DS
3A4Eh  72 10                FBA4h:000Eh    P JC 3A60
3A50h  45                   FBA5h:0000h    P INC BP
3A51h  45                   FBA5h:0001h    P INC BP
3A52h  81 fd c9 0d          FBA5h:0002h    P CMP BP, 0DC9
3A56h  72 c1                FBA5h:0006h    P JC 3A19
3A58h  fa                   FBA5h:0008h    P CLI
3A59h  ba 02 00             FBA5h:0009h    P MOV DX, 0002
3A5Ch  b0 ed                FBA5h:000Ch    P MOV AL, ED
3A5Eh  ee                   FBA5h:000Eh    P OUT DX, AL
3A5Fh  c3                   FBA5h:000Fh    P RETN
3A60h  f7 06 2d 01 00 08    FBA6h:0000h    P TEST WORD [012D], 0800
3A66h  75 f0                FBA6h:0006h    P JNZ 3A58
3A68h  1e                   FBA6h:0008h    P PUSH DS
3A69h  ba 00 3a             FBA6h:0009h    P MOV DX, 3A00
3A6Ch  8e da                FBA6h:000Ch    P MOV DS, DX
3A6Eh  bf 08 00             FBA6h:000Eh    P MOV DI, 0008
3A71h  b7 00                FBA7h:0001h    P MOV BH, 00
3A73h  8a 1e 32 00          FBA7h:0003h    P MOV BL, BYTE [0032]
3A77h  e8 8f 21             FBA7h:0007h    P CALL 5C09
3A7Ah  1f                   FBA7h:000Ah    P POP DS
3A7Bh  fa                   FBA7h:000Bh    P CLI
3A7Ch  73 07                FBA7h:000Ch    P JNC 3A85
3A7Eh  c6 06 20 01 23       FBA7h:000Eh    P MOV BYTE [0120], 23
3A83h  eb d3                FBA8h:0003h    P JMPS 3A58
3A85h  bb 82 64             FBA8h:0005h    P MOV BX, 6482
3A88h  8a 07                FBA8h:0008h    P MOV AL, BYTE [BX]
3A8Ah  8a e0                FBA8h:000Ah    P MOV AH, AL
3A8Ch  b1 04                FBA8h:000Ch    P MOV CL, 04
3A8Eh  d2 e8                FBA8h:000Eh    P SHR AL, CL
3A90h  24 03                FBA9h:0000h    P AND AL, 03
3A92h  b3 1f                FBA9h:0002h    P MOV BL, 1F
3A94h  02 c3                FBA9h:0004h    P ADD AL, BL
3A96h  a2 20 01             FBA9h:0006h    P MOV [0120], AL
3A99h  86 c4                FBA9h:0009h    P XCHG AH, AL
3A9Bh  32 e4                FBA9h:000Bh    P XOR AH, AH
3A9Dh  a3 25 01             FBA9h:000Dh    P MOV [0125], AX
3AA0h  eb b6                FBAAh:0000h    P JMPS 3A58
3AA2h  fa                   FBAAh:0002h    P CLI
3AA3h  33 c0                FBAAh:0003h    P XOR AX, AX
3AA5h  8e c0                FBAAh:0005h    P MOV ES, AX
3AA7h  b8 00 3a             FBAAh:0007h    P MOV AX, 3A00
3AAAh  8e d8                FBAAh:000Ah    P MOV DS, AX
3AACh  8e d0                FBAAh:000Ch    P MOV SS, AX
3AAEh  bc 00 6f             FBAAh:000Eh    P MOV SP, 6F00
3AB1h  26 c6 06 3b 01 ff    FBABh:0001h    P MOV BYTE [ES:013B], FF
3AB7h  e8 e9 23             FBABh:0007h    P CALL 5EA3
3ABAh  e8 fd 23             FBABh:000Ah    P CALL 5EBA
3ABDh  e8 41 1b             FBABh:000Dh    P CALL 5601
3AC0h  c6 06 2c 00 00       FBACh:0000h    P MOV BYTE [002C], 00
3AC5h  ba ca ff             FBACh:0005h    P MOV DX, FFCA
3AC8h  b8 04 00             FBACh:0008h    P MOV AX, 0004
3ACBh  ef                   FBACh:000Bh    P OUT DX, AX
3ACCh  ba da ff             FBACh:000Ch    P MOV DX, FFDA
3ACFh  ef                   FBACh:000Fh    P OUT DX, AX
3AD0h  ba 02 00             FBADh:0000h    P MOV DX, 0002
3AD3h  b0 f9                FBADh:0003h    P MOV AL, F9
3AD5h  ee                   FBADh:0005h    P OUT DX, AL
3AD6h  ba 22 ff             FBADh:0006h    P MOV DX, FF22
3AD9h  b8 00 80             FBADh:0009h    P MOV AX, 8000
3ADCh  ef                   FBADh:000Ch    P OUT DX, AX
3ADDh  fb                   FBADh:000Dh    P STI
3ADEh  26 a0 67 00          FBADh:000Eh    P MOV AL, [ES:0067]
3AE2h  e8 ec 1a             FBAEh:0002h    P CALL 55D1
3AE5h  73 1c                FBAEh:0005h    P JNC 3B03
3AE7h  b4 00                FBAEh:0007h    P MOV AH, 00
3AE9h  b0 19                FBAEh:0009h    P MOV AL, 19
3AEBh  e8 7d 22             FBAEh:000Bh    P CALL 5D6B
3AEEh  e8 e0 1a             FBAEh:000Eh    P CALL 55D1
3AF1h  73 10                FBAFh:0001h    P JNC 3B03
3AF3h  80 3e 2d 00 00       FBAFh:0003h    P CMP BYTE [002D], 00
3AF8h  74 05                FBAFh:0008h    P JZ 3AFF
3AFAh  b0 00                FBAFh:000Ah    P MOV AL, 00
3AFCh  e9 04 00             FBAFh:000Ch    P JMPN 3B03
3AFFh  b0 06                FBAFh:000Fh    P MOV AL, 06
3B01h  eb 00                FBB0h:0001h    P JMPS 3B03
3B03h  32 e4                FBB0h:0003h    P XOR AH, AH
3B05h  50                   FBB0h:0005h    P PUSH AX
3B06h  06                   FBB0h:0006h    P PUSH ES
3B07h  b8 00 00             FBB0h:0007h    P MOV AX, 0000
3B0Ah  e8 31 de             FBB0h:000Ah    P CALL 193E
3B0Dh  b8 c9 0d             FBB0h:000Dh    P MOV AX, 0DC9
3B10h  b9 ff ff             FBB1h:0000h    P MOV CX, FFFF
3B13h  e8 43 df             FBB1h:0003h    P CALL 1A59
3B16h  07                   FBB1h:0006h    P POP ES
3B17h  58                   FBB1h:0007h    P POP AX
3B18h  3c 08                FBB1h:0008h    P CMP AL, 08
3B1Ah  74 30                FBB1h:000Ah    P JZ 3B4C
3B1Ch  e8 b5 23             FBB1h:000Ch    P CALL 5ED4
3B1Fh  bf 2c 25             FBB1h:000Fh    P MOV DI, 252C
3B22h  d1 e0                FBB2h:0002h    P SHL AX, 1
3B24h  03 f8                FBB2h:0004h    P ADD DI, AX
3B26h  2e ff 95 00 00       FBB2h:0006h    P CALL WORD [CS:DI+0000]
3B2Bh  80 3e 2c 00 ff       FBB2h:000Bh    P CMP BYTE [002C], FF
3B30h  75 29                FBB3h:0000h    P JNZ 3B5B
3B32h  ba 76 00             FBB3h:0002h    P MOV DX, 0076
3B35h  b0 0a                FBB3h:0005h    P MOV AL, 0A
3B37h  ee                   FBB3h:0007h    P OUT DX, AL
3B38h  ff 2e 33 00          FBB3h:0008h    P JMPF WORD [0033]
3B3Ch  7b 25 7b 25 7b 25 7b 25 7b 25 e6 38 a8 25 6e 52 ? |{%{%{%{%{%.8.%nR|
3B4Ch  b8 01 30             FBB4h:000Ch    P MOV AX, 3001
3B4Fh  e8 ec dd             FBB4h:000Fh    P CALL 193E
3B52h  b8 45 0e             FBB5h:0002h    P MOV AX, 0E45
3B55h  b9 0c 00             FBB5h:0005h    P MOV CX, 000C
3B58h  e8 fe de             FBB5h:0008h    P CALL 1A59
3B5Bh  32 c0                FBB5h:000Bh    P XOR AL, AL
3B5Dh  26 a2 67 00          FBB5h:000Dh    P MOV [ES:0067], AL
3B61h  b8 41 30             FBB6h:0001h    P MOV AX, 3041
3B64h  e8 d7 dd             FBB6h:0004h    P CALL 193E
3B67h  b8 3a 0e             FBB6h:0007h    P MOV AX, 0E3A
3B6Ah  b9 0b 00             FBB6h:000Ah    P MOV CX, 000B
3B6Dh  e8 e9 de             FBB6h:000Dh    P CALL 1A59
3B70h  33 c0                FBB7h:0000h    P XOR AX, AX
3B72h  8e c0                FBB7h:0002h    P MOV ES, AX
3B74h  26 c6 06 3b 01 00    FBB7h:0004h    P MOV BYTE [ES:013B], 00
3B7Ah  ba 02 00             FBB7h:000Ah    P MOV DX, 0002
3B7Dh  b0 fd                FBB7h:000Dh    P MOV AL, FD
3B7Fh  ee                   FBB7h:000Fh    P OUT DX, AL
3B80h  ba 22 ff             FBB8h:0000h    P MOV DX, FF22
3B83h  b8 00 80             FBB8h:0003h    P MOV AX, 8000
3B86h  ef                   FBB8h:0006h    P OUT DX, AX
3B87h  fb                   FBB8h:0007h    P STI
3B88h  e9 fd ff             FBB8h:0008h    P JMPN 3B88
3B8Bh  d0 e8 50 a2 32 00 04 41 26 a2 67 00             ? |..P.2..A&.g.|
3B97h  58                   FBB9h:0007h    P POP AX
3B98h  bb 2d 00             FBB9h:0008h    P MOV BX, 002D
3B9Bh  d7                   FBB9h:000Bh    P XLAT
3B9Ch  3c 00                FBB9h:000Ch    P CMP AL, 00
3B9Eh  bb 69 00             FBB9h:000Eh    P MOV BX, 0069
3BA1h  75 03                FBBAh:0001h    P JNZ 3BA6
3BA3h  e9 b2 19             FBBAh:0003h    P JMPN 5558
3BA6h  3c 01                FBBAh:0006h    P CMP AL, 01
3BA8h  74 07                FBBAh:0008h    P JZ 3BB1
3BAAh  26 c6 07 10          FBBAh:000Ah    P MOV BYTE [ES:BX], 10
3BAEh  e9 b7 19             FBBAh:000Eh    P JMPN 5568
3BB1h  26 c6 07 01          FBBBh:0001h    P MOV BYTE [ES:BX], 01
3BB5h  e9 06 19             FBBBh:0005h    P JMPN 54BE
3BB8h  2e a1 02 00 8e c0 26 80 3e 5d 00 ff 74 10 b8 01 ? |......&.>]..t...|
3BC8h  30 e8 72 dd b8 f0 0d b9 13 00 e8 84 de c3 e9 3a ? |0.r............:|
3BD8h  10                                              ? |.|
3BD9h  60                   FBBDh:0009h    P PUSHA
3BDAh  b8 00 3a             FBBDh:000Ah    P MOV AX, 3A00
3BDDh  8e c0                FBBDh:000Dh    P MOV ES, AX
3BDFh  bf 30 11             FBBDh:000Fh    P MOV DI, 1130
3BE2h  b9 03 00             FBBEh:0002h    P MOV CX, 0003
3BE5h  f3 a5                FBBEh:0005h    P REP MOVSW
3BE7h  61                   FBBEh:0007h    P POPA
3BE8h  c3                   FBBEh:0008h    P RETN
3BE9h  9c                   FBBEh:0009h    P PUSHF
3BEAh  fa                   FBBEh:000Ah    P CLI
3BEBh  83 3e 1a 11 00       FBBEh:000Bh    P CMP WORD [111A], +00
3BF0h  75 f9                FBBFh:0000h    P JNZ 3BEB
3BF2h  a3 1a 11             FBBFh:0002h    P MOV [111A], AX
3BF5h  ba 00 01             FBBFh:0005h    P MOV DX, 0100
3BF8h  ec                   FBBFh:0008h    P IN AL, DX
3BF9h  9d                   FBBFh:0009h    P POPF
3BFAh  c3                   FBBFh:000Ah    P RETN
3BFBh  86 cd                FBBFh:000Bh    P XCHG CH, CL
3BFDh  89 0e 36 11          FBBFh:000Dh    P MOV WORD [1136], CX
3C01h  86 cd                FBC0h:0001h    P XCHG CH, CL
3C03h  83 f9 2e             FBC0h:0003h    P CMP CX, +2E
3C06h  73 03                FBC0h:0006h    P JNC 3C0B
3C08h  b9 2e 00             FBC0h:0008h    P MOV CX, 002E
3C0Bh  81 c9 00 80          FBC0h:000Bh    P OR CX, 8000
3C0Fh  89 0e 38 11          FBC0h:000Fh    P MOV WORD [1138], CX
3C13h  c7 06 2a 11 04 80    FBC1h:0003h    P MOV WORD [112A], 8004
3C19h  b8 00 01             FBC1h:0009h    P MOV AX, 0100
3C1Ch  e8 ca ff             FBC1h:000Ch    P CALL 3BE9
3C1Fh  e8 f1 07             FBC1h:000Fh    P CALL 4413
3C22h  0a c0                FBC2h:0002h    P OR AL, AL
3C24h  75 07                FBC2h:0004h    P JNZ 3C2D
3C26h  c7 06 28 11 00 00    FBC2h:0006h    P MOV WORD [1128], 0000
3C2Ch  c3                   FBC2h:000Ch    P RETN
3C2Dh  c3                   FBC2h:000Dh    P RETN
3C2Eh  95 27 9e 27 95 27 59 28 24 28 c6 06 73 5b ff e8 ? |.'.'.'Y($(..s[..|
3C3Eh  e2 03                                           ? |..|

; --- [UKLAR] 3C40h-3C4Fh  (fysisk FBC40h-FBC4Fh, 16 B)  nået R=0 P=7  MOV=13% CTRL=0% DB=0% 1B=39% sjelden=9% FF=2% top=12% dist=67% ascii=35% memMOV=67% avgL=2.1 R=0% n=23 [statistik over 3C30h-3C5Fh] ---
3C40h  0a c0                FBC4h:0000h    P ? OR AL, AL
3C42h  75 1f                FBC4h:0002h    P ? JNZ 3C63
3C44h  9c                   FBC4h:0004h    P ? PUSHF
3C45h  fa                   FBC4h:0005h    P ? CLI
3C46h  c6 06 90 5b 00       FBC4h:0006h    P ? MOV BYTE [5B90], 00
3C4Bh  33 c9                FBC4h:000Bh    P ? XOR CX, CX
3C4Dh  87 0e 59 5b          FBC4h:000Dh    P ? XCHG WORD [5B59], CX

; --- [KODE] 3C50h-3C9Fh  (fysisk FBC50h-FBC9Fh, 80 B)  nået R=0 P=36  MOV=32% CTRL=0% DB=0% 1B=26% sjelden=0% FF=0% top=12% dist=67% ascii=29% memMOV=67% avgL=2.7 R=0% n=19 [statistik over 3C40h-3C6Fh] ---
3C51h  bb 00 00             FBC5h:0001h    P MOV BX, 0000
3C54h  87 1e 5b 5b          FBC5h:0004h    P XCHG WORD [5B5B], BX
3C58h  c7 06 5d 5b 00 00    FBC5h:0008h    P MOV WORD [5B5D], 0000
3C5Eh  9d                   FBC5h:000Eh    P POPF
3C5Fh  0b c9                FBC5h:000Fh    P OR CX, CX
3C61h  75 15                FBC6h:0001h    P JNZ 3C78
3C63h  06                   FBC6h:0003h    P PUSH ES
3C64h  2e a1 02 00          FBC6h:0004h    P MOV AX, [CS:0002]
3C68h  8e c0                FBC6h:0008h    P MOV ES, AX
3C6Ah  26 a1 35 01          FBC6h:000Ah    P MOV AX, [ES:0135]
3C6Eh  07                   FBC6h:000Eh    P POP ES
3C6Fh  3b 06 71 5b          FBC6h:000Fh    P CMP AX, WORD [5B71]
3C73h  72 c8                FBC7h:0003h    P JC 3C3D
3C75h  b0 01                FBC7h:0005h    P MOV AL, 01
3C77h  c3                   FBC7h:0007h    P RETN
3C78h  e8 9b 00             FBC7h:0008h    P CALL 3D16
3C7Bh  51                   FBC7h:000Bh    P PUSH CX
3C7Ch  8b 77 04             FBC7h:000Ch    P MOV SI, WORD [BX+04]
3C7Fh  56                   FBC7h:000Fh    P PUSH SI
3C80h  8b 77 06             FBC8h:0000h    P MOV SI, WORD [BX+06]
3C83h  f7 04 00 80          FBC8h:0003h    P TEST WORD [SI], 8000
3C87h  75 05                FBC8h:0007h    P JNZ 3C8E
3C89h  e8 ee 03             FBC8h:0009h    P CALL 407A
3C8Ch  eb 5f                FBC8h:000Ch    P JMPS 3CED
3C8Eh  8b 7c 04             FBC8h:000Eh    P MOV DI, WORD [SI+04]
3C91h  8b 44 06             FBC9h:0001h    P MOV AX, WORD [SI+06]
3C94h  57                   FBC9h:0004h    P PUSH DI
3C95h  b9 04 00             FBC9h:0005h    P MOV CX, 0004
3C98h  f8                   FBC9h:0008h    P CLC
3C99h  d1 d8                FBC9h:0009h    P RCR AX, 1
3C9Bh  d1 df                FBC9h:000Bh    P RCR DI, 1
3C9Dh  e2 f9                FBC9h:000Dh    P LOOP 3C98
3C9Fh  8e c7                FBC9h:000Fh    P MOV ES, DI

; --- [UKLAR] 3CA0h-3CBFh  (fysisk FBCA0h-FBCBFh, 32 B)  nået R=0 P=10  MOV=17% CTRL=0% DB=0% 1B=17% sjelden=0% FF=0% top=8% dist=71% ascii=40% memMOV=33% avgL=2.7 R=0% n=18 [statistik over 3C90h-3CBFh] ---
3CA1h  5f                   FBCAh:0001h    P ? POP DI
3CA2h  81 e7 0f 00          FBCAh:0002h    P ? AND DI, 000F
3CA6h  26 80 3d 08          FBCAh:0006h    P ? CMP BYTE [ES:DI], 08
3CAAh  75 3e                FBCAh:000Ah    P ? JNZ 3CEA
3CACh  26 80 7d 01 08       FBCAh:000Ch    P ? CMP BYTE [ES:DI+01], 08
3CB1h  75 37                FBCBh:0001h    P ? JNZ 3CEA
3CB3h  26 80 7d 02 03       FBCBh:0003h    P ? CMP BYTE [ES:DI+02], 03
3CB8h  75 30                FBCBh:0008h    P ? JNZ 3CEA
3CBAh  80 3e 73 5b 00       FBCBh:000Ah    P ? CMP BYTE [5B73], 00
3CBFh  74 19                FBCBh:000Fh    P ? JZ 3CDA

; --- [KODE] 3CC0h-410Fh  (fysisk FBCC0h-FC10Fh, 1104 B)  nået R=0 P=342  MOV=12% CTRL=6% DB=0% 1B=12% sjelden=0% FF=4% top=8% dist=69% ascii=50% memMOV=50% avgL=2.8 R=0% n=17 [statistik over 3CB0h-3CDFh] ---
3CC1h  a0 7c 5b             FBCCh:0001h    P MOV AL, [5B7C]
3CC4h  26 38 45 03          FBCCh:0004h    P CMP BYTE [ES:DI+03], AL
3CC8h  75 10                FBCCh:0008h    P JNZ 3CDA
3CCAh  53                   FBCCh:000Ah    P PUSH BX
3CCBh  8a d8                FBCCh:000Bh    P MOV BL, AL
3CCDh  32 ff                FBCCh:000Dh    P XOR BH, BH
3CCFh  d1 e3                FBCCh:000Fh    P SHL BX, 1
3CD1h  2e ff 97 1e 26       FBCDh:0001h    P CALL WORD [CS:BX+261E]
3CD6h  5b                   FBCDh:0006h    P POP BX
3CD7h  e9 13 00             FBCDh:0007h    P JMPN 3CED
3CDAh  26 80 7d 03 01       FBCDh:000Ah    P CMP BYTE [ES:DI+03], 01
3CDFh  74 1d                FBCDh:000Fh    P JZ 3CFE
3CE1h  26 80 7d 03 03       FBCEh:0001h    P CMP BYTE [ES:DI+03], 03
3CE6h  b0 03                FBCEh:0006h    P MOV AL, 03
3CE8h  74 e0                FBCEh:0008h    P JZ 3CCA
3CEAh  e8 8d 03             FBCEh:000Ah    P CALL 407A
3CEDh  5b                   FBCEh:000Dh    P POP BX
3CEEh  59                   FBCEh:000Eh    P POP CX
3CEFh  e2 87                FBCEh:000Fh    P LOOP 3C78
3CF1h  80 3e 73 5b ff       FBCFh:0001h    P CMP BYTE [5B73], FF
3CF6h  75 03                FBCFh:0006h    P JNZ 3CFB
3CF8h  e9 42 ff             FBCFh:0008h    P JMPN 3C3D
3CFBh  32 c0                FBCFh:000Bh    P XOR AL, AL
3CFDh  c3                   FBCFh:000Dh    P RETN
3CFEh  e8 83 00             FBCFh:000Eh    P CALL 3D84
3D01h  0a c0                FBD0h:0001h    P OR AL, AL
3D03h  75 e5                FBD0h:0003h    P JNZ 3CEA
3D05h  a0 7d 5b             FBD0h:0005h    P MOV AL, [5B7D]
3D08h  26 38 45 08          FBD0h:0008h    P CMP BYTE [ES:DI+08], AL
3D0Ch  75 dc                FBD0h:000Ch    P JNZ 3CEA
3D0Eh  60                   FBD0h:000Eh    P PUSHA
3D0Fh  e8 26 08             FBD0h:000Fh    P CALL 4538
3D12h  61                   FBD1h:0002h    P POPA
3D13h  e9 d4 ff             FBD1h:0003h    P JMPN 3CEA
3D16h  60                   FBD1h:0006h    P PUSHA
3D17h  80 3e 58 5b 00       FBD1h:0007h    P CMP BYTE [5B58], 00
3D1Ch  74 4d                FBD1h:000Ch    P JZ 3D6B
3D1Eh  80 3e 64 5b 04       FBD1h:000Eh    P CMP BYTE [5B64], 04
3D23h  72 46                FBD2h:0003h    P JC 3D6B
3D25h  80 3e 63 5b 04       FBD2h:0005h    P CMP BYTE [5B63], 04
3D2Ah  72 3f                FBD2h:000Ah    P JC 3D6B
3D2Ch  9c                   FBD2h:000Ch    P PUSHF
3D2Dh  fa                   FBD2h:000Dh    P CLI
3D2Eh  8b 36 5f 5b          FBD2h:000Eh    P MOV SI, WORD [5B5F]
3D32h  8b 3e 65 5b          FBD3h:0002h    P MOV DI, WORD [5B65]
3D36h  89 7c 06             FBD3h:0006h    P MOV WORD [SI+06], DI
3D39h  89 36 1e 11          FBD3h:0009h    P MOV WORD [111E], SI
3D3Dh  c6 06 64 5b 00       FBD3h:000Dh    P MOV BYTE [5B64], 00
3D42h  c7 06 5f 5b 00 00    FBD4h:0002h    P MOV WORD [5B5F], 0000
3D48h  c7 06 61 5b 00 00    FBD4h:0008h    P MOV WORD [5B61], 0000
3D4Eh  c6 06 63 5b 00       FBD4h:000Eh    P MOV BYTE [5B63], 00
3D53h  c7 06 65 5b 00 00    FBD5h:0003h    P MOV WORD [5B65], 0000
3D59h  c7 06 67 5b 00 00    FBD5h:0009h    P MOV WORD [5B67], 0000
3D5Fh  c6 06 58 5b 00       FBD5h:000Fh    P MOV BYTE [5B58], 00
3D64h  9d                   FBD6h:0004h    P POPF
3D65h  b8 10 00             FBD6h:0005h    P MOV AX, 0010
3D68h  e8 7e fe             FBD6h:0008h    P CALL 3BE9
3D6Bh  61                   FBD6h:000Bh    P POPA
3D6Ch  c3                   FBD6h:000Ch    P RETN
3D6Dh  06                   FBD6h:000Dh    P PUSH ES
3D6Eh  60                   FBD6h:000Eh    P PUSHA
3D6Fh  b8 00 3a             FBD6h:000Fh    P MOV AX, 3A00
3D72h  8e c0                FBD7h:0002h    P MOV ES, AX
3D74h  bf 91 5b             FBD7h:0004h    P MOV DI, 5B91
3D77h  8b f3                FBD7h:0007h    P MOV SI, BX
3D79h  83 c6 0e             FBD7h:0009h    P ADD SI, +0E
3D7Ch  b9 06 00             FBD7h:000Ch    P MOV CX, 0006
3D7Fh  f3 a4                FBD7h:000Fh    P REP MOVSB
3D81h  61                   FBD8h:0001h    P POPA
3D82h  07                   FBD8h:0002h    P POP ES
3D83h  c3                   FBD8h:0003h    P RETN
3D84h  57                   FBD8h:0004h    P PUSH DI
3D85h  56                   FBD8h:0005h    P PUSH SI
3D86h  be 91 5b             FBD8h:0006h    P MOV SI, 5B91
3D89h  8b fb                FBD8h:0009h    P MOV DI, BX
3D8Bh  83 c7 0e             FBD8h:000Bh    P ADD DI, +0E
3D8Eh  b9 06 00             FBD8h:000Eh    P MOV CX, 0006
3D91h  8a 05                FBD9h:0001h    P MOV AL, BYTE [DI]
3D93h  38 04                FBD9h:0003h    P CMP BYTE [SI], AL
3D95h  75 09                FBD9h:0005h    P JNZ 3DA0
3D97h  47                   FBD9h:0007h    P INC DI
3D98h  46                   FBD9h:0008h    P INC SI
3D99h  e2 f6                FBD9h:0009h    P LOOP 3D91
3D9Bh  32 c0                FBD9h:000Bh    P XOR AL, AL
3D9Dh  5e                   FBD9h:000Dh    P POP SI
3D9Eh  5f                   FBD9h:000Eh    P POP DI
3D9Fh  c3                   FBD9h:000Fh    P RETN
3DA0h  b0 01                FBDAh:0000h    P MOV AL, 01
3DA2h  5e                   FBDAh:0002h    P POP SI
3DA3h  5f                   FBDAh:0003h    P POP DI
3DA4h  c3                   FBDAh:0004h    P RETN
3DA5h  8b ec 8b 5e 02 e8 cd 02 c3 a0 7d 5b 26 38 45 08 ? |...^......}[&8E.|
3DB5h  75 57 26 8a 45 11                               ? |uW&.E.|
3DBBh  a2 7f 5b             FBDBh:000Bh    P MOV [5B7F], AL
3DBEh  26 8a 45 12          FBDBh:000Eh    P MOV AL, BYTE [ES:DI+12]
3DC2h  a2 bf 5b             FBDCh:0002h    P MOV [5BBF], AL
3DC5h  57                   FBDCh:0005h    P PUSH DI
3DC6h  8b f7                FBDCh:0006h    P MOV SI, DI
3DC8h  83 c6 09             FBDCh:0008h    P ADD SI, +09
3DCBh  b9 08 00             FBDCh:000Bh    P MOV CX, 0008
3DCEh  bf 80 5b             FBDCh:000Eh    P MOV DI, 5B80
3DD1h  06                   FBDDh:0001h    P PUSH ES
3DD2h  b8 00 3a             FBDDh:0002h    P MOV AX, 3A00
3DD5h  8e c0                FBDDh:0005h    P MOV ES, AX
3DD7h  1f                   FBDDh:0007h    P POP DS
3DD8h  f3 a4                FBDDh:0008h    P REP MOVSB
3DDAh  1e                   FBDDh:000Ah    P PUSH DS
3DDBh  07                   FBDDh:000Bh    P POP ES
3DDCh  b8 00 3a             FBDDh:000Ch    P MOV AX, 3A00
3DDFh  8e d8                FBDDh:000Fh    P MOV DS, AX
3DE1h  5f                   FBDEh:0001h    P POP DI
3DE2h  26 8a 45 04          FBDEh:0002h    P MOV AL, BYTE [ES:DI+04]
3DE6h  a2 89 5b             FBDEh:0006h    P MOV [5B89], AL
3DE9h  8b ec                FBDEh:0009h    P MOV BP, SP
3DEBh  8b 5e 02             FBDEh:000Bh    P MOV BX, WORD [BP+02]
3DEEh  e8 7c ff             FBDEh:000Eh    P CALL 3D6D
3DF1h  c6 06 8c 5b 00       FBDFh:0001h    P MOV BYTE [5B8C], 00
3DF6h  c6 06 8b 5b 00       FBDFh:0006h    P MOV BYTE [5B8B], 00
3DFBh  e8 3a 07             FBDFh:000Bh    P CALL 4538
3DFEh  8b ec                FBDFh:000Eh    P MOV BP, SP
3E00h  8b 5e 02             FBE0h:0000h    P MOV BX, WORD [BP+02]
3E03h  e8 74 02             FBE0h:0003h    P CALL 407A
3E06h  32 c0                FBE0h:0006h    P XOR AL, AL
3E08h  c6 06 73 5b 00       FBE0h:0008h    P MOV BYTE [5B73], 00
3E0Dh  c3                   FBE0h:000Dh    P RETN
3E0Eh  a0 7e 5b                                        ? |.~[|
3E11h  26 38 45 08          FBE1h:0001h    P CMP BYTE [ES:DI+08], AL
3E15h  74 0b                FBE1h:0005h    P JZ 3E22
3E17h  8b ec                FBE1h:0007h    P MOV BP, SP
3E19h  8b 5e 02             FBE1h:0009h    P MOV BX, WORD [BP+02]
3E1Ch  e8 5b 02             FBE1h:000Ch    P CALL 407A
3E1Fh  b0 01                FBE1h:000Fh    P MOV AL, 01
3E21h  c3                   FBE2h:0001h    P RETN
3E22h  b8 00 30             FBE2h:0002h    P MOV AX, 3000
3E25h  e8 16 db             FBE2h:0005h    P CALL 193E
3E28h  b8 53 11             FBE2h:0008h    P MOV AX, 1153
3E2Bh  b9 ff ff             FBE2h:000Bh    P MOV CX, FFFF
3E2Eh  e8 28 dc             FBE2h:000Eh    P CALL 1A59
3E31h  b0 02                FBE3h:0001h    P MOV AL, 02
3E33h  c3                   FBE3h:0003h    P RETN
3E34h  8b ec 8b 5e 02 e8 48 ff 0a c0 75 0e a0 8b 5b 26 ? |...^..H...u...[&|
3E44h  3a 45 04 75 05 32 c0 e9 0b 00 8b ec 8b 5e 02 e8 ? |:E.u.2.......^..|
3E54h  24 02 b0 01 c3 8b ec 8b 5e 02 e8 19 02 b0 00 c6 ? |$.......^.......|
3E64h  06 73 5b 00 c3 8b ec 8b 5e 02 e8 13 ff 0a c0 75 ? |.s[.....^......u|
3E74h  6d 26 80 7d 01 08 75 66 26 80 3d 08 75 60 26 80 ? |m&.}..uf&.=.u`&.|
3E84h  7d 02 03 75 59 26 8a 45 04                      ? |}..uY&.E.|
3E8Dh  38 06 8c 5b          FBE8h:000Dh    P CMP BYTE [5B8C], AL
3E91h  75 48                FBE9h:0001h    P JNZ 3EDB
3E93h  a0 e8 5b             FBE9h:0003h    P MOV AL, [5BE8]
3E96h  26 3a 45 0b          FBE9h:0006h    P CMP AL, BYTE [ES:DI+0B]
3E9Ah  75 36                FBE9h:000Ah    P JNZ 3ED2
3E9Ch  26 8a 45 06          FBE9h:000Ch    P MOV AL, BYTE [ES:DI+06]
3EA0h  3c 07                FBEAh:0000h    P CMP AL, 07
3EA2h  75 2e                FBEAh:0002h    P JNZ 3ED2
3EA4h  c6 06 e9 5b ff       FBEAh:0004h    P MOV BYTE [5BE9], FF
3EA9h  fe 06 8c 5b          FBEAh:0009h    P INC BYTE [5B8C]
3EADh  80 26 8c 5b 01       FBEAh:000Dh    P AND BYTE [5B8C], 01
3EB2h  c6 06 73 5b 00       FBEBh:0002h    P MOV BYTE [5B73], 00
3EB7h  8c 06 69 5b          FBEBh:0007h    P MOV WORD [5B69], ES
3EBBh  89 3e 6b 5b          FBEBh:000Bh    P MOV WORD [5B6B], DI
3EBFh  06                   FBEBh:000Fh    P PUSH ES
3EC0h  57                   FBECh:0000h    P PUSH DI
3EC1h  e8 aa 06             FBECh:0001h    P CALL 456E
3EC4h  5f                   FBECh:0004h    P POP DI
3EC5h  07                   FBECh:0005h    P POP ES
3EC6h  8b ec                FBECh:0006h    P MOV BP, SP
3EC8h  8b 5e 02             FBECh:0008h    P MOV BX, WORD [BP+02]
3ECBh  89 1e 6d 5b          FBECh:000Bh    P MOV WORD [5B6D], BX
3ECFh  32 c0                FBECh:000Fh    P XOR AL, AL
3ED1h  c3                   FBEDh:0001h    P RETN
3ED2h  fe 06 8c 5b          FBEDh:0002h    P INC BYTE [5B8C]
3ED6h  80 26 8c 5b 01       FBEDh:0006h    P AND BYTE [5B8C], 01
3EDBh  06                   FBEDh:000Bh    P PUSH ES
3EDCh  57                   FBEDh:000Ch    P PUSH DI
3EDDh  e8 8e 06             FBEDh:000Dh    P CALL 456E
3EE0h  5f                   FBEEh:0000h    P POP DI
3EE1h  07                   FBEEh:0001h    P POP ES
3EE2h  8b ec                FBEEh:0002h    P MOV BP, SP
3EE4h  8b 5e 02             FBEEh:0004h    P MOV BX, WORD [BP+02]
3EE7h  e8 90 01             FBEEh:0007h    P CALL 407A
3EEAh  b0 01                FBEEh:000Ah    P MOV AL, 01
3EECh  c3                   FBEEh:000Ch    P RETN
3EEDh  c7 06 28 11 00 00    FBEEh:000Dh    P MOV WORD [1128], 0000
3EF3h  c7 06 2a 11 00 00    FBEFh:0003h    P MOV WORD [112A], 0000
3EF9h  c7 06 2c 11 00 00    FBEFh:0009h    P MOV WORD [112C], 0000
3EFFh  b8 38 11             FBEFh:000Fh    P MOV AX, 1138
3F02h  a3 2e 11             FBF0h:0002h    P MOV [112E], AX
3F05h  c7 06 36 11 00 00    FBF0h:0005h    P MOV WORD [1136], 0000
3F0Bh  c7 06 38 11 00 80    FBF0h:000Bh    P MOV WORD [1138], 8000
3F11h  c7 06 3a 11 00 00    FBF1h:0001h    P MOV WORD [113A], 0000
3F17h  bf 22 5b             FBF1h:0007h    P MOV DI, 5B22
3F1Ah  c7 05 00 00          FBF1h:000Ah    P MOV WORD [DI], 0000
3F1Eh  c7 45 02 02 00       FBF1h:000Eh    P MOV WORD [DI+02], 0002
3F23h  c7 45 04 2c 5b       FBF2h:0003h    P MOV WORD [DI+04], 5B2C
3F28h  c7 45 06 04 0a       FBF2h:0008h    P MOV WORD [DI+06], 0A04
3F2Dh  c7 45 08 00 66       FBF2h:000Dh    P MOV WORD [DI+08], 6600
3F32h  c7 45 0a 00 00       FBF3h:0002h    P MOV WORD [DI+0A], 0000
3F37h  b8 01 00             FBF3h:0007h    P MOV AX, 0001
3F3Ah  89 45 0c             FBF3h:000Ah    P MOV WORD [DI+0C], AX
3F3Dh  b8 38 5b             FBF3h:000Dh    P MOV AX, 5B38
3F40h  89 45 0e             FBF4h:0000h    P MOV WORD [DI+0E], AX
3F43h  c7 45 16 00 00       FBF4h:0003h    P MOV WORD [DI+16], 0000
3F48h  b8 03 00             FBF4h:0008h    P MOV AX, 0003
3F4Bh  89 45 18             FBF4h:000Bh    P MOV WORD [DI+18], AX
3F4Eh  c7 45 1a 46 5b       FBF4h:000Eh    P MOV WORD [DI+1A], 5B46
3F53h  c7 45 1c 06 00       FBF5h:0003h    P MOV WORD [DI+1C], 0006
3F58h  be d1 5b             FBF5h:0008h    P MOV SI, 5BD1
3F5Bh  8b 04                FBF5h:000Bh    P MOV AX, WORD [SI]
3F5Dh  89 45 1e             FBF5h:000Dh    P MOV WORD [DI+1E], AX
3F60h  8b 44 02             FBF6h:0000h    P MOV AX, WORD [SI+02]
3F63h  89 45 20             FBF6h:0003h    P MOV WORD [DI+20], AX
3F66h  8b 44 04             FBF6h:0006h    P MOV AX, WORD [SI+04]
3F69h  89 45 22             FBF6h:0009h    P MOV WORD [DI+22], AX
3F6Ch  c7 45 24 00 00       FBF6h:000Ch    P MOV WORD [DI+24], 0000
3F71h  c7 45 26 02 80       FBF7h:0001h    P MOV WORD [DI+26], 8002
3F76h  c7 45 28 2c 5b       FBF7h:0006h    P MOV WORD [DI+28], 5B2C
3F7Bh  c7 45 2a 04 0a       FBF7h:000Bh    P MOV WORD [DI+2A], 0A04
3F80h  c7 45 2c 00 26       FBF8h:0000h    P MOV WORD [DI+2C], 2600
3F85h  c7 06 18 11 00 00    FBF8h:0005h    P MOV WORD [1118], 0000
3F8Bh  c7 06 1a 11 00 00    FBF8h:000Bh    P MOV WORD [111A], 0000
3F91h  c7 06 1c 11 22 5b    FBF9h:0001h    P MOV WORD [111C], 5B22
3F97h  c7 06 1e 11 a2 15    FBF9h:0007h    P MOV WORD [111E], 15A2
3F9Dh  c7 06 20 11 00 00    FBF9h:000Dh    P MOV WORD [1120], 0000
3FA3h  c7 06 22 11 00 00    FBFAh:0003h    P MOV WORD [1122], 0000
3FA9h  c7 06 24 11 00 00    FBFAh:0009h    P MOV WORD [1124], 0000
3FAFh  c7 06 26 11 00 00    FBFAh:000Fh    P MOV WORD [1126], 0000
3FB5h  b9 10 00             FBFBh:0005h    P MOV CX, 0010
3FB8h  bb 00 00             FBFBh:0008h    P MOV BX, 0000
3FBBh  bf a2 15             FBFBh:000Bh    P MOV DI, 15A2
3FBEh  be 02 17             FBFBh:000Eh    P MOV SI, 1702
3FC1h  c7 05 00 00          FBFCh:0001h    P MOV WORD [DI], 0000
3FC5h  c7 45 02 00 00       FBFCh:0005h    P MOV WORD [DI+02], 0000
3FCAh  8b c7                FBFCh:000Ah    P MOV AX, DI
3FCCh  05 16 00             FBFCh:000Ch    P ADD AX, 0016
3FCFh  89 45 04             FBFCh:000Fh    P MOV WORD [DI+04], AX
3FD2h  c7 45 06 ff ff       FBFDh:0002h    P MOV WORD [DI+06], FFFF
3FD7h  c7 45 14 00 00       FBFDh:0007h    P MOV WORD [DI+14], 0000
3FDCh  83 c7 16             FBFDh:000Ch    P ADD DI, +16
3FDFh  e2 e0                FBFDh:000Fh    P LOOP 3FC1
3FE1h  83 ef 16             FBFEh:0001h    P SUB DI, +16
3FE4h  c7 45 04 00 00       FBFEh:0004h    P MOV WORD [DI+04], 0000
3FE9h  c7 45 02 00 80       FBFEh:0009h    P MOV WORD [DI+02], 8000
3FEEh  bf a2 15             FBFEh:000Eh    P MOV DI, 15A2
3FF1h  c7 45 06 02 17       FBFFh:0001h    P MOV WORD [DI+06], 1702
3FF6h  b9 10 00             FBFFh:0006h    P MOV CX, 0010
3FF9h  bf 02 17             FBFFh:0009h    P MOV DI, 1702
3FFCh  c7 05 00 00          FBFFh:000Ch    P MOV WORD [DI], 0000
4000h  8b c7                FC00h:0000h    P MOV AX, DI
4002h  05 0a 00             FC00h:0002h    P ADD AX, 000A
4005h  89 45 02             FC00h:0005h    P MOV WORD [DI+02], AX
4008h  b8 38 04             FC00h:0008h    P MOV AX, 0438
400Bh  89 45 08             FC00h:000Bh    P MOV WORD [DI+08], AX
400Eh  83 c7 0a             FC00h:000Eh    P ADD DI, +0A
4011h  e2 e9                FC01h:0001h    P LOOP 3FFC
4013h  83 ef 0a             FC01h:0003h    P SUB DI, +0A
4016h  c7 45 02 00 00       FC01h:0006h    P MOV WORD [DI+02], 0000
401Bh  05 00 80             FC01h:000Bh    P ADD AX, 8000
401Eh  89 45 08             FC01h:000Eh    P MOV WORD [DI+08], AX
4021h  c3                   FC02h:0001h    P RETN
4022h  80 3e 58 5b 00       FC02h:0002h    P CMP BYTE [5B58], 00
4027h  74 4d                FC02h:0007h    P JZ 4076
4029h  80 3e 64 5b 00       FC02h:0009h    P CMP BYTE [5B64], 00
402Eh  74 46                FC02h:000Eh    P JZ 4076
4030h  80 3e 63 5b 00       FC03h:0000h    P CMP BYTE [5B63], 00
4035h  74 3f                FC03h:0005h    P JZ 4076
4037h  9c                   FC03h:0007h    P PUSHF
4038h  fa                   FC03h:0008h    P CLI
4039h  8b 36 5f 5b          FC03h:0009h    P MOV SI, WORD [5B5F]
403Dh  8b 3e 65 5b          FC03h:000Dh    P MOV DI, WORD [5B65]
4041h  89 7c 06             FC04h:0001h    P MOV WORD [SI+06], DI
4044h  89 36 1e 11          FC04h:0004h    P MOV WORD [111E], SI
4048h  c6 06 64 5b 00       FC04h:0008h    P MOV BYTE [5B64], 00
404Dh  c7 06 5f 5b 00 00    FC04h:000Dh    P MOV WORD [5B5F], 0000
4053h  c7 06 61 5b 00 00    FC05h:0003h    P MOV WORD [5B61], 0000
4059h  c6 06 63 5b 00       FC05h:0009h    P MOV BYTE [5B63], 00
405Eh  c7 06 65 5b 00 00    FC05h:000Eh    P MOV WORD [5B65], 0000
4064h  c7 06 67 5b 00 00    FC06h:0004h    P MOV WORD [5B67], 0000
406Ah  c6 06 58 5b 00       FC06h:000Ah    P MOV BYTE [5B58], 00
406Fh  9d                   FC06h:000Fh    P POPF
4070h  b8 10 00             FC07h:0000h    P MOV AX, 0010
4073h  e8 73 fb             FC07h:0003h    P CALL 3BE9
4076h  e8 bd 03             FC07h:0006h    P CALL 4436
4079h  c3                   FC07h:0009h    P RETN
407Ah  1e                   FC07h:000Ah    P PUSH DS
407Bh  53                   FC07h:000Bh    P PUSH BX
407Ch  cd 29                FC07h:000Ch    P INT 29
407Eh  5b                   FC07h:000Eh    P POP BX
407Fh  1f                   FC07h:000Fh    P POP DS
4080h  c3                   FC08h:0000h    P RETN
4081h  bb 40 11             FC08h:0001h    P MOV BX, 1140
4084h  bf 38 11             FC08h:0004h    P MOV DI, 1138
4087h  e8 35 01             FC08h:0007h    P CALL 41BF
408Ah  bb a2 17             FC08h:000Ah    P MOV BX, 17A2
408Dh  b9 10 00             FC08h:000Dh    P MOV CX, 0010
4090h  bf 02 17             FC09h:0000h    P MOV DI, 1702
4093h  51                   FC09h:0003h    P PUSH CX
4094h  e8 28 01             FC09h:0004h    P CALL 41BF
4097h  59                   FC09h:0007h    P POP CX
4098h  83 c7 0a             FC09h:0008h    P ADD DI, +0A
409Bh  81 c3 38 04          FC09h:000Bh    P ADD BX, 0438
409Fh  e2 f2                FC09h:000Fh    P LOOP 4093
40A1h  b8 00 30             FC0Ah:0001h    P MOV AX, 3000
40A4h  8e c0                FC0Ah:0004h    P MOV ES, AX
40A6h  bf f6 ff             FC0Ah:0006h    P MOV DI, FFF6
40A9h  26 c7 05 00 00       FC0Ah:0009h    P MOV WORD [ES:DI], 0000
40AEh  b8 00 30             FC0Ah:000Eh    P MOV AX, 3000
40B1h  bb e0 ff             FC0Bh:0001h    P MOV BX, FFE0
40B4h  b1 04                FC0Bh:0004h    P MOV CL, 04
40B6h  d3 c0                FC0Bh:0006h    P ROL AX, CL
40B8h  8a e8                FC0Bh:0008h    P MOV CH, AL
40BAh  24 f0                FC0Bh:000Ah    P AND AL, F0
40BCh  03 c3                FC0Bh:000Ch    P ADD AX, BX
40BEh  80 d5 00             FC0Bh:000Eh    P ADC CH, 00
40C1h  80 e5 0f             FC0Ch:0001h    P AND CH, 0F
40C4h  86 e9                FC0Ch:0004h    P XCHG CL, CH
40C6h  32 ed                FC0Ch:0006h    P XOR CH, CH
40C8h  26 89 45 06          FC0Ch:0008h    P MOV WORD [ES:DI+06], AX
40CCh  26 89 4d 08          FC0Ch:000Ch    P MOV WORD [ES:DI+08], CX
40D0h  1e                   FC0Dh:0000h    P PUSH DS
40D1h  b8 00 f0             FC0Dh:0001h    P MOV AX, F000
40D4h  8e d8                FC0Dh:0004h    P MOV DS, AX
40D6h  b8 00 3a             FC0Dh:0006h    P MOV AX, 3A00
40D9h  8e c0                FC0Dh:0009h    P MOV ES, AX
40DBh  bf 50 5b             FC0Dh:000Bh    P MOV DI, 5B50
40DEh  be 00 60             FC0Dh:000Eh    P MOV SI, 6000
40E1h  b9 04 00             FC0Eh:0001h    P MOV CX, 0004
40E4h  8c d8                FC0Eh:0004h    P MOV AX, DS
40E6h  1f                   FC0Eh:0006h    P POP DS
40E7h  8e c0                FC0Eh:0007h    P MOV ES, AX
40E9h  bf 00 60             FC0Eh:0009h    P MOV DI, 6000
40ECh  26 c7 05 01 00       FC0Eh:000Ch    P MOV WORD [ES:DI], 0001
40F1h  b8 18 11             FC0Fh:0001h    P MOV AX, 1118
40F4h  26 89 45 02          FC0Fh:0004h    P MOV WORD [ES:DI+02], AX
40F8h  8c d8                FC0Fh:0008h    P MOV AX, DS
40FAh  b1 04                FC0Fh:000Ah    P MOV CL, 04
40FCh  d3 e0                FC0Fh:000Ch    P SHL AX, CL
40FEh  26 89 45 04          FC0Fh:000Eh    P MOV WORD [ES:DI+04], AX
4102h  8c d8                FC10h:0002h    P MOV AX, DS
4104h  b1 0c                FC10h:0004h    P MOV CL, 0C
4106h  d3 e8                FC10h:0006h    P SHR AX, CL
4108h  26 89 45 06          FC10h:0008h    P MOV WORD [ES:DI+06], AX
410Ch  b8 00 30             FC10h:000Ch    P MOV AX, 3000
410Fh  8e c0                FC10h:000Fh    P MOV ES, AX

; --- [UKLAR] 4110h-411Fh  (fysisk FC110h-FC11Fh, 16 B)  nået R=0 P=4  MOV=82% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=8% dist=52% ascii=19% memMOV=29% avgL=2.7 R=0% n=17 [statistik over 4100h-412Fh] ---
4111h  bf e0 ff             FC11h:0001h    P ? MOV DI, FFE0
4114h  26 c7 05 01 00       FC11h:0004h    P ? MOV WORD [ES:DI], 0001
4119h  b8 18 11             FC11h:0009h    P ? MOV AX, 1118
411Ch  26 89 45 02          FC11h:000Ch    P ? MOV WORD [ES:DI+02], AX

; --- [KODE] 4120h-428Fh  (fysisk FC120h-FC28Fh, 368 B)  nået R=0 P=113  MOV=72% CTRL=0% DB=0% 1B=11% sjelden=0% FF=2% top=8% dist=62% ascii=21% memMOV=31% avgL=2.6 R=0% n=18 [statistik over 4110h-413Fh] ---
4120h  8c d8                FC12h:0000h    P MOV AX, DS
4122h  b1 04                FC12h:0002h    P MOV CL, 04
4124h  d3 e0                FC12h:0004h    P SHL AX, CL
4126h  26 89 45 04          FC12h:0006h    P MOV WORD [ES:DI+04], AX
412Ah  8c d8                FC12h:000Ah    P MOV AX, DS
412Ch  b1 0c                FC12h:000Ch    P MOV CL, 0C
412Eh  d3 e8                FC12h:000Eh    P SHR AX, CL
4130h  26 89 45 06          FC13h:0000h    P MOV WORD [ES:DI+06], AX
4134h  fa                   FC13h:0004h    P CLI
4135h  33 c0                FC13h:0005h    P XOR AX, AX
4137h  8e c0                FC13h:0007h    P MOV ES, AX
4139h  b8 22 2c             FC13h:0009h    P MOV AX, 2C22
413Ch  bf 94 00             FC13h:000Ch    P MOV DI, 0094
413Fh  ab                   FC13h:000Fh    P STOSW
4140h  8c c8                FC14h:0000h    P MOV AX, CS
4142h  ab                   FC14h:0002h    P STOSW
4143h  b8 79 2d             FC14h:0003h    P MOV AX, 2D79
4146h  bf a4 00             FC14h:0006h    P MOV DI, 00A4
4149h  ab                   FC14h:0009h    P STOSW
414Ah  8c c8                FC14h:000Ah    P MOV AX, CS
414Ch  ab                   FC14h:000Ch    P STOSW
414Dh  ba 02 00             FC14h:000Dh    P MOV DX, 0002
4150h  b0 cf                FC15h:0000h    P MOV AL, CF
4152h  ee                   FC15h:0002h    P OUT DX, AL
4153h  fb                   FC15h:0003h    P STI
4154h  8c d8                FC15h:0004h    P MOV AX, DS
4156h  8e c0                FC15h:0006h    P MOV ES, AX
4158h  ba 00 01             FC15h:0008h    P MOV DX, 0100
415Bh  ec                   FC15h:000Bh    P IN AL, DX
415Ch  e8 b4 02             FC15h:000Ch    P CALL 4413
415Fh  c7 06 18 11 00 00    FC15h:000Fh    P MOV WORD [1118], 0000
4165h  8c d8                FC16h:0005h    P MOV AX, DS
4167h  8e c0                FC16h:0007h    P MOV ES, AX
4169h  bf 32 5b             FC16h:0009h    P MOV DI, 5B32
416Ch  e8 6d 00             FC16h:000Ch    P CALL 41DC
416Fh  b8 00 01             FC16h:000Fh    P MOV AX, 0100
4172h  e8 74 fa             FC17h:0002h    P CALL 3BE9
4175h  e8 9b 02             FC17h:0005h    P CALL 4413
4178h  be 22 5b             FC17h:0008h    P MOV SI, 5B22
417Bh  81 3c 00 a0          FC17h:000Bh    P CMP WORD [SI], A000
417Fh  74 03                FC17h:000Fh    P JZ 4184
4181h  e9 29 00             FC18h:0001h    P JMPN 41AD
4184h  be 38 5b             FC18h:0004h    P MOV SI, 5B38
4187h  81 3c 00 a0          FC18h:0007h    P CMP WORD [SI], A000
418Bh  74 03                FC18h:000Bh    P JZ 4190
418Dh  e9 1d 00             FC18h:000Dh    P JMPN 41AD
4190h  fa                   FC19h:0000h    P CLI
4191h  33 c0                FC19h:0001h    P XOR AX, AX
4193h  8e c0                FC19h:0003h    P MOV ES, AX
4195h  b8 5a 2c             FC19h:0005h    P MOV AX, 2C5A
4198h  bf 94 00             FC19h:0008h    P MOV DI, 0094
419Bh  ab                   FC19h:000Bh    P STOSW
419Ch  8c c8                FC19h:000Ch    P MOV AX, CS
419Eh  ab                   FC19h:000Eh    P STOSW
419Fh  8c d8                FC19h:000Fh    P MOV AX, DS
41A1h  8e c0                FC1Ah:0001h    P MOV ES, AX
41A3h  fb                   FC1Ah:0003h    P STI
41A4h  c7 06 1c 11 28 11    FC1Ah:0004h    P MOV WORD [111C], 1128
41AAh  32 c0                FC1Ah:000Ah    P XOR AL, AL
41ACh  c3                   FC1Ah:000Ch    P RETN
41ADh  b8 00 30             FC1Ah:000Dh    P MOV AX, 3000
41B0h  e8 8b d7             FC1Bh:0000h    P CALL 193E
41B3h  b8 0f 12             FC1Bh:0003h    P MOV AX, 120F
41B6h  b9 ff ff             FC1Bh:0006h    P MOV CX, FFFF
41B9h  e8 9d d8             FC1Bh:0009h    P CALL 1A59
41BCh  b0 01                FC1Bh:000Ch    P MOV AL, 01
41BEh  c3                   FC1Bh:000Eh    P RETN
41BFh  8c d8                FC1Bh:000Fh    P MOV AX, DS
41C1h  b1 04                FC1Ch:0001h    P MOV CL, 04
41C3h  d3 c0                FC1Ch:0003h    P ROL AX, CL
41C5h  8a e8                FC1Ch:0005h    P MOV CH, AL
41C7h  24 f0                FC1Ch:0007h    P AND AL, F0
41C9h  03 c3                FC1Ch:0009h    P ADD AX, BX
41CBh  80 d5 00             FC1Ch:000Bh    P ADC CH, 00
41CEh  80 e5 0f             FC1Ch:000Eh    P AND CH, 0F
41D1h  86 e9                FC1Dh:0001h    P XCHG CL, CH
41D3h  32 ed                FC1Dh:0003h    P XOR CH, CH
41D5h  89 45 04             FC1Dh:0005h    P MOV WORD [DI+04], AX
41D8h  89 4d 06             FC1Dh:0008h    P MOV WORD [DI+06], CX
41DBh  c3                   FC1Dh:000Bh    P RETN
41DCh  be 74 5b             FC1Dh:000Ch    P MOV SI, 5B74
41DFh  80 3e 7a 5b 00       FC1Dh:000Fh    P CMP BYTE [5B7A], 00
41E4h  74 24                FC1Eh:0004h    P JZ 420A
41E6h  c7 05 00 00          FC1Eh:0006h    P MOV WORD [DI], 0000
41EAh  c7 45 01 00 00       FC1Eh:000Ah    P MOV WORD [DI+01], 0000
41EFh  c7 45 02 9a 00       FC1Eh:000Fh    P MOV WORD [DI+02], 009A
41F4h  be 74 5b             FC1Fh:0004h    P MOV SI, 5B74
41F7h  8b 44 04             FC1Fh:0007h    P MOV AX, WORD [SI+04]
41FAh  88 45 03             FC1Fh:000Ah    P MOV BYTE [DI+03], AL
41FDh  88 65 04             FC1Fh:000Dh    P MOV BYTE [DI+04], AH
4200h  8a 04                FC20h:0000h    P MOV AL, BYTE [SI]
4202h  88 45 05             FC20h:0002h    P MOV BYTE [DI+05], AL
4205h  8c d8                FC20h:0005h    P MOV AX, DS
4207h  8e c0                FC20h:0007h    P MOV ES, AX
4209h  c3                   FC20h:0009h    P RETN
420Ah  8b 44 04             FC20h:000Ah    P MOV AX, WORD [SI+04]
420Dh  8b 14                FC20h:000Dh    P MOV DX, WORD [SI]
420Fh  d1 e2                FC20h:000Fh    P SHL DX, 1
4211h  f8                   FC21h:0001h    P CLC
4212h  d1 d0                FC21h:0002h    P RCL AX, 1
4214h  73 01                FC21h:0004h    P JNC 4217
4216h  42                   FC21h:0006h    P INC DX
4217h  be eb 5b             FC21h:0007h    P MOV SI, 5BEB
421Ah  03 04                FC21h:000Ah    P ADD AX, WORD [SI]
421Ch  89 05                FC21h:000Ch    P MOV WORD [DI], AX
421Eh  13 54 02             FC21h:000Eh    P ADC DX, WORD [SI+02]
4221h  89 55 02             FC22h:0001h    P MOV WORD [DI+02], DX
4224h  b8 00 00             FC22h:0004h    P MOV AX, 0000
4227h  13 44 04             FC22h:0007h    P ADC AX, WORD [SI+04]
422Ah  89 45 04             FC22h:000Ah    P MOV WORD [DI+04], AX
422Dh  8c d8                FC22h:000Dh    P MOV AX, DS
422Fh  8e c0                FC22h:000Fh    P MOV ES, AX
4231h  c3                   FC23h:0001h    P RETN
4232h  fa 60 1e b8 00 3a 8e d8 80 3e e5 5b 02 74 09 b8 ? |.`...:...>.[.t..|
4242h  70 07 23 06 1a 11 75 fa a1 18 11 25 00 f0 a3 1a ? |p.#...u....%....|
4252h  11 c6 06 e5 5b 01 ba 00 01 ec b0 20 e6 00 ba 22 ? |....[...... ..."|
4262h  ff b8 00 80 ef 1f 61 cf fa 60 1e b8 00 3a 8e d8 ? |......a..`...:..|
4272h  83 3e 1a 11 00 75 f9 a1 18 11 25 00 f0 a3 1a 11 ? |.>...u....%.....|
4282h  f7 06 1a 11 00 a0 74 05 c6 06 e5 5b 01 f7       ? |......t....[..|

; --- [UKLAR] 4290h-42AFh  (fysisk FC290h-FC2AFh, 32 B)  nået R=0 P=3  MOV=15% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=15% dist=56% ascii=19% memMOV=100% avgL=3.8 R=0% n=13 [statistik over 4280h-42AFh] ---
4290h  06 1a 11 00 50 75 09 81 0e 1a 11 00 00 e9 d6 00 ? |....Pu..........|
42A0h  8b 1e 1e 11 83 fb 00 74 6a                      ? |.......tj|
42A9h  f7 07 00 40          FC2Ah:0009h    P ? TEST WORD [BX], 4000
42ADh  75 56                FC2Ah:000Dh    P ? JNZ 4305
42AFh  81 3f 00 a0          FC2Ah:000Fh    P ? CMP WORD [BX], A000

; --- [KODE] 42B0h-431Fh  (fysisk FC2B0h-FC31Fh, 112 B)  nået R=0 P=35  MOV=33% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=15% dist=60% ascii=46% memMOV=100% avgL=3.3 R=0% n=15 [statistik over 42A0h-42CFh] ---
42B3h  75 31                FC2Bh:0003h    P JNZ 42E6
42B5h  ff 06 59 5b          FC2Bh:0005h    P INC WORD [5B59]
42B9h  83 3e 5b 5b 00       FC2Bh:0009h    P CMP WORD [5B5B], +00
42BEh  75 0a                FC2Bh:000Eh    P JNZ 42CA
42C0h  89 1e 5b 5b          FC2Ch:0000h    P MOV WORD [5B5B], BX
42C4h  89 1e 5d 5b          FC2Ch:0004h    P MOV WORD [5B5D], BX
42C8h  eb 0b                FC2Ch:0008h    P JMPS 42D5
42CAh  8b 36 5d 5b          FC2Ch:000Ah    P MOV SI, WORD [5B5D]
42CEh  89 5c 04             FC2Ch:000Eh    P MOV WORD [SI+04], BX
42D1h  89 1e 5d 5b          FC2Dh:0001h    P MOV WORD [5B5D], BX
42D5h  f7 47 02 00 80       FC2Dh:0005h    P TEST WORD [BX+02], 8000
42DAh  74 05                FC2Dh:000Ah    P JZ 42E1
42DCh  bb 00 00             FC2Dh:000Ch    P MOV BX, 0000
42DFh  eb 24                FC2Dh:000Fh    P JMPS 4305
42E1h  8b 5f 04             FC2Eh:0001h    P MOV BX, WORD [BX+04]
42E4h  eb c3                FC2Eh:0004h    P JMPS 42A9
42E6h  8b 77 04             FC2Eh:0006h    P MOV SI, WORD [BX+04]
42E9h  8b 47 02             FC2Eh:0009h    P MOV AX, WORD [BX+02]
42ECh  1e                   FC2Eh:000Ch    P PUSH DS
42EDh  53                   FC2Eh:000Dh    P PUSH BX
42EEh  c7 07 ff 00          FC2Eh:000Eh    P MOV WORD [BX], 00FF
42F2h  cd 29                FC2Fh:0002h    P INT 29
42F4h  83 c4 04             FC2Fh:0004h    P ADD SP, +04
42F7h  a9 00 80             FC2Fh:0007h    P TEST AX, 8000
42FAh  74 05                FC2Fh:000Ah    P JZ 4301
42FCh  bb 00 00             FC2Fh:000Ch    P MOV BX, 0000
42FFh  eb 04                FC2Fh:000Fh    P JMPS 4305
4301h  8b de                FC30h:0001h    P MOV BX, SI
4303h  eb a4                FC30h:0003h    P JMPS 42A9
4305h  89 1e 1e 11          FC30h:0005h    P MOV WORD [111E], BX
4309h  c6 06 e6 5b 01       FC30h:0009h    P MOV BYTE [5BE6], 01
430Eh  c6 06 90 5b ff       FC30h:000Eh    P MOV BYTE [5B90], FF
4313h  f7 06 1a 11 00 10    FC31h:0003h    P TEST WORD [111A], 1000
4319h  75 09                FC31h:0009h    P JNZ 4324
431Bh  81 0e 1a 11 00 00    FC31h:000Bh    P OR WORD [111A], 0000

; --- [UKLAR] 4320h-432Fh  (fysisk FC320h-FC32Fh, 16 B)  nået R=0 P=4  MOV=18% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=15% dist=54% ascii=40% memMOV=100% avgL=4.1 R=0% n=11 [statistik over 4310h-433Fh] ---
4321h  e9 52 00             FC32h:0001h    P ? JMPN 4376
4324h  80 3e 64 5b 00       FC32h:0004h    P ? CMP BYTE [5B64], 00
4329h  74 40                FC32h:0009h    P ? JZ 436B
432Bh  80 3e 63 5b 00       FC32h:000Bh    P ? CMP BYTE [5B63], 00

; --- [KODE] 4330h-472Fh  (fysisk FC330h-FC72Fh, 1024 B)  nået R=0 P=326  MOV=50% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=12% dist=54% ascii=48% memMOV=100% avgL=4.1 R=0% n=12 [statistik over 4320h-434Fh] ---
4330h  74 39                FC33h:0000h    P JZ 436B
4332h  81 0e 1a 11 10 00    FC33h:0002h    P OR WORD [111A], 0010
4338h  8b 36 5f 5b          FC33h:0008h    P MOV SI, WORD [5B5F]
433Ch  8b 3e 65 5b          FC33h:000Ch    P MOV DI, WORD [5B65]
4340h  89 7c 06             FC34h:0000h    P MOV WORD [SI+06], DI
4343h  89 36 1e 11          FC34h:0003h    P MOV WORD [111E], SI
4347h  c6 06 64 5b 00       FC34h:0007h    P MOV BYTE [5B64], 00
434Ch  c7 06 5f 5b 00 00    FC34h:000Ch    P MOV WORD [5B5F], 0000
4352h  c7 06 61 5b 00 00    FC35h:0002h    P MOV WORD [5B61], 0000
4358h  c6 06 63 5b 00       FC35h:0008h    P MOV BYTE [5B63], 00
435Dh  c7 06 65 5b 00 00    FC35h:000Dh    P MOV WORD [5B65], 0000
4363h  c7 06 67 5b 00 00    FC36h:0003h    P MOV WORD [5B67], 0000
4369h  eb 0b                FC36h:0009h    P JMPS 4376
436Bh  81 0e 1a 11 00 00    FC36h:000Bh    P OR WORD [111A], 0000
4371h  c6 06 58 5b ff       FC37h:0001h    P MOV BYTE [5B58], FF
4376h  ba 00 01             FC37h:0006h    P MOV DX, 0100
4379h  ec                   FC37h:0009h    P IN AL, DX
437Ah  b0 20                FC37h:000Ah    P MOV AL, 20
437Ch  e6 00                FC37h:000Ch    P OUT 00, AL
437Eh  ba 22 ff             FC37h:000Eh    P MOV DX, FF22
4381h  b8 00 80             FC38h:0001h    P MOV AX, 8000
4384h  ef                   FC38h:0004h    P OUT DX, AX
4385h  1f                   FC38h:0005h    P POP DS
4386h  61                   FC38h:0006h    P POPA
4387h  cf                   FC38h:0007h    P IRET
4388h  cf fa 60 8b ec 1e c5 5e 16 8b 7f 06 83 ff ff 74 ? |..`....^.......t|
4398h  44 80 3e 63 5b 00 75 06 89 3e 65 5b eb 0c 8b 36 ? |D.>c[.u..>e[...6|
43A8h  67 5b 81 64 08 ff 7f 89 7c 02 fe 06 63 5b f7 45 ? |g[.d....|...c[.E|
43B8h  08 00 80 75 13 f7 05 00 80 75 0d fe 06 63 5b c7 ? |...u.....u...c[.|
43C8h  05 00 00 8b 7d 02 eb e6 c7 05 00 00 81 4d 08 00 ? |....}........M..|
43D8h  80 89 3e 67 5b                                  ? |..>g[|
43DDh  fe 06 64 5b          FC3Dh:000Dh    P INC BYTE [5B64]
43E1h  c7 07 00 00          FC3Eh:0001h    P MOV WORD [BX], 0000
43E5h  c7 47 02 00 80       FC3Eh:0005h    P MOV WORD [BX+02], 8000
43EAh  c7 47 06 ff ff       FC3Eh:000Ah    P MOV WORD [BX+06], FFFF
43EFh  80 3e 64 5b 01       FC3Eh:000Fh    P CMP BYTE [5B64], 01
43F4h  75 0a                FC3Fh:0004h    P JNZ 4400
43F6h  89 1e 5f 5b          FC3Fh:0006h    P MOV WORD [5B5F], BX
43FAh  89 1e 61 5b          FC3Fh:000Ah    P MOV WORD [5B61], BX
43FEh  eb 10                FC3Fh:000Eh    P JMPS 4410
4400h  8b 36 61 5b          FC40h:0000h    P MOV SI, WORD [5B61]
4404h  c7 44 02 00 00       FC40h:0004h    P MOV WORD [SI+02], 0000
4409h  89 5c 04             FC40h:0009h    P MOV WORD [SI+04], BX
440Ch  89 1e 61 5b          FC40h:000Ch    P MOV WORD [5B61], BX
4410h  1f                   FC41h:0000h    P POP DS
4411h  61                   FC41h:0001h    P POPA
4412h  cf                   FC41h:0002h    P IRET
4413h  c7 06 6f 5b ff 0f    FC41h:0003h    P MOV WORD [5B6F], 0FFF
4419h  fa                   FC41h:0009h    P CLI
441Ah  80 3e e5 5b 01       FC41h:000Ah    P CMP BYTE [5BE5], 01
441Fh  74 09                FC41h:000Fh    P JZ 442A
4421h  fb                   FC42h:0001h    P STI
4422h  ff 0e 6f 5b          FC42h:0002h    P DEC WORD [5B6F]
4426h  74 0b                FC42h:0006h    P JZ 4433
4428h  eb ef                FC42h:0008h    P JMPS 4419
442Ah  32 c0                FC42h:000Ah    P XOR AL, AL
442Ch  c6 06 e5 5b 00       FC42h:000Ch    P MOV BYTE [5BE5], 00
4431h  fb                   FC43h:0001h    P STI
4432h  c3                   FC43h:0002h    P RETN
4433h  b0 01                FC43h:0003h    P MOV AL, 01
4435h  c3                   FC43h:0005h    P RETN
4436h  c7 06 6f 5b ff 0f    FC43h:0006h    P MOV WORD [5B6F], 0FFF
443Ch  fa                   FC43h:000Ch    P CLI
443Dh  80 3e e6 5b 01       FC43h:000Dh    P CMP BYTE [5BE6], 01
4442h  7d 09                FC44h:0002h    P JGE 444D
4444h  fb                   FC44h:0004h    P STI
4445h  ff 0e 6f 5b          FC44h:0005h    P DEC WORD [5B6F]
4449h  74 06                FC44h:0009h    P JZ 4451
444Bh  eb ef                FC44h:000Bh    P JMPS 443C
444Dh  32 c0                FC44h:000Dh    P XOR AL, AL
444Fh  fb                   FC44h:000Fh    P STI
4450h  c3                   FC45h:0000h    P RETN
4451h  b0 01                FC45h:0001h    P MOV AL, 01
4453h  c3                   FC45h:0003h    P RETN
4454h  32 e4 b0 1d e8 10 19 a2 7e 5b b0 1e 32 e4 e8 06 ? |2.......~[..2...|
4464h  19 a2 7d 5b b9 06 00 32 e4 b0 01 be 74 5b 51 50 ? |..}[...2....t[QP|
4474h  56 e8 f3 18 5e 88 04 58 59 fe c0 46 e2 f0       ? |V...^..XY..F..|
4482h  b4 02                FC48h:0002h    P MOV AH, 02
4484h  b0 0e                FC48h:0004h    P MOV AL, 0E
4486h  e8 e2 18             FC48h:0006h    P CALL 5D6B
4489h  a2 7a 5b             FC48h:0009h    P MOV [5B7A], AL
448Ch  32 e4                FC48h:000Ch    P XOR AH, AH
448Eh  b0 1f                FC48h:000Eh    P MOV AL, 1F
4490h  e8 d8 18             FC49h:0000h    P CALL 5D6B
4493h  a2 88 5b             FC49h:0003h    P MOV [5B88], AL
4496h  1e                   FC49h:0006h    P PUSH DS
4497h  06                   FC49h:0007h    P PUSH ES
4498h  b8 00 3a             FC49h:0008h    P MOV AX, 3A00
449Bh  8e c0                FC49h:000Bh    P MOV ES, AX
449Dh  be 15 10             FC49h:000Dh    P MOV SI, 1015
44A0h  bf 98 5b             FC4Ah:0000h    P MOV DI, 5B98
44A3h  2e a1 00 00          FC4Ah:0003h    P MOV AX, [CS:0000]
44A7h  8e d8                FC4Ah:0007h    P MOV DS, AX
44A9h  b9 24 00             FC4Ah:0009h    P MOV CX, 0024
44ACh  f3 a4                FC4Ah:000Ch    P REP MOVSB
44AEh  07                   FC4Ah:000Eh    P POP ES
44AFh  1f                   FC4Ah:000Fh    P POP DS
44B0h  b4 01                FC4Bh:0000h    P MOV AH, 01
44B2h  b0 0b                FC4Bh:0002h    P MOV AL, 0B
44B4h  e8 b4 18             FC4Bh:0004h    P CALL 5D6B
44B7h  0a c0                FC4Bh:0007h    P OR AL, AL
44B9h  74 1a                FC4Bh:0009h    P JZ 44D5
44BBh  b9 08 00             FC4Bh:000Bh    P MOV CX, 0008
44BEh  b4 01                FC4Bh:000Eh    P MOV AH, 01
44C0h  b0 0b                FC4Ch:0000h    P MOV AL, 0B
44C2h  bf 99 5b             FC4Ch:0002h    P MOV DI, 5B99
44C5h  50                   FC4Ch:0005h    P PUSH AX
44C6h  51                   FC4Ch:0006h    P PUSH CX
44C7h  57                   FC4Ch:0007h    P PUSH DI
44C8h  e8 a0 18             FC4Ch:0008h    P CALL 5D6B
44CBh  5f                   FC4Ch:000Bh    P POP DI
44CCh  59                   FC4Ch:000Ch    P POP CX
44CDh  88 05                FC4Ch:000Dh    P MOV BYTE [DI], AL
44CFh  58                   FC4Ch:000Fh    P POP AX
44D0h  47                   FC4Dh:0000h    P INC DI
44D1h  fe c0                FC4Dh:0001h    P INC AL
44D3h  e2 f0                FC4Dh:0003h    P LOOP 44C5
44D5h  c3                   FC4Dh:0005h    P RETN
44D6h  be 74 15             FC4Dh:0006h    P MOV SI, 1574
44D9h  a0 8d 5b             FC4Dh:0009h    P MOV AL, [5B8D]
44DCh  3c fe                FC4Dh:000Ch    P CMP AL, FE
44DEh  74 04                FC4Dh:000Eh    P JZ 44E4
44E0h  fe 06 8d 5b          FC4Eh:0000h    P INC BYTE [5B8D]
44E4h  be 74 15             FC4Eh:0004h    P MOV SI, 1574
44E7h  c6 04 08             FC4Eh:0007h    P MOV BYTE [SI], 08
44EAh  c6 44 01 08          FC4Eh:000Ah    P MOV BYTE [SI+01], 08
44EEh  c6 44 02 03          FC4Eh:000Eh    P MOV BYTE [SI+02], 03
44F2h  b4 00                FC4Fh:0002h    P MOV AH, 00
44F4h  88 64 03             FC4Fh:0004h    P MOV BYTE [SI+03], AH
44F7h  c6 44 04 00          FC4Fh:0007h    P MOV BYTE [SI+04], 00
44FBh  88 44 05             FC4Fh:000Bh    P MOV BYTE [SI+05], AL
44FEh  c7 44 06 ff ff       FC4Fh:000Eh    P MOV WORD [SI+06], FFFF
4503h  a0 7e 5b             FC50h:0003h    P MOV AL, [5B7E]
4506h  88 44 08             FC50h:0006h    P MOV BYTE [SI+08], AL
4509h  bb 74 15             FC50h:0009h    P MOV BX, 1574
450Ch  bf 38 11             FC50h:000Ch    P MOV DI, 1138
450Fh  e8 ad fc             FC50h:000Fh    P CALL 41BF
4512h  80 3e f1 5b ff       FC51h:0002h    P CMP BYTE [5BF1], FF
4517h  74 05                FC51h:0007h    P JZ 451E
4519h  be d1 5b             FC51h:0009h    P MOV SI, 5BD1
451Ch  eb 03                FC51h:000Ch    P JMPS 4521
451Eh  be 91 5b             FC51h:000Eh    P MOV SI, 5B91
4521h  1e                   FC52h:0001h    P PUSH DS
4522h  07                   FC52h:0002h    P POP ES
4523h  bf 30 11             FC52h:0003h    P MOV DI, 1130
4526h  b9 03 00             FC52h:0006h    P MOV CX, 0003
4529h  f3 a5                FC52h:0009h    P REP MOVSW
452Bh  c7 06 38 11 2e 80    FC52h:000Bh    P MOV WORD [1138], 802E
4531h  b9 2e 00             FC53h:0001h    P MOV CX, 002E
4534h  e8 c4 f6             FC53h:0004h    P CALL 3BFB
4537h  c3                   FC53h:0007h    P RETN
4538h  be 40 11             FC53h:0008h    P MOV SI, 1140
453Bh  c6 04 08             FC53h:000Bh    P MOV BYTE [SI], 08
453Eh  c6 44 01 08          FC53h:000Eh    P MOV BYTE [SI+01], 08
4542h  c6 44 02 03          FC54h:0002h    P MOV BYTE [SI+02], 03
4546h  b0 02                FC54h:0006h    P MOV AL, 02
4548h  88 44 03             FC54h:0008h    P MOV BYTE [SI+03], AL
454Bh  a0 8a 5b             FC54h:000Bh    P MOV AL, [5B8A]
454Eh  88 44 04             FC54h:000Eh    P MOV BYTE [SI+04], AL
4551h  26 8a 45 04          FC55h:0001h    P MOV AL, BYTE [ES:DI+04]
4555h  88 44 05             FC55h:0005h    P MOV BYTE [SI+05], AL
4558h  bb 40 11             FC55h:0008h    P MOV BX, 1140
455Bh  bf 38 11             FC55h:000Bh    P MOV DI, 1138
455Eh  e8 5e fc             FC55h:000Eh    P CALL 41BF
4561h  be 91 5b             FC56h:0001h    P MOV SI, 5B91
4564h  e8 72 f6             FC56h:0004h    P CALL 3BD9
4567h  b9 06 00             FC56h:0007h    P MOV CX, 0006
456Ah  e8 8e f6             FC56h:000Ah    P CALL 3BFB
456Dh  c3                   FC56h:000Dh    P RETN
456Eh  be 40 11             FC56h:000Eh    P MOV SI, 1140
4571h  c6 04 08             FC57h:0001h    P MOV BYTE [SI], 08
4574h  c6 44 01 08          FC57h:0004h    P MOV BYTE [SI+01], 08
4578h  c6 44 02 03          FC57h:0008h    P MOV BYTE [SI+02], 03
457Ch  b0 04                FC57h:000Ch    P MOV AL, 04
457Eh  88 44 03             FC57h:000Eh    P MOV BYTE [SI+03], AL
4581h  26 8a 45 04          FC58h:0001h    P MOV AL, BYTE [ES:DI+04]
4585h  88 44 04             FC58h:0005h    P MOV BYTE [SI+04], AL
4588h  a0 89 5b             FC58h:0008h    P MOV AL, [5B89]
458Bh  88 44 05             FC58h:000Bh    P MOV BYTE [SI+05], AL
458Eh  bb 40 11             FC58h:000Eh    P MOV BX, 1140
4591h  bf 38 11             FC59h:0001h    P MOV DI, 1138
4594h  e8 28 fc             FC59h:0004h    P CALL 41BF
4597h  06                   FC59h:0007h    P PUSH ES
4598h  be 91 5b             FC59h:0008h    P MOV SI, 5B91
459Bh  e8 3b f6             FC59h:000Bh    P CALL 3BD9
459Eh  07                   FC59h:000Eh    P POP ES
459Fh  b9 06 00             FC59h:000Fh    P MOV CX, 0006
45A2h  e8 56 f6             FC5Ah:0002h    P CALL 3BFB
45A5h  c3                   FC5Ah:0005h    P RETN
45A6h  51                   FC5Ah:0006h    P PUSH CX
45A7h  bb 40 11             FC5Ah:0007h    P MOV BX, 1140
45AAh  c6 07 08             FC5Ah:000Ah    P MOV BYTE [BX], 08
45ADh  c6 47 01 08          FC5Ah:000Dh    P MOV BYTE [BX+01], 08
45B1h  c6 47 02 03          FC5Bh:0001h    P MOV BYTE [BX+02], 03
45B5h  c6 47 03 03          FC5Bh:0005h    P MOV BYTE [BX+03], 03
45B9h  a0 8b 5b             FC5Bh:0009h    P MOV AL, [5B8B]
45BCh  88 47 04             FC5Bh:000Ch    P MOV BYTE [BX+04], AL
45BFh  a0 89 5b             FC5Bh:000Fh    P MOV AL, [5B89]
45C2h  88 47 05             FC5Ch:0002h    P MOV BYTE [BX+05], AL
45C5h  bb 40 11             FC5Ch:0005h    P MOV BX, 1140
45C8h  bf 38 11             FC5Ch:0008h    P MOV DI, 1138
45CBh  e8 f1 fb             FC5Ch:000Bh    P CALL 41BF
45CEh  06                   FC5Ch:000Eh    P PUSH ES
45CFh  be 91 5b             FC5Ch:000Fh    P MOV SI, 5B91
45D2h  e8 04 f6             FC5Dh:0002h    P CALL 3BD9
45D5h  07                   FC5Dh:0005h    P POP ES
45D6h  59                   FC5Dh:0006h    P POP CX
45D7h  e8 21 f6             FC5Dh:0007h    P CALL 3BFB
45DAh  c3                   FC5Dh:000Ah    P RETN
45DBh  80 3e 58 5b 00       FC5Dh:000Bh    P CMP BYTE [5B58], 00
45E0h  74 4d                FC5Eh:0000h    P JZ 462F
45E2h  80 3e 64 5b 00       FC5Eh:0002h    P CMP BYTE [5B64], 00
45E7h  74 46                FC5Eh:0007h    P JZ 462F
45E9h  80 3e 63 5b 00       FC5Eh:0009h    P CMP BYTE [5B63], 00
45EEh  74 3f                FC5Eh:000Eh    P JZ 462F
45F0h  9c                   FC5Fh:0000h    P PUSHF
45F1h  fa                   FC5Fh:0001h    P CLI
45F2h  8b 36 5f 5b          FC5Fh:0002h    P MOV SI, WORD [5B5F]
45F6h  8b 3e 65 5b          FC5Fh:0006h    P MOV DI, WORD [5B65]
45FAh  89 7c 06             FC5Fh:000Ah    P MOV WORD [SI+06], DI
45FDh  89 36 1e 11          FC5Fh:000Dh    P MOV WORD [111E], SI
4601h  c6 06 64 5b 00       FC60h:0001h    P MOV BYTE [5B64], 00
4606h  c7 06 5f 5b 00 00    FC60h:0006h    P MOV WORD [5B5F], 0000
460Ch  c7 06 61 5b 00 00    FC60h:000Ch    P MOV WORD [5B61], 0000
4612h  c6 06 63 5b 00       FC61h:0002h    P MOV BYTE [5B63], 00
4617h  c7 06 65 5b 00 00    FC61h:0007h    P MOV WORD [5B65], 0000
461Dh  c7 06 67 5b 00 00    FC61h:000Dh    P MOV WORD [5B67], 0000
4623h  c6 06 58 5b 00       FC62h:0003h    P MOV BYTE [5B58], 00
4628h  9d                   FC62h:0008h    P POPF
4629h  b8 10 00             FC62h:0009h    P MOV AX, 0010
462Ch  e8 ba f5             FC62h:000Ch    P CALL 3BE9
462Fh  c6 06 e9 5b 00       FC62h:000Fh    P MOV BYTE [5BE9], 00
4634h  c6 06 be 5b 0f       FC63h:0004h    P MOV BYTE [5BBE], 0F
4639h  c6 06 e9 5b 00       FC63h:0009h    P MOV BYTE [5BE9], 00
463Eh  80 3e be 5b 00       FC63h:000Eh    P CMP BYTE [5BBE], 00
4643h  75 03                FC64h:0003h    P JNZ 4648
4645h  e9 84 00             FC64h:0005h    P JMPN 46CC
4648h  fe 0e be 5b          FC64h:0008h    P DEC BYTE [5BBE]
464Ch  51                   FC64h:000Ch    P PUSH CX
464Dh  e8 56 ff             FC64h:000Dh    P CALL 45A6
4650h  b0 04                FC65h:0000h    P MOV AL, 04
4652h  a2 7c 5b             FC65h:0002h    P MOV [5B7C], AL
4655h  06                   FC65h:0005h    P PUSH ES
4656h  2e a1 02 00          FC65h:0006h    P MOV AX, [CS:0002]
465Ah  8e c0                FC65h:000Ah    P MOV ES, AX
465Ch  26 a1 35 01          FC65h:000Ch    P MOV AX, [ES:0135]
4660h  07                   FC66h:0000h    P POP ES
4661h  c7 06 71 5b 7d 00    FC66h:0001h    P MOV WORD [5B71], 007D
4667h  01 06 71 5b          FC66h:0007h    P ADD WORD [5B71], AX
466Bh  e8 ca f5             FC66h:000Bh    P CALL 3C38
466Eh  59                   FC66h:000Eh    P POP CX
466Fh  80 3e e9 5b ff       FC66h:000Fh    P CMP BYTE [5BE9], FF
4674h  74 04                FC67h:0004h    P JZ 467A
4676h  0a c0                FC67h:0006h    P OR AL, AL
4678h  75 c4                FC67h:0008h    P JNZ 463E
467Ah  fe 06 8b 5b          FC67h:000Ah    P INC BYTE [5B8B]
467Eh  80 26 8b 5b 01       FC67h:000Eh    P AND BYTE [5B8B], 01
4683h  80 3e e9 5b ff       FC68h:0003h    P CMP BYTE [5BE9], FF
4688h  74 22                FC68h:0008h    P JZ 46AC
468Ah  b0 03                FC68h:000Ah    P MOV AL, 03
468Ch  a2 7c 5b             FC68h:000Ch    P MOV [5B7C], AL
468Fh  06                   FC68h:000Fh    P PUSH ES
4690h  2e a1 02 00          FC69h:0000h    P MOV AX, [CS:0002]
4694h  8e c0                FC69h:0004h    P MOV ES, AX
4696h  26 a1 35 01          FC69h:0006h    P MOV AX, [ES:0135]
469Ah  07                   FC69h:000Ah    P POP ES
469Bh  c7 06 71 5b a6 0e    FC69h:000Bh    P MOV WORD [5B71], 0EA6
46A1h  01 06 71 5b          FC6Ah:0001h    P ADD WORD [5B71], AX
46A5h  e8 90 f5             FC6Ah:0005h    P CALL 3C38
46A8h  0a c0                FC6Ah:0008h    P OR AL, AL
46AAh  75 0e                FC6Ah:000Ah    P JNZ 46BA
46ACh  e8 2f 00             FC6Ah:000Ch    P CALL 46DE
46AFh  8e 06 69 5b          FC6Ah:000Fh    P MOV ES, WORD [5B69]
46B3h  8b 3e 6b 5b          FC6Bh:0003h    P MOV DI, WORD [5B6B]
46B7h  32 c0                FC6Bh:0007h    P XOR AL, AL
46B9h  c3                   FC6Bh:0009h    P RETN
46BAh  b8 00 30             FC6Bh:000Ah    P MOV AX, 3000
46BDh  e8 7e d2             FC6Bh:000Dh    P CALL 193E
46C0h  b8 b1 11             FC6Ch:0000h    P MOV AX, 11B1
46C3h  b9 ff ff             FC6Ch:0003h    P MOV CX, FFFF
46C6h  e8 90 d3             FC6Ch:0006h    P CALL 1A59
46C9h  b0 01                FC6Ch:0009h    P MOV AL, 01
46CBh  c3                   FC6Ch:000Bh    P RETN
46CCh  b8 00 30             FC6Ch:000Ch    P MOV AX, 3000
46CFh  e8 6c d2             FC6Ch:000Fh    P CALL 193E
46D2h  b8 24 11             FC6Dh:0002h    P MOV AX, 1124
46D5h  b9 ff ff             FC6Dh:0005h    P MOV CX, FFFF
46D8h  e8 7e d3             FC6Dh:0008h    P CALL 1A59
46DBh  b0 01                FC6Dh:000Bh    P MOV AL, 01
46DDh  c3                   FC6Dh:000Dh    P RETN
46DEh  06                   FC6Dh:000Eh    P PUSH ES
46DFh  2e a1 02 00          FC6Dh:000Fh    P MOV AX, [CS:0002]
46E3h  8e c0                FC6Eh:0003h    P MOV ES, AX
46E5h  26 81 3e 35 01 e8 03 FC6Eh:0005h    P CMP WORD [ES:0135], 03E8
46ECh  07                   FC6Eh:000Ch    P POP ES
46EDh  7d 01                FC6Eh:000Dh    P JGE 46F0
46EFh  c3                   FC6Eh:000Fh    P RETN
46F0h  60                   FC6Fh:0000h    P PUSHA
46F1h  e8 e2 fd             FC6Fh:0001h    P CALL 44D6
46F4h  b9 05 00             FC6Fh:0004h    P MOV CX, 0005
46F7h  51                   FC6Fh:0007h    P PUSH CX
46F8h  e8 21 01             FC6Fh:0008h    P CALL 481C
46FBh  e8 a8 fe             FC6Fh:000Bh    P CALL 45A6
46FEh  c6 06 7c 5b 04       FC6Fh:000Eh    P MOV BYTE [5B7C], 04
4703h  06                   FC70h:0003h    P PUSH ES
4704h  2e a1 02 00          FC70h:0004h    P MOV AX, [CS:0002]
4708h  8e c0                FC70h:0008h    P MOV ES, AX
470Ah  26 a1 35 01          FC70h:000Ah    P MOV AX, [ES:0135]
470Eh  07                   FC70h:000Eh    P POP ES
470Fh  c7 06 71 5b 7d 00    FC70h:000Fh    P MOV WORD [5B71], 007D
4715h  01 06 71 5b          FC71h:0005h    P ADD WORD [5B71], AX
4719h  e8 1c f5             FC71h:0009h    P CALL 3C38
471Ch  0a c0                FC71h:000Ch    P OR AL, AL
471Eh  59                   FC71h:000Eh    P POP CX
471Fh  75 0c                FC71h:000Fh    P JNZ 472D
4721h  fe 06 8b 5b          FC72h:0001h    P INC BYTE [5B8B]
4725h  80 26 8b 5b 01       FC72h:0005h    P AND BYTE [5B8B], 01
472Ah  e9 02 00             FC72h:000Ah    P JMPN 472F
472Dh  e2 c8                FC72h:000Dh    P LOOP 46F7
472Fh  06                   FC72h:000Fh    P PUSH ES

; --- [UKLAR] 4730h-473Fh  (fysisk FC730h-FC73Fh, 16 B)  nået R=0 P=6  MOV=41% CTRL=6% DB=0% 1B=35% sjelden=0% FF=0% top=12% dist=54% ascii=25% memMOV=71% avgL=2.8 R=0% n=17 [statistik over 4720h-474Fh] ---
4730h  2e a1 02 00          FC73h:0000h    P ? MOV AX, [CS:0002]
4734h  8e c0                FC73h:0004h    P ? MOV ES, AX
4736h  26 c7 06 35 01 00 00 FC73h:0006h    P ? MOV WORD [ES:0135], 0000
473Dh  07                   FC73h:000Dh    P ? POP ES
473Eh  61                   FC73h:000Eh    P ? POPA
473Fh  c3                   FC73h:000Fh    P ? RETN

; --- [KODE] 4740h-4E7Fh  (fysisk FC740h-FCE7Fh, 1856 B)  nået R=0 P=648  MOV=47% CTRL=5% DB=0% 1B=32% sjelden=0% FF=0% top=15% dist=60% ascii=31% memMOV=56% avgL=2.5 R=0% n=19 [statistik over 4730h-475Fh] ---
4740h  60                   FC74h:0000h    P PUSHA
4741h  06                   FC74h:0001h    P PUSH ES
4742h  c6 06 d0 5b 00       FC74h:0002h    P MOV BYTE [5BD0], 00
4747h  2e a1 02 00          FC74h:0007h    P MOV AX, [CS:0002]
474Bh  8e c0                FC74h:000Bh    P MOV ES, AX
474Dh  26 a1 3c 01          FC74h:000Dh    P MOV AX, [ES:013C]
4751h  3d 00 30             FC75h:0001h    P CMP AX, 3000
4754h  74 2c                FC75h:0004h    P JZ 4782
4756h  b1 06                FC75h:0006h    P MOV CL, 06
4758h  d3 e8                FC75h:0008h    P SHR AX, CL
475Ah  50                   FC75h:000Ah    P PUSH AX
475Bh  b8 00 3a             FC75h:000Bh    P MOV AX, 3A00
475Eh  d3 e8                FC75h:000Eh    P SHR AX, CL
4760h  8b d8                FC76h:0000h    P MOV BX, AX
4762h  b8 00 70             FC76h:0002h    P MOV AX, 7000
4765h  b1 0a                FC76h:0005h    P MOV CL, 0A
4767h  d3 e8                FC76h:0007h    P SHR AX, CL
4769h  03 d8                FC76h:0009h    P ADD BX, AX
476Bh  58                   FC76h:000Bh    P POP AX
476Ch  2b c3                FC76h:000Ch    P SUB AX, BX
476Eh  a3 ce 5b             FC76h:000Eh    P MOV [5BCE], AX
4771h  b8 00 3a             FC77h:0001h    P MOV AX, 3A00
4774h  2b 06 c6 5b          FC77h:0004h    P SUB AX, WORD [5BC6]
4778h  b1 06                FC77h:0008h    P MOV CL, 06
477Ah  d3 e8                FC77h:000Ah    P SHR AX, CL
477Ch  a3 cc 5b             FC77h:000Ch    P MOV [5BCC], AX
477Fh  07                   FC77h:000Fh    P POP ES
4780h  61                   FC78h:0000h    P POPA
4781h  c3                   FC78h:0001h    P RETN
4782h  2b 06 c6 5b          FC78h:0002h    P SUB AX, WORD [5BC6]
4786h  b1 06                FC78h:0006h    P MOV CL, 06
4788h  d3 e8                FC78h:0008h    P SHR AX, CL
478Ah  a3 cc 5b             FC78h:000Ah    P MOV [5BCC], AX
478Dh  c7 06 ce 5b 00 00    FC78h:000Dh    P MOV WORD [5BCE], 0000
4793h  07                   FC79h:0003h    P POP ES
4794h  61                   FC79h:0004h    P POPA
4795h  c3                   FC79h:0005h    P RETN
4796h  60                   FC79h:0006h    P PUSHA
4797h  a1 cc 5b             FC79h:0007h    P MOV AX, [5BCC]
479Ah  39 06 ca 5b          FC79h:000Ah    P CMP WORD [5BCA], AX
479Eh  7c 2a                FC79h:000Eh    P JL 47CA
47A0h  7f 1b                FC7Ah:0000h    P JG 47BD
47A2h  83 3e ce 5b 00       FC7Ah:0002h    P CMP WORD [5BCE], +00
47A7h  74 28                FC7Ah:0007h    P JZ 47D1
47A9h  c6 06 d0 5b ff       FC7Ah:0009h    P MOV BYTE [5BD0], FF
47AEh  b8 00 3a             FC7Ah:000Eh    P MOV AX, 3A00
47B1h  a3 c6 5b             FC7Bh:0001h    P MOV [5BC6], AX
47B4h  b8 00 70             FC7Bh:0004h    P MOV AX, 7000
47B7h  a3 c8 5b             FC7Bh:0007h    P MOV [5BC8], AX
47BAh  e9 0d 00             FC7Bh:000Ah    P JMPN 47CA
47BDh  a1 cc 5b             FC7Bh:000Dh    P MOV AX, [5BCC]
47C0h  03 06 ce 5b          FC7Ch:0000h    P ADD AX, WORD [5BCE]
47C4h  39 06 ca 5b          FC7Ch:0004h    P CMP WORD [5BCA], AX
47C8h  7d 07                FC7Ch:0008h    P JGE 47D1
47CAh  ff 06 ca 5b          FC7Ch:000Ah    P INC WORD [5BCA]
47CEh  61                   FC7Ch:000Eh    P POPA
47CFh  f8                   FC7Ch:000Fh    P CLC
47D0h  c3                   FC7Dh:0000h    P RETN
47D1h  61                   FC7Dh:0001h    P POPA
47D2h  f9                   FC7Dh:0002h    P STC
47D3h  c3                   FC7Dh:0003h    P RETN
47D4h  56                   FC7Dh:0004h    P PUSH SI
47D5h  53                   FC7Dh:0005h    P PUSH BX
47D6h  8b f7                FC7Dh:0006h    P MOV SI, DI
47D8h  83 c6 33             FC7Dh:0008h    P ADD SI, +33
47DBh  26 80 3c 01          FC7Dh:000Bh    P CMP BYTE [ES:SI], 01
47DFh  75 37                FC7Dh:000Fh    P JNZ 4818
47E1h  26 8b 5c 01          FC7Eh:0001h    P MOV BX, WORD [ES:SI+01]
47E5h  26 8b 44 03          FC7Eh:0005h    P MOV AX, WORD [ES:SI+03]
47E9h  03 d8                FC7Eh:0009h    P ADD BX, AX
47EBh  a3 c2 5b             FC7Eh:000Bh    P MOV [5BC2], AX
47EEh  c7 06 c0 5b 00 00    FC7Eh:000Eh    P MOV WORD [5BC0], 0000
47F4h  2d 08 00             FC7Fh:0004h    P SUB AX, 0008
47F7h  a3 c6 5b             FC7Fh:0007h    P MOV [5BC6], AX
47FAh  c7 06 c8 5b 00 00    FC7Fh:000Ah    P MOV WORD [5BC8], 0000
4800h  26 8b 44 0c          FC80h:0000h    P MOV AX, WORD [ES:SI+0C]
4804h  3b c3                FC80h:0004h    P CMP AX, BX
4806h  75 10                FC80h:0006h    P JNZ 4818
4808h  a3 c4 5b             FC80h:0008h    P MOV [5BC4], AX
480Bh  e8 32 ff             FC80h:000Bh    P CALL 4740
480Eh  c7 06 ca 5b 00 00    FC80h:000Eh    P MOV WORD [5BCA], 0000
4814h  f8                   FC81h:0004h    P CLC
4815h  5b                   FC81h:0005h    P POP BX
4816h  5e                   FC81h:0006h    P POP SI
4817h  c3                   FC81h:0007h    P RETN
4818h  f9                   FC81h:0008h    P STC
4819h  5b                   FC81h:0009h    P POP BX
481Ah  5e                   FC81h:000Ah    P POP SI
481Bh  c3                   FC81h:000Bh    P RETN
481Ch  bb 40 11             FC81h:000Ch    P MOV BX, 1140
481Fh  c6 47 06 06          FC81h:000Fh    P MOV BYTE [BX+06], 06
4823h  a0 7d 5b             FC82h:0003h    P MOV AL, [5B7D]
4826h  32 e4                FC82h:0006h    P XOR AH, AH
4828h  89 47 07             FC82h:0008h    P MOV WORD [BX+07], AX
482Bh  a0 7e 5b             FC82h:000Bh    P MOV AL, [5B7E]
482Eh  b4 ff                FC82h:000Eh    P MOV AH, FF
4830h  89 47 09             FC83h:0000h    P MOV WORD [BX+09], AX
4833h  c6 47 0b 4d          FC83h:0003h    P MOV BYTE [BX+0B], 4D
4837h  c7 47 0c 00 00       FC83h:0007h    P MOV WORD [BX+0C], 0000
483Ch  c6 47 0e 00          FC83h:000Ch    P MOV BYTE [BX+0E], 00
4840h  b9 10 00             FC84h:0000h    P MOV CX, 0010
4843h  c3                   FC84h:0003h    P RETN
4844h  c6 06 e8 5b 40       FC84h:0004h    P MOV BYTE [5BE8], 40
4849h  bb 40 11             FC84h:0009h    P MOV BX, 1140
484Ch  c6 47 06 06          FC84h:000Ch    P MOV BYTE [BX+06], 06
4850h  a0 7d 5b             FC85h:0000h    P MOV AL, [5B7D]
4853h  32 e4                FC85h:0003h    P XOR AH, AH
4855h  89 47 07             FC85h:0005h    P MOV WORD [BX+07], AX
4858h  a0 7e 5b             FC85h:0008h    P MOV AL, [5B7E]
485Bh  8a 26 ea 5b          FC85h:000Bh    P MOV AH, BYTE [5BEA]
485Fh  89 47 09             FC85h:000Fh    P MOV WORD [BX+09], AX
4862h  c6 47 0b 40          FC86h:0002h    P MOV BYTE [BX+0B], 40
4866h  c7 47 0c 14 00       FC86h:0006h    P MOV WORD [BX+0C], 0014
486Bh  bf 4e 11             FC86h:000Bh    P MOV DI, 114E
486Eh  be 80 5b             FC86h:000Eh    P MOV SI, 5B80
4871h  1e                   FC87h:0001h    P PUSH DS
4872h  07                   FC87h:0002h    P POP ES
4873h  b9 08 00             FC87h:0003h    P MOV CX, 0008
4876h  f3 a4                FC87h:0006h    P REP MOVSB
4878h  a0 7e 5b             FC87h:0008h    P MOV AL, [5B7E]
487Bh  88 05                FC87h:000Bh    P MOV BYTE [DI], AL
487Dh  47                   FC87h:000Dh    P INC DI
487Eh  c7 05 00 00          FC87h:000Eh    P MOV WORD [DI], 0000
4882h  47                   FC88h:0002h    P INC DI
4883h  be dd 5b             FC88h:0003h    P MOV SI, 5BDD
4886h  b9 08 00             FC88h:0006h    P MOV CX, 0008
4889h  f3 a4                FC88h:0009h    P REP MOVSB
488Bh  32 c0                FC88h:000Bh    P XOR AL, AL
488Dh  88 05                FC88h:000Dh    P MOV BYTE [DI], AL
488Fh  47                   FC88h:000Fh    P INC DI
4890h  b0 02                FC89h:0000h    P MOV AL, 02
4892h  88 05                FC89h:0002h    P MOV BYTE [DI], AL
4894h  b0 ff                FC89h:0004h    P MOV AL, FF
4896h  47                   FC89h:0006h    P INC DI
4897h  88 05                FC89h:0007h    P MOV BYTE [DI], AL
4899h  b9 23 00             FC89h:0009h    P MOV CX, 0023
489Ch  c3                   FC89h:000Ch    P RETN
489Dh  c6 06 e8 5b 41       FC89h:000Dh    P MOV BYTE [5BE8], 41
48A2h  bb 40 11             FC8Ah:0002h    P MOV BX, 1140
48A5h  c6 47 06 06          FC8Ah:0005h    P MOV BYTE [BX+06], 06
48A9h  a0 7d 5b             FC8Ah:0009h    P MOV AL, [5B7D]
48ACh  32 e4                FC8Ah:000Ch    P XOR AH, AH
48AEh  89 47 07             FC8Ah:000Eh    P MOV WORD [BX+07], AX
48B1h  a0 7e 5b             FC8Bh:0001h    P MOV AL, [5B7E]
48B4h  8a 26 ea 5b          FC8Bh:0004h    P MOV AH, BYTE [5BEA]
48B8h  89 47 09             FC8Bh:0008h    P MOV WORD [BX+09], AX
48BBh  c6 47 0b 41          FC8Bh:000Bh    P MOV BYTE [BX+0B], 41
48BFh  c7 47 0c 09 00       FC8Bh:000Fh    P MOV WORD [BX+0C], 0009
48C4h  bf 4e 11             FC8Ch:0004h    P MOV DI, 114E
48C7h  be 80 5b             FC8Ch:0007h    P MOV SI, 5B80
48CAh  1e                   FC8Ch:000Ah    P PUSH DS
48CBh  07                   FC8Ch:000Bh    P POP ES
48CCh  b9 08 00             FC8Ch:000Ch    P MOV CX, 0008
48CFh  f3 a4                FC8Ch:000Fh    P REP MOVSB
48D1h  a0 7e 5b             FC8Dh:0001h    P MOV AL, [5B7E]
48D4h  88 05                FC8Dh:0004h    P MOV BYTE [DI], AL
48D6h  47                   FC8Dh:0006h    P INC DI
48D7h  c7 05 00 00          FC8Dh:0007h    P MOV WORD [DI], 0000
48DBh  b9 18 00             FC8Dh:000Bh    P MOV CX, 0018
48DEh  c3                   FC8Dh:000Eh    P RETN
48DFh  c6 06 e8 5b 2c       FC8Dh:000Fh    P MOV BYTE [5BE8], 2C
48E4h  bf 40 11             FC8Eh:0004h    P MOV DI, 1140
48E7h  c6 45 06 06          FC8Eh:0007h    P MOV BYTE [DI+06], 06
48EBh  a0 7d 5b             FC8Eh:000Bh    P MOV AL, [5B7D]
48EEh  32 e4                FC8Eh:000Eh    P XOR AH, AH
48F0h  89 45 07             FC8Fh:0000h    P MOV WORD [DI+07], AX
48F3h  a0 7e 5b             FC8Fh:0003h    P MOV AL, [5B7E]
48F6h  8a 26 ea 5b          FC8Fh:0006h    P MOV AH, BYTE [5BEA]
48FAh  89 45 09             FC8Fh:000Ah    P MOV WORD [DI+09], AX
48FDh  c6 45 0b 2c          FC8Fh:000Dh    P MOV BYTE [DI+0B], 2C
4901h  c7 45 0c 01 00       FC90h:0001h    P MOV WORD [DI+0C], 0001
4906h  c6 45 0e 08          FC90h:0006h    P MOV BYTE [DI+0E], 08
490Ah  47                   FC90h:000Ah    P INC DI
490Bh  c6 45 0e 08          FC90h:000Bh    P MOV BYTE [DI+0E], 08
490Fh  b9 10 00             FC90h:000Fh    P MOV CX, 0010
4912h  c3                   FC91h:0002h    P RETN
4913h  c6 06 e8 5b 4b       FC91h:0003h    P MOV BYTE [5BE8], 4B
4918h  bf 40 11             FC91h:0008h    P MOV DI, 1140
491Bh  c6 45 06 06          FC91h:000Bh    P MOV BYTE [DI+06], 06
491Fh  a0 7d 5b             FC91h:000Fh    P MOV AL, [5B7D]
4922h  32 e4                FC92h:0002h    P XOR AH, AH
4924h  89 45 07             FC92h:0004h    P MOV WORD [DI+07], AX
4927h  a0 7e 5b             FC92h:0007h    P MOV AL, [5B7E]
492Ah  8a 26 ea 5b          FC92h:000Ah    P MOV AH, BYTE [5BEA]
492Eh  89 45 09             FC92h:000Eh    P MOV WORD [DI+09], AX
4931h  c6 45 0b 4b          FC93h:0001h    P MOV BYTE [DI+0B], 4B
4935h  c7 45 0c 01 00       FC93h:0005h    P MOV WORD [DI+0C], 0001
493Ah  c7 45 0e 2e 04       FC93h:000Ah    P MOV WORD [DI+0E], 042E
493Fh  b9 10 00             FC93h:000Fh    P MOV CX, 0010
4942h  c3                   FC94h:0002h    P RETN
4943h  c6 06 e8 5b 0f       FC94h:0003h    P MOV BYTE [5BE8], 0F
4948h  bf 40 11             FC94h:0008h    P MOV DI, 1140
494Bh  c6 45 06 06          FC94h:000Bh    P MOV BYTE [DI+06], 06
494Fh  a0 7d 5b             FC94h:000Fh    P MOV AL, [5B7D]
4952h  32 e4                FC95h:0002h    P XOR AH, AH
4954h  89 45 07             FC95h:0004h    P MOV WORD [DI+07], AX
4957h  a0 7e 5b             FC95h:0007h    P MOV AL, [5B7E]
495Ah  8a 26 ea 5b          FC95h:000Ah    P MOV AH, BYTE [5BEA]
495Eh  89 45 09             FC95h:000Eh    P MOV WORD [DI+09], AX
4961h  c6 45 0b 0f          FC96h:0001h    P MOV BYTE [DI+0B], 0F
4965h  c7 45 0c 2c 00       FC96h:0005h    P MOV WORD [DI+0C], 002C
496Ah  c6 45 0e 00          FC96h:000Ah    P MOV BYTE [DI+0E], 00
496Eh  83 c7 0f             FC96h:000Eh    P ADD DI, +0F
4971h  be 98 5b             FC97h:0001h    P MOV SI, 5B98
4974h  80 4c 06 80          FC97h:0004h    P OR BYTE [SI+06], 80
4978h  a0 7f 5b             FC97h:0008h    P MOV AL, [5B7F]
497Bh  80 3e bf 5b 00       FC97h:000Bh    P CMP BYTE [5BBF], 00
4980h  74 03                FC98h:0000h    P JZ 4985
4982h  a0 bf 5b             FC98h:0002h    P MOV AL, [5BBF]
4985h  fe c0                FC98h:0005h    P INC AL
4987h  88 04                FC98h:0007h    P MOV BYTE [SI], AL
4989h  1e                   FC98h:0009h    P PUSH DS
498Ah  07                   FC98h:000Ah    P POP ES
498Bh  b9 24 00             FC98h:000Bh    P MOV CX, 0024
498Eh  f3 a4                FC98h:000Eh    P REP MOVSB
4990h  be dd 5b             FC99h:0000h    P MOV SI, 5BDD
4993h  b9 08 00             FC99h:0003h    P MOV CX, 0008
4996h  f3 a4                FC99h:0006h    P REP MOVSB
4998h  b9 3b 00             FC99h:0008h    P MOV CX, 003B
499Bh  c3                   FC99h:000Bh    P RETN
499Ch  c6 06 e8 5b 14       FC99h:000Ch    P MOV BYTE [5BE8], 14
49A1h  bf 40 11             FC9Ah:0001h    P MOV DI, 1140
49A4h  c6 45 06 06          FC9Ah:0004h    P MOV BYTE [DI+06], 06
49A8h  a0 7d 5b             FC9Ah:0008h    P MOV AL, [5B7D]
49ABh  32 e4                FC9Ah:000Bh    P XOR AH, AH
49ADh  89 45 07             FC9Ah:000Dh    P MOV WORD [DI+07], AX
49B0h  a0 7e 5b             FC9Bh:0000h    P MOV AL, [5B7E]
49B3h  8a 26 ea 5b          FC9Bh:0003h    P MOV AH, BYTE [5BEA]
49B7h  89 45 09             FC9Bh:0007h    P MOV WORD [DI+09], AX
49BAh  c6 45 0b 14          FC9Bh:000Ah    P MOV BYTE [DI+0B], 14
49BEh  c7 45 0c 24 00       FC9Bh:000Eh    P MOV WORD [DI+0C], 0024
49C3h  c6 45 0e 00          FC9Ch:0003h    P MOV BYTE [DI+0E], 00
49C7h  83 c7 0f             FC9Ch:0007h    P ADD DI, +0F
49CAh  1e                   FC9Ch:000Ah    P PUSH DS
49CBh  07                   FC9Ch:000Bh    P POP ES
49CCh  be 98 5b             FC9Ch:000Ch    P MOV SI, 5B98
49CFh  b9 24 00             FC9Ch:000Fh    P MOV CX, 0024
49D2h  f3 a4                FC9Dh:0002h    P REP MOVSB
49D4h  b9 33 00             FC9Dh:0004h    P MOV CX, 0033
49D7h  c3                   FC9Dh:0007h    P RETN
49D8h  c6 06 e8 5b 10       FC9Dh:0008h    P MOV BYTE [5BE8], 10
49DDh  bf 40 11             FC9Dh:000Dh    P MOV DI, 1140
49E0h  c6 45 06 06          FC9Eh:0000h    P MOV BYTE [DI+06], 06
49E4h  a0 7d 5b             FC9Eh:0004h    P MOV AL, [5B7D]
49E7h  32 e4                FC9Eh:0007h    P XOR AH, AH
49E9h  89 45 07             FC9Eh:0009h    P MOV WORD [DI+07], AX
49ECh  a0 7e 5b             FC9Eh:000Ch    P MOV AL, [5B7E]
49EFh  8a 26 ea 5b          FC9Eh:000Fh    P MOV AH, BYTE [5BEA]
49F3h  89 45 09             FC9Fh:0003h    P MOV WORD [DI+09], AX
49F6h  c6 45 0b 10          FC9Fh:0006h    P MOV BYTE [DI+0B], 10
49FAh  c7 45 0c 2c 00       FC9Fh:000Ah    P MOV WORD [DI+0C], 002C
49FFh  83 c7 0f             FC9Fh:000Fh    P ADD DI, +0F
4A02h  be 98 5b             FCA0h:0002h    P MOV SI, 5B98
4A05h  1e                   FCA0h:0005h    P PUSH DS
4A06h  07                   FCA0h:0006h    P POP ES
4A07h  b9 24 00             FCA0h:0007h    P MOV CX, 0024
4A0Ah  f3 a4                FCA0h:000Ah    P REP MOVSB
4A0Ch  b9 3b 00             FCA0h:000Ch    P MOV CX, 003B
4A0Fh  c3                   FCA0h:000Fh    P RETN
4A10h  26 80 7d 0e 00       FCA1h:0000h    P CMP BYTE [ES:DI+0E], 00
4A15h  75 0a                FCA1h:0005h    P JNZ 4A21
4A17h  8b 1e 6d 5b          FCA1h:0007h    P MOV BX, WORD [5B6D]
4A1Bh  e8 5c f6             FCA1h:000Bh    P CALL 407A
4A1Eh  32 c0                FCA1h:000Eh    P XOR AL, AL
4A20h  c3                   FCA2h:0000h    P RETN
4A21h  b8 00 30             FCA2h:0001h    P MOV AX, 3000
4A24h  e8 17 cf             FCA2h:0004h    P CALL 193E
4A27h  b8 39 10             FCA2h:0007h    P MOV AX, 1039
4A2Ah  b9 ff ff             FCA2h:000Ah    P MOV CX, FFFF
4A2Dh  e8 29 d0             FCA2h:000Dh    P CALL 1A59
4A30h  b0 01                FCA3h:0000h    P MOV AL, 01
4A32h  c3                   FCA3h:0002h    P RETN
4A33h  c3                   FCA3h:0003h    P RETN
4A34h  26 80 7d 0e 00       FCA3h:0004h    P CMP BYTE [ES:DI+0E], 00
4A39h  75 0a                FCA3h:0009h    P JNZ 4A45
4A3Bh  8b 1e 6d 5b          FCA3h:000Bh    P MOV BX, WORD [5B6D]
4A3Fh  e8 38 f6             FCA3h:000Fh    P CALL 407A
4A42h  32 c0                FCA4h:0002h    P XOR AL, AL
4A44h  c3                   FCA4h:0004h    P RETN
4A45h  b8 00 30             FCA4h:0005h    P MOV AX, 3000
4A48h  e8 f3 ce             FCA4h:0008h    P CALL 193E
4A4Bh  b8 68 10             FCA4h:000Bh    P MOV AX, 1068
4A4Eh  b9 ff ff             FCA4h:000Eh    P MOV CX, FFFF
4A51h  e8 05 d0             FCA5h:0001h    P CALL 1A59
4A54h  b0 01                FCA5h:0004h    P MOV AL, 01
4A56h  c3                   FCA5h:0006h    P RETN
4A57h  26 80 7d 0e 00       FCA5h:0007h    P CMP BYTE [ES:DI+0E], 00
4A5Ch  75 0a                FCA5h:000Ch    P JNZ 4A68
4A5Eh  8b 1e 6d 5b          FCA5h:000Eh    P MOV BX, WORD [5B6D]
4A62h  e8 15 f6             FCA6h:0002h    P CALL 407A
4A65h  32 c0                FCA6h:0005h    P XOR AL, AL
4A67h  c3                   FCA6h:0007h    P RETN
4A68h  b8 00 30             FCA6h:0008h    P MOV AX, 3000
4A6Bh  e8 d0 ce             FCA6h:000Bh    P CALL 193E
4A6Eh  b8 e0 11             FCA6h:000Eh    P MOV AX, 11E0
4A71h  b9 ff ff             FCA7h:0001h    P MOV CX, FFFF
4A74h  e8 e2 cf             FCA7h:0004h    P CALL 1A59
4A77h  b0 01                FCA7h:0007h    P MOV AL, 01
4A79h  c3                   FCA7h:0009h    P RETN
4A7Ah  26 80 7d 0e 00       FCA7h:000Ah    P CMP BYTE [ES:DI+0E], 00
4A7Fh  75 1f                FCA7h:000Fh    P JNZ 4AA0
4A81h  06                   FCA8h:0001h    P PUSH ES
4A82h  1e                   FCA8h:0002h    P PUSH DS
4A83h  07                   FCA8h:0003h    P POP ES
4A84h  1f                   FCA8h:0004h    P POP DS
4A85h  8b f7                FCA8h:0005h    P MOV SI, DI
4A87h  83 c6 0f             FCA8h:0007h    P ADD SI, +0F
4A8Ah  bf 98 5b             FCA8h:000Ah    P MOV DI, 5B98
4A8Dh  b9 24 00             FCA8h:000Dh    P MOV CX, 0024
4A90h  f3 a4                FCA9h:0000h    P REP MOVSB
4A92h  06                   FCA9h:0002h    P PUSH ES
4A93h  1e                   FCA9h:0003h    P PUSH DS
4A94h  07                   FCA9h:0004h    P POP ES
4A95h  1f                   FCA9h:0005h    P POP DS
4A96h  8b 1e 6d 5b          FCA9h:0006h    P MOV BX, WORD [5B6D]
4A9Ah  e8 dd f5             FCA9h:000Ah    P CALL 407A
4A9Dh  32 c0                FCA9h:000Dh    P XOR AL, AL
4A9Fh  c3                   FCA9h:000Fh    P RETN
4AA0h  80 3e bf 5b 00       FCAAh:0000h    P CMP BYTE [5BBF], 00
4AA5h  75 0f                FCAAh:0005h    P JNZ 4AB6
4AA7h  b8 00 30             FCAAh:0007h    P MOV AX, 3000
4AAAh  e8 91 ce             FCAAh:000Ah    P CALL 193E
4AADh  b8 97 10             FCAAh:000Dh    P MOV AX, 1097
4AB0h  b9 ff ff             FCABh:0000h    P MOV CX, FFFF
4AB3h  e8 a3 cf             FCABh:0003h    P CALL 1A59
4AB6h  b0 01                FCABh:0006h    P MOV AL, 01
4AB8h  c3                   FCABh:0008h    P RETN
4AB9h  26 80 7d 0e 02       FCABh:0009h    P CMP BYTE [ES:DI+0E], 02
4ABEh  7c 03                FCABh:000Eh    P JL 4AC3
4AC0h  e9 8a 00             FCACh:0000h    P JMPN 4B4D
4AC3h  26 80 7d 0e 01       FCACh:0003h    P CMP BYTE [ES:DI+0E], 01
4AC8h  75 05                FCACh:0008h    P JNZ 4ACF
4ACAh  c6 06 97 5b 01       FCACh:000Ah    P MOV BYTE [5B97], 01
4ACFh  80 3e e7 5b ff       FCACh:000Fh    P CMP BYTE [5BE7], FF
4AD4h  75 0d                FCADh:0004h    P JNZ 4AE3
4AD6h  e8 fb fc             FCADh:0006h    P CALL 47D4
4AD9h  c6 06 e7 5b 00       FCADh:0009h    P MOV BYTE [5BE7], 00
4ADEh  73 03                FCADh:000Eh    P JNC 4AE3
4AE0h  e9 55 00             FCAEh:0000h    P JMPN 4B38
4AE3h  e8 b0 fc             FCAEh:0003h    P CALL 4796
4AE6h  72 53                FCAEh:0006h    P JC 4B3B
4AE8h  06                   FCAEh:0008h    P PUSH ES
4AE9h  1f                   FCAEh:0009h    P POP DS
4AEAh  8b f7                FCAEh:000Ah    P MOV SI, DI
4AECh  b8 00 3a             FCAEh:000Ch    P MOV AX, 3A00
4AEFh  8e c0                FCAEh:000Fh    P MOV ES, AX
4AF1h  83 c6 0f             FCAFh:0001h    P ADD SI, +0F
4AF4h  bf 98 5b             FCAFh:0004h    P MOV DI, 5B98
4AF7h  b9 12 00             FCAFh:0007h    P MOV CX, 0012
4AFAh  f3 a5                FCAFh:000Ah    P REP MOVSW
4AFCh  60                   FCAFh:000Ch    P PUSHA
4AFDh  26 8b 3e c8 5b       FCAFh:000Dh    P MOV DI, WORD [ES:5BC8]
4B02h  26 8e 06 c6 5b       FCB0h:0002h    P MOV ES, WORD [ES:5BC6]
4B07h  b9 00 02             FCB0h:0007h    P MOV CX, 0200
4B0Ah  f3 a5                FCB0h:000Ah    P REP MOVSW
4B0Ch  b8 00 3a             FCB0h:000Ch    P MOV AX, 3A00
4B0Fh  8e d8                FCB0h:000Fh    P MOV DS, AX
4B11h  81 3e c8 5b 00 fc    FCB1h:0001h    P CMP WORD [5BC8], FC00
4B17h  74 08                FCB1h:0007h    P JZ 4B21
4B19h  81 06 c8 5b 00 04    FCB1h:0009h    P ADD WORD [5BC8], 0400
4B1Fh  eb 0c                FCB1h:000Fh    P JMPS 4B2D
4B21h  81 06 c6 5b 00 10    FCB2h:0001h    P ADD WORD [5BC6], 1000
4B27h  c7 06 c8 5b 00 00    FCB2h:0007h    P MOV WORD [5BC8], 0000
4B2Dh  61                   FCB2h:000Dh    P POPA
4B2Eh  8b 1e 6d 5b          FCB2h:000Eh    P MOV BX, WORD [5B6D]
4B32h  e8 45 f5             FCB3h:0002h    P CALL 407A
4B35h  32 c0                FCB3h:0005h    P XOR AL, AL
4B37h  c3                   FCB3h:0007h    P RETN
4B38h  b0 01                FCB3h:0008h    P MOV AL, 01
4B3Ah  c3                   FCB3h:000Ah    P RETN
4B3Bh  b8 00 30             FCB3h:000Bh    P MOV AX, 3000
4B3Eh  e8 fd cd             FCB3h:000Eh    P CALL 193E
4B41h  b8 46 12             FCB4h:0001h    P MOV AX, 1246
4B44h  b9 ff ff             FCB4h:0004h    P MOV CX, FFFF
4B47h  e8 0f cf             FCB4h:0007h    P CALL 1A59
4B4Ah  b0 01                FCB4h:000Ah    P MOV AL, 01
4B4Ch  c3                   FCB4h:000Ch    P RETN
4B4Dh  b8 00 30             FCB4h:000Dh    P MOV AX, 3000
4B50h  e8 eb cd             FCB5h:0000h    P CALL 193E
4B53h  b8 c6 10             FCB5h:0003h    P MOV AX, 10C6
4B56h  b9 ff ff             FCB5h:0006h    P MOV CX, FFFF
4B59h  e8 fd ce             FCB5h:0009h    P CALL 1A59
4B5Ch  b0 01                FCB5h:000Ch    P MOV AL, 01
4B5Eh  c3                   FCB5h:000Eh    P RETN
4B5Fh  26 80 7d 0e 00       FCB5h:000Fh    P CMP BYTE [ES:DI+0E], 00
4B64h  75 0a                FCB6h:0004h    P JNZ 4B70
4B66h  8b 1e 6d 5b          FCB6h:0006h    P MOV BX, WORD [5B6D]
4B6Ah  e8 0d f5             FCB6h:000Ah    P CALL 407A
4B6Dh  32 c0                FCB6h:000Dh    P XOR AL, AL
4B6Fh  c3                   FCB6h:000Fh    P RETN
4B70h  b8 00 30             FCB7h:0000h    P MOV AX, 3000
4B73h  e8 c8 cd             FCB7h:0003h    P CALL 193E
4B76h  b8 f5 10             FCB7h:0006h    P MOV AX, 10F5
4B79h  b9 ff ff             FCB7h:0009h    P MOV CX, FFFF
4B7Ch  e8 da ce             FCB7h:000Ch    P CALL 1A59
4B7Fh  b0 01                FCB7h:000Fh    P MOV AL, 01
4B81h  c3                   FCB8h:0001h    P RETN
4B82h  60 1e 06 9c 33 c0 8e c0 26 81 3e 58 00 00 20 75 ? |`...3...&.>X.. u|
4B92h  08 26 83 3e 5a 00 03 74 46 8b ec b0 0d e8 bb cd ? |.&.>Z..tF.......|
4BA2h  b0 0a e8 b6 cd b9 0d 00                         ? |........|
4BAAh  51                   FCBAh:000Ah    P PUSH CX
4BABh  8b 46 00             FCBAh:000Bh    P MOV AX, WORD [BP+00]
4BAEh  e8 41 ce             FCBAh:000Eh    P CALL 19F2
4BB1h  b0 20                FCBBh:0001h    P MOV AL, 20
4BB3h  e8 a7 cd             FCBBh:0003h    P CALL 195D
4BB6h  83 c5 02             FCBBh:0006h    P ADD BP, +02
4BB9h  59                   FCBBh:0009h    P POP CX
4BBAh  e2 ee                FCBBh:000Ah    P LOOP 4BAA
4BBCh  33 c0                FCBBh:000Ch    P XOR AX, AX
4BBEh  8e c0                FCBBh:000Eh    P MOV ES, AX
4BC0h  26 c6 06 3b 01 00    FCBCh:0000h    P MOV BYTE [ES:013B], 00
4BC6h  ba 02 00             FCBCh:0006h    P MOV DX, 0002
4BC9h  b0 fd                FCBCh:0009h    P MOV AL, FD
4BCBh  ee                   FCBCh:000Bh    P OUT DX, AL
4BCCh  ba 22 ff             FCBCh:000Ch    P MOV DX, FF22
4BCFh  b8 00 80             FCBCh:000Fh    P MOV AX, 8000
4BD2h  ef                   FCBDh:0002h    P OUT DX, AX
4BD3h  fb                   FCBDh:0003h    P STI
4BD4h  33 c0                FCBDh:0004h    P XOR AX, AX
4BD6h  8e d8                FCBDh:0006h    P MOV DS, AX
4BD8h  2e a1 00 00          FCBDh:0008h    P MOV AX, [CS:0000]
4BDCh  8e c0                FCBDh:000Ch    P MOV ES, AX
4BDEh  e8 b1 d9             FCBDh:000Eh    P CALL 2592
4BE1h  9d                   FCBEh:0001h    P POPF
4BE2h  07                   FCBEh:0002h    P POP ES
4BE3h  1f                   FCBEh:0003h    P POP DS
4BE4h  61                   FCBEh:0004h    P POPA
4BE5h  cb                   FCBEh:0005h    P RETF
4BE6h  64 00 0a 00 01 00 00 00 53 52                   ? |d.......SR|
4BF0h  56                   FCBFh:0000h    P PUSH SI
4BF1h  33 f6                FCBFh:0001h    P XOR SI, SI
4BF3h  33 c0                FCBFh:0003h    P XOR AX, AX
4BF5h  a0 7d 5b             FCBFh:0005h    P MOV AL, [5B7D]
4BF8h  33 d2                FCBFh:0008h    P XOR DX, DX
4BFAh  2e f7 bc d6 35       FCBFh:000Ah    P IDIV WORD [CS:SI+35D6]
4BFFh  b3 30                FCBFh:000Fh    P MOV BL, 30
4C01h  02 c3                FCC0h:0001h    P ADD AL, BL
4C03h  e8 57 cd             FCC0h:0003h    P CALL 195D
4C06h  46                   FCC0h:0006h    P INC SI
4C07h  46                   FCC0h:0007h    P INC SI
4C08h  8b c2                FCC0h:0008h    P MOV AX, DX
4C0Ah  83 fe 06             FCC0h:000Ah    P CMP SI, +06
4C0Dh  75 e9                FCC0h:000Dh    P JNZ 4BF8
4C0Fh  5e                   FCC0h:000Fh    P POP SI
4C10h  5a                   FCC1h:0000h    P POP DX
4C11h  5b                   FCC1h:0001h    P POP BX
4C12h  c3                   FCC1h:0002h    P RETN
4C13h  fc 2e a1 00 00 8e d8 b8 00 3a 8e c0 be f3 0f bf ? |.........:......|
4C23h  d1 5b b9 22 00 f3 a4 1e 06 1f 07 b0 00 e8 d6 0a ? |.[."............|
4C33h  c6 06 8a 5b 00 e8 19 f8 80 3e 7a 5b 00 74 11 06 ? |...[.....>z[.t..|
4C43h  8c d8 8e c0 be d7 5b bf d1 5b b9 06 00 f3 a4 07 ? |......[..[......|
4C53h  a0 7d 5b 3a 06 7e 5b 75 12 b8 00 30 e8 dc cc b8 ? |.}[:.~[u...0....|
4C63h  53 11 b9 ff ff e8 ee cd e9 77 02 b8 a2 15 a3 56 ? |S........w.....V|
4C73h  5b a3 5f 5b                                     ? |[._[|
4C77h  b8 02 17             FCC7h:0007h    P MOV AX, 1702
4C7Ah  a3 65 5b             FCC7h:000Ah    P MOV [5B65], AX
4C7Dh  e8 6d f2             FCC7h:000Dh    P CALL 3EED
4C80h  c6 06 58 5b 00       FCC8h:0000h    P MOV BYTE [5B58], 00
4C85h  c7 06 59 5b 00 00    FCC8h:0005h    P MOV WORD [5B59], 0000
4C8Bh  e8 f3 f3             FCC8h:000Bh    P CALL 4081
4C8Eh  0a c0                FCC8h:000Eh    P OR AL, AL
4C90h  74 03                FCC9h:0000h    P JZ 4C95
4C92h  e9 50 02             FCC9h:0002h    P JMPN 4EE5
4C95h  9c                   FCC9h:0005h    P PUSHF
4C96h  fa                   FCC9h:0006h    P CLI
4C97h  8b 36 5f 5b          FCC9h:0007h    P MOV SI, WORD [5B5F]
4C9Bh  8b 3e 65 5b          FCC9h:000Bh    P MOV DI, WORD [5B65]
4C9Fh  89 7c 06             FCC9h:000Fh    P MOV WORD [SI+06], DI
4CA2h  89 36 1e 11          FCCAh:0002h    P MOV WORD [111E], SI
4CA6h  c6 06 64 5b 00       FCCAh:0006h    P MOV BYTE [5B64], 00
4CABh  c7 06 5f 5b 00 00    FCCAh:000Bh    P MOV WORD [5B5F], 0000
4CB1h  c7 06 61 5b 00 00    FCCBh:0001h    P MOV WORD [5B61], 0000
4CB7h  c6 06 63 5b 00       FCCBh:0007h    P MOV BYTE [5B63], 00
4CBCh  c7 06 65 5b 00 00    FCCBh:000Ch    P MOV WORD [5B65], 0000
4CC2h  c7 06 67 5b 00 00    FCCCh:0002h    P MOV WORD [5B67], 0000
4CC8h  c7 06 59 5b 00 00    FCCCh:0008h    P MOV WORD [5B59], 0000
4CCEh  c7 06 5b 5b 00 00    FCCCh:000Eh    P MOV WORD [5B5B], 0000
4CD4h  c7 06 5d 5b 00 00    FCCDh:0004h    P MOV WORD [5B5D], 0000
4CDAh  9d                   FCCDh:000Ah    P POPF
4CDBh  b8 10 00             FCCDh:000Bh    P MOV AX, 0010
4CDEh  e8 08 ef             FCCDh:000Eh    P CALL 3BE9
4CE1h  c6 06 8d 5b 00       FCCEh:0001h    P MOV BYTE [5B8D], 00
4CE6h  06                   FCCEh:0006h    P PUSH ES
4CE7h  2e a1 02 00          FCCEh:0007h    P MOV AX, [CS:0002]
4CEBh  8e c0                FCCEh:000Bh    P MOV ES, AX
4CEDh  26 c7 06 35 01 00 00 FCCEh:000Dh    P MOV WORD [ES:0135], 0000
4CF4h  07                   FCCFh:0004h    P POP ES
4CF5h  b8 02 02             FCCFh:0005h    P MOV AX, 0202
4CF8h  e8 43 cc             FCCFh:0008h    P CALL 193E
4CFBh  b8 51 0e             FCCFh:000Bh    P MOV AX, 0E51
4CFEh  b9 31 00             FCCFh:000Eh    P MOV CX, 0031
4D01h  e8 55 cd             FCD0h:0001h    P CALL 1A59
4D04h  b8 1c 02             FCD0h:0004h    P MOV AX, 021C
4D07h  e8 34 cc             FCD0h:0007h    P CALL 193E
4D0Ah  e8 e1 fe             FCD0h:000Ah    P CALL 4BEE
4D0Dh  33 c0                FCD0h:000Dh    P XOR AX, AX
4D0Fh  50                   FCD0h:000Fh    P PUSH AX
4D10h  b8 2e 02             FCD1h:0000h    P MOV AX, 022E
4D13h  e8 28 cc             FCD1h:0003h    P CALL 193E
4D16h  e8 bd f7             FCD1h:0006h    P CALL 44D6
4D19h  b0 01                FCD1h:0009h    P MOV AL, 01
4D1Bh  a2 7c 5b             FCD1h:000Bh    P MOV [5B7C], AL
4D1Eh  06                   FCD1h:000Eh    P PUSH ES
4D1Fh  2e a1 02 00          FCD1h:000Fh    P MOV AX, [CS:0002]
4D23h  8e c0                FCD2h:0003h    P MOV ES, AX
4D25h  26 a1 35 01          FCD2h:0005h    P MOV AX, [ES:0135]
4D29h  07                   FCD2h:0009h    P POP ES
4D2Ah  c7 06 71 5b 7d 00    FCD2h:000Ah    P MOV WORD [5B71], 007D
4D30h  01 06 71 5b          FCD3h:0000h    P ADD WORD [5B71], AX
4D34h  e8 01 ef             FCD3h:0004h    P CALL 3C38
4D37h  0a c0                FCD3h:0007h    P OR AL, AL
4D39h  58                   FCD3h:0009h    P POP AX
4D3Ah  74 16                FCD3h:000Ah    P JZ 4D52
4D3Ch  40                   FCD3h:000Ch    P INC AX
4D3Dh  50                   FCD3h:000Dh    P PUSH AX
4D3Eh  e8 f7 cc             FCD3h:000Eh    P CALL 1A38
4D41h  9c                   FCD4h:0001h    P PUSHF
4D42h  1e                   FCD4h:0002h    P PUSH DS
4D43h  33 c0                FCD4h:0003h    P XOR AX, AX
4D45h  8e d8                FCD4h:0005h    P MOV DS, AX
4D47h  b8 78 00             FCD4h:0007h    P MOV AX, 0078
4D4Ah  e8 3c d6             FCD4h:000Ah    P CALL 2389
4D4Dh  1f                   FCD4h:000Dh    P POP DS
4D4Eh  9d                   FCD4h:000Eh    P POPF
4D4Fh  58                   FCD4h:000Fh    P POP AX
4D50h  eb bd                FCD5h:0000h    P JMPS 4D0F
4D52h  c6 06 f1 5b ff       FCD5h:0002h    P MOV BYTE [5BF1], FF
4D57h  b8 02 02             FCD5h:0007h    P MOV AX, 0202
4D5Ah  e8 e1 cb             FCD5h:000Ah    P CALL 193E
4D5Dh  b8 82 0e             FCD5h:000Dh    P MOV AX, 0E82
4D60h  b9 31 00             FCD6h:0000h    P MOV CX, 0031
4D63h  e8 f3 cc             FCD6h:0003h    P CALL 1A59
4D66h  b8 1b 02             FCD6h:0006h    P MOV AX, 021B
4D69h  e8 d2 cb             FCD6h:0009h    P CALL 193E
4D6Ch  e8 7f fe             FCD6h:000Ch    P CALL 4BEE
4D6Fh  e8 d2 fa             FCD6h:000Fh    P CALL 4844
4D72h  e8 66 f8             FCD7h:0002h    P CALL 45DB
4D75h  0a c0                FCD7h:0005h    P OR AL, AL
4D77h  74 03                FCD7h:0007h    P JZ 4D7C
4D79h  e9 69 01             FCD7h:0009h    P JMPN 4EE5
4D7Ch  e8 91 fc             FCD7h:000Ch    P CALL 4A10
4D7Fh  0a c0                FCD7h:000Fh    P OR AL, AL
4D81h  74 03                FCD8h:0001h    P JZ 4D86
4D83h  e9 5f 01             FCD8h:0003h    P JMPN 4EE5
4D86h  e8 ba fb             FCD8h:0006h    P CALL 4943
4D89h  e8 4f f8             FCD8h:0009h    P CALL 45DB
4D8Ch  0a c0                FCD8h:000Ch    P OR AL, AL
4D8Eh  74 03                FCD8h:000Eh    P JZ 4D93
4D90h  e9 52 01             FCD9h:0000h    P JMPN 4EE5
4D93h  e8 e4 fc             FCD9h:0003h    P CALL 4A7A
4D96h  0a c0                FCD9h:0006h    P OR AL, AL
4D98h  74 0f                FCD9h:0008h    P JZ 4DA9
4D9Ah  80 3e bf 5b 00       FCD9h:000Ah    P CMP BYTE [5BBF], 00
4D9Fh  c6 06 bf 5b 00       FCD9h:000Fh    P MOV BYTE [5BBF], 00
4DA4h  75 e0                FCDAh:0004h    P JNZ 4D86
4DA6h  e9 3c 01             FCDAh:0006h    P JMPN 4EE5
4DA9h  e8 67 fb             FCDAh:0009h    P CALL 4913
4DACh  e8 2c f8             FCDAh:000Ch    P CALL 45DB
4DAFh  0a c0                FCDAh:000Fh    P OR AL, AL
4DB1h  74 03                FCDBh:0001h    P JZ 4DB6
4DB3h  e9 2f 01             FCDBh:0003h    P JMPN 4EE5
4DB6h  e8 9e fc             FCDBh:0006h    P CALL 4A57
4DB9h  0a c0                FCDBh:0009h    P OR AL, AL
4DBBh  74 03                FCDBh:000Bh    P JZ 4DC0
4DBDh  e9 25 01             FCDBh:000Dh    P JMPN 4EE5
4DC0h  e8 1c fb             FCDCh:0000h    P CALL 48DF
4DC3h  e8 15 f8             FCDCh:0003h    P CALL 45DB
4DC6h  0a c0                FCDCh:0006h    P OR AL, AL
4DC8h  74 03                FCDCh:0008h    P JZ 4DCD
4DCAh  e9 18 01             FCDCh:000Ah    P JMPN 4EE5
4DCDh  e8 64 fc             FCDCh:000Dh    P CALL 4A34
4DD0h  0a c0                FCDDh:0000h    P OR AL, AL
4DD2h  74 03                FCDDh:0002h    P JZ 4DD7
4DD4h  e9 0e 01             FCDDh:0004h    P JMPN 4EE5
4DD7h  c6 06 97 5b 00       FCDDh:0007h    P MOV BYTE [5B97], 00
4DDCh  b8 00 03             FCDDh:000Ch    P MOV AX, 0300
4DDFh  e8 5c cb             FCDDh:000Fh    P CALL 193E
4DE2h  b0 2a                FCDEh:0002h    P MOV AL, 2A
4DE4h  e8 76 cb             FCDEh:0004h    P CALL 195D
4DE7h  80 3e 97 5b 01       FCDEh:0007h    P CMP BYTE [5B97], 01
4DECh  74 17                FCDEh:000Ch    P JZ 4E05
4DEEh  e8 ab fb             FCDEh:000Eh    P CALL 499C
4DF1h  e8 e7 f7             FCDFh:0001h    P CALL 45DB
4DF4h  0a c0                FCDFh:0004h    P OR AL, AL
4DF6h  74 03                FCDFh:0006h    P JZ 4DFB
4DF8h  e9 ea 00             FCDFh:0008h    P JMPN 4EE5
4DFBh  e8 bb fc             FCDFh:000Bh    P CALL 4AB9
4DFEh  0a c0                FCDFh:000Eh    P OR AL, AL
4E00h  74 e0                FCE0h:0000h    P JZ 4DE2
4E02h  e9 e0 00             FCE0h:0002h    P JMPN 4EE5
4E05h  e8 d0 fb             FCE0h:0005h    P CALL 49D8
4E08h  e8 d0 f7             FCE0h:0008h    P CALL 45DB
4E0Bh  0a c0                FCE0h:000Bh    P OR AL, AL
4E0Dh  74 03                FCE0h:000Dh    P JZ 4E12
4E0Fh  e9 d3 00             FCE0h:000Fh    P JMPN 4EE5
4E12h  e8 4a fd             FCE1h:0002h    P CALL 4B5F
4E15h  0a c0                FCE1h:0005h    P OR AL, AL
4E17h  74 03                FCE1h:0007h    P JZ 4E1C
4E19h  e9 c9 00             FCE1h:0009h    P JMPN 4EE5
4E1Ch  e8 7e fa             FCE1h:000Ch    P CALL 489D
4E1Fh  e8 b9 f7             FCE1h:000Fh    P CALL 45DB
4E22h  0a c0                FCE2h:0002h    P OR AL, AL
4E24h  74 03                FCE2h:0004h    P JZ 4E29
4E26h  e9 bc 00             FCE2h:0006h    P JMPN 4EE5
4E29h  e8 07 fc             FCE2h:0009h    P CALL 4A33
4E2Ch  b8 80 00             FCE2h:000Ch    P MOV AX, 0080
4E2Fh  e8 b7 ed             FCE2h:000Fh    P CALL 3BE9
4E32h  b9 64 00             FCE3h:0002h    P MOV CX, 0064
4E35h  e2 fe                FCE3h:0005h    P LOOP 4E35
4E37h  b9 64 00             FCE3h:0007h    P MOV CX, 0064
4E3Ah  e4 20                FCE3h:000Ah    P IN AL, 20
4E3Ch  e2 fc                FCE3h:000Ch    P LOOP 4E3A
4E3Eh  a0 d0 5b             FCE3h:000Eh    P MOV AL, [5BD0]
4E41h  3c ff                FCE4h:0001h    P CMP AL, FF
4E43h  75 66                FCE4h:0003h    P JNZ 4EAB
4E45h  fa                   FCE4h:0005h    P CLI
4E46h  ba 02 00             FCE4h:0006h    P MOV DX, 0002
4E49h  ec                   FCE4h:0009h    P IN AL, DX
4E4Ah  0c ff                FCE4h:000Ah    P OR AL, FF
4E4Ch  ee                   FCE4h:000Ch    P OUT DX, AL
4E4Dh  ba 22 ff             FCE4h:000Dh    P MOV DX, FF22
4E50h  b8 00 80             FCE5h:0000h    P MOV AX, 8000
4E53h  ef                   FCE5h:0003h    P OUT DX, AX
4E54h  1e                   FCE5h:0004h    P PUSH DS
4E55h  2e a1 02 00          FCE5h:0005h    P MOV AX, [CS:0002]
4E59h  8e d8                FCE5h:0009h    P MOV DS, AX
4E5Bh  a1 3c 01             FCE5h:000Bh    P MOV AX, [013C]
4E5Eh  1f                   FCE5h:000Eh    P POP DS
4E5Fh  8e d0                FCE5h:000Fh    P MOV SS, AX
4E61h  bc fe ff             FCE6h:0001h    P MOV SP, FFFE
4E64h  a1 c2 5b             FCE6h:0004h    P MOV AX, [5BC2]
4E67h  50                   FCE6h:0007h    P PUSH AX
4E68h  a1 c0 5b             FCE6h:0008h    P MOV AX, [5BC0]
4E6Bh  50                   FCE6h:000Bh    P PUSH AX
4E6Ch  a1 c4 5b             FCE6h:000Ch    P MOV AX, [5BC4]
4E6Fh  50                   FCE6h:000Fh    P PUSH AX
4E70h  a1 ce 5b             FCE7h:0000h    P MOV AX, [5BCE]
4E73h  50                   FCE7h:0003h    P PUSH AX
4E74h  b8 00 3a             FCE7h:0004h    P MOV AX, 3A00
4E77h  8e c0                FCE7h:0007h    P MOV ES, AX
4E79h  b1 04                FCE7h:0009h    P MOV CL, 04
4E7Bh  bb 00 70             FCE7h:000Bh    P MOV BX, 7000
4E7Eh  d3 eb                FCE7h:000Eh    P SHR BX, CL

; --- [UKLAR] 4E80h-4E9Fh  (fysisk FCE80h-FCE9Fh, 32 B)  nået R=0 P=16  MOV=52% CTRL=0% DB=0% 1B=22% sjelden=0% FF=0% top=19% dist=71% ascii=15% memMOV=8% avgL=2.1 R=0% n=23 [statistik over 4E70h-4E9Fh] ---
4E80h  03 c3                FCE8h:0000h    P ? ADD AX, BX
4E82h  8e d8                FCE8h:0002h    P ? MOV DS, AX
4E84h  bf 00 00             FCE8h:0004h    P ? MOV DI, 0000
4E87h  be 00 00             FCE8h:0007h    P ? MOV SI, 0000
4E8Ah  fc                   FCE8h:000Ah    P ? CLD
4E8Bh  59                   FCE8h:000Bh    P ? POP CX
4E8Ch  fa                   FCE8h:000Ch    P ? CLI
4E8Dh  51                   FCE8h:000Dh    P ? PUSH CX
4E8Eh  b9 00 04             FCE8h:000Eh    P ? MOV CX, 0400
4E91h  f3 a4                FCE9h:0001h    P ? REP MOVSB
4E93h  83 fe 00             FCE9h:0003h    P ? CMP SI, +00
4E96h  75 0e                FCE9h:0006h    P ? JNZ 4EA6
4E98h  8c d8                FCE9h:0008h    P ? MOV AX, DS
4E9Ah  05 00 10             FCE9h:000Ah    P ? ADD AX, 1000
4E9Dh  8e d8                FCE9h:000Dh    P ? MOV DS, AX
4E9Fh  8c c0                FCE9h:000Fh    P ? MOV AX, ES

; --- [KODE] 4EA0h-4EBFh  (fysisk FCEA0h-FCEBFh, 32 B)  nået R=0 P=10  MOV=43% CTRL=5% DB=0% 1B=24% sjelden=0% FF=2% top=10% dist=60% ascii=17% memMOV=11% avgL=2.2 R=0% n=21 [statistik over 4E90h-4EBFh] ---
4EA1h  05 00 10             FCEAh:0001h    P ADD AX, 1000
4EA4h  8e c0                FCEAh:0004h    P MOV ES, AX
4EA6h  59                   FCEAh:0006h    P POP CX
4EA7h  e2 e4                FCEAh:0007h    P LOOP 4E8D
4EA9h  1f                   FCEAh:0009h    P POP DS
4EAAh  cb                   FCEAh:000Ah    P RETF
4EABh  1e                   FCEAh:000Bh    P PUSH DS
4EACh  07                   FCEAh:000Ch    P POP ES
4EADh  8e 1e c4 5b          FCEAh:000Dh    P MOV DS, WORD [5BC4]
4EB1h  26 ff 2e c0 5b       FCEBh:0001h    P JMPF WORD [ES:5BC0]
4EB6h  b8 40 00 8e d8 b8 00 44 8e c0                   ? |.@.....D..|

; --- [DATA] 4EC0h-4ECFh  (fysisk FCEC0h-FCECFh, 16 B)  nået R=0 P=7  MOV=63% CTRL=0% DB=0% 1B=11% sjelden=0% FF=2% top=21% dist=52% ascii=17% memMOV=0% avgL=2.5 R=0% n=19 [statistik over 4EB0h-4EDFh] ---
4EC0h  b9 03 00 51 be 00 00 bf 00 00 b9 00 80 f3 a5 8c |...Q............|

; --- [KODE] 4ED0h-4F2Fh  (fysisk FCED0h-FCF2Fh, 96 B)  nået R=0 P=15  MOV=60% CTRL=5% DB=0% 1B=10% sjelden=0% FF=0% top=23% dist=50% ascii=8% memMOV=0% avgL=2.4 R=0% n=20 [statistik over 4EC0h-4EEFh] ---
4ED1h  05 00 10             FCEDh:0001h    P ADD AX, 1000
4ED4h  8e c0                FCEDh:0004h    P MOV ES, AX
4ED6h  8c d8                FCEDh:0006h    P MOV AX, DS
4ED8h  05 00 10             FCEDh:0008h    P ADD AX, 1000
4EDBh  8e d8                FCEDh:000Bh    P MOV DS, AX
4EDDh  59                   FCEDh:000Dh    P POP CX
4EDEh  e2 e3                FCEDh:000Eh    P LOOP 4EC3
4EE0h  b8 00 3a             FCEEh:0000h    P MOV AX, 3A00
4EE3h  8e d8                FCEEh:0003h    P MOV DS, AX
4EE5h  b8 80 00             FCEEh:0005h    P MOV AX, 0080
4EE8h  e8 fe ec             FCEEh:0008h    P CALL 3BE9
4EEBh  b9 64 00             FCEEh:000Bh    P MOV CX, 0064
4EEEh  e2 fe                FCEEh:000Eh    P LOOP 4EEE
4EF0h  c6 06 2c 00 00       FCEFh:0000h    P MOV BYTE [002C], 00
4EF5h  c3                   FCEFh:0005h    P RETN
4EF6h  33 c0 8e c0 26 a1 52 00 48 b1 0c d3 e0 05 00 0a ? |3...&.R.H.......|
4F06h  26 a3 00 03 8e c0 8e d8 fa ba 02 00 b0 fd ee ba ? |&...............|
4F16h  22 ff b8 00 80 ef 1e 06 fc 33 c0 8e c0 bf 80 03 ? |"........3......|
4F26h  b8 f4 3a ab 8c c8 ab b8 f4 3a                   ? |..:......:|

; --- [UKLAR] 4F30h-4F4Fh  (fysisk FCF30h-FCF4Fh, 32 B)  intet nået  MOV=55% CTRL=5% DB=0% 1B=40% sjelden=0% FF=0% top=12% dist=48% ascii=17% memMOV=27% avgL=2.5 R=0% n=20 [statistik over 4F20h-4F4Fh] ---
4F30h  ab 8c c8 ab b8 f4 3a ab 8c c8 ab e8 5b 01 07 1f ? |......:.....[...|
4F40h  c7 06 39 00 80 00 c7 06 3b 00 40 00 c7 06 3d 00 ? |..9.....;.@...=.|

; --- [KODE] 4F50h-500Fh  (fysisk FCF50h-FD00Fh, 192 B)  nået R=0 P=65  MOV=100% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=38% dist=33% ascii=23% memMOV=90% avgL=5.2 R=0% n=10 [statistik over 4F40h-4F6Fh] ---
4F50h  40 00 c7 06 3f 00 00 00 c6 06 41 00 00 c6 06 42 ? |@...?.....A....B|
4F60h  00 00                                           ? |..|
4F62h  c7 06 44 00 00 00    FCF6h:0002h    P MOV WORD [0044], 0000
4F68h  bb 46 00             FCF6h:0008h    P MOV BX, 0046
4F6Bh  c7 07 40 00          FCF6h:000Bh    P MOV WORD [BX], 0040
4F6Fh  c7 47 02 00 00       FCF6h:000Fh    P MOV WORD [BX+02], 0000
4F74h  c6 47 03 00          FCF7h:0004h    P MOV BYTE [BX+03], 00
4F78h  c6 06 4b 00 00       FCF7h:0008h    P MOV BYTE [004B], 00
4F7Dh  c7 06 4c 00 40 00    FCF7h:000Dh    P MOV WORD [004C], 0040
4F83h  1e                   FCF8h:0003h    P PUSH DS
4F84h  8c c8                FCF8h:0004h    P MOV AX, CS
4F86h  8e d8                FCF8h:0006h    P MOV DS, AX
4F88h  ba f5 39             FCF8h:0008h    P MOV DX, 39F5
4F8Bh  e8 2a 02             FCF8h:000Bh    P CALL 51B8
4F8Eh  1f                   FCF8h:000Eh    P POP DS
4F8Fh  b0 08                FCF8h:000Fh    P MOV AL, 08
4F91h  e8 37 01             FCF9h:0001h    P CALL 50CB
4F94h  e8 52 01             FCF9h:0004h    P CALL 50E9
4F97h  e8 23 03             FCF9h:0007h    P CALL 52BD
4F9Ah  3d ff ff             FCF9h:000Ah    P CMP AX, FFFF
4F9Dh  75 1a                FCF9h:000Dh    P JNZ 4FB9
4F9Fh  b8 01 30             FCF9h:000Fh    P MOV AX, 3001
4FA2h  e8 99 c9             FCFAh:0002h    P CALL 193E
4FA5h  b8 c6 0e             FCFAh:0005h    P MOV AX, 0EC6
4FA8h  b9 11 00             FCFAh:0008h    P MOV CX, 0011
4FABh  e8 ab ca             FCFAh:000Bh    P CALL 1A59
4FAEh  b8 00 3a             FCFAh:000Eh    P MOV AX, 3A00
4FB1h  8e d8                FCFBh:0001h    P MOV DS, AX
4FB3h  c6 06 2c 00 00       FCFBh:0003h    P MOV BYTE [002C], 00
4FB8h  c3                   FCFBh:0008h    P RETN
4FB9h  e8 81 02             FCFBh:0009h    P CALL 523D
4FBCh  33 c0                FCFBh:000Ch    P XOR AX, AX
4FBEh  8e c0                FCFBh:000Eh    P MOV ES, AX
4FC0h  26 a1 00 03          FCFCh:0000h    P MOV AX, [ES:0300]
4FC4h  8e c0                FCFCh:0004h    P MOV ES, AX
4FC6h  26 a1 37 00          FCFCh:0006h    P MOV AX, [ES:0037]
4FCAh  8e d8                FCFCh:000Ah    P MOV DS, AX
4FCCh  26 ff 2e 33 00       FCFCh:000Ch    P JMPF WORD [ES:0033]
4FD1h  ba 21 3a             FCFDh:0001h    P MOV DX, 3A21
4FD4h  1e                   FCFDh:0004h    P PUSH DS
4FD5h  8c c8                FCFDh:0005h    P MOV AX, CS
4FD7h  8e d8                FCFDh:0007h    P MOV DS, AX
4FD9h  e8 dc 01             FCFDh:0009h    P CALL 51B8
4FDCh  eb 18                FCFDh:000Ch    P JMPS 4FF6
4FDEh  ba 5d 3a             FCFDh:000Eh    P MOV DX, 3A5D
4FE1h  1e                   FCFEh:0001h    P PUSH DS
4FE2h  8c c8                FCFEh:0002h    P MOV AX, CS
4FE4h  8e d8                FCFEh:0004h    P MOV DS, AX
4FE6h  e8 cf 01             FCFEh:0006h    P CALL 51B8
4FE9h  eb 0b                FCFEh:0009h    P JMPS 4FF6
4FEBh  ba 4f 3a             FCFEh:000Bh    P MOV DX, 3A4F
4FEEh  1e                   FCFEh:000Eh    P PUSH DS
4FEFh  8c c8                FCFEh:000Fh    P MOV AX, CS
4FF1h  8e d8                FCFFh:0001h    P MOV DS, AX
4FF3h  e8 c2 01             FCFFh:0003h    P CALL 51B8
4FF6h  ba 33 3a             FCFFh:0006h    P MOV DX, 3A33
4FF9h  e8 bc 01             FCFFh:0009h    P CALL 51B8
4FFCh  1f                   FCFFh:000Ch    P POP DS
4FFDh  33 c0                FCFFh:000Dh    P XOR AX, AX
4FFFh  8e c0                FCFFh:000Fh    P MOV ES, AX
5001h  b8 ff ff             FD00h:0001h    P MOV AX, FFFF
5004h  c3                   FD00h:0004h    P RETN
5005h  0c 52 43 37 35 30 20 56 32 34 20                ? |.RC750 V24 |

; --- [DATA] 5010h-507Fh  (fysisk FD010h-FD07Fh, 112 B)  nået R=0 P=78  MOV=4% CTRL=4% DB=0% 1B=63% sjelden=4% FF=4% top=12% dist=60% ascii=83% memMOV=0% avgL=1.7 R=0% n=27 [statistik over 5000h-502Fh] ---
5010h  44 4f 57 4e 4c 49 4e 45 20 4c 4f 41 44 45 52 20 |DOWNLINE LOADER |
5020h  20 56 45 52 2e 20 38 33 2e 31 30 2e 30 36 0d 0a | VER. 83.10.06..|
5030h  24 42 41 44 20 46 49 4c 45 20 48 45 41 44 45 52 |$BAD FILE HEADER|
5040h  0a 0d 24 56 32 34 20 44 4f 57 4e 4c 49 4e 45 20 |..$V24 DOWNLINE |
5050h  4c 4f 41 44 20 41 42 4f 52 54 45 44 0d 0a 24 52 |LOAD ABORTED..$R|
5060h  45 41 44 20 45 52 52 4f 52 53 0d 0a 24 43 4f 4d |EAD ERRORS..$COM|
5070h  4d 55 4e 49 43 41 54 49 4f 4e 20 45 52 52 4f 52 |MUNICATION ERROR|

; --- [UKLAR] 5080h-50AFh  (fysisk FD080h-FD0AFh, 48 B)  nået R=0 P=23  MOV=0% CTRL=0% DB=0% 1B=57% sjelden=0% FF=4% top=8% dist=65% ascii=44% memMOV=0% avgL=1.7 R=0% n=28 [statistik over 5070h-509Fh] ---
5080h  0d 0a 24             FD08h:0000h    P ? OR AX, 240A
5083h  18 14                FD08h:0003h    P ? SBB BYTE [SI], DL
5085h  4c                   FD08h:0005h    P ? DEC SP
5086h  05 ea 01             FD08h:0006h    P ? ADD AX, 01EA
5089h  00 03                FD08h:0009h    P ? ADD BYTE [BP+DI], AL
508Bh  c1 ff 18             FD08h:000Bh    P ? SAR DI, 18
508Eh  14 4c                FD08h:000Eh    P ? ADC AL, 4C
5090h  05 ea 02             FD09h:0000h    P ? ADD AX, 02EA
5093h  30 01                FD09h:0003h    P ? XOR BYTE [BX+DI], AL
5095h  00 03                FD09h:0005h    P ? ADD BYTE [BP+DI], AL
5097h  c1 ff ba             FD09h:0007h    P ? SAR DI, BA
509Ah  40                   FD09h:000Ah    P ? INC AX
509Bh  00 b8 1a 00          FD09h:000Bh    P ? ADD BYTE [BX+SI+001A], BH
509Fh  ee                   FD09h:000Fh    P ? OUT DX, AL
50A0h  86 c4                FD0Ah:0000h    P ? XCHG AH, AL
50A2h  ee                   FD0Ah:0002h    P ? OUT DX, AL
50A3h  86 c4                FD0Ah:0003h    P ? XCHG AH, AL
50A5h  83 c2 02             FD0Ah:0005h    P ? ADD DX, +02
50A8h  ee                   FD0Ah:0008h    P ? OUT DX, AL
50A9h  86 c4                FD0Ah:0009h    P ? XCHG AH, AL
50ABh  ee                   FD0Ah:000Bh    P ? OUT DX, AL
50ACh  bf 73 3a             FD0Ah:000Ch    P ? MOV DI, 3A73
50AFh  ba 36 00             FD0Ah:000Fh    P ? MOV DX, 0036

; --- [KODE] 50B0h-513Fh  (fysisk FD0B0h-FD13Fh, 144 B)  nået R=0 P=40  MOV=29% CTRL=4% DB=0% 1B=33% sjelden=0% FF=2% top=10% dist=60% ascii=25% memMOV=14% avgL=2.1 R=0% n=24 [statistik over 50A0h-50CFh] ---
50B2h  b9 02 00             FD0Bh:0002h    P MOV CX, 0002
50B5h  2e 8a 85 00 00       FD0Bh:0005h    P MOV AL, BYTE [CS:DI+0000]
50BAh  3c ff                FD0Bh:000Ah    P CMP AL, FF
50BCh  74 04                FD0Bh:000Ch    P JZ 50C2
50BEh  ee                   FD0Bh:000Eh    P OUT DX, AL
50BFh  47                   FD0Bh:000Fh    P INC DI
50C0h  eb f3                FD0Ch:0000h    P JMPS 50B5
50C2h  bf 7d 3a             FD0Ch:0002h    P MOV DI, 3A7D
50C5h  ba 34 00             FD0Ch:0005h    P MOV DX, 0034
50C8h  e2 eb                FD0Ch:0008h    P LOOP 50B5
50CAh  c3                   FD0Ch:000Ah    P RETN
50CBh  50                   FD0Ch:000Bh    P PUSH AX
50CCh  52                   FD0Ch:000Ch    P PUSH DX
50CDh  86 c4                FD0Ch:000Dh    P XCHG AH, AL
50CFh  ba 34 00             FD0Ch:000Fh    P MOV DX, 0034
50D2h  b0 10                FD0Dh:0002h    P MOV AL, 10
50D4h  ee                   FD0Dh:0004h    P OUT DX, AL
50D5h  ec                   FD0Dh:0005h    P IN AL, DX
50D6h  24 04                FD0Dh:0006h    P AND AL, 04
50D8h  74 f5                FD0Dh:0008h    P JZ 50CF
50DAh  86 c4                FD0Dh:000Ah    P XCHG AH, AL
50DCh  ba 30 00             FD0Dh:000Ch    P MOV DX, 0030
50DFh  ee                   FD0Dh:000Fh    P OUT DX, AL
50E0h  ba 34 00             FD0Eh:0000h    P MOV DX, 0034
50E3h  b0 28                FD0Eh:0003h    P MOV AL, 28
50E5h  ee                   FD0Eh:0005h    P OUT DX, AL
50E6h  5a                   FD0Eh:0006h    P POP DX
50E7h  58                   FD0Eh:0007h    P POP AX
50E8h  c3                   FD0Eh:0008h    P RETN
50E9h  52                   FD0Eh:0009h    P PUSH DX
50EAh  ba 34 00             FD0Eh:000Ah    P MOV DX, 0034
50EDh  ec                   FD0Eh:000Dh    P IN AL, DX
50EEh  a8 01                FD0Eh:000Eh    P TEST AL, 01
50F0h  74 fb                FD0Fh:0000h    P JZ 50ED
50F2h  ba 30 00             FD0Fh:0002h    P MOV DX, 0030
50F5h  ec                   FD0Fh:0005h    P IN AL, DX
50F6h  5a                   FD0Fh:0006h    P POP DX
50F7h  c3                   FD0Fh:0007h    P RETN
50F8h  33 c0 33 db 8b d8 1f 5e 5c 8e d6 cf fa 8c d6 8b ? |3.3....^\.......|
5108h  fc 33 c0 8e c0 26 a1 00 03 8e c0 8e d0 bc 00 6f ? |.3...&.........o|
5118h  57 56 1e 80 f9 3b 7f d8 32 ed 8b f9 d1 e7 2e ff ? |WV...;..2.......|
5128h  95 1e 3b e9 ce ff e8 3a 96 3b 9f 3b e8 3a e8 3a ? |..;....:.;.;.:.:|
5138h  e8 3a e8 3a e8 3a e8 3a                         ? |.:.:.:.:|

; --- [DATA] 5140h-514Fh  (fysisk FD140h-FD14Fh, 16 B)  intet nået  MOV=0% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=31% dist=27% ascii=54% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 5130h-515Fh] ---
5140h  a8 3b b8 3b f3 3b f6 3b e8 3a e8 3a 02 3c 2d 3c |.;.;.;.;.:.:.<-<|

; --- [KODE] 5150h-560Fh  (fysisk FD150h-FD60Fh, 1216 B)  nået R=0 P=401  MOV=0% CTRL=5% DB=0% 1B=0% sjelden=0% FF=0% top=33% dist=25% ascii=56% memMOV=0% avgL=2.1 R=0% n=22 [statistik over 5140h-516Fh] ---
5150h  e8 3a e8 3a e8 3a 38 3c e8 3a e8 3a e8 3a e8 3a ? |.:.:.:8<.:.:.:.:|
5160h  e8 3a 57 3c e8 3a e8 3a e8 3a e8 3a e8 3a e8 3a ? |.:W<.:.:.:.:.:.:|
5170h  e8 3a e8 3a 5d 3c e8 3a e8 3a e8 3a e8 3a e8 3a ? |.:.:]<.:.:.:.:.:|
5180h  e8 3a e8 3a e8 3a e8 3a 76 3c e8 3a e8 3a e8 3a ? |.:.:.:.:v<.:.:.:|
5190h  fb 3b e8 3a 77 3c e8 3a e8 3a e8 3a 7d 3c e8 3a ? |.;.:w<.:.:.:}<.:|
51A0h  a3 3c e8 3a ad 3c b0 07 e8 20 ff e8 3b ff c3    ? |.<.:.<... ..;..|
51AFh  8a c2                FD1Ah:000Fh    P MOV AL, DL
51B1h  e8 17 ff             FD1Bh:0001h    P CALL 50CB
51B4h  e8 32 ff             FD1Bh:0004h    P CALL 50E9
51B7h  c3                   FD1Bh:0007h    P RETN
51B8h  8b f2                FD1Bh:0008h    P MOV SI, DX
51BAh  8a 14                FD1Bh:000Ah    P MOV DL, BYTE [SI]
51BCh  80 fa 24             FD1Bh:000Ch    P CMP DL, 24
51BFh  74 06                FD1Bh:000Fh    P JZ 51C7
51C1h  e8 eb ff             FD1Ch:0001h    P CALL 51AF
51C4h  46                   FD1Ch:0004h    P INC SI
51C5h  eb f3                FD1Ch:0005h    P JMPS 51BA
51C7h  c3                   FD1Ch:0007h    P RETN
51C8h  8b fa b0 06 e8 fc fe 8a 05 e8 f7 fe 47 e8 11 ff ? |............G...|
51D8h  8a c8 32 ed 88 05 0a c0 74 09 47 e8 03 ff 88 05 ? |..2.....t.G.....|
51E8h  47 e2 f8 c3                                     ? |G...|
51ECh  b9 80 00             FD1Eh:000Ch    P MOV CX, 0080
51EFh  32 db                FD1Eh:000Fh    P XOR BL, BL
51F1h  e8 f5 fe             FD1Fh:0001h    P CALL 50E9
51F4h  88 05                FD1Fh:0004h    P MOV BYTE [DI], AL
51F6h  02 d8                FD1Fh:0006h    P ADD BL, AL
51F8h  47                   FD1Fh:0008h    P INC DI
51F9h  e2 f6                FD1Fh:0009h    P LOOP 51F1
51FBh  e8 eb fe             FD1Fh:000Bh    P CALL 50E9
51FEh  02 d8                FD1Fh:000Eh    P ADD BL, AL
5200h  8a c3                FD20h:0000h    P MOV AL, BL
5202h  c3                   FD20h:0002h    P RETN
5203h  33 c0 c3 b0 30 b4 14 c3 b9 02 00 b8 ff ff c3 8b ? |3...0...........|
5213h  f2 b0 01                                        ? |...|
5216h  e8 b2 fe             FD21h:0006h    P CALL 50CB
5219h  b9 0c 00             FD21h:0009h    P MOV CX, 000C
521Ch  8a 04                FD21h:000Ch    P MOV AL, BYTE [SI]
521Eh  e8 aa fe             FD21h:000Eh    P CALL 50CB
5221h  46                   FD22h:0001h    P INC SI
5222h  e2 f8                FD22h:0002h    P LOOP 521C
5224h  e8 c2 fe             FD22h:0004h    P CALL 50E9
5227h  3c ff                FD22h:0007h    P CMP AL, FF
5229h  74 0d                FD22h:0009h    P JZ 5238
522Bh  b9 14 00             FD22h:000Bh    P MOV CX, 0014
522Eh  32 c0                FD22h:000Eh    P XOR AL, AL
5230h  88 04                FD23h:0000h    P MOV BYTE [SI], AL
5232h  46                   FD23h:0002h    P INC SI
5233h  e2 fb                FD23h:0003h    P LOOP 5230
5235h  33 c0                FD23h:0005h    P XOR AX, AX
5237h  c3                   FD23h:0007h    P RETN
5238h  b0 ff                FD23h:0008h    P MOV AL, FF
523Ah  32 e4                FD23h:000Ah    P XOR AH, AH
523Ch  c3                   FD23h:000Ch    P RETN
523Dh  b0 05                FD23h:000Dh    P MOV AL, 05
523Fh  e8 89 fe             FD23h:000Fh    P CALL 50CB
5242h  e8 a4 fe             FD24h:0002h    P CALL 50E9
5245h  32 e4                FD24h:0005h    P XOR AH, AH
5247h  c3                   FD24h:0007h    P RETN
5248h  26 c5 3e 39 00 b0 03 e8 79 fe e8 94 fe 3c 00 75 ? |&.>9....y....<.u|
5258h  0b e8 90 ff 0a c0 74 03 e9 7b fd c3 32 e4 c3 26 ? |......t..{..2..&|
5268h  89 16 39 00 c3 8b fa b0 02 e8 57 fe e8 72 fe 88 ? |..9.......W..r..|
5278h  45 21 e8 6c fe 88 45 22 32 c0 88 45 23 c3 c3 26 ? |E!.l..E"2..E#..&|
5288h  89 16 3b 00 c3                                  ? |..;..|
528Dh  8b f2                FD28h:000Dh    P MOV SI, DX
528Fh  26 a1 4c 00          FD28h:000Fh    P MOV AX, [ES:004C]
5293h  89 04                FD29h:0003h    P MOV WORD [SI], AX
5295h  03 44 02             FD29h:0005h    P ADD AX, WORD [SI+02]
5298h  06                   FD29h:0008h    P PUSH ES
5299h  50                   FD29h:0009h    P PUSH AX
529Ah  33 c0                FD29h:000Ah    P XOR AX, AX
529Ch  8e c0                FD29h:000Ch    P MOV ES, AX
529Eh  58                   FD29h:000Eh    P POP AX
529Fh  26 3b 06 00 03       FD29h:000Fh    P CMP AX, WORD [ES:0300]
52A4h  07                   FD2Ah:0004h    P POP ES
52A5h  73 07                FD2Ah:0005h    P JNC 52AE
52A7h  26 a3 4c 00          FD2Ah:0007h    P MOV [ES:004C], AX
52ABh  33 c0                FD2Ah:000Bh    P XOR AX, AX
52ADh  c3                   FD2Ah:000Dh    P RETN
52AEh  b0 ff                FD2Ah:000Eh    P MOV AL, FF
52B0h  32 e4                FD2Bh:0000h    P XOR AH, AH
52B2h  c3                   FD2Bh:0002h    P RETN
52B3h  b8 40 00 26 a3 4c 00 33 c0 c3                   ? |.@.&.L.3..|
52BDh  8c c0                FD2Bh:000Dh    P MOV AX, ES
52BFh  8e d8                FD2Bh:000Fh    P MOV DS, AX
52C1h  bf 4e 00             FD2Ch:0001h    P MOV DI, 004E
52C4h  b0 03                FD2Ch:0004h    P MOV AL, 03
52C6h  e8 02 fe             FD2Ch:0006h    P CALL 50CB
52C9h  e8 1d fe             FD2Ch:0009h    P CALL 50E9
52CCh  3c 00                FD2Ch:000Ch    P CMP AL, 00
52CEh  74 07                FD2Ch:000Eh    P JZ 52D7
52D0h  e9 18 fd             FD2Dh:0000h    P JMPN 4FEB
52D3h  8c c0 8e d8                                     ? |....|
52D7h  e8 12 ff             FD2Dh:0007h    P CALL 51EC
52DAh  0a c0                FD2Dh:000Ah    P OR AL, AL
52DCh  74 03                FD2Dh:000Ch    P JZ 52E1
52DEh  e9 fd fc             FD2Dh:000Eh    P JMPN 4FDE
52E1h  bf 4e 00             FD2Eh:0001h    P MOV DI, 004E
52E4h  33 c0                FD2Eh:0004h    P XOR AX, AX
52E6h  c6 06 4b 00 00       FD2Eh:0006h    P MOV BYTE [004B], 00
52EBh  03 45 01             FD2Eh:000Bh    P ADD AX, WORD [DI+01]
52EEh  fe 06 4b 00          FD2Eh:000Eh    P INC BYTE [004B]
52F2h  83 c7 09             FD2Fh:0002h    P ADD DI, +09
52F5h  80 3d 00             FD2Fh:0005h    P CMP BYTE [DI], 00
52F8h  75 f1                FD2Fh:0008h    P JNZ 52EB
52FAh  ba 46 00             FD2Fh:000Ah    P MOV DX, 0046
52FDh  8b da                FD2Fh:000Dh    P MOV BX, DX
52FFh  89 47 02             FD2Fh:000Fh    P MOV WORD [BX+02], AX
5302h  e8 88 ff             FD30h:0002h    P CALL 528D
5305h  0a c0                FD30h:0005h    P OR AL, AL
5307h  74 03                FD30h:0007h    P JZ 530C
5309h  e9 7e 01             FD30h:0009h    P JMPN 548A
530Ch  26 c5 3e 44 00       FD30h:000Ch    P LDS DI, WORD [ES:0044]
5311h  b0 03                FD31h:0001h    P MOV AL, 03
5313h  e8 b5 fd             FD31h:0003h    P CALL 50CB
5316h  e8 d0 fd             FD31h:0006h    P CALL 50E9
5319h  3c ff                FD31h:0009h    P CMP AL, FF
531Bh  75 03                FD31h:000Bh    P JNZ 5320
531Dh  e9 cb fc             FD31h:000Dh    P JMPN 4FEB
5320h  3c 01                FD32h:0000h    P CMP AL, 01
5322h  74 0a                FD32h:0002h    P JZ 532E
5324h  e8 c5 fe             FD32h:0004h    P CALL 51EC
5327h  0a c0                FD32h:0007h    P OR AL, AL
5329h  74 e6                FD32h:0009h    P JZ 5311
532Bh  e9 b0 fc             FD32h:000Bh    P JMPN 4FDE
532Eh  26 80 3e 4b 00 01    FD32h:000Eh    P CMP BYTE [ES:004B], 01
5334h  74 03                FD33h:0004h    P JZ 5339
5336h  e9 41 00             FD33h:0006h    P JMPN 537A
5339h  26 a1 46 00          FD33h:0009h    P MOV AX, [ES:0046]
533Dh  26 a3 35 00          FD33h:000Dh    P MOV [ES:0035], AX
5341h  26 c7 06 33 00 00 01 FD34h:0001h    P MOV WORD [ES:0033], 0100
5348h  26 a3 37 00          FD34h:0008h    P MOV [ES:0037], AX
534Ch  8e d8                FD34h:000Ch    P MOV DS, AX
534Eh  e8 49 01             FD34h:000Eh    P CALL 549A
5351h  26 8b 44 01          FD35h:0001h    P MOV AX, WORD [ES:SI+01]
5355h  89 05                FD35h:0005h    P MOV WORD [DI], AX
5357h  89 45 06             FD35h:0007h    P MOV WORD [DI+06], AX
535Ah  26 a1 46 00          FD35h:000Ah    P MOV AX, [ES:0046]
535Eh  89 45 03             FD35h:000Eh    P MOV WORD [DI+03], AX
5361h  89 45 09             FD36h:0001h    P MOV WORD [DI+09], AX
5364h  c6 45 05 01          FD36h:0004h    P MOV BYTE [DI+05], 01
5368h  c6 45 0b 01          FD36h:0008h    P MOV BYTE [DI+0B], 01
536Ch  e8 0b 01             FD36h:000Ch    P CALL 547A
536Fh  83 c7 06             FD36h:000Fh    P ADD DI, +06
5372h  e8 05 01             FD37h:0002h    P CALL 547A
5375h  26 a1 46 00          FD37h:0005h    P MOV AX, [ES:0046]
5379h  c3                   FD37h:0009h    P RETN
537Ah  be 4e 00             FD37h:000Ah    P MOV SI, 004E
537Dh  26 8a 04             FD37h:000Dh    P MOV AL, BYTE [ES:SI]
5380h  3c 01                FD38h:0000h    P CMP AL, 01
5382h  74 06                FD38h:0002h    P JZ 538A
5384h  83 c6 09             FD38h:0004h    P ADD SI, +09
5387h  e9 f0 ff             FD38h:0007h    P JMPN 537A
538Ah  26 a1 46 00          FD38h:000Ah    P MOV AX, [ES:0046]
538Eh  26 a3 35 00          FD38h:000Eh    P MOV [ES:0035], AX
5392h  26 c7 06 33 00 00 00 FD39h:0002h    P MOV WORD [ES:0033], 0000
5399h  26 8b 44 01          FD39h:0009h    P MOV AX, WORD [ES:SI+01]
539Dh  26 03 06 46 00       FD39h:000Dh    P ADD AX, WORD [ES:0046]
53A2h  a3 37 00             FD3Ah:0002h    P MOV [0037], AX
53A5h  8e d8                FD3Ah:0005h    P MOV DS, AX
53A7h  e8 f0 00             FD3Ah:0007h    P CALL 549A
53AAh  b2 01                FD3Ah:000Ah    P MOV DL, 01
53ACh  e8 94 00             FD3Ah:000Ch    P CALL 5443
53AFh  0a c0                FD3Ah:000Fh    P OR AL, AL
53B1h  74 03                FD3Bh:0001h    P JZ 53B6
53B3h  e9 1b fc             FD3Bh:0003h    P JMPN 4FD1
53B6h  26 8b 44 01          FD3Bh:0006h    P MOV AX, WORD [ES:SI+01]
53BAh  89 05                FD3Bh:000Ah    P MOV WORD [DI], AX
53BCh  e8 bb 00             FD3Bh:000Ch    P CALL 547A
53BFh  26 a1 46 00          FD3Bh:000Fh    P MOV AX, [ES:0046]
53C3h  89 45 03             FD3Ch:0003h    P MOV WORD [DI+03], AX
53C6h  b2 02                FD3Ch:0006h    P MOV DL, 02
53C8h  e8 78 00             FD3Ch:0008h    P CALL 5443
53CBh  0a c0                FD3Ch:000Bh    P OR AL, AL
53CDh  74 03                FD3Ch:000Dh    P JZ 53D2
53CFh  e9 ff fb             FD3Ch:000Fh    P JMPN 4FD1
53D2h  26 8b 44 01          FD3Dh:0002h    P MOV AX, WORD [ES:SI+01]
53D6h  26 a3 3f 00          FD3Dh:0006h    P MOV [ES:003F], AX
53DAh  bf 06 00             FD3Dh:000Ah    P MOV DI, 0006
53DDh  89 05                FD3Dh:000Dh    P MOV WORD [DI], AX
53DFh  e8 98 00             FD3Dh:000Fh    P CALL 547A
53E2h  8c d8                FD3Eh:0002h    P MOV AX, DS
53E4h  89 45 03             FD3Eh:0004h    P MOV WORD [DI+03], AX
53E7h  26 80 3e 4b 00 02    FD3Eh:0007h    P CMP BYTE [ES:004B], 02
53EDh  75 03                FD3Eh:000Dh    P JNZ 53F2
53EFh  8c d8                FD3Eh:000Fh    P MOV AX, DS
53F1h  c3                   FD3Fh:0001h    P RETN
53F2h  26 fe 0e 4b 00       FD3Fh:0002h    P DEC BYTE [ES:004B]
53F7h  26 fe 0e 4b 00       FD3Fh:0007h    P DEC BYTE [ES:004B]
53FCh  8c d8                FD3Fh:000Ch    P MOV AX, DS
53FEh  26 03 06 3f 00       FD3Fh:000Eh    P ADD AX, WORD [ES:003F]
5403h  26 a3 3f 00          FD40h:0003h    P MOV [ES:003F], AX
5407h  b2 03                FD40h:0007h    P MOV DL, 03
5409h  26 88 16 41 00       FD40h:0009h    P MOV BYTE [ES:0041], DL
540Eh  bf 12 00             FD40h:000Eh    P MOV DI, 0012
5411h  26 c6 06 42 00 06    FD41h:0001h    P MOV BYTE [ES:0042], 06
5417h  e8 29 00             FD41h:0007h    P CALL 5443
541Ah  0a c0                FD41h:000Ah    P OR AL, AL
541Ch  75 0a                FD41h:000Ch    P JNZ 5428
541Eh  e8 41 00             FD41h:000Eh    P CALL 5462
5421h  26 fe 0e 4b 00       FD42h:0001h    P DEC BYTE [ES:004B]
5426h  74 18                FD42h:0006h    P JZ 5440
5428h  26 fe 0e 42 00       FD42h:0008h    P DEC BYTE [ES:0042]
542Dh  74 06                FD42h:000Dh    P JZ 5435
542Fh  83 c7 06             FD42h:000Fh    P ADD DI, +06
5432h  e9 e2 ff             FD43h:0002h    P JMPN 5417
5435h  26 a0 4b 00          FD43h:0005h    P MOV AL, [ES:004B]
5439h  0a c0                FD43h:0009h    P OR AL, AL
543Bh  74 03                FD43h:000Bh    P JZ 5440
543Dh  e9 91 fb             FD43h:000Dh    P JMPN 4FD1
5440h  8c d8                FD44h:0000h    P MOV AX, DS
5442h  c3                   FD44h:0002h    P RETN
5443h  32 f6                FD44h:0003h    P XOR DH, DH
5445h  be 4e 00             FD44h:0005h    P MOV SI, 004E
5448h  26 8a 04             FD44h:0008h    P MOV AL, BYTE [ES:SI]
544Bh  3a c2                FD44h:000Bh    P CMP AL, DL
544Dh  74 10                FD44h:000Dh    P JZ 545F
544Fh  fe c6                FD44h:000Fh    P INC DH
5451h  80 fe 09             FD45h:0001h    P CMP DH, 09
5454h  74 06                FD45h:0004h    P JZ 545C
5456h  83 c6 09             FD45h:0006h    P ADD SI, +09
5459h  e9 ec ff             FD45h:0009h    P JMPN 5448
545Ch  b0 ff                FD45h:000Ch    P MOV AL, FF
545Eh  c3                   FD45h:000Eh    P RETN
545Fh  32 c0                FD45h:000Fh    P XOR AL, AL
5461h  c3                   FD46h:0001h    P RETN
5462h  26 8b 44 01          FD46h:0002h    P MOV AX, WORD [ES:SI+01]
5466h  89 05                FD46h:0006h    P MOV WORD [DI], AX
5468h  e8 0f 00             FD46h:0008h    P CALL 547A
546Bh  26 8b 1e 3f 00       FD46h:000Bh    P MOV BX, WORD [ES:003F]
5470h  89 5d 03             FD47h:0000h    P MOV WORD [DI+03], BX
5473h  03 c3                FD47h:0003h    P ADD AX, BX
5475h  26 a3 3f 00          FD47h:0005h    P MOV [ES:003F], AX
5479h  c3                   FD47h:0009h    P RETN
547Ah  51                   FD47h:000Ah    P PUSH CX
547Bh  f8                   FD47h:000Bh    P CLC
547Ch  b9 04 00             FD47h:000Ch    P MOV CX, 0004
547Fh  d1 25                FD47h:000Fh    P SHL WORD [DI], 1
5481h  d0 65 02             FD48h:0001h    P SHL BYTE [DI+02], 1
5484h  e2 f9                FD48h:0004h    P LOOP 547F
5486h  ff 0d                FD48h:0006h    P DEC WORD [DI]
5488h  59                   FD48h:0008h    P POP CX
5489h  c3                   FD48h:0009h    P RETN
548Ah  b8 ff ff             FD48h:000Ah    P MOV AX, FFFF
548Dh  b9 12 00             FD48h:000Dh    P MOV CX, 0012
5490h  c3                   FD49h:0000h    P RETN
5491h  b9 0b 00             FD49h:0001h    P MOV CX, 000B
5494h  b0 20                FD49h:0004h    P MOV AL, 20
5496h  fc                   FD49h:0006h    P CLD
5497h  f3 aa                FD49h:0007h    P REP STOSB
5499h  c3                   FD49h:0009h    P RETN
549Ah  06                   FD49h:000Ah    P PUSH ES
549Bh  8c d8                FD49h:000Bh    P MOV AX, DS
549Dh  8e c0                FD49h:000Dh    P MOV ES, AX
549Fh  bf 00 00             FD49h:000Fh    P MOV DI, 0000
54A2h  b9 80 00             FD4Ah:0002h    P MOV CX, 0080
54A5h  33 c0                FD4Ah:0005h    P XOR AX, AX
54A7h  fc                   FD4Ah:0007h    P CLD
54A8h  f3 ab                FD4Ah:0008h    P REP STOSW
54AAh  bf 5d 00             FD4Ah:000Ah    P MOV DI, 005D
54ADh  e8 e1 ff             FD4Ah:000Dh    P CALL 5491
54B0h  bf 6d 00             FD4Bh:0000h    P MOV DI, 006D
54B3h  e8 db ff             FD4Bh:0003h    P CALL 5491
54B6h  07                   FD4Bh:0006h    P POP ES
54B7h  be 4e 00             FD4Bh:0007h    P MOV SI, 004E
54BAh  bf 00 00             FD4Bh:000Ah    P MOV DI, 0000
54BDh  c3                   FD4Bh:000Dh    P RETN
54BEh  e8 4d 02             FD4Bh:000Eh    P CALL 570E
54C1h  72 59                FD4Ch:0001h    P JC 551C
54C3h  81 3e 04 00 00 02    FD4Ch:0003h    P CMP WORD [0004], 0200
54C9h  75 03                FD4Ch:0009h    P JNZ 54CE
54CBh  e9 44 0a             FD4Ch:000Bh    P JMPN 5F12
54CEh  e8 a2 09             FD4Ch:000Eh    P CALL 5E73
54D1h  73 03                FD4Dh:0001h    P JNC 54D6
54D3h  e9 56 00             FD4Dh:0003h    P JMPN 552C
54D6h  a1 f2 00             FD4Dh:0006h    P MOV AX, [00F2]
54D9h  8b 1e f4 00          FD4Dh:0009h    P MOV BX, WORD [00F4]
54DDh  e8 73 08             FD4Dh:000Dh    P CALL 5D53
54E0h  26 8b 1e 6d 00       FD4Eh:0000h    P MOV BX, WORD [ES:006D]
54E5h  26 2b 1e 6b 00       FD4Eh:0005h    P SUB BX, WORD [ES:006B]
54EAh  53                   FD4Eh:000Ah    P PUSH BX
54EBh  b0 9c                FD4Eh:000Bh    P MOV AL, 9C
54EDh  e8 b2 03             FD4Eh:000Dh    P CALL 58A2
54F0h  5b                   FD4Fh:0000h    P POP BX
54F1h  72 29                FD4Fh:0001h    P JC 551C
54F3h  01 1e 1c 00          FD4Fh:0003h    P ADD WORD [001C], BX
54F7h  c6 06 02 00 01       FD4Fh:0007h    P MOV BYTE [0002], 01
54FCh  26 8b 1e 6d 00       FD4Fh:000Ch    P MOV BX, WORD [ES:006D]
5501h  b0 9e                FD50h:0001h    P MOV AL, 9E
5503h  e8 9c 03             FD50h:0003h    P CALL 58A2
5506h  72 14                FD50h:0006h    P JC 551C
5508h  bb 33 00             FD50h:0008h    P MOV BX, 0033
550Bh  a1 f6 00             FD50h:000Bh    P MOV AX, [00F6]
550Eh  89 07                FD50h:000Eh    P MOV WORD [BX], AX
5510h  a1 f2 00             FD51h:0000h    P MOV AX, [00F2]
5513h  89 47 02             FD51h:0003h    P MOV WORD [BX+02], AX
5516h  c6 06 2c 00 ff       FD51h:0006h    P MOV BYTE [002C], FF
551Bh  c3                   FD51h:000Bh    P RETN
551Ch  1e                   FD51h:000Ch    P PUSH DS
551Dh  33 d2                FD51h:000Dh    P XOR DX, DX
551Fh  8e da                FD51h:000Fh    P MOV DS, DX
5521h  e8 d0 e3             FD52h:0001h    P CALL 38F4
5524h  1f                   FD52h:0004h    P POP DS
5525h  e8 17 00             FD52h:0005h    P CALL 553F
5528h  e8 17 03             FD52h:0008h    P CALL 5842
552Bh  c3                   FD52h:000Bh    P RETN
552Ch  b8 01 30             FD52h:000Ch    P MOV AX, 3001
552Fh  e8 0c c4             FD52h:000Fh    P CALL 193E
5532h  b8 12 0e             FD53h:0002h    P MOV AX, 0E12
5535h  b9 16 00             FD53h:0005h    P MOV CX, 0016
5538h  e8 1e c5             FD53h:0008h    P CALL 1A59
553Bh  e8 04 03             FD53h:000Bh    P CALL 5842
553Eh  c3                   FD53h:000Eh    P RETN
553Fh  b8 00 30             FD53h:000Fh    P MOV AX, 3000
5542h  e8 f9 c3             FD54h:0002h    P CALL 193E
5545h  b8 92 06             FD54h:0005h    P MOV AX, 0692
5548h  b9 07 00             FD54h:0008h    P MOV CX, 0007
554Bh  e8 0b c5             FD54h:000Bh    P CALL 1A59
554Eh  26 a0 20 01          FD54h:000Eh    P MOV AL, [ES:0120]
5552h  32 e4                FD55h:0002h    P XOR AH, AH
5554h  e8 e1 c4             FD55h:0004h    P CALL 1A38
5557h  c3                   FD55h:0007h    P RETN
5558h  b8 01 30             FD55h:0008h    P MOV AX, 3001
555Bh  e8 e0 c3             FD55h:000Bh    P CALL 193E
555Eh  b8 f0 0d             FD55h:000Eh    P MOV AX, 0DF0
5561h  b9 13 00             FD56h:0001h    P MOV CX, 0013
5564h  e8 f2 c4             FD56h:0004h    P CALL 1A59
5567h  c3                   FD56h:0007h    P RETN
5568h  fb                   FD56h:0008h    P STI
5569h  e8 d5 03             FD56h:0009h    P CALL 5941
556Ch  72 46                FD56h:000Ch    P JC 55B4
556Eh  e8 02 09             FD56h:000Eh    P CALL 5E73
5571h  72 4e                FD57h:0001h    P JC 55C1
5573h  8b 1e f4 00          FD57h:0003h    P MOV BX, WORD [00F4]
5577h  a1 f2 00             FD57h:0007h    P MOV AX, [00F2]
557Ah  e8 d6 07             FD57h:000Ah    P CALL 5D53
557Dh  b8 10 00             FD57h:000Dh    P MOV AX, 0010
5580h  b9 00 3c             FD58h:0000h    P MOV CX, 3C00
5583h  e8 59 07             FD58h:0003h    P CALL 5CDF
5586h  bf 08 00             FD58h:0006h    P MOV DI, 0008
5589h  b0 00                FD58h:0009h    P MOV AL, 00
558Bh  88 45 01             FD58h:000Bh    P MOV BYTE [DI+01], AL
558Eh  88 45 02             FD58h:000Eh    P MOV BYTE [DI+02], AL
5591h  fe c0                FD59h:0001h    P INC AL
5593h  88 45 03             FD59h:0003h    P MOV BYTE [DI+03], AL
5596h  b0 1e                FD59h:0006h    P MOV AL, 1E
5598h  88 45 04             FD59h:0008h    P MOV BYTE [DI+04], AL
559Bh  e8 b5 05             FD59h:000Bh    P CALL 5B53
559Eh  72 14                FD59h:000Eh    P JC 55B4
55A0h  bb 33 00             FD5Ah:0000h    P MOV BX, 0033
55A3h  a1 f6 00             FD5Ah:0003h    P MOV AX, [00F6]
55A6h  89 07                FD5Ah:0006h    P MOV WORD [BX], AX
55A8h  a1 f2 00             FD5Ah:0008h    P MOV AX, [00F2]
55ABh  89 47 02             FD5Ah:000Bh    P MOV WORD [BX+02], AX
55AEh  c6 06 2c 00 ff       FD5Ah:000Eh    P MOV BYTE [002C], FF
55B3h  c3                   FD5Bh:0003h    P RETN
55B4h  1e                   FD5Bh:0004h    P PUSH DS
55B5h  33 d2                FD5Bh:0005h    P XOR DX, DX
55B7h  8e da                FD5Bh:0007h    P MOV DS, DX
55B9h  e8 a4 e4             FD5Bh:0009h    P CALL 3A60
55BCh  1f                   FD5Bh:000Ch    P POP DS
55BDh  e8 7f ff             FD5Bh:000Dh    P CALL 553F
55C0h  c3                   FD5Ch:0000h    P RETN
55C1h  b8 01 30             FD5Ch:0001h    P MOV AX, 3001
55C4h  e8 77 c3             FD5Ch:0004h    P CALL 193E
55C7h  b8 28 0e             FD5Ch:0007h    P MOV AX, 0E28
55CAh  b9 12 00             FD5Ch:000Ah    P MOV CX, 0012
55CDh  e8 89 c4             FD5Ch:000Dh    P CALL 1A59
55D0h  c3                   FD5Dh:0000h    P RETN
55D1h  24 df                FD5Dh:0001h    P AND AL, DF
55D3h  3c 41                FD5Dh:0003h    P CMP AL, 41
55D5h  72 28                FD5Dh:0005h    P JC 55FF
55D7h  3c 45                FD5Dh:0007h    P CMP AL, 45
55D9h  77 04                FD5Dh:0009h    P JA 55DF
55DBh  2c 41                FD5Dh:000Bh    P SUB AL, 41
55DDh  f8                   FD5Dh:000Dh    P CLC
55DEh  c3                   FD5Dh:000Eh    P RETN
55DFh  3c 50                FD5Dh:000Fh    P CMP AL, 50
55E1h  75 04                FD5Eh:0001h    P JNZ 55E7
55E3h  f8                   FD5Eh:0003h    P CLC
55E4h  b0 05                FD5Eh:0004h    P MOV AL, 05
55E6h  c3                   FD5Eh:0006h    P RETN
55E7h  3c 4e                FD5Eh:0007h    P CMP AL, 4E
55E9h  75 04                FD5Eh:0009h    P JNZ 55EF
55EBh  f8                   FD5Eh:000Bh    P CLC
55ECh  b0 06                FD5Eh:000Ch    P MOV AL, 06
55EEh  c3                   FD5Eh:000Eh    P RETN
55EFh  3c 4b                FD5Eh:000Fh    P CMP AL, 4B
55F1h  75 04                FD5Fh:0001h    P JNZ 55F7
55F3h  f8                   FD5Fh:0003h    P CLC
55F4h  b0 07                FD5Fh:0004h    P MOV AL, 07
55F6h  c3                   FD5Fh:0006h    P RETN
55F7h  3c 51                FD5Fh:0007h    P CMP AL, 51
55F9h  75 04                FD5Fh:0009h    P JNZ 55FF
55FBh  f8                   FD5Fh:000Bh    P CLC
55FCh  b0 08                FD5Fh:000Ch    P MOV AL, 08
55FEh  c3                   FD5Fh:000Eh    P RETN
55FFh  f9                   FD5Fh:000Fh    P STC
5600h  c3                   FD60h:0000h    P RETN
5601h  50                   FD60h:0001h    P PUSH AX
5602h  56                   FD60h:0002h    P PUSH SI
5603h  51                   FD60h:0003h    P PUSH CX
5604h  53                   FD60h:0004h    P PUSH BX
5605h  fa                   FD60h:0005h    P CLI
5606h  c6 06 07 00 00       FD60h:0006h    P MOV BYTE [0007], 00
560Bh  fc                   FD60h:000Bh    P CLD
560Ch  bf 88 00             FD60h:000Ch    P MOV DI, 0088
560Fh  b8 33 44             FD60h:000Fh    P MOV AX, 4433

; --- [UKLAR] 5610h-561Fh  (fysisk FD610h-FD61Fh, 16 B)  nået R=0 P=8  MOV=42% CTRL=4% DB=0% 1B=54% sjelden=0% FF=2% top=17% dist=75% ascii=21% memMOV=18% avgL=1.9 R=0% n=26 [statistik over 5600h-562Fh] ---
5612h  ab                   FD61h:0002h    P ? STOSW
5613h  8c c8                FD61h:0003h    P ? MOV AX, CS
5615h  ab                   FD61h:0005h    P ? STOSW
5616h  ba 02 00             FD61h:0006h    P ? MOV DX, 0002
5619h  b0 e9                FD61h:0009h    P ? MOV AL, E9
561Bh  ee                   FD61h:000Bh    P ? OUT DX, AL
561Ch  ba 22 ff             FD61h:000Ch    P ? MOV DX, FF22
561Fh  b8 00 80             FD61h:000Fh    P ? MOV AX, 8000

; --- [KODE] 5620h-562Fh  (fysisk FD620h-FD62Fh, 16 B)  nået R=0 P=8  MOV=43% CTRL=0% DB=0% 1B=35% sjelden=0% FF=2% top=15% dist=75% ascii=25% memMOV=30% avgL=2.0 R=0% n=23 [statistik over 5610h-563Fh] ---
5622h  ef                   FD62h:0002h    P OUT DX, AX
5623h  fb                   FD62h:0003h    P STI
5624h  be 2d 00             FD62h:0004h    P MOV SI, 002D
5627h  56                   FD62h:0007h    P PUSH SI
5628h  b9 05 00             FD62h:0008h    P MOV CX, 0005
562Bh  c6 04 00             FD62h:000Bh    P MOV BYTE [SI], 00
562Eh  46                   FD62h:000Eh    P INC SI
562Fh  e2 fa                FD62h:000Fh    P LOOP 562B

; --- [UKLAR] 5630h-563Fh  (fysisk FD630h-FD63Fh, 16 B)  nået R=0 P=7  MOV=42% CTRL=0% DB=0% 1B=26% sjelden=0% FF=0% top=19% dist=62% ascii=25% memMOV=75% avgL=2.4 R=0% n=19 [statistik over 5620h-564Fh] ---
5631h  5e                   FD63h:0001h    P ? POP SI
5632h  26 a0 63 00          FD63h:0002h    P ? MOV AL, [ES:0063]
5636h  3c 00                FD63h:0006h    P ? CMP AL, 00
5638h  74 0b                FD63h:0008h    P ? JZ 5645
563Ah  fe c8                FD63h:000Ah    P ? DEC AL
563Ch  c6 04 01             FD63h:000Ch    P ? MOV BYTE [SI], 01
563Fh  74 04                FD63h:000Fh    P ? JZ 5645

; --- [KODE] 5640h-567Fh  (fysisk FD640h-FD67Fh, 64 B)  nået R=0 P=27  MOV=44% CTRL=0% DB=0% 1B=6% sjelden=0% FF=0% top=17% dist=60% ascii=29% memMOV=100% avgL=2.9 R=0% n=16 [statistik over 5630h-565Fh] ---
5641h  c6 44 01 01          FD64h:0001h    P MOV BYTE [SI+01], 01
5645h  c6 06 f1 00 00       FD64h:0005h    P MOV BYTE [00F1], 00
564Ah  26 a0 64 00          FD64h:000Ah    P MOV AL, [ES:0064]
564Eh  0a c0                FD64h:000Eh    P OR AL, AL
5650h  75 03                FD65h:0000h    P JNZ 5655
5652h  e9 ae 00             FD65h:0002h    P JMPN 5703
5655h  26 8a 16 63 00       FD65h:0005h    P MOV DL, BYTE [ES:0063]
565Ah  88 16 32 00          FD65h:000Ah    P MOV BYTE [0032], DL
565Eh  32 f6                FD65h:000Eh    P XOR DH, DH
5660h  bf 13 00             FD66h:0000h    P MOV DI, 0013
5663h  bb 0e 00             FD66h:0003h    P MOV BX, 000E
5666h  03 f2                FD66h:0006h    P ADD SI, DX
5668h  03 fa                FD66h:0008h    P ADD DI, DX
566Ah  03 da                FD66h:000Ah    P ADD BX, DX
566Ch  a8 01                FD66h:000Ch    P TEST AL, 01
566Eh  74 04                FD66h:000Eh    P JZ 5674
5670h  b4 01                FD67h:0000h    P MOV AH, 01
5672h  eb 06                FD67h:0002h    P JMPS 567A
5674h  a8 02                FD67h:0004h    P TEST AL, 02
5676h  74 11                FD67h:0006h    P JZ 5689
5678h  b4 02                FD67h:0008h    P MOV AH, 02
567Ah  88 25                FD67h:000Ah    P MOV BYTE [DI], AH
567Ch  c6 07 00             FD67h:000Ch    P MOV BYTE [BX], 00
567Fh  c6 04 10             FD67h:000Fh    P MOV BYTE [SI], 10

; --- [UKLAR] 5680h-568Fh  (fysisk FD680h-FD68Fh, 16 B)  nået R=0 P=8  MOV=36% CTRL=0% DB=0% 1B=28% sjelden=0% FF=0% top=8% dist=54% ascii=29% memMOV=56% avgL=1.9 R=0% n=25 [statistik over 5670h-569Fh] ---
5682h  46                   FD68h:0002h    P ? INC SI
5683h  43                   FD68h:0003h    P ? INC BX
5684h  47                   FD68h:0004h    P ? INC DI
5685h  fe 06 32 00          FD68h:0005h    P ? INC BYTE [0032]
5689h  a8 04                FD68h:0009h    P ? TEST AL, 04
568Bh  74 04                FD68h:000Bh    P ? JZ 5691
568Dh  b4 04                FD68h:000Dh    P ? MOV AH, 04
568Fh  eb 06                FD68h:000Fh    P ? JMPS 5697

; --- [KODE] 5690h-56BFh  (fysisk FD690h-FD6BFh, 48 B)  nået R=0 P=28  MOV=25% CTRL=8% DB=0% 1B=38% sjelden=0% FF=0% top=10% dist=71% ascii=35% memMOV=33% avgL=1.9 R=0% n=24 [statistik over 5680h-56AFh] ---
5691h  a8 08                FD69h:0001h    P TEST AL, 08
5693h  74 58                FD69h:0003h    P JZ 56ED
5695h  b4 08                FD69h:0005h    P MOV AH, 08
5697h  c6 07 00             FD69h:0007h    P MOV BYTE [BX], 00
569Ah  88 25                FD69h:000Ah    P MOV BYTE [DI], AH
569Ch  53                   FD69h:000Ch    P PUSH BX
569Dh  57                   FD69h:000Dh    P PUSH DI
569Eh  56                   FD69h:000Eh    P PUSH SI
569Fh  50                   FD69h:000Fh    P PUSH AX
56A0h  b9 0f 00             FD6Ah:0000h    P MOV CX, 000F
56A3h  51                   FD6Ah:0003h    P PUSH CX
56A4h  e8 4c 03             FD6Ah:0004h    P CALL 59F3
56A7h  bf 08 00             FD6Ah:0007h    P MOV DI, 0008
56AAh  e8 60 04             FD6Ah:000Ah    P CALL 5B0D
56ADh  59                   FD6Ah:000Dh    P POP CX
56AEh  73 02                FD6Ah:000Eh    P JNC 56B2
56B0h  e2 f1                FD6Bh:0000h    P LOOP 56A3
56B2h  58                   FD6Bh:0002h    P POP AX
56B3h  5e                   FD6Bh:0003h    P POP SI
56B4h  5f                   FD6Bh:0004h    P POP DI
56B5h  5b                   FD6Bh:0005h    P POP BX
56B6h  72 0a                FD6Bh:0006h    P JC 56C2
56B8h  c6 04 10             FD6Bh:0008h    P MOV BYTE [SI], 10
56BBh  46                   FD6Bh:000Bh    P INC SI
56BCh  47                   FD6Bh:000Ch    P INC DI
56BDh  43                   FD6Bh:000Dh    P INC BX
56BEh  fe 06 32 00          FD6Bh:000Eh    P INC BYTE [0032]

; --- [UKLAR] 56C0h-56DFh  (fysisk FD6C0h-FD6DFh, 32 B)  nået R=0 P=17  MOV=18% CTRL=7% DB=0% 1B=57% sjelden=0% FF=0% top=6% dist=77% ascii=46% memMOV=60% avgL=1.7 R=0% n=28 [statistik over 56B0h-56DFh] ---
56C2h  c6 07 01             FD6Ch:0002h    P ? MOV BYTE [BX], 01
56C5h  88 25                FD6Ch:0005h    P ? MOV BYTE [DI], AH
56C7h  53                   FD6Ch:0007h    P ? PUSH BX
56C8h  57                   FD6Ch:0008h    P ? PUSH DI
56C9h  56                   FD6Ch:0009h    P ? PUSH SI
56CAh  50                   FD6Ch:000Ah    P ? PUSH AX
56CBh  b9 0a 00             FD6Ch:000Bh    P ? MOV CX, 000A
56CEh  51                   FD6Ch:000Eh    P ? PUSH CX
56CFh  e8 21 03             FD6Ch:000Fh    P ? CALL 59F3
56D2h  bf 08 00             FD6Dh:0002h    P ? MOV DI, 0008
56D5h  e8 35 04             FD6Dh:0005h    P ? CALL 5B0D
56D8h  59                   FD6Dh:0008h    P ? POP CX
56D9h  73 02                FD6Dh:0009h    P ? JNC 56DD
56DBh  e2 f1                FD6Dh:000Bh    P ? LOOP 56CE
56DDh  58                   FD6Dh:000Dh    P ? POP AX
56DEh  5e                   FD6Dh:000Eh    P ? POP SI
56DFh  5f                   FD6Dh:000Fh    P ? POP DI

; --- [KODE] 56E0h-58EFh  (fysisk FD6E0h-FD8EFh, 528 B)  nået R=0 P=248  MOV=25% CTRL=4% DB=0% 1B=33% sjelden=0% FF=0% top=6% dist=73% ascii=38% memMOV=50% avgL=1.9 R=0% n=24 [statistik over 56D0h-56FFh] ---
56E0h  5b                   FD6Eh:0000h    P POP BX
56E1h  72 0a                FD6Eh:0001h    P JC 56ED
56E3h  c6 04 10             FD6Eh:0003h    P MOV BYTE [SI], 10
56E6h  46                   FD6Eh:0006h    P INC SI
56E7h  47                   FD6Eh:0007h    P INC DI
56E8h  43                   FD6Eh:0008h    P INC BX
56E9h  fe 06 32 00          FD6Eh:0009h    P INC BYTE [0032]
56EDh  a8 10                FD6Eh:000Dh    P TEST AL, 10
56EFh  74 04                FD6Eh:000Fh    P JZ 56F5
56F1h  b4 10                FD6Fh:0001h    P MOV AH, 10
56F3h  eb 06                FD6Fh:0003h    P JMPS 56FB
56F5h  a8 20                FD6Fh:0005h    P TEST AL, 20
56F7h  74 0a                FD6Fh:0007h    P JZ 5703
56F9h  b4 20                FD6Fh:0009h    P MOV AH, 20
56FBh  88 25                FD6Fh:000Bh    P MOV BYTE [DI], AH
56FDh  c6 07 00             FD6Fh:000Dh    P MOV BYTE [BX], 00
5700h  c6 04 10             FD70h:0000h    P MOV BYTE [SI], 10
5703h  fa                   FD70h:0003h    P CLI
5704h  5b                   FD70h:0004h    P POP BX
5705h  59                   FD70h:0005h    P POP CX
5706h  5e                   FD70h:0006h    P POP SI
5707h  58                   FD70h:0007h    P POP AX
5708h  c3                   FD70h:0008h    P RETN
5709h  0c 0a                FD70h:0009h    P OR AL, 0A
570Bh  e6 76                FD70h:000Bh    P OUT 76, AL
570Dh  c3                   FD70h:000Dh    P RETN
570Eh  b0 00                FD70h:000Eh    P MOV AL, 00
5710h  e8 f6 ff             FD71h:0000h    P CALL 5709
5713h  c6 06 00 00 00       FD71h:0003h    P MOV BYTE [0000], 00
5718h  c6 06 02 00 01       FD71h:0008h    P MOV BYTE [0002], 01
571Dh  c6 06 01 00 00       FD71h:000Dh    P MOV BYTE [0001], 00
5722h  c7 06 1f 00 c6 ff    FD72h:0002h    P MOV WORD [001F], FFC6
5728h  c7 06 21 00 c4 ff    FD72h:0008h    P MOV WORD [0021], FFC4
572Eh  c7 06 23 00 c2 ff    FD72h:000Eh    P MOV WORD [0023], FFC2
5734h  c7 06 25 00 c0 ff    FD73h:0004h    P MOV WORD [0025], FFC0
573Ah  c7 06 27 00 c8 ff    FD73h:000Ah    P MOV WORD [0027], FFC8
5740h  c7 06 29 00 ca ff    FD74h:0000h    P MOV WORD [0029], FFCA
5746h  b4 05                FD74h:0006h    P MOV AH, 05
5748h  e8 fb 05             FD74h:0008h    P CALL 5D46
574Bh  ba 10 02             FD74h:000Bh    P MOV DX, 0210
574Eh  b0 42                FD74h:000Eh    P MOV AL, 42
5750h  80 3e 32 00 00       FD75h:0000h    P CMP BYTE [0032], 00
5755h  74 02                FD75h:0005h    P JZ 5759
5757h  b0 45                FD75h:0007h    P MOV AL, 45
5759h  ee                   FD75h:0009h    P OUT DX, AL
575Ah  b0 01                FD75h:000Ah    P MOV AL, 01
575Ch  e8 92 00             FD75h:000Ch    P CALL 57F1
575Fh  ba 00 02             FD75h:000Fh    P MOV DX, 0200
5762h  ec                   FD76h:0002h    P IN AL, DX
5763h  24 80                FD76h:0003h    P AND AL, 80
5765h  74 1a                FD76h:0005h    P JZ 5781
5767h  b8 01 30             FD76h:0007h    P MOV AX, 3001
576Ah  e8 d1 c1             FD76h:000Ah    P CALL 193E
576Dh  b8 03 0e             FD76h:000Dh    P MOV AX, 0E03
5770h  b9 0f 00             FD77h:0000h    P MOV CX, 000F
5773h  e8 e3 c2             FD77h:0003h    P CALL 1A59
5776h  ba 00 02             FD77h:0006h    P MOV DX, 0200
5779h  ec                   FD77h:0009h    P IN AL, DX
577Ah  24 80                FD77h:000Ah    P AND AL, 80
577Ch  75 fb                FD77h:000Ch    P JNZ 5779
577Eh  e8 22 07             FD77h:000Eh    P CALL 5EA3
5781h  e8 c5 00             FD78h:0001h    P CALL 5849
5784h  72 62                FD78h:0004h    P JC 57E8
5786h  b0 03                FD78h:0006h    P MOV AL, 03
5788h  50                   FD78h:0008h    P PUSH AX
5789h  e8 78 00             FD78h:0009h    P CALL 5804
578Ch  72 29                FD78h:000Ch    P JC 57B7
578Eh  a3 04 00             FD78h:000Eh    P MOV [0004], AX
5791h  3d 00 02             FD79h:0001h    P CMP AX, 0200
5794h  74 58                FD79h:0004h    P JZ 57EE
5796h  8c d8                FD79h:0006h    P MOV AX, DS
5798h  bb ce 00             FD79h:0008h    P MOV BX, 00CE
579Bh  e8 b5 05             FD79h:000Bh    P CALL 5D53
579Eh  8b 1e 04 00          FD79h:000Eh    P MOV BX, WORD [0004]
57A2h  b0 8c                FD7Ah:0002h    P MOV AL, 8C
57A4h  e8 fb 00             FD7Ah:0004h    P CALL 58A2
57A7h  58                   FD7Ah:0007h    P POP AX
57A8h  73 10                FD7Ah:0008h    P JNC 57BA
57AAh  fe c8                FD7Ah:000Ah    P DEC AL
57ACh  74 09                FD7Ah:000Ch    P JZ 57B7
57AEh  50                   FD7Ah:000Eh    P PUSH AX
57AFh  b0 0a                FD7Ah:000Fh    P MOV AL, 0A
57B1h  e8 3d 00             FD7Bh:0001h    P CALL 57F1
57B4h  58                   FD7Bh:0004h    P POP AX
57B5h  eb d1                FD7Bh:0005h    P JMPS 5788
57B7h  f9                   FD7Bh:0007h    P STC
57B8h  eb 2e                FD7Bh:0008h    P JMPS 57E8
57BAh  e8 b3 04             FD7Bh:000Ah    P CALL 5C70
57BDh  a1 ed 00             FD7Bh:000Dh    P MOV AX, [00ED]
57C0h  d1 e8                FD7Ch:0000h    P SHR AX, 1
57C2h  26 a3 75 00          FD7Ch:0002h    P MOV [ES:0075], AX
57C6h  26 a1 6d 00          FD7Ch:0006h    P MOV AX, [ES:006D]
57CAh  50                   FD7Ch:000Ah    P PUSH AX
57CBh  b9 02 00             FD7Ch:000Bh    P MOV CX, 0002
57CEh  f7 e1                FD7Ch:000Eh    P MUL CX
57D0h  33 d2                FD7Dh:0000h    P XOR DX, DX
57D2h  26 f7 36 7a 00       FD7Dh:0002h    P DIV WORD [ES:007A]
57D7h  26 a3 7c 00          FD7Dh:0007h    P MOV [ES:007C], AX
57DBh  58                   FD7Dh:000Bh    P POP AX
57DCh  33 d2                FD7Dh:000Ch    P XOR DX, DX
57DEh  26 f7 36 7a 00       FD7Dh:000Eh    P DIV WORD [ES:007A]
57E3h  26 a3 80 00          FD7Eh:0003h    P MOV [ES:0080], AX
57E7h  f8                   FD7Eh:0007h    P CLC
57E8h  c6 06 02 00 02       FD7Eh:0008h    P MOV BYTE [0002], 02
57EDh  c3                   FD7Eh:000Dh    P RETN
57EEh  58                   FD7Eh:000Eh    P POP AX
57EFh  f8                   FD7Eh:000Fh    P CLC
57F0h  c3                   FD7Fh:0000h    P RETN
57F1h  50                   FD7Fh:0001h    P PUSH AX
57F2h  b9 ff ff             FD7Fh:0002h    P MOV CX, FFFF
57F5h  51                   FD7Fh:0005h    P PUSH CX
57F6h  b9 0a 00             FD7Fh:0006h    P MOV CX, 000A
57F9h  e2 fe                FD7Fh:0009h    P LOOP 57F9
57FBh  59                   FD7Fh:000Bh    P POP CX
57FCh  e2 f7                FD7Fh:000Ch    P LOOP 57F5
57FEh  58                   FD7Fh:000Eh    P POP AX
57FFh  fe c8                FD7Fh:000Fh    P DEC AL
5801h  75 ee                FD80h:0001h    P JNZ 57F1
5803h  c3                   FD80h:0003h    P RETN
5804h  60                   FD80h:0004h    P PUSHA
5805h  8c d8                FD80h:0005h    P MOV AX, DS
5807h  bb ce 00             FD80h:0007h    P MOV BX, 00CE
580Ah  e8 46 05             FD80h:000Ah    P CALL 5D53
580Dh  b9 06 00             FD80h:000Dh    P MOV CX, 0006
5810h  b8 06 02             FD81h:0000h    P MOV AX, 0206
5813h  e8 c9 04             FD81h:0003h    P CALL 5CDF
5816h  b8 00 00             FD81h:0006h    P MOV AX, 0000
5819h  ba 04 02             FD81h:0009h    P MOV DX, 0204
581Ch  ee                   FD81h:000Ch    P OUT DX, AL
581Dh  ba 00 02             FD81h:000Dh    P MOV DX, 0200
5820h  b0 c4                FD82h:0000h    P MOV AL, C4
5822h  ee                   FD82h:0002h    P OUT DX, AL
5823h  e8 ea 00             FD82h:0003h    P CALL 5910
5826h  a8 bf                FD82h:0006h    P TEST AL, BF
5828h  75 15                FD82h:0008h    P JNZ 583F
582Ah  be ce 00             FD82h:000Ah    P MOV SI, 00CE
582Dh  80 7c 03 02          FD82h:000Dh    P CMP BYTE [SI+03], 02
5831h  75 06                FD83h:0001h    P JNZ 5839
5833h  61                   FD83h:0003h    P POPA
5834h  b8 00 02             FD83h:0004h    P MOV AX, 0200
5837h  f8                   FD83h:0007h    P CLC
5838h  c3                   FD83h:0008h    P RETN
5839h  61                   FD83h:0009h    P POPA
583Ah  b8 00 04             FD83h:000Ah    P MOV AX, 0400
583Dh  f8                   FD83h:000Dh    P CLC
583Eh  c3                   FD83h:000Eh    P RETN
583Fh  61                   FD83h:000Fh    P POPA
5840h  f9                   FD84h:0000h    P STC
5841h  c3                   FD84h:0001h    P RETN
5842h  ba 10 02             FD84h:0002h    P MOV DX, 0210
5845h  b0 40                FD84h:0005h    P MOV AL, 40
5847h  ee                   FD84h:0007h    P OUT DX, AL
5848h  c3                   FD84h:0008h    P RETN
5849h  b9 05 00             FD84h:0009h    P MOV CX, 0005
584Ch  52                   FD84h:000Ch    P PUSH DX
584Dh  51                   FD84h:000Dh    P PUSH CX
584Eh  b0 00                FD84h:000Eh    P MOV AL, 00
5850h  ba 00 02             FD85h:0000h    P MOV DX, 0200
5853h  ee                   FD85h:0003h    P OUT DX, AL
5854h  e8 87 00             FD85h:0004h    P CALL 58DE
5857h  59                   FD85h:0007h    P POP CX
5858h  5a                   FD85h:0008h    P POP DX
5859h  a8 04                FD85h:0009h    P TEST AL, 04
585Bh  74 02                FD85h:000Bh    P JZ 585F
585Dh  f8                   FD85h:000Dh    P CLC
585Eh  c3                   FD85h:000Eh    P RETN
585Fh  51                   FD85h:000Fh    P PUSH CX
5860h  b9 0b 00             FD86h:0000h    P MOV CX, 000B
5863h  e2 fe                FD86h:0003h    P LOOP 5863
5865h  59                   FD86h:0005h    P POP CX
5866h  e2 e4                FD86h:0006h    P LOOP 584C
5868h  f9                   FD86h:0008h    P STC
5869h  c3                   FD86h:0009h    P RETN
586Ah  b9 05 00             FD86h:000Ah    P MOV CX, 0005
586Dh  52                   FD86h:000Dh    P PUSH DX
586Eh  ba 02 02             FD86h:000Eh    P MOV DX, 0202
5871h  ec                   FD87h:0001h    P IN AL, DX
5872h  3a 06 00 00          FD87h:0002h    P CMP AL, BYTE [0000]
5876h  5a                   FD87h:0006h    P POP DX
5877h  75 02                FD87h:0007h    P JNZ 587B
5879h  f8                   FD87h:0009h    P CLC
587Ah  c3                   FD87h:000Ah    P RETN
587Bh  52                   FD87h:000Bh    P PUSH DX
587Ch  51                   FD87h:000Ch    P PUSH CX
587Dh  a0 00 00             FD87h:000Dh    P MOV AL, [0000]
5880h  ba 06 02             FD88h:0000h    P MOV DX, 0206
5883h  ee                   FD88h:0003h    P OUT DX, AL
5884h  b0 1c                FD88h:0004h    P MOV AL, 1C
5886h  ba 00 02             FD88h:0006h    P MOV DX, 0200
5889h  ee                   FD88h:0009h    P OUT DX, AL
588Ah  e8 51 00             FD88h:000Ah    P CALL 58DE
588Dh  59                   FD88h:000Dh    P POP CX
588Eh  5a                   FD88h:000Eh    P POP DX
588Fh  a8 99                FD88h:000Fh    P TEST AL, 99
5891h  74 0d                FD89h:0001h    P JZ 58A0
5893h  51                   FD89h:0003h    P PUSH CX
5894h  50                   FD89h:0004h    P PUSH AX
5895h  e8 b1 ff             FD89h:0005h    P CALL 5849
5898h  58                   FD89h:0008h    P POP AX
5899h  59                   FD89h:0009h    P POP CX
589Ah  72 02                FD89h:000Ah    P JC 589E
589Ch  e2 dd                FD89h:000Ch    P LOOP 587B
589Eh  f9                   FD89h:000Eh    P STC
589Fh  c3                   FD89h:000Fh    P RETN
58A0h  f8                   FD8Ah:0000h    P CLC
58A1h  c3                   FD8Ah:0001h    P RETN
58A2h  b9 0a 00             FD8Ah:0002h    P MOV CX, 000A
58A5h  a2 03 00             FD8Ah:0005h    P MOV [0003], AL
58A8h  52                   FD8Ah:0008h    P PUSH DX
58A9h  51                   FD8Ah:0009h    P PUSH CX
58AAh  b8 06 02             FD8Ah:000Ah    P MOV AX, 0206
58ADh  8b cb                FD8Ah:000Dh    P MOV CX, BX
58AFh  e8 2d 04             FD8Ah:000Fh    P CALL 5CDF
58B2h  ba 04 02             FD8Bh:0002h    P MOV DX, 0204
58B5h  a0 02 00             FD8Bh:0005h    P MOV AL, [0002]
58B8h  ee                   FD8Bh:0008h    P OUT DX, AL
58B9h  ba 00 02             FD8Bh:0009h    P MOV DX, 0200
58BCh  a0 03 00             FD8Bh:000Ch    P MOV AL, [0003]
58BFh  ee                   FD8Bh:000Fh    P OUT DX, AL
58C0h  e8 4d 00             FD8Ch:0000h    P CALL 5910
58C3h  59                   FD8Ch:0003h    P POP CX
58C4h  5a                   FD8Ch:0004h    P POP DX
58C5h  a8 10                FD8Ch:0005h    P TEST AL, 10
58C7h  74 0b                FD8Ch:0007h    P JZ 58D4
58C9h  50                   FD8Ch:0009h    P PUSH AX
58CAh  8b 16 27 00          FD8Ch:000Ah    P MOV DX, WORD [0027]
58CEh  ed                   FD8Ch:000Eh    P IN AX, DX
58CFh  0b c0                FD8Ch:000Fh    P OR AX, AX
58D1h  58                   FD8Dh:0001h    P POP AX
58D2h  75 04                FD8Dh:0002h    P JNZ 58D8
58D4h  a8 8f                FD8Dh:0004h    P TEST AL, 8F
58D6h  74 04                FD8Dh:0006h    P JZ 58DC
58D8h  e2 ce                FD8Dh:0008h    P LOOP 58A8
58DAh  f9                   FD8Dh:000Ah    P STC
58DBh  c3                   FD8Dh:000Bh    P RETN
58DCh  f8                   FD8Dh:000Ch    P CLC
58DDh  c3                   FD8Dh:000Dh    P RETN
58DEh  51                   FD8Dh:000Eh    P PUSH CX
58DFh  52                   FD8Dh:000Fh    P PUSH DX
58E0h  ba 00 02             FD8Eh:0000h    P MOV DX, 0200
58E3h  b9 0b 00             FD8Eh:0003h    P MOV CX, 000B
58E6h  e2 fe                FD8Eh:0006h    P LOOP 58E6
58E8h  b9 ff ff             FD8Eh:0008h    P MOV CX, FFFF
58EBh  ec                   FD8Eh:000Bh    P IN AL, DX
58ECh  a8 01                FD8Eh:000Ch    P TEST AL, 01
58EEh  74 1d                FD8Eh:000Eh    P JZ 590D

; --- [DATA] 58F0h-58FFh  (fysisk FD8F0h-FD8FFh, 16 B)  nået R=0 P=9  MOV=36% CTRL=4% DB=0% 1B=36% sjelden=0% FF=4% top=12% dist=50% ascii=10% memMOV=0% avgL=1.9 R=0% n=25 [statistik over 58E0h-590Fh] ---
58F0h  e2 f9 ba 00 02 b0 d8 ee b9 09 00 e2 fe ec 50 b9 |..............P.|

; --- [UKLAR] 5900h-592Fh  (fysisk FD900h-FD92Fh, 48 B)  nået R=0 P=25  MOV=33% CTRL=4% DB=0% 1B=41% sjelden=0% FF=0% top=12% dist=52% ascii=15% memMOV=11% avgL=1.9 R=0% n=27 [statistik over 58F0h-591Fh] ---
5902h  e2 fe                FD90h:0002h    P ? LOOP 5902
5904h  b0 d0                FD90h:0004h    P ? MOV AL, D0
5906h  ee                   FD90h:0006h    P ? OUT DX, AL
5907h  b9 09 00             FD90h:0007h    P ? MOV CX, 0009
590Ah  e2 fe                FD90h:000Ah    P ? LOOP 590A
590Ch  58                   FD90h:000Ch    P ? POP AX
590Dh  5a                   FD90h:000Dh    P ? POP DX
590Eh  59                   FD90h:000Eh    P ? POP CX
590Fh  c3                   FD90h:000Fh    P ? RETN
5910h  51                   FD91h:0000h    P ? PUSH CX
5911h  52                   FD91h:0001h    P ? PUSH DX
5912h  b9 09 00             FD91h:0002h    P ? MOV CX, 0009
5915h  e2 fe                FD91h:0005h    P ? LOOP 5915
5917h  ba 00 02             FD91h:0007h    P ? MOV DX, 0200
591Ah  ec                   FD91h:000Ah    P ? IN AL, DX
591Bh  a8 01                FD91h:000Bh    P ? TEST AL, 01
591Dh  74 1f                FD91h:000Dh    P ? JZ 593E
591Fh  8b 16 27 00          FD91h:000Fh    P ? MOV DX, WORD [0027]
5923h  ed                   FD92h:0003h    P ? IN AX, DX
5924h  3d 00 00             FD92h:0004h    P ? CMP AX, 0000
5927h  75 ee                FD92h:0007h    P ? JNZ 5917
5929h  ba 00 02             FD92h:0009h    P ? MOV DX, 0200
592Ch  b0 d8                FD92h:000Ch    P ? MOV AL, D8
592Eh  ee                   FD92h:000Eh    P ? OUT DX, AL
592Fh  b9 09 00             FD92h:000Fh    P ? MOV CX, 0009

; --- [KODE] 5930h-5A6Fh  (fysisk FD930h-FDA6Fh, 320 B)  nået R=0 P=117  MOV=40% CTRL=10% DB=0% 1B=30% sjelden=0% FF=2% top=17% dist=62% ascii=15% memMOV=25% avgL=2.4 R=0% n=20 [statistik over 5920h-594Fh] ---
5932h  e2 fe                FD93h:0002h    P LOOP 5932
5934h  b0 d0                FD93h:0004h    P MOV AL, D0
5936h  ee                   FD93h:0006h    P OUT DX, AL
5937h  b9 09 00             FD93h:0007h    P MOV CX, 0009
593Ah  e2 fe                FD93h:000Ah    P LOOP 593A
593Ch  33 c0                FD93h:000Ch    P XOR AX, AX
593Eh  5a                   FD93h:000Eh    P POP DX
593Fh  59                   FD93h:000Fh    P POP CX
5940h  c3                   FD94h:0000h    P RETN
5941h  b0 01                FD94h:0001h    P MOV AL, 01
5943h  e8 c3 fd             FD94h:0003h    P CALL 5709
5946h  c7 06 1f 00 d6 ff    FD94h:0006h    P MOV WORD [001F], FFD6
594Ch  c7 06 21 00 d4 ff    FD94h:000Ch    P MOV WORD [0021], FFD4
5952h  c7 06 23 00 d2 ff    FD95h:0002h    P MOV WORD [0023], FFD2
5958h  c7 06 25 00 d0 ff    FD95h:0008h    P MOV WORD [0025], FFD0
595Eh  c7 06 27 00 d8 ff    FD95h:000Eh    P MOV WORD [0027], FFD8
5964h  c7 06 29 00 da ff    FD96h:0004h    P MOV WORD [0029], FFDA
596Ah  b4 00                FD96h:000Ah    P MOV AH, 00
596Ch  e8 d7 03             FD96h:000Ch    P CALL 5D46
596Fh  8c d8                FD96h:000Fh    P MOV AX, DS
5971h  bb ce 00             FD97h:0001h    P MOV BX, 00CE
5974h  e8 dc 03             FD97h:0004h    P CALL 5D53
5977h  be 13 00             FD97h:0007h    P MOV SI, 0013
597Ah  8a 1e 32 00          FD97h:000Ah    P MOV BL, BYTE [0032]
597Eh  32 ff                FD97h:000Eh    P XOR BH, BH
5980h  8a 00                FD98h:0000h    P MOV AL, BYTE [BX+SI]
5982h  a8 15                FD98h:0002h    P TEST AL, 15
5984h  75 07                FD98h:0004h    P JNZ 598D
5986h  c6 06 f1 00 05       FD98h:0006h    P MOV BYTE [00F1], 05
598Bh  eb 05                FD98h:000Bh    P JMPS 5992
598Dh  c6 06 f1 00 00       FD98h:000Dh    P MOV BYTE [00F1], 00
5992h  b9 0a 00             FD99h:0002h    P MOV CX, 000A
5995h  51                   FD99h:0005h    P PUSH CX
5996h  e8 5a 00             FD99h:0006h    P CALL 59F3
5999h  bf 08 00             FD99h:0009h    P MOV DI, 0008
599Ch  e8 6e 01             FD99h:000Ch    P CALL 5B0D
599Fh  59                   FD99h:000Fh    P POP CX
59A0h  73 04                FD9Ah:0000h    P JNC 59A6
59A2h  e2 f1                FD9Ah:0002h    P LOOP 5995
59A4h  eb 4b                FD9Ah:0004h    P JMPS 59F1
59A6h  b8 10 00             FD9Ah:0006h    P MOV AX, 0010
59A9h  b9 00 04             FD9Ah:0009h    P MOV CX, 0400
59ACh  e8 30 03             FD9Ah:000Ch    P CALL 5CDF
59AFh  bf 08 00             FD9Ah:000Fh    P MOV DI, 0008
59B2h  b0 00                FD9Bh:0002h    P MOV AL, 00
59B4h  88 45 01             FD9Bh:0004h    P MOV BYTE [DI+01], AL
59B7h  88 45 02             FD9Bh:0007h    P MOV BYTE [DI+02], AL
59BAh  88 45 03             FD9Bh:000Ah    P MOV BYTE [DI+03], AL
59BDh  fe c0                FD9Bh:000Dh    P INC AL
59BFh  88 45 04             FD9Bh:000Fh    P MOV BYTE [DI+04], AL
59C2h  e8 8e 01             FD9Ch:0002h    P CALL 5B53
59C5h  72 2a                FD9Ch:0005h    P JC 59F1
59C7h  bf 08 00             FD9Ch:0007h    P MOV DI, 0008
59CAh  e8 c9 01             FD9Ch:000Ah    P CALL 5B96
59CDh  72 22                FD9Ch:000Dh    P JC 59F1
59CFh  a0 f1 00             FD9Ch:000Fh    P MOV AL, [00F1]
59D2h  26 a2 68 00          FD9Dh:0002h    P MOV [ES:0068], AL
59D6h  e8 97 02             FD9Dh:0006h    P CALL 5C70
59D9h  a1 ed 00             FD9Dh:0009h    P MOV AX, [00ED]
59DCh  f7 26 e0 00          FD9Dh:000Ch    P MUL WORD [00E0]
59E0h  26 a3 75 00          FD9Eh:0000h    P MOV [ES:0075], AX
59E4h  33 d2                FD9Eh:0004h    P XOR DX, DX
59E6h  26 f7 36 7e 00       FD9Eh:0006h    P DIV WORD [ES:007E]
59EBh  26 a3 77 00          FD9Eh:000Bh    P MOV [ES:0077], AX
59EFh  f8                   FD9Eh:000Fh    P CLC
59F0h  c3                   FD9Fh:0000h    P RETN
59F1h  f9                   FD9Fh:0001h    P STC
59F2h  c3                   FD9Fh:0002h    P RETN
59F3h  50                   FD9Fh:0003h    P PUSH AX
59F4h  53                   FD9Fh:0004h    P PUSH BX
59F5h  b0 01                FD9Fh:0005h    P MOV AL, 01
59F7h  e6 76                FD9Fh:0007h    P OUT 76, AL
59F9h  32 c0                FD9Fh:0009h    P XOR AL, AL
59FBh  e6 76                FD9Fh:000Bh    P OUT 76, AL
59FDh  b3 ff                FD9Fh:000Dh    P MOV BL, FF
59FFh  fe cb                FD9Fh:000Fh    P DEC BL
5A01h  0a db                FDA0h:0001h    P OR BL, BL
5A03h  75 fa                FDA0h:0003h    P JNZ 59FF
5A05h  5b                   FDA0h:0005h    P POP BX
5A06h  58                   FDA0h:0006h    P POP AX
5A07h  c3                   FDA0h:0007h    P RETN
5A08h  fa                   FDA0h:0008h    P CLI
5A09h  32 ff                FDA0h:0009h    P XOR BH, BH
5A0Bh  8a 1e 32 00          FDA0h:000Bh    P MOV BL, BYTE [0032]
5A0Fh  b1 ff                FDA0h:000Fh    P MOV CL, FF
5A11h  fe c9                FDA1h:0001h    P DEC CL
5A13h  80 f9 00             FDA1h:0003h    P CMP CL, 00
5A16h  74 26                FDA1h:0006h    P JZ 5A3E
5A18h  e4 72                FDA1h:0008h    P IN AL, 72
5A1Ah  24 1f                FDA1h:000Ah    P AND AL, 1F
5A1Ch  75 f3                FDA1h:000Ch    P JNZ 5A11
5A1Eh  8a 47 13             FDA1h:000Eh    P MOV AL, BYTE [BX+13]
5A21h  e6 10                FDA2h:0001h    P OUT 10, AL
5A23h  b0 07                FDA2h:0003h    P MOV AL, 07
5A25h  e6 76                FDA2h:0005h    P OUT 76, AL
5A27h  b9 ff ff             FDA2h:0007h    P MOV CX, FFFF
5A2Ah  49                   FDA2h:000Ah    P DEC CX
5A2Bh  0b c9                FDA2h:000Bh    P OR CX, CX
5A2Dh  74 0f                FDA2h:000Dh    P JZ 5A3E
5A2Fh  e4 72                FDA2h:000Fh    P IN AL, 72
5A31h  24 08                FDA3h:0001h    P AND AL, 08
5A33h  74 f5                FDA3h:0003h    P JZ 5A2A
5A35h  b0 06                FDA3h:0005h    P MOV AL, 06
5A37h  e6 76                FDA3h:0007h    P OUT 76, AL
5A39h  b0 00                FDA3h:0009h    P MOV AL, 00
5A3Bh  fb                   FDA3h:000Bh    P STI
5A3Ch  f8                   FDA3h:000Ch    P CLC
5A3Dh  c3                   FDA3h:000Dh    P RETN
5A3Eh  fb                   FDA3h:000Eh    P STI
5A3Fh  f9                   FDA3h:000Fh    P STC
5A40h  b0 01                FDA4h:0000h    P MOV AL, 01
5A42h  c3                   FDA4h:0002h    P RETN
5A43h  fa 60 ba 00 00 b0 20 ee ba 22 ff b8 00 80 ef e4 ? |.`.... .."......|
5A53h  72 24 1f 3c 18 75 14 8b 3e 19 00 8a 05 ff 06 19 ? |r$.<.u..>.......|
5A63h  00 e6 10 c6 06 1b 00 01 e9 58 00 e4 72          ? |.........X..r|

; --- [UKLAR] 5A70h-5A7Fh  (fysisk FDA70h-FDA7Fh, 16 B)  intet nået  MOV=16% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=15% dist=52% ascii=25% memMOV=67% avgL=2.6 R=0% n=19 [statistik over 5A60h-5A8Fh] ---
5A70h  24 1b 3c 08 75 17 c6 06 1b 00 02 e4 74 24 04 74 ? |$.<.u.......t$.t|

; --- [KODE] 5A80h-5A8Fh  (fysisk FDA80h-FDA8Fh, 16 B)  intet nået  MOV=20% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=12% dist=56% ascii=25% memMOV=75% avgL=2.5 R=0% n=20 [statistik over 5A70h-5A9Fh] ---
5A80h  05 e4 10 e9 40 00 b0 00 e6 10 e9 39 00 e4 72 24 ? |....@......9..r$|

; --- [UKLAR] 5A90h-5A9Fh  (fysisk FDA90h-FDA9Fh, 16 B)  intet nået  MOV=21% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=15% dist=50% ascii=23% memMOV=75% avgL=2.5 R=0% n=19 [statistik over 5A80h-5AAFh] ---
5A90h  1f 3c 1c 75 0d e4 10 a2 18 00 c6 06 1b 00 03 e9 ? |.<.u............|

; --- [KODE] 5AA0h-5CDFh  (fysisk FDAA0h-FDCDFh, 576 B)  nået R=0 P=185  MOV=33% CTRL=6% DB=0% 1B=17% sjelden=0% FF=2% top=12% dist=54% ascii=17% memMOV=100% avgL=2.8 R=0% n=18 [statistik over 5A90h-5ABFh] ---
5AA0h  24 00 e4 72 24 1f 3c 1e 75 0f                   ? |$..r$.<.u.|
5AAAh  e4 10                FDAAh:000Ah    P IN AL, 10
5AACh  c6 06 1b 00 04       FDAAh:000Ch    P MOV BYTE [001B], 04
5AB1h  c6 06 07 00 ff       FDABh:0001h    P MOV BYTE [0007], FF
5AB6h  61                   FDABh:0006h    P POPA
5AB7h  fb                   FDABh:0007h    P STI
5AB8h  cf                   FDABh:0008h    P IRET
5AB9h  c6 06 1b 00 05 c6 06 07 00 ff 61 fb cf 61 fb cf ? |..........a..a..|
5AC9h  32 ff 8a 1e 32 00 c6 05 00 8a 47 0e b1 05 d2 e0 ? |2...2.....G.....|
5AD9h  88 45 01 c6 45 02 00 c6 45 03 00 c6 45 04 00 c6 ? |.E..E...E...E...|
5AE9h  45 05 00 bf 08 00 89 3e 19 00 e8 12 ff 72 13 e8 ? |E......>.....r..|
5AF9h  68 01 80 3e 1b 00 04 75 09                      ? |h..>...u.|
5B02h  f6 06 18 00 03       FDB0h:0002h    P TEST BYTE [0018], 03
5B07h  75 02                FDB0h:0007h    P JNZ 5B0B
5B09h  f8                   FDB0h:0009h    P CLC
5B0Ah  c3                   FDB0h:000Ah    P RETN
5B0Bh  f9                   FDB0h:000Bh    P STC
5B0Ch  c3                   FDB0h:000Ch    P RETN
5B0Dh  32 ff                FDB0h:000Dh    P XOR BH, BH
5B0Fh  8a 1e 32 00          FDB0h:000Fh    P MOV BL, BYTE [0032]
5B13h  c6 05 01             FDB1h:0003h    P MOV BYTE [DI], 01
5B16h  8a 47 0e             FDB1h:0006h    P MOV AL, BYTE [BX+0E]
5B19h  b1 05                FDB1h:0009h    P MOV CL, 05
5B1Bh  d2 e0                FDB1h:000Bh    P SHL AL, CL
5B1Dh  88 45 01             FDB1h:000Dh    P MOV BYTE [DI+01], AL
5B20h  c6 45 02 00          FDB2h:0000h    P MOV BYTE [DI+02], 00
5B24h  c6 45 03 00          FDB2h:0004h    P MOV BYTE [DI+03], 00
5B28h  c6 45 04 00          FDB2h:0008h    P MOV BYTE [DI+04], 00
5B2Ch  a0 f1 00             FDB2h:000Ch    P MOV AL, [00F1]
5B2Fh  88 45 05             FDB2h:000Fh    P MOV BYTE [DI+05], AL
5B32h  bf 08 00             FDB3h:0002h    P MOV DI, 0008
5B35h  89 3e 19 00          FDB3h:0005h    P MOV WORD [0019], DI
5B39h  e8 cc fe             FDB3h:0009h    P CALL 5A08
5B3Ch  72 13                FDB3h:000Ch    P JC 5B51
5B3Eh  e8 22 01             FDB3h:000Eh    P CALL 5C63
5B41h  80 3e 1b 00 04       FDB4h:0001h    P CMP BYTE [001B], 04
5B46h  75 09                FDB4h:0006h    P JNZ 5B51
5B48h  f6 06 18 00 03       FDB4h:0008h    P TEST BYTE [0018], 03
5B4Dh  75 02                FDB4h:000Dh    P JNZ 5B51
5B4Fh  f8                   FDB4h:000Fh    P CLC
5B50h  c3                   FDB5h:0000h    P RETN
5B51h  f9                   FDB5h:0001h    P STC
5B52h  c3                   FDB5h:0002h    P RETN
5B53h  32 ff                FDB5h:0003h    P XOR BH, BH
5B55h  8a 1e 32 00          FDB5h:0005h    P MOV BL, BYTE [0032]
5B59h  c6 06 1b 00 00       FDB5h:0009h    P MOV BYTE [001B], 00
5B5Eh  c6 05 08             FDB5h:000Eh    P MOV BYTE [DI], 08
5B61h  8a 47 0e             FDB6h:0001h    P MOV AL, BYTE [BX+0E]
5B64h  b1 05                FDB6h:0004h    P MOV CL, 05
5B66h  d2 e0                FDB6h:0006h    P SHL AL, CL
5B68h  08 45 01             FDB6h:0008h    P OR BYTE [DI+01], AL
5B6Bh  a0 f1 00             FDB6h:000Bh    P MOV AL, [00F1]
5B6Eh  88 45 05             FDB6h:000Eh    P MOV BYTE [DI+05], AL
5B71h  b0 05                FDB7h:0001h    P MOV AL, 05
5B73h  e6 76                FDB7h:0003h    P OUT 76, AL
5B75h  bf 08 00             FDB7h:0005h    P MOV DI, 0008
5B78h  89 3e 19 00          FDB7h:0008h    P MOV WORD [0019], DI
5B7Ch  e8 89 fe             FDB7h:000Ch    P CALL 5A08
5B7Fh  72 13                FDB7h:000Fh    P JC 5B94
5B81h  e8 df 00             FDB8h:0001h    P CALL 5C63
5B84h  80 3e 1b 00 04       FDB8h:0004h    P CMP BYTE [001B], 04
5B89h  75 09                FDB8h:0009h    P JNZ 5B94
5B8Bh  f6 06 18 00 03       FDB8h:000Bh    P TEST BYTE [0018], 03
5B90h  75 02                FDB9h:0000h    P JNZ 5B94
5B92h  f8                   FDB9h:0002h    P CLC
5B93h  c3                   FDB9h:0003h    P RETN
5B94h  f9                   FDB9h:0004h    P STC
5B95h  c3                   FDB9h:0005h    P RETN
5B96h  32 ff                FDB9h:0006h    P XOR BH, BH
5B98h  8a 1e 32 00          FDB9h:0008h    P MOV BL, BYTE [0032]
5B9Ch  bf 08 00             FDB9h:000Ch    P MOV DI, 0008
5B9Fh  8a 47 13             FDB9h:000Fh    P MOV AL, BYTE [BX+13]
5BA2h  24 2a                FDBAh:0002h    P AND AL, 2A
5BA4h  74 05                FDBAh:0004h    P JZ 5BAB
5BA6h  c6 05 0c             FDBAh:0006h    P MOV BYTE [DI], 0C
5BA9h  eb 03                FDBAh:0009h    P JMPS 5BAE
5BABh  c6 05 c2             FDBAh:000Bh    P MOV BYTE [DI], C2
5BAEh  8a 47 0e             FDBAh:000Eh    P MOV AL, BYTE [BX+0E]
5BB1h  b1 05                FDBBh:0001h    P MOV CL, 05
5BB3h  d2 e0                FDBBh:0003h    P SHL AL, CL
5BB5h  88 45 01             FDBBh:0005h    P MOV BYTE [DI+01], AL
5BB8h  b4 00                FDBBh:0008h    P MOV AH, 00
5BBAh  88 65 02             FDBBh:000Ah    P MOV BYTE [DI+02], AH
5BBDh  88 65 03             FDBBh:000Dh    P MOV BYTE [DI+03], AH
5BC0h  88 65 04             FDBCh:0000h    P MOV BYTE [DI+04], AH
5BC3h  8a 26 f1 00          FDBCh:0003h    P MOV AH, BYTE [00F1]
5BC7h  88 65 05             FDBCh:0007h    P MOV BYTE [DI+05], AH
5BCAh  53                   FDBCh:000Ah    P PUSH BX
5BCBh  8c d8                FDBCh:000Bh    P MOV AX, DS
5BCDh  bb d4 00             FDBCh:000Dh    P MOV BX, 00D4
5BD0h  e8 80 01             FDBDh:0000h    P CALL 5D53
5BD3h  80 3d 0c             FDBDh:0003h    P CMP BYTE [DI], 0C
5BD6h  74 05                FDBDh:0006h    P JZ 5BDD
5BD8h  b9 0a 00             FDBDh:0008h    P MOV CX, 000A
5BDBh  eb 03                FDBDh:000Bh    P JMPS 5BE0
5BDDh  b9 08 00             FDBDh:000Dh    P MOV CX, 0008
5BE0h  e8 2e 01             FDBEh:0000h    P CALL 5D11
5BE3h  b0 04                FDBEh:0003h    P MOV AL, 04
5BE5h  e6 76                FDBEh:0005h    P OUT 76, AL
5BE7h  5b                   FDBEh:0007h    P POP BX
5BE8h  bf 08 00             FDBEh:0008h    P MOV DI, 0008
5BEBh  89 3e 19 00          FDBEh:000Bh    P MOV WORD [0019], DI
5BEFh  e8 16 fe             FDBEh:000Fh    P CALL 5A08
5BF2h  72 13                FDBFh:0002h    P JC 5C07
5BF4h  e8 6c 00             FDBFh:0004h    P CALL 5C63
5BF7h  80 3e 1b 00 04       FDBFh:0007h    P CMP BYTE [001B], 04
5BFCh  75 09                FDBFh:000Ch    P JNZ 5C07
5BFEh  f6 06 18 00 03       FDBFh:000Eh    P TEST BYTE [0018], 03
5C03h  75 02                FDC0h:0003h    P JNZ 5C07
5C05h  f8                   FDC0h:0005h    P CLC
5C06h  c3                   FDC0h:0006h    P RETN
5C07h  f9                   FDC0h:0007h    P STC
5C08h  c3                   FDC0h:0008h    P RETN
5C09h  c6 05 03             FDC0h:0009h    P MOV BYTE [DI], 03
5C0Ch  8a 47 0e             FDC0h:000Ch    P MOV AL, BYTE [BX+0E]
5C0Fh  b1 05                FDC0h:000Fh    P MOV CL, 05
5C11h  d2 e8                FDC1h:0001h    P SHR AL, CL
5C13h  88 45 01             FDC1h:0003h    P MOV BYTE [DI+01], AL
5C16h  c6 45 02 00          FDC1h:0006h    P MOV BYTE [DI+02], 00
5C1Ah  c6 45 03 00          FDC1h:000Ah    P MOV BYTE [DI+03], 00
5C1Eh  c6 45 04 04          FDC1h:000Eh    P MOV BYTE [DI+04], 04
5C22h  8a 26 f1 00          FDC2h:0002h    P MOV AH, BYTE [00F1]
5C26h  88 65 05             FDC2h:0006h    P MOV BYTE [DI+05], AH
5C29h  53                   FDC2h:0009h    P PUSH BX
5C2Ah  2e a1 02 00          FDC2h:000Ah    P MOV AX, [CS:0002]
5C2Eh  bb 82 64             FDC2h:000Eh    P MOV BX, 6482
5C31h  e8 1f 01             FDC3h:0001h    P CALL 5D53
5C34h  b9 04 00             FDC3h:0004h    P MOV CX, 0004
5C37h  b8 10 00             FDC3h:0007h    P MOV AX, 0010
5C3Ah  e8 a2 00             FDC3h:000Ah    P CALL 5CDF
5C3Dh  b0 05                FDC3h:000Dh    P MOV AL, 05
5C3Fh  e6 76                FDC3h:000Fh    P OUT 76, AL
5C41h  5b                   FDC4h:0001h    P POP BX
5C42h  bf 08 00             FDC4h:0002h    P MOV DI, 0008
5C45h  89 3e 19 00          FDC4h:0005h    P MOV WORD [0019], DI
5C49h  e8 bc fd             FDC4h:0009h    P CALL 5A08
5C4Ch  72 13                FDC4h:000Ch    P JC 5C61
5C4Eh  e8 12 00             FDC4h:000Eh    P CALL 5C63
5C51h  80 3e 1b 00 04       FDC5h:0001h    P CMP BYTE [001B], 04
5C56h  75 09                FDC5h:0006h    P JNZ 5C61
5C58h  f6 06 18 00 03       FDC5h:0008h    P TEST BYTE [0018], 03
5C5Dh  75 02                FDC5h:000Dh    P JNZ 5C61
5C5Fh  f8                   FDC5h:000Fh    P CLC
5C60h  c3                   FDC6h:0000h    P RETN
5C61h  f9                   FDC6h:0001h    P STC
5C62h  c3                   FDC6h:0002h    P RETN
5C63h  80 3e 07 00 ff       FDC6h:0003h    P CMP BYTE [0007], FF
5C68h  75 f9                FDC6h:0008h    P JNZ 5C63
5C6Ah  c6 06 07 00 00       FDC6h:000Ah    P MOV BYTE [0007], 00
5C6Fh  c3                   FDC6h:000Fh    P RETN
5C70h  b8 01 00             FDC7h:0000h    P MOV AX, 0001
5C73h  8a 0e ef 00          FDC7h:0003h    P MOV CL, BYTE [00EF]
5C77h  d3 e0                FDC7h:0007h    P SHL AX, CL
5C79h  b9 80 00             FDC7h:0009h    P MOV CX, 0080
5C7Ch  f7 e1                FDC7h:000Ch    P MUL CX
5C7Eh  26 a3 6b 00          FDC7h:000Eh    P MOV [ES:006B], AX
5C82h  8b 0e e0 00          FDC8h:0002h    P MOV CX, WORD [00E0]
5C86h  26 88 0e 6a 00       FDC8h:0006h    P MOV BYTE [ES:006A], CL
5C8Bh  f7 e1                FDC8h:000Bh    P MUL CX
5C8Dh  26 a3 6d 00          FDC8h:000Dh    P MOV [ES:006D], AX
5C91h  b8 01 00             FDC9h:0001h    P MOV AX, 0001
5C94h  8a 0e e2 00          FDC9h:0004h    P MOV CL, BYTE [00E2]
5C98h  d3 e0                FDC9h:0008h    P SHL AX, CL
5C9Ah  b9 80 00             FDC9h:000Ah    P MOV CX, 0080
5C9Dh  f7 e1                FDC9h:000Dh    P MUL CX
5C9Fh  26 a3 7a 00          FDC9h:000Fh    P MOV [ES:007A], AX
5CA3h  a1 e7 00             FDCAh:0003h    P MOV AX, [00E7]
5CA6h  40                   FDCAh:0006h    P INC AX
5CA7h  26 a3 6f 00          FDCAh:0007h    P MOV [ES:006F], AX
5CABh  b9 20 00             FDCAh:000Bh    P MOV CX, 0020
5CAEh  f7 e1                FDCAh:000Eh    P MUL CX
5CB0h  26 a3 73 00          FDCBh:0000h    P MOV [ES:0073], AX
5CB4h  ba 00 00             FDCBh:0004h    P MOV DX, 0000
5CB7h  26 8b 0e 6b 00       FDCBh:0007h    P MOV CX, WORD [ES:006B]
5CBCh  f7 f1                FDCBh:000Ch    P DIV CX
5CBEh  83 fa 00             FDCBh:000Eh    P CMP DX, +00
5CC1h  74 01                FDCCh:0001h    P JZ 5CC4
5CC3h  40                   FDCCh:0003h    P INC AX
5CC4h  26 a3 71 00          FDCCh:0004h    P MOV [ES:0071], AX
5CC8h  a0 e4 00             FDCCh:0008h    P MOV AL, [00E4]
5CCBh  26 a2 79 00          FDCCh:000Bh    P MOV [ES:0079], AL
5CCFh  26 a1 7a 00          FDCCh:000Fh    P MOV AX, [ES:007A]
5CD3h  33 d2                FDCDh:0003h    P XOR DX, DX
5CD5h  26 f7 36 6b 00       FDCDh:0005h    P DIV WORD [ES:006B]
5CDAh  26 a3 7e 00          FDCDh:000Ah    P MOV [ES:007E], AX
5CDEh  c3                   FDCDh:000Eh    P RETN
5CDFh  52                   FDCDh:000Fh    P PUSH DX

; --- [UKLAR] 5CE0h-5D2Fh  (fysisk FDCE0h-FDD2Fh, 80 B)  nået R=0 P=37  MOV=37% CTRL=5% DB=0% 1B=42% sjelden=0% FF=0% top=19% dist=60% ascii=33% memMOV=100% avgL=2.4 R=0% n=19 [statistik over 5CD0h-5CFFh] ---
5CE0h  51                   FDCEh:0000h    P ? PUSH CX
5CE1h  50                   FDCEh:0001h    P ? PUSH AX
5CE2h  8b 16 21 00          FDCEh:0002h    P ? MOV DX, WORD [0021]
5CE6h  a1 1c 00             FDCEh:0006h    P ? MOV AX, [001C]
5CE9h  ef                   FDCEh:0009h    P ? OUT DX, AX
5CEAh  8b 16 1f 00          FDCEh:000Ah    P ? MOV DX, WORD [001F]
5CEEh  32 e4                FDCEh:000Eh    P ? XOR AH, AH
5CF0h  a0 1e 00             FDCFh:0000h    P ? MOV AL, [001E]
5CF3h  ef                   FDCFh:0003h    P ? OUT DX, AX
5CF4h  8b 16 25 00          FDCFh:0004h    P ? MOV DX, WORD [0025]
5CF8h  58                   FDCFh:0008h    P ? POP AX
5CF9h  ef                   FDCFh:0009h    P ? OUT DX, AX
5CFAh  33 c0                FDCFh:000Ah    P ? XOR AX, AX
5CFCh  8b 16 23 00          FDCFh:000Ch    P ? MOV DX, WORD [0023]
5D00h  ef                   FDD0h:0000h    P ? OUT DX, AX
5D01h  8b 16 27 00          FDD0h:0001h    P ? MOV DX, WORD [0027]
5D05h  58                   FDD0h:0005h    P ? POP AX
5D06h  ef                   FDD0h:0006h    P ? OUT DX, AX
5D07h  8b 16 29 00          FDD0h:0007h    P ? MOV DX, WORD [0029]
5D0Bh  b8 66 ae             FDD0h:000Bh    P ? MOV AX, AE66
5D0Eh  ef                   FDD0h:000Eh    P ? OUT DX, AX
5D0Fh  5a                   FDD0h:000Fh    P ? POP DX
5D10h  c3                   FDD1h:0000h    P ? RETN
5D11h  52                   FDD1h:0001h    P ? PUSH DX
5D12h  50                   FDD1h:0002h    P ? PUSH AX
5D13h  8b 16 25 00          FDD1h:0003h    P ? MOV DX, WORD [0025]
5D17h  a1 1c 00             FDD1h:0007h    P ? MOV AX, [001C]
5D1Ah  ef                   FDD1h:000Ah    P ? OUT DX, AX
5D1Bh  8b 16 23 00          FDD1h:000Bh    P ? MOV DX, WORD [0023]
5D1Fh  32 e4                FDD1h:000Fh    P ? XOR AH, AH
5D21h  a0 1e 00             FDD2h:0001h    P ? MOV AL, [001E]
5D24h  ef                   FDD2h:0004h    P ? OUT DX, AX
5D25h  8b 16 21 00          FDD2h:0005h    P ? MOV DX, WORD [0021]
5D29h  b8 10 00             FDD2h:0009h    P ? MOV AX, 0010
5D2Ch  ef                   FDD2h:000Ch    P ? OUT DX, AX
5D2Dh  33 c0                FDD2h:000Dh    P ? XOR AX, AX
5D2Fh  8b 16 1f 00          FDD2h:000Fh    P ? MOV DX, WORD [001F]

; --- [KODE] 5D30h-5D7Fh  (fysisk FDD30h-FDD7Fh, 80 B)  nået R=0 P=40  MOV=39% CTRL=4% DB=0% 1B=39% sjelden=0% FF=0% top=12% dist=60% ascii=21% memMOV=56% avgL=2.1 R=0% n=23 [statistik over 5D20h-5D4Fh] ---
5D33h  ef                   FDD3h:0003h    P OUT DX, AX
5D34h  8b 16 27 00          FDD3h:0004h    P MOV DX, WORD [0027]
5D38h  8b c1                FDD3h:0008h    P MOV AX, CX
5D3Ah  ef                   FDD3h:000Ah    P OUT DX, AX
5D3Bh  8b 16 29 00          FDD3h:000Bh    P MOV DX, WORD [0029]
5D3Fh  b8 a6 76             FDD3h:000Fh    P MOV AX, 76A6
5D42h  ef                   FDD4h:0002h    P OUT DX, AX
5D43h  58                   FDD4h:0003h    P POP AX
5D44h  5a                   FDD4h:0004h    P POP DX
5D45h  c3                   FDD4h:0005h    P RETN
5D46h  51                   FDD4h:0006h    P PUSH CX
5D47h  b5 c0                FDD4h:0007h    P MOV CH, C0
5D49h  e4 70                FDD4h:0009h    P IN AL, 70
5D4Bh  22 c5                FDD4h:000Bh    P AND AL, CH
5D4Dh  0a c4                FDD4h:000Dh    P OR AL, AH
5D4Fh  e6 70                FDD4h:000Fh    P OUT 70, AL
5D51h  59                   FDD5h:0001h    P POP CX
5D52h  c3                   FDD5h:0002h    P RETN
5D53h  b1 04                FDD5h:0003h    P MOV CL, 04
5D55h  d3 c0                FDD5h:0005h    P ROL AX, CL
5D57h  8a e8                FDD5h:0007h    P MOV CH, AL
5D59h  24 f0                FDD5h:0009h    P AND AL, F0
5D5Bh  03 c3                FDD5h:000Bh    P ADD AX, BX
5D5Dh  80 d5 00             FDD5h:000Dh    P ADC CH, 00
5D60h  80 e5 0f             FDD6h:0000h    P AND CH, 0F
5D63h  a3 1c 00             FDD6h:0003h    P MOV [001C], AX
5D66h  88 2e 1e 00          FDD6h:0006h    P MOV BYTE [001E], CH
5D6Ah  c3                   FDD6h:000Ah    P RETN
5D6Bh  52                   FDD6h:000Bh    P PUSH DX
5D6Ch  51                   FDD6h:000Ch    P PUSH CX
5D6Dh  50                   FDD6h:000Dh    P PUSH AX
5D6Eh  e8 1e 00             FDD6h:000Eh    P CALL 5D8F
5D71h  ba 80 00             FDD7h:0001h    P MOV DX, 0080
5D74h  58                   FDD7h:0004h    P POP AX
5D75h  d0 e0                FDD7h:0005h    P SHL AL, 1
5D77h  d0 e0                FDD7h:0007h    P SHL AL, 1
5D79h  32 e4                FDD7h:0009h    P XOR AH, AH
5D7Bh  03 d0                FDD7h:000Bh    P ADD DX, AX
5D7Dh  ec                   FDD7h:000Dh    P IN AL, DX
5D7Eh  83 c2 02             FDD7h:000Eh    P ADD DX, +02

; --- [UKLAR] 5D80h-5D8Fh  (fysisk FDD80h-FDD8Fh, 16 B)  nået R=0 P=10  MOV=19% CTRL=7% DB=0% 1B=37% sjelden=0% FF=0% top=6% dist=60% ascii=17% memMOV=0% avgL=1.8 R=0% n=27 [statistik over 5D70h-5D9Fh] ---
5D81h  86 e0                FDD8h:0001h    P ? XCHG AL, AH
5D83h  ec                   FDD8h:0003h    P ? IN AL, DX
5D84h  b1 04                FDD8h:0004h    P ? MOV CL, 04
5D86h  d2 e4                FDD8h:0006h    P ? SHL AH, CL
5D88h  24 0f                FDD8h:0008h    P ? AND AL, 0F
5D8Ah  0a c4                FDD8h:000Ah    P ? OR AL, AH
5D8Ch  59                   FDD8h:000Ch    P ? POP CX
5D8Dh  5a                   FDD8h:000Dh    P ? POP DX
5D8Eh  c3                   FDD8h:000Eh    P ? RETN
5D8Fh  ba 70 00             FDD8h:000Fh    P ? MOV DX, 0070

; --- [KODE] 5D90h-5E7Fh  (fysisk FDD90h-FDE7Fh, 240 B)  nået R=0 P=16  MOV=30% CTRL=11% DB=0% 1B=41% sjelden=0% FF=2% top=8% dist=65% ascii=15% memMOV=0% avgL=1.8 R=0% n=27 [statistik over 5D80h-5DAFh] ---
5D92h  ec                   FDD9h:0002h    P IN AL, DX
5D93h  24 3f                FDD9h:0003h    P AND AL, 3F
5D95h  b1 06                FDD9h:0005h    P MOV CL, 06
5D97h  d2 e4                FDD9h:0007h    P SHL AH, CL
5D99h  0a c4                FDD9h:0009h    P OR AL, AH
5D9Bh  ee                   FDD9h:000Bh    P OUT DX, AL
5D9Ch  c3                   FDD9h:000Ch    P RETN
5D9Dh  fa ba 02 00 b0 fd ee ba 22 ff b8 00 80 ef fb b8 ? |........".......|
5DADh  02 02 e8 8c bb b9 32 00 b0 20 e8 a3 bb e2 fb b8 ? |......2.. ......|
5DBDh  02 02 e8 7c bb b9 ff ff b8 e5 0e e8 8e bc e8 7d ? |...|...........}|
5DCDh  00 bb 2d 00 33 f6 b9 05 00 51 80 3f 00 74 03 e8 ? |..-.3....Q.?.t..|
5DDDh  76 00 59 43 46 e2 f2 33 c0 8e c0 26 80 3e 5d 00 ? |v.YCF..3...&.>].|
5DEDh  ff 75 0c be 06 00 e8 5f 00 be 07 00 e8 59 00 b8 ? |.u....._.....Y..|
5DFDh  02 14 e8 3c bb b8 eb 0f b9 08 00 e8 4e bc 50 58 ? |...<........N.PX|
5E0Dh  e8 66 bc 50 3c 4e 74 25 3c 4b 74 29 3c 50 74 25 ? |.f.P<Nt%<Kt)<Pt%|
5E1Dh  2c 41 3c 04 7f e9 3c 00 72 e5 bb 2d 00 d7 3c 00 ? |,A<...<.r..-..<.|
5E2Dh  74 dd 58 50 e8 29 bb 58 26 a2 67 00 c3 26 80 3e ? |t.XP.).X&.g..&.>|
5E3Dh  5d 00 ff 75 ca e8 18 bb 58 26 a2 67 00 c3 b8 f8 ? |]..u....X&.g....|
5E4Dh  0e b9 ff ff e8 05 bc c3 1e 53 50 56 b8 00 f8 8e ? |.........SPV....|
5E5Dh  d8 d1 e6 bb fa 0e b9 ff ff 8b 00 e8 ee bb e8 dd ? |................|
5E6Dh  ff 5e 58 5b 1f c3                               ? |.^X[..|
5E73h  50                   FDE7h:0003h    P PUSH AX
5E74h  56                   FDE7h:0004h    P PUSH SI
5E75h  be ce 00             FDE7h:0005h    P MOV SI, 00CE
5E78h  fc                   FDE7h:0008h    P CLD
5E79h  ac                   FDE7h:0009h    P LODSB
5E7Ah  3c 52                FDE7h:000Ah    P CMP AL, 52
5E7Ch  75 21                FDE7h:000Ch    P JNZ 5E9F
5E7Eh  ac                   FDE7h:000Eh    P LODSB
5E7Fh  3c 43                FDE7h:000Fh    P CMP AL, 43

; --- [DATA] 5E80h-5E8Fh  (fysisk FDE80h-FDE8Fh, 16 B)  nået R=0 P=9  MOV=3% CTRL=6% DB=0% 1B=53% sjelden=0% FF=0% top=15% dist=58% ascii=58% memMOV=0% avgL=1.5 R=0% n=32 [statistik over 5E70h-5E9Fh] ---
5E80h  43 75 1c ac 3c 37 75 17 ac 3c 35 75 12 ac 3c 30 |Cu..<7u..<5u..<0|

; --- [KODE] 5E90h-67DFh  (fysisk FDE90h-FE7DFh, 2384 B)  nået R=0 P=651  MOV=7% CTRL=10% DB=0% 1B=48% sjelden=0% FF=0% top=10% dist=60% ascii=54% memMOV=0% avgL=1.6 R=0% n=29 [statistik over 5E80h-5EAFh] ---
5E90h  74 04                FDE9h:0000h    P JZ 5E96
5E92h  3c 58                FDE9h:0002h    P CMP AL, 58
5E94h  75 09                FDE9h:0004h    P JNZ 5E9F
5E96h  ac                   FDE9h:0006h    P LODSB
5E97h  3c 20                FDE9h:0007h    P CMP AL, 20
5E99h  75 04                FDE9h:0009h    P JNZ 5E9F
5E9Bh  5e                   FDE9h:000Bh    P POP SI
5E9Ch  58                   FDE9h:000Ch    P POP AX
5E9Dh  f8                   FDE9h:000Dh    P CLC
5E9Eh  c3                   FDE9h:000Eh    P RETN
5E9Fh  5e                   FDE9h:000Fh    P POP SI
5EA0h  58                   FDEAh:0000h    P POP AX
5EA1h  f9                   FDEAh:0001h    P STC
5EA2h  c3                   FDEAh:0002h    P RETN
5EA3h  50                   FDEAh:0003h    P PUSH AX
5EA4h  51                   FDEAh:0004h    P PUSH CX
5EA5h  b8 00 30             FDEAh:0005h    P MOV AX, 3000
5EA8h  e8 93 ba             FDEAh:0008h    P CALL 193E
5EABh  b9 50 00             FDEAh:000Bh    P MOV CX, 0050
5EAEh  33 c0                FDEAh:000Eh    P XOR AX, AX
5EB0h  b0 20                FDEBh:0000h    P MOV AL, 20
5EB2h  e8 a8 ba             FDEBh:0002h    P CALL 195D
5EB5h  e2 f7                FDEBh:0005h    P LOOP 5EAE
5EB7h  59                   FDEBh:0007h    P POP CX
5EB8h  58                   FDEBh:0008h    P POP AX
5EB9h  c3                   FDEBh:0009h    P RETN
5EBAh  50                   FDEBh:000Ah    P PUSH AX
5EBBh  51                   FDEBh:000Bh    P PUSH CX
5EBCh  b8 00 00             FDEBh:000Ch    P MOV AX, 0000
5EBFh  05 00 01             FDEBh:000Fh    P ADD AX, 0100
5EC2h  e8 79 ba             FDECh:0002h    P CALL 193E
5EC5h  b9 80 07             FDECh:0005h    P MOV CX, 0780
5EC8h  33 c0                FDECh:0008h    P XOR AX, AX
5ECAh  b0 20                FDECh:000Ah    P MOV AL, 20
5ECCh  e8 8e ba             FDECh:000Ch    P CALL 195D
5ECFh  e2 fb                FDECh:000Fh    P LOOP 5ECC
5ED1h  59                   FDEDh:0001h    P POP CX
5ED2h  58                   FDEDh:0002h    P POP AX
5ED3h  c3                   FDEDh:0003h    P RETN
5ED4h  3c 08                FDEDh:0004h    P CMP AL, 08
5ED6h  74 08                FDEDh:0006h    P JZ 5EE0
5ED8h  3c 07                FDEDh:0008h    P CMP AL, 07
5EDAh  74 04                FDEDh:000Ah    P JZ 5EE0
5EDCh  3c 06                FDEDh:000Ch    P CMP AL, 06
5EDEh  75 01                FDEDh:000Eh    P JNZ 5EE1
5EE0h  c3                   FDEEh:0000h    P RETN
5EE1h  1e                   FDEEh:0001h    P PUSH DS
5EE2h  53                   FDEEh:0002h    P PUSH BX
5EE3h  51                   FDEEh:0003h    P PUSH CX
5EE4h  56                   FDEEh:0004h    P PUSH SI
5EE5h  50                   FDEEh:0005h    P PUSH AX
5EE6h  b8 00 02             FDEEh:0006h    P MOV AX, 0200
5EE9h  e8 52 ba             FDEEh:0009h    P CALL 193E
5EECh  b8 d7 0e             FDEEh:000Ch    P MOV AX, 0ED7
5EEFh  b9 0e 00             FDEEh:000Fh    P MOV CX, 000E
5EF2h  e8 64 bb             FDEFh:0002h    P CALL 1A59
5EF5h  5e                   FDEFh:0005h    P POP SI
5EF6h  56                   FDEFh:0006h    P PUSH SI
5EF7h  b8 00 f8             FDEFh:0007h    P MOV AX, F800
5EFAh  8e d8                FDEFh:000Ah    P MOV DS, AX
5EFCh  bb fa 0e             FDEFh:000Ch    P MOV BX, 0EFA
5EFFh  d1 e6                FDEFh:000Fh    P SHL SI, 1
5F01h  8b 00                FDF0h:0001h    P MOV AX, WORD [BX+SI]
5F03h  05 03 00             FDF0h:0003h    P ADD AX, 0003
5F06h  b9 ff ff             FDF0h:0006h    P MOV CX, FFFF
5F09h  e8 4d bb             FDF0h:0009h    P CALL 1A59
5F0Ch  58                   FDF0h:000Ch    P POP AX
5F0Dh  5e                   FDF0h:000Dh    P POP SI
5F0Eh  59                   FDF0h:000Eh    P POP CX
5F0Fh  5b                   FDF0h:000Fh    P POP BX
5F10h  1f                   FDF1h:0000h    P POP DS
5F11h  c3                   FDF1h:0001h    P RETN
5F12h  60                   FDF1h:0002h    P PUSHA
5F13h  b8 00 02             FDF1h:0003h    P MOV AX, 0200
5F16h  e8 25 ba             FDF1h:0006h    P CALL 193E
5F19h  b8 75 12             FDF1h:0009h    P MOV AX, 1275
5F1Ch  b9 14 00             FDF1h:000Ch    P MOV CX, 0014
5F1Fh  e8 37 bb             FDF1h:000Fh    P CALL 1A59
5F22h  61                   FDF2h:0002h    P POPA
5F23h  33 c0                FDF2h:0003h    P XOR AX, AX
5F25h  8e c0                FDF2h:0005h    P MOV ES, AX
5F27h  26 a0 67 00          FDF2h:0007h    P MOV AL, [ES:0067]
5F2Bh  60                   FDF2h:000Bh    P PUSHA
5F2Ch  e8 2e ba             FDF2h:000Ch    P CALL 195D
5F2Fh  61                   FDF2h:000Fh    P POPA
5F30h  b0 00                FDF3h:0000h    P MOV AL, 00
5F32h  a2 00 00             FDF3h:0002h    P MOV [0000], AL
5F35h  a2 01 00             FDF3h:0005h    P MOV [0001], AL
5F38h  c6 06 02 00 01       FDF3h:0008h    P MOV BYTE [0002], 01
5F3Dh  e8 2a f9             FDF3h:000Dh    P CALL 586A
5F40h  73 03                FDF4h:0000h    P JNC 5F45
5F42h  e9 98 02             FDF4h:0002h    P JMPN 61DD
5F45h  8c d8                FDF4h:0005h    P MOV AX, DS
5F47h  bb 18 01             FDF4h:0007h    P MOV BX, 0118
5F4Ah  e8 06 fe             FDF4h:000Ah    P CALL 5D53
5F4Dh  bb 00 02             FDF4h:000Dh    P MOV BX, 0200
5F50h  b0 8c                FDF5h:0000h    P MOV AL, 8C
5F52h  e8 4d f9             FDF5h:0002h    P CALL 58A2
5F55h  73 03                FDF5h:0005h    P JNC 5F5A
5F57h  e9 83 02             FDF5h:0007h    P JMPN 61DD
5F5Ah  b8 00 f8             FDF5h:000Ah    P MOV AX, F800
5F5Dh  8e c0                FDF5h:000Dh    P MOV ES, AX
5F5Fh  b9 08 00             FDF5h:000Fh    P MOV CX, 0008
5F62h  be 1b 01             FDF6h:0002h    P MOV SI, 011B
5F65h  bf 13 13             FDF6h:0005h    P MOV DI, 1313
5F68h  8a 04                FDF6h:0008h    P MOV AL, BYTE [SI]
5F6Ah  26 3a 05             FDF6h:000Ah    P CMP AL, BYTE [ES:DI]
5F6Dh  74 03                FDF6h:000Dh    P JZ 5F72
5F6Fh  e9 b0 02             FDF6h:000Fh    P JMPN 6222
5F72h  47                   FDF7h:0002h    P INC DI
5F73h  46                   FDF7h:0003h    P INC SI
5F74h  e2 f2                FDF7h:0004h    P LOOP 5F68
5F76h  a1 34 01             FDF7h:0006h    P MOV AX, [0134]
5F79h  03 06 26 01          FDF7h:0009h    P ADD AX, WORD [0126]
5F7Dh  e8 91 03             FDF7h:000Dh    P CALL 6311
5F80h  e8 e7 f8             FDF8h:0000h    P CALL 586A
5F83h  73 03                FDF8h:0003h    P JNC 5F88
5F85h  e9 55 02             FDF8h:0005h    P JMPN 61DD
5F88h  bb 18 03             FDF8h:0008h    P MOV BX, 0318
5F8Bh  8c d8                FDF8h:000Bh    P MOV AX, DS
5F8Dh  e8 c3 fd             FDF8h:000Dh    P CALL 5D53
5F90h  a1 2e 01             FDF9h:0000h    P MOV AX, [012E]
5F93h  33 d2                FDF9h:0003h    P XOR DX, DX
5F95h  f7 26 23 01          FDF9h:0005h    P MUL WORD [0123]
5F99h  8b d8                FDF9h:0009h    P MOV BX, AX
5F9Bh  b0 9c                FDF9h:000Bh    P MOV AL, 9C
5F9Dh  80 3e 01 00 00       FDF9h:000Dh    P CMP BYTE [0001], 00
5FA2h  74 02                FDFAh:0002h    P JZ 5FA6
5FA4h  0c 02                FDFAh:0004h    P OR AL, 02
5FA6h  e8 f9 f8             FDFAh:0006h    P CALL 58A2
5FA9h  73 03                FDFAh:0009h    P JNC 5FAE
5FABh  e9 2f 02             FDFAh:000Bh    P JMPN 61DD
5FAEh  a0 28 01             FDFAh:000Eh    P MOV AL, [0128]
5FB1h  98                   FDFBh:0001h    P CBW
5FB2h  f7 26 2e 01          FDFBh:0002h    P MUL WORD [012E]
5FB6h  03 06 34 01          FDFBh:0006h    P ADD AX, WORD [0134]
5FBAh  03 06 26 01          FDFBh:000Ah    P ADD AX, WORD [0126]
5FBEh  a3 3a 01             FDFBh:000Eh    P MOV [013A], AX
5FC1h  a3 36 01             FDFCh:0001h    P MOV [0136], AX
5FC4h  b8 20 00             FDFCh:0004h    P MOV AX, 0020
5FC7h  33 d2                FDFCh:0007h    P XOR DX, DX
5FC9h  f7 26 29 01          FDFCh:0009h    P MUL WORD [0129]
5FCDh  8b 1e 23 01          FDFCh:000Dh    P MOV BX, WORD [0123]
5FD1h  03 c3                FDFDh:0001h    P ADD AX, BX
5FD3h  48                   FDFDh:0003h    P DEC AX
5FD4h  f7 f3                FDFDh:0004h    P DIV BX
5FD6h  01 06 36 01          FDFDh:0006h    P ADD WORD [0136], AX
5FDAh  a1 3a 01             FDFDh:000Ah    P MOV AX, [013A]
5FDDh  e8 31 03             FDFDh:000Dh    P CALL 6311
5FE0h  e8 87 f8             FDFEh:0000h    P CALL 586A
5FE3h  73 03                FDFEh:0003h    P JNC 5FE8
5FE5h  e9 f5 01             FDFEh:0005h    P JMPN 61DD
5FE8h  a1 36 01             FDFEh:0008h    P MOV AX, [0136]
5FEBh  2b 06 3a 01          FDFEh:000Bh    P SUB AX, WORD [013A]
5FEFh  a3 3e 01             FDFEh:000Fh    P MOV [013E], AX
5FF2h  8c d8                FDFFh:0002h    P MOV AX, DS
5FF4h  a3 40 01             FDFFh:0004h    P MOV [0140], AX
5FF7h  bb 18 11             FDFFh:0007h    P MOV BX, 1118
5FFAh  a1 40 01             FDFFh:000Ah    P MOV AX, [0140]
5FFDh  e8 53 fd             FDFFh:000Dh    P CALL 5D53
6000h  a1 30 01             FE00h:0000h    P MOV AX, [0130]
6003h  32 ff                FE00h:0003h    P XOR BH, BH
6005h  8a 1e 02 00          FE00h:0005h    P MOV BL, BYTE [0002]
6009h  2b c3                FE00h:0009h    P SUB AX, BX
600Bh  40                   FE00h:000Bh    P INC AX
600Ch  3b 06 3e 01          FE00h:000Ch    P CMP AX, WORD [013E]
6010h  76 03                FE01h:0000h    P JBE 6015
6012h  a1 3e 01             FE01h:0002h    P MOV AX, [013E]
6015h  50                   FE01h:0005h    P PUSH AX
6016h  33 d2                FE01h:0006h    P XOR DX, DX
6018h  f7 26 23 01          FE01h:0008h    P MUL WORD [0123]
601Ch  8b d8                FE01h:000Ch    P MOV BX, AX
601Eh  b0 9c                FE01h:000Eh    P MOV AL, 9C
6020h  80 3e 01 00 00       FE02h:0000h    P CMP BYTE [0001], 00
6025h  74 02                FE02h:0005h    P JZ 6029
6027h  0c 02                FE02h:0007h    P OR AL, 02
6029h  e8 76 f8             FE02h:0009h    P CALL 58A2
602Ch  58                   FE02h:000Ch    P POP AX
602Dh  73 03                FE02h:000Dh    P JNC 6032
602Fh  e9 ab 01             FE02h:000Fh    P JMPN 61DD
6032h  01 06 3a 01          FE03h:0002h    P ADD WORD [013A], AX
6036h  29 06 3e 01          FE03h:0006h    P SUB WORD [013E], AX
603Ah  83 3e 3e 01 00       FE03h:000Ah    P CMP WORD [013E], +00
603Fh  76 20                FE03h:000Fh    P JBE 6061
6041h  01 06 3a 01          FE04h:0001h    P ADD WORD [013A], AX
6045h  33 d2                FE04h:0005h    P XOR DX, DX
6047h  f7 26 23 01          FE04h:0007h    P MUL WORD [0123]
604Bh  b1 04                FE04h:000Bh    P MOV CL, 04
604Dh  d3 e8                FE04h:000Dh    P SHR AX, CL
604Fh  01 06 40 01          FE04h:000Fh    P ADD WORD [0140], AX
6053h  a1 3a 01             FE05h:0003h    P MOV AX, [013A]
6056h  e8 b8 02             FE05h:0006h    P CALL 6311
6059h  e8 0e f8             FE05h:0009h    P CALL 586A
605Ch  73 99                FE05h:000Ch    P JNC 5FF7
605Eh  e9 7c 01             FE05h:000Eh    P JMPN 61DD
6061h  bb 18 11             FE06h:0001h    P MOV BX, 1118
6064h  8b 0e 29 01          FE06h:0004h    P MOV CX, WORD [0129]
6068h  8b f3                FE06h:0008h    P MOV SI, BX
606Ah  80 3c 00             FE06h:000Ah    P CMP BYTE [SI], 00
606Dh  74 29                FE06h:000Dh    P JZ 6098
606Fh  51                   FE06h:000Fh    P PUSH CX
6070h  80 3c e5             FE07h:0000h    P CMP BYTE [SI], E5
6073h  74 26                FE07h:0003h    P JZ 609B
6075h  b8 00 f8             FE07h:0005h    P MOV AX, F800
6078h  8e c0                FE07h:0008h    P MOV ES, AX
607Ah  b9 0b 00             FE07h:000Ah    P MOV CX, 000B
607Dh  bf 08 13             FE07h:000Dh    P MOV DI, 1308
6080h  f3 a6                FE08h:0000h    P REP CMPSB
6082h  75 17                FE08h:0002h    P JNZ 609B
6084h  b9 20 00             FE08h:0004h    P MOV CX, 0020
6087h  bf f8 00             FE08h:0007h    P MOV DI, 00F8
608Ah  8b f3                FE08h:000Ah    P MOV SI, BX
608Ch  06                   FE08h:000Ch    P PUSH ES
608Dh  8c d8                FE08h:000Dh    P MOV AX, DS
608Fh  8e c0                FE08h:000Fh    P MOV ES, AX
6091h  f3 a4                FE09h:0001h    P REP MOVSB
6093h  07                   FE09h:0003h    P POP ES
6094h  59                   FE09h:0004h    P POP CX
6095h  e9 09 00             FE09h:0005h    P JMPN 60A1
6098h  e9 5d 01             FE09h:0008h    P JMPN 61F8
609Bh  83 c3 20             FE09h:000Bh    P ADD BX, +20
609Eh  59                   FE09h:000Eh    P POP CX
609Fh  e2 c7                FE09h:000Fh    P LOOP 6068
60A1h  a1 14 01             FE0Ah:0001h    P MOV AX, [0114]
60A4h  8b 16 16 01          FE0Ah:0004h    P MOV DX, WORD [0116]
60A8h  f7 36 23 01          FE0Ah:0008h    P DIV WORD [0123]
60ACh  40                   FE0Ah:000Ch    P INC AX
60ADh  a3 38 01             FE0Ah:000Dh    P MOV [0138], AX
60B0h  8c d8                FE0Bh:0000h    P MOV AX, DS
60B2h  bb 18 11             FE0Bh:0002h    P MOV BX, 1118
60B5h  e8 9b fc             FE0Bh:0005h    P CALL 5D53
60B8h  a1 12 01             FE0Bh:0008h    P MOV AX, [0112]
60BBh  a3 3c 01             FE0Bh:000Bh    P MOV [013C], AX
60BEh  3d f7 0f             FE0Bh:000Eh    P CMP AX, 0FF7
60C1h  73 d5                FE0Ch:0001h    P JNC 6098
60C3h  2d 02 00             FE0Ch:0003h    P SUB AX, 0002
60C6h  8a 0e 25 01          FE0Ch:0006h    P MOV CL, BYTE [0125]
60CAh  32 ed                FE0Ch:000Ah    P XOR CH, CH
60CCh  f7 e1                FE0Ch:000Ch    P MUL CX
60CEh  03 06 36 01          FE0Ch:000Eh    P ADD AX, WORD [0136]
60D2h  e8 3c 02             FE0Dh:0002h    P CALL 6311
60D5h  e8 92 f7             FE0Dh:0005h    P CALL 586A
60D8h  73 03                FE0Dh:0008h    P JNC 60DD
60DAh  e9 00 01             FE0Dh:000Ah    P JMPN 61DD
60DDh  b0 9c                FE0Dh:000Dh    P MOV AL, 9C
60DFh  80 3e 01 00 00       FE0Dh:000Fh    P CMP BYTE [0001], 00
60E4h  74 02                FE0Eh:0004h    P JZ 60E8
60E6h  0c 02                FE0Eh:0006h    P OR AL, 02
60E8h  8b 1e 23 01          FE0Eh:0008h    P MOV BX, WORD [0123]
60ECh  e8 b3 f7             FE0Eh:000Ch    P CALL 58A2
60EFh  73 03                FE0Eh:000Fh    P JNC 60F4
60F1h  e9 e9 00             FE0Fh:0001h    P JMPN 61DD
60F4h  e8 36 02             FE0Fh:0004h    P CALL 632D
60F7h  73 03                FE0Fh:0007h    P JNC 60FC
60F9h  e9 11 01             FE0Fh:0009h    P JMPN 620D
60FCh  a1 cc 5b             FE0Fh:000Ch    P MOV AX, [5BCC]
60FFh  32 ff                FE0Fh:000Fh    P XOR BH, BH
6101h  b3 02                FE10h:0001h    P MOV BL, 02
6103h  f7 e3                FE10h:0003h    P MUL BX
6105h  a3 46 01             FE10h:0005h    P MOV [0146], AX
6108h  a1 ce 5b             FE10h:0008h    P MOV AX, [5BCE]
610Bh  32 ff                FE10h:000Bh    P XOR BH, BH
610Dh  b3 02                FE10h:000Dh    P MOV BL, 02
610Fh  f7 e3                FE10h:000Fh    P MUL BX
6111h  a3 48 01             FE11h:0001h    P MOV [0148], AX
6114h  c7 06 4a 01 00 00    FE11h:0004h    P MOV WORD [014A], 0000
611Ah  a1 23 01             FE11h:000Ah    P MOV AX, [0123]
611Dh  8a 1e 25 01          FE11h:000Dh    P MOV BL, BYTE [0125]
6121h  32 ff                FE12h:0001h    P XOR BH, BH
6123h  f7 e3                FE12h:0003h    P MUL BX
6125h  a3 44 01             FE12h:0005h    P MOV [0144], AX
6128h  a1 3c 01             FE12h:0008h    P MOV AX, [013C]
612Bh  3d f7 0f             FE12h:000Bh    P CMP AX, 0FF7
612Eh  73 58                FE12h:000Eh    P JNC 6188
6130h  2d 02 00             FE13h:0000h    P SUB AX, 0002
6133h  8a 0e 25 01          FE13h:0003h    P MOV CL, BYTE [0125]
6137h  32 ed                FE13h:0007h    P XOR CH, CH
6139h  f7 e1                FE13h:0009h    P MUL CX
613Bh  03 06 36 01          FE13h:000Bh    P ADD AX, WORD [0136]
613Fh  e8 cf 01             FE13h:000Fh    P CALL 6311
6142h  e8 25 f7             FE14h:0002h    P CALL 586A
6145h  73 03                FE14h:0005h    P JNC 614A
6147h  e9 93 00             FE14h:0007h    P JMPN 61DD
614Ah  e8 3e 01             FE14h:000Ah    P CALL 628B
614Dh  a1 c6 5b             FE14h:000Dh    P MOV AX, [5BC6]
6150h  bb 00 00             FE15h:0000h    P MOV BX, 0000
6153h  e8 fd fb             FE15h:0003h    P CALL 5D53
6156h  8b 1e 42 01          FE15h:0006h    P MOV BX, WORD [0142]
615Ah  83 fb 00             FE15h:000Ah    P CMP BX, +00
615Dh  75 03                FE15h:000Dh    P JNZ 6162
615Fh  e9 81 00             FE15h:000Fh    P JMPN 61E3
6162h  b0 9c                FE16h:0002h    P MOV AL, 9C
6164h  80 3e 01 00 00       FE16h:0004h    P CMP BYTE [0001], 00
6169h  74 02                FE16h:0009h    P JZ 616D
616Bh  0c 02                FE16h:000Bh    P OR AL, 02
616Dh  e8 32 f7             FE16h:000Dh    P CALL 58A2
6170h  73 03                FE17h:0000h    P JNC 6175
6172h  e9 68 00             FE17h:0002h    P JMPN 61DD
6175h  b9 ff ff             FE17h:0005h    P MOV CX, FFFF
6178h  e2 fe                FE17h:0008h    P LOOP 6178
617Ah  a1 42 01             FE17h:000Ah    P MOV AX, [0142]
617Dh  b1 04                FE17h:000Dh    P MOV CL, 04
617Fh  d3 e8                FE17h:000Fh    P SHR AX, CL
6181h  01 06 c6 5b          FE18h:0001h    P ADD WORD [5BC6], AX
6185h  e9 a0 ff             FE18h:0005h    P JMPN 6128
6188h  b9 64 00             FE18h:0008h    P MOV CX, 0064
618Bh  e9 ac ec             FE18h:000Bh    P JMPN 4E3A
618Eh  60 06 8b 0e 42 01 8e 06 c6 5b be 00 00 32 e4 26 ? |`...B....[...2.&|
619Eh  8a 04 01 06 4a 01 46 e2 f6 07 61 c3 60 b8 00 05 ? |....J.F...a.`...|
61AEh  e8 8d b7 a1 46 01 e8 3b b8 b8 20 05 e8 81 b7 a1 ? |....F..;.. .....|
61BEh  48 01 e8 2f b8 b8 00 08 e8 75 b7 a1 c6 5b e8 23 ? |H../.....u...[.#|
61CEh  b8 b8 00 0a e8 69 b7 a1 42 01 e8 17 b8 61 c3    ? |.....i..B....a.|
61DDh  e8 3c f3             FE1Dh:000Dh    P CALL 551C
61E0h  e9 54 00             FE1Eh:0000h    P JMPN 6237
61E3h  b8 00 30             FE1Eh:0003h    P MOV AX, 3000
61E6h  e8 55 b7             FE1Eh:0006h    P CALL 193E
61E9h  b8 c5 12             FE1Eh:0009h    P MOV AX, 12C5
61ECh  b9 ff ff             FE1Eh:000Ch    P MOV CX, FFFF
61EFh  e8 67 b8             FE1Eh:000Fh    P CALL 1A59
61F2h  e8 4d f6             FE1Fh:0002h    P CALL 5842
61F5h  e9 3f 00             FE1Fh:0005h    P JMPN 6237
61F8h  b8 00 30             FE1Fh:0008h    P MOV AX, 3000
61FBh  e8 40 b7             FE1Fh:000Bh    P CALL 193E
61FEh  b8 d8 12             FE1Fh:000Eh    P MOV AX, 12D8
6201h  b9 ff ff             FE20h:0001h    P MOV CX, FFFF
6204h  e8 52 b8             FE20h:0004h    P CALL 1A59
6207h  e8 38 f6             FE20h:0007h    P CALL 5842
620Ah  e9 2a 00             FE20h:000Ah    P JMPN 6237
620Dh  b8 01 30             FE20h:000Dh    P MOV AX, 3001
6210h  e8 2b b7             FE21h:0000h    P CALL 193E
6213h  b8 89 12             FE21h:0003h    P MOV AX, 1289
6216h  b9 ff ff             FE21h:0006h    P MOV CX, FFFF
6219h  e8 3d b8             FE21h:0009h    P CALL 1A59
621Ch  e8 23 f6             FE21h:000Ch    P CALL 5842
621Fh  e9 15 00             FE21h:000Fh    P JMPN 6237
6222h  b8 00 30             FE22h:0002h    P MOV AX, 3000
6225h  e8 16 b7             FE22h:0005h    P CALL 193E
6228h  b8 ec 12             FE22h:0008h    P MOV AX, 12EC
622Bh  b9 ff ff             FE22h:000Bh    P MOV CX, FFFF
622Eh  e8 28 b8             FE22h:000Eh    P CALL 1A59
6231h  e8 0e f6             FE23h:0001h    P CALL 5842
6234h  e9 00 00             FE23h:0004h    P JMPN 6237
6237h  b9 0f 00             FE23h:0007h    P MOV CX, 000F
623Ah  51                   FE23h:000Ah    P PUSH CX
623Bh  b9 ff ff             FE23h:000Bh    P MOV CX, FFFF
623Eh  e2 fe                FE23h:000Eh    P LOOP 623E
6240h  59                   FE24h:0000h    P POP CX
6241h  e2 f7                FE24h:0001h    P LOOP 623A
6243h  33 c0                FE24h:0003h    P XOR AX, AX
6245h  8e c0                FE24h:0005h    P MOV ES, AX
6247h  b0 51                FE24h:0007h    P MOV AL, 51
6249h  26 a2 67 00          FE24h:0009h    P MOV [ES:0067], AL
624Dh  26 8b 1e 58 00       FE24h:000Dh    P MOV BX, WORD [ES:0058]
6252h  26 a1 5a 00          FE25h:0002h    P MOV AX, [ES:005A]
6256h  b1 0c                FE25h:0006h    P MOV CL, 0C
6258h  d3 e0                FE25h:0008h    P SHL AX, CL
625Ah  f9                   FE25h:000Ah    P STC
625Bh  8e c0                FE25h:000Bh    P MOV ES, AX
625Dh  2e ff 2e 52 4c       FE25h:000Dh    P JMPF WORD [CS:4C52]
6262h  00 00 ff ff a1 3c 01                            ? |.....<.|
6269h  33 d2                FE26h:0009h    P XOR DX, DX
626Bh  bb 02 00             FE26h:000Bh    P MOV BX, 0002
626Eh  f7 f3                FE26h:000Eh    P DIV BX
6270h  03 06 3c 01          FE27h:0000h    P ADD AX, WORD [013C]
6274h  05 18 03             FE27h:0004h    P ADD AX, 0318
6277h  8b d8                FE27h:0007h    P MOV BX, AX
6279h  8b 07                FE27h:0009h    P MOV AX, WORD [BX]
627Bh  83 fa 00             FE27h:000Bh    P CMP DX, +00
627Eh  74 04                FE27h:000Eh    P JZ 6284
6280h  b1 04                FE28h:0000h    P MOV CL, 04
6282h  d3 e8                FE28h:0002h    P SHR AX, CL
6284h  25 ff 0f             FE28h:0004h    P AND AX, 0FFF
6287h  a3 3c 01             FE28h:0007h    P MOV [013C], AX
628Ah  c3                   FE28h:000Ah    P RETN
628Bh  a1 30 01             FE28h:000Bh    P MOV AX, [0130]
628Eh  8a 1e 02 00          FE28h:000Eh    P MOV BL, BYTE [0002]
6292h  32 ff                FE29h:0002h    P XOR BH, BH
6294h  2b c3                FE29h:0004h    P SUB AX, BX
6296h  40                   FE29h:0006h    P INC AX
6297h  33 d2                FE29h:0007h    P XOR DX, DX
6299h  8a 1e 25 01          FE29h:0009h    P MOV BL, BYTE [0125]
629Dh  32 ff                FE29h:000Dh    P XOR BH, BH
629Fh  f7 f3                FE29h:000Fh    P DIV BX
62A1h  c7 06 42 01 00 00    FE2Ah:0001h    P MOV WORD [0142], 0000
62A7h  8b c8                FE2Ah:0007h    P MOV CX, AX
62A9h  51                   FE2Ah:0009h    P PUSH CX
62AAh  ff 36 3c 01          FE2Ah:000Ah    P PUSH WORD [013C]
62AEh  8b 1e 44 01          FE2Ah:000Eh    P MOV BX, WORD [0144]
62B2h  e8 1e 00             FE2Bh:0002h    P CALL 62D3
62B5h  73 07                FE2Bh:0005h    P JNC 62BE
62B7h  59                   FE2Bh:0007h    P POP CX
62B8h  59                   FE2Bh:0008h    P POP CX
62B9h  8b 1e 42 01          FE2Bh:0009h    P MOV BX, WORD [0142]
62BDh  c3                   FE2Bh:000Dh    P RETN
62BEh  01 1e 42 01          FE2Bh:000Eh    P ADD WORD [0142], BX
62C2h  e8 a1 ff             FE2Ch:0002h    P CALL 6266
62C5h  58                   FE2Ch:0005h    P POP AX
62C6h  40                   FE2Ch:0006h    P INC AX
62C7h  3b 06 3c 01          FE2Ch:0007h    P CMP AX, WORD [013C]
62CBh  59                   FE2Ch:000Bh    P POP CX
62CCh  e1 db                FE2Ch:000Ch    P LOOPZ 62A9
62CEh  8b 1e 42 01          FE2Ch:000Eh    P MOV BX, WORD [0142]
62D2h  c3                   FE2Dh:0002h    P RETN
62D3h  60                   FE2Dh:0003h    P PUSHA
62D4h  83 3e 46 01 00       FE2Dh:0004h    P CMP WORD [0146], +00
62D9h  75 2c                FE2Dh:0009h    P JNZ 6307
62DBh  83 3e 42 01 00       FE2Dh:000Bh    P CMP WORD [0142], +00
62E0h  75 2c                FE2Eh:0000h    P JNZ 630E
62E2h  83 3e 48 01 00       FE2Eh:0002h    P CMP WORD [0148], +00
62E7h  74 25                FE2Eh:0007h    P JZ 630E
62E9h  a1 48 01             FE2Eh:0009h    P MOV AX, [0148]
62ECh  a3 46 01             FE2Eh:000Ch    P MOV [0146], AX
62EFh  c7 06 48 01 00 00    FE2Eh:000Fh    P MOV WORD [0148], 0000
62F5h  c6 06 d0 5b ff       FE2Fh:0005h    P MOV BYTE [5BD0], FF
62FAh  b8 00 70             FE2Fh:000Ah    P MOV AX, 7000
62FDh  b1 04                FE2Fh:000Dh    P MOV CL, 04
62FFh  d3 e8                FE2Fh:000Fh    P SHR AX, CL
6301h  05 00 3a             FE30h:0001h    P ADD AX, 3A00
6304h  a3 c6 5b             FE30h:0004h    P MOV [5BC6], AX
6307h  ff 0e 46 01          FE30h:0007h    P DEC WORD [0146]
630Bh  61                   FE30h:000Bh    P POPA
630Ch  f8                   FE30h:000Ch    P CLC
630Dh  c3                   FE30h:000Dh    P RETN
630Eh  61                   FE30h:000Eh    P POPA
630Fh  f9                   FE30h:000Fh    P STC
6310h  c3                   FE31h:0000h    P RETN
6311h  33 d2                FE31h:0001h    P XOR DX, DX
6313h  f7 36 30 01          FE31h:0003h    P DIV WORD [0130]
6317h  fe c2                FE31h:0007h    P INC DL
6319h  88 16 02 00          FE31h:0009h    P MOV BYTE [0002], DL
631Dh  8b d0                FE31h:000Dh    P MOV DX, AX
631Fh  d1 e8                FE31h:000Fh    P SHR AX, 1
6321h  81 e2 01 00          FE32h:0001h    P AND DX, 0001
6325h  a2 00 00             FE32h:0005h    P MOV [0000], AL
6328h  88 16 01 00          FE32h:0008h    P MOV BYTE [0001], DL
632Ch  c3                   FE32h:000Ch    P RETN
632Dh  bf 18 11             FE32h:000Dh    P MOV DI, 1118
6330h  80 3d 01             FE33h:0000h    P CMP BYTE [DI], 01
6333h  75 32                FE33h:0003h    P JNZ 6367
6335h  8b 5d 01             FE33h:0005h    P MOV BX, WORD [DI+01]
6338h  8b 45 03             FE33h:0008h    P MOV AX, WORD [DI+03]
633Bh  03 d8                FE33h:000Bh    P ADD BX, AX
633Dh  a3 c2 5b             FE33h:000Dh    P MOV [5BC2], AX
6340h  c7 06 c0 5b 00 00    FE34h:0000h    P MOV WORD [5BC0], 0000
6346h  2d 08 00             FE34h:0006h    P SUB AX, 0008
6349h  a3 c6 5b             FE34h:0009h    P MOV [5BC6], AX
634Ch  c7 06 c8 5b 00 00    FE34h:000Ch    P MOV WORD [5BC8], 0000
6352h  8b 45 0c             FE35h:0002h    P MOV AX, WORD [DI+0C]
6355h  3b c3                FE35h:0005h    P CMP AX, BX
6357h  75 0e                FE35h:0007h    P JNZ 6367
6359h  a3 c4 5b             FE35h:0009h    P MOV [5BC4], AX
635Ch  e8 e1 e3             FE35h:000Ch    P CALL 4740
635Fh  c7 06 ca 5b 00 00    FE35h:000Fh    P MOV WORD [5BCA], 0000
6365h  f8                   FE36h:0005h    P CLC
6366h  c3                   FE36h:0006h    P RETN
6367h  f9                   FE36h:0007h    P STC
6368h  c3                   FE36h:0008h    P RETN
6369h  b9 60 00 bb 92 64 33 c0 50 b2 20 f6 f2 86 c4 60 ? |.`...d3.P. ....`|
6379h  e8 ef f9 88 07 61 58 43 40 e2 ed                ? |.....aXC@..|
6384h  c3                   FE38h:0004h    P RETN
6385h  b9 5f 00 bb 93 64 33 c0 fe c0 50 b2 20 f6 f2 86 ? |._...d3...P. ...|
6395h  c4 60 8a 0f e8 8b 00 61 58 43 fe c0 e2 ec c3 50 ? |.`.....aXC.....P|
63A5h  b8 00 00 b3 00 b7 03 b9 20 00 50 e8 b8 f9 02 d8 ? |........ .P.....|
63B5h  58 fe c0 e2 f5 fe c4 b0 00 b9 20 00 fe cf 75 ea ? |X......... ...u.|
63C5h  80 fb aa 74 03 f9 58 c3 f8 58 c3 b9 5f 00 ba 93 ? |...t..X..X.._...|
63D5h  64 bb 1c 13 26 8b 07 53 8b da 89 07 5b 42 43 e2 ? |d...&..S....[BC.|
63E5h  f3 c3 8b ed b4 00 e8 a1 f9 e8 27 00 b4 01 e8 99 ? |..........'.....|
63F5h  f9 e8 1f 00 b4 02 e8 91 f9 e8 17 00 b4 03 e8 89 ? |................|
6405h  f9 e8 0f 00 b4 00 e8 81 f9 ba 80 00 b0 0a ee 42 ? |...............B|
6415h  42 ee c3 ba 80 00 32 c0 b9 40 00 ee 83 c2 02 e2 ? |B.....2..@......|
6425h  fa c3 52 53 51 50 e8 3d f9 8a d8 b4 00 b0 00 e8 ? |..RSQP.=........|
6435h  34 f9 8a f8 58 50 e8 51 f9 58 ba 80 00 d0 e0 d0 ? |4...XP.Q.X......|
6445h  e0 32 e4 03 d0 59 51 8a c1 b1 04 d2 e8 ee 59 8a ? |.2...YQ.......Y.|
6455h  c1 24 0f 83 c2 02 ee 2a d9 02 fb b4 00          ? |.$.....*.....|
6462h  e8 2a f9             FE46h:0002h    P CALL 5D8F
6465h  ba 80 00             FE46h:0005h    P MOV DX, 0080
6468h  8a c7                FE46h:0008h    P MOV AL, BH
646Ah  b1 04                FE46h:000Ah    P MOV CL, 04
646Ch  d2 e8                FE46h:000Ch    P SHR AL, CL
646Eh  ee                   FE46h:000Eh    P OUT DX, AL
646Fh  8a c7                FE46h:000Fh    P MOV AL, BH
6471h  24 0f                FE47h:0001h    P AND AL, 0F
6473h  83 c2 02             FE47h:0003h    P ADD DX, +02
6476h  ee                   FE47h:0006h    P OUT DX, AL
6477h  5b                   FE47h:0007h    P POP BX
6478h  5a                   FE47h:0008h    P POP DX
6479h  c3                   FE47h:0009h    P RETN
647Ah  e8 3d fa e8 7d 03                               ? |.=..}.|
6480h  b8 00 00             FE48h:0000h    P MOV AX, 0000
6483h  e8 b8 b4             FE48h:0003h    P CALL 193E
6486h  b8 c9 0d             FE48h:0006h    P MOV AX, 0DC9
6489h  b9 ff ff             FE48h:0009h    P MOV CX, FFFF
648Ch  e8 ca b5             FE48h:000Ch    P CALL 1A59
648Fh  b8 00 02             FE48h:000Fh    P MOV AX, 0200
6492h  a3 8f 64             FE49h:0002h    P MOV [648F], AX
6495h  e8 a6 b4             FE49h:0005h    P CALL 193E
6498h  b8 5c 15             FE49h:0008h    P MOV AX, 155C
649Bh  b9 ff ff             FE49h:000Bh    P MOV CX, FFFF
649Eh  e8 b8 b5             FE49h:000Eh    P CALL 1A59
64A1h  81 06 8f 64 00 02    FE4Ah:0001h    P ADD WORD [648F], 0200
64A7h  bf 7b 13             FE4Ah:0007h    P MOV DI, 137B
64AAh  a1 8f 64             FE4Ah:000Ah    P MOV AX, [648F]
64ADh  e8 8e b4             FE4Ah:000Dh    P CALL 193E
64B0h  26 80 3d ff          FE4Bh:0000h    P CMP BYTE [ES:DI], FF
64B4h  74 39                FE4Bh:0004h    P JZ 64EF
64B6h  8b c7                FE4Bh:0006h    P MOV AX, DI
64B8h  b9 ff ff             FE4Bh:0008h    P MOV CX, FFFF
64BBh  05 02 00             FE4Bh:000Bh    P ADD AX, 0002
64BEh  57                   FE4Bh:000Eh    P PUSH DI
64BFh  e8 97 b5             FE4Bh:000Fh    P CALL 1A59
64C2h  5f                   FE4Ch:0002h    P POP DI
64C3h  26 80 7d 3a 05       FE4Ch:0003h    P CMP BYTE [ES:DI+3A], 05
64C8h  74 1a                FE4Ch:0008h    P JZ 64E4
64CAh  a1 8f 64             FE4Ch:000Ah    P MOV AX, [648F]
64CDh  05 36 00             FE4Ch:000Dh    P ADD AX, 0036
64D0h  e8 6b b4             FE4Dh:0000h    P CALL 193E
64D3h  26 8a 5d 3a          FE4Dh:0003h    P MOV BL, BYTE [ES:DI+3A]
64D7h  32 ff                FE4Dh:0007h    P XOR BH, BH
64D9h  d1 e3                FE4Dh:0009h    P SHL BX, 1
64DBh  57                   FE4Dh:000Bh    P PUSH DI
64DCh  b0 00                FE4Dh:000Ch    P MOV AL, 00
64DEh  2e ff 97 70 4f       FE4Dh:000Eh    P CALL WORD [CS:BX+4F70]
64E3h  5f                   FE4Eh:0003h    P POP DI
64E4h  83 c7 3c             FE4Eh:0004h    P ADD DI, +3C
64E7h  81 06 8f 64 00 01    FE4Eh:0007h    P ADD WORD [648F], 0100
64EDh  eb bb                FE4Eh:000Dh    P JMPS 64AA
64EFh  c3                   FE4Eh:000Fh    P RETN
64F0h  b8 e8 03 e8 7e b6 b8 00 11 e8 42 b4 b8 8b 15 b9 ? |....~.....B.....|
6500h  ff ff e8 54 b5 e8 6e b5 bf 7b 13 26 38 45 3b 74 ? |...T..n..{.&8E;t|
6510h  0b 83 c7 3c 26 80 3d ff 75 f1 eb d4 57 e8 9a f9 ? |...<&.=.u...W...|
6520h  5f 57 26 80 7d 3b 33 75 03                      ? |_W&.};3u.|
6529h  e8 d1 02             FE52h:0009h    P CALL 67FD
652Ch  b8 00 00             FE52h:000Ch    P MOV AX, 0000
652Fh  e8 0c b4             FE52h:000Fh    P CALL 193E
6532h  b8 c9 0d             FE53h:0002h    P MOV AX, 0DC9
6535h  b9 ff ff             FE53h:0005h    P MOV CX, FFFF
6538h  e8 1e b5             FE53h:0008h    P CALL 1A59
653Bh  5f                   FE53h:000Bh    P POP DI
653Ch  c3                   FE53h:000Ch    P RETN
653Dh  57 26 80 7d 3a 05 74 2a b8 00 11 e8 f3 b3 b8 96 ? |W&.}:.t*........|
654Dh  15 b9 ff ff e8 05 b5 b8 00 04 e8 e4 b3 5f 57 8b ? |............._W.|
655Dh  c7 05 05 00 b9 ff ff e8 f2 b4 5f 57 b8 33 04 e8 ? |.........._W.3..|
656Dh  cf b3 26 8a 5d 3a 32 ff d1 e3 b0 01 2e ff 97 70 ? |..&.]:2........p|
657Dh  4f 5f c3 7e 4f 47 50 c1 50 17 50 cd 4f 3b 51 5b ? |O_.~OGP.P.P.O;Q[|
658Dh  51 57 50 be 92 64 26 8a 05 32 e4 03 f0 8a 1c 32 ? |QWP..d&..2.....2|
659Dh  ff 58 0a c0 75 07 8b c3 e8 90 b4 5f c3 53 56 b9 ? |.X..u......_.SV.|
65ADh  01 00 b8 84 15 e8 ab c1 3d ff 00 73 06 5e 88 04 ? |........=..s.^..|
65BDh  5b 5f c3 b8 33 04 e8 78 b3 b9 1d 00 b0 20 e8 8f ? |[_..3..x..... ..|
65CDh  b3 e2 f9 b8 33 04 e8 68 b3 5e 5b 5f b0 01 eb b1 ? |....3..h.^[_....|
65DDh  57                   FE5Dh:000Dh    P PUSH DI
65DEh  50                   FE5Dh:000Eh    P PUSH AX
65DFh  be 92 64             FE5Dh:000Fh    P MOV SI, 6492
65E2h  26 8a 05             FE5Eh:0002h    P MOV AL, BYTE [ES:DI]
65E5h  32 e4                FE5Eh:0005h    P XOR AH, AH
65E7h  03 f0                FE5Eh:0007h    P ADD SI, AX
65E9h  8b 1c                FE5Eh:0009h    P MOV BX, WORD [SI]
65EBh  58                   FE5Eh:000Bh    P POP AX
65ECh  0a c0                FE5Eh:000Ch    P OR AL, AL
65EEh  75 07                FE5Eh:000Eh    P JNZ 65F7
65F0h  8b c3                FE5Fh:0000h    P MOV AX, BX
65F2h  e8 43 b4             FE5Fh:0002h    P CALL 1A38
65F5h  5f                   FE5Fh:0005h    P POP DI
65F6h  c3                   FE5Fh:0006h    P RETN
65F7h  56                   FE5Fh:0007h    P PUSH SI
65F8h  b9 01 00             FE5Fh:0008h    P MOV CX, 0001
65FBh  b8 84 15             FE5Fh:000Bh    P MOV AX, 1584
65FEh  e8 5f c1             FE5Fh:000Eh    P CALL 2760
6601h  3d 01 40             FE60h:0001h    P CMP AX, 4001
6604h  73 05                FE60h:0004h    P JNC 660B
6606h  5e                   FE60h:0006h    P POP SI
6607h  89 04                FE60h:0007h    P MOV WORD [SI], AX
6609h  5f                   FE60h:0009h    P POP DI
660Ah  c3                   FE60h:000Ah    P RETN
660Bh  b8 33 04             FE60h:000Bh    P MOV AX, 0433
660Eh  e8 2d b3             FE60h:000Eh    P CALL 193E
6611h  b9 1d 00             FE61h:0001h    P MOV CX, 001D
6614h  b0 20                FE61h:0004h    P MOV AL, 20
6616h  e8 44 b3             FE61h:0006h    P CALL 195D
6619h  e2 f9                FE61h:0009h    P LOOP 6614
661Bh  b8 33 04             FE61h:000Bh    P MOV AX, 0433
661Eh  e8 1d b3             FE61h:000Eh    P CALL 193E
6621h  5e                   FE62h:0001h    P POP SI
6622h  5f                   FE62h:0002h    P POP DI
6623h  b0 01                FE62h:0003h    P MOV AL, 01
6625h  eb b6                FE62h:0005h    P JMPS 65DD
6627h  57 50 be 92 64 26 8a 05 32 e4 03 f0 8b 1c 81 c3 ? |WP..d&..2.......|
6637h  c3 02 58 0a c0 75 07 8b c3 e8 f5 b3 5f c3 56 b9 ? |..X..u......_.V.|
6647h  01 00 b8 84 15 e8 11 c1 2d c3 02 5e 89 04 5f c3 ? |........-..^.._.|
6657h  57                   FE65h:0007h    P PUSH DI
6658h  50                   FE65h:0008h    P PUSH AX
6659h  be 92 64             FE65h:0009h    P MOV SI, 6492
665Ch  26 8a 05             FE65h:000Ch    P MOV AL, BYTE [ES:DI]
665Fh  32 e4                FE65h:000Fh    P XOR AH, AH
6661h  03 f0                FE66h:0001h    P ADD SI, AX
6663h  56                   FE66h:0003h    P PUSH SI
6664h  8a 04                FE66h:0004h    P MOV AL, BYTE [SI]
6666h  26 22 45 01          FE66h:0006h    P AND AL, BYTE [ES:DI+01]
666Ah  b8 81 15             FE66h:000Ah    P MOV AX, 1581
666Dh  74 03                FE66h:000Dh    P JZ 6672
666Fh  b8 7e 15             FE66h:000Fh    P MOV AX, 157E
6672h  b9 01 00             FE67h:0002h    P MOV CX, 0001
6675h  e8 e1 b3             FE67h:0005h    P CALL 1A59
6678h  5e                   FE67h:0008h    P POP SI
6679h  58                   FE67h:0009h    P POP AX
667Ah  0a c0                FE67h:000Ah    P OR AL, AL
667Ch  75 02                FE67h:000Ch    P JNZ 6680
667Eh  5f                   FE67h:000Eh    P POP DI
667Fh  c3                   FE67h:000Fh    P RETN
6680h  56                   FE68h:0000h    P PUSH SI
6681h  b0 2f                FE68h:0001h    P MOV AL, 2F
6683h  e8 d7 b2             FE68h:0003h    P CALL 195D
6686h  e8 ed b3             FE68h:0006h    P CALL 1A76
6689h  3c 0d                FE68h:0009h    P CMP AL, 0D
668Bh  74 41                FE68h:000Bh    P JZ 66CE
668Dh  50                   FE68h:000Dh    P PUSH AX
668Eh  e8 cc b2             FE68h:000Eh    P CALL 195D
6691h  e8 e2 b3             FE69h:0001h    P CALL 1A76
6694h  58                   FE69h:0004h    P POP AX
6695h  3c 4e                FE69h:0005h    P CMP AL, 4E
6697h  74 20                FE69h:0007h    P JZ 66B9
6699h  3c 59                FE69h:0009h    P CMP AL, 59
669Bh  74 28                FE69h:000Bh    P JZ 66C5
669Dh  b8 33 04             FE69h:000Dh    P MOV AX, 0433
66A0h  e8 9b b2             FE6Ah:0000h    P CALL 193E
66A3h  b9 1d 00             FE6Ah:0003h    P MOV CX, 001D
66A6h  b0 20                FE6Ah:0006h    P MOV AL, 20
66A8h  e8 b2 b2             FE6Ah:0008h    P CALL 195D
66ABh  e2 f9                FE6Ah:000Bh    P LOOP 66A6
66ADh  b8 33 04             FE6Ah:000Dh    P MOV AX, 0433
66B0h  e8 8b b2             FE6Bh:0000h    P CALL 193E
66B3h  b0 01                FE6Bh:0003h    P MOV AL, 01
66B5h  5e                   FE6Bh:0005h    P POP SI
66B6h  5f                   FE6Bh:0006h    P POP DI
66B7h  eb 9e                FE6Bh:0007h    P JMPS 6657
66B9h  5e                   FE6Bh:0009h    P POP SI
66BAh  5f                   FE6Bh:000Ah    P POP DI
66BBh  26 8a 65 01          FE6Bh:000Bh    P MOV AH, BYTE [ES:DI+01]
66BFh  80 f4 ff             FE6Bh:000Fh    P XOR AH, FF
66C2h  20 24                FE6Ch:0002h    P AND BYTE [SI], AH
66C4h  c3                   FE6Ch:0004h    P RETN
66C5h  5e                   FE6Ch:0005h    P POP SI
66C6h  5f                   FE6Ch:0006h    P POP DI
66C7h  26 8a 65 01          FE6Ch:0007h    P MOV AH, BYTE [ES:DI+01]
66CBh  08 24                FE6Ch:000Bh    P OR BYTE [SI], AH
66CDh  c3                   FE6Ch:000Dh    P RETN
66CEh  5e                   FE6Ch:000Eh    P POP SI
66CFh  5f                   FE6Ch:000Fh    P POP DI
66D0h  c3                   FE6Dh:0000h    P RETN
66D1h  57 50 be 92 64 26 8a 05 32 e4 03 f0 83 c6 20 80 ? |WP..d&..2..... .|
66E1h  3c 00 75 10 b8 85 15 b9 ff ff e8 6b b3 58 0a c0 ? |<.u........k.X..|
66F1h  75 1e 5f c3 56 b9 08 00 32 e4 8a 04 3c 20 74 08 ? |u._.V...2...< t.|
6701h  60 e8 58 b2 61 46 e2 f2 5e 58 0a c0 75 02 5f c3 ? |`.X.aF..^X..u._.|
6711h  56 b0 2f e8 46 b2 b9 08 00 be 87 64             ? |V./.F......d|
671Dh  e8 56 b3             FE71h:000Dh    P CALL 1A76
6720h  3c 0d                FE72h:0000h    P CMP AL, 0D
6722h  74 17                FE72h:0002h    P JZ 673B
6724h  88 04                FE72h:0004h    P MOV BYTE [SI], AL
6726h  e8 34 b2             FE72h:0006h    P CALL 195D
6729h  46                   FE72h:0009h    P INC SI
672Ah  e2 f1                FE72h:000Ah    P LOOP 671D
672Ch  5f                   FE72h:000Ch    P POP DI
672Dh  06                   FE72h:000Dh    P PUSH ES
672Eh  1e                   FE72h:000Eh    P PUSH DS
672Fh  07                   FE72h:000Fh    P POP ES
6730h  b9 08 00             FE73h:0000h    P MOV CX, 0008
6733h  be 87 64             FE73h:0003h    P MOV SI, 6487
6736h  f3 a4                FE73h:0006h    P REP MOVSB
6738h  07                   FE73h:0008h    P POP ES
6739h  5f                   FE73h:0009h    P POP DI
673Ah  c3                   FE73h:000Ah    P RETN
673Bh  83 f9 08             FE73h:000Bh    P CMP CX, +08
673Eh  75 03                FE73h:000Eh    P JNZ 6743
6740h  5e                   FE74h:0000h    P POP SI
6741h  5f                   FE74h:0001h    P POP DI
6742h  c3                   FE74h:0002h    P RETN
6743h  c6 04 20             FE74h:0003h    P MOV BYTE [SI], 20
6746h  46                   FE74h:0006h    P INC SI
6747h  e2 fa                FE74h:0007h    P LOOP 6743
6749h  eb e1                FE74h:0009h    P JMPS 672C
674Bh  26 80 7d 3b 4e 74 03 e8 30 fc c6 06 91 64 00 b8 ? |&.};Nt..0....d..|
675Bh  00 02 e8 de b1 b0 20 b9 40 06 e8 f5 b1 e2 fb c3 ? |...... .@.......|
676Bh  57 50 be 92 64 26 8a 05 32 e4 03 f0 8a 1c 32 ff ? |WP..d&..2.....2.|
677Bh  8b c3 e8 dd b1 58 0a c0 75 02 5f c3 56 b0 2f e8 ? |.....X..u._.V./.|
678Bh  d0 b1 e8 e6 b2 3c 0d 74 30 50 e8 c5 b1 e8 db b2 ? |.....<.t0P......|
679Bh  58 50 e8 27 00 58 73 1c b8 33 04 e8 95 b1 b9 1d ? |XP.'.Xs..3......|
67ABh  00 b0 20 e8 ac b1 e2 f9 b8 33 04 e8 85 b1 5e 5f ? |.. ......3....^_|
67BBh  b0 01 eb ac 5e 5f 88 04 c3 5e 5f c3 50 53 3c 4e ? |....^_...^_.PS<N|
67CBh  74 1b 2c 41 3c 05 7d 26 1e 50 b8 00 3a 8e d8 58 ? |t.,A<.}&.P..:..X|
67DBh  bb 2d 00 d7 1f                                  ? |.-...|

; --- [UKLAR] 67E0h-67EFh  (fysisk FE7E0h-FE7EFh, 16 B)  nået R=0 P=7  MOV=21% CTRL=7% DB=0% 1B=61% sjelden=4% FF=0% top=17% dist=65% ascii=38% memMOV=0% avgL=1.7 R=0% n=28 [statistik over 67D0h-67FFh] ---
67E0h  3c 00 74 15                                     ? |<.t.|
67E4h  f8                   FE7Eh:0004h    P ? CLC
67E5h  5b                   FE7Eh:0005h    P ? POP BX
67E6h  58                   FE7Eh:0006h    P ? POP AX
67E7h  c3                   FE7Eh:0007h    P ? RETN
67E8h  06 50 b8 00 00                                  ? |.P...|
67EDh  8e c0                FE7Eh:000Dh    P ? MOV ES, AX
67EFh  26 80 3e 5d 00 00    FE7Eh:000Fh    P ? CMP BYTE [ES:005D], 00

; --- [KODE] 67F0h-683Fh  (fysisk FE7F0h-FE83Fh, 80 B)  nået R=0 P=37  MOV=24% CTRL=16% DB=0% 1B=48% sjelden=0% FF=4% top=15% dist=62% ascii=29% memMOV=0% avgL=2.0 R=0% n=25 [statistik over 67E0h-680Fh] ---
67F5h  58                   FE7Fh:0005h    P POP AX
67F6h  07                   FE7Fh:0006h    P POP ES
67F7h  75 eb                FE7Fh:0007h    P JNZ 67E4
67F9h  f9                   FE7Fh:0009h    P STC
67FAh  5b                   FE7Fh:000Ah    P POP BX
67FBh  58                   FE7Fh:000Bh    P POP AX
67FCh  c3                   FE7Fh:000Ch    P RETN
67FDh  b8 00 14             FE7Fh:000Dh    P MOV AX, 1400
6800h  e8 3b b1             FE80h:0000h    P CALL 193E
6803h  b8 b9 15             FE80h:0003h    P MOV AX, 15B9
6806h  b9 ff ff             FE80h:0006h    P MOV CX, FFFF
6809h  e8 4d b2             FE80h:0009h    P CALL 1A59
680Ch  b8 00 15             FE80h:000Ch    P MOV AX, 1500
680Fh  05 0a 00             FE80h:000Fh    P ADD AX, 000A
6812h  e8 29 b1             FE81h:0002h    P CALL 193E
6815h  b8 fd 15             FE81h:0005h    P MOV AX, 15FD
6818h  b9 12 00             FE81h:0008h    P MOV CX, 0012
681Bh  e8 3b b2             FE81h:000Bh    P CALL 1A59
681Eh  1e                   FE81h:000Eh    P PUSH DS
681Fh  b8 00 3a             FE81h:000Fh    P MOV AX, 3A00
6822h  8e d8                FE82h:0002h    P MOV DS, AX
6824h  bb 2d 00             FE82h:0004h    P MOV BX, 002D
6827h  32 c0                FE82h:0007h    P XOR AL, AL
6829h  b9 05 00             FE82h:0009h    P MOV CX, 0005
682Ch  50                   FE82h:000Ch    P PUSH AX
682Dh  d7                   FE82h:000Dh    P XLAT
682Eh  3c 00                FE82h:000Eh    P CMP AL, 00
6830h  58                   FE83h:0000h    P POP AX
6831h  74 04                FE83h:0001h    P JZ 6837
6833h  fe c0                FE83h:0003h    P INC AL
6835h  e2 f5                FE83h:0005h    P LOOP 682C
6837h  1f                   FE83h:0007h    P POP DS
6838h  83 f9 05             FE83h:0008h    P CMP CX, +05
683Bh  74 1f                FE83h:000Bh    P JZ 685C
683Dh  b8 05 00             FE83h:000Dh    P MOV AX, 0005

; --- [UKLAR] 6840h-684Fh  (fysisk FE840h-FE84Fh, 16 B)  nået R=0 P=9  MOV=18% CTRL=7% DB=0% 1B=39% sjelden=0% FF=0% top=6% dist=71% ascii=31% memMOV=0% avgL=1.8 R=0% n=28 [statistik over 6830h-685Fh] ---
6840h  2b c1                FE84h:0000h    P ? SUB AX, CX
6842h  8b c8                FE84h:0002h    P ? MOV CX, AX
6844h  b0 41                FE84h:0004h    P ? MOV AL, 41
6846h  eb 09                FE84h:0006h    P ? JMPS 6851
6848h  51                   FE84h:0008h    P ? PUSH CX
6849h  50                   FE84h:0009h    P ? PUSH AX
684Ah  b0 2c                FE84h:000Ah    P ? MOV AL, 2C
684Ch  e8 0e b1             FE84h:000Ch    P ? CALL 195D
684Fh  58                   FE84h:000Fh    P ? POP AX

; --- [KODE] 6850h-68CFh  (fysisk FE850h-FE8CFh, 128 B)  nået R=0 P=25  MOV=19% CTRL=12% DB=0% 1B=42% sjelden=0% FF=0% top=6% dist=75% ascii=33% memMOV=0% avgL=1.9 R=0% n=26 [statistik over 6840h-686Fh] ---
6850h  59                   FE85h:0000h    P POP CX
6851h  51                   FE85h:0001h    P PUSH CX
6852h  50                   FE85h:0002h    P PUSH AX
6853h  e8 07 b1             FE85h:0003h    P CALL 195D
6856h  58                   FE85h:0006h    P POP AX
6857h  59                   FE85h:0007h    P POP CX
6858h  04 01                FE85h:0008h    P ADD AL, 01
685Ah  e2 ec                FE85h:000Ah    P LOOP 6848
685Ch  06                   FE85h:000Ch    P PUSH ES
685Dh  33 c0                FE85h:000Dh    P XOR AX, AX
685Fh  8e c0                FE85h:000Fh    P MOV ES, AX
6861h  26 80 3e 5d 00 00    FE86h:0001h    P CMP BYTE [ES:005D], 00
6867h  07                   FE86h:0007h    P POP ES
6868h  75 01                FE86h:0008h    P JNZ 686B
686Ah  c3                   FE86h:000Ah    P RETN
686Bh  b8 00 16             FE86h:000Bh    P MOV AX, 1600
686Eh  05 0a 00             FE86h:000Eh    P ADD AX, 000A
6871h  e8 ca b0             FE87h:0001h    P CALL 193E
6874h  b8 df 15             FE87h:0004h    P MOV AX, 15DF
6877h  b9 ff ff             FE87h:0007h    P MOV CX, FFFF
687Ah  e8 dc b1             FE87h:000Ah    P CALL 1A59
687Dh  c3                   FE87h:000Dh    P RETN
687Eh  1e 06 33 c0 8e c0 26 a2 67 00 26 c6 06 3b 01 00 ? |..3...&.g.&..;..|
688Eh  2e a1 00 00 8e c0 2e a1 02 00 8e d8 60 e8 06 fb ? |............`...|
689Eh  73 09 e8 44 fb e8 2a fb e8 dc fa e8 bd fa c6 06 ? |s..D..*.........|
68AEh  91 64 01 e8 c6 fb e8 39 fc e8 83 fc 80 3e 91 64 ? |.d.....9.....>.d|
68BEh  01 74 f0 33 c0 8e c0 26 a2 67 00 61 07          ? |.t.3...&.g.a.|
68CBh  1f                   FE8Ch:000Bh    P POP DS
68CCh  e9 d3 d1             FE8Ch:000Ch    P JMPN 3AA2
68CFh  ff                                              ? |.|

; --- [TOM] 68D0h-7F7Fh  (fysisk FE8D0h-FFF7Fh, 5808 B)  nået R=0 P=5774  FF=100% i blokken selv [statistik over 68D0h-68DFh] ---
68D0h  ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ? |................|
68E0h  ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ff ? |................|
68F0h  ff ff                                           ? |..|
68F2h  ff                   FE8Fh:0002h    P ? DB FF
68F3h  ff                   FE8Fh:0003h    P ? DB FF
68F4h  ff                   FE8Fh:0004h    P ? DB FF
68F5h  ff                   FE8Fh:0005h    P ? DB FF
68F6h  ff                   FE8Fh:0006h    P ? DB FF
68F7h  ff                   FE8Fh:0007h    P ? DB FF
68F8h  ff                   FE8Fh:0008h    P ? DB FF
68F9h  ff                   FE8Fh:0009h    P ? DB FF
68FAh  ff                   FE8Fh:000Ah    P ? DB FF
68FBh  ff                   FE8Fh:000Bh    P ? DB FF
68FCh  ff                   FE8Fh:000Ch    P ? DB FF
68FDh  ff                   FE8Fh:000Dh    P ? DB FF
68FEh  ff                   FE8Fh:000Eh    P ? DB FF
68FFh  ff                   FE8Fh:000Fh    P ? DB FF
6900h  ff                   FE90h:0000h    P ? DB FF
6901h  ff                   FE90h:0001h    P ? DB FF
6902h  ff                   FE90h:0002h    P ? DB FF
6903h  ff                   FE90h:0003h    P ? DB FF
6904h  ff                   FE90h:0004h    P ? DB FF
6905h  ff                   FE90h:0005h    P ? DB FF
6906h  ff                   FE90h:0006h    P ? DB FF
6907h  ff                   FE90h:0007h    P ? DB FF
6908h  ff                   FE90h:0008h    P ? DB FF
6909h  ff                   FE90h:0009h    P ? DB FF
690Ah  ff                   FE90h:000Ah    P ? DB FF
690Bh  ff                   FE90h:000Bh    P ? DB FF
690Ch  ff                   FE90h:000Ch    P ? DB FF
690Dh  ff                   FE90h:000Dh    P ? DB FF
690Eh  ff                   FE90h:000Eh    P ? DB FF
690Fh  ff                   FE90h:000Fh    P ? DB FF
6910h  ff                   FE91h:0000h    P ? DB FF
6911h  ff                   FE91h:0001h    P ? DB FF
6912h  ff                   FE91h:0002h    P ? DB FF
6913h  ff                   FE91h:0003h    P ? DB FF
6914h  ff                   FE91h:0004h    P ? DB FF
6915h  ff                   FE91h:0005h    P ? DB FF
6916h  ff                   FE91h:0006h    P ? DB FF
6917h  ff                   FE91h:0007h    P ? DB FF
6918h  ff                   FE91h:0008h    P ? DB FF
6919h  ff                   FE91h:0009h    P ? DB FF
691Ah  ff                   FE91h:000Ah    P ? DB FF
691Bh  ff                   FE91h:000Bh    P ? DB FF
691Ch  ff                   FE91h:000Ch    P ? DB FF
691Dh  ff                   FE91h:000Dh    P ? DB FF
691Eh  ff                   FE91h:000Eh    P ? DB FF
691Fh  ff                   FE91h:000Fh    P ? DB FF
6920h  ff                   FE92h:0000h    P ? DB FF
6921h  ff                   FE92h:0001h    P ? DB FF
6922h  ff                   FE92h:0002h    P ? DB FF
6923h  ff                   FE92h:0003h    P ? DB FF
6924h  ff                   FE92h:0004h    P ? DB FF
6925h  ff                   FE92h:0005h    P ? DB FF
6926h  ff                   FE92h:0006h    P ? DB FF
6927h  ff                   FE92h:0007h    P ? DB FF
6928h  ff                   FE92h:0008h    P ? DB FF
6929h  ff                   FE92h:0009h    P ? DB FF
692Ah  ff                   FE92h:000Ah    P ? DB FF
692Bh  ff                   FE92h:000Bh    P ? DB FF
692Ch  ff                   FE92h:000Ch    P ? DB FF
692Dh  ff                   FE92h:000Dh    P ? DB FF
692Eh  ff                   FE92h:000Eh    P ? DB FF
692Fh  ff                   FE92h:000Fh    P ? DB FF
6930h  ff                   FE93h:0000h    P ? DB FF
6931h  ff                   FE93h:0001h    P ? DB FF
6932h  ff                   FE93h:0002h    P ? DB FF
6933h  ff                   FE93h:0003h    P ? DB FF
6934h  ff                   FE93h:0004h    P ? DB FF
6935h  ff                   FE93h:0005h    P ? DB FF
6936h  ff                   FE93h:0006h    P ? DB FF
6937h  ff                   FE93h:0007h    P ? DB FF
6938h  ff                   FE93h:0008h    P ? DB FF
6939h  ff                   FE93h:0009h    P ? DB FF
693Ah  ff                   FE93h:000Ah    P ? DB FF
693Bh  ff                   FE93h:000Bh    P ? DB FF
693Ch  ff                   FE93h:000Ch    P ? DB FF
693Dh  ff                   FE93h:000Dh    P ? DB FF
693Eh  ff                   FE93h:000Eh    P ? DB FF
693Fh  ff                   FE93h:000Fh    P ? DB FF
6940h  ff                   FE94h:0000h    P ? DB FF
6941h  ff                   FE94h:0001h    P ? DB FF
6942h  ff                   FE94h:0002h    P ? DB FF
6943h  ff                   FE94h:0003h    P ? DB FF
6944h  ff                   FE94h:0004h    P ? DB FF
6945h  ff                   FE94h:0005h    P ? DB FF
6946h  ff                   FE94h:0006h    P ? DB FF
6947h  ff                   FE94h:0007h    P ? DB FF
6948h  ff                   FE94h:0008h    P ? DB FF
6949h  ff                   FE94h:0009h    P ? DB FF
694Ah  ff                   FE94h:000Ah    P ? DB FF
694Bh  ff                   FE94h:000Bh    P ? DB FF
694Ch  ff                   FE94h:000Ch    P ? DB FF
694Dh  ff                   FE94h:000Dh    P ? DB FF
694Eh  ff                   FE94h:000Eh    P ? DB FF
694Fh  ff                   FE94h:000Fh    P ? DB FF
6950h  ff                   FE95h:0000h    P ? DB FF
6951h  ff                   FE95h:0001h    P ? DB FF
6952h  ff                   FE95h:0002h    P ? DB FF
6953h  ff                   FE95h:0003h    P ? DB FF
6954h  ff                   FE95h:0004h    P ? DB FF
6955h  ff                   FE95h:0005h    P ? DB FF
6956h  ff                   FE95h:0006h    P ? DB FF
6957h  ff                   FE95h:0007h    P ? DB FF
6958h  ff                   FE95h:0008h    P ? DB FF
6959h  ff                   FE95h:0009h    P ? DB FF
695Ah  ff                   FE95h:000Ah    P ? DB FF
695Bh  ff                   FE95h:000Bh    P ? DB FF
695Ch  ff                   FE95h:000Ch    P ? DB FF
695Dh  ff                   FE95h:000Dh    P ? DB FF
695Eh  ff                   FE95h:000Eh    P ? DB FF
695Fh  ff                   FE95h:000Fh    P ? DB FF
6960h  ff                   FE96h:0000h    P ? DB FF
6961h  ff                   FE96h:0001h    P ? DB FF
6962h  ff                   FE96h:0002h    P ? DB FF
6963h  ff                   FE96h:0003h    P ? DB FF
6964h  ff                   FE96h:0004h    P ? DB FF
6965h  ff                   FE96h:0005h    P ? DB FF
6966h  ff                   FE96h:0006h    P ? DB FF
6967h  ff                   FE96h:0007h    P ? DB FF
6968h  ff                   FE96h:0008h    P ? DB FF
6969h  ff                   FE96h:0009h    P ? DB FF
696Ah  ff                   FE96h:000Ah    P ? DB FF
696Bh  ff                   FE96h:000Bh    P ? DB FF
696Ch  ff                   FE96h:000Ch    P ? DB FF
696Dh  ff                   FE96h:000Dh    P ? DB FF
696Eh  ff                   FE96h:000Eh    P ? DB FF
696Fh  ff                   FE96h:000Fh    P ? DB FF
6970h  ff                   FE97h:0000h    P ? DB FF
6971h  ff                   FE97h:0001h    P ? DB FF
6972h  ff                   FE97h:0002h    P ? DB FF
6973h  ff                   FE97h:0003h    P ? DB FF
6974h  ff                   FE97h:0004h    P ? DB FF
6975h  ff                   FE97h:0005h    P ? DB FF
6976h  ff                   FE97h:0006h    P ? DB FF
6977h  ff                   FE97h:0007h    P ? DB FF
6978h  ff                   FE97h:0008h    P ? DB FF
6979h  ff                   FE97h:0009h    P ? DB FF
697Ah  ff                   FE97h:000Ah    P ? DB FF
697Bh  ff                   FE97h:000Bh    P ? DB FF
697Ch  ff                   FE97h:000Ch    P ? DB FF
697Dh  ff                   FE97h:000Dh    P ? DB FF
697Eh  ff                   FE97h:000Eh    P ? DB FF
697Fh  ff                   FE97h:000Fh    P ? DB FF
6980h  ff                   FE98h:0000h    P ? DB FF
6981h  ff                   FE98h:0001h    P ? DB FF
6982h  ff                   FE98h:0002h    P ? DB FF
6983h  ff                   FE98h:0003h    P ? DB FF
6984h  ff                   FE98h:0004h    P ? DB FF
6985h  ff                   FE98h:0005h    P ? DB FF
6986h  ff                   FE98h:0006h    P ? DB FF
6987h  ff                   FE98h:0007h    P ? DB FF
6988h  ff                   FE98h:0008h    P ? DB FF
6989h  ff                   FE98h:0009h    P ? DB FF
698Ah  ff                   FE98h:000Ah    P ? DB FF
698Bh  ff                   FE98h:000Bh    P ? DB FF
698Ch  ff                   FE98h:000Ch    P ? DB FF
698Dh  ff                   FE98h:000Dh    P ? DB FF
698Eh  ff                   FE98h:000Eh    P ? DB FF
698Fh  ff                   FE98h:000Fh    P ? DB FF
6990h  ff                   FE99h:0000h    P ? DB FF
6991h  ff                   FE99h:0001h    P ? DB FF
6992h  ff                   FE99h:0002h    P ? DB FF
6993h  ff                   FE99h:0003h    P ? DB FF
6994h  ff                   FE99h:0004h    P ? DB FF
6995h  ff                   FE99h:0005h    P ? DB FF
6996h  ff                   FE99h:0006h    P ? DB FF
6997h  ff                   FE99h:0007h    P ? DB FF
6998h  ff                   FE99h:0008h    P ? DB FF
6999h  ff                   FE99h:0009h    P ? DB FF
699Ah  ff                   FE99h:000Ah    P ? DB FF
699Bh  ff                   FE99h:000Bh    P ? DB FF
699Ch  ff                   FE99h:000Ch    P ? DB FF
699Dh  ff                   FE99h:000Dh    P ? DB FF
699Eh  ff                   FE99h:000Eh    P ? DB FF
699Fh  ff                   FE99h:000Fh    P ? DB FF
69A0h  ff                   FE9Ah:0000h    P ? DB FF
69A1h  ff                   FE9Ah:0001h    P ? DB FF
69A2h  ff                   FE9Ah:0002h    P ? DB FF
69A3h  ff                   FE9Ah:0003h    P ? DB FF
69A4h  ff                   FE9Ah:0004h    P ? DB FF
69A5h  ff                   FE9Ah:0005h    P ? DB FF
69A6h  ff                   FE9Ah:0006h    P ? DB FF
69A7h  ff                   FE9Ah:0007h    P ? DB FF
69A8h  ff                   FE9Ah:0008h    P ? DB FF
69A9h  ff                   FE9Ah:0009h    P ? DB FF
69AAh  ff                   FE9Ah:000Ah    P ? DB FF
69ABh  ff                   FE9Ah:000Bh    P ? DB FF
69ACh  ff                   FE9Ah:000Ch    P ? DB FF
69ADh  ff                   FE9Ah:000Dh    P ? DB FF
69AEh  ff                   FE9Ah:000Eh    P ? DB FF
69AFh  ff                   FE9Ah:000Fh    P ? DB FF
69B0h  ff                   FE9Bh:0000h    P ? DB FF
69B1h  ff                   FE9Bh:0001h    P ? DB FF
69B2h  ff                   FE9Bh:0002h    P ? DB FF
69B3h  ff                   FE9Bh:0003h    P ? DB FF
69B4h  ff                   FE9Bh:0004h    P ? DB FF
69B5h  ff                   FE9Bh:0005h    P ? DB FF
69B6h  ff                   FE9Bh:0006h    P ? DB FF
69B7h  ff                   FE9Bh:0007h    P ? DB FF
69B8h  ff                   FE9Bh:0008h    P ? DB FF
69B9h  ff                   FE9Bh:0009h    P ? DB FF
69BAh  ff                   FE9Bh:000Ah    P ? DB FF
69BBh  ff                   FE9Bh:000Bh    P ? DB FF
69BCh  ff                   FE9Bh:000Ch    P ? DB FF
69BDh  ff                   FE9Bh:000Dh    P ? DB FF
69BEh  ff                   FE9Bh:000Eh    P ? DB FF
69BFh  ff                   FE9Bh:000Fh    P ? DB FF
69C0h  ff                   FE9Ch:0000h    P ? DB FF
69C1h  ff                   FE9Ch:0001h    P ? DB FF
69C2h  ff                   FE9Ch:0002h    P ? DB FF
69C3h  ff                   FE9Ch:0003h    P ? DB FF
69C4h  ff                   FE9Ch:0004h    P ? DB FF
69C5h  ff                   FE9Ch:0005h    P ? DB FF
69C6h  ff                   FE9Ch:0006h    P ? DB FF
69C7h  ff                   FE9Ch:0007h    P ? DB FF
69C8h  ff                   FE9Ch:0008h    P ? DB FF
69C9h  ff                   FE9Ch:0009h    P ? DB FF
69CAh  ff                   FE9Ch:000Ah    P ? DB FF
69CBh  ff                   FE9Ch:000Bh    P ? DB FF
69CCh  ff                   FE9Ch:000Ch    P ? DB FF
69CDh  ff                   FE9Ch:000Dh    P ? DB FF
69CEh  ff                   FE9Ch:000Eh    P ? DB FF
69CFh  ff                   FE9Ch:000Fh    P ? DB FF
69D0h  ff                   FE9Dh:0000h    P ? DB FF
69D1h  ff                   FE9Dh:0001h    P ? DB FF
69D2h  ff                   FE9Dh:0002h    P ? DB FF
69D3h  ff                   FE9Dh:0003h    P ? DB FF
69D4h  ff                   FE9Dh:0004h    P ? DB FF
69D5h  ff                   FE9Dh:0005h    P ? DB FF
69D6h  ff                   FE9Dh:0006h    P ? DB FF
69D7h  ff                   FE9Dh:0007h    P ? DB FF
69D8h  ff                   FE9Dh:0008h    P ? DB FF
69D9h  ff                   FE9Dh:0009h    P ? DB FF
69DAh  ff                   FE9Dh:000Ah    P ? DB FF
69DBh  ff                   FE9Dh:000Bh    P ? DB FF
69DCh  ff                   FE9Dh:000Ch    P ? DB FF
69DDh  ff                   FE9Dh:000Dh    P ? DB FF
69DEh  ff                   FE9Dh:000Eh    P ? DB FF
69DFh  ff                   FE9Dh:000Fh    P ? DB FF
69E0h  ff                   FE9Eh:0000h    P ? DB FF
69E1h  ff                   FE9Eh:0001h    P ? DB FF
69E2h  ff                   FE9Eh:0002h    P ? DB FF
69E3h  ff                   FE9Eh:0003h    P ? DB FF
69E4h  ff                   FE9Eh:0004h    P ? DB FF
69E5h  ff                   FE9Eh:0005h    P ? DB FF
69E6h  ff                   FE9Eh:0006h    P ? DB FF
69E7h  ff                   FE9Eh:0007h    P ? DB FF
69E8h  ff                   FE9Eh:0008h    P ? DB FF
69E9h  ff                   FE9Eh:0009h    P ? DB FF
69EAh  ff                   FE9Eh:000Ah    P ? DB FF
69EBh  ff                   FE9Eh:000Bh    P ? DB FF
69ECh  ff                   FE9Eh:000Ch    P ? DB FF
69EDh  ff                   FE9Eh:000Dh    P ? DB FF
69EEh  ff                   FE9Eh:000Eh    P ? DB FF
69EFh  ff                   FE9Eh:000Fh    P ? DB FF
69F0h  ff                   FE9Fh:0000h    P ? DB FF
69F1h  ff                   FE9Fh:0001h    P ? DB FF
69F2h  ff                   FE9Fh:0002h    P ? DB FF
69F3h  ff                   FE9Fh:0003h    P ? DB FF
69F4h  ff                   FE9Fh:0004h    P ? DB FF
69F5h  ff                   FE9Fh:0005h    P ? DB FF
69F6h  ff                   FE9Fh:0006h    P ? DB FF
69F7h  ff                   FE9Fh:0007h    P ? DB FF
69F8h  ff                   FE9Fh:0008h    P ? DB FF
69F9h  ff                   FE9Fh:0009h    P ? DB FF
69FAh  ff                   FE9Fh:000Ah    P ? DB FF
69FBh  ff                   FE9Fh:000Bh    P ? DB FF
69FCh  ff                   FE9Fh:000Ch    P ? DB FF
69FDh  ff                   FE9Fh:000Dh    P ? DB FF
69FEh  ff                   FE9Fh:000Eh    P ? DB FF
69FFh  ff                   FE9Fh:000Fh    P ? DB FF
6A00h  ff                   FEA0h:0000h    P ? DB FF
6A01h  ff                   FEA0h:0001h    P ? DB FF
6A02h  ff                   FEA0h:0002h    P ? DB FF
6A03h  ff                   FEA0h:0003h    P ? DB FF
6A04h  ff                   FEA0h:0004h    P ? DB FF
6A05h  ff                   FEA0h:0005h    P ? DB FF
6A06h  ff                   FEA0h:0006h    P ? DB FF
6A07h  ff                   FEA0h:0007h    P ? DB FF
6A08h  ff                   FEA0h:0008h    P ? DB FF
6A09h  ff                   FEA0h:0009h    P ? DB FF
6A0Ah  ff                   FEA0h:000Ah    P ? DB FF
6A0Bh  ff                   FEA0h:000Bh    P ? DB FF
6A0Ch  ff                   FEA0h:000Ch    P ? DB FF
6A0Dh  ff                   FEA0h:000Dh    P ? DB FF
6A0Eh  ff                   FEA0h:000Eh    P ? DB FF
6A0Fh  ff                   FEA0h:000Fh    P ? DB FF
6A10h  ff                   FEA1h:0000h    P ? DB FF
6A11h  ff                   FEA1h:0001h    P ? DB FF
6A12h  ff                   FEA1h:0002h    P ? DB FF
6A13h  ff                   FEA1h:0003h    P ? DB FF
6A14h  ff                   FEA1h:0004h    P ? DB FF
6A15h  ff                   FEA1h:0005h    P ? DB FF
6A16h  ff                   FEA1h:0006h    P ? DB FF
6A17h  ff                   FEA1h:0007h    P ? DB FF
6A18h  ff                   FEA1h:0008h    P ? DB FF
6A19h  ff                   FEA1h:0009h    P ? DB FF
6A1Ah  ff                   FEA1h:000Ah    P ? DB FF
6A1Bh  ff                   FEA1h:000Bh    P ? DB FF
6A1Ch  ff                   FEA1h:000Ch    P ? DB FF
6A1Dh  ff                   FEA1h:000Dh    P ? DB FF
6A1Eh  ff                   FEA1h:000Eh    P ? DB FF
6A1Fh  ff                   FEA1h:000Fh    P ? DB FF
6A20h  ff                   FEA2h:0000h    P ? DB FF
6A21h  ff                   FEA2h:0001h    P ? DB FF
6A22h  ff                   FEA2h:0002h    P ? DB FF
6A23h  ff                   FEA2h:0003h    P ? DB FF
6A24h  ff                   FEA2h:0004h    P ? DB FF
6A25h  ff                   FEA2h:0005h    P ? DB FF
6A26h  ff                   FEA2h:0006h    P ? DB FF
6A27h  ff                   FEA2h:0007h    P ? DB FF
6A28h  ff                   FEA2h:0008h    P ? DB FF
6A29h  ff                   FEA2h:0009h    P ? DB FF
6A2Ah  ff                   FEA2h:000Ah    P ? DB FF
6A2Bh  ff                   FEA2h:000Bh    P ? DB FF
6A2Ch  ff                   FEA2h:000Ch    P ? DB FF
6A2Dh  ff                   FEA2h:000Dh    P ? DB FF
6A2Eh  ff                   FEA2h:000Eh    P ? DB FF
6A2Fh  ff                   FEA2h:000Fh    P ? DB FF
6A30h  ff                   FEA3h:0000h    P ? DB FF
6A31h  ff                   FEA3h:0001h    P ? DB FF
6A32h  ff                   FEA3h:0002h    P ? DB FF
6A33h  ff                   FEA3h:0003h    P ? DB FF
6A34h  ff                   FEA3h:0004h    P ? DB FF
6A35h  ff                   FEA3h:0005h    P ? DB FF
6A36h  ff                   FEA3h:0006h    P ? DB FF
6A37h  ff                   FEA3h:0007h    P ? DB FF
6A38h  ff                   FEA3h:0008h    P ? DB FF
6A39h  ff                   FEA3h:0009h    P ? DB FF
6A3Ah  ff                   FEA3h:000Ah    P ? DB FF
6A3Bh  ff                   FEA3h:000Bh    P ? DB FF
6A3Ch  ff                   FEA3h:000Ch    P ? DB FF
6A3Dh  ff                   FEA3h:000Dh    P ? DB FF
6A3Eh  ff                   FEA3h:000Eh    P ? DB FF
6A3Fh  ff                   FEA3h:000Fh    P ? DB FF
6A40h  ff                   FEA4h:0000h    P ? DB FF
6A41h  ff                   FEA4h:0001h    P ? DB FF
6A42h  ff                   FEA4h:0002h    P ? DB FF
6A43h  ff                   FEA4h:0003h    P ? DB FF
6A44h  ff                   FEA4h:0004h    P ? DB FF
6A45h  ff                   FEA4h:0005h    P ? DB FF
6A46h  ff                   FEA4h:0006h    P ? DB FF
6A47h  ff                   FEA4h:0007h    P ? DB FF
6A48h  ff                   FEA4h:0008h    P ? DB FF
6A49h  ff                   FEA4h:0009h    P ? DB FF
6A4Ah  ff                   FEA4h:000Ah    P ? DB FF
6A4Bh  ff                   FEA4h:000Bh    P ? DB FF
6A4Ch  ff                   FEA4h:000Ch    P ? DB FF
6A4Dh  ff                   FEA4h:000Dh    P ? DB FF
6A4Eh  ff                   FEA4h:000Eh    P ? DB FF
6A4Fh  ff                   FEA4h:000Fh    P ? DB FF
6A50h  ff                   FEA5h:0000h    P ? DB FF
6A51h  ff                   FEA5h:0001h    P ? DB FF
6A52h  ff                   FEA5h:0002h    P ? DB FF
6A53h  ff                   FEA5h:0003h    P ? DB FF
6A54h  ff                   FEA5h:0004h    P ? DB FF
6A55h  ff                   FEA5h:0005h    P ? DB FF
6A56h  ff                   FEA5h:0006h    P ? DB FF
6A57h  ff                   FEA5h:0007h    P ? DB FF
6A58h  ff                   FEA5h:0008h    P ? DB FF
6A59h  ff                   FEA5h:0009h    P ? DB FF
6A5Ah  ff                   FEA5h:000Ah    P ? DB FF
6A5Bh  ff                   FEA5h:000Bh    P ? DB FF
6A5Ch  ff                   FEA5h:000Ch    P ? DB FF
6A5Dh  ff                   FEA5h:000Dh    P ? DB FF
6A5Eh  ff                   FEA5h:000Eh    P ? DB FF
6A5Fh  ff                   FEA5h:000Fh    P ? DB FF
6A60h  ff                   FEA6h:0000h    P ? DB FF
6A61h  ff                   FEA6h:0001h    P ? DB FF
6A62h  ff                   FEA6h:0002h    P ? DB FF
6A63h  ff                   FEA6h:0003h    P ? DB FF
6A64h  ff                   FEA6h:0004h    P ? DB FF
6A65h  ff                   FEA6h:0005h    P ? DB FF
6A66h  ff                   FEA6h:0006h    P ? DB FF
6A67h  ff                   FEA6h:0007h    P ? DB FF
6A68h  ff                   FEA6h:0008h    P ? DB FF
6A69h  ff                   FEA6h:0009h    P ? DB FF
6A6Ah  ff                   FEA6h:000Ah    P ? DB FF
6A6Bh  ff                   FEA6h:000Bh    P ? DB FF
6A6Ch  ff                   FEA6h:000Ch    P ? DB FF
6A6Dh  ff                   FEA6h:000Dh    P ? DB FF
6A6Eh  ff                   FEA6h:000Eh    P ? DB FF
6A6Fh  ff                   FEA6h:000Fh    P ? DB FF
6A70h  ff                   FEA7h:0000h    P ? DB FF
6A71h  ff                   FEA7h:0001h    P ? DB FF
6A72h  ff                   FEA7h:0002h    P ? DB FF
6A73h  ff                   FEA7h:0003h    P ? DB FF
6A74h  ff                   FEA7h:0004h    P ? DB FF
6A75h  ff                   FEA7h:0005h    P ? DB FF
6A76h  ff                   FEA7h:0006h    P ? DB FF
6A77h  ff                   FEA7h:0007h    P ? DB FF
6A78h  ff                   FEA7h:0008h    P ? DB FF
6A79h  ff                   FEA7h:0009h    P ? DB FF
6A7Ah  ff                   FEA7h:000Ah    P ? DB FF
6A7Bh  ff                   FEA7h:000Bh    P ? DB FF
6A7Ch  ff                   FEA7h:000Ch    P ? DB FF
6A7Dh  ff                   FEA7h:000Dh    P ? DB FF
6A7Eh  ff                   FEA7h:000Eh    P ? DB FF
6A7Fh  ff                   FEA7h:000Fh    P ? DB FF
6A80h  ff                   FEA8h:0000h    P ? DB FF
6A81h  ff                   FEA8h:0001h    P ? DB FF
6A82h  ff                   FEA8h:0002h    P ? DB FF
6A83h  ff                   FEA8h:0003h    P ? DB FF
6A84h  ff                   FEA8h:0004h    P ? DB FF
6A85h  ff                   FEA8h:0005h    P ? DB FF
6A86h  ff                   FEA8h:0006h    P ? DB FF
6A87h  ff                   FEA8h:0007h    P ? DB FF
6A88h  ff                   FEA8h:0008h    P ? DB FF
6A89h  ff                   FEA8h:0009h    P ? DB FF
6A8Ah  ff                   FEA8h:000Ah    P ? DB FF
6A8Bh  ff                   FEA8h:000Bh    P ? DB FF
6A8Ch  ff                   FEA8h:000Ch    P ? DB FF
6A8Dh  ff                   FEA8h:000Dh    P ? DB FF
6A8Eh  ff                   FEA8h:000Eh    P ? DB FF
6A8Fh  ff                   FEA8h:000Fh    P ? DB FF
6A90h  ff                   FEA9h:0000h    P ? DB FF
6A91h  ff                   FEA9h:0001h    P ? DB FF
6A92h  ff                   FEA9h:0002h    P ? DB FF
6A93h  ff                   FEA9h:0003h    P ? DB FF
6A94h  ff                   FEA9h:0004h    P ? DB FF
6A95h  ff                   FEA9h:0005h    P ? DB FF
6A96h  ff                   FEA9h:0006h    P ? DB FF
6A97h  ff                   FEA9h:0007h    P ? DB FF
6A98h  ff                   FEA9h:0008h    P ? DB FF
6A99h  ff                   FEA9h:0009h    P ? DB FF
6A9Ah  ff                   FEA9h:000Ah    P ? DB FF
6A9Bh  ff                   FEA9h:000Bh    P ? DB FF
6A9Ch  ff                   FEA9h:000Ch    P ? DB FF
6A9Dh  ff                   FEA9h:000Dh    P ? DB FF
6A9Eh  ff                   FEA9h:000Eh    P ? DB FF
6A9Fh  ff                   FEA9h:000Fh    P ? DB FF
6AA0h  ff                   FEAAh:0000h    P ? DB FF
6AA1h  ff                   FEAAh:0001h    P ? DB FF
6AA2h  ff                   FEAAh:0002h    P ? DB FF
6AA3h  ff                   FEAAh:0003h    P ? DB FF
6AA4h  ff                   FEAAh:0004h    P ? DB FF
6AA5h  ff                   FEAAh:0005h    P ? DB FF
6AA6h  ff                   FEAAh:0006h    P ? DB FF
6AA7h  ff                   FEAAh:0007h    P ? DB FF
6AA8h  ff                   FEAAh:0008h    P ? DB FF
6AA9h  ff                   FEAAh:0009h    P ? DB FF
6AAAh  ff                   FEAAh:000Ah    P ? DB FF
6AABh  ff                   FEAAh:000Bh    P ? DB FF
6AACh  ff                   FEAAh:000Ch    P ? DB FF
6AADh  ff                   FEAAh:000Dh    P ? DB FF
6AAEh  ff                   FEAAh:000Eh    P ? DB FF
6AAFh  ff                   FEAAh:000Fh    P ? DB FF
6AB0h  ff                   FEABh:0000h    P ? DB FF
6AB1h  ff                   FEABh:0001h    P ? DB FF
6AB2h  ff                   FEABh:0002h    P ? DB FF
6AB3h  ff                   FEABh:0003h    P ? DB FF
6AB4h  ff                   FEABh:0004h    P ? DB FF
6AB5h  ff                   FEABh:0005h    P ? DB FF
6AB6h  ff                   FEABh:0006h    P ? DB FF
6AB7h  ff                   FEABh:0007h    P ? DB FF
6AB8h  ff                   FEABh:0008h    P ? DB FF
6AB9h  ff                   FEABh:0009h    P ? DB FF
6ABAh  ff                   FEABh:000Ah    P ? DB FF
6ABBh  ff                   FEABh:000Bh    P ? DB FF
6ABCh  ff                   FEABh:000Ch    P ? DB FF
6ABDh  ff                   FEABh:000Dh    P ? DB FF
6ABEh  ff                   FEABh:000Eh    P ? DB FF
6ABFh  ff                   FEABh:000Fh    P ? DB FF
6AC0h  ff                   FEACh:0000h    P ? DB FF
6AC1h  ff                   FEACh:0001h    P ? DB FF
6AC2h  ff                   FEACh:0002h    P ? DB FF
6AC3h  ff                   FEACh:0003h    P ? DB FF
6AC4h  ff                   FEACh:0004h    P ? DB FF
6AC5h  ff                   FEACh:0005h    P ? DB FF
6AC6h  ff                   FEACh:0006h    P ? DB FF
6AC7h  ff                   FEACh:0007h    P ? DB FF
6AC8h  ff                   FEACh:0008h    P ? DB FF
6AC9h  ff                   FEACh:0009h    P ? DB FF
6ACAh  ff                   FEACh:000Ah    P ? DB FF
6ACBh  ff                   FEACh:000Bh    P ? DB FF
6ACCh  ff                   FEACh:000Ch    P ? DB FF
6ACDh  ff                   FEACh:000Dh    P ? DB FF
6ACEh  ff                   FEACh:000Eh    P ? DB FF
6ACFh  ff                   FEACh:000Fh    P ? DB FF
6AD0h  ff                   FEADh:0000h    P ? DB FF
6AD1h  ff                   FEADh:0001h    P ? DB FF
6AD2h  ff                   FEADh:0002h    P ? DB FF
6AD3h  ff                   FEADh:0003h    P ? DB FF
6AD4h  ff                   FEADh:0004h    P ? DB FF
6AD5h  ff                   FEADh:0005h    P ? DB FF
6AD6h  ff                   FEADh:0006h    P ? DB FF
6AD7h  ff                   FEADh:0007h    P ? DB FF
6AD8h  ff                   FEADh:0008h    P ? DB FF
6AD9h  ff                   FEADh:0009h    P ? DB FF
6ADAh  ff                   FEADh:000Ah    P ? DB FF
6ADBh  ff                   FEADh:000Bh    P ? DB FF
6ADCh  ff                   FEADh:000Ch    P ? DB FF
6ADDh  ff                   FEADh:000Dh    P ? DB FF
6ADEh  ff                   FEADh:000Eh    P ? DB FF
6ADFh  ff                   FEADh:000Fh    P ? DB FF
6AE0h  ff                   FEAEh:0000h    P ? DB FF
6AE1h  ff                   FEAEh:0001h    P ? DB FF
6AE2h  ff                   FEAEh:0002h    P ? DB FF
6AE3h  ff                   FEAEh:0003h    P ? DB FF
6AE4h  ff                   FEAEh:0004h    P ? DB FF
6AE5h  ff                   FEAEh:0005h    P ? DB FF
6AE6h  ff                   FEAEh:0006h    P ? DB FF
6AE7h  ff                   FEAEh:0007h    P ? DB FF
6AE8h  ff                   FEAEh:0008h    P ? DB FF
6AE9h  ff                   FEAEh:0009h    P ? DB FF
6AEAh  ff                   FEAEh:000Ah    P ? DB FF
6AEBh  ff                   FEAEh:000Bh    P ? DB FF
6AECh  ff                   FEAEh:000Ch    P ? DB FF
6AEDh  ff                   FEAEh:000Dh    P ? DB FF
6AEEh  ff                   FEAEh:000Eh    P ? DB FF
6AEFh  ff                   FEAEh:000Fh    P ? DB FF
6AF0h  ff                   FEAFh:0000h    P ? DB FF
6AF1h  ff                   FEAFh:0001h    P ? DB FF
6AF2h  ff                   FEAFh:0002h    P ? DB FF
6AF3h  ff                   FEAFh:0003h    P ? DB FF
6AF4h  ff                   FEAFh:0004h    P ? DB FF
6AF5h  ff                   FEAFh:0005h    P ? DB FF
6AF6h  ff                   FEAFh:0006h    P ? DB FF
6AF7h  ff                   FEAFh:0007h    P ? DB FF
6AF8h  ff                   FEAFh:0008h    P ? DB FF
6AF9h  ff                   FEAFh:0009h    P ? DB FF
6AFAh  ff                   FEAFh:000Ah    P ? DB FF
6AFBh  ff                   FEAFh:000Bh    P ? DB FF
6AFCh  ff                   FEAFh:000Ch    P ? DB FF
6AFDh  ff                   FEAFh:000Dh    P ? DB FF
6AFEh  ff                   FEAFh:000Eh    P ? DB FF
6AFFh  ff                   FEAFh:000Fh    P ? DB FF
6B00h  ff                   FEB0h:0000h    P ? DB FF
6B01h  ff                   FEB0h:0001h    P ? DB FF
6B02h  ff                   FEB0h:0002h    P ? DB FF
6B03h  ff                   FEB0h:0003h    P ? DB FF
6B04h  ff                   FEB0h:0004h    P ? DB FF
6B05h  ff                   FEB0h:0005h    P ? DB FF
6B06h  ff                   FEB0h:0006h    P ? DB FF
6B07h  ff                   FEB0h:0007h    P ? DB FF
6B08h  ff                   FEB0h:0008h    P ? DB FF
6B09h  ff                   FEB0h:0009h    P ? DB FF
6B0Ah  ff                   FEB0h:000Ah    P ? DB FF
6B0Bh  ff                   FEB0h:000Bh    P ? DB FF
6B0Ch  ff                   FEB0h:000Ch    P ? DB FF
6B0Dh  ff                   FEB0h:000Dh    P ? DB FF
6B0Eh  ff                   FEB0h:000Eh    P ? DB FF
6B0Fh  ff                   FEB0h:000Fh    P ? DB FF
6B10h  ff                   FEB1h:0000h    P ? DB FF
6B11h  ff                   FEB1h:0001h    P ? DB FF
6B12h  ff                   FEB1h:0002h    P ? DB FF
6B13h  ff                   FEB1h:0003h    P ? DB FF
6B14h  ff                   FEB1h:0004h    P ? DB FF
6B15h  ff                   FEB1h:0005h    P ? DB FF
6B16h  ff                   FEB1h:0006h    P ? DB FF
6B17h  ff                   FEB1h:0007h    P ? DB FF
6B18h  ff                   FEB1h:0008h    P ? DB FF
6B19h  ff                   FEB1h:0009h    P ? DB FF
6B1Ah  ff                   FEB1h:000Ah    P ? DB FF
6B1Bh  ff                   FEB1h:000Bh    P ? DB FF
6B1Ch  ff                   FEB1h:000Ch    P ? DB FF
6B1Dh  ff                   FEB1h:000Dh    P ? DB FF
6B1Eh  ff                   FEB1h:000Eh    P ? DB FF
6B1Fh  ff                   FEB1h:000Fh    P ? DB FF
6B20h  ff                   FEB2h:0000h    P ? DB FF
6B21h  ff                   FEB2h:0001h    P ? DB FF
6B22h  ff                   FEB2h:0002h    P ? DB FF
6B23h  ff                   FEB2h:0003h    P ? DB FF
6B24h  ff                   FEB2h:0004h    P ? DB FF
6B25h  ff                   FEB2h:0005h    P ? DB FF
6B26h  ff                   FEB2h:0006h    P ? DB FF
6B27h  ff                   FEB2h:0007h    P ? DB FF
6B28h  ff                   FEB2h:0008h    P ? DB FF
6B29h  ff                   FEB2h:0009h    P ? DB FF
6B2Ah  ff                   FEB2h:000Ah    P ? DB FF
6B2Bh  ff                   FEB2h:000Bh    P ? DB FF
6B2Ch  ff                   FEB2h:000Ch    P ? DB FF
6B2Dh  ff                   FEB2h:000Dh    P ? DB FF
6B2Eh  ff                   FEB2h:000Eh    P ? DB FF
6B2Fh  ff                   FEB2h:000Fh    P ? DB FF
6B30h  ff                   FEB3h:0000h    P ? DB FF
6B31h  ff                   FEB3h:0001h    P ? DB FF
6B32h  ff                   FEB3h:0002h    P ? DB FF
6B33h  ff                   FEB3h:0003h    P ? DB FF
6B34h  ff                   FEB3h:0004h    P ? DB FF
6B35h  ff                   FEB3h:0005h    P ? DB FF
6B36h  ff                   FEB3h:0006h    P ? DB FF
6B37h  ff                   FEB3h:0007h    P ? DB FF
6B38h  ff                   FEB3h:0008h    P ? DB FF
6B39h  ff                   FEB3h:0009h    P ? DB FF
6B3Ah  ff                   FEB3h:000Ah    P ? DB FF
6B3Bh  ff                   FEB3h:000Bh    P ? DB FF
6B3Ch  ff                   FEB3h:000Ch    P ? DB FF
6B3Dh  ff                   FEB3h:000Dh    P ? DB FF
6B3Eh  ff                   FEB3h:000Eh    P ? DB FF
6B3Fh  ff                   FEB3h:000Fh    P ? DB FF
6B40h  ff                   FEB4h:0000h    P ? DB FF
6B41h  ff                   FEB4h:0001h    P ? DB FF
6B42h  ff                   FEB4h:0002h    P ? DB FF
6B43h  ff                   FEB4h:0003h    P ? DB FF
6B44h  ff                   FEB4h:0004h    P ? DB FF
6B45h  ff                   FEB4h:0005h    P ? DB FF
6B46h  ff                   FEB4h:0006h    P ? DB FF
6B47h  ff                   FEB4h:0007h    P ? DB FF
6B48h  ff                   FEB4h:0008h    P ? DB FF
6B49h  ff                   FEB4h:0009h    P ? DB FF
6B4Ah  ff                   FEB4h:000Ah    P ? DB FF
6B4Bh  ff                   FEB4h:000Bh    P ? DB FF
6B4Ch  ff                   FEB4h:000Ch    P ? DB FF
6B4Dh  ff                   FEB4h:000Dh    P ? DB FF
6B4Eh  ff                   FEB4h:000Eh    P ? DB FF
6B4Fh  ff                   FEB4h:000Fh    P ? DB FF
6B50h  ff                   FEB5h:0000h    P ? DB FF
6B51h  ff                   FEB5h:0001h    P ? DB FF
6B52h  ff                   FEB5h:0002h    P ? DB FF
6B53h  ff                   FEB5h:0003h    P ? DB FF
6B54h  ff                   FEB5h:0004h    P ? DB FF
6B55h  ff                   FEB5h:0005h    P ? DB FF
6B56h  ff                   FEB5h:0006h    P ? DB FF
6B57h  ff                   FEB5h:0007h    P ? DB FF
6B58h  ff                   FEB5h:0008h    P ? DB FF
6B59h  ff                   FEB5h:0009h    P ? DB FF
6B5Ah  ff                   FEB5h:000Ah    P ? DB FF
6B5Bh  ff                   FEB5h:000Bh    P ? DB FF
6B5Ch  ff                   FEB5h:000Ch    P ? DB FF
6B5Dh  ff                   FEB5h:000Dh    P ? DB FF
6B5Eh  ff                   FEB5h:000Eh    P ? DB FF
6B5Fh  ff                   FEB5h:000Fh    P ? DB FF
6B60h  ff                   FEB6h:0000h    P ? DB FF
6B61h  ff                   FEB6h:0001h    P ? DB FF
6B62h  ff                   FEB6h:0002h    P ? DB FF
6B63h  ff                   FEB6h:0003h    P ? DB FF
6B64h  ff                   FEB6h:0004h    P ? DB FF
6B65h  ff                   FEB6h:0005h    P ? DB FF
6B66h  ff                   FEB6h:0006h    P ? DB FF
6B67h  ff                   FEB6h:0007h    P ? DB FF
6B68h  ff                   FEB6h:0008h    P ? DB FF
6B69h  ff                   FEB6h:0009h    P ? DB FF
6B6Ah  ff                   FEB6h:000Ah    P ? DB FF
6B6Bh  ff                   FEB6h:000Bh    P ? DB FF
6B6Ch  ff                   FEB6h:000Ch    P ? DB FF
6B6Dh  ff                   FEB6h:000Dh    P ? DB FF
6B6Eh  ff                   FEB6h:000Eh    P ? DB FF
6B6Fh  ff                   FEB6h:000Fh    P ? DB FF
6B70h  ff                   FEB7h:0000h    P ? DB FF
6B71h  ff                   FEB7h:0001h    P ? DB FF
6B72h  ff                   FEB7h:0002h    P ? DB FF
6B73h  ff                   FEB7h:0003h    P ? DB FF
6B74h  ff                   FEB7h:0004h    P ? DB FF
6B75h  ff                   FEB7h:0005h    P ? DB FF
6B76h  ff                   FEB7h:0006h    P ? DB FF
6B77h  ff                   FEB7h:0007h    P ? DB FF
6B78h  ff                   FEB7h:0008h    P ? DB FF
6B79h  ff                   FEB7h:0009h    P ? DB FF
6B7Ah  ff                   FEB7h:000Ah    P ? DB FF
6B7Bh  ff                   FEB7h:000Bh    P ? DB FF
6B7Ch  ff                   FEB7h:000Ch    P ? DB FF
6B7Dh  ff                   FEB7h:000Dh    P ? DB FF
6B7Eh  ff                   FEB7h:000Eh    P ? DB FF
6B7Fh  ff                   FEB7h:000Fh    P ? DB FF
6B80h  ff                   FEB8h:0000h    P ? DB FF
6B81h  ff                   FEB8h:0001h    P ? DB FF
6B82h  ff                   FEB8h:0002h    P ? DB FF
6B83h  ff                   FEB8h:0003h    P ? DB FF
6B84h  ff                   FEB8h:0004h    P ? DB FF
6B85h  ff                   FEB8h:0005h    P ? DB FF
6B86h  ff                   FEB8h:0006h    P ? DB FF
6B87h  ff                   FEB8h:0007h    P ? DB FF
6B88h  ff                   FEB8h:0008h    P ? DB FF
6B89h  ff                   FEB8h:0009h    P ? DB FF
6B8Ah  ff                   FEB8h:000Ah    P ? DB FF
6B8Bh  ff                   FEB8h:000Bh    P ? DB FF
6B8Ch  ff                   FEB8h:000Ch    P ? DB FF
6B8Dh  ff                   FEB8h:000Dh    P ? DB FF
6B8Eh  ff                   FEB8h:000Eh    P ? DB FF
6B8Fh  ff                   FEB8h:000Fh    P ? DB FF
6B90h  ff                   FEB9h:0000h    P ? DB FF
6B91h  ff                   FEB9h:0001h    P ? DB FF
6B92h  ff                   FEB9h:0002h    P ? DB FF
6B93h  ff                   FEB9h:0003h    P ? DB FF
6B94h  ff                   FEB9h:0004h    P ? DB FF
6B95h  ff                   FEB9h:0005h    P ? DB FF
6B96h  ff                   FEB9h:0006h    P ? DB FF
6B97h  ff                   FEB9h:0007h    P ? DB FF
6B98h  ff                   FEB9h:0008h    P ? DB FF
6B99h  ff                   FEB9h:0009h    P ? DB FF
6B9Ah  ff                   FEB9h:000Ah    P ? DB FF
6B9Bh  ff                   FEB9h:000Bh    P ? DB FF
6B9Ch  ff                   FEB9h:000Ch    P ? DB FF
6B9Dh  ff                   FEB9h:000Dh    P ? DB FF
6B9Eh  ff                   FEB9h:000Eh    P ? DB FF
6B9Fh  ff                   FEB9h:000Fh    P ? DB FF
6BA0h  ff                   FEBAh:0000h    P ? DB FF
6BA1h  ff                   FEBAh:0001h    P ? DB FF
6BA2h  ff                   FEBAh:0002h    P ? DB FF
6BA3h  ff                   FEBAh:0003h    P ? DB FF
6BA4h  ff                   FEBAh:0004h    P ? DB FF
6BA5h  ff                   FEBAh:0005h    P ? DB FF
6BA6h  ff                   FEBAh:0006h    P ? DB FF
6BA7h  ff                   FEBAh:0007h    P ? DB FF
6BA8h  ff                   FEBAh:0008h    P ? DB FF
6BA9h  ff                   FEBAh:0009h    P ? DB FF
6BAAh  ff                   FEBAh:000Ah    P ? DB FF
6BABh  ff                   FEBAh:000Bh    P ? DB FF
6BACh  ff                   FEBAh:000Ch    P ? DB FF
6BADh  ff                   FEBAh:000Dh    P ? DB FF
6BAEh  ff                   FEBAh:000Eh    P ? DB FF
6BAFh  ff                   FEBAh:000Fh    P ? DB FF
6BB0h  ff                   FEBBh:0000h    P ? DB FF
6BB1h  ff                   FEBBh:0001h    P ? DB FF
6BB2h  ff                   FEBBh:0002h    P ? DB FF
6BB3h  ff                   FEBBh:0003h    P ? DB FF
6BB4h  ff                   FEBBh:0004h    P ? DB FF
6BB5h  ff                   FEBBh:0005h    P ? DB FF
6BB6h  ff                   FEBBh:0006h    P ? DB FF
6BB7h  ff                   FEBBh:0007h    P ? DB FF
6BB8h  ff                   FEBBh:0008h    P ? DB FF
6BB9h  ff                   FEBBh:0009h    P ? DB FF
6BBAh  ff                   FEBBh:000Ah    P ? DB FF
6BBBh  ff                   FEBBh:000Bh    P ? DB FF
6BBCh  ff                   FEBBh:000Ch    P ? DB FF
6BBDh  ff                   FEBBh:000Dh    P ? DB FF
6BBEh  ff                   FEBBh:000Eh    P ? DB FF
6BBFh  ff                   FEBBh:000Fh    P ? DB FF
6BC0h  ff                   FEBCh:0000h    P ? DB FF
6BC1h  ff                   FEBCh:0001h    P ? DB FF
6BC2h  ff                   FEBCh:0002h    P ? DB FF
6BC3h  ff                   FEBCh:0003h    P ? DB FF
6BC4h  ff                   FEBCh:0004h    P ? DB FF
6BC5h  ff                   FEBCh:0005h    P ? DB FF
6BC6h  ff                   FEBCh:0006h    P ? DB FF
6BC7h  ff                   FEBCh:0007h    P ? DB FF
6BC8h  ff                   FEBCh:0008h    P ? DB FF
6BC9h  ff                   FEBCh:0009h    P ? DB FF
6BCAh  ff                   FEBCh:000Ah    P ? DB FF
6BCBh  ff                   FEBCh:000Bh    P ? DB FF
6BCCh  ff                   FEBCh:000Ch    P ? DB FF
6BCDh  ff                   FEBCh:000Dh    P ? DB FF
6BCEh  ff                   FEBCh:000Eh    P ? DB FF
6BCFh  ff                   FEBCh:000Fh    P ? DB FF
6BD0h  ff                   FEBDh:0000h    P ? DB FF
6BD1h  ff                   FEBDh:0001h    P ? DB FF
6BD2h  ff                   FEBDh:0002h    P ? DB FF
6BD3h  ff                   FEBDh:0003h    P ? DB FF
6BD4h  ff                   FEBDh:0004h    P ? DB FF
6BD5h  ff                   FEBDh:0005h    P ? DB FF
6BD6h  ff                   FEBDh:0006h    P ? DB FF
6BD7h  ff                   FEBDh:0007h    P ? DB FF
6BD8h  ff                   FEBDh:0008h    P ? DB FF
6BD9h  ff                   FEBDh:0009h    P ? DB FF
6BDAh  ff                   FEBDh:000Ah    P ? DB FF
6BDBh  ff                   FEBDh:000Bh    P ? DB FF
6BDCh  ff                   FEBDh:000Ch    P ? DB FF
6BDDh  ff                   FEBDh:000Dh    P ? DB FF
6BDEh  ff                   FEBDh:000Eh    P ? DB FF
6BDFh  ff                   FEBDh:000Fh    P ? DB FF
6BE0h  ff                   FEBEh:0000h    P ? DB FF
6BE1h  ff                   FEBEh:0001h    P ? DB FF
6BE2h  ff                   FEBEh:0002h    P ? DB FF
6BE3h  ff                   FEBEh:0003h    P ? DB FF
6BE4h  ff                   FEBEh:0004h    P ? DB FF
6BE5h  ff                   FEBEh:0005h    P ? DB FF
6BE6h  ff                   FEBEh:0006h    P ? DB FF
6BE7h  ff                   FEBEh:0007h    P ? DB FF
6BE8h  ff                   FEBEh:0008h    P ? DB FF
6BE9h  ff                   FEBEh:0009h    P ? DB FF
6BEAh  ff                   FEBEh:000Ah    P ? DB FF
6BEBh  ff                   FEBEh:000Bh    P ? DB FF
6BECh  ff                   FEBEh:000Ch    P ? DB FF
6BEDh  ff                   FEBEh:000Dh    P ? DB FF
6BEEh  ff                   FEBEh:000Eh    P ? DB FF
6BEFh  ff                   FEBEh:000Fh    P ? DB FF
6BF0h  ff                   FEBFh:0000h    P ? DB FF
6BF1h  ff                   FEBFh:0001h    P ? DB FF
6BF2h  ff                   FEBFh:0002h    P ? DB FF
6BF3h  ff                   FEBFh:0003h    P ? DB FF
6BF4h  ff                   FEBFh:0004h    P ? DB FF
6BF5h  ff                   FEBFh:0005h    P ? DB FF
6BF6h  ff                   FEBFh:0006h    P ? DB FF
6BF7h  ff                   FEBFh:0007h    P ? DB FF
6BF8h  ff                   FEBFh:0008h    P ? DB FF
6BF9h  ff                   FEBFh:0009h    P ? DB FF
6BFAh  ff                   FEBFh:000Ah    P ? DB FF
6BFBh  ff                   FEBFh:000Bh    P ? DB FF
6BFCh  ff                   FEBFh:000Ch    P ? DB FF
6BFDh  ff                   FEBFh:000Dh    P ? DB FF
6BFEh  ff                   FEBFh:000Eh    P ? DB FF
6BFFh  ff                   FEBFh:000Fh    P ? DB FF
6C00h  ff                   FEC0h:0000h    P ? DB FF
6C01h  ff                   FEC0h:0001h    P ? DB FF
6C02h  ff                   FEC0h:0002h    P ? DB FF
6C03h  ff                   FEC0h:0003h    P ? DB FF
6C04h  ff                   FEC0h:0004h    P ? DB FF
6C05h  ff                   FEC0h:0005h    P ? DB FF
6C06h  ff                   FEC0h:0006h    P ? DB FF
6C07h  ff                   FEC0h:0007h    P ? DB FF
6C08h  ff                   FEC0h:0008h    P ? DB FF
6C09h  ff                   FEC0h:0009h    P ? DB FF
6C0Ah  ff                   FEC0h:000Ah    P ? DB FF
6C0Bh  ff                   FEC0h:000Bh    P ? DB FF
6C0Ch  ff                   FEC0h:000Ch    P ? DB FF
6C0Dh  ff                   FEC0h:000Dh    P ? DB FF
6C0Eh  ff                   FEC0h:000Eh    P ? DB FF
6C0Fh  ff                   FEC0h:000Fh    P ? DB FF
6C10h  ff                   FEC1h:0000h    P ? DB FF
6C11h  ff                   FEC1h:0001h    P ? DB FF
6C12h  ff                   FEC1h:0002h    P ? DB FF
6C13h  ff                   FEC1h:0003h    P ? DB FF
6C14h  ff                   FEC1h:0004h    P ? DB FF
6C15h  ff                   FEC1h:0005h    P ? DB FF
6C16h  ff                   FEC1h:0006h    P ? DB FF
6C17h  ff                   FEC1h:0007h    P ? DB FF
6C18h  ff                   FEC1h:0008h    P ? DB FF
6C19h  ff                   FEC1h:0009h    P ? DB FF
6C1Ah  ff                   FEC1h:000Ah    P ? DB FF
6C1Bh  ff                   FEC1h:000Bh    P ? DB FF
6C1Ch  ff                   FEC1h:000Ch    P ? DB FF
6C1Dh  ff                   FEC1h:000Dh    P ? DB FF
6C1Eh  ff                   FEC1h:000Eh    P ? DB FF
6C1Fh  ff                   FEC1h:000Fh    P ? DB FF
6C20h  ff                   FEC2h:0000h    P ? DB FF
6C21h  ff                   FEC2h:0001h    P ? DB FF
6C22h  ff                   FEC2h:0002h    P ? DB FF
6C23h  ff                   FEC2h:0003h    P ? DB FF
6C24h  ff                   FEC2h:0004h    P ? DB FF
6C25h  ff                   FEC2h:0005h    P ? DB FF
6C26h  ff                   FEC2h:0006h    P ? DB FF
6C27h  ff                   FEC2h:0007h    P ? DB FF
6C28h  ff                   FEC2h:0008h    P ? DB FF
6C29h  ff                   FEC2h:0009h    P ? DB FF
6C2Ah  ff                   FEC2h:000Ah    P ? DB FF
6C2Bh  ff                   FEC2h:000Bh    P ? DB FF
6C2Ch  ff                   FEC2h:000Ch    P ? DB FF
6C2Dh  ff                   FEC2h:000Dh    P ? DB FF
6C2Eh  ff                   FEC2h:000Eh    P ? DB FF
6C2Fh  ff                   FEC2h:000Fh    P ? DB FF
6C30h  ff                   FEC3h:0000h    P ? DB FF
6C31h  ff                   FEC3h:0001h    P ? DB FF
6C32h  ff                   FEC3h:0002h    P ? DB FF
6C33h  ff                   FEC3h:0003h    P ? DB FF
6C34h  ff                   FEC3h:0004h    P ? DB FF
6C35h  ff                   FEC3h:0005h    P ? DB FF
6C36h  ff                   FEC3h:0006h    P ? DB FF
6C37h  ff                   FEC3h:0007h    P ? DB FF
6C38h  ff                   FEC3h:0008h    P ? DB FF
6C39h  ff                   FEC3h:0009h    P ? DB FF
6C3Ah  ff                   FEC3h:000Ah    P ? DB FF
6C3Bh  ff                   FEC3h:000Bh    P ? DB FF
6C3Ch  ff                   FEC3h:000Ch    P ? DB FF
6C3Dh  ff                   FEC3h:000Dh    P ? DB FF
6C3Eh  ff                   FEC3h:000Eh    P ? DB FF
6C3Fh  ff                   FEC3h:000Fh    P ? DB FF
6C40h  ff                   FEC4h:0000h    P ? DB FF
6C41h  ff                   FEC4h:0001h    P ? DB FF
6C42h  ff                   FEC4h:0002h    P ? DB FF
6C43h  ff                   FEC4h:0003h    P ? DB FF
6C44h  ff                   FEC4h:0004h    P ? DB FF
6C45h  ff                   FEC4h:0005h    P ? DB FF
6C46h  ff                   FEC4h:0006h    P ? DB FF
6C47h  ff                   FEC4h:0007h    P ? DB FF
6C48h  ff                   FEC4h:0008h    P ? DB FF
6C49h  ff                   FEC4h:0009h    P ? DB FF
6C4Ah  ff                   FEC4h:000Ah    P ? DB FF
6C4Bh  ff                   FEC4h:000Bh    P ? DB FF
6C4Ch  ff                   FEC4h:000Ch    P ? DB FF
6C4Dh  ff                   FEC4h:000Dh    P ? DB FF
6C4Eh  ff                   FEC4h:000Eh    P ? DB FF
6C4Fh  ff                   FEC4h:000Fh    P ? DB FF
6C50h  ff                   FEC5h:0000h    P ? DB FF
6C51h  ff                   FEC5h:0001h    P ? DB FF
6C52h  ff                   FEC5h:0002h    P ? DB FF
6C53h  ff                   FEC5h:0003h    P ? DB FF
6C54h  ff                   FEC5h:0004h    P ? DB FF
6C55h  ff                   FEC5h:0005h    P ? DB FF
6C56h  ff                   FEC5h:0006h    P ? DB FF
6C57h  ff                   FEC5h:0007h    P ? DB FF
6C58h  ff                   FEC5h:0008h    P ? DB FF
6C59h  ff                   FEC5h:0009h    P ? DB FF
6C5Ah  ff                   FEC5h:000Ah    P ? DB FF
6C5Bh  ff                   FEC5h:000Bh    P ? DB FF
6C5Ch  ff                   FEC5h:000Ch    P ? DB FF
6C5Dh  ff                   FEC5h:000Dh    P ? DB FF
6C5Eh  ff                   FEC5h:000Eh    P ? DB FF
6C5Fh  ff                   FEC5h:000Fh    P ? DB FF
6C60h  ff                   FEC6h:0000h    P ? DB FF
6C61h  ff                   FEC6h:0001h    P ? DB FF
6C62h  ff                   FEC6h:0002h    P ? DB FF
6C63h  ff                   FEC6h:0003h    P ? DB FF
6C64h  ff                   FEC6h:0004h    P ? DB FF
6C65h  ff                   FEC6h:0005h    P ? DB FF
6C66h  ff                   FEC6h:0006h    P ? DB FF
6C67h  ff                   FEC6h:0007h    P ? DB FF
6C68h  ff                   FEC6h:0008h    P ? DB FF
6C69h  ff                   FEC6h:0009h    P ? DB FF
6C6Ah  ff                   FEC6h:000Ah    P ? DB FF
6C6Bh  ff                   FEC6h:000Bh    P ? DB FF
6C6Ch  ff                   FEC6h:000Ch    P ? DB FF
6C6Dh  ff                   FEC6h:000Dh    P ? DB FF
6C6Eh  ff                   FEC6h:000Eh    P ? DB FF
6C6Fh  ff                   FEC6h:000Fh    P ? DB FF
6C70h  ff                   FEC7h:0000h    P ? DB FF
6C71h  ff                   FEC7h:0001h    P ? DB FF
6C72h  ff                   FEC7h:0002h    P ? DB FF
6C73h  ff                   FEC7h:0003h    P ? DB FF
6C74h  ff                   FEC7h:0004h    P ? DB FF
6C75h  ff                   FEC7h:0005h    P ? DB FF
6C76h  ff                   FEC7h:0006h    P ? DB FF
6C77h  ff                   FEC7h:0007h    P ? DB FF
6C78h  ff                   FEC7h:0008h    P ? DB FF
6C79h  ff                   FEC7h:0009h    P ? DB FF
6C7Ah  ff                   FEC7h:000Ah    P ? DB FF
6C7Bh  ff                   FEC7h:000Bh    P ? DB FF
6C7Ch  ff                   FEC7h:000Ch    P ? DB FF
6C7Dh  ff                   FEC7h:000Dh    P ? DB FF
6C7Eh  ff                   FEC7h:000Eh    P ? DB FF
6C7Fh  ff                   FEC7h:000Fh    P ? DB FF
6C80h  ff                   FEC8h:0000h    P ? DB FF
6C81h  ff                   FEC8h:0001h    P ? DB FF
6C82h  ff                   FEC8h:0002h    P ? DB FF
6C83h  ff                   FEC8h:0003h    P ? DB FF
6C84h  ff                   FEC8h:0004h    P ? DB FF
6C85h  ff                   FEC8h:0005h    P ? DB FF
6C86h  ff                   FEC8h:0006h    P ? DB FF
6C87h  ff                   FEC8h:0007h    P ? DB FF
6C88h  ff                   FEC8h:0008h    P ? DB FF
6C89h  ff                   FEC8h:0009h    P ? DB FF
6C8Ah  ff                   FEC8h:000Ah    P ? DB FF
6C8Bh  ff                   FEC8h:000Bh    P ? DB FF
6C8Ch  ff                   FEC8h:000Ch    P ? DB FF
6C8Dh  ff                   FEC8h:000Dh    P ? DB FF
6C8Eh  ff                   FEC8h:000Eh    P ? DB FF
6C8Fh  ff                   FEC8h:000Fh    P ? DB FF
6C90h  ff                   FEC9h:0000h    P ? DB FF
6C91h  ff                   FEC9h:0001h    P ? DB FF
6C92h  ff                   FEC9h:0002h    P ? DB FF
6C93h  ff                   FEC9h:0003h    P ? DB FF
6C94h  ff                   FEC9h:0004h    P ? DB FF
6C95h  ff                   FEC9h:0005h    P ? DB FF
6C96h  ff                   FEC9h:0006h    P ? DB FF
6C97h  ff                   FEC9h:0007h    P ? DB FF
6C98h  ff                   FEC9h:0008h    P ? DB FF
6C99h  ff                   FEC9h:0009h    P ? DB FF
6C9Ah  ff                   FEC9h:000Ah    P ? DB FF
6C9Bh  ff                   FEC9h:000Bh    P ? DB FF
6C9Ch  ff                   FEC9h:000Ch    P ? DB FF
6C9Dh  ff                   FEC9h:000Dh    P ? DB FF
6C9Eh  ff                   FEC9h:000Eh    P ? DB FF
6C9Fh  ff                   FEC9h:000Fh    P ? DB FF
6CA0h  ff                   FECAh:0000h    P ? DB FF
6CA1h  ff                   FECAh:0001h    P ? DB FF
6CA2h  ff                   FECAh:0002h    P ? DB FF
6CA3h  ff                   FECAh:0003h    P ? DB FF
6CA4h  ff                   FECAh:0004h    P ? DB FF
6CA5h  ff                   FECAh:0005h    P ? DB FF
6CA6h  ff                   FECAh:0006h    P ? DB FF
6CA7h  ff                   FECAh:0007h    P ? DB FF
6CA8h  ff                   FECAh:0008h    P ? DB FF
6CA9h  ff                   FECAh:0009h    P ? DB FF
6CAAh  ff                   FECAh:000Ah    P ? DB FF
6CABh  ff                   FECAh:000Bh    P ? DB FF
6CACh  ff                   FECAh:000Ch    P ? DB FF
6CADh  ff                   FECAh:000Dh    P ? DB FF
6CAEh  ff                   FECAh:000Eh    P ? DB FF
6CAFh  ff                   FECAh:000Fh    P ? DB FF
6CB0h  ff                   FECBh:0000h    P ? DB FF
6CB1h  ff                   FECBh:0001h    P ? DB FF
6CB2h  ff                   FECBh:0002h    P ? DB FF
6CB3h  ff                   FECBh:0003h    P ? DB FF
6CB4h  ff                   FECBh:0004h    P ? DB FF
6CB5h  ff                   FECBh:0005h    P ? DB FF
6CB6h  ff                   FECBh:0006h    P ? DB FF
6CB7h  ff                   FECBh:0007h    P ? DB FF
6CB8h  ff                   FECBh:0008h    P ? DB FF
6CB9h  ff                   FECBh:0009h    P ? DB FF
6CBAh  ff                   FECBh:000Ah    P ? DB FF
6CBBh  ff                   FECBh:000Bh    P ? DB FF
6CBCh  ff                   FECBh:000Ch    P ? DB FF
6CBDh  ff                   FECBh:000Dh    P ? DB FF
6CBEh  ff                   FECBh:000Eh    P ? DB FF
6CBFh  ff                   FECBh:000Fh    P ? DB FF
6CC0h  ff                   FECCh:0000h    P ? DB FF
6CC1h  ff                   FECCh:0001h    P ? DB FF
6CC2h  ff                   FECCh:0002h    P ? DB FF
6CC3h  ff                   FECCh:0003h    P ? DB FF
6CC4h  ff                   FECCh:0004h    P ? DB FF
6CC5h  ff                   FECCh:0005h    P ? DB FF
6CC6h  ff                   FECCh:0006h    P ? DB FF
6CC7h  ff                   FECCh:0007h    P ? DB FF
6CC8h  ff                   FECCh:0008h    P ? DB FF
6CC9h  ff                   FECCh:0009h    P ? DB FF
6CCAh  ff                   FECCh:000Ah    P ? DB FF
6CCBh  ff                   FECCh:000Bh    P ? DB FF
6CCCh  ff                   FECCh:000Ch    P ? DB FF
6CCDh  ff                   FECCh:000Dh    P ? DB FF
6CCEh  ff                   FECCh:000Eh    P ? DB FF
6CCFh  ff                   FECCh:000Fh    P ? DB FF
6CD0h  ff                   FECDh:0000h    P ? DB FF
6CD1h  ff                   FECDh:0001h    P ? DB FF
6CD2h  ff                   FECDh:0002h    P ? DB FF
6CD3h  ff                   FECDh:0003h    P ? DB FF
6CD4h  ff                   FECDh:0004h    P ? DB FF
6CD5h  ff                   FECDh:0005h    P ? DB FF
6CD6h  ff                   FECDh:0006h    P ? DB FF
6CD7h  ff                   FECDh:0007h    P ? DB FF
6CD8h  ff                   FECDh:0008h    P ? DB FF
6CD9h  ff                   FECDh:0009h    P ? DB FF
6CDAh  ff                   FECDh:000Ah    P ? DB FF
6CDBh  ff                   FECDh:000Bh    P ? DB FF
6CDCh  ff                   FECDh:000Ch    P ? DB FF
6CDDh  ff                   FECDh:000Dh    P ? DB FF
6CDEh  ff                   FECDh:000Eh    P ? DB FF
6CDFh  ff                   FECDh:000Fh    P ? DB FF
6CE0h  ff                   FECEh:0000h    P ? DB FF
6CE1h  ff                   FECEh:0001h    P ? DB FF
6CE2h  ff                   FECEh:0002h    P ? DB FF
6CE3h  ff                   FECEh:0003h    P ? DB FF
6CE4h  ff                   FECEh:0004h    P ? DB FF
6CE5h  ff                   FECEh:0005h    P ? DB FF
6CE6h  ff                   FECEh:0006h    P ? DB FF
6CE7h  ff                   FECEh:0007h    P ? DB FF
6CE8h  ff                   FECEh:0008h    P ? DB FF
6CE9h  ff                   FECEh:0009h    P ? DB FF
6CEAh  ff                   FECEh:000Ah    P ? DB FF
6CEBh  ff                   FECEh:000Bh    P ? DB FF
6CECh  ff                   FECEh:000Ch    P ? DB FF
6CEDh  ff                   FECEh:000Dh    P ? DB FF
6CEEh  ff                   FECEh:000Eh    P ? DB FF
6CEFh  ff                   FECEh:000Fh    P ? DB FF
6CF0h  ff                   FECFh:0000h    P ? DB FF
6CF1h  ff                   FECFh:0001h    P ? DB FF
6CF2h  ff                   FECFh:0002h    P ? DB FF
6CF3h  ff                   FECFh:0003h    P ? DB FF
6CF4h  ff                   FECFh:0004h    P ? DB FF
6CF5h  ff                   FECFh:0005h    P ? DB FF
6CF6h  ff                   FECFh:0006h    P ? DB FF
6CF7h  ff                   FECFh:0007h    P ? DB FF
6CF8h  ff                   FECFh:0008h    P ? DB FF
6CF9h  ff                   FECFh:0009h    P ? DB FF
6CFAh  ff                   FECFh:000Ah    P ? DB FF
6CFBh  ff                   FECFh:000Bh    P ? DB FF
6CFCh  ff                   FECFh:000Ch    P ? DB FF
6CFDh  ff                   FECFh:000Dh    P ? DB FF
6CFEh  ff                   FECFh:000Eh    P ? DB FF
6CFFh  ff                   FECFh:000Fh    P ? DB FF
6D00h  ff                   FED0h:0000h    P ? DB FF
6D01h  ff                   FED0h:0001h    P ? DB FF
6D02h  ff                   FED0h:0002h    P ? DB FF
6D03h  ff                   FED0h:0003h    P ? DB FF
6D04h  ff                   FED0h:0004h    P ? DB FF
6D05h  ff                   FED0h:0005h    P ? DB FF
6D06h  ff                   FED0h:0006h    P ? DB FF
6D07h  ff                   FED0h:0007h    P ? DB FF
6D08h  ff                   FED0h:0008h    P ? DB FF
6D09h  ff                   FED0h:0009h    P ? DB FF
6D0Ah  ff                   FED0h:000Ah    P ? DB FF
6D0Bh  ff                   FED0h:000Bh    P ? DB FF
6D0Ch  ff                   FED0h:000Ch    P ? DB FF
6D0Dh  ff                   FED0h:000Dh    P ? DB FF
6D0Eh  ff                   FED0h:000Eh    P ? DB FF
6D0Fh  ff                   FED0h:000Fh    P ? DB FF
6D10h  ff                   FED1h:0000h    P ? DB FF
6D11h  ff                   FED1h:0001h    P ? DB FF
6D12h  ff                   FED1h:0002h    P ? DB FF
6D13h  ff                   FED1h:0003h    P ? DB FF
6D14h  ff                   FED1h:0004h    P ? DB FF
6D15h  ff                   FED1h:0005h    P ? DB FF
6D16h  ff                   FED1h:0006h    P ? DB FF
6D17h  ff                   FED1h:0007h    P ? DB FF
6D18h  ff                   FED1h:0008h    P ? DB FF
6D19h  ff                   FED1h:0009h    P ? DB FF
6D1Ah  ff                   FED1h:000Ah    P ? DB FF
6D1Bh  ff                   FED1h:000Bh    P ? DB FF
6D1Ch  ff                   FED1h:000Ch    P ? DB FF
6D1Dh  ff                   FED1h:000Dh    P ? DB FF
6D1Eh  ff                   FED1h:000Eh    P ? DB FF
6D1Fh  ff                   FED1h:000Fh    P ? DB FF
6D20h  ff                   FED2h:0000h    P ? DB FF
6D21h  ff                   FED2h:0001h    P ? DB FF
6D22h  ff                   FED2h:0002h    P ? DB FF
6D23h  ff                   FED2h:0003h    P ? DB FF
6D24h  ff                   FED2h:0004h    P ? DB FF
6D25h  ff                   FED2h:0005h    P ? DB FF
6D26h  ff                   FED2h:0006h    P ? DB FF
6D27h  ff                   FED2h:0007h    P ? DB FF
6D28h  ff                   FED2h:0008h    P ? DB FF
6D29h  ff                   FED2h:0009h    P ? DB FF
6D2Ah  ff                   FED2h:000Ah    P ? DB FF
6D2Bh  ff                   FED2h:000Bh    P ? DB FF
6D2Ch  ff                   FED2h:000Ch    P ? DB FF
6D2Dh  ff                   FED2h:000Dh    P ? DB FF
6D2Eh  ff                   FED2h:000Eh    P ? DB FF
6D2Fh  ff                   FED2h:000Fh    P ? DB FF
6D30h  ff                   FED3h:0000h    P ? DB FF
6D31h  ff                   FED3h:0001h    P ? DB FF
6D32h  ff                   FED3h:0002h    P ? DB FF
6D33h  ff                   FED3h:0003h    P ? DB FF
6D34h  ff                   FED3h:0004h    P ? DB FF
6D35h  ff                   FED3h:0005h    P ? DB FF
6D36h  ff                   FED3h:0006h    P ? DB FF
6D37h  ff                   FED3h:0007h    P ? DB FF
6D38h  ff                   FED3h:0008h    P ? DB FF
6D39h  ff                   FED3h:0009h    P ? DB FF
6D3Ah  ff                   FED3h:000Ah    P ? DB FF
6D3Bh  ff                   FED3h:000Bh    P ? DB FF
6D3Ch  ff                   FED3h:000Ch    P ? DB FF
6D3Dh  ff                   FED3h:000Dh    P ? DB FF
6D3Eh  ff                   FED3h:000Eh    P ? DB FF
6D3Fh  ff                   FED3h:000Fh    P ? DB FF
6D40h  ff                   FED4h:0000h    P ? DB FF
6D41h  ff                   FED4h:0001h    P ? DB FF
6D42h  ff                   FED4h:0002h    P ? DB FF
6D43h  ff                   FED4h:0003h    P ? DB FF
6D44h  ff                   FED4h:0004h    P ? DB FF
6D45h  ff                   FED4h:0005h    P ? DB FF
6D46h  ff                   FED4h:0006h    P ? DB FF
6D47h  ff                   FED4h:0007h    P ? DB FF
6D48h  ff                   FED4h:0008h    P ? DB FF
6D49h  ff                   FED4h:0009h    P ? DB FF
6D4Ah  ff                   FED4h:000Ah    P ? DB FF
6D4Bh  ff                   FED4h:000Bh    P ? DB FF
6D4Ch  ff                   FED4h:000Ch    P ? DB FF
6D4Dh  ff                   FED4h:000Dh    P ? DB FF
6D4Eh  ff                   FED4h:000Eh    P ? DB FF
6D4Fh  ff                   FED4h:000Fh    P ? DB FF
6D50h  ff                   FED5h:0000h    P ? DB FF
6D51h  ff                   FED5h:0001h    P ? DB FF
6D52h  ff                   FED5h:0002h    P ? DB FF
6D53h  ff                   FED5h:0003h    P ? DB FF
6D54h  ff                   FED5h:0004h    P ? DB FF
6D55h  ff                   FED5h:0005h    P ? DB FF
6D56h  ff                   FED5h:0006h    P ? DB FF
6D57h  ff                   FED5h:0007h    P ? DB FF
6D58h  ff                   FED5h:0008h    P ? DB FF
6D59h  ff                   FED5h:0009h    P ? DB FF
6D5Ah  ff                   FED5h:000Ah    P ? DB FF
6D5Bh  ff                   FED5h:000Bh    P ? DB FF
6D5Ch  ff                   FED5h:000Ch    P ? DB FF
6D5Dh  ff                   FED5h:000Dh    P ? DB FF
6D5Eh  ff                   FED5h:000Eh    P ? DB FF
6D5Fh  ff                   FED5h:000Fh    P ? DB FF
6D60h  ff                   FED6h:0000h    P ? DB FF
6D61h  ff                   FED6h:0001h    P ? DB FF
6D62h  ff                   FED6h:0002h    P ? DB FF
6D63h  ff                   FED6h:0003h    P ? DB FF
6D64h  ff                   FED6h:0004h    P ? DB FF
6D65h  ff                   FED6h:0005h    P ? DB FF
6D66h  ff                   FED6h:0006h    P ? DB FF
6D67h  ff                   FED6h:0007h    P ? DB FF
6D68h  ff                   FED6h:0008h    P ? DB FF
6D69h  ff                   FED6h:0009h    P ? DB FF
6D6Ah  ff                   FED6h:000Ah    P ? DB FF
6D6Bh  ff                   FED6h:000Bh    P ? DB FF
6D6Ch  ff                   FED6h:000Ch    P ? DB FF
6D6Dh  ff                   FED6h:000Dh    P ? DB FF
6D6Eh  ff                   FED6h:000Eh    P ? DB FF
6D6Fh  ff                   FED6h:000Fh    P ? DB FF
6D70h  ff                   FED7h:0000h    P ? DB FF
6D71h  ff                   FED7h:0001h    P ? DB FF
6D72h  ff                   FED7h:0002h    P ? DB FF
6D73h  ff                   FED7h:0003h    P ? DB FF
6D74h  ff                   FED7h:0004h    P ? DB FF
6D75h  ff                   FED7h:0005h    P ? DB FF
6D76h  ff                   FED7h:0006h    P ? DB FF
6D77h  ff                   FED7h:0007h    P ? DB FF
6D78h  ff                   FED7h:0008h    P ? DB FF
6D79h  ff                   FED7h:0009h    P ? DB FF
6D7Ah  ff                   FED7h:000Ah    P ? DB FF
6D7Bh  ff                   FED7h:000Bh    P ? DB FF
6D7Ch  ff                   FED7h:000Ch    P ? DB FF
6D7Dh  ff                   FED7h:000Dh    P ? DB FF
6D7Eh  ff                   FED7h:000Eh    P ? DB FF
6D7Fh  ff                   FED7h:000Fh    P ? DB FF
6D80h  ff                   FED8h:0000h    P ? DB FF
6D81h  ff                   FED8h:0001h    P ? DB FF
6D82h  ff                   FED8h:0002h    P ? DB FF
6D83h  ff                   FED8h:0003h    P ? DB FF
6D84h  ff                   FED8h:0004h    P ? DB FF
6D85h  ff                   FED8h:0005h    P ? DB FF
6D86h  ff                   FED8h:0006h    P ? DB FF
6D87h  ff                   FED8h:0007h    P ? DB FF
6D88h  ff                   FED8h:0008h    P ? DB FF
6D89h  ff                   FED8h:0009h    P ? DB FF
6D8Ah  ff                   FED8h:000Ah    P ? DB FF
6D8Bh  ff                   FED8h:000Bh    P ? DB FF
6D8Ch  ff                   FED8h:000Ch    P ? DB FF
6D8Dh  ff                   FED8h:000Dh    P ? DB FF
6D8Eh  ff                   FED8h:000Eh    P ? DB FF
6D8Fh  ff                   FED8h:000Fh    P ? DB FF
6D90h  ff                   FED9h:0000h    P ? DB FF
6D91h  ff                   FED9h:0001h    P ? DB FF
6D92h  ff                   FED9h:0002h    P ? DB FF
6D93h  ff                   FED9h:0003h    P ? DB FF
6D94h  ff                   FED9h:0004h    P ? DB FF
6D95h  ff                   FED9h:0005h    P ? DB FF
6D96h  ff                   FED9h:0006h    P ? DB FF
6D97h  ff                   FED9h:0007h    P ? DB FF
6D98h  ff                   FED9h:0008h    P ? DB FF
6D99h  ff                   FED9h:0009h    P ? DB FF
6D9Ah  ff                   FED9h:000Ah    P ? DB FF
6D9Bh  ff                   FED9h:000Bh    P ? DB FF
6D9Ch  ff                   FED9h:000Ch    P ? DB FF
6D9Dh  ff                   FED9h:000Dh    P ? DB FF
6D9Eh  ff                   FED9h:000Eh    P ? DB FF
6D9Fh  ff                   FED9h:000Fh    P ? DB FF
6DA0h  ff                   FEDAh:0000h    P ? DB FF
6DA1h  ff                   FEDAh:0001h    P ? DB FF
6DA2h  ff                   FEDAh:0002h    P ? DB FF
6DA3h  ff                   FEDAh:0003h    P ? DB FF
6DA4h  ff                   FEDAh:0004h    P ? DB FF
6DA5h  ff                   FEDAh:0005h    P ? DB FF
6DA6h  ff                   FEDAh:0006h    P ? DB FF
6DA7h  ff                   FEDAh:0007h    P ? DB FF
6DA8h  ff                   FEDAh:0008h    P ? DB FF
6DA9h  ff                   FEDAh:0009h    P ? DB FF
6DAAh  ff                   FEDAh:000Ah    P ? DB FF
6DABh  ff                   FEDAh:000Bh    P ? DB FF
6DACh  ff                   FEDAh:000Ch    P ? DB FF
6DADh  ff                   FEDAh:000Dh    P ? DB FF
6DAEh  ff                   FEDAh:000Eh    P ? DB FF
6DAFh  ff                   FEDAh:000Fh    P ? DB FF
6DB0h  ff                   FEDBh:0000h    P ? DB FF
6DB1h  ff                   FEDBh:0001h    P ? DB FF
6DB2h  ff                   FEDBh:0002h    P ? DB FF
6DB3h  ff                   FEDBh:0003h    P ? DB FF
6DB4h  ff                   FEDBh:0004h    P ? DB FF
6DB5h  ff                   FEDBh:0005h    P ? DB FF
6DB6h  ff                   FEDBh:0006h    P ? DB FF
6DB7h  ff                   FEDBh:0007h    P ? DB FF
6DB8h  ff                   FEDBh:0008h    P ? DB FF
6DB9h  ff                   FEDBh:0009h    P ? DB FF
6DBAh  ff                   FEDBh:000Ah    P ? DB FF
6DBBh  ff                   FEDBh:000Bh    P ? DB FF
6DBCh  ff                   FEDBh:000Ch    P ? DB FF
6DBDh  ff                   FEDBh:000Dh    P ? DB FF
6DBEh  ff                   FEDBh:000Eh    P ? DB FF
6DBFh  ff                   FEDBh:000Fh    P ? DB FF
6DC0h  ff                   FEDCh:0000h    P ? DB FF
6DC1h  ff                   FEDCh:0001h    P ? DB FF
6DC2h  ff                   FEDCh:0002h    P ? DB FF
6DC3h  ff                   FEDCh:0003h    P ? DB FF
6DC4h  ff                   FEDCh:0004h    P ? DB FF
6DC5h  ff                   FEDCh:0005h    P ? DB FF
6DC6h  ff                   FEDCh:0006h    P ? DB FF
6DC7h  ff                   FEDCh:0007h    P ? DB FF
6DC8h  ff                   FEDCh:0008h    P ? DB FF
6DC9h  ff                   FEDCh:0009h    P ? DB FF
6DCAh  ff                   FEDCh:000Ah    P ? DB FF
6DCBh  ff                   FEDCh:000Bh    P ? DB FF
6DCCh  ff                   FEDCh:000Ch    P ? DB FF
6DCDh  ff                   FEDCh:000Dh    P ? DB FF
6DCEh  ff                   FEDCh:000Eh    P ? DB FF
6DCFh  ff                   FEDCh:000Fh    P ? DB FF
6DD0h  ff                   FEDDh:0000h    P ? DB FF
6DD1h  ff                   FEDDh:0001h    P ? DB FF
6DD2h  ff                   FEDDh:0002h    P ? DB FF
6DD3h  ff                   FEDDh:0003h    P ? DB FF
6DD4h  ff                   FEDDh:0004h    P ? DB FF
6DD5h  ff                   FEDDh:0005h    P ? DB FF
6DD6h  ff                   FEDDh:0006h    P ? DB FF
6DD7h  ff                   FEDDh:0007h    P ? DB FF
6DD8h  ff                   FEDDh:0008h    P ? DB FF
6DD9h  ff                   FEDDh:0009h    P ? DB FF
6DDAh  ff                   FEDDh:000Ah    P ? DB FF
6DDBh  ff                   FEDDh:000Bh    P ? DB FF
6DDCh  ff                   FEDDh:000Ch    P ? DB FF
6DDDh  ff                   FEDDh:000Dh    P ? DB FF
6DDEh  ff                   FEDDh:000Eh    P ? DB FF
6DDFh  ff                   FEDDh:000Fh    P ? DB FF
6DE0h  ff                   FEDEh:0000h    P ? DB FF
6DE1h  ff                   FEDEh:0001h    P ? DB FF
6DE2h  ff                   FEDEh:0002h    P ? DB FF
6DE3h  ff                   FEDEh:0003h    P ? DB FF
6DE4h  ff                   FEDEh:0004h    P ? DB FF
6DE5h  ff                   FEDEh:0005h    P ? DB FF
6DE6h  ff                   FEDEh:0006h    P ? DB FF
6DE7h  ff                   FEDEh:0007h    P ? DB FF
6DE8h  ff                   FEDEh:0008h    P ? DB FF
6DE9h  ff                   FEDEh:0009h    P ? DB FF
6DEAh  ff                   FEDEh:000Ah    P ? DB FF
6DEBh  ff                   FEDEh:000Bh    P ? DB FF
6DECh  ff                   FEDEh:000Ch    P ? DB FF
6DEDh  ff                   FEDEh:000Dh    P ? DB FF
6DEEh  ff                   FEDEh:000Eh    P ? DB FF
6DEFh  ff                   FEDEh:000Fh    P ? DB FF
6DF0h  ff                   FEDFh:0000h    P ? DB FF
6DF1h  ff                   FEDFh:0001h    P ? DB FF
6DF2h  ff                   FEDFh:0002h    P ? DB FF
6DF3h  ff                   FEDFh:0003h    P ? DB FF
6DF4h  ff                   FEDFh:0004h    P ? DB FF
6DF5h  ff                   FEDFh:0005h    P ? DB FF
6DF6h  ff                   FEDFh:0006h    P ? DB FF
6DF7h  ff                   FEDFh:0007h    P ? DB FF
6DF8h  ff                   FEDFh:0008h    P ? DB FF
6DF9h  ff                   FEDFh:0009h    P ? DB FF
6DFAh  ff                   FEDFh:000Ah    P ? DB FF
6DFBh  ff                   FEDFh:000Bh    P ? DB FF
6DFCh  ff                   FEDFh:000Ch    P ? DB FF
6DFDh  ff                   FEDFh:000Dh    P ? DB FF
6DFEh  ff                   FEDFh:000Eh    P ? DB FF
6DFFh  ff                   FEDFh:000Fh    P ? DB FF
6E00h  ff                   FEE0h:0000h    P ? DB FF
6E01h  ff                   FEE0h:0001h    P ? DB FF
6E02h  ff                   FEE0h:0002h    P ? DB FF
6E03h  ff                   FEE0h:0003h    P ? DB FF
6E04h  ff                   FEE0h:0004h    P ? DB FF
6E05h  ff                   FEE0h:0005h    P ? DB FF
6E06h  ff                   FEE0h:0006h    P ? DB FF
6E07h  ff                   FEE0h:0007h    P ? DB FF
6E08h  ff                   FEE0h:0008h    P ? DB FF
6E09h  ff                   FEE0h:0009h    P ? DB FF
6E0Ah  ff                   FEE0h:000Ah    P ? DB FF
6E0Bh  ff                   FEE0h:000Bh    P ? DB FF
6E0Ch  ff                   FEE0h:000Ch    P ? DB FF
6E0Dh  ff                   FEE0h:000Dh    P ? DB FF
6E0Eh  ff                   FEE0h:000Eh    P ? DB FF
6E0Fh  ff                   FEE0h:000Fh    P ? DB FF
6E10h  ff                   FEE1h:0000h    P ? DB FF
6E11h  ff                   FEE1h:0001h    P ? DB FF
6E12h  ff                   FEE1h:0002h    P ? DB FF
6E13h  ff                   FEE1h:0003h    P ? DB FF
6E14h  ff                   FEE1h:0004h    P ? DB FF
6E15h  ff                   FEE1h:0005h    P ? DB FF
6E16h  ff                   FEE1h:0006h    P ? DB FF
6E17h  ff                   FEE1h:0007h    P ? DB FF
6E18h  ff                   FEE1h:0008h    P ? DB FF
6E19h  ff                   FEE1h:0009h    P ? DB FF
6E1Ah  ff                   FEE1h:000Ah    P ? DB FF
6E1Bh  ff                   FEE1h:000Bh    P ? DB FF
6E1Ch  ff                   FEE1h:000Ch    P ? DB FF
6E1Dh  ff                   FEE1h:000Dh    P ? DB FF
6E1Eh  ff                   FEE1h:000Eh    P ? DB FF
6E1Fh  ff                   FEE1h:000Fh    P ? DB FF
6E20h  ff                   FEE2h:0000h    P ? DB FF
6E21h  ff                   FEE2h:0001h    P ? DB FF
6E22h  ff                   FEE2h:0002h    P ? DB FF
6E23h  ff                   FEE2h:0003h    P ? DB FF
6E24h  ff                   FEE2h:0004h    P ? DB FF
6E25h  ff                   FEE2h:0005h    P ? DB FF
6E26h  ff                   FEE2h:0006h    P ? DB FF
6E27h  ff                   FEE2h:0007h    P ? DB FF
6E28h  ff                   FEE2h:0008h    P ? DB FF
6E29h  ff                   FEE2h:0009h    P ? DB FF
6E2Ah  ff                   FEE2h:000Ah    P ? DB FF
6E2Bh  ff                   FEE2h:000Bh    P ? DB FF
6E2Ch  ff                   FEE2h:000Ch    P ? DB FF
6E2Dh  ff                   FEE2h:000Dh    P ? DB FF
6E2Eh  ff                   FEE2h:000Eh    P ? DB FF
6E2Fh  ff                   FEE2h:000Fh    P ? DB FF
6E30h  ff                   FEE3h:0000h    P ? DB FF
6E31h  ff                   FEE3h:0001h    P ? DB FF
6E32h  ff                   FEE3h:0002h    P ? DB FF
6E33h  ff                   FEE3h:0003h    P ? DB FF
6E34h  ff                   FEE3h:0004h    P ? DB FF
6E35h  ff                   FEE3h:0005h    P ? DB FF
6E36h  ff                   FEE3h:0006h    P ? DB FF
6E37h  ff                   FEE3h:0007h    P ? DB FF
6E38h  ff                   FEE3h:0008h    P ? DB FF
6E39h  ff                   FEE3h:0009h    P ? DB FF
6E3Ah  ff                   FEE3h:000Ah    P ? DB FF
6E3Bh  ff                   FEE3h:000Bh    P ? DB FF
6E3Ch  ff                   FEE3h:000Ch    P ? DB FF
6E3Dh  ff                   FEE3h:000Dh    P ? DB FF
6E3Eh  ff                   FEE3h:000Eh    P ? DB FF
6E3Fh  ff                   FEE3h:000Fh    P ? DB FF
6E40h  ff                   FEE4h:0000h    P ? DB FF
6E41h  ff                   FEE4h:0001h    P ? DB FF
6E42h  ff                   FEE4h:0002h    P ? DB FF
6E43h  ff                   FEE4h:0003h    P ? DB FF
6E44h  ff                   FEE4h:0004h    P ? DB FF
6E45h  ff                   FEE4h:0005h    P ? DB FF
6E46h  ff                   FEE4h:0006h    P ? DB FF
6E47h  ff                   FEE4h:0007h    P ? DB FF
6E48h  ff                   FEE4h:0008h    P ? DB FF
6E49h  ff                   FEE4h:0009h    P ? DB FF
6E4Ah  ff                   FEE4h:000Ah    P ? DB FF
6E4Bh  ff                   FEE4h:000Bh    P ? DB FF
6E4Ch  ff                   FEE4h:000Ch    P ? DB FF
6E4Dh  ff                   FEE4h:000Dh    P ? DB FF
6E4Eh  ff                   FEE4h:000Eh    P ? DB FF
6E4Fh  ff                   FEE4h:000Fh    P ? DB FF
6E50h  ff                   FEE5h:0000h    P ? DB FF
6E51h  ff                   FEE5h:0001h    P ? DB FF
6E52h  ff                   FEE5h:0002h    P ? DB FF
6E53h  ff                   FEE5h:0003h    P ? DB FF
6E54h  ff                   FEE5h:0004h    P ? DB FF
6E55h  ff                   FEE5h:0005h    P ? DB FF
6E56h  ff                   FEE5h:0006h    P ? DB FF
6E57h  ff                   FEE5h:0007h    P ? DB FF
6E58h  ff                   FEE5h:0008h    P ? DB FF
6E59h  ff                   FEE5h:0009h    P ? DB FF
6E5Ah  ff                   FEE5h:000Ah    P ? DB FF
6E5Bh  ff                   FEE5h:000Bh    P ? DB FF
6E5Ch  ff                   FEE5h:000Ch    P ? DB FF
6E5Dh  ff                   FEE5h:000Dh    P ? DB FF
6E5Eh  ff                   FEE5h:000Eh    P ? DB FF
6E5Fh  ff                   FEE5h:000Fh    P ? DB FF
6E60h  ff                   FEE6h:0000h    P ? DB FF
6E61h  ff                   FEE6h:0001h    P ? DB FF
6E62h  ff                   FEE6h:0002h    P ? DB FF
6E63h  ff                   FEE6h:0003h    P ? DB FF
6E64h  ff                   FEE6h:0004h    P ? DB FF
6E65h  ff                   FEE6h:0005h    P ? DB FF
6E66h  ff                   FEE6h:0006h    P ? DB FF
6E67h  ff                   FEE6h:0007h    P ? DB FF
6E68h  ff                   FEE6h:0008h    P ? DB FF
6E69h  ff                   FEE6h:0009h    P ? DB FF
6E6Ah  ff                   FEE6h:000Ah    P ? DB FF
6E6Bh  ff                   FEE6h:000Bh    P ? DB FF
6E6Ch  ff                   FEE6h:000Ch    P ? DB FF
6E6Dh  ff                   FEE6h:000Dh    P ? DB FF
6E6Eh  ff                   FEE6h:000Eh    P ? DB FF
6E6Fh  ff                   FEE6h:000Fh    P ? DB FF
6E70h  ff                   FEE7h:0000h    P ? DB FF
6E71h  ff                   FEE7h:0001h    P ? DB FF
6E72h  ff                   FEE7h:0002h    P ? DB FF
6E73h  ff                   FEE7h:0003h    P ? DB FF
6E74h  ff                   FEE7h:0004h    P ? DB FF
6E75h  ff                   FEE7h:0005h    P ? DB FF
6E76h  ff                   FEE7h:0006h    P ? DB FF
6E77h  ff                   FEE7h:0007h    P ? DB FF
6E78h  ff                   FEE7h:0008h    P ? DB FF
6E79h  ff                   FEE7h:0009h    P ? DB FF
6E7Ah  ff                   FEE7h:000Ah    P ? DB FF
6E7Bh  ff                   FEE7h:000Bh    P ? DB FF
6E7Ch  ff                   FEE7h:000Ch    P ? DB FF
6E7Dh  ff                   FEE7h:000Dh    P ? DB FF
6E7Eh  ff                   FEE7h:000Eh    P ? DB FF
6E7Fh  ff                   FEE7h:000Fh    P ? DB FF
6E80h  ff                   FEE8h:0000h    P ? DB FF
6E81h  ff                   FEE8h:0001h    P ? DB FF
6E82h  ff                   FEE8h:0002h    P ? DB FF
6E83h  ff                   FEE8h:0003h    P ? DB FF
6E84h  ff                   FEE8h:0004h    P ? DB FF
6E85h  ff                   FEE8h:0005h    P ? DB FF
6E86h  ff                   FEE8h:0006h    P ? DB FF
6E87h  ff                   FEE8h:0007h    P ? DB FF
6E88h  ff                   FEE8h:0008h    P ? DB FF
6E89h  ff                   FEE8h:0009h    P ? DB FF
6E8Ah  ff                   FEE8h:000Ah    P ? DB FF
6E8Bh  ff                   FEE8h:000Bh    P ? DB FF
6E8Ch  ff                   FEE8h:000Ch    P ? DB FF
6E8Dh  ff                   FEE8h:000Dh    P ? DB FF
6E8Eh  ff                   FEE8h:000Eh    P ? DB FF
6E8Fh  ff                   FEE8h:000Fh    P ? DB FF
6E90h  ff                   FEE9h:0000h    P ? DB FF
6E91h  ff                   FEE9h:0001h    P ? DB FF
6E92h  ff                   FEE9h:0002h    P ? DB FF
6E93h  ff                   FEE9h:0003h    P ? DB FF
6E94h  ff                   FEE9h:0004h    P ? DB FF
6E95h  ff                   FEE9h:0005h    P ? DB FF
6E96h  ff                   FEE9h:0006h    P ? DB FF
6E97h  ff                   FEE9h:0007h    P ? DB FF
6E98h  ff                   FEE9h:0008h    P ? DB FF
6E99h  ff                   FEE9h:0009h    P ? DB FF
6E9Ah  ff                   FEE9h:000Ah    P ? DB FF
6E9Bh  ff                   FEE9h:000Bh    P ? DB FF
6E9Ch  ff                   FEE9h:000Ch    P ? DB FF
6E9Dh  ff                   FEE9h:000Dh    P ? DB FF
6E9Eh  ff                   FEE9h:000Eh    P ? DB FF
6E9Fh  ff                   FEE9h:000Fh    P ? DB FF
6EA0h  ff                   FEEAh:0000h    P ? DB FF
6EA1h  ff                   FEEAh:0001h    P ? DB FF
6EA2h  ff                   FEEAh:0002h    P ? DB FF
6EA3h  ff                   FEEAh:0003h    P ? DB FF
6EA4h  ff                   FEEAh:0004h    P ? DB FF
6EA5h  ff                   FEEAh:0005h    P ? DB FF
6EA6h  ff                   FEEAh:0006h    P ? DB FF
6EA7h  ff                   FEEAh:0007h    P ? DB FF
6EA8h  ff                   FEEAh:0008h    P ? DB FF
6EA9h  ff                   FEEAh:0009h    P ? DB FF
6EAAh  ff                   FEEAh:000Ah    P ? DB FF
6EABh  ff                   FEEAh:000Bh    P ? DB FF
6EACh  ff                   FEEAh:000Ch    P ? DB FF
6EADh  ff                   FEEAh:000Dh    P ? DB FF
6EAEh  ff                   FEEAh:000Eh    P ? DB FF
6EAFh  ff                   FEEAh:000Fh    P ? DB FF
6EB0h  ff                   FEEBh:0000h    P ? DB FF
6EB1h  ff                   FEEBh:0001h    P ? DB FF
6EB2h  ff                   FEEBh:0002h    P ? DB FF
6EB3h  ff                   FEEBh:0003h    P ? DB FF
6EB4h  ff                   FEEBh:0004h    P ? DB FF
6EB5h  ff                   FEEBh:0005h    P ? DB FF
6EB6h  ff                   FEEBh:0006h    P ? DB FF
6EB7h  ff                   FEEBh:0007h    P ? DB FF
6EB8h  ff                   FEEBh:0008h    P ? DB FF
6EB9h  ff                   FEEBh:0009h    P ? DB FF
6EBAh  ff                   FEEBh:000Ah    P ? DB FF
6EBBh  ff                   FEEBh:000Bh    P ? DB FF
6EBCh  ff                   FEEBh:000Ch    P ? DB FF
6EBDh  ff                   FEEBh:000Dh    P ? DB FF
6EBEh  ff                   FEEBh:000Eh    P ? DB FF
6EBFh  ff                   FEEBh:000Fh    P ? DB FF
6EC0h  ff                   FEECh:0000h    P ? DB FF
6EC1h  ff                   FEECh:0001h    P ? DB FF
6EC2h  ff                   FEECh:0002h    P ? DB FF
6EC3h  ff                   FEECh:0003h    P ? DB FF
6EC4h  ff                   FEECh:0004h    P ? DB FF
6EC5h  ff                   FEECh:0005h    P ? DB FF
6EC6h  ff                   FEECh:0006h    P ? DB FF
6EC7h  ff                   FEECh:0007h    P ? DB FF
6EC8h  ff                   FEECh:0008h    P ? DB FF
6EC9h  ff                   FEECh:0009h    P ? DB FF
6ECAh  ff                   FEECh:000Ah    P ? DB FF
6ECBh  ff                   FEECh:000Bh    P ? DB FF
6ECCh  ff                   FEECh:000Ch    P ? DB FF
6ECDh  ff                   FEECh:000Dh    P ? DB FF
6ECEh  ff                   FEECh:000Eh    P ? DB FF
6ECFh  ff                   FEECh:000Fh    P ? DB FF
6ED0h  ff                   FEEDh:0000h    P ? DB FF
6ED1h  ff                   FEEDh:0001h    P ? DB FF
6ED2h  ff                   FEEDh:0002h    P ? DB FF
6ED3h  ff                   FEEDh:0003h    P ? DB FF
6ED4h  ff                   FEEDh:0004h    P ? DB FF
6ED5h  ff                   FEEDh:0005h    P ? DB FF
6ED6h  ff                   FEEDh:0006h    P ? DB FF
6ED7h  ff                   FEEDh:0007h    P ? DB FF
6ED8h  ff                   FEEDh:0008h    P ? DB FF
6ED9h  ff                   FEEDh:0009h    P ? DB FF
6EDAh  ff                   FEEDh:000Ah    P ? DB FF
6EDBh  ff                   FEEDh:000Bh    P ? DB FF
6EDCh  ff                   FEEDh:000Ch    P ? DB FF
6EDDh  ff                   FEEDh:000Dh    P ? DB FF
6EDEh  ff                   FEEDh:000Eh    P ? DB FF
6EDFh  ff                   FEEDh:000Fh    P ? DB FF
6EE0h  ff                   FEEEh:0000h    P ? DB FF
6EE1h  ff                   FEEEh:0001h    P ? DB FF
6EE2h  ff                   FEEEh:0002h    P ? DB FF
6EE3h  ff                   FEEEh:0003h    P ? DB FF
6EE4h  ff                   FEEEh:0004h    P ? DB FF
6EE5h  ff                   FEEEh:0005h    P ? DB FF
6EE6h  ff                   FEEEh:0006h    P ? DB FF
6EE7h  ff                   FEEEh:0007h    P ? DB FF
6EE8h  ff                   FEEEh:0008h    P ? DB FF
6EE9h  ff                   FEEEh:0009h    P ? DB FF
6EEAh  ff                   FEEEh:000Ah    P ? DB FF
6EEBh  ff                   FEEEh:000Bh    P ? DB FF
6EECh  ff                   FEEEh:000Ch    P ? DB FF
6EEDh  ff                   FEEEh:000Dh    P ? DB FF
6EEEh  ff                   FEEEh:000Eh    P ? DB FF
6EEFh  ff                   FEEEh:000Fh    P ? DB FF
6EF0h  ff                   FEEFh:0000h    P ? DB FF
6EF1h  ff                   FEEFh:0001h    P ? DB FF
6EF2h  ff                   FEEFh:0002h    P ? DB FF
6EF3h  ff                   FEEFh:0003h    P ? DB FF
6EF4h  ff                   FEEFh:0004h    P ? DB FF
6EF5h  ff                   FEEFh:0005h    P ? DB FF
6EF6h  ff                   FEEFh:0006h    P ? DB FF
6EF7h  ff                   FEEFh:0007h    P ? DB FF
6EF8h  ff                   FEEFh:0008h    P ? DB FF
6EF9h  ff                   FEEFh:0009h    P ? DB FF
6EFAh  ff                   FEEFh:000Ah    P ? DB FF
6EFBh  ff                   FEEFh:000Bh    P ? DB FF
6EFCh  ff                   FEEFh:000Ch    P ? DB FF
6EFDh  ff                   FEEFh:000Dh    P ? DB FF
6EFEh  ff                   FEEFh:000Eh    P ? DB FF
6EFFh  ff                   FEEFh:000Fh    P ? DB FF
6F00h  ff                   FEF0h:0000h    P ? DB FF
6F01h  ff                   FEF0h:0001h    P ? DB FF
6F02h  ff                   FEF0h:0002h    P ? DB FF
6F03h  ff                   FEF0h:0003h    P ? DB FF
6F04h  ff                   FEF0h:0004h    P ? DB FF
6F05h  ff                   FEF0h:0005h    P ? DB FF
6F06h  ff                   FEF0h:0006h    P ? DB FF
6F07h  ff                   FEF0h:0007h    P ? DB FF
6F08h  ff                   FEF0h:0008h    P ? DB FF
6F09h  ff                   FEF0h:0009h    P ? DB FF
6F0Ah  ff                   FEF0h:000Ah    P ? DB FF
6F0Bh  ff                   FEF0h:000Bh    P ? DB FF
6F0Ch  ff                   FEF0h:000Ch    P ? DB FF
6F0Dh  ff                   FEF0h:000Dh    P ? DB FF
6F0Eh  ff                   FEF0h:000Eh    P ? DB FF
6F0Fh  ff                   FEF0h:000Fh    P ? DB FF
6F10h  ff                   FEF1h:0000h    P ? DB FF
6F11h  ff                   FEF1h:0001h    P ? DB FF
6F12h  ff                   FEF1h:0002h    P ? DB FF
6F13h  ff                   FEF1h:0003h    P ? DB FF
6F14h  ff                   FEF1h:0004h    P ? DB FF
6F15h  ff                   FEF1h:0005h    P ? DB FF
6F16h  ff                   FEF1h:0006h    P ? DB FF
6F17h  ff                   FEF1h:0007h    P ? DB FF
6F18h  ff                   FEF1h:0008h    P ? DB FF
6F19h  ff                   FEF1h:0009h    P ? DB FF
6F1Ah  ff                   FEF1h:000Ah    P ? DB FF
6F1Bh  ff                   FEF1h:000Bh    P ? DB FF
6F1Ch  ff                   FEF1h:000Ch    P ? DB FF
6F1Dh  ff                   FEF1h:000Dh    P ? DB FF
6F1Eh  ff                   FEF1h:000Eh    P ? DB FF
6F1Fh  ff                   FEF1h:000Fh    P ? DB FF
6F20h  ff                   FEF2h:0000h    P ? DB FF
6F21h  ff                   FEF2h:0001h    P ? DB FF
6F22h  ff                   FEF2h:0002h    P ? DB FF
6F23h  ff                   FEF2h:0003h    P ? DB FF
6F24h  ff                   FEF2h:0004h    P ? DB FF
6F25h  ff                   FEF2h:0005h    P ? DB FF
6F26h  ff                   FEF2h:0006h    P ? DB FF
6F27h  ff                   FEF2h:0007h    P ? DB FF
6F28h  ff                   FEF2h:0008h    P ? DB FF
6F29h  ff                   FEF2h:0009h    P ? DB FF
6F2Ah  ff                   FEF2h:000Ah    P ? DB FF
6F2Bh  ff                   FEF2h:000Bh    P ? DB FF
6F2Ch  ff                   FEF2h:000Ch    P ? DB FF
6F2Dh  ff                   FEF2h:000Dh    P ? DB FF
6F2Eh  ff                   FEF2h:000Eh    P ? DB FF
6F2Fh  ff                   FEF2h:000Fh    P ? DB FF
6F30h  ff                   FEF3h:0000h    P ? DB FF
6F31h  ff                   FEF3h:0001h    P ? DB FF
6F32h  ff                   FEF3h:0002h    P ? DB FF
6F33h  ff                   FEF3h:0003h    P ? DB FF
6F34h  ff                   FEF3h:0004h    P ? DB FF
6F35h  ff                   FEF3h:0005h    P ? DB FF
6F36h  ff                   FEF3h:0006h    P ? DB FF
6F37h  ff                   FEF3h:0007h    P ? DB FF
6F38h  ff                   FEF3h:0008h    P ? DB FF
6F39h  ff                   FEF3h:0009h    P ? DB FF
6F3Ah  ff                   FEF3h:000Ah    P ? DB FF
6F3Bh  ff                   FEF3h:000Bh    P ? DB FF
6F3Ch  ff                   FEF3h:000Ch    P ? DB FF
6F3Dh  ff                   FEF3h:000Dh    P ? DB FF
6F3Eh  ff                   FEF3h:000Eh    P ? DB FF
6F3Fh  ff                   FEF3h:000Fh    P ? DB FF
6F40h  ff                   FEF4h:0000h    P ? DB FF
6F41h  ff                   FEF4h:0001h    P ? DB FF
6F42h  ff                   FEF4h:0002h    P ? DB FF
6F43h  ff                   FEF4h:0003h    P ? DB FF
6F44h  ff                   FEF4h:0004h    P ? DB FF
6F45h  ff                   FEF4h:0005h    P ? DB FF
6F46h  ff                   FEF4h:0006h    P ? DB FF
6F47h  ff                   FEF4h:0007h    P ? DB FF
6F48h  ff                   FEF4h:0008h    P ? DB FF
6F49h  ff                   FEF4h:0009h    P ? DB FF
6F4Ah  ff                   FEF4h:000Ah    P ? DB FF
6F4Bh  ff                   FEF4h:000Bh    P ? DB FF
6F4Ch  ff                   FEF4h:000Ch    P ? DB FF
6F4Dh  ff                   FEF4h:000Dh    P ? DB FF
6F4Eh  ff                   FEF4h:000Eh    P ? DB FF
6F4Fh  ff                   FEF4h:000Fh    P ? DB FF
6F50h  ff                   FEF5h:0000h    P ? DB FF
6F51h  ff                   FEF5h:0001h    P ? DB FF
6F52h  ff                   FEF5h:0002h    P ? DB FF
6F53h  ff                   FEF5h:0003h    P ? DB FF
6F54h  ff                   FEF5h:0004h    P ? DB FF
6F55h  ff                   FEF5h:0005h    P ? DB FF
6F56h  ff                   FEF5h:0006h    P ? DB FF
6F57h  ff                   FEF5h:0007h    P ? DB FF
6F58h  ff                   FEF5h:0008h    P ? DB FF
6F59h  ff                   FEF5h:0009h    P ? DB FF
6F5Ah  ff                   FEF5h:000Ah    P ? DB FF
6F5Bh  ff                   FEF5h:000Bh    P ? DB FF
6F5Ch  ff                   FEF5h:000Ch    P ? DB FF
6F5Dh  ff                   FEF5h:000Dh    P ? DB FF
6F5Eh  ff                   FEF5h:000Eh    P ? DB FF
6F5Fh  ff                   FEF5h:000Fh    P ? DB FF
6F60h  ff                   FEF6h:0000h    P ? DB FF
6F61h  ff                   FEF6h:0001h    P ? DB FF
6F62h  ff                   FEF6h:0002h    P ? DB FF
6F63h  ff                   FEF6h:0003h    P ? DB FF
6F64h  ff                   FEF6h:0004h    P ? DB FF
6F65h  ff                   FEF6h:0005h    P ? DB FF
6F66h  ff                   FEF6h:0006h    P ? DB FF
6F67h  ff                   FEF6h:0007h    P ? DB FF
6F68h  ff                   FEF6h:0008h    P ? DB FF
6F69h  ff                   FEF6h:0009h    P ? DB FF
6F6Ah  ff                   FEF6h:000Ah    P ? DB FF
6F6Bh  ff                   FEF6h:000Bh    P ? DB FF
6F6Ch  ff                   FEF6h:000Ch    P ? DB FF
6F6Dh  ff                   FEF6h:000Dh    P ? DB FF
6F6Eh  ff                   FEF6h:000Eh    P ? DB FF
6F6Fh  ff                   FEF6h:000Fh    P ? DB FF
6F70h  ff                   FEF7h:0000h    P ? DB FF
6F71h  ff                   FEF7h:0001h    P ? DB FF
6F72h  ff                   FEF7h:0002h    P ? DB FF
6F73h  ff                   FEF7h:0003h    P ? DB FF
6F74h  ff                   FEF7h:0004h    P ? DB FF
6F75h  ff                   FEF7h:0005h    P ? DB FF
6F76h  ff                   FEF7h:0006h    P ? DB FF
6F77h  ff                   FEF7h:0007h    P ? DB FF
6F78h  ff                   FEF7h:0008h    P ? DB FF
6F79h  ff                   FEF7h:0009h    P ? DB FF
6F7Ah  ff                   FEF7h:000Ah    P ? DB FF
6F7Bh  ff                   FEF7h:000Bh    P ? DB FF
6F7Ch  ff                   FEF7h:000Ch    P ? DB FF
6F7Dh  ff                   FEF7h:000Dh    P ? DB FF
6F7Eh  ff                   FEF7h:000Eh    P ? DB FF
6F7Fh  ff                   FEF7h:000Fh    P ? DB FF
6F80h  ff                   FEF8h:0000h    P ? DB FF
6F81h  ff                   FEF8h:0001h    P ? DB FF
6F82h  ff                   FEF8h:0002h    P ? DB FF
6F83h  ff                   FEF8h:0003h    P ? DB FF
6F84h  ff                   FEF8h:0004h    P ? DB FF
6F85h  ff                   FEF8h:0005h    P ? DB FF
6F86h  ff                   FEF8h:0006h    P ? DB FF
6F87h  ff                   FEF8h:0007h    P ? DB FF
6F88h  ff                   FEF8h:0008h    P ? DB FF
6F89h  ff                   FEF8h:0009h    P ? DB FF
6F8Ah  ff                   FEF8h:000Ah    P ? DB FF
6F8Bh  ff                   FEF8h:000Bh    P ? DB FF
6F8Ch  ff                   FEF8h:000Ch    P ? DB FF
6F8Dh  ff                   FEF8h:000Dh    P ? DB FF
6F8Eh  ff                   FEF8h:000Eh    P ? DB FF
6F8Fh  ff                   FEF8h:000Fh    P ? DB FF
6F90h  ff                   FEF9h:0000h    P ? DB FF
6F91h  ff                   FEF9h:0001h    P ? DB FF
6F92h  ff                   FEF9h:0002h    P ? DB FF
6F93h  ff                   FEF9h:0003h    P ? DB FF
6F94h  ff                   FEF9h:0004h    P ? DB FF
6F95h  ff                   FEF9h:0005h    P ? DB FF
6F96h  ff                   FEF9h:0006h    P ? DB FF
6F97h  ff                   FEF9h:0007h    P ? DB FF
6F98h  ff                   FEF9h:0008h    P ? DB FF
6F99h  ff                   FEF9h:0009h    P ? DB FF
6F9Ah  ff                   FEF9h:000Ah    P ? DB FF
6F9Bh  ff                   FEF9h:000Bh    P ? DB FF
6F9Ch  ff                   FEF9h:000Ch    P ? DB FF
6F9Dh  ff                   FEF9h:000Dh    P ? DB FF
6F9Eh  ff                   FEF9h:000Eh    P ? DB FF
6F9Fh  ff                   FEF9h:000Fh    P ? DB FF
6FA0h  ff                   FEFAh:0000h    P ? DB FF
6FA1h  ff                   FEFAh:0001h    P ? DB FF
6FA2h  ff                   FEFAh:0002h    P ? DB FF
6FA3h  ff                   FEFAh:0003h    P ? DB FF
6FA4h  ff                   FEFAh:0004h    P ? DB FF
6FA5h  ff                   FEFAh:0005h    P ? DB FF
6FA6h  ff                   FEFAh:0006h    P ? DB FF
6FA7h  ff                   FEFAh:0007h    P ? DB FF
6FA8h  ff                   FEFAh:0008h    P ? DB FF
6FA9h  ff                   FEFAh:0009h    P ? DB FF
6FAAh  ff                   FEFAh:000Ah    P ? DB FF
6FABh  ff                   FEFAh:000Bh    P ? DB FF
6FACh  ff                   FEFAh:000Ch    P ? DB FF
6FADh  ff                   FEFAh:000Dh    P ? DB FF
6FAEh  ff                   FEFAh:000Eh    P ? DB FF
6FAFh  ff                   FEFAh:000Fh    P ? DB FF
6FB0h  ff                   FEFBh:0000h    P ? DB FF
6FB1h  ff                   FEFBh:0001h    P ? DB FF
6FB2h  ff                   FEFBh:0002h    P ? DB FF
6FB3h  ff                   FEFBh:0003h    P ? DB FF
6FB4h  ff                   FEFBh:0004h    P ? DB FF
6FB5h  ff                   FEFBh:0005h    P ? DB FF
6FB6h  ff                   FEFBh:0006h    P ? DB FF
6FB7h  ff                   FEFBh:0007h    P ? DB FF
6FB8h  ff                   FEFBh:0008h    P ? DB FF
6FB9h  ff                   FEFBh:0009h    P ? DB FF
6FBAh  ff                   FEFBh:000Ah    P ? DB FF
6FBBh  ff                   FEFBh:000Bh    P ? DB FF
6FBCh  ff                   FEFBh:000Ch    P ? DB FF
6FBDh  ff                   FEFBh:000Dh    P ? DB FF
6FBEh  ff                   FEFBh:000Eh    P ? DB FF
6FBFh  ff                   FEFBh:000Fh    P ? DB FF
6FC0h  ff                   FEFCh:0000h    P ? DB FF
6FC1h  ff                   FEFCh:0001h    P ? DB FF
6FC2h  ff                   FEFCh:0002h    P ? DB FF
6FC3h  ff                   FEFCh:0003h    P ? DB FF
6FC4h  ff                   FEFCh:0004h    P ? DB FF
6FC5h  ff                   FEFCh:0005h    P ? DB FF
6FC6h  ff                   FEFCh:0006h    P ? DB FF
6FC7h  ff                   FEFCh:0007h    P ? DB FF
6FC8h  ff                   FEFCh:0008h    P ? DB FF
6FC9h  ff                   FEFCh:0009h    P ? DB FF
6FCAh  ff                   FEFCh:000Ah    P ? DB FF
6FCBh  ff                   FEFCh:000Bh    P ? DB FF
6FCCh  ff                   FEFCh:000Ch    P ? DB FF
6FCDh  ff                   FEFCh:000Dh    P ? DB FF
6FCEh  ff                   FEFCh:000Eh    P ? DB FF
6FCFh  ff                   FEFCh:000Fh    P ? DB FF
6FD0h  ff                   FEFDh:0000h    P ? DB FF
6FD1h  ff                   FEFDh:0001h    P ? DB FF
6FD2h  ff                   FEFDh:0002h    P ? DB FF
6FD3h  ff                   FEFDh:0003h    P ? DB FF
6FD4h  ff                   FEFDh:0004h    P ? DB FF
6FD5h  ff                   FEFDh:0005h    P ? DB FF
6FD6h  ff                   FEFDh:0006h    P ? DB FF
6FD7h  ff                   FEFDh:0007h    P ? DB FF
6FD8h  ff                   FEFDh:0008h    P ? DB FF
6FD9h  ff                   FEFDh:0009h    P ? DB FF
6FDAh  ff                   FEFDh:000Ah    P ? DB FF
6FDBh  ff                   FEFDh:000Bh    P ? DB FF
6FDCh  ff                   FEFDh:000Ch    P ? DB FF
6FDDh  ff                   FEFDh:000Dh    P ? DB FF
6FDEh  ff                   FEFDh:000Eh    P ? DB FF
6FDFh  ff                   FEFDh:000Fh    P ? DB FF
6FE0h  ff                   FEFEh:0000h    P ? DB FF
6FE1h  ff                   FEFEh:0001h    P ? DB FF
6FE2h  ff                   FEFEh:0002h    P ? DB FF
6FE3h  ff                   FEFEh:0003h    P ? DB FF
6FE4h  ff                   FEFEh:0004h    P ? DB FF
6FE5h  ff                   FEFEh:0005h    P ? DB FF
6FE6h  ff                   FEFEh:0006h    P ? DB FF
6FE7h  ff                   FEFEh:0007h    P ? DB FF
6FE8h  ff                   FEFEh:0008h    P ? DB FF
6FE9h  ff                   FEFEh:0009h    P ? DB FF
6FEAh  ff                   FEFEh:000Ah    P ? DB FF
6FEBh  ff                   FEFEh:000Bh    P ? DB FF
6FECh  ff                   FEFEh:000Ch    P ? DB FF
6FEDh  ff                   FEFEh:000Dh    P ? DB FF
6FEEh  ff                   FEFEh:000Eh    P ? DB FF
6FEFh  ff                   FEFEh:000Fh    P ? DB FF
6FF0h  ff                   FEFFh:0000h    P ? DB FF
6FF1h  ff                   FEFFh:0001h    P ? DB FF
6FF2h  ff                   FEFFh:0002h    P ? DB FF
6FF3h  ff                   FEFFh:0003h    P ? DB FF
6FF4h  ff                   FEFFh:0004h    P ? DB FF
6FF5h  ff                   FEFFh:0005h    P ? DB FF
6FF6h  ff                   FEFFh:0006h    P ? DB FF
6FF7h  ff                   FEFFh:0007h    P ? DB FF
6FF8h  ff                   FEFFh:0008h    P ? DB FF
6FF9h  ff                   FEFFh:0009h    P ? DB FF
6FFAh  ff                   FEFFh:000Ah    P ? DB FF
6FFBh  ff                   FEFFh:000Bh    P ? DB FF
6FFCh  ff                   FEFFh:000Ch    P ? DB FF
6FFDh  ff                   FEFFh:000Dh    P ? DB FF
6FFEh  ff                   FEFFh:000Eh    P ? DB FF
6FFFh  ff                   FEFFh:000Fh    P ? DB FF
7000h  ff                   FF00h:0000h    P ? DB FF
7001h  ff                   FF00h:0001h    P ? DB FF
7002h  ff                   FF00h:0002h    P ? DB FF
7003h  ff                   FF00h:0003h    P ? DB FF
7004h  ff                   FF00h:0004h    P ? DB FF
7005h  ff                   FF00h:0005h    P ? DB FF
7006h  ff                   FF00h:0006h    P ? DB FF
7007h  ff                   FF00h:0007h    P ? DB FF
7008h  ff                   FF00h:0008h    P ? DB FF
7009h  ff                   FF00h:0009h    P ? DB FF
700Ah  ff                   FF00h:000Ah    P ? DB FF
700Bh  ff                   FF00h:000Bh    P ? DB FF
700Ch  ff                   FF00h:000Ch    P ? DB FF
700Dh  ff                   FF00h:000Dh    P ? DB FF
700Eh  ff                   FF00h:000Eh    P ? DB FF
700Fh  ff                   FF00h:000Fh    P ? DB FF
7010h  ff                   FF01h:0000h    P ? DB FF
7011h  ff                   FF01h:0001h    P ? DB FF
7012h  ff                   FF01h:0002h    P ? DB FF
7013h  ff                   FF01h:0003h    P ? DB FF
7014h  ff                   FF01h:0004h    P ? DB FF
7015h  ff                   FF01h:0005h    P ? DB FF
7016h  ff                   FF01h:0006h    P ? DB FF
7017h  ff                   FF01h:0007h    P ? DB FF
7018h  ff                   FF01h:0008h    P ? DB FF
7019h  ff                   FF01h:0009h    P ? DB FF
701Ah  ff                   FF01h:000Ah    P ? DB FF
701Bh  ff                   FF01h:000Bh    P ? DB FF
701Ch  ff                   FF01h:000Ch    P ? DB FF
701Dh  ff                   FF01h:000Dh    P ? DB FF
701Eh  ff                   FF01h:000Eh    P ? DB FF
701Fh  ff                   FF01h:000Fh    P ? DB FF
7020h  ff                   FF02h:0000h    P ? DB FF
7021h  ff                   FF02h:0001h    P ? DB FF
7022h  ff                   FF02h:0002h    P ? DB FF
7023h  ff                   FF02h:0003h    P ? DB FF
7024h  ff                   FF02h:0004h    P ? DB FF
7025h  ff                   FF02h:0005h    P ? DB FF
7026h  ff                   FF02h:0006h    P ? DB FF
7027h  ff                   FF02h:0007h    P ? DB FF
7028h  ff                   FF02h:0008h    P ? DB FF
7029h  ff                   FF02h:0009h    P ? DB FF
702Ah  ff                   FF02h:000Ah    P ? DB FF
702Bh  ff                   FF02h:000Bh    P ? DB FF
702Ch  ff                   FF02h:000Ch    P ? DB FF
702Dh  ff                   FF02h:000Dh    P ? DB FF
702Eh  ff                   FF02h:000Eh    P ? DB FF
702Fh  ff                   FF02h:000Fh    P ? DB FF
7030h  ff                   FF03h:0000h    P ? DB FF
7031h  ff                   FF03h:0001h    P ? DB FF
7032h  ff                   FF03h:0002h    P ? DB FF
7033h  ff                   FF03h:0003h    P ? DB FF
7034h  ff                   FF03h:0004h    P ? DB FF
7035h  ff                   FF03h:0005h    P ? DB FF
7036h  ff                   FF03h:0006h    P ? DB FF
7037h  ff                   FF03h:0007h    P ? DB FF
7038h  ff                   FF03h:0008h    P ? DB FF
7039h  ff                   FF03h:0009h    P ? DB FF
703Ah  ff                   FF03h:000Ah    P ? DB FF
703Bh  ff                   FF03h:000Bh    P ? DB FF
703Ch  ff                   FF03h:000Ch    P ? DB FF
703Dh  ff                   FF03h:000Dh    P ? DB FF
703Eh  ff                   FF03h:000Eh    P ? DB FF
703Fh  ff                   FF03h:000Fh    P ? DB FF
7040h  ff                   FF04h:0000h    P ? DB FF
7041h  ff                   FF04h:0001h    P ? DB FF
7042h  ff                   FF04h:0002h    P ? DB FF
7043h  ff                   FF04h:0003h    P ? DB FF
7044h  ff                   FF04h:0004h    P ? DB FF
7045h  ff                   FF04h:0005h    P ? DB FF
7046h  ff                   FF04h:0006h    P ? DB FF
7047h  ff                   FF04h:0007h    P ? DB FF
7048h  ff                   FF04h:0008h    P ? DB FF
7049h  ff                   FF04h:0009h    P ? DB FF
704Ah  ff                   FF04h:000Ah    P ? DB FF
704Bh  ff                   FF04h:000Bh    P ? DB FF
704Ch  ff                   FF04h:000Ch    P ? DB FF
704Dh  ff                   FF04h:000Dh    P ? DB FF
704Eh  ff                   FF04h:000Eh    P ? DB FF
704Fh  ff                   FF04h:000Fh    P ? DB FF
7050h  ff                   FF05h:0000h    P ? DB FF
7051h  ff                   FF05h:0001h    P ? DB FF
7052h  ff                   FF05h:0002h    P ? DB FF
7053h  ff                   FF05h:0003h    P ? DB FF
7054h  ff                   FF05h:0004h    P ? DB FF
7055h  ff                   FF05h:0005h    P ? DB FF
7056h  ff                   FF05h:0006h    P ? DB FF
7057h  ff                   FF05h:0007h    P ? DB FF
7058h  ff                   FF05h:0008h    P ? DB FF
7059h  ff                   FF05h:0009h    P ? DB FF
705Ah  ff                   FF05h:000Ah    P ? DB FF
705Bh  ff                   FF05h:000Bh    P ? DB FF
705Ch  ff                   FF05h:000Ch    P ? DB FF
705Dh  ff                   FF05h:000Dh    P ? DB FF
705Eh  ff                   FF05h:000Eh    P ? DB FF
705Fh  ff                   FF05h:000Fh    P ? DB FF
7060h  ff                   FF06h:0000h    P ? DB FF
7061h  ff                   FF06h:0001h    P ? DB FF
7062h  ff                   FF06h:0002h    P ? DB FF
7063h  ff                   FF06h:0003h    P ? DB FF
7064h  ff                   FF06h:0004h    P ? DB FF
7065h  ff                   FF06h:0005h    P ? DB FF
7066h  ff                   FF06h:0006h    P ? DB FF
7067h  ff                   FF06h:0007h    P ? DB FF
7068h  ff                   FF06h:0008h    P ? DB FF
7069h  ff                   FF06h:0009h    P ? DB FF
706Ah  ff                   FF06h:000Ah    P ? DB FF
706Bh  ff                   FF06h:000Bh    P ? DB FF
706Ch  ff                   FF06h:000Ch    P ? DB FF
706Dh  ff                   FF06h:000Dh    P ? DB FF
706Eh  ff                   FF06h:000Eh    P ? DB FF
706Fh  ff                   FF06h:000Fh    P ? DB FF
7070h  ff                   FF07h:0000h    P ? DB FF
7071h  ff                   FF07h:0001h    P ? DB FF
7072h  ff                   FF07h:0002h    P ? DB FF
7073h  ff                   FF07h:0003h    P ? DB FF
7074h  ff                   FF07h:0004h    P ? DB FF
7075h  ff                   FF07h:0005h    P ? DB FF
7076h  ff                   FF07h:0006h    P ? DB FF
7077h  ff                   FF07h:0007h    P ? DB FF
7078h  ff                   FF07h:0008h    P ? DB FF
7079h  ff                   FF07h:0009h    P ? DB FF
707Ah  ff                   FF07h:000Ah    P ? DB FF
707Bh  ff                   FF07h:000Bh    P ? DB FF
707Ch  ff                   FF07h:000Ch    P ? DB FF
707Dh  ff                   FF07h:000Dh    P ? DB FF
707Eh  ff                   FF07h:000Eh    P ? DB FF
707Fh  ff                   FF07h:000Fh    P ? DB FF
7080h  ff                   FF08h:0000h    P ? DB FF
7081h  ff                   FF08h:0001h    P ? DB FF
7082h  ff                   FF08h:0002h    P ? DB FF
7083h  ff                   FF08h:0003h    P ? DB FF
7084h  ff                   FF08h:0004h    P ? DB FF
7085h  ff                   FF08h:0005h    P ? DB FF
7086h  ff                   FF08h:0006h    P ? DB FF
7087h  ff                   FF08h:0007h    P ? DB FF
7088h  ff                   FF08h:0008h    P ? DB FF
7089h  ff                   FF08h:0009h    P ? DB FF
708Ah  ff                   FF08h:000Ah    P ? DB FF
708Bh  ff                   FF08h:000Bh    P ? DB FF
708Ch  ff                   FF08h:000Ch    P ? DB FF
708Dh  ff                   FF08h:000Dh    P ? DB FF
708Eh  ff                   FF08h:000Eh    P ? DB FF
708Fh  ff                   FF08h:000Fh    P ? DB FF
7090h  ff                   FF09h:0000h    P ? DB FF
7091h  ff                   FF09h:0001h    P ? DB FF
7092h  ff                   FF09h:0002h    P ? DB FF
7093h  ff                   FF09h:0003h    P ? DB FF
7094h  ff                   FF09h:0004h    P ? DB FF
7095h  ff                   FF09h:0005h    P ? DB FF
7096h  ff                   FF09h:0006h    P ? DB FF
7097h  ff                   FF09h:0007h    P ? DB FF
7098h  ff                   FF09h:0008h    P ? DB FF
7099h  ff                   FF09h:0009h    P ? DB FF
709Ah  ff                   FF09h:000Ah    P ? DB FF
709Bh  ff                   FF09h:000Bh    P ? DB FF
709Ch  ff                   FF09h:000Ch    P ? DB FF
709Dh  ff                   FF09h:000Dh    P ? DB FF
709Eh  ff                   FF09h:000Eh    P ? DB FF
709Fh  ff                   FF09h:000Fh    P ? DB FF
70A0h  ff                   FF0Ah:0000h    P ? DB FF
70A1h  ff                   FF0Ah:0001h    P ? DB FF
70A2h  ff                   FF0Ah:0002h    P ? DB FF
70A3h  ff                   FF0Ah:0003h    P ? DB FF
70A4h  ff                   FF0Ah:0004h    P ? DB FF
70A5h  ff                   FF0Ah:0005h    P ? DB FF
70A6h  ff                   FF0Ah:0006h    P ? DB FF
70A7h  ff                   FF0Ah:0007h    P ? DB FF
70A8h  ff                   FF0Ah:0008h    P ? DB FF
70A9h  ff                   FF0Ah:0009h    P ? DB FF
70AAh  ff                   FF0Ah:000Ah    P ? DB FF
70ABh  ff                   FF0Ah:000Bh    P ? DB FF
70ACh  ff                   FF0Ah:000Ch    P ? DB FF
70ADh  ff                   FF0Ah:000Dh    P ? DB FF
70AEh  ff                   FF0Ah:000Eh    P ? DB FF
70AFh  ff                   FF0Ah:000Fh    P ? DB FF
70B0h  ff                   FF0Bh:0000h    P ? DB FF
70B1h  ff                   FF0Bh:0001h    P ? DB FF
70B2h  ff                   FF0Bh:0002h    P ? DB FF
70B3h  ff                   FF0Bh:0003h    P ? DB FF
70B4h  ff                   FF0Bh:0004h    P ? DB FF
70B5h  ff                   FF0Bh:0005h    P ? DB FF
70B6h  ff                   FF0Bh:0006h    P ? DB FF
70B7h  ff                   FF0Bh:0007h    P ? DB FF
70B8h  ff                   FF0Bh:0008h    P ? DB FF
70B9h  ff                   FF0Bh:0009h    P ? DB FF
70BAh  ff                   FF0Bh:000Ah    P ? DB FF
70BBh  ff                   FF0Bh:000Bh    P ? DB FF
70BCh  ff                   FF0Bh:000Ch    P ? DB FF
70BDh  ff                   FF0Bh:000Dh    P ? DB FF
70BEh  ff                   FF0Bh:000Eh    P ? DB FF
70BFh  ff                   FF0Bh:000Fh    P ? DB FF
70C0h  ff                   FF0Ch:0000h    P ? DB FF
70C1h  ff                   FF0Ch:0001h    P ? DB FF
70C2h  ff                   FF0Ch:0002h    P ? DB FF
70C3h  ff                   FF0Ch:0003h    P ? DB FF
70C4h  ff                   FF0Ch:0004h    P ? DB FF
70C5h  ff                   FF0Ch:0005h    P ? DB FF
70C6h  ff                   FF0Ch:0006h    P ? DB FF
70C7h  ff                   FF0Ch:0007h    P ? DB FF
70C8h  ff                   FF0Ch:0008h    P ? DB FF
70C9h  ff                   FF0Ch:0009h    P ? DB FF
70CAh  ff                   FF0Ch:000Ah    P ? DB FF
70CBh  ff                   FF0Ch:000Bh    P ? DB FF
70CCh  ff                   FF0Ch:000Ch    P ? DB FF
70CDh  ff                   FF0Ch:000Dh    P ? DB FF
70CEh  ff                   FF0Ch:000Eh    P ? DB FF
70CFh  ff                   FF0Ch:000Fh    P ? DB FF
70D0h  ff                   FF0Dh:0000h    P ? DB FF
70D1h  ff                   FF0Dh:0001h    P ? DB FF
70D2h  ff                   FF0Dh:0002h    P ? DB FF
70D3h  ff                   FF0Dh:0003h    P ? DB FF
70D4h  ff                   FF0Dh:0004h    P ? DB FF
70D5h  ff                   FF0Dh:0005h    P ? DB FF
70D6h  ff                   FF0Dh:0006h    P ? DB FF
70D7h  ff                   FF0Dh:0007h    P ? DB FF
70D8h  ff                   FF0Dh:0008h    P ? DB FF
70D9h  ff                   FF0Dh:0009h    P ? DB FF
70DAh  ff                   FF0Dh:000Ah    P ? DB FF
70DBh  ff                   FF0Dh:000Bh    P ? DB FF
70DCh  ff                   FF0Dh:000Ch    P ? DB FF
70DDh  ff                   FF0Dh:000Dh    P ? DB FF
70DEh  ff                   FF0Dh:000Eh    P ? DB FF
70DFh  ff                   FF0Dh:000Fh    P ? DB FF
70E0h  ff                   FF0Eh:0000h    P ? DB FF
70E1h  ff                   FF0Eh:0001h    P ? DB FF
70E2h  ff                   FF0Eh:0002h    P ? DB FF
70E3h  ff                   FF0Eh:0003h    P ? DB FF
70E4h  ff                   FF0Eh:0004h    P ? DB FF
70E5h  ff                   FF0Eh:0005h    P ? DB FF
70E6h  ff                   FF0Eh:0006h    P ? DB FF
70E7h  ff                   FF0Eh:0007h    P ? DB FF
70E8h  ff                   FF0Eh:0008h    P ? DB FF
70E9h  ff                   FF0Eh:0009h    P ? DB FF
70EAh  ff                   FF0Eh:000Ah    P ? DB FF
70EBh  ff                   FF0Eh:000Bh    P ? DB FF
70ECh  ff                   FF0Eh:000Ch    P ? DB FF
70EDh  ff                   FF0Eh:000Dh    P ? DB FF
70EEh  ff                   FF0Eh:000Eh    P ? DB FF
70EFh  ff                   FF0Eh:000Fh    P ? DB FF
70F0h  ff                   FF0Fh:0000h    P ? DB FF
70F1h  ff                   FF0Fh:0001h    P ? DB FF
70F2h  ff                   FF0Fh:0002h    P ? DB FF
70F3h  ff                   FF0Fh:0003h    P ? DB FF
70F4h  ff                   FF0Fh:0004h    P ? DB FF
70F5h  ff                   FF0Fh:0005h    P ? DB FF
70F6h  ff                   FF0Fh:0006h    P ? DB FF
70F7h  ff                   FF0Fh:0007h    P ? DB FF
70F8h  ff                   FF0Fh:0008h    P ? DB FF
70F9h  ff                   FF0Fh:0009h    P ? DB FF
70FAh  ff                   FF0Fh:000Ah    P ? DB FF
70FBh  ff                   FF0Fh:000Bh    P ? DB FF
70FCh  ff                   FF0Fh:000Ch    P ? DB FF
70FDh  ff                   FF0Fh:000Dh    P ? DB FF
70FEh  ff                   FF0Fh:000Eh    P ? DB FF
70FFh  ff                   FF0Fh:000Fh    P ? DB FF
7100h  ff                   FF10h:0000h    P ? DB FF
7101h  ff                   FF10h:0001h    P ? DB FF
7102h  ff                   FF10h:0002h    P ? DB FF
7103h  ff                   FF10h:0003h    P ? DB FF
7104h  ff                   FF10h:0004h    P ? DB FF
7105h  ff                   FF10h:0005h    P ? DB FF
7106h  ff                   FF10h:0006h    P ? DB FF
7107h  ff                   FF10h:0007h    P ? DB FF
7108h  ff                   FF10h:0008h    P ? DB FF
7109h  ff                   FF10h:0009h    P ? DB FF
710Ah  ff                   FF10h:000Ah    P ? DB FF
710Bh  ff                   FF10h:000Bh    P ? DB FF
710Ch  ff                   FF10h:000Ch    P ? DB FF
710Dh  ff                   FF10h:000Dh    P ? DB FF
710Eh  ff                   FF10h:000Eh    P ? DB FF
710Fh  ff                   FF10h:000Fh    P ? DB FF
7110h  ff                   FF11h:0000h    P ? DB FF
7111h  ff                   FF11h:0001h    P ? DB FF
7112h  ff                   FF11h:0002h    P ? DB FF
7113h  ff                   FF11h:0003h    P ? DB FF
7114h  ff                   FF11h:0004h    P ? DB FF
7115h  ff                   FF11h:0005h    P ? DB FF
7116h  ff                   FF11h:0006h    P ? DB FF
7117h  ff                   FF11h:0007h    P ? DB FF
7118h  ff                   FF11h:0008h    P ? DB FF
7119h  ff                   FF11h:0009h    P ? DB FF
711Ah  ff                   FF11h:000Ah    P ? DB FF
711Bh  ff                   FF11h:000Bh    P ? DB FF
711Ch  ff                   FF11h:000Ch    P ? DB FF
711Dh  ff                   FF11h:000Dh    P ? DB FF
711Eh  ff                   FF11h:000Eh    P ? DB FF
711Fh  ff                   FF11h:000Fh    P ? DB FF
7120h  ff                   FF12h:0000h    P ? DB FF
7121h  ff                   FF12h:0001h    P ? DB FF
7122h  ff                   FF12h:0002h    P ? DB FF
7123h  ff                   FF12h:0003h    P ? DB FF
7124h  ff                   FF12h:0004h    P ? DB FF
7125h  ff                   FF12h:0005h    P ? DB FF
7126h  ff                   FF12h:0006h    P ? DB FF
7127h  ff                   FF12h:0007h    P ? DB FF
7128h  ff                   FF12h:0008h    P ? DB FF
7129h  ff                   FF12h:0009h    P ? DB FF
712Ah  ff                   FF12h:000Ah    P ? DB FF
712Bh  ff                   FF12h:000Bh    P ? DB FF
712Ch  ff                   FF12h:000Ch    P ? DB FF
712Dh  ff                   FF12h:000Dh    P ? DB FF
712Eh  ff                   FF12h:000Eh    P ? DB FF
712Fh  ff                   FF12h:000Fh    P ? DB FF
7130h  ff                   FF13h:0000h    P ? DB FF
7131h  ff                   FF13h:0001h    P ? DB FF
7132h  ff                   FF13h:0002h    P ? DB FF
7133h  ff                   FF13h:0003h    P ? DB FF
7134h  ff                   FF13h:0004h    P ? DB FF
7135h  ff                   FF13h:0005h    P ? DB FF
7136h  ff                   FF13h:0006h    P ? DB FF
7137h  ff                   FF13h:0007h    P ? DB FF
7138h  ff                   FF13h:0008h    P ? DB FF
7139h  ff                   FF13h:0009h    P ? DB FF
713Ah  ff                   FF13h:000Ah    P ? DB FF
713Bh  ff                   FF13h:000Bh    P ? DB FF
713Ch  ff                   FF13h:000Ch    P ? DB FF
713Dh  ff                   FF13h:000Dh    P ? DB FF
713Eh  ff                   FF13h:000Eh    P ? DB FF
713Fh  ff                   FF13h:000Fh    P ? DB FF
7140h  ff                   FF14h:0000h    P ? DB FF
7141h  ff                   FF14h:0001h    P ? DB FF
7142h  ff                   FF14h:0002h    P ? DB FF
7143h  ff                   FF14h:0003h    P ? DB FF
7144h  ff                   FF14h:0004h    P ? DB FF
7145h  ff                   FF14h:0005h    P ? DB FF
7146h  ff                   FF14h:0006h    P ? DB FF
7147h  ff                   FF14h:0007h    P ? DB FF
7148h  ff                   FF14h:0008h    P ? DB FF
7149h  ff                   FF14h:0009h    P ? DB FF
714Ah  ff                   FF14h:000Ah    P ? DB FF
714Bh  ff                   FF14h:000Bh    P ? DB FF
714Ch  ff                   FF14h:000Ch    P ? DB FF
714Dh  ff                   FF14h:000Dh    P ? DB FF
714Eh  ff                   FF14h:000Eh    P ? DB FF
714Fh  ff                   FF14h:000Fh    P ? DB FF
7150h  ff                   FF15h:0000h    P ? DB FF
7151h  ff                   FF15h:0001h    P ? DB FF
7152h  ff                   FF15h:0002h    P ? DB FF
7153h  ff                   FF15h:0003h    P ? DB FF
7154h  ff                   FF15h:0004h    P ? DB FF
7155h  ff                   FF15h:0005h    P ? DB FF
7156h  ff                   FF15h:0006h    P ? DB FF
7157h  ff                   FF15h:0007h    P ? DB FF
7158h  ff                   FF15h:0008h    P ? DB FF
7159h  ff                   FF15h:0009h    P ? DB FF
715Ah  ff                   FF15h:000Ah    P ? DB FF
715Bh  ff                   FF15h:000Bh    P ? DB FF
715Ch  ff                   FF15h:000Ch    P ? DB FF
715Dh  ff                   FF15h:000Dh    P ? DB FF
715Eh  ff                   FF15h:000Eh    P ? DB FF
715Fh  ff                   FF15h:000Fh    P ? DB FF
7160h  ff                   FF16h:0000h    P ? DB FF
7161h  ff                   FF16h:0001h    P ? DB FF
7162h  ff                   FF16h:0002h    P ? DB FF
7163h  ff                   FF16h:0003h    P ? DB FF
7164h  ff                   FF16h:0004h    P ? DB FF
7165h  ff                   FF16h:0005h    P ? DB FF
7166h  ff                   FF16h:0006h    P ? DB FF
7167h  ff                   FF16h:0007h    P ? DB FF
7168h  ff                   FF16h:0008h    P ? DB FF
7169h  ff                   FF16h:0009h    P ? DB FF
716Ah  ff                   FF16h:000Ah    P ? DB FF
716Bh  ff                   FF16h:000Bh    P ? DB FF
716Ch  ff                   FF16h:000Ch    P ? DB FF
716Dh  ff                   FF16h:000Dh    P ? DB FF
716Eh  ff                   FF16h:000Eh    P ? DB FF
716Fh  ff                   FF16h:000Fh    P ? DB FF
7170h  ff                   FF17h:0000h    P ? DB FF
7171h  ff                   FF17h:0001h    P ? DB FF
7172h  ff                   FF17h:0002h    P ? DB FF
7173h  ff                   FF17h:0003h    P ? DB FF
7174h  ff                   FF17h:0004h    P ? DB FF
7175h  ff                   FF17h:0005h    P ? DB FF
7176h  ff                   FF17h:0006h    P ? DB FF
7177h  ff                   FF17h:0007h    P ? DB FF
7178h  ff                   FF17h:0008h    P ? DB FF
7179h  ff                   FF17h:0009h    P ? DB FF
717Ah  ff                   FF17h:000Ah    P ? DB FF
717Bh  ff                   FF17h:000Bh    P ? DB FF
717Ch  ff                   FF17h:000Ch    P ? DB FF
717Dh  ff                   FF17h:000Dh    P ? DB FF
717Eh  ff                   FF17h:000Eh    P ? DB FF
717Fh  ff                   FF17h:000Fh    P ? DB FF
7180h  ff                   FF18h:0000h    P ? DB FF
7181h  ff                   FF18h:0001h    P ? DB FF
7182h  ff                   FF18h:0002h    P ? DB FF
7183h  ff                   FF18h:0003h    P ? DB FF
7184h  ff                   FF18h:0004h    P ? DB FF
7185h  ff                   FF18h:0005h    P ? DB FF
7186h  ff                   FF18h:0006h    P ? DB FF
7187h  ff                   FF18h:0007h    P ? DB FF
7188h  ff                   FF18h:0008h    P ? DB FF
7189h  ff                   FF18h:0009h    P ? DB FF
718Ah  ff                   FF18h:000Ah    P ? DB FF
718Bh  ff                   FF18h:000Bh    P ? DB FF
718Ch  ff                   FF18h:000Ch    P ? DB FF
718Dh  ff                   FF18h:000Dh    P ? DB FF
718Eh  ff                   FF18h:000Eh    P ? DB FF
718Fh  ff                   FF18h:000Fh    P ? DB FF
7190h  ff                   FF19h:0000h    P ? DB FF
7191h  ff                   FF19h:0001h    P ? DB FF
7192h  ff                   FF19h:0002h    P ? DB FF
7193h  ff                   FF19h:0003h    P ? DB FF
7194h  ff                   FF19h:0004h    P ? DB FF
7195h  ff                   FF19h:0005h    P ? DB FF
7196h  ff                   FF19h:0006h    P ? DB FF
7197h  ff                   FF19h:0007h    P ? DB FF
7198h  ff                   FF19h:0008h    P ? DB FF
7199h  ff                   FF19h:0009h    P ? DB FF
719Ah  ff                   FF19h:000Ah    P ? DB FF
719Bh  ff                   FF19h:000Bh    P ? DB FF
719Ch  ff                   FF19h:000Ch    P ? DB FF
719Dh  ff                   FF19h:000Dh    P ? DB FF
719Eh  ff                   FF19h:000Eh    P ? DB FF
719Fh  ff                   FF19h:000Fh    P ? DB FF
71A0h  ff                   FF1Ah:0000h    P ? DB FF
71A1h  ff                   FF1Ah:0001h    P ? DB FF
71A2h  ff                   FF1Ah:0002h    P ? DB FF
71A3h  ff                   FF1Ah:0003h    P ? DB FF
71A4h  ff                   FF1Ah:0004h    P ? DB FF
71A5h  ff                   FF1Ah:0005h    P ? DB FF
71A6h  ff                   FF1Ah:0006h    P ? DB FF
71A7h  ff                   FF1Ah:0007h    P ? DB FF
71A8h  ff                   FF1Ah:0008h    P ? DB FF
71A9h  ff                   FF1Ah:0009h    P ? DB FF
71AAh  ff                   FF1Ah:000Ah    P ? DB FF
71ABh  ff                   FF1Ah:000Bh    P ? DB FF
71ACh  ff                   FF1Ah:000Ch    P ? DB FF
71ADh  ff                   FF1Ah:000Dh    P ? DB FF
71AEh  ff                   FF1Ah:000Eh    P ? DB FF
71AFh  ff                   FF1Ah:000Fh    P ? DB FF
71B0h  ff                   FF1Bh:0000h    P ? DB FF
71B1h  ff                   FF1Bh:0001h    P ? DB FF
71B2h  ff                   FF1Bh:0002h    P ? DB FF
71B3h  ff                   FF1Bh:0003h    P ? DB FF
71B4h  ff                   FF1Bh:0004h    P ? DB FF
71B5h  ff                   FF1Bh:0005h    P ? DB FF
71B6h  ff                   FF1Bh:0006h    P ? DB FF
71B7h  ff                   FF1Bh:0007h    P ? DB FF
71B8h  ff                   FF1Bh:0008h    P ? DB FF
71B9h  ff                   FF1Bh:0009h    P ? DB FF
71BAh  ff                   FF1Bh:000Ah    P ? DB FF
71BBh  ff                   FF1Bh:000Bh    P ? DB FF
71BCh  ff                   FF1Bh:000Ch    P ? DB FF
71BDh  ff                   FF1Bh:000Dh    P ? DB FF
71BEh  ff                   FF1Bh:000Eh    P ? DB FF
71BFh  ff                   FF1Bh:000Fh    P ? DB FF
71C0h  ff                   FF1Ch:0000h    P ? DB FF
71C1h  ff                   FF1Ch:0001h    P ? DB FF
71C2h  ff                   FF1Ch:0002h    P ? DB FF
71C3h  ff                   FF1Ch:0003h    P ? DB FF
71C4h  ff                   FF1Ch:0004h    P ? DB FF
71C5h  ff                   FF1Ch:0005h    P ? DB FF
71C6h  ff                   FF1Ch:0006h    P ? DB FF
71C7h  ff                   FF1Ch:0007h    P ? DB FF
71C8h  ff                   FF1Ch:0008h    P ? DB FF
71C9h  ff                   FF1Ch:0009h    P ? DB FF
71CAh  ff                   FF1Ch:000Ah    P ? DB FF
71CBh  ff                   FF1Ch:000Bh    P ? DB FF
71CCh  ff                   FF1Ch:000Ch    P ? DB FF
71CDh  ff                   FF1Ch:000Dh    P ? DB FF
71CEh  ff                   FF1Ch:000Eh    P ? DB FF
71CFh  ff                   FF1Ch:000Fh    P ? DB FF
71D0h  ff                   FF1Dh:0000h    P ? DB FF
71D1h  ff                   FF1Dh:0001h    P ? DB FF
71D2h  ff                   FF1Dh:0002h    P ? DB FF
71D3h  ff                   FF1Dh:0003h    P ? DB FF
71D4h  ff                   FF1Dh:0004h    P ? DB FF
71D5h  ff                   FF1Dh:0005h    P ? DB FF
71D6h  ff                   FF1Dh:0006h    P ? DB FF
71D7h  ff                   FF1Dh:0007h    P ? DB FF
71D8h  ff                   FF1Dh:0008h    P ? DB FF
71D9h  ff                   FF1Dh:0009h    P ? DB FF
71DAh  ff                   FF1Dh:000Ah    P ? DB FF
71DBh  ff                   FF1Dh:000Bh    P ? DB FF
71DCh  ff                   FF1Dh:000Ch    P ? DB FF
71DDh  ff                   FF1Dh:000Dh    P ? DB FF
71DEh  ff                   FF1Dh:000Eh    P ? DB FF
71DFh  ff                   FF1Dh:000Fh    P ? DB FF
71E0h  ff                   FF1Eh:0000h    P ? DB FF
71E1h  ff                   FF1Eh:0001h    P ? DB FF
71E2h  ff                   FF1Eh:0002h    P ? DB FF
71E3h  ff                   FF1Eh:0003h    P ? DB FF
71E4h  ff                   FF1Eh:0004h    P ? DB FF
71E5h  ff                   FF1Eh:0005h    P ? DB FF
71E6h  ff                   FF1Eh:0006h    P ? DB FF
71E7h  ff                   FF1Eh:0007h    P ? DB FF
71E8h  ff                   FF1Eh:0008h    P ? DB FF
71E9h  ff                   FF1Eh:0009h    P ? DB FF
71EAh  ff                   FF1Eh:000Ah    P ? DB FF
71EBh  ff                   FF1Eh:000Bh    P ? DB FF
71ECh  ff                   FF1Eh:000Ch    P ? DB FF
71EDh  ff                   FF1Eh:000Dh    P ? DB FF
71EEh  ff                   FF1Eh:000Eh    P ? DB FF
71EFh  ff                   FF1Eh:000Fh    P ? DB FF
71F0h  ff                   FF1Fh:0000h    P ? DB FF
71F1h  ff                   FF1Fh:0001h    P ? DB FF
71F2h  ff                   FF1Fh:0002h    P ? DB FF
71F3h  ff                   FF1Fh:0003h    P ? DB FF
71F4h  ff                   FF1Fh:0004h    P ? DB FF
71F5h  ff                   FF1Fh:0005h    P ? DB FF
71F6h  ff                   FF1Fh:0006h    P ? DB FF
71F7h  ff                   FF1Fh:0007h    P ? DB FF
71F8h  ff                   FF1Fh:0008h    P ? DB FF
71F9h  ff                   FF1Fh:0009h    P ? DB FF
71FAh  ff                   FF1Fh:000Ah    P ? DB FF
71FBh  ff                   FF1Fh:000Bh    P ? DB FF
71FCh  ff                   FF1Fh:000Ch    P ? DB FF
71FDh  ff                   FF1Fh:000Dh    P ? DB FF
71FEh  ff                   FF1Fh:000Eh    P ? DB FF
71FFh  ff                   FF1Fh:000Fh    P ? DB FF
7200h  ff                   FF20h:0000h    P ? DB FF
7201h  ff                   FF20h:0001h    P ? DB FF
7202h  ff                   FF20h:0002h    P ? DB FF
7203h  ff                   FF20h:0003h    P ? DB FF
7204h  ff                   FF20h:0004h    P ? DB FF
7205h  ff                   FF20h:0005h    P ? DB FF
7206h  ff                   FF20h:0006h    P ? DB FF
7207h  ff                   FF20h:0007h    P ? DB FF
7208h  ff                   FF20h:0008h    P ? DB FF
7209h  ff                   FF20h:0009h    P ? DB FF
720Ah  ff                   FF20h:000Ah    P ? DB FF
720Bh  ff                   FF20h:000Bh    P ? DB FF
720Ch  ff                   FF20h:000Ch    P ? DB FF
720Dh  ff                   FF20h:000Dh    P ? DB FF
720Eh  ff                   FF20h:000Eh    P ? DB FF
720Fh  ff                   FF20h:000Fh    P ? DB FF
7210h  ff                   FF21h:0000h    P ? DB FF
7211h  ff                   FF21h:0001h    P ? DB FF
7212h  ff                   FF21h:0002h    P ? DB FF
7213h  ff                   FF21h:0003h    P ? DB FF
7214h  ff                   FF21h:0004h    P ? DB FF
7215h  ff                   FF21h:0005h    P ? DB FF
7216h  ff                   FF21h:0006h    P ? DB FF
7217h  ff                   FF21h:0007h    P ? DB FF
7218h  ff                   FF21h:0008h    P ? DB FF
7219h  ff                   FF21h:0009h    P ? DB FF
721Ah  ff                   FF21h:000Ah    P ? DB FF
721Bh  ff                   FF21h:000Bh    P ? DB FF
721Ch  ff                   FF21h:000Ch    P ? DB FF
721Dh  ff                   FF21h:000Dh    P ? DB FF
721Eh  ff                   FF21h:000Eh    P ? DB FF
721Fh  ff                   FF21h:000Fh    P ? DB FF
7220h  ff                   FF22h:0000h    P ? DB FF
7221h  ff                   FF22h:0001h    P ? DB FF
7222h  ff                   FF22h:0002h    P ? DB FF
7223h  ff                   FF22h:0003h    P ? DB FF
7224h  ff                   FF22h:0004h    P ? DB FF
7225h  ff                   FF22h:0005h    P ? DB FF
7226h  ff                   FF22h:0006h    P ? DB FF
7227h  ff                   FF22h:0007h    P ? DB FF
7228h  ff                   FF22h:0008h    P ? DB FF
7229h  ff                   FF22h:0009h    P ? DB FF
722Ah  ff                   FF22h:000Ah    P ? DB FF
722Bh  ff                   FF22h:000Bh    P ? DB FF
722Ch  ff                   FF22h:000Ch    P ? DB FF
722Dh  ff                   FF22h:000Dh    P ? DB FF
722Eh  ff                   FF22h:000Eh    P ? DB FF
722Fh  ff                   FF22h:000Fh    P ? DB FF
7230h  ff                   FF23h:0000h    P ? DB FF
7231h  ff                   FF23h:0001h    P ? DB FF
7232h  ff                   FF23h:0002h    P ? DB FF
7233h  ff                   FF23h:0003h    P ? DB FF
7234h  ff                   FF23h:0004h    P ? DB FF
7235h  ff                   FF23h:0005h    P ? DB FF
7236h  ff                   FF23h:0006h    P ? DB FF
7237h  ff                   FF23h:0007h    P ? DB FF
7238h  ff                   FF23h:0008h    P ? DB FF
7239h  ff                   FF23h:0009h    P ? DB FF
723Ah  ff                   FF23h:000Ah    P ? DB FF
723Bh  ff                   FF23h:000Bh    P ? DB FF
723Ch  ff                   FF23h:000Ch    P ? DB FF
723Dh  ff                   FF23h:000Dh    P ? DB FF
723Eh  ff                   FF23h:000Eh    P ? DB FF
723Fh  ff                   FF23h:000Fh    P ? DB FF
7240h  ff                   FF24h:0000h    P ? DB FF
7241h  ff                   FF24h:0001h    P ? DB FF
7242h  ff                   FF24h:0002h    P ? DB FF
7243h  ff                   FF24h:0003h    P ? DB FF
7244h  ff                   FF24h:0004h    P ? DB FF
7245h  ff                   FF24h:0005h    P ? DB FF
7246h  ff                   FF24h:0006h    P ? DB FF
7247h  ff                   FF24h:0007h    P ? DB FF
7248h  ff                   FF24h:0008h    P ? DB FF
7249h  ff                   FF24h:0009h    P ? DB FF
724Ah  ff                   FF24h:000Ah    P ? DB FF
724Bh  ff                   FF24h:000Bh    P ? DB FF
724Ch  ff                   FF24h:000Ch    P ? DB FF
724Dh  ff                   FF24h:000Dh    P ? DB FF
724Eh  ff                   FF24h:000Eh    P ? DB FF
724Fh  ff                   FF24h:000Fh    P ? DB FF
7250h  ff                   FF25h:0000h    P ? DB FF
7251h  ff                   FF25h:0001h    P ? DB FF
7252h  ff                   FF25h:0002h    P ? DB FF
7253h  ff                   FF25h:0003h    P ? DB FF
7254h  ff                   FF25h:0004h    P ? DB FF
7255h  ff                   FF25h:0005h    P ? DB FF
7256h  ff                   FF25h:0006h    P ? DB FF
7257h  ff                   FF25h:0007h    P ? DB FF
7258h  ff                   FF25h:0008h    P ? DB FF
7259h  ff                   FF25h:0009h    P ? DB FF
725Ah  ff                   FF25h:000Ah    P ? DB FF
725Bh  ff                   FF25h:000Bh    P ? DB FF
725Ch  ff                   FF25h:000Ch    P ? DB FF
725Dh  ff                   FF25h:000Dh    P ? DB FF
725Eh  ff                   FF25h:000Eh    P ? DB FF
725Fh  ff                   FF25h:000Fh    P ? DB FF
7260h  ff                   FF26h:0000h    P ? DB FF
7261h  ff                   FF26h:0001h    P ? DB FF
7262h  ff                   FF26h:0002h    P ? DB FF
7263h  ff                   FF26h:0003h    P ? DB FF
7264h  ff                   FF26h:0004h    P ? DB FF
7265h  ff                   FF26h:0005h    P ? DB FF
7266h  ff                   FF26h:0006h    P ? DB FF
7267h  ff                   FF26h:0007h    P ? DB FF
7268h  ff                   FF26h:0008h    P ? DB FF
7269h  ff                   FF26h:0009h    P ? DB FF
726Ah  ff                   FF26h:000Ah    P ? DB FF
726Bh  ff                   FF26h:000Bh    P ? DB FF
726Ch  ff                   FF26h:000Ch    P ? DB FF
726Dh  ff                   FF26h:000Dh    P ? DB FF
726Eh  ff                   FF26h:000Eh    P ? DB FF
726Fh  ff                   FF26h:000Fh    P ? DB FF
7270h  ff                   FF27h:0000h    P ? DB FF
7271h  ff                   FF27h:0001h    P ? DB FF
7272h  ff                   FF27h:0002h    P ? DB FF
7273h  ff                   FF27h:0003h    P ? DB FF
7274h  ff                   FF27h:0004h    P ? DB FF
7275h  ff                   FF27h:0005h    P ? DB FF
7276h  ff                   FF27h:0006h    P ? DB FF
7277h  ff                   FF27h:0007h    P ? DB FF
7278h  ff                   FF27h:0008h    P ? DB FF
7279h  ff                   FF27h:0009h    P ? DB FF
727Ah  ff                   FF27h:000Ah    P ? DB FF
727Bh  ff                   FF27h:000Bh    P ? DB FF
727Ch  ff                   FF27h:000Ch    P ? DB FF
727Dh  ff                   FF27h:000Dh    P ? DB FF
727Eh  ff                   FF27h:000Eh    P ? DB FF
727Fh  ff                   FF27h:000Fh    P ? DB FF
7280h  ff                   FF28h:0000h    P ? DB FF
7281h  ff                   FF28h:0001h    P ? DB FF
7282h  ff                   FF28h:0002h    P ? DB FF
7283h  ff                   FF28h:0003h    P ? DB FF
7284h  ff                   FF28h:0004h    P ? DB FF
7285h  ff                   FF28h:0005h    P ? DB FF
7286h  ff                   FF28h:0006h    P ? DB FF
7287h  ff                   FF28h:0007h    P ? DB FF
7288h  ff                   FF28h:0008h    P ? DB FF
7289h  ff                   FF28h:0009h    P ? DB FF
728Ah  ff                   FF28h:000Ah    P ? DB FF
728Bh  ff                   FF28h:000Bh    P ? DB FF
728Ch  ff                   FF28h:000Ch    P ? DB FF
728Dh  ff                   FF28h:000Dh    P ? DB FF
728Eh  ff                   FF28h:000Eh    P ? DB FF
728Fh  ff                   FF28h:000Fh    P ? DB FF
7290h  ff                   FF29h:0000h    P ? DB FF
7291h  ff                   FF29h:0001h    P ? DB FF
7292h  ff                   FF29h:0002h    P ? DB FF
7293h  ff                   FF29h:0003h    P ? DB FF
7294h  ff                   FF29h:0004h    P ? DB FF
7295h  ff                   FF29h:0005h    P ? DB FF
7296h  ff                   FF29h:0006h    P ? DB FF
7297h  ff                   FF29h:0007h    P ? DB FF
7298h  ff                   FF29h:0008h    P ? DB FF
7299h  ff                   FF29h:0009h    P ? DB FF
729Ah  ff                   FF29h:000Ah    P ? DB FF
729Bh  ff                   FF29h:000Bh    P ? DB FF
729Ch  ff                   FF29h:000Ch    P ? DB FF
729Dh  ff                   FF29h:000Dh    P ? DB FF
729Eh  ff                   FF29h:000Eh    P ? DB FF
729Fh  ff                   FF29h:000Fh    P ? DB FF
72A0h  ff                   FF2Ah:0000h    P ? DB FF
72A1h  ff                   FF2Ah:0001h    P ? DB FF
72A2h  ff                   FF2Ah:0002h    P ? DB FF
72A3h  ff                   FF2Ah:0003h    P ? DB FF
72A4h  ff                   FF2Ah:0004h    P ? DB FF
72A5h  ff                   FF2Ah:0005h    P ? DB FF
72A6h  ff                   FF2Ah:0006h    P ? DB FF
72A7h  ff                   FF2Ah:0007h    P ? DB FF
72A8h  ff                   FF2Ah:0008h    P ? DB FF
72A9h  ff                   FF2Ah:0009h    P ? DB FF
72AAh  ff                   FF2Ah:000Ah    P ? DB FF
72ABh  ff                   FF2Ah:000Bh    P ? DB FF
72ACh  ff                   FF2Ah:000Ch    P ? DB FF
72ADh  ff                   FF2Ah:000Dh    P ? DB FF
72AEh  ff                   FF2Ah:000Eh    P ? DB FF
72AFh  ff                   FF2Ah:000Fh    P ? DB FF
72B0h  ff                   FF2Bh:0000h    P ? DB FF
72B1h  ff                   FF2Bh:0001h    P ? DB FF
72B2h  ff                   FF2Bh:0002h    P ? DB FF
72B3h  ff                   FF2Bh:0003h    P ? DB FF
72B4h  ff                   FF2Bh:0004h    P ? DB FF
72B5h  ff                   FF2Bh:0005h    P ? DB FF
72B6h  ff                   FF2Bh:0006h    P ? DB FF
72B7h  ff                   FF2Bh:0007h    P ? DB FF
72B8h  ff                   FF2Bh:0008h    P ? DB FF
72B9h  ff                   FF2Bh:0009h    P ? DB FF
72BAh  ff                   FF2Bh:000Ah    P ? DB FF
72BBh  ff                   FF2Bh:000Bh    P ? DB FF
72BCh  ff                   FF2Bh:000Ch    P ? DB FF
72BDh  ff                   FF2Bh:000Dh    P ? DB FF
72BEh  ff                   FF2Bh:000Eh    P ? DB FF
72BFh  ff                   FF2Bh:000Fh    P ? DB FF
72C0h  ff                   FF2Ch:0000h    P ? DB FF
72C1h  ff                   FF2Ch:0001h    P ? DB FF
72C2h  ff                   FF2Ch:0002h    P ? DB FF
72C3h  ff                   FF2Ch:0003h    P ? DB FF
72C4h  ff                   FF2Ch:0004h    P ? DB FF
72C5h  ff                   FF2Ch:0005h    P ? DB FF
72C6h  ff                   FF2Ch:0006h    P ? DB FF
72C7h  ff                   FF2Ch:0007h    P ? DB FF
72C8h  ff                   FF2Ch:0008h    P ? DB FF
72C9h  ff                   FF2Ch:0009h    P ? DB FF
72CAh  ff                   FF2Ch:000Ah    P ? DB FF
72CBh  ff                   FF2Ch:000Bh    P ? DB FF
72CCh  ff                   FF2Ch:000Ch    P ? DB FF
72CDh  ff                   FF2Ch:000Dh    P ? DB FF
72CEh  ff                   FF2Ch:000Eh    P ? DB FF
72CFh  ff                   FF2Ch:000Fh    P ? DB FF
72D0h  ff                   FF2Dh:0000h    P ? DB FF
72D1h  ff                   FF2Dh:0001h    P ? DB FF
72D2h  ff                   FF2Dh:0002h    P ? DB FF
72D3h  ff                   FF2Dh:0003h    P ? DB FF
72D4h  ff                   FF2Dh:0004h    P ? DB FF
72D5h  ff                   FF2Dh:0005h    P ? DB FF
72D6h  ff                   FF2Dh:0006h    P ? DB FF
72D7h  ff                   FF2Dh:0007h    P ? DB FF
72D8h  ff                   FF2Dh:0008h    P ? DB FF
72D9h  ff                   FF2Dh:0009h    P ? DB FF
72DAh  ff                   FF2Dh:000Ah    P ? DB FF
72DBh  ff                   FF2Dh:000Bh    P ? DB FF
72DCh  ff                   FF2Dh:000Ch    P ? DB FF
72DDh  ff                   FF2Dh:000Dh    P ? DB FF
72DEh  ff                   FF2Dh:000Eh    P ? DB FF
72DFh  ff                   FF2Dh:000Fh    P ? DB FF
72E0h  ff                   FF2Eh:0000h    P ? DB FF
72E1h  ff                   FF2Eh:0001h    P ? DB FF
72E2h  ff                   FF2Eh:0002h    P ? DB FF
72E3h  ff                   FF2Eh:0003h    P ? DB FF
72E4h  ff                   FF2Eh:0004h    P ? DB FF
72E5h  ff                   FF2Eh:0005h    P ? DB FF
72E6h  ff                   FF2Eh:0006h    P ? DB FF
72E7h  ff                   FF2Eh:0007h    P ? DB FF
72E8h  ff                   FF2Eh:0008h    P ? DB FF
72E9h  ff                   FF2Eh:0009h    P ? DB FF
72EAh  ff                   FF2Eh:000Ah    P ? DB FF
72EBh  ff                   FF2Eh:000Bh    P ? DB FF
72ECh  ff                   FF2Eh:000Ch    P ? DB FF
72EDh  ff                   FF2Eh:000Dh    P ? DB FF
72EEh  ff                   FF2Eh:000Eh    P ? DB FF
72EFh  ff                   FF2Eh:000Fh    P ? DB FF
72F0h  ff                   FF2Fh:0000h    P ? DB FF
72F1h  ff                   FF2Fh:0001h    P ? DB FF
72F2h  ff                   FF2Fh:0002h    P ? DB FF
72F3h  ff                   FF2Fh:0003h    P ? DB FF
72F4h  ff                   FF2Fh:0004h    P ? DB FF
72F5h  ff                   FF2Fh:0005h    P ? DB FF
72F6h  ff                   FF2Fh:0006h    P ? DB FF
72F7h  ff                   FF2Fh:0007h    P ? DB FF
72F8h  ff                   FF2Fh:0008h    P ? DB FF
72F9h  ff                   FF2Fh:0009h    P ? DB FF
72FAh  ff                   FF2Fh:000Ah    P ? DB FF
72FBh  ff                   FF2Fh:000Bh    P ? DB FF
72FCh  ff                   FF2Fh:000Ch    P ? DB FF
72FDh  ff                   FF2Fh:000Dh    P ? DB FF
72FEh  ff                   FF2Fh:000Eh    P ? DB FF
72FFh  ff                   FF2Fh:000Fh    P ? DB FF
7300h  ff                   FF30h:0000h    P ? DB FF
7301h  ff                   FF30h:0001h    P ? DB FF
7302h  ff                   FF30h:0002h    P ? DB FF
7303h  ff                   FF30h:0003h    P ? DB FF
7304h  ff                   FF30h:0004h    P ? DB FF
7305h  ff                   FF30h:0005h    P ? DB FF
7306h  ff                   FF30h:0006h    P ? DB FF
7307h  ff                   FF30h:0007h    P ? DB FF
7308h  ff                   FF30h:0008h    P ? DB FF
7309h  ff                   FF30h:0009h    P ? DB FF
730Ah  ff                   FF30h:000Ah    P ? DB FF
730Bh  ff                   FF30h:000Bh    P ? DB FF
730Ch  ff                   FF30h:000Ch    P ? DB FF
730Dh  ff                   FF30h:000Dh    P ? DB FF
730Eh  ff                   FF30h:000Eh    P ? DB FF
730Fh  ff                   FF30h:000Fh    P ? DB FF
7310h  ff                   FF31h:0000h    P ? DB FF
7311h  ff                   FF31h:0001h    P ? DB FF
7312h  ff                   FF31h:0002h    P ? DB FF
7313h  ff                   FF31h:0003h    P ? DB FF
7314h  ff                   FF31h:0004h    P ? DB FF
7315h  ff                   FF31h:0005h    P ? DB FF
7316h  ff                   FF31h:0006h    P ? DB FF
7317h  ff                   FF31h:0007h    P ? DB FF
7318h  ff                   FF31h:0008h    P ? DB FF
7319h  ff                   FF31h:0009h    P ? DB FF
731Ah  ff                   FF31h:000Ah    P ? DB FF
731Bh  ff                   FF31h:000Bh    P ? DB FF
731Ch  ff                   FF31h:000Ch    P ? DB FF
731Dh  ff                   FF31h:000Dh    P ? DB FF
731Eh  ff                   FF31h:000Eh    P ? DB FF
731Fh  ff                   FF31h:000Fh    P ? DB FF
7320h  ff                   FF32h:0000h    P ? DB FF
7321h  ff                   FF32h:0001h    P ? DB FF
7322h  ff                   FF32h:0002h    P ? DB FF
7323h  ff                   FF32h:0003h    P ? DB FF
7324h  ff                   FF32h:0004h    P ? DB FF
7325h  ff                   FF32h:0005h    P ? DB FF
7326h  ff                   FF32h:0006h    P ? DB FF
7327h  ff                   FF32h:0007h    P ? DB FF
7328h  ff                   FF32h:0008h    P ? DB FF
7329h  ff                   FF32h:0009h    P ? DB FF
732Ah  ff                   FF32h:000Ah    P ? DB FF
732Bh  ff                   FF32h:000Bh    P ? DB FF
732Ch  ff                   FF32h:000Ch    P ? DB FF
732Dh  ff                   FF32h:000Dh    P ? DB FF
732Eh  ff                   FF32h:000Eh    P ? DB FF
732Fh  ff                   FF32h:000Fh    P ? DB FF
7330h  ff                   FF33h:0000h    P ? DB FF
7331h  ff                   FF33h:0001h    P ? DB FF
7332h  ff                   FF33h:0002h    P ? DB FF
7333h  ff                   FF33h:0003h    P ? DB FF
7334h  ff                   FF33h:0004h    P ? DB FF
7335h  ff                   FF33h:0005h    P ? DB FF
7336h  ff                   FF33h:0006h    P ? DB FF
7337h  ff                   FF33h:0007h    P ? DB FF
7338h  ff                   FF33h:0008h    P ? DB FF
7339h  ff                   FF33h:0009h    P ? DB FF
733Ah  ff                   FF33h:000Ah    P ? DB FF
733Bh  ff                   FF33h:000Bh    P ? DB FF
733Ch  ff                   FF33h:000Ch    P ? DB FF
733Dh  ff                   FF33h:000Dh    P ? DB FF
733Eh  ff                   FF33h:000Eh    P ? DB FF
733Fh  ff                   FF33h:000Fh    P ? DB FF
7340h  ff                   FF34h:0000h    P ? DB FF
7341h  ff                   FF34h:0001h    P ? DB FF
7342h  ff                   FF34h:0002h    P ? DB FF
7343h  ff                   FF34h:0003h    P ? DB FF
7344h  ff                   FF34h:0004h    P ? DB FF
7345h  ff                   FF34h:0005h    P ? DB FF
7346h  ff                   FF34h:0006h    P ? DB FF
7347h  ff                   FF34h:0007h    P ? DB FF
7348h  ff                   FF34h:0008h    P ? DB FF
7349h  ff                   FF34h:0009h    P ? DB FF
734Ah  ff                   FF34h:000Ah    P ? DB FF
734Bh  ff                   FF34h:000Bh    P ? DB FF
734Ch  ff                   FF34h:000Ch    P ? DB FF
734Dh  ff                   FF34h:000Dh    P ? DB FF
734Eh  ff                   FF34h:000Eh    P ? DB FF
734Fh  ff                   FF34h:000Fh    P ? DB FF
7350h  ff                   FF35h:0000h    P ? DB FF
7351h  ff                   FF35h:0001h    P ? DB FF
7352h  ff                   FF35h:0002h    P ? DB FF
7353h  ff                   FF35h:0003h    P ? DB FF
7354h  ff                   FF35h:0004h    P ? DB FF
7355h  ff                   FF35h:0005h    P ? DB FF
7356h  ff                   FF35h:0006h    P ? DB FF
7357h  ff                   FF35h:0007h    P ? DB FF
7358h  ff                   FF35h:0008h    P ? DB FF
7359h  ff                   FF35h:0009h    P ? DB FF
735Ah  ff                   FF35h:000Ah    P ? DB FF
735Bh  ff                   FF35h:000Bh    P ? DB FF
735Ch  ff                   FF35h:000Ch    P ? DB FF
735Dh  ff                   FF35h:000Dh    P ? DB FF
735Eh  ff                   FF35h:000Eh    P ? DB FF
735Fh  ff                   FF35h:000Fh    P ? DB FF
7360h  ff                   FF36h:0000h    P ? DB FF
7361h  ff                   FF36h:0001h    P ? DB FF
7362h  ff                   FF36h:0002h    P ? DB FF
7363h  ff                   FF36h:0003h    P ? DB FF
7364h  ff                   FF36h:0004h    P ? DB FF
7365h  ff                   FF36h:0005h    P ? DB FF
7366h  ff                   FF36h:0006h    P ? DB FF
7367h  ff                   FF36h:0007h    P ? DB FF
7368h  ff                   FF36h:0008h    P ? DB FF
7369h  ff                   FF36h:0009h    P ? DB FF
736Ah  ff                   FF36h:000Ah    P ? DB FF
736Bh  ff                   FF36h:000Bh    P ? DB FF
736Ch  ff                   FF36h:000Ch    P ? DB FF
736Dh  ff                   FF36h:000Dh    P ? DB FF
736Eh  ff                   FF36h:000Eh    P ? DB FF
736Fh  ff                   FF36h:000Fh    P ? DB FF
7370h  ff                   FF37h:0000h    P ? DB FF
7371h  ff                   FF37h:0001h    P ? DB FF
7372h  ff                   FF37h:0002h    P ? DB FF
7373h  ff                   FF37h:0003h    P ? DB FF
7374h  ff                   FF37h:0004h    P ? DB FF
7375h  ff                   FF37h:0005h    P ? DB FF
7376h  ff                   FF37h:0006h    P ? DB FF
7377h  ff                   FF37h:0007h    P ? DB FF
7378h  ff                   FF37h:0008h    P ? DB FF
7379h  ff                   FF37h:0009h    P ? DB FF
737Ah  ff                   FF37h:000Ah    P ? DB FF
737Bh  ff                   FF37h:000Bh    P ? DB FF
737Ch  ff                   FF37h:000Ch    P ? DB FF
737Dh  ff                   FF37h:000Dh    P ? DB FF
737Eh  ff                   FF37h:000Eh    P ? DB FF
737Fh  ff                   FF37h:000Fh    P ? DB FF
7380h  ff                   FF38h:0000h    P ? DB FF
7381h  ff                   FF38h:0001h    P ? DB FF
7382h  ff                   FF38h:0002h    P ? DB FF
7383h  ff                   FF38h:0003h    P ? DB FF
7384h  ff                   FF38h:0004h    P ? DB FF
7385h  ff                   FF38h:0005h    P ? DB FF
7386h  ff                   FF38h:0006h    P ? DB FF
7387h  ff                   FF38h:0007h    P ? DB FF
7388h  ff                   FF38h:0008h    P ? DB FF
7389h  ff                   FF38h:0009h    P ? DB FF
738Ah  ff                   FF38h:000Ah    P ? DB FF
738Bh  ff                   FF38h:000Bh    P ? DB FF
738Ch  ff                   FF38h:000Ch    P ? DB FF
738Dh  ff                   FF38h:000Dh    P ? DB FF
738Eh  ff                   FF38h:000Eh    P ? DB FF
738Fh  ff                   FF38h:000Fh    P ? DB FF
7390h  ff                   FF39h:0000h    P ? DB FF
7391h  ff                   FF39h:0001h    P ? DB FF
7392h  ff                   FF39h:0002h    P ? DB FF
7393h  ff                   FF39h:0003h    P ? DB FF
7394h  ff                   FF39h:0004h    P ? DB FF
7395h  ff                   FF39h:0005h    P ? DB FF
7396h  ff                   FF39h:0006h    P ? DB FF
7397h  ff                   FF39h:0007h    P ? DB FF
7398h  ff                   FF39h:0008h    P ? DB FF
7399h  ff                   FF39h:0009h    P ? DB FF
739Ah  ff                   FF39h:000Ah    P ? DB FF
739Bh  ff                   FF39h:000Bh    P ? DB FF
739Ch  ff                   FF39h:000Ch    P ? DB FF
739Dh  ff                   FF39h:000Dh    P ? DB FF
739Eh  ff                   FF39h:000Eh    P ? DB FF
739Fh  ff                   FF39h:000Fh    P ? DB FF
73A0h  ff                   FF3Ah:0000h    P ? DB FF
73A1h  ff                   FF3Ah:0001h    P ? DB FF
73A2h  ff                   FF3Ah:0002h    P ? DB FF
73A3h  ff                   FF3Ah:0003h    P ? DB FF
73A4h  ff                   FF3Ah:0004h    P ? DB FF
73A5h  ff                   FF3Ah:0005h    P ? DB FF
73A6h  ff                   FF3Ah:0006h    P ? DB FF
73A7h  ff                   FF3Ah:0007h    P ? DB FF
73A8h  ff                   FF3Ah:0008h    P ? DB FF
73A9h  ff                   FF3Ah:0009h    P ? DB FF
73AAh  ff                   FF3Ah:000Ah    P ? DB FF
73ABh  ff                   FF3Ah:000Bh    P ? DB FF
73ACh  ff                   FF3Ah:000Ch    P ? DB FF
73ADh  ff                   FF3Ah:000Dh    P ? DB FF
73AEh  ff                   FF3Ah:000Eh    P ? DB FF
73AFh  ff                   FF3Ah:000Fh    P ? DB FF
73B0h  ff                   FF3Bh:0000h    P ? DB FF
73B1h  ff                   FF3Bh:0001h    P ? DB FF
73B2h  ff                   FF3Bh:0002h    P ? DB FF
73B3h  ff                   FF3Bh:0003h    P ? DB FF
73B4h  ff                   FF3Bh:0004h    P ? DB FF
73B5h  ff                   FF3Bh:0005h    P ? DB FF
73B6h  ff                   FF3Bh:0006h    P ? DB FF
73B7h  ff                   FF3Bh:0007h    P ? DB FF
73B8h  ff                   FF3Bh:0008h    P ? DB FF
73B9h  ff                   FF3Bh:0009h    P ? DB FF
73BAh  ff                   FF3Bh:000Ah    P ? DB FF
73BBh  ff                   FF3Bh:000Bh    P ? DB FF
73BCh  ff                   FF3Bh:000Ch    P ? DB FF
73BDh  ff                   FF3Bh:000Dh    P ? DB FF
73BEh  ff                   FF3Bh:000Eh    P ? DB FF
73BFh  ff                   FF3Bh:000Fh    P ? DB FF
73C0h  ff                   FF3Ch:0000h    P ? DB FF
73C1h  ff                   FF3Ch:0001h    P ? DB FF
73C2h  ff                   FF3Ch:0002h    P ? DB FF
73C3h  ff                   FF3Ch:0003h    P ? DB FF
73C4h  ff                   FF3Ch:0004h    P ? DB FF
73C5h  ff                   FF3Ch:0005h    P ? DB FF
73C6h  ff                   FF3Ch:0006h    P ? DB FF
73C7h  ff                   FF3Ch:0007h    P ? DB FF
73C8h  ff                   FF3Ch:0008h    P ? DB FF
73C9h  ff                   FF3Ch:0009h    P ? DB FF
73CAh  ff                   FF3Ch:000Ah    P ? DB FF
73CBh  ff                   FF3Ch:000Bh    P ? DB FF
73CCh  ff                   FF3Ch:000Ch    P ? DB FF
73CDh  ff                   FF3Ch:000Dh    P ? DB FF
73CEh  ff                   FF3Ch:000Eh    P ? DB FF
73CFh  ff                   FF3Ch:000Fh    P ? DB FF
73D0h  ff                   FF3Dh:0000h    P ? DB FF
73D1h  ff                   FF3Dh:0001h    P ? DB FF
73D2h  ff                   FF3Dh:0002h    P ? DB FF
73D3h  ff                   FF3Dh:0003h    P ? DB FF
73D4h  ff                   FF3Dh:0004h    P ? DB FF
73D5h  ff                   FF3Dh:0005h    P ? DB FF
73D6h  ff                   FF3Dh:0006h    P ? DB FF
73D7h  ff                   FF3Dh:0007h    P ? DB FF
73D8h  ff                   FF3Dh:0008h    P ? DB FF
73D9h  ff                   FF3Dh:0009h    P ? DB FF
73DAh  ff                   FF3Dh:000Ah    P ? DB FF
73DBh  ff                   FF3Dh:000Bh    P ? DB FF
73DCh  ff                   FF3Dh:000Ch    P ? DB FF
73DDh  ff                   FF3Dh:000Dh    P ? DB FF
73DEh  ff                   FF3Dh:000Eh    P ? DB FF
73DFh  ff                   FF3Dh:000Fh    P ? DB FF
73E0h  ff                   FF3Eh:0000h    P ? DB FF
73E1h  ff                   FF3Eh:0001h    P ? DB FF
73E2h  ff                   FF3Eh:0002h    P ? DB FF
73E3h  ff                   FF3Eh:0003h    P ? DB FF
73E4h  ff                   FF3Eh:0004h    P ? DB FF
73E5h  ff                   FF3Eh:0005h    P ? DB FF
73E6h  ff                   FF3Eh:0006h    P ? DB FF
73E7h  ff                   FF3Eh:0007h    P ? DB FF
73E8h  ff                   FF3Eh:0008h    P ? DB FF
73E9h  ff                   FF3Eh:0009h    P ? DB FF
73EAh  ff                   FF3Eh:000Ah    P ? DB FF
73EBh  ff                   FF3Eh:000Bh    P ? DB FF
73ECh  ff                   FF3Eh:000Ch    P ? DB FF
73EDh  ff                   FF3Eh:000Dh    P ? DB FF
73EEh  ff                   FF3Eh:000Eh    P ? DB FF
73EFh  ff                   FF3Eh:000Fh    P ? DB FF
73F0h  ff                   FF3Fh:0000h    P ? DB FF
73F1h  ff                   FF3Fh:0001h    P ? DB FF
73F2h  ff                   FF3Fh:0002h    P ? DB FF
73F3h  ff                   FF3Fh:0003h    P ? DB FF
73F4h  ff                   FF3Fh:0004h    P ? DB FF
73F5h  ff                   FF3Fh:0005h    P ? DB FF
73F6h  ff                   FF3Fh:0006h    P ? DB FF
73F7h  ff                   FF3Fh:0007h    P ? DB FF
73F8h  ff                   FF3Fh:0008h    P ? DB FF
73F9h  ff                   FF3Fh:0009h    P ? DB FF
73FAh  ff                   FF3Fh:000Ah    P ? DB FF
73FBh  ff                   FF3Fh:000Bh    P ? DB FF
73FCh  ff                   FF3Fh:000Ch    P ? DB FF
73FDh  ff                   FF3Fh:000Dh    P ? DB FF
73FEh  ff                   FF3Fh:000Eh    P ? DB FF
73FFh  ff                   FF3Fh:000Fh    P ? DB FF
7400h  ff                   FF40h:0000h    P ? DB FF
7401h  ff                   FF40h:0001h    P ? DB FF
7402h  ff                   FF40h:0002h    P ? DB FF
7403h  ff                   FF40h:0003h    P ? DB FF
7404h  ff                   FF40h:0004h    P ? DB FF
7405h  ff                   FF40h:0005h    P ? DB FF
7406h  ff                   FF40h:0006h    P ? DB FF
7407h  ff                   FF40h:0007h    P ? DB FF
7408h  ff                   FF40h:0008h    P ? DB FF
7409h  ff                   FF40h:0009h    P ? DB FF
740Ah  ff                   FF40h:000Ah    P ? DB FF
740Bh  ff                   FF40h:000Bh    P ? DB FF
740Ch  ff                   FF40h:000Ch    P ? DB FF
740Dh  ff                   FF40h:000Dh    P ? DB FF
740Eh  ff                   FF40h:000Eh    P ? DB FF
740Fh  ff                   FF40h:000Fh    P ? DB FF
7410h  ff                   FF41h:0000h    P ? DB FF
7411h  ff                   FF41h:0001h    P ? DB FF
7412h  ff                   FF41h:0002h    P ? DB FF
7413h  ff                   FF41h:0003h    P ? DB FF
7414h  ff                   FF41h:0004h    P ? DB FF
7415h  ff                   FF41h:0005h    P ? DB FF
7416h  ff                   FF41h:0006h    P ? DB FF
7417h  ff                   FF41h:0007h    P ? DB FF
7418h  ff                   FF41h:0008h    P ? DB FF
7419h  ff                   FF41h:0009h    P ? DB FF
741Ah  ff                   FF41h:000Ah    P ? DB FF
741Bh  ff                   FF41h:000Bh    P ? DB FF
741Ch  ff                   FF41h:000Ch    P ? DB FF
741Dh  ff                   FF41h:000Dh    P ? DB FF
741Eh  ff                   FF41h:000Eh    P ? DB FF
741Fh  ff                   FF41h:000Fh    P ? DB FF
7420h  ff                   FF42h:0000h    P ? DB FF
7421h  ff                   FF42h:0001h    P ? DB FF
7422h  ff                   FF42h:0002h    P ? DB FF
7423h  ff                   FF42h:0003h    P ? DB FF
7424h  ff                   FF42h:0004h    P ? DB FF
7425h  ff                   FF42h:0005h    P ? DB FF
7426h  ff                   FF42h:0006h    P ? DB FF
7427h  ff                   FF42h:0007h    P ? DB FF
7428h  ff                   FF42h:0008h    P ? DB FF
7429h  ff                   FF42h:0009h    P ? DB FF
742Ah  ff                   FF42h:000Ah    P ? DB FF
742Bh  ff                   FF42h:000Bh    P ? DB FF
742Ch  ff                   FF42h:000Ch    P ? DB FF
742Dh  ff                   FF42h:000Dh    P ? DB FF
742Eh  ff                   FF42h:000Eh    P ? DB FF
742Fh  ff                   FF42h:000Fh    P ? DB FF
7430h  ff                   FF43h:0000h    P ? DB FF
7431h  ff                   FF43h:0001h    P ? DB FF
7432h  ff                   FF43h:0002h    P ? DB FF
7433h  ff                   FF43h:0003h    P ? DB FF
7434h  ff                   FF43h:0004h    P ? DB FF
7435h  ff                   FF43h:0005h    P ? DB FF
7436h  ff                   FF43h:0006h    P ? DB FF
7437h  ff                   FF43h:0007h    P ? DB FF
7438h  ff                   FF43h:0008h    P ? DB FF
7439h  ff                   FF43h:0009h    P ? DB FF
743Ah  ff                   FF43h:000Ah    P ? DB FF
743Bh  ff                   FF43h:000Bh    P ? DB FF
743Ch  ff                   FF43h:000Ch    P ? DB FF
743Dh  ff                   FF43h:000Dh    P ? DB FF
743Eh  ff                   FF43h:000Eh    P ? DB FF
743Fh  ff                   FF43h:000Fh    P ? DB FF
7440h  ff                   FF44h:0000h    P ? DB FF
7441h  ff                   FF44h:0001h    P ? DB FF
7442h  ff                   FF44h:0002h    P ? DB FF
7443h  ff                   FF44h:0003h    P ? DB FF
7444h  ff                   FF44h:0004h    P ? DB FF
7445h  ff                   FF44h:0005h    P ? DB FF
7446h  ff                   FF44h:0006h    P ? DB FF
7447h  ff                   FF44h:0007h    P ? DB FF
7448h  ff                   FF44h:0008h    P ? DB FF
7449h  ff                   FF44h:0009h    P ? DB FF
744Ah  ff                   FF44h:000Ah    P ? DB FF
744Bh  ff                   FF44h:000Bh    P ? DB FF
744Ch  ff                   FF44h:000Ch    P ? DB FF
744Dh  ff                   FF44h:000Dh    P ? DB FF
744Eh  ff                   FF44h:000Eh    P ? DB FF
744Fh  ff                   FF44h:000Fh    P ? DB FF
7450h  ff                   FF45h:0000h    P ? DB FF
7451h  ff                   FF45h:0001h    P ? DB FF
7452h  ff                   FF45h:0002h    P ? DB FF
7453h  ff                   FF45h:0003h    P ? DB FF
7454h  ff                   FF45h:0004h    P ? DB FF
7455h  ff                   FF45h:0005h    P ? DB FF
7456h  ff                   FF45h:0006h    P ? DB FF
7457h  ff                   FF45h:0007h    P ? DB FF
7458h  ff                   FF45h:0008h    P ? DB FF
7459h  ff                   FF45h:0009h    P ? DB FF
745Ah  ff                   FF45h:000Ah    P ? DB FF
745Bh  ff                   FF45h:000Bh    P ? DB FF
745Ch  ff                   FF45h:000Ch    P ? DB FF
745Dh  ff                   FF45h:000Dh    P ? DB FF
745Eh  ff                   FF45h:000Eh    P ? DB FF
745Fh  ff                   FF45h:000Fh    P ? DB FF
7460h  ff                   FF46h:0000h    P ? DB FF
7461h  ff                   FF46h:0001h    P ? DB FF
7462h  ff                   FF46h:0002h    P ? DB FF
7463h  ff                   FF46h:0003h    P ? DB FF
7464h  ff                   FF46h:0004h    P ? DB FF
7465h  ff                   FF46h:0005h    P ? DB FF
7466h  ff                   FF46h:0006h    P ? DB FF
7467h  ff                   FF46h:0007h    P ? DB FF
7468h  ff                   FF46h:0008h    P ? DB FF
7469h  ff                   FF46h:0009h    P ? DB FF
746Ah  ff                   FF46h:000Ah    P ? DB FF
746Bh  ff                   FF46h:000Bh    P ? DB FF
746Ch  ff                   FF46h:000Ch    P ? DB FF
746Dh  ff                   FF46h:000Dh    P ? DB FF
746Eh  ff                   FF46h:000Eh    P ? DB FF
746Fh  ff                   FF46h:000Fh    P ? DB FF
7470h  ff                   FF47h:0000h    P ? DB FF
7471h  ff                   FF47h:0001h    P ? DB FF
7472h  ff                   FF47h:0002h    P ? DB FF
7473h  ff                   FF47h:0003h    P ? DB FF
7474h  ff                   FF47h:0004h    P ? DB FF
7475h  ff                   FF47h:0005h    P ? DB FF
7476h  ff                   FF47h:0006h    P ? DB FF
7477h  ff                   FF47h:0007h    P ? DB FF
7478h  ff                   FF47h:0008h    P ? DB FF
7479h  ff                   FF47h:0009h    P ? DB FF
747Ah  ff                   FF47h:000Ah    P ? DB FF
747Bh  ff                   FF47h:000Bh    P ? DB FF
747Ch  ff                   FF47h:000Ch    P ? DB FF
747Dh  ff                   FF47h:000Dh    P ? DB FF
747Eh  ff                   FF47h:000Eh    P ? DB FF
747Fh  ff                   FF47h:000Fh    P ? DB FF
7480h  ff                   FF48h:0000h    P ? DB FF
7481h  ff                   FF48h:0001h    P ? DB FF
7482h  ff                   FF48h:0002h    P ? DB FF
7483h  ff                   FF48h:0003h    P ? DB FF
7484h  ff                   FF48h:0004h    P ? DB FF
7485h  ff                   FF48h:0005h    P ? DB FF
7486h  ff                   FF48h:0006h    P ? DB FF
7487h  ff                   FF48h:0007h    P ? DB FF
7488h  ff                   FF48h:0008h    P ? DB FF
7489h  ff                   FF48h:0009h    P ? DB FF
748Ah  ff                   FF48h:000Ah    P ? DB FF
748Bh  ff                   FF48h:000Bh    P ? DB FF
748Ch  ff                   FF48h:000Ch    P ? DB FF
748Dh  ff                   FF48h:000Dh    P ? DB FF
748Eh  ff                   FF48h:000Eh    P ? DB FF
748Fh  ff                   FF48h:000Fh    P ? DB FF
7490h  ff                   FF49h:0000h    P ? DB FF
7491h  ff                   FF49h:0001h    P ? DB FF
7492h  ff                   FF49h:0002h    P ? DB FF
7493h  ff                   FF49h:0003h    P ? DB FF
7494h  ff                   FF49h:0004h    P ? DB FF
7495h  ff                   FF49h:0005h    P ? DB FF
7496h  ff                   FF49h:0006h    P ? DB FF
7497h  ff                   FF49h:0007h    P ? DB FF
7498h  ff                   FF49h:0008h    P ? DB FF
7499h  ff                   FF49h:0009h    P ? DB FF
749Ah  ff                   FF49h:000Ah    P ? DB FF
749Bh  ff                   FF49h:000Bh    P ? DB FF
749Ch  ff                   FF49h:000Ch    P ? DB FF
749Dh  ff                   FF49h:000Dh    P ? DB FF
749Eh  ff                   FF49h:000Eh    P ? DB FF
749Fh  ff                   FF49h:000Fh    P ? DB FF
74A0h  ff                   FF4Ah:0000h    P ? DB FF
74A1h  ff                   FF4Ah:0001h    P ? DB FF
74A2h  ff                   FF4Ah:0002h    P ? DB FF
74A3h  ff                   FF4Ah:0003h    P ? DB FF
74A4h  ff                   FF4Ah:0004h    P ? DB FF
74A5h  ff                   FF4Ah:0005h    P ? DB FF
74A6h  ff                   FF4Ah:0006h    P ? DB FF
74A7h  ff                   FF4Ah:0007h    P ? DB FF
74A8h  ff                   FF4Ah:0008h    P ? DB FF
74A9h  ff                   FF4Ah:0009h    P ? DB FF
74AAh  ff                   FF4Ah:000Ah    P ? DB FF
74ABh  ff                   FF4Ah:000Bh    P ? DB FF
74ACh  ff                   FF4Ah:000Ch    P ? DB FF
74ADh  ff                   FF4Ah:000Dh    P ? DB FF
74AEh  ff                   FF4Ah:000Eh    P ? DB FF
74AFh  ff                   FF4Ah:000Fh    P ? DB FF
74B0h  ff                   FF4Bh:0000h    P ? DB FF
74B1h  ff                   FF4Bh:0001h    P ? DB FF
74B2h  ff                   FF4Bh:0002h    P ? DB FF
74B3h  ff                   FF4Bh:0003h    P ? DB FF
74B4h  ff                   FF4Bh:0004h    P ? DB FF
74B5h  ff                   FF4Bh:0005h    P ? DB FF
74B6h  ff                   FF4Bh:0006h    P ? DB FF
74B7h  ff                   FF4Bh:0007h    P ? DB FF
74B8h  ff                   FF4Bh:0008h    P ? DB FF
74B9h  ff                   FF4Bh:0009h    P ? DB FF
74BAh  ff                   FF4Bh:000Ah    P ? DB FF
74BBh  ff                   FF4Bh:000Bh    P ? DB FF
74BCh  ff                   FF4Bh:000Ch    P ? DB FF
74BDh  ff                   FF4Bh:000Dh    P ? DB FF
74BEh  ff                   FF4Bh:000Eh    P ? DB FF
74BFh  ff                   FF4Bh:000Fh    P ? DB FF
74C0h  ff                   FF4Ch:0000h    P ? DB FF
74C1h  ff                   FF4Ch:0001h    P ? DB FF
74C2h  ff                   FF4Ch:0002h    P ? DB FF
74C3h  ff                   FF4Ch:0003h    P ? DB FF
74C4h  ff                   FF4Ch:0004h    P ? DB FF
74C5h  ff                   FF4Ch:0005h    P ? DB FF
74C6h  ff                   FF4Ch:0006h    P ? DB FF
74C7h  ff                   FF4Ch:0007h    P ? DB FF
74C8h  ff                   FF4Ch:0008h    P ? DB FF
74C9h  ff                   FF4Ch:0009h    P ? DB FF
74CAh  ff                   FF4Ch:000Ah    P ? DB FF
74CBh  ff                   FF4Ch:000Bh    P ? DB FF
74CCh  ff                   FF4Ch:000Ch    P ? DB FF
74CDh  ff                   FF4Ch:000Dh    P ? DB FF
74CEh  ff                   FF4Ch:000Eh    P ? DB FF
74CFh  ff                   FF4Ch:000Fh    P ? DB FF
74D0h  ff                   FF4Dh:0000h    P ? DB FF
74D1h  ff                   FF4Dh:0001h    P ? DB FF
74D2h  ff                   FF4Dh:0002h    P ? DB FF
74D3h  ff                   FF4Dh:0003h    P ? DB FF
74D4h  ff                   FF4Dh:0004h    P ? DB FF
74D5h  ff                   FF4Dh:0005h    P ? DB FF
74D6h  ff                   FF4Dh:0006h    P ? DB FF
74D7h  ff                   FF4Dh:0007h    P ? DB FF
74D8h  ff                   FF4Dh:0008h    P ? DB FF
74D9h  ff                   FF4Dh:0009h    P ? DB FF
74DAh  ff                   FF4Dh:000Ah    P ? DB FF
74DBh  ff                   FF4Dh:000Bh    P ? DB FF
74DCh  ff                   FF4Dh:000Ch    P ? DB FF
74DDh  ff                   FF4Dh:000Dh    P ? DB FF
74DEh  ff                   FF4Dh:000Eh    P ? DB FF
74DFh  ff                   FF4Dh:000Fh    P ? DB FF
74E0h  ff                   FF4Eh:0000h    P ? DB FF
74E1h  ff                   FF4Eh:0001h    P ? DB FF
74E2h  ff                   FF4Eh:0002h    P ? DB FF
74E3h  ff                   FF4Eh:0003h    P ? DB FF
74E4h  ff                   FF4Eh:0004h    P ? DB FF
74E5h  ff                   FF4Eh:0005h    P ? DB FF
74E6h  ff                   FF4Eh:0006h    P ? DB FF
74E7h  ff                   FF4Eh:0007h    P ? DB FF
74E8h  ff                   FF4Eh:0008h    P ? DB FF
74E9h  ff                   FF4Eh:0009h    P ? DB FF
74EAh  ff                   FF4Eh:000Ah    P ? DB FF
74EBh  ff                   FF4Eh:000Bh    P ? DB FF
74ECh  ff                   FF4Eh:000Ch    P ? DB FF
74EDh  ff                   FF4Eh:000Dh    P ? DB FF
74EEh  ff                   FF4Eh:000Eh    P ? DB FF
74EFh  ff                   FF4Eh:000Fh    P ? DB FF
74F0h  ff                   FF4Fh:0000h    P ? DB FF
74F1h  ff                   FF4Fh:0001h    P ? DB FF
74F2h  ff                   FF4Fh:0002h    P ? DB FF
74F3h  ff                   FF4Fh:0003h    P ? DB FF
74F4h  ff                   FF4Fh:0004h    P ? DB FF
74F5h  ff                   FF4Fh:0005h    P ? DB FF
74F6h  ff                   FF4Fh:0006h    P ? DB FF
74F7h  ff                   FF4Fh:0007h    P ? DB FF
74F8h  ff                   FF4Fh:0008h    P ? DB FF
74F9h  ff                   FF4Fh:0009h    P ? DB FF
74FAh  ff                   FF4Fh:000Ah    P ? DB FF
74FBh  ff                   FF4Fh:000Bh    P ? DB FF
74FCh  ff                   FF4Fh:000Ch    P ? DB FF
74FDh  ff                   FF4Fh:000Dh    P ? DB FF
74FEh  ff                   FF4Fh:000Eh    P ? DB FF
74FFh  ff                   FF4Fh:000Fh    P ? DB FF
7500h  ff                   FF50h:0000h    P ? DB FF
7501h  ff                   FF50h:0001h    P ? DB FF
7502h  ff                   FF50h:0002h    P ? DB FF
7503h  ff                   FF50h:0003h    P ? DB FF
7504h  ff                   FF50h:0004h    P ? DB FF
7505h  ff                   FF50h:0005h    P ? DB FF
7506h  ff                   FF50h:0006h    P ? DB FF
7507h  ff                   FF50h:0007h    P ? DB FF
7508h  ff                   FF50h:0008h    P ? DB FF
7509h  ff                   FF50h:0009h    P ? DB FF
750Ah  ff                   FF50h:000Ah    P ? DB FF
750Bh  ff                   FF50h:000Bh    P ? DB FF
750Ch  ff                   FF50h:000Ch    P ? DB FF
750Dh  ff                   FF50h:000Dh    P ? DB FF
750Eh  ff                   FF50h:000Eh    P ? DB FF
750Fh  ff                   FF50h:000Fh    P ? DB FF
7510h  ff                   FF51h:0000h    P ? DB FF
7511h  ff                   FF51h:0001h    P ? DB FF
7512h  ff                   FF51h:0002h    P ? DB FF
7513h  ff                   FF51h:0003h    P ? DB FF
7514h  ff                   FF51h:0004h    P ? DB FF
7515h  ff                   FF51h:0005h    P ? DB FF
7516h  ff                   FF51h:0006h    P ? DB FF
7517h  ff                   FF51h:0007h    P ? DB FF
7518h  ff                   FF51h:0008h    P ? DB FF
7519h  ff                   FF51h:0009h    P ? DB FF
751Ah  ff                   FF51h:000Ah    P ? DB FF
751Bh  ff                   FF51h:000Bh    P ? DB FF
751Ch  ff                   FF51h:000Ch    P ? DB FF
751Dh  ff                   FF51h:000Dh    P ? DB FF
751Eh  ff                   FF51h:000Eh    P ? DB FF
751Fh  ff                   FF51h:000Fh    P ? DB FF
7520h  ff                   FF52h:0000h    P ? DB FF
7521h  ff                   FF52h:0001h    P ? DB FF
7522h  ff                   FF52h:0002h    P ? DB FF
7523h  ff                   FF52h:0003h    P ? DB FF
7524h  ff                   FF52h:0004h    P ? DB FF
7525h  ff                   FF52h:0005h    P ? DB FF
7526h  ff                   FF52h:0006h    P ? DB FF
7527h  ff                   FF52h:0007h    P ? DB FF
7528h  ff                   FF52h:0008h    P ? DB FF
7529h  ff                   FF52h:0009h    P ? DB FF
752Ah  ff                   FF52h:000Ah    P ? DB FF
752Bh  ff                   FF52h:000Bh    P ? DB FF
752Ch  ff                   FF52h:000Ch    P ? DB FF
752Dh  ff                   FF52h:000Dh    P ? DB FF
752Eh  ff                   FF52h:000Eh    P ? DB FF
752Fh  ff                   FF52h:000Fh    P ? DB FF
7530h  ff                   FF53h:0000h    P ? DB FF
7531h  ff                   FF53h:0001h    P ? DB FF
7532h  ff                   FF53h:0002h    P ? DB FF
7533h  ff                   FF53h:0003h    P ? DB FF
7534h  ff                   FF53h:0004h    P ? DB FF
7535h  ff                   FF53h:0005h    P ? DB FF
7536h  ff                   FF53h:0006h    P ? DB FF
7537h  ff                   FF53h:0007h    P ? DB FF
7538h  ff                   FF53h:0008h    P ? DB FF
7539h  ff                   FF53h:0009h    P ? DB FF
753Ah  ff                   FF53h:000Ah    P ? DB FF
753Bh  ff                   FF53h:000Bh    P ? DB FF
753Ch  ff                   FF53h:000Ch    P ? DB FF
753Dh  ff                   FF53h:000Dh    P ? DB FF
753Eh  ff                   FF53h:000Eh    P ? DB FF
753Fh  ff                   FF53h:000Fh    P ? DB FF
7540h  ff                   FF54h:0000h    P ? DB FF
7541h  ff                   FF54h:0001h    P ? DB FF
7542h  ff                   FF54h:0002h    P ? DB FF
7543h  ff                   FF54h:0003h    P ? DB FF
7544h  ff                   FF54h:0004h    P ? DB FF
7545h  ff                   FF54h:0005h    P ? DB FF
7546h  ff                   FF54h:0006h    P ? DB FF
7547h  ff                   FF54h:0007h    P ? DB FF
7548h  ff                   FF54h:0008h    P ? DB FF
7549h  ff                   FF54h:0009h    P ? DB FF
754Ah  ff                   FF54h:000Ah    P ? DB FF
754Bh  ff                   FF54h:000Bh    P ? DB FF
754Ch  ff                   FF54h:000Ch    P ? DB FF
754Dh  ff                   FF54h:000Dh    P ? DB FF
754Eh  ff                   FF54h:000Eh    P ? DB FF
754Fh  ff                   FF54h:000Fh    P ? DB FF
7550h  ff                   FF55h:0000h    P ? DB FF
7551h  ff                   FF55h:0001h    P ? DB FF
7552h  ff                   FF55h:0002h    P ? DB FF
7553h  ff                   FF55h:0003h    P ? DB FF
7554h  ff                   FF55h:0004h    P ? DB FF
7555h  ff                   FF55h:0005h    P ? DB FF
7556h  ff                   FF55h:0006h    P ? DB FF
7557h  ff                   FF55h:0007h    P ? DB FF
7558h  ff                   FF55h:0008h    P ? DB FF
7559h  ff                   FF55h:0009h    P ? DB FF
755Ah  ff                   FF55h:000Ah    P ? DB FF
755Bh  ff                   FF55h:000Bh    P ? DB FF
755Ch  ff                   FF55h:000Ch    P ? DB FF
755Dh  ff                   FF55h:000Dh    P ? DB FF
755Eh  ff                   FF55h:000Eh    P ? DB FF
755Fh  ff                   FF55h:000Fh    P ? DB FF
7560h  ff                   FF56h:0000h    P ? DB FF
7561h  ff                   FF56h:0001h    P ? DB FF
7562h  ff                   FF56h:0002h    P ? DB FF
7563h  ff                   FF56h:0003h    P ? DB FF
7564h  ff                   FF56h:0004h    P ? DB FF
7565h  ff                   FF56h:0005h    P ? DB FF
7566h  ff                   FF56h:0006h    P ? DB FF
7567h  ff                   FF56h:0007h    P ? DB FF
7568h  ff                   FF56h:0008h    P ? DB FF
7569h  ff                   FF56h:0009h    P ? DB FF
756Ah  ff                   FF56h:000Ah    P ? DB FF
756Bh  ff                   FF56h:000Bh    P ? DB FF
756Ch  ff                   FF56h:000Ch    P ? DB FF
756Dh  ff                   FF56h:000Dh    P ? DB FF
756Eh  ff                   FF56h:000Eh    P ? DB FF
756Fh  ff                   FF56h:000Fh    P ? DB FF
7570h  ff                   FF57h:0000h    P ? DB FF
7571h  ff                   FF57h:0001h    P ? DB FF
7572h  ff                   FF57h:0002h    P ? DB FF
7573h  ff                   FF57h:0003h    P ? DB FF
7574h  ff                   FF57h:0004h    P ? DB FF
7575h  ff                   FF57h:0005h    P ? DB FF
7576h  ff                   FF57h:0006h    P ? DB FF
7577h  ff                   FF57h:0007h    P ? DB FF
7578h  ff                   FF57h:0008h    P ? DB FF
7579h  ff                   FF57h:0009h    P ? DB FF
757Ah  ff                   FF57h:000Ah    P ? DB FF
757Bh  ff                   FF57h:000Bh    P ? DB FF
757Ch  ff                   FF57h:000Ch    P ? DB FF
757Dh  ff                   FF57h:000Dh    P ? DB FF
757Eh  ff                   FF57h:000Eh    P ? DB FF
757Fh  ff                   FF57h:000Fh    P ? DB FF
7580h  ff                   FF58h:0000h    P ? DB FF
7581h  ff                   FF58h:0001h    P ? DB FF
7582h  ff                   FF58h:0002h    P ? DB FF
7583h  ff                   FF58h:0003h    P ? DB FF
7584h  ff                   FF58h:0004h    P ? DB FF
7585h  ff                   FF58h:0005h    P ? DB FF
7586h  ff                   FF58h:0006h    P ? DB FF
7587h  ff                   FF58h:0007h    P ? DB FF
7588h  ff                   FF58h:0008h    P ? DB FF
7589h  ff                   FF58h:0009h    P ? DB FF
758Ah  ff                   FF58h:000Ah    P ? DB FF
758Bh  ff                   FF58h:000Bh    P ? DB FF
758Ch  ff                   FF58h:000Ch    P ? DB FF
758Dh  ff                   FF58h:000Dh    P ? DB FF
758Eh  ff                   FF58h:000Eh    P ? DB FF
758Fh  ff                   FF58h:000Fh    P ? DB FF
7590h  ff                   FF59h:0000h    P ? DB FF
7591h  ff                   FF59h:0001h    P ? DB FF
7592h  ff                   FF59h:0002h    P ? DB FF
7593h  ff                   FF59h:0003h    P ? DB FF
7594h  ff                   FF59h:0004h    P ? DB FF
7595h  ff                   FF59h:0005h    P ? DB FF
7596h  ff                   FF59h:0006h    P ? DB FF
7597h  ff                   FF59h:0007h    P ? DB FF
7598h  ff                   FF59h:0008h    P ? DB FF
7599h  ff                   FF59h:0009h    P ? DB FF
759Ah  ff                   FF59h:000Ah    P ? DB FF
759Bh  ff                   FF59h:000Bh    P ? DB FF
759Ch  ff                   FF59h:000Ch    P ? DB FF
759Dh  ff                   FF59h:000Dh    P ? DB FF
759Eh  ff                   FF59h:000Eh    P ? DB FF
759Fh  ff                   FF59h:000Fh    P ? DB FF
75A0h  ff                   FF5Ah:0000h    P ? DB FF
75A1h  ff                   FF5Ah:0001h    P ? DB FF
75A2h  ff                   FF5Ah:0002h    P ? DB FF
75A3h  ff                   FF5Ah:0003h    P ? DB FF
75A4h  ff                   FF5Ah:0004h    P ? DB FF
75A5h  ff                   FF5Ah:0005h    P ? DB FF
75A6h  ff                   FF5Ah:0006h    P ? DB FF
75A7h  ff                   FF5Ah:0007h    P ? DB FF
75A8h  ff                   FF5Ah:0008h    P ? DB FF
75A9h  ff                   FF5Ah:0009h    P ? DB FF
75AAh  ff                   FF5Ah:000Ah    P ? DB FF
75ABh  ff                   FF5Ah:000Bh    P ? DB FF
75ACh  ff                   FF5Ah:000Ch    P ? DB FF
75ADh  ff                   FF5Ah:000Dh    P ? DB FF
75AEh  ff                   FF5Ah:000Eh    P ? DB FF
75AFh  ff                   FF5Ah:000Fh    P ? DB FF
75B0h  ff                   FF5Bh:0000h    P ? DB FF
75B1h  ff                   FF5Bh:0001h    P ? DB FF
75B2h  ff                   FF5Bh:0002h    P ? DB FF
75B3h  ff                   FF5Bh:0003h    P ? DB FF
75B4h  ff                   FF5Bh:0004h    P ? DB FF
75B5h  ff                   FF5Bh:0005h    P ? DB FF
75B6h  ff                   FF5Bh:0006h    P ? DB FF
75B7h  ff                   FF5Bh:0007h    P ? DB FF
75B8h  ff                   FF5Bh:0008h    P ? DB FF
75B9h  ff                   FF5Bh:0009h    P ? DB FF
75BAh  ff                   FF5Bh:000Ah    P ? DB FF
75BBh  ff                   FF5Bh:000Bh    P ? DB FF
75BCh  ff                   FF5Bh:000Ch    P ? DB FF
75BDh  ff                   FF5Bh:000Dh    P ? DB FF
75BEh  ff                   FF5Bh:000Eh    P ? DB FF
75BFh  ff                   FF5Bh:000Fh    P ? DB FF
75C0h  ff                   FF5Ch:0000h    P ? DB FF
75C1h  ff                   FF5Ch:0001h    P ? DB FF
75C2h  ff                   FF5Ch:0002h    P ? DB FF
75C3h  ff                   FF5Ch:0003h    P ? DB FF
75C4h  ff                   FF5Ch:0004h    P ? DB FF
75C5h  ff                   FF5Ch:0005h    P ? DB FF
75C6h  ff                   FF5Ch:0006h    P ? DB FF
75C7h  ff                   FF5Ch:0007h    P ? DB FF
75C8h  ff                   FF5Ch:0008h    P ? DB FF
75C9h  ff                   FF5Ch:0009h    P ? DB FF
75CAh  ff                   FF5Ch:000Ah    P ? DB FF
75CBh  ff                   FF5Ch:000Bh    P ? DB FF
75CCh  ff                   FF5Ch:000Ch    P ? DB FF
75CDh  ff                   FF5Ch:000Dh    P ? DB FF
75CEh  ff                   FF5Ch:000Eh    P ? DB FF
75CFh  ff                   FF5Ch:000Fh    P ? DB FF
75D0h  ff                   FF5Dh:0000h    P ? DB FF
75D1h  ff                   FF5Dh:0001h    P ? DB FF
75D2h  ff                   FF5Dh:0002h    P ? DB FF
75D3h  ff                   FF5Dh:0003h    P ? DB FF
75D4h  ff                   FF5Dh:0004h    P ? DB FF
75D5h  ff                   FF5Dh:0005h    P ? DB FF
75D6h  ff                   FF5Dh:0006h    P ? DB FF
75D7h  ff                   FF5Dh:0007h    P ? DB FF
75D8h  ff                   FF5Dh:0008h    P ? DB FF
75D9h  ff                   FF5Dh:0009h    P ? DB FF
75DAh  ff                   FF5Dh:000Ah    P ? DB FF
75DBh  ff                   FF5Dh:000Bh    P ? DB FF
75DCh  ff                   FF5Dh:000Ch    P ? DB FF
75DDh  ff                   FF5Dh:000Dh    P ? DB FF
75DEh  ff                   FF5Dh:000Eh    P ? DB FF
75DFh  ff                   FF5Dh:000Fh    P ? DB FF
75E0h  ff                   FF5Eh:0000h    P ? DB FF
75E1h  ff                   FF5Eh:0001h    P ? DB FF
75E2h  ff                   FF5Eh:0002h    P ? DB FF
75E3h  ff                   FF5Eh:0003h    P ? DB FF
75E4h  ff                   FF5Eh:0004h    P ? DB FF
75E5h  ff                   FF5Eh:0005h    P ? DB FF
75E6h  ff                   FF5Eh:0006h    P ? DB FF
75E7h  ff                   FF5Eh:0007h    P ? DB FF
75E8h  ff                   FF5Eh:0008h    P ? DB FF
75E9h  ff                   FF5Eh:0009h    P ? DB FF
75EAh  ff                   FF5Eh:000Ah    P ? DB FF
75EBh  ff                   FF5Eh:000Bh    P ? DB FF
75ECh  ff                   FF5Eh:000Ch    P ? DB FF
75EDh  ff                   FF5Eh:000Dh    P ? DB FF
75EEh  ff                   FF5Eh:000Eh    P ? DB FF
75EFh  ff                   FF5Eh:000Fh    P ? DB FF
75F0h  ff                   FF5Fh:0000h    P ? DB FF
75F1h  ff                   FF5Fh:0001h    P ? DB FF
75F2h  ff                   FF5Fh:0002h    P ? DB FF
75F3h  ff                   FF5Fh:0003h    P ? DB FF
75F4h  ff                   FF5Fh:0004h    P ? DB FF
75F5h  ff                   FF5Fh:0005h    P ? DB FF
75F6h  ff                   FF5Fh:0006h    P ? DB FF
75F7h  ff                   FF5Fh:0007h    P ? DB FF
75F8h  ff                   FF5Fh:0008h    P ? DB FF
75F9h  ff                   FF5Fh:0009h    P ? DB FF
75FAh  ff                   FF5Fh:000Ah    P ? DB FF
75FBh  ff                   FF5Fh:000Bh    P ? DB FF
75FCh  ff                   FF5Fh:000Ch    P ? DB FF
75FDh  ff                   FF5Fh:000Dh    P ? DB FF
75FEh  ff                   FF5Fh:000Eh    P ? DB FF
75FFh  ff                   FF5Fh:000Fh    P ? DB FF
7600h  ff                   FF60h:0000h    P ? DB FF
7601h  ff                   FF60h:0001h    P ? DB FF
7602h  ff                   FF60h:0002h    P ? DB FF
7603h  ff                   FF60h:0003h    P ? DB FF
7604h  ff                   FF60h:0004h    P ? DB FF
7605h  ff                   FF60h:0005h    P ? DB FF
7606h  ff                   FF60h:0006h    P ? DB FF
7607h  ff                   FF60h:0007h    P ? DB FF
7608h  ff                   FF60h:0008h    P ? DB FF
7609h  ff                   FF60h:0009h    P ? DB FF
760Ah  ff                   FF60h:000Ah    P ? DB FF
760Bh  ff                   FF60h:000Bh    P ? DB FF
760Ch  ff                   FF60h:000Ch    P ? DB FF
760Dh  ff                   FF60h:000Dh    P ? DB FF
760Eh  ff                   FF60h:000Eh    P ? DB FF
760Fh  ff                   FF60h:000Fh    P ? DB FF
7610h  ff                   FF61h:0000h    P ? DB FF
7611h  ff                   FF61h:0001h    P ? DB FF
7612h  ff                   FF61h:0002h    P ? DB FF
7613h  ff                   FF61h:0003h    P ? DB FF
7614h  ff                   FF61h:0004h    P ? DB FF
7615h  ff                   FF61h:0005h    P ? DB FF
7616h  ff                   FF61h:0006h    P ? DB FF
7617h  ff                   FF61h:0007h    P ? DB FF
7618h  ff                   FF61h:0008h    P ? DB FF
7619h  ff                   FF61h:0009h    P ? DB FF
761Ah  ff                   FF61h:000Ah    P ? DB FF
761Bh  ff                   FF61h:000Bh    P ? DB FF
761Ch  ff                   FF61h:000Ch    P ? DB FF
761Dh  ff                   FF61h:000Dh    P ? DB FF
761Eh  ff                   FF61h:000Eh    P ? DB FF
761Fh  ff                   FF61h:000Fh    P ? DB FF
7620h  ff                   FF62h:0000h    P ? DB FF
7621h  ff                   FF62h:0001h    P ? DB FF
7622h  ff                   FF62h:0002h    P ? DB FF
7623h  ff                   FF62h:0003h    P ? DB FF
7624h  ff                   FF62h:0004h    P ? DB FF
7625h  ff                   FF62h:0005h    P ? DB FF
7626h  ff                   FF62h:0006h    P ? DB FF
7627h  ff                   FF62h:0007h    P ? DB FF
7628h  ff                   FF62h:0008h    P ? DB FF
7629h  ff                   FF62h:0009h    P ? DB FF
762Ah  ff                   FF62h:000Ah    P ? DB FF
762Bh  ff                   FF62h:000Bh    P ? DB FF
762Ch  ff                   FF62h:000Ch    P ? DB FF
762Dh  ff                   FF62h:000Dh    P ? DB FF
762Eh  ff                   FF62h:000Eh    P ? DB FF
762Fh  ff                   FF62h:000Fh    P ? DB FF
7630h  ff                   FF63h:0000h    P ? DB FF
7631h  ff                   FF63h:0001h    P ? DB FF
7632h  ff                   FF63h:0002h    P ? DB FF
7633h  ff                   FF63h:0003h    P ? DB FF
7634h  ff                   FF63h:0004h    P ? DB FF
7635h  ff                   FF63h:0005h    P ? DB FF
7636h  ff                   FF63h:0006h    P ? DB FF
7637h  ff                   FF63h:0007h    P ? DB FF
7638h  ff                   FF63h:0008h    P ? DB FF
7639h  ff                   FF63h:0009h    P ? DB FF
763Ah  ff                   FF63h:000Ah    P ? DB FF
763Bh  ff                   FF63h:000Bh    P ? DB FF
763Ch  ff                   FF63h:000Ch    P ? DB FF
763Dh  ff                   FF63h:000Dh    P ? DB FF
763Eh  ff                   FF63h:000Eh    P ? DB FF
763Fh  ff                   FF63h:000Fh    P ? DB FF
7640h  ff                   FF64h:0000h    P ? DB FF
7641h  ff                   FF64h:0001h    P ? DB FF
7642h  ff                   FF64h:0002h    P ? DB FF
7643h  ff                   FF64h:0003h    P ? DB FF
7644h  ff                   FF64h:0004h    P ? DB FF
7645h  ff                   FF64h:0005h    P ? DB FF
7646h  ff                   FF64h:0006h    P ? DB FF
7647h  ff                   FF64h:0007h    P ? DB FF
7648h  ff                   FF64h:0008h    P ? DB FF
7649h  ff                   FF64h:0009h    P ? DB FF
764Ah  ff                   FF64h:000Ah    P ? DB FF
764Bh  ff                   FF64h:000Bh    P ? DB FF
764Ch  ff                   FF64h:000Ch    P ? DB FF
764Dh  ff                   FF64h:000Dh    P ? DB FF
764Eh  ff                   FF64h:000Eh    P ? DB FF
764Fh  ff                   FF64h:000Fh    P ? DB FF
7650h  ff                   FF65h:0000h    P ? DB FF
7651h  ff                   FF65h:0001h    P ? DB FF
7652h  ff                   FF65h:0002h    P ? DB FF
7653h  ff                   FF65h:0003h    P ? DB FF
7654h  ff                   FF65h:0004h    P ? DB FF
7655h  ff                   FF65h:0005h    P ? DB FF
7656h  ff                   FF65h:0006h    P ? DB FF
7657h  ff                   FF65h:0007h    P ? DB FF
7658h  ff                   FF65h:0008h    P ? DB FF
7659h  ff                   FF65h:0009h    P ? DB FF
765Ah  ff                   FF65h:000Ah    P ? DB FF
765Bh  ff                   FF65h:000Bh    P ? DB FF
765Ch  ff                   FF65h:000Ch    P ? DB FF
765Dh  ff                   FF65h:000Dh    P ? DB FF
765Eh  ff                   FF65h:000Eh    P ? DB FF
765Fh  ff                   FF65h:000Fh    P ? DB FF
7660h  ff                   FF66h:0000h    P ? DB FF
7661h  ff                   FF66h:0001h    P ? DB FF
7662h  ff                   FF66h:0002h    P ? DB FF
7663h  ff                   FF66h:0003h    P ? DB FF
7664h  ff                   FF66h:0004h    P ? DB FF
7665h  ff                   FF66h:0005h    P ? DB FF
7666h  ff                   FF66h:0006h    P ? DB FF
7667h  ff                   FF66h:0007h    P ? DB FF
7668h  ff                   FF66h:0008h    P ? DB FF
7669h  ff                   FF66h:0009h    P ? DB FF
766Ah  ff                   FF66h:000Ah    P ? DB FF
766Bh  ff                   FF66h:000Bh    P ? DB FF
766Ch  ff                   FF66h:000Ch    P ? DB FF
766Dh  ff                   FF66h:000Dh    P ? DB FF
766Eh  ff                   FF66h:000Eh    P ? DB FF
766Fh  ff                   FF66h:000Fh    P ? DB FF
7670h  ff                   FF67h:0000h    P ? DB FF
7671h  ff                   FF67h:0001h    P ? DB FF
7672h  ff                   FF67h:0002h    P ? DB FF
7673h  ff                   FF67h:0003h    P ? DB FF
7674h  ff                   FF67h:0004h    P ? DB FF
7675h  ff                   FF67h:0005h    P ? DB FF
7676h  ff                   FF67h:0006h    P ? DB FF
7677h  ff                   FF67h:0007h    P ? DB FF
7678h  ff                   FF67h:0008h    P ? DB FF
7679h  ff                   FF67h:0009h    P ? DB FF
767Ah  ff                   FF67h:000Ah    P ? DB FF
767Bh  ff                   FF67h:000Bh    P ? DB FF
767Ch  ff                   FF67h:000Ch    P ? DB FF
767Dh  ff                   FF67h:000Dh    P ? DB FF
767Eh  ff                   FF67h:000Eh    P ? DB FF
767Fh  ff                   FF67h:000Fh    P ? DB FF
7680h  ff                   FF68h:0000h    P ? DB FF
7681h  ff                   FF68h:0001h    P ? DB FF
7682h  ff                   FF68h:0002h    P ? DB FF
7683h  ff                   FF68h:0003h    P ? DB FF
7684h  ff                   FF68h:0004h    P ? DB FF
7685h  ff                   FF68h:0005h    P ? DB FF
7686h  ff                   FF68h:0006h    P ? DB FF
7687h  ff                   FF68h:0007h    P ? DB FF
7688h  ff                   FF68h:0008h    P ? DB FF
7689h  ff                   FF68h:0009h    P ? DB FF
768Ah  ff                   FF68h:000Ah    P ? DB FF
768Bh  ff                   FF68h:000Bh    P ? DB FF
768Ch  ff                   FF68h:000Ch    P ? DB FF
768Dh  ff                   FF68h:000Dh    P ? DB FF
768Eh  ff                   FF68h:000Eh    P ? DB FF
768Fh  ff                   FF68h:000Fh    P ? DB FF
7690h  ff                   FF69h:0000h    P ? DB FF
7691h  ff                   FF69h:0001h    P ? DB FF
7692h  ff                   FF69h:0002h    P ? DB FF
7693h  ff                   FF69h:0003h    P ? DB FF
7694h  ff                   FF69h:0004h    P ? DB FF
7695h  ff                   FF69h:0005h    P ? DB FF
7696h  ff                   FF69h:0006h    P ? DB FF
7697h  ff                   FF69h:0007h    P ? DB FF
7698h  ff                   FF69h:0008h    P ? DB FF
7699h  ff                   FF69h:0009h    P ? DB FF
769Ah  ff                   FF69h:000Ah    P ? DB FF
769Bh  ff                   FF69h:000Bh    P ? DB FF
769Ch  ff                   FF69h:000Ch    P ? DB FF
769Dh  ff                   FF69h:000Dh    P ? DB FF
769Eh  ff                   FF69h:000Eh    P ? DB FF
769Fh  ff                   FF69h:000Fh    P ? DB FF
76A0h  ff                   FF6Ah:0000h    P ? DB FF
76A1h  ff                   FF6Ah:0001h    P ? DB FF
76A2h  ff                   FF6Ah:0002h    P ? DB FF
76A3h  ff                   FF6Ah:0003h    P ? DB FF
76A4h  ff                   FF6Ah:0004h    P ? DB FF
76A5h  ff                   FF6Ah:0005h    P ? DB FF
76A6h  ff                   FF6Ah:0006h    P ? DB FF
76A7h  ff                   FF6Ah:0007h    P ? DB FF
76A8h  ff                   FF6Ah:0008h    P ? DB FF
76A9h  ff                   FF6Ah:0009h    P ? DB FF
76AAh  ff                   FF6Ah:000Ah    P ? DB FF
76ABh  ff                   FF6Ah:000Bh    P ? DB FF
76ACh  ff                   FF6Ah:000Ch    P ? DB FF
76ADh  ff                   FF6Ah:000Dh    P ? DB FF
76AEh  ff                   FF6Ah:000Eh    P ? DB FF
76AFh  ff                   FF6Ah:000Fh    P ? DB FF
76B0h  ff                   FF6Bh:0000h    P ? DB FF
76B1h  ff                   FF6Bh:0001h    P ? DB FF
76B2h  ff                   FF6Bh:0002h    P ? DB FF
76B3h  ff                   FF6Bh:0003h    P ? DB FF
76B4h  ff                   FF6Bh:0004h    P ? DB FF
76B5h  ff                   FF6Bh:0005h    P ? DB FF
76B6h  ff                   FF6Bh:0006h    P ? DB FF
76B7h  ff                   FF6Bh:0007h    P ? DB FF
76B8h  ff                   FF6Bh:0008h    P ? DB FF
76B9h  ff                   FF6Bh:0009h    P ? DB FF
76BAh  ff                   FF6Bh:000Ah    P ? DB FF
76BBh  ff                   FF6Bh:000Bh    P ? DB FF
76BCh  ff                   FF6Bh:000Ch    P ? DB FF
76BDh  ff                   FF6Bh:000Dh    P ? DB FF
76BEh  ff                   FF6Bh:000Eh    P ? DB FF
76BFh  ff                   FF6Bh:000Fh    P ? DB FF
76C0h  ff                   FF6Ch:0000h    P ? DB FF
76C1h  ff                   FF6Ch:0001h    P ? DB FF
76C2h  ff                   FF6Ch:0002h    P ? DB FF
76C3h  ff                   FF6Ch:0003h    P ? DB FF
76C4h  ff                   FF6Ch:0004h    P ? DB FF
76C5h  ff                   FF6Ch:0005h    P ? DB FF
76C6h  ff                   FF6Ch:0006h    P ? DB FF
76C7h  ff                   FF6Ch:0007h    P ? DB FF
76C8h  ff                   FF6Ch:0008h    P ? DB FF
76C9h  ff                   FF6Ch:0009h    P ? DB FF
76CAh  ff                   FF6Ch:000Ah    P ? DB FF
76CBh  ff                   FF6Ch:000Bh    P ? DB FF
76CCh  ff                   FF6Ch:000Ch    P ? DB FF
76CDh  ff                   FF6Ch:000Dh    P ? DB FF
76CEh  ff                   FF6Ch:000Eh    P ? DB FF
76CFh  ff                   FF6Ch:000Fh    P ? DB FF
76D0h  ff                   FF6Dh:0000h    P ? DB FF
76D1h  ff                   FF6Dh:0001h    P ? DB FF
76D2h  ff                   FF6Dh:0002h    P ? DB FF
76D3h  ff                   FF6Dh:0003h    P ? DB FF
76D4h  ff                   FF6Dh:0004h    P ? DB FF
76D5h  ff                   FF6Dh:0005h    P ? DB FF
76D6h  ff                   FF6Dh:0006h    P ? DB FF
76D7h  ff                   FF6Dh:0007h    P ? DB FF
76D8h  ff                   FF6Dh:0008h    P ? DB FF
76D9h  ff                   FF6Dh:0009h    P ? DB FF
76DAh  ff                   FF6Dh:000Ah    P ? DB FF
76DBh  ff                   FF6Dh:000Bh    P ? DB FF
76DCh  ff                   FF6Dh:000Ch    P ? DB FF
76DDh  ff                   FF6Dh:000Dh    P ? DB FF
76DEh  ff                   FF6Dh:000Eh    P ? DB FF
76DFh  ff                   FF6Dh:000Fh    P ? DB FF
76E0h  ff                   FF6Eh:0000h    P ? DB FF
76E1h  ff                   FF6Eh:0001h    P ? DB FF
76E2h  ff                   FF6Eh:0002h    P ? DB FF
76E3h  ff                   FF6Eh:0003h    P ? DB FF
76E4h  ff                   FF6Eh:0004h    P ? DB FF
76E5h  ff                   FF6Eh:0005h    P ? DB FF
76E6h  ff                   FF6Eh:0006h    P ? DB FF
76E7h  ff                   FF6Eh:0007h    P ? DB FF
76E8h  ff                   FF6Eh:0008h    P ? DB FF
76E9h  ff                   FF6Eh:0009h    P ? DB FF
76EAh  ff                   FF6Eh:000Ah    P ? DB FF
76EBh  ff                   FF6Eh:000Bh    P ? DB FF
76ECh  ff                   FF6Eh:000Ch    P ? DB FF
76EDh  ff                   FF6Eh:000Dh    P ? DB FF
76EEh  ff                   FF6Eh:000Eh    P ? DB FF
76EFh  ff                   FF6Eh:000Fh    P ? DB FF
76F0h  ff                   FF6Fh:0000h    P ? DB FF
76F1h  ff                   FF6Fh:0001h    P ? DB FF
76F2h  ff                   FF6Fh:0002h    P ? DB FF
76F3h  ff                   FF6Fh:0003h    P ? DB FF
76F4h  ff                   FF6Fh:0004h    P ? DB FF
76F5h  ff                   FF6Fh:0005h    P ? DB FF
76F6h  ff                   FF6Fh:0006h    P ? DB FF
76F7h  ff                   FF6Fh:0007h    P ? DB FF
76F8h  ff                   FF6Fh:0008h    P ? DB FF
76F9h  ff                   FF6Fh:0009h    P ? DB FF
76FAh  ff                   FF6Fh:000Ah    P ? DB FF
76FBh  ff                   FF6Fh:000Bh    P ? DB FF
76FCh  ff                   FF6Fh:000Ch    P ? DB FF
76FDh  ff                   FF6Fh:000Dh    P ? DB FF
76FEh  ff                   FF6Fh:000Eh    P ? DB FF
76FFh  ff                   FF6Fh:000Fh    P ? DB FF
7700h  ff                   FF70h:0000h    P ? DB FF
7701h  ff                   FF70h:0001h    P ? DB FF
7702h  ff                   FF70h:0002h    P ? DB FF
7703h  ff                   FF70h:0003h    P ? DB FF
7704h  ff                   FF70h:0004h    P ? DB FF
7705h  ff                   FF70h:0005h    P ? DB FF
7706h  ff                   FF70h:0006h    P ? DB FF
7707h  ff                   FF70h:0007h    P ? DB FF
7708h  ff                   FF70h:0008h    P ? DB FF
7709h  ff                   FF70h:0009h    P ? DB FF
770Ah  ff                   FF70h:000Ah    P ? DB FF
770Bh  ff                   FF70h:000Bh    P ? DB FF
770Ch  ff                   FF70h:000Ch    P ? DB FF
770Dh  ff                   FF70h:000Dh    P ? DB FF
770Eh  ff                   FF70h:000Eh    P ? DB FF
770Fh  ff                   FF70h:000Fh    P ? DB FF
7710h  ff                   FF71h:0000h    P ? DB FF
7711h  ff                   FF71h:0001h    P ? DB FF
7712h  ff                   FF71h:0002h    P ? DB FF
7713h  ff                   FF71h:0003h    P ? DB FF
7714h  ff                   FF71h:0004h    P ? DB FF
7715h  ff                   FF71h:0005h    P ? DB FF
7716h  ff                   FF71h:0006h    P ? DB FF
7717h  ff                   FF71h:0007h    P ? DB FF
7718h  ff                   FF71h:0008h    P ? DB FF
7719h  ff                   FF71h:0009h    P ? DB FF
771Ah  ff                   FF71h:000Ah    P ? DB FF
771Bh  ff                   FF71h:000Bh    P ? DB FF
771Ch  ff                   FF71h:000Ch    P ? DB FF
771Dh  ff                   FF71h:000Dh    P ? DB FF
771Eh  ff                   FF71h:000Eh    P ? DB FF
771Fh  ff                   FF71h:000Fh    P ? DB FF
7720h  ff                   FF72h:0000h    P ? DB FF
7721h  ff                   FF72h:0001h    P ? DB FF
7722h  ff                   FF72h:0002h    P ? DB FF
7723h  ff                   FF72h:0003h    P ? DB FF
7724h  ff                   FF72h:0004h    P ? DB FF
7725h  ff                   FF72h:0005h    P ? DB FF
7726h  ff                   FF72h:0006h    P ? DB FF
7727h  ff                   FF72h:0007h    P ? DB FF
7728h  ff                   FF72h:0008h    P ? DB FF
7729h  ff                   FF72h:0009h    P ? DB FF
772Ah  ff                   FF72h:000Ah    P ? DB FF
772Bh  ff                   FF72h:000Bh    P ? DB FF
772Ch  ff                   FF72h:000Ch    P ? DB FF
772Dh  ff                   FF72h:000Dh    P ? DB FF
772Eh  ff                   FF72h:000Eh    P ? DB FF
772Fh  ff                   FF72h:000Fh    P ? DB FF
7730h  ff                   FF73h:0000h    P ? DB FF
7731h  ff                   FF73h:0001h    P ? DB FF
7732h  ff                   FF73h:0002h    P ? DB FF
7733h  ff                   FF73h:0003h    P ? DB FF
7734h  ff                   FF73h:0004h    P ? DB FF
7735h  ff                   FF73h:0005h    P ? DB FF
7736h  ff                   FF73h:0006h    P ? DB FF
7737h  ff                   FF73h:0007h    P ? DB FF
7738h  ff                   FF73h:0008h    P ? DB FF
7739h  ff                   FF73h:0009h    P ? DB FF
773Ah  ff                   FF73h:000Ah    P ? DB FF
773Bh  ff                   FF73h:000Bh    P ? DB FF
773Ch  ff                   FF73h:000Ch    P ? DB FF
773Dh  ff                   FF73h:000Dh    P ? DB FF
773Eh  ff                   FF73h:000Eh    P ? DB FF
773Fh  ff                   FF73h:000Fh    P ? DB FF
7740h  ff                   FF74h:0000h    P ? DB FF
7741h  ff                   FF74h:0001h    P ? DB FF
7742h  ff                   FF74h:0002h    P ? DB FF
7743h  ff                   FF74h:0003h    P ? DB FF
7744h  ff                   FF74h:0004h    P ? DB FF
7745h  ff                   FF74h:0005h    P ? DB FF
7746h  ff                   FF74h:0006h    P ? DB FF
7747h  ff                   FF74h:0007h    P ? DB FF
7748h  ff                   FF74h:0008h    P ? DB FF
7749h  ff                   FF74h:0009h    P ? DB FF
774Ah  ff                   FF74h:000Ah    P ? DB FF
774Bh  ff                   FF74h:000Bh    P ? DB FF
774Ch  ff                   FF74h:000Ch    P ? DB FF
774Dh  ff                   FF74h:000Dh    P ? DB FF
774Eh  ff                   FF74h:000Eh    P ? DB FF
774Fh  ff                   FF74h:000Fh    P ? DB FF
7750h  ff                   FF75h:0000h    P ? DB FF
7751h  ff                   FF75h:0001h    P ? DB FF
7752h  ff                   FF75h:0002h    P ? DB FF
7753h  ff                   FF75h:0003h    P ? DB FF
7754h  ff                   FF75h:0004h    P ? DB FF
7755h  ff                   FF75h:0005h    P ? DB FF
7756h  ff                   FF75h:0006h    P ? DB FF
7757h  ff                   FF75h:0007h    P ? DB FF
7758h  ff                   FF75h:0008h    P ? DB FF
7759h  ff                   FF75h:0009h    P ? DB FF
775Ah  ff                   FF75h:000Ah    P ? DB FF
775Bh  ff                   FF75h:000Bh    P ? DB FF
775Ch  ff                   FF75h:000Ch    P ? DB FF
775Dh  ff                   FF75h:000Dh    P ? DB FF
775Eh  ff                   FF75h:000Eh    P ? DB FF
775Fh  ff                   FF75h:000Fh    P ? DB FF
7760h  ff                   FF76h:0000h    P ? DB FF
7761h  ff                   FF76h:0001h    P ? DB FF
7762h  ff                   FF76h:0002h    P ? DB FF
7763h  ff                   FF76h:0003h    P ? DB FF
7764h  ff                   FF76h:0004h    P ? DB FF
7765h  ff                   FF76h:0005h    P ? DB FF
7766h  ff                   FF76h:0006h    P ? DB FF
7767h  ff                   FF76h:0007h    P ? DB FF
7768h  ff                   FF76h:0008h    P ? DB FF
7769h  ff                   FF76h:0009h    P ? DB FF
776Ah  ff                   FF76h:000Ah    P ? DB FF
776Bh  ff                   FF76h:000Bh    P ? DB FF
776Ch  ff                   FF76h:000Ch    P ? DB FF
776Dh  ff                   FF76h:000Dh    P ? DB FF
776Eh  ff                   FF76h:000Eh    P ? DB FF
776Fh  ff                   FF76h:000Fh    P ? DB FF
7770h  ff                   FF77h:0000h    P ? DB FF
7771h  ff                   FF77h:0001h    P ? DB FF
7772h  ff                   FF77h:0002h    P ? DB FF
7773h  ff                   FF77h:0003h    P ? DB FF
7774h  ff                   FF77h:0004h    P ? DB FF
7775h  ff                   FF77h:0005h    P ? DB FF
7776h  ff                   FF77h:0006h    P ? DB FF
7777h  ff                   FF77h:0007h    P ? DB FF
7778h  ff                   FF77h:0008h    P ? DB FF
7779h  ff                   FF77h:0009h    P ? DB FF
777Ah  ff                   FF77h:000Ah    P ? DB FF
777Bh  ff                   FF77h:000Bh    P ? DB FF
777Ch  ff                   FF77h:000Ch    P ? DB FF
777Dh  ff                   FF77h:000Dh    P ? DB FF
777Eh  ff                   FF77h:000Eh    P ? DB FF
777Fh  ff                   FF77h:000Fh    P ? DB FF
7780h  ff                   FF78h:0000h    P ? DB FF
7781h  ff                   FF78h:0001h    P ? DB FF
7782h  ff                   FF78h:0002h    P ? DB FF
7783h  ff                   FF78h:0003h    P ? DB FF
7784h  ff                   FF78h:0004h    P ? DB FF
7785h  ff                   FF78h:0005h    P ? DB FF
7786h  ff                   FF78h:0006h    P ? DB FF
7787h  ff                   FF78h:0007h    P ? DB FF
7788h  ff                   FF78h:0008h    P ? DB FF
7789h  ff                   FF78h:0009h    P ? DB FF
778Ah  ff                   FF78h:000Ah    P ? DB FF
778Bh  ff                   FF78h:000Bh    P ? DB FF
778Ch  ff                   FF78h:000Ch    P ? DB FF
778Dh  ff                   FF78h:000Dh    P ? DB FF
778Eh  ff                   FF78h:000Eh    P ? DB FF
778Fh  ff                   FF78h:000Fh    P ? DB FF
7790h  ff                   FF79h:0000h    P ? DB FF
7791h  ff                   FF79h:0001h    P ? DB FF
7792h  ff                   FF79h:0002h    P ? DB FF
7793h  ff                   FF79h:0003h    P ? DB FF
7794h  ff                   FF79h:0004h    P ? DB FF
7795h  ff                   FF79h:0005h    P ? DB FF
7796h  ff                   FF79h:0006h    P ? DB FF
7797h  ff                   FF79h:0007h    P ? DB FF
7798h  ff                   FF79h:0008h    P ? DB FF
7799h  ff                   FF79h:0009h    P ? DB FF
779Ah  ff                   FF79h:000Ah    P ? DB FF
779Bh  ff                   FF79h:000Bh    P ? DB FF
779Ch  ff                   FF79h:000Ch    P ? DB FF
779Dh  ff                   FF79h:000Dh    P ? DB FF
779Eh  ff                   FF79h:000Eh    P ? DB FF
779Fh  ff                   FF79h:000Fh    P ? DB FF
77A0h  ff                   FF7Ah:0000h    P ? DB FF
77A1h  ff                   FF7Ah:0001h    P ? DB FF
77A2h  ff                   FF7Ah:0002h    P ? DB FF
77A3h  ff                   FF7Ah:0003h    P ? DB FF
77A4h  ff                   FF7Ah:0004h    P ? DB FF
77A5h  ff                   FF7Ah:0005h    P ? DB FF
77A6h  ff                   FF7Ah:0006h    P ? DB FF
77A7h  ff                   FF7Ah:0007h    P ? DB FF
77A8h  ff                   FF7Ah:0008h    P ? DB FF
77A9h  ff                   FF7Ah:0009h    P ? DB FF
77AAh  ff                   FF7Ah:000Ah    P ? DB FF
77ABh  ff                   FF7Ah:000Bh    P ? DB FF
77ACh  ff                   FF7Ah:000Ch    P ? DB FF
77ADh  ff                   FF7Ah:000Dh    P ? DB FF
77AEh  ff                   FF7Ah:000Eh    P ? DB FF
77AFh  ff                   FF7Ah:000Fh    P ? DB FF
77B0h  ff                   FF7Bh:0000h    P ? DB FF
77B1h  ff                   FF7Bh:0001h    P ? DB FF
77B2h  ff                   FF7Bh:0002h    P ? DB FF
77B3h  ff                   FF7Bh:0003h    P ? DB FF
77B4h  ff                   FF7Bh:0004h    P ? DB FF
77B5h  ff                   FF7Bh:0005h    P ? DB FF
77B6h  ff                   FF7Bh:0006h    P ? DB FF
77B7h  ff                   FF7Bh:0007h    P ? DB FF
77B8h  ff                   FF7Bh:0008h    P ? DB FF
77B9h  ff                   FF7Bh:0009h    P ? DB FF
77BAh  ff                   FF7Bh:000Ah    P ? DB FF
77BBh  ff                   FF7Bh:000Bh    P ? DB FF
77BCh  ff                   FF7Bh:000Ch    P ? DB FF
77BDh  ff                   FF7Bh:000Dh    P ? DB FF
77BEh  ff                   FF7Bh:000Eh    P ? DB FF
77BFh  ff                   FF7Bh:000Fh    P ? DB FF
77C0h  ff                   FF7Ch:0000h    P ? DB FF
77C1h  ff                   FF7Ch:0001h    P ? DB FF
77C2h  ff                   FF7Ch:0002h    P ? DB FF
77C3h  ff                   FF7Ch:0003h    P ? DB FF
77C4h  ff                   FF7Ch:0004h    P ? DB FF
77C5h  ff                   FF7Ch:0005h    P ? DB FF
77C6h  ff                   FF7Ch:0006h    P ? DB FF
77C7h  ff                   FF7Ch:0007h    P ? DB FF
77C8h  ff                   FF7Ch:0008h    P ? DB FF
77C9h  ff                   FF7Ch:0009h    P ? DB FF
77CAh  ff                   FF7Ch:000Ah    P ? DB FF
77CBh  ff                   FF7Ch:000Bh    P ? DB FF
77CCh  ff                   FF7Ch:000Ch    P ? DB FF
77CDh  ff                   FF7Ch:000Dh    P ? DB FF
77CEh  ff                   FF7Ch:000Eh    P ? DB FF
77CFh  ff                   FF7Ch:000Fh    P ? DB FF
77D0h  ff                   FF7Dh:0000h    P ? DB FF
77D1h  ff                   FF7Dh:0001h    P ? DB FF
77D2h  ff                   FF7Dh:0002h    P ? DB FF
77D3h  ff                   FF7Dh:0003h    P ? DB FF
77D4h  ff                   FF7Dh:0004h    P ? DB FF
77D5h  ff                   FF7Dh:0005h    P ? DB FF
77D6h  ff                   FF7Dh:0006h    P ? DB FF
77D7h  ff                   FF7Dh:0007h    P ? DB FF
77D8h  ff                   FF7Dh:0008h    P ? DB FF
77D9h  ff                   FF7Dh:0009h    P ? DB FF
77DAh  ff                   FF7Dh:000Ah    P ? DB FF
77DBh  ff                   FF7Dh:000Bh    P ? DB FF
77DCh  ff                   FF7Dh:000Ch    P ? DB FF
77DDh  ff                   FF7Dh:000Dh    P ? DB FF
77DEh  ff                   FF7Dh:000Eh    P ? DB FF
77DFh  ff                   FF7Dh:000Fh    P ? DB FF
77E0h  ff                   FF7Eh:0000h    P ? DB FF
77E1h  ff                   FF7Eh:0001h    P ? DB FF
77E2h  ff                   FF7Eh:0002h    P ? DB FF
77E3h  ff                   FF7Eh:0003h    P ? DB FF
77E4h  ff                   FF7Eh:0004h    P ? DB FF
77E5h  ff                   FF7Eh:0005h    P ? DB FF
77E6h  ff                   FF7Eh:0006h    P ? DB FF
77E7h  ff                   FF7Eh:0007h    P ? DB FF
77E8h  ff                   FF7Eh:0008h    P ? DB FF
77E9h  ff                   FF7Eh:0009h    P ? DB FF
77EAh  ff                   FF7Eh:000Ah    P ? DB FF
77EBh  ff                   FF7Eh:000Bh    P ? DB FF
77ECh  ff                   FF7Eh:000Ch    P ? DB FF
77EDh  ff                   FF7Eh:000Dh    P ? DB FF
77EEh  ff                   FF7Eh:000Eh    P ? DB FF
77EFh  ff                   FF7Eh:000Fh    P ? DB FF
77F0h  ff                   FF7Fh:0000h    P ? DB FF
77F1h  ff                   FF7Fh:0001h    P ? DB FF
77F2h  ff                   FF7Fh:0002h    P ? DB FF
77F3h  ff                   FF7Fh:0003h    P ? DB FF
77F4h  ff                   FF7Fh:0004h    P ? DB FF
77F5h  ff                   FF7Fh:0005h    P ? DB FF
77F6h  ff                   FF7Fh:0006h    P ? DB FF
77F7h  ff                   FF7Fh:0007h    P ? DB FF
77F8h  ff                   FF7Fh:0008h    P ? DB FF
77F9h  ff                   FF7Fh:0009h    P ? DB FF
77FAh  ff                   FF7Fh:000Ah    P ? DB FF
77FBh  ff                   FF7Fh:000Bh    P ? DB FF
77FCh  ff                   FF7Fh:000Ch    P ? DB FF
77FDh  ff                   FF7Fh:000Dh    P ? DB FF
77FEh  ff                   FF7Fh:000Eh    P ? DB FF
77FFh  ff                   FF7Fh:000Fh    P ? DB FF
7800h  ff                   FF80h:0000h    P ? DB FF
7801h  ff                   FF80h:0001h    P ? DB FF
7802h  ff                   FF80h:0002h    P ? DB FF
7803h  ff                   FF80h:0003h    P ? DB FF
7804h  ff                   FF80h:0004h    P ? DB FF
7805h  ff                   FF80h:0005h    P ? DB FF
7806h  ff                   FF80h:0006h    P ? DB FF
7807h  ff                   FF80h:0007h    P ? DB FF
7808h  ff                   FF80h:0008h    P ? DB FF
7809h  ff                   FF80h:0009h    P ? DB FF
780Ah  ff                   FF80h:000Ah    P ? DB FF
780Bh  ff                   FF80h:000Bh    P ? DB FF
780Ch  ff                   FF80h:000Ch    P ? DB FF
780Dh  ff                   FF80h:000Dh    P ? DB FF
780Eh  ff                   FF80h:000Eh    P ? DB FF
780Fh  ff                   FF80h:000Fh    P ? DB FF
7810h  ff                   FF81h:0000h    P ? DB FF
7811h  ff                   FF81h:0001h    P ? DB FF
7812h  ff                   FF81h:0002h    P ? DB FF
7813h  ff                   FF81h:0003h    P ? DB FF
7814h  ff                   FF81h:0004h    P ? DB FF
7815h  ff                   FF81h:0005h    P ? DB FF
7816h  ff                   FF81h:0006h    P ? DB FF
7817h  ff                   FF81h:0007h    P ? DB FF
7818h  ff                   FF81h:0008h    P ? DB FF
7819h  ff                   FF81h:0009h    P ? DB FF
781Ah  ff                   FF81h:000Ah    P ? DB FF
781Bh  ff                   FF81h:000Bh    P ? DB FF
781Ch  ff                   FF81h:000Ch    P ? DB FF
781Dh  ff                   FF81h:000Dh    P ? DB FF
781Eh  ff                   FF81h:000Eh    P ? DB FF
781Fh  ff                   FF81h:000Fh    P ? DB FF
7820h  ff                   FF82h:0000h    P ? DB FF
7821h  ff                   FF82h:0001h    P ? DB FF
7822h  ff                   FF82h:0002h    P ? DB FF
7823h  ff                   FF82h:0003h    P ? DB FF
7824h  ff                   FF82h:0004h    P ? DB FF
7825h  ff                   FF82h:0005h    P ? DB FF
7826h  ff                   FF82h:0006h    P ? DB FF
7827h  ff                   FF82h:0007h    P ? DB FF
7828h  ff                   FF82h:0008h    P ? DB FF
7829h  ff                   FF82h:0009h    P ? DB FF
782Ah  ff                   FF82h:000Ah    P ? DB FF
782Bh  ff                   FF82h:000Bh    P ? DB FF
782Ch  ff                   FF82h:000Ch    P ? DB FF
782Dh  ff                   FF82h:000Dh    P ? DB FF
782Eh  ff                   FF82h:000Eh    P ? DB FF
782Fh  ff                   FF82h:000Fh    P ? DB FF
7830h  ff                   FF83h:0000h    P ? DB FF
7831h  ff                   FF83h:0001h    P ? DB FF
7832h  ff                   FF83h:0002h    P ? DB FF
7833h  ff                   FF83h:0003h    P ? DB FF
7834h  ff                   FF83h:0004h    P ? DB FF
7835h  ff                   FF83h:0005h    P ? DB FF
7836h  ff                   FF83h:0006h    P ? DB FF
7837h  ff                   FF83h:0007h    P ? DB FF
7838h  ff                   FF83h:0008h    P ? DB FF
7839h  ff                   FF83h:0009h    P ? DB FF
783Ah  ff                   FF83h:000Ah    P ? DB FF
783Bh  ff                   FF83h:000Bh    P ? DB FF
783Ch  ff                   FF83h:000Ch    P ? DB FF
783Dh  ff                   FF83h:000Dh    P ? DB FF
783Eh  ff                   FF83h:000Eh    P ? DB FF
783Fh  ff                   FF83h:000Fh    P ? DB FF
7840h  ff                   FF84h:0000h    P ? DB FF
7841h  ff                   FF84h:0001h    P ? DB FF
7842h  ff                   FF84h:0002h    P ? DB FF
7843h  ff                   FF84h:0003h    P ? DB FF
7844h  ff                   FF84h:0004h    P ? DB FF
7845h  ff                   FF84h:0005h    P ? DB FF
7846h  ff                   FF84h:0006h    P ? DB FF
7847h  ff                   FF84h:0007h    P ? DB FF
7848h  ff                   FF84h:0008h    P ? DB FF
7849h  ff                   FF84h:0009h    P ? DB FF
784Ah  ff                   FF84h:000Ah    P ? DB FF
784Bh  ff                   FF84h:000Bh    P ? DB FF
784Ch  ff                   FF84h:000Ch    P ? DB FF
784Dh  ff                   FF84h:000Dh    P ? DB FF
784Eh  ff                   FF84h:000Eh    P ? DB FF
784Fh  ff                   FF84h:000Fh    P ? DB FF
7850h  ff                   FF85h:0000h    P ? DB FF
7851h  ff                   FF85h:0001h    P ? DB FF
7852h  ff                   FF85h:0002h    P ? DB FF
7853h  ff                   FF85h:0003h    P ? DB FF
7854h  ff                   FF85h:0004h    P ? DB FF
7855h  ff                   FF85h:0005h    P ? DB FF
7856h  ff                   FF85h:0006h    P ? DB FF
7857h  ff                   FF85h:0007h    P ? DB FF
7858h  ff                   FF85h:0008h    P ? DB FF
7859h  ff                   FF85h:0009h    P ? DB FF
785Ah  ff                   FF85h:000Ah    P ? DB FF
785Bh  ff                   FF85h:000Bh    P ? DB FF
785Ch  ff                   FF85h:000Ch    P ? DB FF
785Dh  ff                   FF85h:000Dh    P ? DB FF
785Eh  ff                   FF85h:000Eh    P ? DB FF
785Fh  ff                   FF85h:000Fh    P ? DB FF
7860h  ff                   FF86h:0000h    P ? DB FF
7861h  ff                   FF86h:0001h    P ? DB FF
7862h  ff                   FF86h:0002h    P ? DB FF
7863h  ff                   FF86h:0003h    P ? DB FF
7864h  ff                   FF86h:0004h    P ? DB FF
7865h  ff                   FF86h:0005h    P ? DB FF
7866h  ff                   FF86h:0006h    P ? DB FF
7867h  ff                   FF86h:0007h    P ? DB FF
7868h  ff                   FF86h:0008h    P ? DB FF
7869h  ff                   FF86h:0009h    P ? DB FF
786Ah  ff                   FF86h:000Ah    P ? DB FF
786Bh  ff                   FF86h:000Bh    P ? DB FF
786Ch  ff                   FF86h:000Ch    P ? DB FF
786Dh  ff                   FF86h:000Dh    P ? DB FF
786Eh  ff                   FF86h:000Eh    P ? DB FF
786Fh  ff                   FF86h:000Fh    P ? DB FF
7870h  ff                   FF87h:0000h    P ? DB FF
7871h  ff                   FF87h:0001h    P ? DB FF
7872h  ff                   FF87h:0002h    P ? DB FF
7873h  ff                   FF87h:0003h    P ? DB FF
7874h  ff                   FF87h:0004h    P ? DB FF
7875h  ff                   FF87h:0005h    P ? DB FF
7876h  ff                   FF87h:0006h    P ? DB FF
7877h  ff                   FF87h:0007h    P ? DB FF
7878h  ff                   FF87h:0008h    P ? DB FF
7879h  ff                   FF87h:0009h    P ? DB FF
787Ah  ff                   FF87h:000Ah    P ? DB FF
787Bh  ff                   FF87h:000Bh    P ? DB FF
787Ch  ff                   FF87h:000Ch    P ? DB FF
787Dh  ff                   FF87h:000Dh    P ? DB FF
787Eh  ff                   FF87h:000Eh    P ? DB FF
787Fh  ff                   FF87h:000Fh    P ? DB FF
7880h  ff                   FF88h:0000h    P ? DB FF
7881h  ff                   FF88h:0001h    P ? DB FF
7882h  ff                   FF88h:0002h    P ? DB FF
7883h  ff                   FF88h:0003h    P ? DB FF
7884h  ff                   FF88h:0004h    P ? DB FF
7885h  ff                   FF88h:0005h    P ? DB FF
7886h  ff                   FF88h:0006h    P ? DB FF
7887h  ff                   FF88h:0007h    P ? DB FF
7888h  ff                   FF88h:0008h    P ? DB FF
7889h  ff                   FF88h:0009h    P ? DB FF
788Ah  ff                   FF88h:000Ah    P ? DB FF
788Bh  ff                   FF88h:000Bh    P ? DB FF
788Ch  ff                   FF88h:000Ch    P ? DB FF
788Dh  ff                   FF88h:000Dh    P ? DB FF
788Eh  ff                   FF88h:000Eh    P ? DB FF
788Fh  ff                   FF88h:000Fh    P ? DB FF
7890h  ff                   FF89h:0000h    P ? DB FF
7891h  ff                   FF89h:0001h    P ? DB FF
7892h  ff                   FF89h:0002h    P ? DB FF
7893h  ff                   FF89h:0003h    P ? DB FF
7894h  ff                   FF89h:0004h    P ? DB FF
7895h  ff                   FF89h:0005h    P ? DB FF
7896h  ff                   FF89h:0006h    P ? DB FF
7897h  ff                   FF89h:0007h    P ? DB FF
7898h  ff                   FF89h:0008h    P ? DB FF
7899h  ff                   FF89h:0009h    P ? DB FF
789Ah  ff                   FF89h:000Ah    P ? DB FF
789Bh  ff                   FF89h:000Bh    P ? DB FF
789Ch  ff                   FF89h:000Ch    P ? DB FF
789Dh  ff                   FF89h:000Dh    P ? DB FF
789Eh  ff                   FF89h:000Eh    P ? DB FF
789Fh  ff                   FF89h:000Fh    P ? DB FF
78A0h  ff                   FF8Ah:0000h    P ? DB FF
78A1h  ff                   FF8Ah:0001h    P ? DB FF
78A2h  ff                   FF8Ah:0002h    P ? DB FF
78A3h  ff                   FF8Ah:0003h    P ? DB FF
78A4h  ff                   FF8Ah:0004h    P ? DB FF
78A5h  ff                   FF8Ah:0005h    P ? DB FF
78A6h  ff                   FF8Ah:0006h    P ? DB FF
78A7h  ff                   FF8Ah:0007h    P ? DB FF
78A8h  ff                   FF8Ah:0008h    P ? DB FF
78A9h  ff                   FF8Ah:0009h    P ? DB FF
78AAh  ff                   FF8Ah:000Ah    P ? DB FF
78ABh  ff                   FF8Ah:000Bh    P ? DB FF
78ACh  ff                   FF8Ah:000Ch    P ? DB FF
78ADh  ff                   FF8Ah:000Dh    P ? DB FF
78AEh  ff                   FF8Ah:000Eh    P ? DB FF
78AFh  ff                   FF8Ah:000Fh    P ? DB FF
78B0h  ff                   FF8Bh:0000h    P ? DB FF
78B1h  ff                   FF8Bh:0001h    P ? DB FF
78B2h  ff                   FF8Bh:0002h    P ? DB FF
78B3h  ff                   FF8Bh:0003h    P ? DB FF
78B4h  ff                   FF8Bh:0004h    P ? DB FF
78B5h  ff                   FF8Bh:0005h    P ? DB FF
78B6h  ff                   FF8Bh:0006h    P ? DB FF
78B7h  ff                   FF8Bh:0007h    P ? DB FF
78B8h  ff                   FF8Bh:0008h    P ? DB FF
78B9h  ff                   FF8Bh:0009h    P ? DB FF
78BAh  ff                   FF8Bh:000Ah    P ? DB FF
78BBh  ff                   FF8Bh:000Bh    P ? DB FF
78BCh  ff                   FF8Bh:000Ch    P ? DB FF
78BDh  ff                   FF8Bh:000Dh    P ? DB FF
78BEh  ff                   FF8Bh:000Eh    P ? DB FF
78BFh  ff                   FF8Bh:000Fh    P ? DB FF
78C0h  ff                   FF8Ch:0000h    P ? DB FF
78C1h  ff                   FF8Ch:0001h    P ? DB FF
78C2h  ff                   FF8Ch:0002h    P ? DB FF
78C3h  ff                   FF8Ch:0003h    P ? DB FF
78C4h  ff                   FF8Ch:0004h    P ? DB FF
78C5h  ff                   FF8Ch:0005h    P ? DB FF
78C6h  ff                   FF8Ch:0006h    P ? DB FF
78C7h  ff                   FF8Ch:0007h    P ? DB FF
78C8h  ff                   FF8Ch:0008h    P ? DB FF
78C9h  ff                   FF8Ch:0009h    P ? DB FF
78CAh  ff                   FF8Ch:000Ah    P ? DB FF
78CBh  ff                   FF8Ch:000Bh    P ? DB FF
78CCh  ff                   FF8Ch:000Ch    P ? DB FF
78CDh  ff                   FF8Ch:000Dh    P ? DB FF
78CEh  ff                   FF8Ch:000Eh    P ? DB FF
78CFh  ff                   FF8Ch:000Fh    P ? DB FF
78D0h  ff                   FF8Dh:0000h    P ? DB FF
78D1h  ff                   FF8Dh:0001h    P ? DB FF
78D2h  ff                   FF8Dh:0002h    P ? DB FF
78D3h  ff                   FF8Dh:0003h    P ? DB FF
78D4h  ff                   FF8Dh:0004h    P ? DB FF
78D5h  ff                   FF8Dh:0005h    P ? DB FF
78D6h  ff                   FF8Dh:0006h    P ? DB FF
78D7h  ff                   FF8Dh:0007h    P ? DB FF
78D8h  ff                   FF8Dh:0008h    P ? DB FF
78D9h  ff                   FF8Dh:0009h    P ? DB FF
78DAh  ff                   FF8Dh:000Ah    P ? DB FF
78DBh  ff                   FF8Dh:000Bh    P ? DB FF
78DCh  ff                   FF8Dh:000Ch    P ? DB FF
78DDh  ff                   FF8Dh:000Dh    P ? DB FF
78DEh  ff                   FF8Dh:000Eh    P ? DB FF
78DFh  ff                   FF8Dh:000Fh    P ? DB FF
78E0h  ff                   FF8Eh:0000h    P ? DB FF
78E1h  ff                   FF8Eh:0001h    P ? DB FF
78E2h  ff                   FF8Eh:0002h    P ? DB FF
78E3h  ff                   FF8Eh:0003h    P ? DB FF
78E4h  ff                   FF8Eh:0004h    P ? DB FF
78E5h  ff                   FF8Eh:0005h    P ? DB FF
78E6h  ff                   FF8Eh:0006h    P ? DB FF
78E7h  ff                   FF8Eh:0007h    P ? DB FF
78E8h  ff                   FF8Eh:0008h    P ? DB FF
78E9h  ff                   FF8Eh:0009h    P ? DB FF
78EAh  ff                   FF8Eh:000Ah    P ? DB FF
78EBh  ff                   FF8Eh:000Bh    P ? DB FF
78ECh  ff                   FF8Eh:000Ch    P ? DB FF
78EDh  ff                   FF8Eh:000Dh    P ? DB FF
78EEh  ff                   FF8Eh:000Eh    P ? DB FF
78EFh  ff                   FF8Eh:000Fh    P ? DB FF
78F0h  ff                   FF8Fh:0000h    P ? DB FF
78F1h  ff                   FF8Fh:0001h    P ? DB FF
78F2h  ff                   FF8Fh:0002h    P ? DB FF
78F3h  ff                   FF8Fh:0003h    P ? DB FF
78F4h  ff                   FF8Fh:0004h    P ? DB FF
78F5h  ff                   FF8Fh:0005h    P ? DB FF
78F6h  ff                   FF8Fh:0006h    P ? DB FF
78F7h  ff                   FF8Fh:0007h    P ? DB FF
78F8h  ff                   FF8Fh:0008h    P ? DB FF
78F9h  ff                   FF8Fh:0009h    P ? DB FF
78FAh  ff                   FF8Fh:000Ah    P ? DB FF
78FBh  ff                   FF8Fh:000Bh    P ? DB FF
78FCh  ff                   FF8Fh:000Ch    P ? DB FF
78FDh  ff                   FF8Fh:000Dh    P ? DB FF
78FEh  ff                   FF8Fh:000Eh    P ? DB FF
78FFh  ff                   FF8Fh:000Fh    P ? DB FF
7900h  ff                   FF90h:0000h    P ? DB FF
7901h  ff                   FF90h:0001h    P ? DB FF
7902h  ff                   FF90h:0002h    P ? DB FF
7903h  ff                   FF90h:0003h    P ? DB FF
7904h  ff                   FF90h:0004h    P ? DB FF
7905h  ff                   FF90h:0005h    P ? DB FF
7906h  ff                   FF90h:0006h    P ? DB FF
7907h  ff                   FF90h:0007h    P ? DB FF
7908h  ff                   FF90h:0008h    P ? DB FF
7909h  ff                   FF90h:0009h    P ? DB FF
790Ah  ff                   FF90h:000Ah    P ? DB FF
790Bh  ff                   FF90h:000Bh    P ? DB FF
790Ch  ff                   FF90h:000Ch    P ? DB FF
790Dh  ff                   FF90h:000Dh    P ? DB FF
790Eh  ff                   FF90h:000Eh    P ? DB FF
790Fh  ff                   FF90h:000Fh    P ? DB FF
7910h  ff                   FF91h:0000h    P ? DB FF
7911h  ff                   FF91h:0001h    P ? DB FF
7912h  ff                   FF91h:0002h    P ? DB FF
7913h  ff                   FF91h:0003h    P ? DB FF
7914h  ff                   FF91h:0004h    P ? DB FF
7915h  ff                   FF91h:0005h    P ? DB FF
7916h  ff                   FF91h:0006h    P ? DB FF
7917h  ff                   FF91h:0007h    P ? DB FF
7918h  ff                   FF91h:0008h    P ? DB FF
7919h  ff                   FF91h:0009h    P ? DB FF
791Ah  ff                   FF91h:000Ah    P ? DB FF
791Bh  ff                   FF91h:000Bh    P ? DB FF
791Ch  ff                   FF91h:000Ch    P ? DB FF
791Dh  ff                   FF91h:000Dh    P ? DB FF
791Eh  ff                   FF91h:000Eh    P ? DB FF
791Fh  ff                   FF91h:000Fh    P ? DB FF
7920h  ff                   FF92h:0000h    P ? DB FF
7921h  ff                   FF92h:0001h    P ? DB FF
7922h  ff                   FF92h:0002h    P ? DB FF
7923h  ff                   FF92h:0003h    P ? DB FF
7924h  ff                   FF92h:0004h    P ? DB FF
7925h  ff                   FF92h:0005h    P ? DB FF
7926h  ff                   FF92h:0006h    P ? DB FF
7927h  ff                   FF92h:0007h    P ? DB FF
7928h  ff                   FF92h:0008h    P ? DB FF
7929h  ff                   FF92h:0009h    P ? DB FF
792Ah  ff                   FF92h:000Ah    P ? DB FF
792Bh  ff                   FF92h:000Bh    P ? DB FF
792Ch  ff                   FF92h:000Ch    P ? DB FF
792Dh  ff                   FF92h:000Dh    P ? DB FF
792Eh  ff                   FF92h:000Eh    P ? DB FF
792Fh  ff                   FF92h:000Fh    P ? DB FF
7930h  ff                   FF93h:0000h    P ? DB FF
7931h  ff                   FF93h:0001h    P ? DB FF
7932h  ff                   FF93h:0002h    P ? DB FF
7933h  ff                   FF93h:0003h    P ? DB FF
7934h  ff                   FF93h:0004h    P ? DB FF
7935h  ff                   FF93h:0005h    P ? DB FF
7936h  ff                   FF93h:0006h    P ? DB FF
7937h  ff                   FF93h:0007h    P ? DB FF
7938h  ff                   FF93h:0008h    P ? DB FF
7939h  ff                   FF93h:0009h    P ? DB FF
793Ah  ff                   FF93h:000Ah    P ? DB FF
793Bh  ff                   FF93h:000Bh    P ? DB FF
793Ch  ff                   FF93h:000Ch    P ? DB FF
793Dh  ff                   FF93h:000Dh    P ? DB FF
793Eh  ff                   FF93h:000Eh    P ? DB FF
793Fh  ff                   FF93h:000Fh    P ? DB FF
7940h  ff                   FF94h:0000h    P ? DB FF
7941h  ff                   FF94h:0001h    P ? DB FF
7942h  ff                   FF94h:0002h    P ? DB FF
7943h  ff                   FF94h:0003h    P ? DB FF
7944h  ff                   FF94h:0004h    P ? DB FF
7945h  ff                   FF94h:0005h    P ? DB FF
7946h  ff                   FF94h:0006h    P ? DB FF
7947h  ff                   FF94h:0007h    P ? DB FF
7948h  ff                   FF94h:0008h    P ? DB FF
7949h  ff                   FF94h:0009h    P ? DB FF
794Ah  ff                   FF94h:000Ah    P ? DB FF
794Bh  ff                   FF94h:000Bh    P ? DB FF
794Ch  ff                   FF94h:000Ch    P ? DB FF
794Dh  ff                   FF94h:000Dh    P ? DB FF
794Eh  ff                   FF94h:000Eh    P ? DB FF
794Fh  ff                   FF94h:000Fh    P ? DB FF
7950h  ff                   FF95h:0000h    P ? DB FF
7951h  ff                   FF95h:0001h    P ? DB FF
7952h  ff                   FF95h:0002h    P ? DB FF
7953h  ff                   FF95h:0003h    P ? DB FF
7954h  ff                   FF95h:0004h    P ? DB FF
7955h  ff                   FF95h:0005h    P ? DB FF
7956h  ff                   FF95h:0006h    P ? DB FF
7957h  ff                   FF95h:0007h    P ? DB FF
7958h  ff                   FF95h:0008h    P ? DB FF
7959h  ff                   FF95h:0009h    P ? DB FF
795Ah  ff                   FF95h:000Ah    P ? DB FF
795Bh  ff                   FF95h:000Bh    P ? DB FF
795Ch  ff                   FF95h:000Ch    P ? DB FF
795Dh  ff                   FF95h:000Dh    P ? DB FF
795Eh  ff                   FF95h:000Eh    P ? DB FF
795Fh  ff                   FF95h:000Fh    P ? DB FF
7960h  ff                   FF96h:0000h    P ? DB FF
7961h  ff                   FF96h:0001h    P ? DB FF
7962h  ff                   FF96h:0002h    P ? DB FF
7963h  ff                   FF96h:0003h    P ? DB FF
7964h  ff                   FF96h:0004h    P ? DB FF
7965h  ff                   FF96h:0005h    P ? DB FF
7966h  ff                   FF96h:0006h    P ? DB FF
7967h  ff                   FF96h:0007h    P ? DB FF
7968h  ff                   FF96h:0008h    P ? DB FF
7969h  ff                   FF96h:0009h    P ? DB FF
796Ah  ff                   FF96h:000Ah    P ? DB FF
796Bh  ff                   FF96h:000Bh    P ? DB FF
796Ch  ff                   FF96h:000Ch    P ? DB FF
796Dh  ff                   FF96h:000Dh    P ? DB FF
796Eh  ff                   FF96h:000Eh    P ? DB FF
796Fh  ff                   FF96h:000Fh    P ? DB FF
7970h  ff                   FF97h:0000h    P ? DB FF
7971h  ff                   FF97h:0001h    P ? DB FF
7972h  ff                   FF97h:0002h    P ? DB FF
7973h  ff                   FF97h:0003h    P ? DB FF
7974h  ff                   FF97h:0004h    P ? DB FF
7975h  ff                   FF97h:0005h    P ? DB FF
7976h  ff                   FF97h:0006h    P ? DB FF
7977h  ff                   FF97h:0007h    P ? DB FF
7978h  ff                   FF97h:0008h    P ? DB FF
7979h  ff                   FF97h:0009h    P ? DB FF
797Ah  ff                   FF97h:000Ah    P ? DB FF
797Bh  ff                   FF97h:000Bh    P ? DB FF
797Ch  ff                   FF97h:000Ch    P ? DB FF
797Dh  ff                   FF97h:000Dh    P ? DB FF
797Eh  ff                   FF97h:000Eh    P ? DB FF
797Fh  ff                   FF97h:000Fh    P ? DB FF
7980h  ff                   FF98h:0000h    P ? DB FF
7981h  ff                   FF98h:0001h    P ? DB FF
7982h  ff                   FF98h:0002h    P ? DB FF
7983h  ff                   FF98h:0003h    P ? DB FF
7984h  ff                   FF98h:0004h    P ? DB FF
7985h  ff                   FF98h:0005h    P ? DB FF
7986h  ff                   FF98h:0006h    P ? DB FF
7987h  ff                   FF98h:0007h    P ? DB FF
7988h  ff                   FF98h:0008h    P ? DB FF
7989h  ff                   FF98h:0009h    P ? DB FF
798Ah  ff                   FF98h:000Ah    P ? DB FF
798Bh  ff                   FF98h:000Bh    P ? DB FF
798Ch  ff                   FF98h:000Ch    P ? DB FF
798Dh  ff                   FF98h:000Dh    P ? DB FF
798Eh  ff                   FF98h:000Eh    P ? DB FF
798Fh  ff                   FF98h:000Fh    P ? DB FF
7990h  ff                   FF99h:0000h    P ? DB FF
7991h  ff                   FF99h:0001h    P ? DB FF
7992h  ff                   FF99h:0002h    P ? DB FF
7993h  ff                   FF99h:0003h    P ? DB FF
7994h  ff                   FF99h:0004h    P ? DB FF
7995h  ff                   FF99h:0005h    P ? DB FF
7996h  ff                   FF99h:0006h    P ? DB FF
7997h  ff                   FF99h:0007h    P ? DB FF
7998h  ff                   FF99h:0008h    P ? DB FF
7999h  ff                   FF99h:0009h    P ? DB FF
799Ah  ff                   FF99h:000Ah    P ? DB FF
799Bh  ff                   FF99h:000Bh    P ? DB FF
799Ch  ff                   FF99h:000Ch    P ? DB FF
799Dh  ff                   FF99h:000Dh    P ? DB FF
799Eh  ff                   FF99h:000Eh    P ? DB FF
799Fh  ff                   FF99h:000Fh    P ? DB FF
79A0h  ff                   FF9Ah:0000h    P ? DB FF
79A1h  ff                   FF9Ah:0001h    P ? DB FF
79A2h  ff                   FF9Ah:0002h    P ? DB FF
79A3h  ff                   FF9Ah:0003h    P ? DB FF
79A4h  ff                   FF9Ah:0004h    P ? DB FF
79A5h  ff                   FF9Ah:0005h    P ? DB FF
79A6h  ff                   FF9Ah:0006h    P ? DB FF
79A7h  ff                   FF9Ah:0007h    P ? DB FF
79A8h  ff                   FF9Ah:0008h    P ? DB FF
79A9h  ff                   FF9Ah:0009h    P ? DB FF
79AAh  ff                   FF9Ah:000Ah    P ? DB FF
79ABh  ff                   FF9Ah:000Bh    P ? DB FF
79ACh  ff                   FF9Ah:000Ch    P ? DB FF
79ADh  ff                   FF9Ah:000Dh    P ? DB FF
79AEh  ff                   FF9Ah:000Eh    P ? DB FF
79AFh  ff                   FF9Ah:000Fh    P ? DB FF
79B0h  ff                   FF9Bh:0000h    P ? DB FF
79B1h  ff                   FF9Bh:0001h    P ? DB FF
79B2h  ff                   FF9Bh:0002h    P ? DB FF
79B3h  ff                   FF9Bh:0003h    P ? DB FF
79B4h  ff                   FF9Bh:0004h    P ? DB FF
79B5h  ff                   FF9Bh:0005h    P ? DB FF
79B6h  ff                   FF9Bh:0006h    P ? DB FF
79B7h  ff                   FF9Bh:0007h    P ? DB FF
79B8h  ff                   FF9Bh:0008h    P ? DB FF
79B9h  ff                   FF9Bh:0009h    P ? DB FF
79BAh  ff                   FF9Bh:000Ah    P ? DB FF
79BBh  ff                   FF9Bh:000Bh    P ? DB FF
79BCh  ff                   FF9Bh:000Ch    P ? DB FF
79BDh  ff                   FF9Bh:000Dh    P ? DB FF
79BEh  ff                   FF9Bh:000Eh    P ? DB FF
79BFh  ff                   FF9Bh:000Fh    P ? DB FF
79C0h  ff                   FF9Ch:0000h    P ? DB FF
79C1h  ff                   FF9Ch:0001h    P ? DB FF
79C2h  ff                   FF9Ch:0002h    P ? DB FF
79C3h  ff                   FF9Ch:0003h    P ? DB FF
79C4h  ff                   FF9Ch:0004h    P ? DB FF
79C5h  ff                   FF9Ch:0005h    P ? DB FF
79C6h  ff                   FF9Ch:0006h    P ? DB FF
79C7h  ff                   FF9Ch:0007h    P ? DB FF
79C8h  ff                   FF9Ch:0008h    P ? DB FF
79C9h  ff                   FF9Ch:0009h    P ? DB FF
79CAh  ff                   FF9Ch:000Ah    P ? DB FF
79CBh  ff                   FF9Ch:000Bh    P ? DB FF
79CCh  ff                   FF9Ch:000Ch    P ? DB FF
79CDh  ff                   FF9Ch:000Dh    P ? DB FF
79CEh  ff                   FF9Ch:000Eh    P ? DB FF
79CFh  ff                   FF9Ch:000Fh    P ? DB FF
79D0h  ff                   FF9Dh:0000h    P ? DB FF
79D1h  ff                   FF9Dh:0001h    P ? DB FF
79D2h  ff                   FF9Dh:0002h    P ? DB FF
79D3h  ff                   FF9Dh:0003h    P ? DB FF
79D4h  ff                   FF9Dh:0004h    P ? DB FF
79D5h  ff                   FF9Dh:0005h    P ? DB FF
79D6h  ff                   FF9Dh:0006h    P ? DB FF
79D7h  ff                   FF9Dh:0007h    P ? DB FF
79D8h  ff                   FF9Dh:0008h    P ? DB FF
79D9h  ff                   FF9Dh:0009h    P ? DB FF
79DAh  ff                   FF9Dh:000Ah    P ? DB FF
79DBh  ff                   FF9Dh:000Bh    P ? DB FF
79DCh  ff                   FF9Dh:000Ch    P ? DB FF
79DDh  ff                   FF9Dh:000Dh    P ? DB FF
79DEh  ff                   FF9Dh:000Eh    P ? DB FF
79DFh  ff                   FF9Dh:000Fh    P ? DB FF
79E0h  ff                   FF9Eh:0000h    P ? DB FF
79E1h  ff                   FF9Eh:0001h    P ? DB FF
79E2h  ff                   FF9Eh:0002h    P ? DB FF
79E3h  ff                   FF9Eh:0003h    P ? DB FF
79E4h  ff                   FF9Eh:0004h    P ? DB FF
79E5h  ff                   FF9Eh:0005h    P ? DB FF
79E6h  ff                   FF9Eh:0006h    P ? DB FF
79E7h  ff                   FF9Eh:0007h    P ? DB FF
79E8h  ff                   FF9Eh:0008h    P ? DB FF
79E9h  ff                   FF9Eh:0009h    P ? DB FF
79EAh  ff                   FF9Eh:000Ah    P ? DB FF
79EBh  ff                   FF9Eh:000Bh    P ? DB FF
79ECh  ff                   FF9Eh:000Ch    P ? DB FF
79EDh  ff                   FF9Eh:000Dh    P ? DB FF
79EEh  ff                   FF9Eh:000Eh    P ? DB FF
79EFh  ff                   FF9Eh:000Fh    P ? DB FF
79F0h  ff                   FF9Fh:0000h    P ? DB FF
79F1h  ff                   FF9Fh:0001h    P ? DB FF
79F2h  ff                   FF9Fh:0002h    P ? DB FF
79F3h  ff                   FF9Fh:0003h    P ? DB FF
79F4h  ff                   FF9Fh:0004h    P ? DB FF
79F5h  ff                   FF9Fh:0005h    P ? DB FF
79F6h  ff                   FF9Fh:0006h    P ? DB FF
79F7h  ff                   FF9Fh:0007h    P ? DB FF
79F8h  ff                   FF9Fh:0008h    P ? DB FF
79F9h  ff                   FF9Fh:0009h    P ? DB FF
79FAh  ff                   FF9Fh:000Ah    P ? DB FF
79FBh  ff                   FF9Fh:000Bh    P ? DB FF
79FCh  ff                   FF9Fh:000Ch    P ? DB FF
79FDh  ff                   FF9Fh:000Dh    P ? DB FF
79FEh  ff                   FF9Fh:000Eh    P ? DB FF
79FFh  ff                   FF9Fh:000Fh    P ? DB FF
7A00h  ff                   FFA0h:0000h    P ? DB FF
7A01h  ff                   FFA0h:0001h    P ? DB FF
7A02h  ff                   FFA0h:0002h    P ? DB FF
7A03h  ff                   FFA0h:0003h    P ? DB FF
7A04h  ff                   FFA0h:0004h    P ? DB FF
7A05h  ff                   FFA0h:0005h    P ? DB FF
7A06h  ff                   FFA0h:0006h    P ? DB FF
7A07h  ff                   FFA0h:0007h    P ? DB FF
7A08h  ff                   FFA0h:0008h    P ? DB FF
7A09h  ff                   FFA0h:0009h    P ? DB FF
7A0Ah  ff                   FFA0h:000Ah    P ? DB FF
7A0Bh  ff                   FFA0h:000Bh    P ? DB FF
7A0Ch  ff                   FFA0h:000Ch    P ? DB FF
7A0Dh  ff                   FFA0h:000Dh    P ? DB FF
7A0Eh  ff                   FFA0h:000Eh    P ? DB FF
7A0Fh  ff                   FFA0h:000Fh    P ? DB FF
7A10h  ff                   FFA1h:0000h    P ? DB FF
7A11h  ff                   FFA1h:0001h    P ? DB FF
7A12h  ff                   FFA1h:0002h    P ? DB FF
7A13h  ff                   FFA1h:0003h    P ? DB FF
7A14h  ff                   FFA1h:0004h    P ? DB FF
7A15h  ff                   FFA1h:0005h    P ? DB FF
7A16h  ff                   FFA1h:0006h    P ? DB FF
7A17h  ff                   FFA1h:0007h    P ? DB FF
7A18h  ff                   FFA1h:0008h    P ? DB FF
7A19h  ff                   FFA1h:0009h    P ? DB FF
7A1Ah  ff                   FFA1h:000Ah    P ? DB FF
7A1Bh  ff                   FFA1h:000Bh    P ? DB FF
7A1Ch  ff                   FFA1h:000Ch    P ? DB FF
7A1Dh  ff                   FFA1h:000Dh    P ? DB FF
7A1Eh  ff                   FFA1h:000Eh    P ? DB FF
7A1Fh  ff                   FFA1h:000Fh    P ? DB FF
7A20h  ff                   FFA2h:0000h    P ? DB FF
7A21h  ff                   FFA2h:0001h    P ? DB FF
7A22h  ff                   FFA2h:0002h    P ? DB FF
7A23h  ff                   FFA2h:0003h    P ? DB FF
7A24h  ff                   FFA2h:0004h    P ? DB FF
7A25h  ff                   FFA2h:0005h    P ? DB FF
7A26h  ff                   FFA2h:0006h    P ? DB FF
7A27h  ff                   FFA2h:0007h    P ? DB FF
7A28h  ff                   FFA2h:0008h    P ? DB FF
7A29h  ff                   FFA2h:0009h    P ? DB FF
7A2Ah  ff                   FFA2h:000Ah    P ? DB FF
7A2Bh  ff                   FFA2h:000Bh    P ? DB FF
7A2Ch  ff                   FFA2h:000Ch    P ? DB FF
7A2Dh  ff                   FFA2h:000Dh    P ? DB FF
7A2Eh  ff                   FFA2h:000Eh    P ? DB FF
7A2Fh  ff                   FFA2h:000Fh    P ? DB FF
7A30h  ff                   FFA3h:0000h    P ? DB FF
7A31h  ff                   FFA3h:0001h    P ? DB FF
7A32h  ff                   FFA3h:0002h    P ? DB FF
7A33h  ff                   FFA3h:0003h    P ? DB FF
7A34h  ff                   FFA3h:0004h    P ? DB FF
7A35h  ff                   FFA3h:0005h    P ? DB FF
7A36h  ff                   FFA3h:0006h    P ? DB FF
7A37h  ff                   FFA3h:0007h    P ? DB FF
7A38h  ff                   FFA3h:0008h    P ? DB FF
7A39h  ff                   FFA3h:0009h    P ? DB FF
7A3Ah  ff                   FFA3h:000Ah    P ? DB FF
7A3Bh  ff                   FFA3h:000Bh    P ? DB FF
7A3Ch  ff                   FFA3h:000Ch    P ? DB FF
7A3Dh  ff                   FFA3h:000Dh    P ? DB FF
7A3Eh  ff                   FFA3h:000Eh    P ? DB FF
7A3Fh  ff                   FFA3h:000Fh    P ? DB FF
7A40h  ff                   FFA4h:0000h    P ? DB FF
7A41h  ff                   FFA4h:0001h    P ? DB FF
7A42h  ff                   FFA4h:0002h    P ? DB FF
7A43h  ff                   FFA4h:0003h    P ? DB FF
7A44h  ff                   FFA4h:0004h    P ? DB FF
7A45h  ff                   FFA4h:0005h    P ? DB FF
7A46h  ff                   FFA4h:0006h    P ? DB FF
7A47h  ff                   FFA4h:0007h    P ? DB FF
7A48h  ff                   FFA4h:0008h    P ? DB FF
7A49h  ff                   FFA4h:0009h    P ? DB FF
7A4Ah  ff                   FFA4h:000Ah    P ? DB FF
7A4Bh  ff                   FFA4h:000Bh    P ? DB FF
7A4Ch  ff                   FFA4h:000Ch    P ? DB FF
7A4Dh  ff                   FFA4h:000Dh    P ? DB FF
7A4Eh  ff                   FFA4h:000Eh    P ? DB FF
7A4Fh  ff                   FFA4h:000Fh    P ? DB FF
7A50h  ff                   FFA5h:0000h    P ? DB FF
7A51h  ff                   FFA5h:0001h    P ? DB FF
7A52h  ff                   FFA5h:0002h    P ? DB FF
7A53h  ff                   FFA5h:0003h    P ? DB FF
7A54h  ff                   FFA5h:0004h    P ? DB FF
7A55h  ff                   FFA5h:0005h    P ? DB FF
7A56h  ff                   FFA5h:0006h    P ? DB FF
7A57h  ff                   FFA5h:0007h    P ? DB FF
7A58h  ff                   FFA5h:0008h    P ? DB FF
7A59h  ff                   FFA5h:0009h    P ? DB FF
7A5Ah  ff                   FFA5h:000Ah    P ? DB FF
7A5Bh  ff                   FFA5h:000Bh    P ? DB FF
7A5Ch  ff                   FFA5h:000Ch    P ? DB FF
7A5Dh  ff                   FFA5h:000Dh    P ? DB FF
7A5Eh  ff                   FFA5h:000Eh    P ? DB FF
7A5Fh  ff                   FFA5h:000Fh    P ? DB FF
7A60h  ff                   FFA6h:0000h    P ? DB FF
7A61h  ff                   FFA6h:0001h    P ? DB FF
7A62h  ff                   FFA6h:0002h    P ? DB FF
7A63h  ff                   FFA6h:0003h    P ? DB FF
7A64h  ff                   FFA6h:0004h    P ? DB FF
7A65h  ff                   FFA6h:0005h    P ? DB FF
7A66h  ff                   FFA6h:0006h    P ? DB FF
7A67h  ff                   FFA6h:0007h    P ? DB FF
7A68h  ff                   FFA6h:0008h    P ? DB FF
7A69h  ff                   FFA6h:0009h    P ? DB FF
7A6Ah  ff                   FFA6h:000Ah    P ? DB FF
7A6Bh  ff                   FFA6h:000Bh    P ? DB FF
7A6Ch  ff                   FFA6h:000Ch    P ? DB FF
7A6Dh  ff                   FFA6h:000Dh    P ? DB FF
7A6Eh  ff                   FFA6h:000Eh    P ? DB FF
7A6Fh  ff                   FFA6h:000Fh    P ? DB FF
7A70h  ff                   FFA7h:0000h    P ? DB FF
7A71h  ff                   FFA7h:0001h    P ? DB FF
7A72h  ff                   FFA7h:0002h    P ? DB FF
7A73h  ff                   FFA7h:0003h    P ? DB FF
7A74h  ff                   FFA7h:0004h    P ? DB FF
7A75h  ff                   FFA7h:0005h    P ? DB FF
7A76h  ff                   FFA7h:0006h    P ? DB FF
7A77h  ff                   FFA7h:0007h    P ? DB FF
7A78h  ff                   FFA7h:0008h    P ? DB FF
7A79h  ff                   FFA7h:0009h    P ? DB FF
7A7Ah  ff                   FFA7h:000Ah    P ? DB FF
7A7Bh  ff                   FFA7h:000Bh    P ? DB FF
7A7Ch  ff                   FFA7h:000Ch    P ? DB FF
7A7Dh  ff                   FFA7h:000Dh    P ? DB FF
7A7Eh  ff                   FFA7h:000Eh    P ? DB FF
7A7Fh  ff                   FFA7h:000Fh    P ? DB FF
7A80h  ff                   FFA8h:0000h    P ? DB FF
7A81h  ff                   FFA8h:0001h    P ? DB FF
7A82h  ff                   FFA8h:0002h    P ? DB FF
7A83h  ff                   FFA8h:0003h    P ? DB FF
7A84h  ff                   FFA8h:0004h    P ? DB FF
7A85h  ff                   FFA8h:0005h    P ? DB FF
7A86h  ff                   FFA8h:0006h    P ? DB FF
7A87h  ff                   FFA8h:0007h    P ? DB FF
7A88h  ff                   FFA8h:0008h    P ? DB FF
7A89h  ff                   FFA8h:0009h    P ? DB FF
7A8Ah  ff                   FFA8h:000Ah    P ? DB FF
7A8Bh  ff                   FFA8h:000Bh    P ? DB FF
7A8Ch  ff                   FFA8h:000Ch    P ? DB FF
7A8Dh  ff                   FFA8h:000Dh    P ? DB FF
7A8Eh  ff                   FFA8h:000Eh    P ? DB FF
7A8Fh  ff                   FFA8h:000Fh    P ? DB FF
7A90h  ff                   FFA9h:0000h    P ? DB FF
7A91h  ff                   FFA9h:0001h    P ? DB FF
7A92h  ff                   FFA9h:0002h    P ? DB FF
7A93h  ff                   FFA9h:0003h    P ? DB FF
7A94h  ff                   FFA9h:0004h    P ? DB FF
7A95h  ff                   FFA9h:0005h    P ? DB FF
7A96h  ff                   FFA9h:0006h    P ? DB FF
7A97h  ff                   FFA9h:0007h    P ? DB FF
7A98h  ff                   FFA9h:0008h    P ? DB FF
7A99h  ff                   FFA9h:0009h    P ? DB FF
7A9Ah  ff                   FFA9h:000Ah    P ? DB FF
7A9Bh  ff                   FFA9h:000Bh    P ? DB FF
7A9Ch  ff                   FFA9h:000Ch    P ? DB FF
7A9Dh  ff                   FFA9h:000Dh    P ? DB FF
7A9Eh  ff                   FFA9h:000Eh    P ? DB FF
7A9Fh  ff                   FFA9h:000Fh    P ? DB FF
7AA0h  ff                   FFAAh:0000h    P ? DB FF
7AA1h  ff                   FFAAh:0001h    P ? DB FF
7AA2h  ff                   FFAAh:0002h    P ? DB FF
7AA3h  ff                   FFAAh:0003h    P ? DB FF
7AA4h  ff                   FFAAh:0004h    P ? DB FF
7AA5h  ff                   FFAAh:0005h    P ? DB FF
7AA6h  ff                   FFAAh:0006h    P ? DB FF
7AA7h  ff                   FFAAh:0007h    P ? DB FF
7AA8h  ff                   FFAAh:0008h    P ? DB FF
7AA9h  ff                   FFAAh:0009h    P ? DB FF
7AAAh  ff                   FFAAh:000Ah    P ? DB FF
7AABh  ff                   FFAAh:000Bh    P ? DB FF
7AACh  ff                   FFAAh:000Ch    P ? DB FF
7AADh  ff                   FFAAh:000Dh    P ? DB FF
7AAEh  ff                   FFAAh:000Eh    P ? DB FF
7AAFh  ff                   FFAAh:000Fh    P ? DB FF
7AB0h  ff                   FFABh:0000h    P ? DB FF
7AB1h  ff                   FFABh:0001h    P ? DB FF
7AB2h  ff                   FFABh:0002h    P ? DB FF
7AB3h  ff                   FFABh:0003h    P ? DB FF
7AB4h  ff                   FFABh:0004h    P ? DB FF
7AB5h  ff                   FFABh:0005h    P ? DB FF
7AB6h  ff                   FFABh:0006h    P ? DB FF
7AB7h  ff                   FFABh:0007h    P ? DB FF
7AB8h  ff                   FFABh:0008h    P ? DB FF
7AB9h  ff                   FFABh:0009h    P ? DB FF
7ABAh  ff                   FFABh:000Ah    P ? DB FF
7ABBh  ff                   FFABh:000Bh    P ? DB FF
7ABCh  ff                   FFABh:000Ch    P ? DB FF
7ABDh  ff                   FFABh:000Dh    P ? DB FF
7ABEh  ff                   FFABh:000Eh    P ? DB FF
7ABFh  ff                   FFABh:000Fh    P ? DB FF
7AC0h  ff                   FFACh:0000h    P ? DB FF
7AC1h  ff                   FFACh:0001h    P ? DB FF
7AC2h  ff                   FFACh:0002h    P ? DB FF
7AC3h  ff                   FFACh:0003h    P ? DB FF
7AC4h  ff                   FFACh:0004h    P ? DB FF
7AC5h  ff                   FFACh:0005h    P ? DB FF
7AC6h  ff                   FFACh:0006h    P ? DB FF
7AC7h  ff                   FFACh:0007h    P ? DB FF
7AC8h  ff                   FFACh:0008h    P ? DB FF
7AC9h  ff                   FFACh:0009h    P ? DB FF
7ACAh  ff                   FFACh:000Ah    P ? DB FF
7ACBh  ff                   FFACh:000Bh    P ? DB FF
7ACCh  ff                   FFACh:000Ch    P ? DB FF
7ACDh  ff                   FFACh:000Dh    P ? DB FF
7ACEh  ff                   FFACh:000Eh    P ? DB FF
7ACFh  ff                   FFACh:000Fh    P ? DB FF
7AD0h  ff                   FFADh:0000h    P ? DB FF
7AD1h  ff                   FFADh:0001h    P ? DB FF
7AD2h  ff                   FFADh:0002h    P ? DB FF
7AD3h  ff                   FFADh:0003h    P ? DB FF
7AD4h  ff                   FFADh:0004h    P ? DB FF
7AD5h  ff                   FFADh:0005h    P ? DB FF
7AD6h  ff                   FFADh:0006h    P ? DB FF
7AD7h  ff                   FFADh:0007h    P ? DB FF
7AD8h  ff                   FFADh:0008h    P ? DB FF
7AD9h  ff                   FFADh:0009h    P ? DB FF
7ADAh  ff                   FFADh:000Ah    P ? DB FF
7ADBh  ff                   FFADh:000Bh    P ? DB FF
7ADCh  ff                   FFADh:000Ch    P ? DB FF
7ADDh  ff                   FFADh:000Dh    P ? DB FF
7ADEh  ff                   FFADh:000Eh    P ? DB FF
7ADFh  ff                   FFADh:000Fh    P ? DB FF
7AE0h  ff                   FFAEh:0000h    P ? DB FF
7AE1h  ff                   FFAEh:0001h    P ? DB FF
7AE2h  ff                   FFAEh:0002h    P ? DB FF
7AE3h  ff                   FFAEh:0003h    P ? DB FF
7AE4h  ff                   FFAEh:0004h    P ? DB FF
7AE5h  ff                   FFAEh:0005h    P ? DB FF
7AE6h  ff                   FFAEh:0006h    P ? DB FF
7AE7h  ff                   FFAEh:0007h    P ? DB FF
7AE8h  ff                   FFAEh:0008h    P ? DB FF
7AE9h  ff                   FFAEh:0009h    P ? DB FF
7AEAh  ff                   FFAEh:000Ah    P ? DB FF
7AEBh  ff                   FFAEh:000Bh    P ? DB FF
7AECh  ff                   FFAEh:000Ch    P ? DB FF
7AEDh  ff                   FFAEh:000Dh    P ? DB FF
7AEEh  ff                   FFAEh:000Eh    P ? DB FF
7AEFh  ff                   FFAEh:000Fh    P ? DB FF
7AF0h  ff                   FFAFh:0000h    P ? DB FF
7AF1h  ff                   FFAFh:0001h    P ? DB FF
7AF2h  ff                   FFAFh:0002h    P ? DB FF
7AF3h  ff                   FFAFh:0003h    P ? DB FF
7AF4h  ff                   FFAFh:0004h    P ? DB FF
7AF5h  ff                   FFAFh:0005h    P ? DB FF
7AF6h  ff                   FFAFh:0006h    P ? DB FF
7AF7h  ff                   FFAFh:0007h    P ? DB FF
7AF8h  ff                   FFAFh:0008h    P ? DB FF
7AF9h  ff                   FFAFh:0009h    P ? DB FF
7AFAh  ff                   FFAFh:000Ah    P ? DB FF
7AFBh  ff                   FFAFh:000Bh    P ? DB FF
7AFCh  ff                   FFAFh:000Ch    P ? DB FF
7AFDh  ff                   FFAFh:000Dh    P ? DB FF
7AFEh  ff                   FFAFh:000Eh    P ? DB FF
7AFFh  ff                   FFAFh:000Fh    P ? DB FF
7B00h  ff                   FFB0h:0000h    P ? DB FF
7B01h  ff                   FFB0h:0001h    P ? DB FF
7B02h  ff                   FFB0h:0002h    P ? DB FF
7B03h  ff                   FFB0h:0003h    P ? DB FF
7B04h  ff                   FFB0h:0004h    P ? DB FF
7B05h  ff                   FFB0h:0005h    P ? DB FF
7B06h  ff                   FFB0h:0006h    P ? DB FF
7B07h  ff                   FFB0h:0007h    P ? DB FF
7B08h  ff                   FFB0h:0008h    P ? DB FF
7B09h  ff                   FFB0h:0009h    P ? DB FF
7B0Ah  ff                   FFB0h:000Ah    P ? DB FF
7B0Bh  ff                   FFB0h:000Bh    P ? DB FF
7B0Ch  ff                   FFB0h:000Ch    P ? DB FF
7B0Dh  ff                   FFB0h:000Dh    P ? DB FF
7B0Eh  ff                   FFB0h:000Eh    P ? DB FF
7B0Fh  ff                   FFB0h:000Fh    P ? DB FF
7B10h  ff                   FFB1h:0000h    P ? DB FF
7B11h  ff                   FFB1h:0001h    P ? DB FF
7B12h  ff                   FFB1h:0002h    P ? DB FF
7B13h  ff                   FFB1h:0003h    P ? DB FF
7B14h  ff                   FFB1h:0004h    P ? DB FF
7B15h  ff                   FFB1h:0005h    P ? DB FF
7B16h  ff                   FFB1h:0006h    P ? DB FF
7B17h  ff                   FFB1h:0007h    P ? DB FF
7B18h  ff                   FFB1h:0008h    P ? DB FF
7B19h  ff                   FFB1h:0009h    P ? DB FF
7B1Ah  ff                   FFB1h:000Ah    P ? DB FF
7B1Bh  ff                   FFB1h:000Bh    P ? DB FF
7B1Ch  ff                   FFB1h:000Ch    P ? DB FF
7B1Dh  ff                   FFB1h:000Dh    P ? DB FF
7B1Eh  ff                   FFB1h:000Eh    P ? DB FF
7B1Fh  ff                   FFB1h:000Fh    P ? DB FF
7B20h  ff                   FFB2h:0000h    P ? DB FF
7B21h  ff                   FFB2h:0001h    P ? DB FF
7B22h  ff                   FFB2h:0002h    P ? DB FF
7B23h  ff                   FFB2h:0003h    P ? DB FF
7B24h  ff                   FFB2h:0004h    P ? DB FF
7B25h  ff                   FFB2h:0005h    P ? DB FF
7B26h  ff                   FFB2h:0006h    P ? DB FF
7B27h  ff                   FFB2h:0007h    P ? DB FF
7B28h  ff                   FFB2h:0008h    P ? DB FF
7B29h  ff                   FFB2h:0009h    P ? DB FF
7B2Ah  ff                   FFB2h:000Ah    P ? DB FF
7B2Bh  ff                   FFB2h:000Bh    P ? DB FF
7B2Ch  ff                   FFB2h:000Ch    P ? DB FF
7B2Dh  ff                   FFB2h:000Dh    P ? DB FF
7B2Eh  ff                   FFB2h:000Eh    P ? DB FF
7B2Fh  ff                   FFB2h:000Fh    P ? DB FF
7B30h  ff                   FFB3h:0000h    P ? DB FF
7B31h  ff                   FFB3h:0001h    P ? DB FF
7B32h  ff                   FFB3h:0002h    P ? DB FF
7B33h  ff                   FFB3h:0003h    P ? DB FF
7B34h  ff                   FFB3h:0004h    P ? DB FF
7B35h  ff                   FFB3h:0005h    P ? DB FF
7B36h  ff                   FFB3h:0006h    P ? DB FF
7B37h  ff                   FFB3h:0007h    P ? DB FF
7B38h  ff                   FFB3h:0008h    P ? DB FF
7B39h  ff                   FFB3h:0009h    P ? DB FF
7B3Ah  ff                   FFB3h:000Ah    P ? DB FF
7B3Bh  ff                   FFB3h:000Bh    P ? DB FF
7B3Ch  ff                   FFB3h:000Ch    P ? DB FF
7B3Dh  ff                   FFB3h:000Dh    P ? DB FF
7B3Eh  ff                   FFB3h:000Eh    P ? DB FF
7B3Fh  ff                   FFB3h:000Fh    P ? DB FF
7B40h  ff                   FFB4h:0000h    P ? DB FF
7B41h  ff                   FFB4h:0001h    P ? DB FF
7B42h  ff                   FFB4h:0002h    P ? DB FF
7B43h  ff                   FFB4h:0003h    P ? DB FF
7B44h  ff                   FFB4h:0004h    P ? DB FF
7B45h  ff                   FFB4h:0005h    P ? DB FF
7B46h  ff                   FFB4h:0006h    P ? DB FF
7B47h  ff                   FFB4h:0007h    P ? DB FF
7B48h  ff                   FFB4h:0008h    P ? DB FF
7B49h  ff                   FFB4h:0009h    P ? DB FF
7B4Ah  ff                   FFB4h:000Ah    P ? DB FF
7B4Bh  ff                   FFB4h:000Bh    P ? DB FF
7B4Ch  ff                   FFB4h:000Ch    P ? DB FF
7B4Dh  ff                   FFB4h:000Dh    P ? DB FF
7B4Eh  ff                   FFB4h:000Eh    P ? DB FF
7B4Fh  ff                   FFB4h:000Fh    P ? DB FF
7B50h  ff                   FFB5h:0000h    P ? DB FF
7B51h  ff                   FFB5h:0001h    P ? DB FF
7B52h  ff                   FFB5h:0002h    P ? DB FF
7B53h  ff                   FFB5h:0003h    P ? DB FF
7B54h  ff                   FFB5h:0004h    P ? DB FF
7B55h  ff                   FFB5h:0005h    P ? DB FF
7B56h  ff                   FFB5h:0006h    P ? DB FF
7B57h  ff                   FFB5h:0007h    P ? DB FF
7B58h  ff                   FFB5h:0008h    P ? DB FF
7B59h  ff                   FFB5h:0009h    P ? DB FF
7B5Ah  ff                   FFB5h:000Ah    P ? DB FF
7B5Bh  ff                   FFB5h:000Bh    P ? DB FF
7B5Ch  ff                   FFB5h:000Ch    P ? DB FF
7B5Dh  ff                   FFB5h:000Dh    P ? DB FF
7B5Eh  ff                   FFB5h:000Eh    P ? DB FF
7B5Fh  ff                   FFB5h:000Fh    P ? DB FF
7B60h  ff                   FFB6h:0000h    P ? DB FF
7B61h  ff                   FFB6h:0001h    P ? DB FF
7B62h  ff                   FFB6h:0002h    P ? DB FF
7B63h  ff                   FFB6h:0003h    P ? DB FF
7B64h  ff                   FFB6h:0004h    P ? DB FF
7B65h  ff                   FFB6h:0005h    P ? DB FF
7B66h  ff                   FFB6h:0006h    P ? DB FF
7B67h  ff                   FFB6h:0007h    P ? DB FF
7B68h  ff                   FFB6h:0008h    P ? DB FF
7B69h  ff                   FFB6h:0009h    P ? DB FF
7B6Ah  ff                   FFB6h:000Ah    P ? DB FF
7B6Bh  ff                   FFB6h:000Bh    P ? DB FF
7B6Ch  ff                   FFB6h:000Ch    P ? DB FF
7B6Dh  ff                   FFB6h:000Dh    P ? DB FF
7B6Eh  ff                   FFB6h:000Eh    P ? DB FF
7B6Fh  ff                   FFB6h:000Fh    P ? DB FF
7B70h  ff                   FFB7h:0000h    P ? DB FF
7B71h  ff                   FFB7h:0001h    P ? DB FF
7B72h  ff                   FFB7h:0002h    P ? DB FF
7B73h  ff                   FFB7h:0003h    P ? DB FF
7B74h  ff                   FFB7h:0004h    P ? DB FF
7B75h  ff                   FFB7h:0005h    P ? DB FF
7B76h  ff                   FFB7h:0006h    P ? DB FF
7B77h  ff                   FFB7h:0007h    P ? DB FF
7B78h  ff                   FFB7h:0008h    P ? DB FF
7B79h  ff                   FFB7h:0009h    P ? DB FF
7B7Ah  ff                   FFB7h:000Ah    P ? DB FF
7B7Bh  ff                   FFB7h:000Bh    P ? DB FF
7B7Ch  ff                   FFB7h:000Ch    P ? DB FF
7B7Dh  ff                   FFB7h:000Dh    P ? DB FF
7B7Eh  ff                   FFB7h:000Eh    P ? DB FF
7B7Fh  ff                   FFB7h:000Fh    P ? DB FF
7B80h  ff                   FFB8h:0000h    P ? DB FF
7B81h  ff                   FFB8h:0001h    P ? DB FF
7B82h  ff                   FFB8h:0002h    P ? DB FF
7B83h  ff                   FFB8h:0003h    P ? DB FF
7B84h  ff                   FFB8h:0004h    P ? DB FF
7B85h  ff                   FFB8h:0005h    P ? DB FF
7B86h  ff                   FFB8h:0006h    P ? DB FF
7B87h  ff                   FFB8h:0007h    P ? DB FF
7B88h  ff                   FFB8h:0008h    P ? DB FF
7B89h  ff                   FFB8h:0009h    P ? DB FF
7B8Ah  ff                   FFB8h:000Ah    P ? DB FF
7B8Bh  ff                   FFB8h:000Bh    P ? DB FF
7B8Ch  ff                   FFB8h:000Ch    P ? DB FF
7B8Dh  ff                   FFB8h:000Dh    P ? DB FF
7B8Eh  ff                   FFB8h:000Eh    P ? DB FF
7B8Fh  ff                   FFB8h:000Fh    P ? DB FF
7B90h  ff                   FFB9h:0000h    P ? DB FF
7B91h  ff                   FFB9h:0001h    P ? DB FF
7B92h  ff                   FFB9h:0002h    P ? DB FF
7B93h  ff                   FFB9h:0003h    P ? DB FF
7B94h  ff                   FFB9h:0004h    P ? DB FF
7B95h  ff                   FFB9h:0005h    P ? DB FF
7B96h  ff                   FFB9h:0006h    P ? DB FF
7B97h  ff                   FFB9h:0007h    P ? DB FF
7B98h  ff                   FFB9h:0008h    P ? DB FF
7B99h  ff                   FFB9h:0009h    P ? DB FF
7B9Ah  ff                   FFB9h:000Ah    P ? DB FF
7B9Bh  ff                   FFB9h:000Bh    P ? DB FF
7B9Ch  ff                   FFB9h:000Ch    P ? DB FF
7B9Dh  ff                   FFB9h:000Dh    P ? DB FF
7B9Eh  ff                   FFB9h:000Eh    P ? DB FF
7B9Fh  ff                   FFB9h:000Fh    P ? DB FF
7BA0h  ff                   FFBAh:0000h    P ? DB FF
7BA1h  ff                   FFBAh:0001h    P ? DB FF
7BA2h  ff                   FFBAh:0002h    P ? DB FF
7BA3h  ff                   FFBAh:0003h    P ? DB FF
7BA4h  ff                   FFBAh:0004h    P ? DB FF
7BA5h  ff                   FFBAh:0005h    P ? DB FF
7BA6h  ff                   FFBAh:0006h    P ? DB FF
7BA7h  ff                   FFBAh:0007h    P ? DB FF
7BA8h  ff                   FFBAh:0008h    P ? DB FF
7BA9h  ff                   FFBAh:0009h    P ? DB FF
7BAAh  ff                   FFBAh:000Ah    P ? DB FF
7BABh  ff                   FFBAh:000Bh    P ? DB FF
7BACh  ff                   FFBAh:000Ch    P ? DB FF
7BADh  ff                   FFBAh:000Dh    P ? DB FF
7BAEh  ff                   FFBAh:000Eh    P ? DB FF
7BAFh  ff                   FFBAh:000Fh    P ? DB FF
7BB0h  ff                   FFBBh:0000h    P ? DB FF
7BB1h  ff                   FFBBh:0001h    P ? DB FF
7BB2h  ff                   FFBBh:0002h    P ? DB FF
7BB3h  ff                   FFBBh:0003h    P ? DB FF
7BB4h  ff                   FFBBh:0004h    P ? DB FF
7BB5h  ff                   FFBBh:0005h    P ? DB FF
7BB6h  ff                   FFBBh:0006h    P ? DB FF
7BB7h  ff                   FFBBh:0007h    P ? DB FF
7BB8h  ff                   FFBBh:0008h    P ? DB FF
7BB9h  ff                   FFBBh:0009h    P ? DB FF
7BBAh  ff                   FFBBh:000Ah    P ? DB FF
7BBBh  ff                   FFBBh:000Bh    P ? DB FF
7BBCh  ff                   FFBBh:000Ch    P ? DB FF
7BBDh  ff                   FFBBh:000Dh    P ? DB FF
7BBEh  ff                   FFBBh:000Eh    P ? DB FF
7BBFh  ff                   FFBBh:000Fh    P ? DB FF
7BC0h  ff                   FFBCh:0000h    P ? DB FF
7BC1h  ff                   FFBCh:0001h    P ? DB FF
7BC2h  ff                   FFBCh:0002h    P ? DB FF
7BC3h  ff                   FFBCh:0003h    P ? DB FF
7BC4h  ff                   FFBCh:0004h    P ? DB FF
7BC5h  ff                   FFBCh:0005h    P ? DB FF
7BC6h  ff                   FFBCh:0006h    P ? DB FF
7BC7h  ff                   FFBCh:0007h    P ? DB FF
7BC8h  ff                   FFBCh:0008h    P ? DB FF
7BC9h  ff                   FFBCh:0009h    P ? DB FF
7BCAh  ff                   FFBCh:000Ah    P ? DB FF
7BCBh  ff                   FFBCh:000Bh    P ? DB FF
7BCCh  ff                   FFBCh:000Ch    P ? DB FF
7BCDh  ff                   FFBCh:000Dh    P ? DB FF
7BCEh  ff                   FFBCh:000Eh    P ? DB FF
7BCFh  ff                   FFBCh:000Fh    P ? DB FF
7BD0h  ff                   FFBDh:0000h    P ? DB FF
7BD1h  ff                   FFBDh:0001h    P ? DB FF
7BD2h  ff                   FFBDh:0002h    P ? DB FF
7BD3h  ff                   FFBDh:0003h    P ? DB FF
7BD4h  ff                   FFBDh:0004h    P ? DB FF
7BD5h  ff                   FFBDh:0005h    P ? DB FF
7BD6h  ff                   FFBDh:0006h    P ? DB FF
7BD7h  ff                   FFBDh:0007h    P ? DB FF
7BD8h  ff                   FFBDh:0008h    P ? DB FF
7BD9h  ff                   FFBDh:0009h    P ? DB FF
7BDAh  ff                   FFBDh:000Ah    P ? DB FF
7BDBh  ff                   FFBDh:000Bh    P ? DB FF
7BDCh  ff                   FFBDh:000Ch    P ? DB FF
7BDDh  ff                   FFBDh:000Dh    P ? DB FF
7BDEh  ff                   FFBDh:000Eh    P ? DB FF
7BDFh  ff                   FFBDh:000Fh    P ? DB FF
7BE0h  ff                   FFBEh:0000h    P ? DB FF
7BE1h  ff                   FFBEh:0001h    P ? DB FF
7BE2h  ff                   FFBEh:0002h    P ? DB FF
7BE3h  ff                   FFBEh:0003h    P ? DB FF
7BE4h  ff                   FFBEh:0004h    P ? DB FF
7BE5h  ff                   FFBEh:0005h    P ? DB FF
7BE6h  ff                   FFBEh:0006h    P ? DB FF
7BE7h  ff                   FFBEh:0007h    P ? DB FF
7BE8h  ff                   FFBEh:0008h    P ? DB FF
7BE9h  ff                   FFBEh:0009h    P ? DB FF
7BEAh  ff                   FFBEh:000Ah    P ? DB FF
7BEBh  ff                   FFBEh:000Bh    P ? DB FF
7BECh  ff                   FFBEh:000Ch    P ? DB FF
7BEDh  ff                   FFBEh:000Dh    P ? DB FF
7BEEh  ff                   FFBEh:000Eh    P ? DB FF
7BEFh  ff                   FFBEh:000Fh    P ? DB FF
7BF0h  ff                   FFBFh:0000h    P ? DB FF
7BF1h  ff                   FFBFh:0001h    P ? DB FF
7BF2h  ff                   FFBFh:0002h    P ? DB FF
7BF3h  ff                   FFBFh:0003h    P ? DB FF
7BF4h  ff                   FFBFh:0004h    P ? DB FF
7BF5h  ff                   FFBFh:0005h    P ? DB FF
7BF6h  ff                   FFBFh:0006h    P ? DB FF
7BF7h  ff                   FFBFh:0007h    P ? DB FF
7BF8h  ff                   FFBFh:0008h    P ? DB FF
7BF9h  ff                   FFBFh:0009h    P ? DB FF
7BFAh  ff                   FFBFh:000Ah    P ? DB FF
7BFBh  ff                   FFBFh:000Bh    P ? DB FF
7BFCh  ff                   FFBFh:000Ch    P ? DB FF
7BFDh  ff                   FFBFh:000Dh    P ? DB FF
7BFEh  ff                   FFBFh:000Eh    P ? DB FF
7BFFh  ff                   FFBFh:000Fh    P ? DB FF
7C00h  ff                   FFC0h:0000h    P ? DB FF
7C01h  ff                   FFC0h:0001h    P ? DB FF
7C02h  ff                   FFC0h:0002h    P ? DB FF
7C03h  ff                   FFC0h:0003h    P ? DB FF
7C04h  ff                   FFC0h:0004h    P ? DB FF
7C05h  ff                   FFC0h:0005h    P ? DB FF
7C06h  ff                   FFC0h:0006h    P ? DB FF
7C07h  ff                   FFC0h:0007h    P ? DB FF
7C08h  ff                   FFC0h:0008h    P ? DB FF
7C09h  ff                   FFC0h:0009h    P ? DB FF
7C0Ah  ff                   FFC0h:000Ah    P ? DB FF
7C0Bh  ff                   FFC0h:000Bh    P ? DB FF
7C0Ch  ff                   FFC0h:000Ch    P ? DB FF
7C0Dh  ff                   FFC0h:000Dh    P ? DB FF
7C0Eh  ff                   FFC0h:000Eh    P ? DB FF
7C0Fh  ff                   FFC0h:000Fh    P ? DB FF
7C10h  ff                   FFC1h:0000h    P ? DB FF
7C11h  ff                   FFC1h:0001h    P ? DB FF
7C12h  ff                   FFC1h:0002h    P ? DB FF
7C13h  ff                   FFC1h:0003h    P ? DB FF
7C14h  ff                   FFC1h:0004h    P ? DB FF
7C15h  ff                   FFC1h:0005h    P ? DB FF
7C16h  ff                   FFC1h:0006h    P ? DB FF
7C17h  ff                   FFC1h:0007h    P ? DB FF
7C18h  ff                   FFC1h:0008h    P ? DB FF
7C19h  ff                   FFC1h:0009h    P ? DB FF
7C1Ah  ff                   FFC1h:000Ah    P ? DB FF
7C1Bh  ff                   FFC1h:000Bh    P ? DB FF
7C1Ch  ff                   FFC1h:000Ch    P ? DB FF
7C1Dh  ff                   FFC1h:000Dh    P ? DB FF
7C1Eh  ff                   FFC1h:000Eh    P ? DB FF
7C1Fh  ff                   FFC1h:000Fh    P ? DB FF
7C20h  ff                   FFC2h:0000h    P ? DB FF
7C21h  ff                   FFC2h:0001h    P ? DB FF
7C22h  ff                   FFC2h:0002h    P ? DB FF
7C23h  ff                   FFC2h:0003h    P ? DB FF
7C24h  ff                   FFC2h:0004h    P ? DB FF
7C25h  ff                   FFC2h:0005h    P ? DB FF
7C26h  ff                   FFC2h:0006h    P ? DB FF
7C27h  ff                   FFC2h:0007h    P ? DB FF
7C28h  ff                   FFC2h:0008h    P ? DB FF
7C29h  ff                   FFC2h:0009h    P ? DB FF
7C2Ah  ff                   FFC2h:000Ah    P ? DB FF
7C2Bh  ff                   FFC2h:000Bh    P ? DB FF
7C2Ch  ff                   FFC2h:000Ch    P ? DB FF
7C2Dh  ff                   FFC2h:000Dh    P ? DB FF
7C2Eh  ff                   FFC2h:000Eh    P ? DB FF
7C2Fh  ff                   FFC2h:000Fh    P ? DB FF
7C30h  ff                   FFC3h:0000h    P ? DB FF
7C31h  ff                   FFC3h:0001h    P ? DB FF
7C32h  ff                   FFC3h:0002h    P ? DB FF
7C33h  ff                   FFC3h:0003h    P ? DB FF
7C34h  ff                   FFC3h:0004h    P ? DB FF
7C35h  ff                   FFC3h:0005h    P ? DB FF
7C36h  ff                   FFC3h:0006h    P ? DB FF
7C37h  ff                   FFC3h:0007h    P ? DB FF
7C38h  ff                   FFC3h:0008h    P ? DB FF
7C39h  ff                   FFC3h:0009h    P ? DB FF
7C3Ah  ff                   FFC3h:000Ah    P ? DB FF
7C3Bh  ff                   FFC3h:000Bh    P ? DB FF
7C3Ch  ff                   FFC3h:000Ch    P ? DB FF
7C3Dh  ff                   FFC3h:000Dh    P ? DB FF
7C3Eh  ff                   FFC3h:000Eh    P ? DB FF
7C3Fh  ff                   FFC3h:000Fh    P ? DB FF
7C40h  ff                   FFC4h:0000h    P ? DB FF
7C41h  ff                   FFC4h:0001h    P ? DB FF
7C42h  ff                   FFC4h:0002h    P ? DB FF
7C43h  ff                   FFC4h:0003h    P ? DB FF
7C44h  ff                   FFC4h:0004h    P ? DB FF
7C45h  ff                   FFC4h:0005h    P ? DB FF
7C46h  ff                   FFC4h:0006h    P ? DB FF
7C47h  ff                   FFC4h:0007h    P ? DB FF
7C48h  ff                   FFC4h:0008h    P ? DB FF
7C49h  ff                   FFC4h:0009h    P ? DB FF
7C4Ah  ff                   FFC4h:000Ah    P ? DB FF
7C4Bh  ff                   FFC4h:000Bh    P ? DB FF
7C4Ch  ff                   FFC4h:000Ch    P ? DB FF
7C4Dh  ff                   FFC4h:000Dh    P ? DB FF
7C4Eh  ff                   FFC4h:000Eh    P ? DB FF
7C4Fh  ff                   FFC4h:000Fh    P ? DB FF
7C50h  ff                   FFC5h:0000h    P ? DB FF
7C51h  ff                   FFC5h:0001h    P ? DB FF
7C52h  ff                   FFC5h:0002h    P ? DB FF
7C53h  ff                   FFC5h:0003h    P ? DB FF
7C54h  ff                   FFC5h:0004h    P ? DB FF
7C55h  ff                   FFC5h:0005h    P ? DB FF
7C56h  ff                   FFC5h:0006h    P ? DB FF
7C57h  ff                   FFC5h:0007h    P ? DB FF
7C58h  ff                   FFC5h:0008h    P ? DB FF
7C59h  ff                   FFC5h:0009h    P ? DB FF
7C5Ah  ff                   FFC5h:000Ah    P ? DB FF
7C5Bh  ff                   FFC5h:000Bh    P ? DB FF
7C5Ch  ff                   FFC5h:000Ch    P ? DB FF
7C5Dh  ff                   FFC5h:000Dh    P ? DB FF
7C5Eh  ff                   FFC5h:000Eh    P ? DB FF
7C5Fh  ff                   FFC5h:000Fh    P ? DB FF
7C60h  ff                   FFC6h:0000h    P ? DB FF
7C61h  ff                   FFC6h:0001h    P ? DB FF
7C62h  ff                   FFC6h:0002h    P ? DB FF
7C63h  ff                   FFC6h:0003h    P ? DB FF
7C64h  ff                   FFC6h:0004h    P ? DB FF
7C65h  ff                   FFC6h:0005h    P ? DB FF
7C66h  ff                   FFC6h:0006h    P ? DB FF
7C67h  ff                   FFC6h:0007h    P ? DB FF
7C68h  ff                   FFC6h:0008h    P ? DB FF
7C69h  ff                   FFC6h:0009h    P ? DB FF
7C6Ah  ff                   FFC6h:000Ah    P ? DB FF
7C6Bh  ff                   FFC6h:000Bh    P ? DB FF
7C6Ch  ff                   FFC6h:000Ch    P ? DB FF
7C6Dh  ff                   FFC6h:000Dh    P ? DB FF
7C6Eh  ff                   FFC6h:000Eh    P ? DB FF
7C6Fh  ff                   FFC6h:000Fh    P ? DB FF
7C70h  ff                   FFC7h:0000h    P ? DB FF
7C71h  ff                   FFC7h:0001h    P ? DB FF
7C72h  ff                   FFC7h:0002h    P ? DB FF
7C73h  ff                   FFC7h:0003h    P ? DB FF
7C74h  ff                   FFC7h:0004h    P ? DB FF
7C75h  ff                   FFC7h:0005h    P ? DB FF
7C76h  ff                   FFC7h:0006h    P ? DB FF
7C77h  ff                   FFC7h:0007h    P ? DB FF
7C78h  ff                   FFC7h:0008h    P ? DB FF
7C79h  ff                   FFC7h:0009h    P ? DB FF
7C7Ah  ff                   FFC7h:000Ah    P ? DB FF
7C7Bh  ff                   FFC7h:000Bh    P ? DB FF
7C7Ch  ff                   FFC7h:000Ch    P ? DB FF
7C7Dh  ff                   FFC7h:000Dh    P ? DB FF
7C7Eh  ff                   FFC7h:000Eh    P ? DB FF
7C7Fh  ff                   FFC7h:000Fh    P ? DB FF
7C80h  ff                   FFC8h:0000h    P ? DB FF
7C81h  ff                   FFC8h:0001h    P ? DB FF
7C82h  ff                   FFC8h:0002h    P ? DB FF
7C83h  ff                   FFC8h:0003h    P ? DB FF
7C84h  ff                   FFC8h:0004h    P ? DB FF
7C85h  ff                   FFC8h:0005h    P ? DB FF
7C86h  ff                   FFC8h:0006h    P ? DB FF
7C87h  ff                   FFC8h:0007h    P ? DB FF
7C88h  ff                   FFC8h:0008h    P ? DB FF
7C89h  ff                   FFC8h:0009h    P ? DB FF
7C8Ah  ff                   FFC8h:000Ah    P ? DB FF
7C8Bh  ff                   FFC8h:000Bh    P ? DB FF
7C8Ch  ff                   FFC8h:000Ch    P ? DB FF
7C8Dh  ff                   FFC8h:000Dh    P ? DB FF
7C8Eh  ff                   FFC8h:000Eh    P ? DB FF
7C8Fh  ff                   FFC8h:000Fh    P ? DB FF
7C90h  ff                   FFC9h:0000h    P ? DB FF
7C91h  ff                   FFC9h:0001h    P ? DB FF
7C92h  ff                   FFC9h:0002h    P ? DB FF
7C93h  ff                   FFC9h:0003h    P ? DB FF
7C94h  ff                   FFC9h:0004h    P ? DB FF
7C95h  ff                   FFC9h:0005h    P ? DB FF
7C96h  ff                   FFC9h:0006h    P ? DB FF
7C97h  ff                   FFC9h:0007h    P ? DB FF
7C98h  ff                   FFC9h:0008h    P ? DB FF
7C99h  ff                   FFC9h:0009h    P ? DB FF
7C9Ah  ff                   FFC9h:000Ah    P ? DB FF
7C9Bh  ff                   FFC9h:000Bh    P ? DB FF
7C9Ch  ff                   FFC9h:000Ch    P ? DB FF
7C9Dh  ff                   FFC9h:000Dh    P ? DB FF
7C9Eh  ff                   FFC9h:000Eh    P ? DB FF
7C9Fh  ff                   FFC9h:000Fh    P ? DB FF
7CA0h  ff                   FFCAh:0000h    P ? DB FF
7CA1h  ff                   FFCAh:0001h    P ? DB FF
7CA2h  ff                   FFCAh:0002h    P ? DB FF
7CA3h  ff                   FFCAh:0003h    P ? DB FF
7CA4h  ff                   FFCAh:0004h    P ? DB FF
7CA5h  ff                   FFCAh:0005h    P ? DB FF
7CA6h  ff                   FFCAh:0006h    P ? DB FF
7CA7h  ff                   FFCAh:0007h    P ? DB FF
7CA8h  ff                   FFCAh:0008h    P ? DB FF
7CA9h  ff                   FFCAh:0009h    P ? DB FF
7CAAh  ff                   FFCAh:000Ah    P ? DB FF
7CABh  ff                   FFCAh:000Bh    P ? DB FF
7CACh  ff                   FFCAh:000Ch    P ? DB FF
7CADh  ff                   FFCAh:000Dh    P ? DB FF
7CAEh  ff                   FFCAh:000Eh    P ? DB FF
7CAFh  ff                   FFCAh:000Fh    P ? DB FF
7CB0h  ff                   FFCBh:0000h    P ? DB FF
7CB1h  ff                   FFCBh:0001h    P ? DB FF
7CB2h  ff                   FFCBh:0002h    P ? DB FF
7CB3h  ff                   FFCBh:0003h    P ? DB FF
7CB4h  ff                   FFCBh:0004h    P ? DB FF
7CB5h  ff                   FFCBh:0005h    P ? DB FF
7CB6h  ff                   FFCBh:0006h    P ? DB FF
7CB7h  ff                   FFCBh:0007h    P ? DB FF
7CB8h  ff                   FFCBh:0008h    P ? DB FF
7CB9h  ff                   FFCBh:0009h    P ? DB FF
7CBAh  ff                   FFCBh:000Ah    P ? DB FF
7CBBh  ff                   FFCBh:000Bh    P ? DB FF
7CBCh  ff                   FFCBh:000Ch    P ? DB FF
7CBDh  ff                   FFCBh:000Dh    P ? DB FF
7CBEh  ff                   FFCBh:000Eh    P ? DB FF
7CBFh  ff                   FFCBh:000Fh    P ? DB FF
7CC0h  ff                   FFCCh:0000h    P ? DB FF
7CC1h  ff                   FFCCh:0001h    P ? DB FF
7CC2h  ff                   FFCCh:0002h    P ? DB FF
7CC3h  ff                   FFCCh:0003h    P ? DB FF
7CC4h  ff                   FFCCh:0004h    P ? DB FF
7CC5h  ff                   FFCCh:0005h    P ? DB FF
7CC6h  ff                   FFCCh:0006h    P ? DB FF
7CC7h  ff                   FFCCh:0007h    P ? DB FF
7CC8h  ff                   FFCCh:0008h    P ? DB FF
7CC9h  ff                   FFCCh:0009h    P ? DB FF
7CCAh  ff                   FFCCh:000Ah    P ? DB FF
7CCBh  ff                   FFCCh:000Bh    P ? DB FF
7CCCh  ff                   FFCCh:000Ch    P ? DB FF
7CCDh  ff                   FFCCh:000Dh    P ? DB FF
7CCEh  ff                   FFCCh:000Eh    P ? DB FF
7CCFh  ff                   FFCCh:000Fh    P ? DB FF
7CD0h  ff                   FFCDh:0000h    P ? DB FF
7CD1h  ff                   FFCDh:0001h    P ? DB FF
7CD2h  ff                   FFCDh:0002h    P ? DB FF
7CD3h  ff                   FFCDh:0003h    P ? DB FF
7CD4h  ff                   FFCDh:0004h    P ? DB FF
7CD5h  ff                   FFCDh:0005h    P ? DB FF
7CD6h  ff                   FFCDh:0006h    P ? DB FF
7CD7h  ff                   FFCDh:0007h    P ? DB FF
7CD8h  ff                   FFCDh:0008h    P ? DB FF
7CD9h  ff                   FFCDh:0009h    P ? DB FF
7CDAh  ff                   FFCDh:000Ah    P ? DB FF
7CDBh  ff                   FFCDh:000Bh    P ? DB FF
7CDCh  ff                   FFCDh:000Ch    P ? DB FF
7CDDh  ff                   FFCDh:000Dh    P ? DB FF
7CDEh  ff                   FFCDh:000Eh    P ? DB FF
7CDFh  ff                   FFCDh:000Fh    P ? DB FF
7CE0h  ff                   FFCEh:0000h    P ? DB FF
7CE1h  ff                   FFCEh:0001h    P ? DB FF
7CE2h  ff                   FFCEh:0002h    P ? DB FF
7CE3h  ff                   FFCEh:0003h    P ? DB FF
7CE4h  ff                   FFCEh:0004h    P ? DB FF
7CE5h  ff                   FFCEh:0005h    P ? DB FF
7CE6h  ff                   FFCEh:0006h    P ? DB FF
7CE7h  ff                   FFCEh:0007h    P ? DB FF
7CE8h  ff                   FFCEh:0008h    P ? DB FF
7CE9h  ff                   FFCEh:0009h    P ? DB FF
7CEAh  ff                   FFCEh:000Ah    P ? DB FF
7CEBh  ff                   FFCEh:000Bh    P ? DB FF
7CECh  ff                   FFCEh:000Ch    P ? DB FF
7CEDh  ff                   FFCEh:000Dh    P ? DB FF
7CEEh  ff                   FFCEh:000Eh    P ? DB FF
7CEFh  ff                   FFCEh:000Fh    P ? DB FF
7CF0h  ff                   FFCFh:0000h    P ? DB FF
7CF1h  ff                   FFCFh:0001h    P ? DB FF
7CF2h  ff                   FFCFh:0002h    P ? DB FF
7CF3h  ff                   FFCFh:0003h    P ? DB FF
7CF4h  ff                   FFCFh:0004h    P ? DB FF
7CF5h  ff                   FFCFh:0005h    P ? DB FF
7CF6h  ff                   FFCFh:0006h    P ? DB FF
7CF7h  ff                   FFCFh:0007h    P ? DB FF
7CF8h  ff                   FFCFh:0008h    P ? DB FF
7CF9h  ff                   FFCFh:0009h    P ? DB FF
7CFAh  ff                   FFCFh:000Ah    P ? DB FF
7CFBh  ff                   FFCFh:000Bh    P ? DB FF
7CFCh  ff                   FFCFh:000Ch    P ? DB FF
7CFDh  ff                   FFCFh:000Dh    P ? DB FF
7CFEh  ff                   FFCFh:000Eh    P ? DB FF
7CFFh  ff                   FFCFh:000Fh    P ? DB FF
7D00h  ff                   FFD0h:0000h    P ? DB FF
7D01h  ff                   FFD0h:0001h    P ? DB FF
7D02h  ff                   FFD0h:0002h    P ? DB FF
7D03h  ff                   FFD0h:0003h    P ? DB FF
7D04h  ff                   FFD0h:0004h    P ? DB FF
7D05h  ff                   FFD0h:0005h    P ? DB FF
7D06h  ff                   FFD0h:0006h    P ? DB FF
7D07h  ff                   FFD0h:0007h    P ? DB FF
7D08h  ff                   FFD0h:0008h    P ? DB FF
7D09h  ff                   FFD0h:0009h    P ? DB FF
7D0Ah  ff                   FFD0h:000Ah    P ? DB FF
7D0Bh  ff                   FFD0h:000Bh    P ? DB FF
7D0Ch  ff                   FFD0h:000Ch    P ? DB FF
7D0Dh  ff                   FFD0h:000Dh    P ? DB FF
7D0Eh  ff                   FFD0h:000Eh    P ? DB FF
7D0Fh  ff                   FFD0h:000Fh    P ? DB FF
7D10h  ff                   FFD1h:0000h    P ? DB FF
7D11h  ff                   FFD1h:0001h    P ? DB FF
7D12h  ff                   FFD1h:0002h    P ? DB FF
7D13h  ff                   FFD1h:0003h    P ? DB FF
7D14h  ff                   FFD1h:0004h    P ? DB FF
7D15h  ff                   FFD1h:0005h    P ? DB FF
7D16h  ff                   FFD1h:0006h    P ? DB FF
7D17h  ff                   FFD1h:0007h    P ? DB FF
7D18h  ff                   FFD1h:0008h    P ? DB FF
7D19h  ff                   FFD1h:0009h    P ? DB FF
7D1Ah  ff                   FFD1h:000Ah    P ? DB FF
7D1Bh  ff                   FFD1h:000Bh    P ? DB FF
7D1Ch  ff                   FFD1h:000Ch    P ? DB FF
7D1Dh  ff                   FFD1h:000Dh    P ? DB FF
7D1Eh  ff                   FFD1h:000Eh    P ? DB FF
7D1Fh  ff                   FFD1h:000Fh    P ? DB FF
7D20h  ff                   FFD2h:0000h    P ? DB FF
7D21h  ff                   FFD2h:0001h    P ? DB FF
7D22h  ff                   FFD2h:0002h    P ? DB FF
7D23h  ff                   FFD2h:0003h    P ? DB FF
7D24h  ff                   FFD2h:0004h    P ? DB FF
7D25h  ff                   FFD2h:0005h    P ? DB FF
7D26h  ff                   FFD2h:0006h    P ? DB FF
7D27h  ff                   FFD2h:0007h    P ? DB FF
7D28h  ff                   FFD2h:0008h    P ? DB FF
7D29h  ff                   FFD2h:0009h    P ? DB FF
7D2Ah  ff                   FFD2h:000Ah    P ? DB FF
7D2Bh  ff                   FFD2h:000Bh    P ? DB FF
7D2Ch  ff                   FFD2h:000Ch    P ? DB FF
7D2Dh  ff                   FFD2h:000Dh    P ? DB FF
7D2Eh  ff                   FFD2h:000Eh    P ? DB FF
7D2Fh  ff                   FFD2h:000Fh    P ? DB FF
7D30h  ff                   FFD3h:0000h    P ? DB FF
7D31h  ff                   FFD3h:0001h    P ? DB FF
7D32h  ff                   FFD3h:0002h    P ? DB FF
7D33h  ff                   FFD3h:0003h    P ? DB FF
7D34h  ff                   FFD3h:0004h    P ? DB FF
7D35h  ff                   FFD3h:0005h    P ? DB FF
7D36h  ff                   FFD3h:0006h    P ? DB FF
7D37h  ff                   FFD3h:0007h    P ? DB FF
7D38h  ff                   FFD3h:0008h    P ? DB FF
7D39h  ff                   FFD3h:0009h    P ? DB FF
7D3Ah  ff                   FFD3h:000Ah    P ? DB FF
7D3Bh  ff                   FFD3h:000Bh    P ? DB FF
7D3Ch  ff                   FFD3h:000Ch    P ? DB FF
7D3Dh  ff                   FFD3h:000Dh    P ? DB FF
7D3Eh  ff                   FFD3h:000Eh    P ? DB FF
7D3Fh  ff                   FFD3h:000Fh    P ? DB FF
7D40h  ff                   FFD4h:0000h    P ? DB FF
7D41h  ff                   FFD4h:0001h    P ? DB FF
7D42h  ff                   FFD4h:0002h    P ? DB FF
7D43h  ff                   FFD4h:0003h    P ? DB FF
7D44h  ff                   FFD4h:0004h    P ? DB FF
7D45h  ff                   FFD4h:0005h    P ? DB FF
7D46h  ff                   FFD4h:0006h    P ? DB FF
7D47h  ff                   FFD4h:0007h    P ? DB FF
7D48h  ff                   FFD4h:0008h    P ? DB FF
7D49h  ff                   FFD4h:0009h    P ? DB FF
7D4Ah  ff                   FFD4h:000Ah    P ? DB FF
7D4Bh  ff                   FFD4h:000Bh    P ? DB FF
7D4Ch  ff                   FFD4h:000Ch    P ? DB FF
7D4Dh  ff                   FFD4h:000Dh    P ? DB FF
7D4Eh  ff                   FFD4h:000Eh    P ? DB FF
7D4Fh  ff                   FFD4h:000Fh    P ? DB FF
7D50h  ff                   FFD5h:0000h    P ? DB FF
7D51h  ff                   FFD5h:0001h    P ? DB FF
7D52h  ff                   FFD5h:0002h    P ? DB FF
7D53h  ff                   FFD5h:0003h    P ? DB FF
7D54h  ff                   FFD5h:0004h    P ? DB FF
7D55h  ff                   FFD5h:0005h    P ? DB FF
7D56h  ff                   FFD5h:0006h    P ? DB FF
7D57h  ff                   FFD5h:0007h    P ? DB FF
7D58h  ff                   FFD5h:0008h    P ? DB FF
7D59h  ff                   FFD5h:0009h    P ? DB FF
7D5Ah  ff                   FFD5h:000Ah    P ? DB FF
7D5Bh  ff                   FFD5h:000Bh    P ? DB FF
7D5Ch  ff                   FFD5h:000Ch    P ? DB FF
7D5Dh  ff                   FFD5h:000Dh    P ? DB FF
7D5Eh  ff                   FFD5h:000Eh    P ? DB FF
7D5Fh  ff                   FFD5h:000Fh    P ? DB FF
7D60h  ff                   FFD6h:0000h    P ? DB FF
7D61h  ff                   FFD6h:0001h    P ? DB FF
7D62h  ff                   FFD6h:0002h    P ? DB FF
7D63h  ff                   FFD6h:0003h    P ? DB FF
7D64h  ff                   FFD6h:0004h    P ? DB FF
7D65h  ff                   FFD6h:0005h    P ? DB FF
7D66h  ff                   FFD6h:0006h    P ? DB FF
7D67h  ff                   FFD6h:0007h    P ? DB FF
7D68h  ff                   FFD6h:0008h    P ? DB FF
7D69h  ff                   FFD6h:0009h    P ? DB FF
7D6Ah  ff                   FFD6h:000Ah    P ? DB FF
7D6Bh  ff                   FFD6h:000Bh    P ? DB FF
7D6Ch  ff                   FFD6h:000Ch    P ? DB FF
7D6Dh  ff                   FFD6h:000Dh    P ? DB FF
7D6Eh  ff                   FFD6h:000Eh    P ? DB FF
7D6Fh  ff                   FFD6h:000Fh    P ? DB FF
7D70h  ff                   FFD7h:0000h    P ? DB FF
7D71h  ff                   FFD7h:0001h    P ? DB FF
7D72h  ff                   FFD7h:0002h    P ? DB FF
7D73h  ff                   FFD7h:0003h    P ? DB FF
7D74h  ff                   FFD7h:0004h    P ? DB FF
7D75h  ff                   FFD7h:0005h    P ? DB FF
7D76h  ff                   FFD7h:0006h    P ? DB FF
7D77h  ff                   FFD7h:0007h    P ? DB FF
7D78h  ff                   FFD7h:0008h    P ? DB FF
7D79h  ff                   FFD7h:0009h    P ? DB FF
7D7Ah  ff                   FFD7h:000Ah    P ? DB FF
7D7Bh  ff                   FFD7h:000Bh    P ? DB FF
7D7Ch  ff                   FFD7h:000Ch    P ? DB FF
7D7Dh  ff                   FFD7h:000Dh    P ? DB FF
7D7Eh  ff                   FFD7h:000Eh    P ? DB FF
7D7Fh  ff                   FFD7h:000Fh    P ? DB FF
7D80h  ff                   FFD8h:0000h    P ? DB FF
7D81h  ff                   FFD8h:0001h    P ? DB FF
7D82h  ff                   FFD8h:0002h    P ? DB FF
7D83h  ff                   FFD8h:0003h    P ? DB FF
7D84h  ff                   FFD8h:0004h    P ? DB FF
7D85h  ff                   FFD8h:0005h    P ? DB FF
7D86h  ff                   FFD8h:0006h    P ? DB FF
7D87h  ff                   FFD8h:0007h    P ? DB FF
7D88h  ff                   FFD8h:0008h    P ? DB FF
7D89h  ff                   FFD8h:0009h    P ? DB FF
7D8Ah  ff                   FFD8h:000Ah    P ? DB FF
7D8Bh  ff                   FFD8h:000Bh    P ? DB FF
7D8Ch  ff                   FFD8h:000Ch    P ? DB FF
7D8Dh  ff                   FFD8h:000Dh    P ? DB FF
7D8Eh  ff                   FFD8h:000Eh    P ? DB FF
7D8Fh  ff                   FFD8h:000Fh    P ? DB FF
7D90h  ff                   FFD9h:0000h    P ? DB FF
7D91h  ff                   FFD9h:0001h    P ? DB FF
7D92h  ff                   FFD9h:0002h    P ? DB FF
7D93h  ff                   FFD9h:0003h    P ? DB FF
7D94h  ff                   FFD9h:0004h    P ? DB FF
7D95h  ff                   FFD9h:0005h    P ? DB FF
7D96h  ff                   FFD9h:0006h    P ? DB FF
7D97h  ff                   FFD9h:0007h    P ? DB FF
7D98h  ff                   FFD9h:0008h    P ? DB FF
7D99h  ff                   FFD9h:0009h    P ? DB FF
7D9Ah  ff                   FFD9h:000Ah    P ? DB FF
7D9Bh  ff                   FFD9h:000Bh    P ? DB FF
7D9Ch  ff                   FFD9h:000Ch    P ? DB FF
7D9Dh  ff                   FFD9h:000Dh    P ? DB FF
7D9Eh  ff                   FFD9h:000Eh    P ? DB FF
7D9Fh  ff                   FFD9h:000Fh    P ? DB FF
7DA0h  ff                   FFDAh:0000h    P ? DB FF
7DA1h  ff                   FFDAh:0001h    P ? DB FF
7DA2h  ff                   FFDAh:0002h    P ? DB FF
7DA3h  ff                   FFDAh:0003h    P ? DB FF
7DA4h  ff                   FFDAh:0004h    P ? DB FF
7DA5h  ff                   FFDAh:0005h    P ? DB FF
7DA6h  ff                   FFDAh:0006h    P ? DB FF
7DA7h  ff                   FFDAh:0007h    P ? DB FF
7DA8h  ff                   FFDAh:0008h    P ? DB FF
7DA9h  ff                   FFDAh:0009h    P ? DB FF
7DAAh  ff                   FFDAh:000Ah    P ? DB FF
7DABh  ff                   FFDAh:000Bh    P ? DB FF
7DACh  ff                   FFDAh:000Ch    P ? DB FF
7DADh  ff                   FFDAh:000Dh    P ? DB FF
7DAEh  ff                   FFDAh:000Eh    P ? DB FF
7DAFh  ff                   FFDAh:000Fh    P ? DB FF
7DB0h  ff                   FFDBh:0000h    P ? DB FF
7DB1h  ff                   FFDBh:0001h    P ? DB FF
7DB2h  ff                   FFDBh:0002h    P ? DB FF
7DB3h  ff                   FFDBh:0003h    P ? DB FF
7DB4h  ff                   FFDBh:0004h    P ? DB FF
7DB5h  ff                   FFDBh:0005h    P ? DB FF
7DB6h  ff                   FFDBh:0006h    P ? DB FF
7DB7h  ff                   FFDBh:0007h    P ? DB FF
7DB8h  ff                   FFDBh:0008h    P ? DB FF
7DB9h  ff                   FFDBh:0009h    P ? DB FF
7DBAh  ff                   FFDBh:000Ah    P ? DB FF
7DBBh  ff                   FFDBh:000Bh    P ? DB FF
7DBCh  ff                   FFDBh:000Ch    P ? DB FF
7DBDh  ff                   FFDBh:000Dh    P ? DB FF
7DBEh  ff                   FFDBh:000Eh    P ? DB FF
7DBFh  ff                   FFDBh:000Fh    P ? DB FF
7DC0h  ff                   FFDCh:0000h    P ? DB FF
7DC1h  ff                   FFDCh:0001h    P ? DB FF
7DC2h  ff                   FFDCh:0002h    P ? DB FF
7DC3h  ff                   FFDCh:0003h    P ? DB FF
7DC4h  ff                   FFDCh:0004h    P ? DB FF
7DC5h  ff                   FFDCh:0005h    P ? DB FF
7DC6h  ff                   FFDCh:0006h    P ? DB FF
7DC7h  ff                   FFDCh:0007h    P ? DB FF
7DC8h  ff                   FFDCh:0008h    P ? DB FF
7DC9h  ff                   FFDCh:0009h    P ? DB FF
7DCAh  ff                   FFDCh:000Ah    P ? DB FF
7DCBh  ff                   FFDCh:000Bh    P ? DB FF
7DCCh  ff                   FFDCh:000Ch    P ? DB FF
7DCDh  ff                   FFDCh:000Dh    P ? DB FF
7DCEh  ff                   FFDCh:000Eh    P ? DB FF
7DCFh  ff                   FFDCh:000Fh    P ? DB FF
7DD0h  ff                   FFDDh:0000h    P ? DB FF
7DD1h  ff                   FFDDh:0001h    P ? DB FF
7DD2h  ff                   FFDDh:0002h    P ? DB FF
7DD3h  ff                   FFDDh:0003h    P ? DB FF
7DD4h  ff                   FFDDh:0004h    P ? DB FF
7DD5h  ff                   FFDDh:0005h    P ? DB FF
7DD6h  ff                   FFDDh:0006h    P ? DB FF
7DD7h  ff                   FFDDh:0007h    P ? DB FF
7DD8h  ff                   FFDDh:0008h    P ? DB FF
7DD9h  ff                   FFDDh:0009h    P ? DB FF
7DDAh  ff                   FFDDh:000Ah    P ? DB FF
7DDBh  ff                   FFDDh:000Bh    P ? DB FF
7DDCh  ff                   FFDDh:000Ch    P ? DB FF
7DDDh  ff                   FFDDh:000Dh    P ? DB FF
7DDEh  ff                   FFDDh:000Eh    P ? DB FF
7DDFh  ff                   FFDDh:000Fh    P ? DB FF
7DE0h  ff                   FFDEh:0000h    P ? DB FF
7DE1h  ff                   FFDEh:0001h    P ? DB FF
7DE2h  ff                   FFDEh:0002h    P ? DB FF
7DE3h  ff                   FFDEh:0003h    P ? DB FF
7DE4h  ff                   FFDEh:0004h    P ? DB FF
7DE5h  ff                   FFDEh:0005h    P ? DB FF
7DE6h  ff                   FFDEh:0006h    P ? DB FF
7DE7h  ff                   FFDEh:0007h    P ? DB FF
7DE8h  ff                   FFDEh:0008h    P ? DB FF
7DE9h  ff                   FFDEh:0009h    P ? DB FF
7DEAh  ff                   FFDEh:000Ah    P ? DB FF
7DEBh  ff                   FFDEh:000Bh    P ? DB FF
7DECh  ff                   FFDEh:000Ch    P ? DB FF
7DEDh  ff                   FFDEh:000Dh    P ? DB FF
7DEEh  ff                   FFDEh:000Eh    P ? DB FF
7DEFh  ff                   FFDEh:000Fh    P ? DB FF
7DF0h  ff                   FFDFh:0000h    P ? DB FF
7DF1h  ff                   FFDFh:0001h    P ? DB FF
7DF2h  ff                   FFDFh:0002h    P ? DB FF
7DF3h  ff                   FFDFh:0003h    P ? DB FF
7DF4h  ff                   FFDFh:0004h    P ? DB FF
7DF5h  ff                   FFDFh:0005h    P ? DB FF
7DF6h  ff                   FFDFh:0006h    P ? DB FF
7DF7h  ff                   FFDFh:0007h    P ? DB FF
7DF8h  ff                   FFDFh:0008h    P ? DB FF
7DF9h  ff                   FFDFh:0009h    P ? DB FF
7DFAh  ff                   FFDFh:000Ah    P ? DB FF
7DFBh  ff                   FFDFh:000Bh    P ? DB FF
7DFCh  ff                   FFDFh:000Ch    P ? DB FF
7DFDh  ff                   FFDFh:000Dh    P ? DB FF
7DFEh  ff                   FFDFh:000Eh    P ? DB FF
7DFFh  ff                   FFDFh:000Fh    P ? DB FF
7E00h  ff                   FFE0h:0000h    P ? DB FF
7E01h  ff                   FFE0h:0001h    P ? DB FF
7E02h  ff                   FFE0h:0002h    P ? DB FF
7E03h  ff                   FFE0h:0003h    P ? DB FF
7E04h  ff                   FFE0h:0004h    P ? DB FF
7E05h  ff                   FFE0h:0005h    P ? DB FF
7E06h  ff                   FFE0h:0006h    P ? DB FF
7E07h  ff                   FFE0h:0007h    P ? DB FF
7E08h  ff                   FFE0h:0008h    P ? DB FF
7E09h  ff                   FFE0h:0009h    P ? DB FF
7E0Ah  ff                   FFE0h:000Ah    P ? DB FF
7E0Bh  ff                   FFE0h:000Bh    P ? DB FF
7E0Ch  ff                   FFE0h:000Ch    P ? DB FF
7E0Dh  ff                   FFE0h:000Dh    P ? DB FF
7E0Eh  ff                   FFE0h:000Eh    P ? DB FF
7E0Fh  ff                   FFE0h:000Fh    P ? DB FF
7E10h  ff                   FFE1h:0000h    P ? DB FF
7E11h  ff                   FFE1h:0001h    P ? DB FF
7E12h  ff                   FFE1h:0002h    P ? DB FF
7E13h  ff                   FFE1h:0003h    P ? DB FF
7E14h  ff                   FFE1h:0004h    P ? DB FF
7E15h  ff                   FFE1h:0005h    P ? DB FF
7E16h  ff                   FFE1h:0006h    P ? DB FF
7E17h  ff                   FFE1h:0007h    P ? DB FF
7E18h  ff                   FFE1h:0008h    P ? DB FF
7E19h  ff                   FFE1h:0009h    P ? DB FF
7E1Ah  ff                   FFE1h:000Ah    P ? DB FF
7E1Bh  ff                   FFE1h:000Bh    P ? DB FF
7E1Ch  ff                   FFE1h:000Ch    P ? DB FF
7E1Dh  ff                   FFE1h:000Dh    P ? DB FF
7E1Eh  ff                   FFE1h:000Eh    P ? DB FF
7E1Fh  ff                   FFE1h:000Fh    P ? DB FF
7E20h  ff                   FFE2h:0000h    P ? DB FF
7E21h  ff                   FFE2h:0001h    P ? DB FF
7E22h  ff                   FFE2h:0002h    P ? DB FF
7E23h  ff                   FFE2h:0003h    P ? DB FF
7E24h  ff                   FFE2h:0004h    P ? DB FF
7E25h  ff                   FFE2h:0005h    P ? DB FF
7E26h  ff                   FFE2h:0006h    P ? DB FF
7E27h  ff                   FFE2h:0007h    P ? DB FF
7E28h  ff                   FFE2h:0008h    P ? DB FF
7E29h  ff                   FFE2h:0009h    P ? DB FF
7E2Ah  ff                   FFE2h:000Ah    P ? DB FF
7E2Bh  ff                   FFE2h:000Bh    P ? DB FF
7E2Ch  ff                   FFE2h:000Ch    P ? DB FF
7E2Dh  ff                   FFE2h:000Dh    P ? DB FF
7E2Eh  ff                   FFE2h:000Eh    P ? DB FF
7E2Fh  ff                   FFE2h:000Fh    P ? DB FF
7E30h  ff                   FFE3h:0000h    P ? DB FF
7E31h  ff                   FFE3h:0001h    P ? DB FF
7E32h  ff                   FFE3h:0002h    P ? DB FF
7E33h  ff                   FFE3h:0003h    P ? DB FF
7E34h  ff                   FFE3h:0004h    P ? DB FF
7E35h  ff                   FFE3h:0005h    P ? DB FF
7E36h  ff                   FFE3h:0006h    P ? DB FF
7E37h  ff                   FFE3h:0007h    P ? DB FF
7E38h  ff                   FFE3h:0008h    P ? DB FF
7E39h  ff                   FFE3h:0009h    P ? DB FF
7E3Ah  ff                   FFE3h:000Ah    P ? DB FF
7E3Bh  ff                   FFE3h:000Bh    P ? DB FF
7E3Ch  ff                   FFE3h:000Ch    P ? DB FF
7E3Dh  ff                   FFE3h:000Dh    P ? DB FF
7E3Eh  ff                   FFE3h:000Eh    P ? DB FF
7E3Fh  ff                   FFE3h:000Fh    P ? DB FF
7E40h  ff                   FFE4h:0000h    P ? DB FF
7E41h  ff                   FFE4h:0001h    P ? DB FF
7E42h  ff                   FFE4h:0002h    P ? DB FF
7E43h  ff                   FFE4h:0003h    P ? DB FF
7E44h  ff                   FFE4h:0004h    P ? DB FF
7E45h  ff                   FFE4h:0005h    P ? DB FF
7E46h  ff                   FFE4h:0006h    P ? DB FF
7E47h  ff                   FFE4h:0007h    P ? DB FF
7E48h  ff                   FFE4h:0008h    P ? DB FF
7E49h  ff                   FFE4h:0009h    P ? DB FF
7E4Ah  ff                   FFE4h:000Ah    P ? DB FF
7E4Bh  ff                   FFE4h:000Bh    P ? DB FF
7E4Ch  ff                   FFE4h:000Ch    P ? DB FF
7E4Dh  ff                   FFE4h:000Dh    P ? DB FF
7E4Eh  ff                   FFE4h:000Eh    P ? DB FF
7E4Fh  ff                   FFE4h:000Fh    P ? DB FF
7E50h  ff                   FFE5h:0000h    P ? DB FF
7E51h  ff                   FFE5h:0001h    P ? DB FF
7E52h  ff                   FFE5h:0002h    P ? DB FF
7E53h  ff                   FFE5h:0003h    P ? DB FF
7E54h  ff                   FFE5h:0004h    P ? DB FF
7E55h  ff                   FFE5h:0005h    P ? DB FF
7E56h  ff                   FFE5h:0006h    P ? DB FF
7E57h  ff                   FFE5h:0007h    P ? DB FF
7E58h  ff                   FFE5h:0008h    P ? DB FF
7E59h  ff                   FFE5h:0009h    P ? DB FF
7E5Ah  ff                   FFE5h:000Ah    P ? DB FF
7E5Bh  ff                   FFE5h:000Bh    P ? DB FF
7E5Ch  ff                   FFE5h:000Ch    P ? DB FF
7E5Dh  ff                   FFE5h:000Dh    P ? DB FF
7E5Eh  ff                   FFE5h:000Eh    P ? DB FF
7E5Fh  ff                   FFE5h:000Fh    P ? DB FF
7E60h  ff                   FFE6h:0000h    P ? DB FF
7E61h  ff                   FFE6h:0001h    P ? DB FF
7E62h  ff                   FFE6h:0002h    P ? DB FF
7E63h  ff                   FFE6h:0003h    P ? DB FF
7E64h  ff                   FFE6h:0004h    P ? DB FF
7E65h  ff                   FFE6h:0005h    P ? DB FF
7E66h  ff                   FFE6h:0006h    P ? DB FF
7E67h  ff                   FFE6h:0007h    P ? DB FF
7E68h  ff                   FFE6h:0008h    P ? DB FF
7E69h  ff                   FFE6h:0009h    P ? DB FF
7E6Ah  ff                   FFE6h:000Ah    P ? DB FF
7E6Bh  ff                   FFE6h:000Bh    P ? DB FF
7E6Ch  ff                   FFE6h:000Ch    P ? DB FF
7E6Dh  ff                   FFE6h:000Dh    P ? DB FF
7E6Eh  ff                   FFE6h:000Eh    P ? DB FF
7E6Fh  ff                   FFE6h:000Fh    P ? DB FF
7E70h  ff                   FFE7h:0000h    P ? DB FF
7E71h  ff                   FFE7h:0001h    P ? DB FF
7E72h  ff                   FFE7h:0002h    P ? DB FF
7E73h  ff                   FFE7h:0003h    P ? DB FF
7E74h  ff                   FFE7h:0004h    P ? DB FF
7E75h  ff                   FFE7h:0005h    P ? DB FF
7E76h  ff                   FFE7h:0006h    P ? DB FF
7E77h  ff                   FFE7h:0007h    P ? DB FF
7E78h  ff                   FFE7h:0008h    P ? DB FF
7E79h  ff                   FFE7h:0009h    P ? DB FF
7E7Ah  ff                   FFE7h:000Ah    P ? DB FF
7E7Bh  ff                   FFE7h:000Bh    P ? DB FF
7E7Ch  ff                   FFE7h:000Ch    P ? DB FF
7E7Dh  ff                   FFE7h:000Dh    P ? DB FF
7E7Eh  ff                   FFE7h:000Eh    P ? DB FF
7E7Fh  ff                   FFE7h:000Fh    P ? DB FF
7E80h  ff                   FFE8h:0000h    P ? DB FF
7E81h  ff                   FFE8h:0001h    P ? DB FF
7E82h  ff                   FFE8h:0002h    P ? DB FF
7E83h  ff                   FFE8h:0003h    P ? DB FF
7E84h  ff                   FFE8h:0004h    P ? DB FF
7E85h  ff                   FFE8h:0005h    P ? DB FF
7E86h  ff                   FFE8h:0006h    P ? DB FF
7E87h  ff                   FFE8h:0007h    P ? DB FF
7E88h  ff                   FFE8h:0008h    P ? DB FF
7E89h  ff                   FFE8h:0009h    P ? DB FF
7E8Ah  ff                   FFE8h:000Ah    P ? DB FF
7E8Bh  ff                   FFE8h:000Bh    P ? DB FF
7E8Ch  ff                   FFE8h:000Ch    P ? DB FF
7E8Dh  ff                   FFE8h:000Dh    P ? DB FF
7E8Eh  ff                   FFE8h:000Eh    P ? DB FF
7E8Fh  ff                   FFE8h:000Fh    P ? DB FF
7E90h  ff                   FFE9h:0000h    P ? DB FF
7E91h  ff                   FFE9h:0001h    P ? DB FF
7E92h  ff                   FFE9h:0002h    P ? DB FF
7E93h  ff                   FFE9h:0003h    P ? DB FF
7E94h  ff                   FFE9h:0004h    P ? DB FF
7E95h  ff                   FFE9h:0005h    P ? DB FF
7E96h  ff                   FFE9h:0006h    P ? DB FF
7E97h  ff                   FFE9h:0007h    P ? DB FF
7E98h  ff                   FFE9h:0008h    P ? DB FF
7E99h  ff                   FFE9h:0009h    P ? DB FF
7E9Ah  ff                   FFE9h:000Ah    P ? DB FF
7E9Bh  ff                   FFE9h:000Bh    P ? DB FF
7E9Ch  ff                   FFE9h:000Ch    P ? DB FF
7E9Dh  ff                   FFE9h:000Dh    P ? DB FF
7E9Eh  ff                   FFE9h:000Eh    P ? DB FF
7E9Fh  ff                   FFE9h:000Fh    P ? DB FF
7EA0h  ff                   FFEAh:0000h    P ? DB FF
7EA1h  ff                   FFEAh:0001h    P ? DB FF
7EA2h  ff                   FFEAh:0002h    P ? DB FF
7EA3h  ff                   FFEAh:0003h    P ? DB FF
7EA4h  ff                   FFEAh:0004h    P ? DB FF
7EA5h  ff                   FFEAh:0005h    P ? DB FF
7EA6h  ff                   FFEAh:0006h    P ? DB FF
7EA7h  ff                   FFEAh:0007h    P ? DB FF
7EA8h  ff                   FFEAh:0008h    P ? DB FF
7EA9h  ff                   FFEAh:0009h    P ? DB FF
7EAAh  ff                   FFEAh:000Ah    P ? DB FF
7EABh  ff                   FFEAh:000Bh    P ? DB FF
7EACh  ff                   FFEAh:000Ch    P ? DB FF
7EADh  ff                   FFEAh:000Dh    P ? DB FF
7EAEh  ff                   FFEAh:000Eh    P ? DB FF
7EAFh  ff                   FFEAh:000Fh    P ? DB FF
7EB0h  ff                   FFEBh:0000h    P ? DB FF
7EB1h  ff                   FFEBh:0001h    P ? DB FF
7EB2h  ff                   FFEBh:0002h    P ? DB FF
7EB3h  ff                   FFEBh:0003h    P ? DB FF
7EB4h  ff                   FFEBh:0004h    P ? DB FF
7EB5h  ff                   FFEBh:0005h    P ? DB FF
7EB6h  ff                   FFEBh:0006h    P ? DB FF
7EB7h  ff                   FFEBh:0007h    P ? DB FF
7EB8h  ff                   FFEBh:0008h    P ? DB FF
7EB9h  ff                   FFEBh:0009h    P ? DB FF
7EBAh  ff                   FFEBh:000Ah    P ? DB FF
7EBBh  ff                   FFEBh:000Bh    P ? DB FF
7EBCh  ff                   FFEBh:000Ch    P ? DB FF
7EBDh  ff                   FFEBh:000Dh    P ? DB FF
7EBEh  ff                   FFEBh:000Eh    P ? DB FF
7EBFh  ff                   FFEBh:000Fh    P ? DB FF
7EC0h  ff                   FFECh:0000h    P ? DB FF
7EC1h  ff                   FFECh:0001h    P ? DB FF
7EC2h  ff                   FFECh:0002h    P ? DB FF
7EC3h  ff                   FFECh:0003h    P ? DB FF
7EC4h  ff                   FFECh:0004h    P ? DB FF
7EC5h  ff                   FFECh:0005h    P ? DB FF
7EC6h  ff                   FFECh:0006h    P ? DB FF
7EC7h  ff                   FFECh:0007h    P ? DB FF
7EC8h  ff                   FFECh:0008h    P ? DB FF
7EC9h  ff                   FFECh:0009h    P ? DB FF
7ECAh  ff                   FFECh:000Ah    P ? DB FF
7ECBh  ff                   FFECh:000Bh    P ? DB FF
7ECCh  ff                   FFECh:000Ch    P ? DB FF
7ECDh  ff                   FFECh:000Dh    P ? DB FF
7ECEh  ff                   FFECh:000Eh    P ? DB FF
7ECFh  ff                   FFECh:000Fh    P ? DB FF
7ED0h  ff                   FFEDh:0000h    P ? DB FF
7ED1h  ff                   FFEDh:0001h    P ? DB FF
7ED2h  ff                   FFEDh:0002h    P ? DB FF
7ED3h  ff                   FFEDh:0003h    P ? DB FF
7ED4h  ff                   FFEDh:0004h    P ? DB FF
7ED5h  ff                   FFEDh:0005h    P ? DB FF
7ED6h  ff                   FFEDh:0006h    P ? DB FF
7ED7h  ff                   FFEDh:0007h    P ? DB FF
7ED8h  ff                   FFEDh:0008h    P ? DB FF
7ED9h  ff                   FFEDh:0009h    P ? DB FF
7EDAh  ff                   FFEDh:000Ah    P ? DB FF
7EDBh  ff                   FFEDh:000Bh    P ? DB FF
7EDCh  ff                   FFEDh:000Ch    P ? DB FF
7EDDh  ff                   FFEDh:000Dh    P ? DB FF
7EDEh  ff                   FFEDh:000Eh    P ? DB FF
7EDFh  ff                   FFEDh:000Fh    P ? DB FF
7EE0h  ff                   FFEEh:0000h    P ? DB FF
7EE1h  ff                   FFEEh:0001h    P ? DB FF
7EE2h  ff                   FFEEh:0002h    P ? DB FF
7EE3h  ff                   FFEEh:0003h    P ? DB FF
7EE4h  ff                   FFEEh:0004h    P ? DB FF
7EE5h  ff                   FFEEh:0005h    P ? DB FF
7EE6h  ff                   FFEEh:0006h    P ? DB FF
7EE7h  ff                   FFEEh:0007h    P ? DB FF
7EE8h  ff                   FFEEh:0008h    P ? DB FF
7EE9h  ff                   FFEEh:0009h    P ? DB FF
7EEAh  ff                   FFEEh:000Ah    P ? DB FF
7EEBh  ff                   FFEEh:000Bh    P ? DB FF
7EECh  ff                   FFEEh:000Ch    P ? DB FF
7EEDh  ff                   FFEEh:000Dh    P ? DB FF
7EEEh  ff                   FFEEh:000Eh    P ? DB FF
7EEFh  ff                   FFEEh:000Fh    P ? DB FF
7EF0h  ff                   FFEFh:0000h    P ? DB FF
7EF1h  ff                   FFEFh:0001h    P ? DB FF
7EF2h  ff                   FFEFh:0002h    P ? DB FF
7EF3h  ff                   FFEFh:0003h    P ? DB FF
7EF4h  ff                   FFEFh:0004h    P ? DB FF
7EF5h  ff                   FFEFh:0005h    P ? DB FF
7EF6h  ff                   FFEFh:0006h    P ? DB FF
7EF7h  ff                   FFEFh:0007h    P ? DB FF
7EF8h  ff                   FFEFh:0008h    P ? DB FF
7EF9h  ff                   FFEFh:0009h    P ? DB FF
7EFAh  ff                   FFEFh:000Ah    P ? DB FF
7EFBh  ff                   FFEFh:000Bh    P ? DB FF
7EFCh  ff                   FFEFh:000Ch    P ? DB FF
7EFDh  ff                   FFEFh:000Dh    P ? DB FF
7EFEh  ff                   FFEFh:000Eh    P ? DB FF
7EFFh  ff                   FFEFh:000Fh    P ? DB FF
7F00h  ff                   FFF0h:0000h    P ? DB FF
7F01h  ff                   FFF0h:0001h    P ? DB FF
7F02h  ff                   FFF0h:0002h    P ? DB FF
7F03h  ff                   FFF0h:0003h    P ? DB FF
7F04h  ff                   FFF0h:0004h    P ? DB FF
7F05h  ff                   FFF0h:0005h    P ? DB FF
7F06h  ff                   FFF0h:0006h    P ? DB FF
7F07h  ff                   FFF0h:0007h    P ? DB FF
7F08h  ff                   FFF0h:0008h    P ? DB FF
7F09h  ff                   FFF0h:0009h    P ? DB FF
7F0Ah  ff                   FFF0h:000Ah    P ? DB FF
7F0Bh  ff                   FFF0h:000Bh    P ? DB FF
7F0Ch  ff                   FFF0h:000Ch    P ? DB FF
7F0Dh  ff                   FFF0h:000Dh    P ? DB FF
7F0Eh  ff                   FFF0h:000Eh    P ? DB FF
7F0Fh  ff                   FFF0h:000Fh    P ? DB FF
7F10h  ff                   FFF1h:0000h    P ? DB FF
7F11h  ff                   FFF1h:0001h    P ? DB FF
7F12h  ff                   FFF1h:0002h    P ? DB FF
7F13h  ff                   FFF1h:0003h    P ? DB FF
7F14h  ff                   FFF1h:0004h    P ? DB FF
7F15h  ff                   FFF1h:0005h    P ? DB FF
7F16h  ff                   FFF1h:0006h    P ? DB FF
7F17h  ff                   FFF1h:0007h    P ? DB FF
7F18h  ff                   FFF1h:0008h    P ? DB FF
7F19h  ff                   FFF1h:0009h    P ? DB FF
7F1Ah  ff                   FFF1h:000Ah    P ? DB FF
7F1Bh  ff                   FFF1h:000Bh    P ? DB FF
7F1Ch  ff                   FFF1h:000Ch    P ? DB FF
7F1Dh  ff                   FFF1h:000Dh    P ? DB FF
7F1Eh  ff                   FFF1h:000Eh    P ? DB FF
7F1Fh  ff                   FFF1h:000Fh    P ? DB FF
7F20h  ff                   FFF2h:0000h    P ? DB FF
7F21h  ff                   FFF2h:0001h    P ? DB FF
7F22h  ff                   FFF2h:0002h    P ? DB FF
7F23h  ff                   FFF2h:0003h    P ? DB FF
7F24h  ff                   FFF2h:0004h    P ? DB FF
7F25h  ff                   FFF2h:0005h    P ? DB FF
7F26h  ff                   FFF2h:0006h    P ? DB FF
7F27h  ff                   FFF2h:0007h    P ? DB FF
7F28h  ff                   FFF2h:0008h    P ? DB FF
7F29h  ff                   FFF2h:0009h    P ? DB FF
7F2Ah  ff                   FFF2h:000Ah    P ? DB FF
7F2Bh  ff                   FFF2h:000Bh    P ? DB FF
7F2Ch  ff                   FFF2h:000Ch    P ? DB FF
7F2Dh  ff                   FFF2h:000Dh    P ? DB FF
7F2Eh  ff                   FFF2h:000Eh    P ? DB FF
7F2Fh  ff                   FFF2h:000Fh    P ? DB FF
7F30h  ff                   FFF3h:0000h    P ? DB FF
7F31h  ff                   FFF3h:0001h    P ? DB FF
7F32h  ff                   FFF3h:0002h    P ? DB FF
7F33h  ff                   FFF3h:0003h    P ? DB FF
7F34h  ff                   FFF3h:0004h    P ? DB FF
7F35h  ff                   FFF3h:0005h    P ? DB FF
7F36h  ff                   FFF3h:0006h    P ? DB FF
7F37h  ff                   FFF3h:0007h    P ? DB FF
7F38h  ff                   FFF3h:0008h    P ? DB FF
7F39h  ff                   FFF3h:0009h    P ? DB FF
7F3Ah  ff                   FFF3h:000Ah    P ? DB FF
7F3Bh  ff                   FFF3h:000Bh    P ? DB FF
7F3Ch  ff                   FFF3h:000Ch    P ? DB FF
7F3Dh  ff                   FFF3h:000Dh    P ? DB FF
7F3Eh  ff                   FFF3h:000Eh    P ? DB FF
7F3Fh  ff                   FFF3h:000Fh    P ? DB FF
7F40h  ff                   FFF4h:0000h    P ? DB FF
7F41h  ff                   FFF4h:0001h    P ? DB FF
7F42h  ff                   FFF4h:0002h    P ? DB FF
7F43h  ff                   FFF4h:0003h    P ? DB FF
7F44h  ff                   FFF4h:0004h    P ? DB FF
7F45h  ff                   FFF4h:0005h    P ? DB FF
7F46h  ff                   FFF4h:0006h    P ? DB FF
7F47h  ff                   FFF4h:0007h    P ? DB FF
7F48h  ff                   FFF4h:0008h    P ? DB FF
7F49h  ff                   FFF4h:0009h    P ? DB FF
7F4Ah  ff                   FFF4h:000Ah    P ? DB FF
7F4Bh  ff                   FFF4h:000Bh    P ? DB FF
7F4Ch  ff                   FFF4h:000Ch    P ? DB FF
7F4Dh  ff                   FFF4h:000Dh    P ? DB FF
7F4Eh  ff                   FFF4h:000Eh    P ? DB FF
7F4Fh  ff                   FFF4h:000Fh    P ? DB FF
7F50h  ff                   FFF5h:0000h    P ? DB FF
7F51h  ff                   FFF5h:0001h    P ? DB FF
7F52h  ff                   FFF5h:0002h    P ? DB FF
7F53h  ff                   FFF5h:0003h    P ? DB FF
7F54h  ff                   FFF5h:0004h    P ? DB FF
7F55h  ff                   FFF5h:0005h    P ? DB FF
7F56h  ff                   FFF5h:0006h    P ? DB FF
7F57h  ff                   FFF5h:0007h    P ? DB FF
7F58h  ff                   FFF5h:0008h    P ? DB FF
7F59h  ff                   FFF5h:0009h    P ? DB FF
7F5Ah  ff                   FFF5h:000Ah    P ? DB FF
7F5Bh  ff                   FFF5h:000Bh    P ? DB FF
7F5Ch  ff                   FFF5h:000Ch    P ? DB FF
7F5Dh  ff                   FFF5h:000Dh    P ? DB FF
7F5Eh  ff                   FFF5h:000Eh    P ? DB FF
7F5Fh  ff                   FFF5h:000Fh    P ? DB FF
7F60h  ff                   FFF6h:0000h    P ? DB FF
7F61h  ff                   FFF6h:0001h    P ? DB FF
7F62h  ff                   FFF6h:0002h    P ? DB FF
7F63h  ff                   FFF6h:0003h    P ? DB FF
7F64h  ff                   FFF6h:0004h    P ? DB FF
7F65h  ff                   FFF6h:0005h    P ? DB FF
7F66h  ff                   FFF6h:0006h    P ? DB FF
7F67h  ff                   FFF6h:0007h    P ? DB FF
7F68h  ff                   FFF6h:0008h    P ? DB FF
7F69h  ff                   FFF6h:0009h    P ? DB FF
7F6Ah  ff                   FFF6h:000Ah    P ? DB FF
7F6Bh  ff                   FFF6h:000Bh    P ? DB FF
7F6Ch  ff                   FFF6h:000Ch    P ? DB FF
7F6Dh  ff                   FFF6h:000Dh    P ? DB FF
7F6Eh  ff                   FFF6h:000Eh    P ? DB FF
7F6Fh  ff                   FFF6h:000Fh    P ? DB FF
7F70h  ff                   FFF7h:0000h    P ? DB FF
7F71h  ff                   FFF7h:0001h    P ? DB FF
7F72h  ff                   FFF7h:0002h    P ? DB FF
7F73h  ff                   FFF7h:0003h    P ? DB FF
7F74h  ff                   FFF7h:0004h    P ? DB FF
7F75h  ff                   FFF7h:0005h    P ? DB FF
7F76h  ff                   FFF7h:0006h    P ? DB FF
7F77h  ff                   FFF7h:0007h    P ? DB FF
7F78h  ff                   FFF7h:0008h    P ? DB FF
7F79h  ff                   FFF7h:0009h    P ? DB FF
7F7Ah  ff                   FFF7h:000Ah    P ? DB FF
7F7Bh  ff                   FFF7h:000Bh    P ? DB FF
7F7Ch  ff                   FFF7h:000Ch    P ? DB FF
7F7Dh  ff                   FFF7h:000Dh    P ? DB FF
7F7Eh  ff                   FFF7h:000Eh    P ? DB FF
7F7Fh  ff                   FFF7h:000Fh    P ? DB FF

; --- [KODE] 7F80h-7FDFh  (fysisk FFF80h-FFFDFh, 96 B)  nået R=40 P=2  MOV=47% CTRL=0% DB=0% 1B=20% sjelden=7% FF=6% top=12% dist=78% ascii=16% memMOV=0% avgL=2.3 R=100% n=15 [statistik over 7F80h-7F9Fh] ---
7F80h  fa                   FFF8h:0000h    R CLI
7F81h  bc 01 00             FFF8h:0001h    R MOV SP, 0001
7F84h  bd 00 90             FFF8h:0004h    R MOV BP, 9000
7F87h  73 39                FFF8h:0007h    R JNC 7FC2
7F89h  81 cd 00 02          FFF8h:0009h    R OR BP, 0200
7F8Dh  ba 76 00             FFF8h:000Dh    R MOV DX, 0076
7F90h  b0 0e                FFF9h:0000h    R MOV AL, 0E
7F92h  ee                   FFF9h:0002h    R OUT DX, AL
7F93h  b8 ff ff             FFF9h:0003h    R MOV AX, FFFF
7F96h  b1 f0                FFF9h:0006h    R MOV CL, F0
7F98h  d2 e9                FFF9h:0008h    R SHR CL, CL
7F9Ah  48                   FFF9h:000Ah    R DEC AX
7F9Bh  75 f9                FFF9h:000Bh    R JNZ 7F96
7F9Dh  b0 01                FFF9h:000Dh    R MOV AL, 01
7F9Fh  f0 26 86 07          FFF9h:000Fh    R LOCK XCHG BYTE [ES:BX], AL
7FA3h  3c 01                FFFAh:0003h    R CMP AL, 01
7FA5h  74 f6                FFFAh:0005h    R JZ 7F9D
7FA7h  26 c6 47 01 03       FFFAh:0007h    R MOV BYTE [ES:BX+01], 03
7FACh  ba 40 02             FFFAh:000Ch    R MOV DX, 0240
7FAFh  ef                   FFFAh:000Fh    R OUT DX, AX
7FB0h  b8 00 00             FFFBh:0000h    R MOV AX, 0000
7FB3h  8e d8                FFFBh:0003h    R MOV DS, AX
7FB5h  bf 58 00             FFFBh:0005h    R MOV DI, 0058
7FB8h  89 1d                FFFBh:0008h    R MOV WORD [DI], BX
7FBAh  8c 45 02             FFFBh:000Ah    R MOV WORD [DI+02], ES
7FBDh  b9 e8 03             FFFBh:000Dh    R MOV CX, 03E8
7FC0h  e2 fe                FFFCh:0000h    R LOOP 7FC0
7FC2h  ba a0 ff             FFFCh:0002h    R MOV DX, FFA0
7FC5h  b8 38 f8             FFFCh:0005h    R MOV AX, F838
7FC8h  ef                   FFFCh:0008h    R OUT DX, AX
7FC9h  b8 3a 00             FFFCh:0009h    R MOV AX, 003A
7FCCh  ba a4 ff             FFFCh:000Ch    R MOV DX, FFA4
7FCFh  ef                   FFFCh:000Fh    R OUT DX, AX
7FD0h  b8 ba 90             FFFDh:0000h    R MOV AX, 90BA
7FD3h  ba a8 ff             FFFDh:0003h    R MOV DX, FFA8
7FD6h  ef                   FFFDh:0006h    R OUT DX, AX
7FD7h  ba a6 ff             FFFDh:0007h    R MOV DX, FFA6
7FDAh  b8 f8 01             FFFDh:000Ah    R MOV AX, 01F8
7FDDh  ef                   FFFDh:000Dh    R OUT DX, AX
7FDEh  ba a2 ff             FFFDh:000Eh    R MOV DX, FFA2

; --- [DATA] 7FE0h-7FFFh  (fysisk FFFE0h-FFFFFh, 32 B)  nået R=3 P=12  MOV=26% CTRL=0% DB=26% 1B=48% sjelden=0% FF=23% top=23% dist=40% ascii=6% memMOV=0% avgL=2.1 R=54% n=23 [statistik over 7FD0h-7FFFh] ---
7FE0h  ff b8 f8 3f ef ea 04 00 61 f9 ff ff ff ff ff ff |...?....a.......|
7FF0h  fa ea 00 00 f8 ff 01 ff 00 00 00 00 00 60 0f 00 |.............`..|

