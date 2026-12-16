; rc750-4.3.asm — genereret af tasks/rc759-bootprom/tools/disassemble_rom.py
; kilde: ROD398.bin + ROD399.bin (interleaved)
; kilde-URL: MAME mame/roms/rc750 -> lineær rekonstruktion scratch/rc750_v43_linear.rom
; crc32=731d2f46  size=32768  EPROM: ROD398 (lige plan) + ROD399 (ulige plan)
; reset-stub fil-offset: 32640   pointer-seeds: 360
; nåede 17105/18843 instruktionsoffset (90.8%) i 121 nåede blokke
;
; DOMME er STATISTISKE, ikke beviser. [DATA] kan alligevel indeholde kode
; (indirekte JMP/CALL[tab] følges ikke statisk); [UKLAR] kræver håndtjek.
; Nåelsemærke foran en instruktion: R = nået fra reset-vektoren (bevis),
; P = kun pointer-gæt (svagt), ;? = ikke nået (kan være data ELLER kode).
; Målte klassetal og tærskler: kommentaren over run_stats() i denne fil.
; ASM86/RASM86-konvention: tasks/rc75x-ccpm/ASSEMBLER_COMPATIBILITY.md

; --- [KODE] 0000h-001Fh  (fysisk F8000h-F801Fh, 32 B)  intet nået  MOV=0% CTRL=7% DB=0% 1B=14% sjelden=0% FF=6% top=9% dist=69% ascii=28% memMOV=0% avgL=2.3 R=0% n=14 [statistik over 0000h-001Fh] ---
0000h  c5 36 18 14 47 05 28 02 40 01 17 03 41 10 ff 18 ? |.6..G.(.@...A...|
0010h  14 4c 05 68 02 30 01 13 03 c1 10 ff 01 00 00 20 ? |.L.h.0......... |

; --- [DATA] 0020h-038Fh  (fysisk F8020h-F838Fh, 880 B)  nået R=0 P=355  MOV=0% CTRL=0% DB=16% 1B=28% sjelden=0% FF=12% top=29% dist=44% ascii=25% memMOV=0% avgL=1.9 R=0% n=25 [statistik over 0010h-003Fh] ---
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

; --- [DATA] 03C0h-057Fh  (fysisk F83C0h-F857Fh, 448 B)  nået R=0 P=237  MOV=0% CTRL=0% DB=18% 1B=23% sjelden=0% FF=4% top=35% dist=27% ascii=21% memMOV=0% avgL=2.0 R=0% n=22 [statistik over 03B0h-03DFh] ---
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
0500h  72 72 6f 72 03 3c 0c 51 f9 3c 0c 51 f9 48 0c 51 |rror.<.Q.<.Q.H.Q|
0510h  f9 3c 0c 51 f9 3c 0c 51 f9 3c 0c 51 f9 3c 0c 51 |.<.Q.<.Q.<.Q.<.Q|
0520h  f9 3c 0c 51 f9 5e 0c 51 f9 42 0c 51 f9 5e 0c 51 |.<.Q.^.Q.B.Q.^.Q|
0530h  f9 5e 0c 51 f9 5e 0c 51 f9 5e 0c 51 f9 5e 0c 51 |.^.Q.^.Q.^.Q.^.Q|
0540h  f9 5e 0c 51 f9 42 0c 51 f9 42 0c 51 f9 5e 0c 51 |.^.Q.B.Q.B.Q.^.Q|
0550h  f9 5e 0c 51 f9 5e 0c 51 f9 bb 04 51 f9 5e 0c 51 |.^.Q.^.Q...Q.^.Q|
0560h  f9 5e 0c 51 f9 e7 0b 51 f9 5e 0c 51 f9 5e 0c 51 |.^.Q...Q.^.Q.^.Q|
0570h  f9 5e 0c 51 f9 78 0b 51 f9 86 0b 51 f9 4b 05 51 |.^.Q.x.Q...Q.K.Q|

; --- [UKLAR] 0580h-05AFh  (fysisk F8580h-F85AFh, 48 B)  nået R=0 P=27  MOV=7% CTRL=0% DB=3% 1B=60% sjelden=0% FF=0% top=21% dist=48% ascii=46% memMOV=50% avgL=1.6 R=0% n=30 [statistik over 0570h-059Fh] ---
0581h  94                   F858h:0001h    P ? XCHG AX, SP
0582h  0b 51 f9             F858h:0002h    P ? OR DX, WORD [BX+DI-07]
0585h  b7 0b                F858h:0005h    P ? MOV BH, 0B
0587h  51                   F858h:0007h    P ? PUSH CX
0588h  f9                   F858h:0008h    P ? STC
0589h  cd 0b                F858h:0009h    P ? INT 0B
058Bh  51                   F858h:000Bh    P ? PUSH CX
058Ch  f9                   F858h:000Ch    P ? STC
058Dh  db                   F858h:000Dh    P ? DB DB
058Eh  0b 51 f9             F858h:000Eh    P ? OR DX, WORD [BX+DI-07]
0591h  a0 0b 51             F859h:0001h    P ? MOV AL, [510B]
0594h  f9                   F859h:0004h    P ? STC
0595h  3e                   F859h:0005h    P ? DS: BYTE [DS:BP+DI+6E], DL
0596h  3e 20 53 6e          F859h:0006h    P ? AND BYTE [DS:BP+DI+6E], DL
059Ah  6f                   F859h:000Ah    P ? OUTSW
059Bh  6f                   F859h:000Bh    P ? OUTSW
059Ch  70 65                F859h:000Ch    P ? JO 0603
059Eh  72 0d                F859h:000Eh    P ? JC 05AD
05A0h  0a 3e 3e 20          F85Ah:0000h    P ? OR BH, BYTE [203E]
05A4h  45                   F85Ah:0004h    P ? INC BP
05A5h  6e                   F85Ah:0005h    P ? OUTSB
05A6h  64                   F85Ah:0006h    P ? DB 64
05A7h  20 6f 66             F85Ah:0007h    P ? AND BYTE [BX+66], CH
05AAh  20 73 6e             F85Ah:000Ah    P ? AND BYTE [BP+DI+6E], DH
05ADh  6f                   F85Ah:000Dh    P ? OUTSW
05AEh  6f                   F85Ah:000Eh    P ? OUTSW
05AFh  70 65                F85Ah:000Fh    P ? JO 0616

; --- [DATA] 05B0h-08AFh  (fysisk F85B0h-F88AFh, 768 B)  nået R=0 P=476  MOV=0% CTRL=0% DB=4% 1B=30% sjelden=0% FF=0% top=17% dist=40% ascii=85% memMOV=0% avgL=2.1 R=0% n=23 [statistik over 05A0h-05CFh] ---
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
0660h  80 20 54 45 53 54 2c 20 56 2e 34 2e 33 20 2a 2a |. TEST, V.4.3 **|
0670h  2a 0d 2a 2a 2a 20 80 2c 20 50 43 2c 20 53 65 6c |*.*** ., PC, Sel|
0680h  66 74 65 73 74 2c 20 56 2e 34 2e 33 20 2a 2a 2a |ftest, V.4.3 ***|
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

; --- [DATA] 0930h-0EEFh  (fysisk F8930h-F8EEFh, 1472 B)  nået R=0 P=1008  MOV=0% CTRL=0% DB=0% 1B=18% sjelden=0% FF=0% top=21% dist=69% ascii=27% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 0920h-094Fh] ---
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
09D0h  20 65 72 72 6f 72 05 09 19 51 f9 38 32 35 39 20 | error...Q.8259 |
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
0C80h  04 0c 78 0b 51 f9 28 1e 51 f9 4b 05 51 f9 d1 1d |..x.Q.(.Q.K.Q...|
0C90h  51 f9 61 1e 51 f9 01 1e 51 f9 2f 1e 51 f9 d8 1d |Q.a.Q...Q./.Q...|
0CA0h  51 f9 18 14 4c 05 ea 02 40 01 17 03 c1 10 ff 18 |Q...L...@.......|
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
0DD0h  4f 41 44 45 52 20 20 76 65 72 73 69 6f 6e 20 34 |OADER  version 4|
0DE0h  2e 33 20 20 20 20 20 20 20 20 20 20 20 20 0d 0a |.3            ..|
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

; --- [DATA] 0F20h-151Fh  (fysisk F8F20h-F951Fh, 1536 B)  nået R=6 P=1000  MOV=0% CTRL=0% DB=0% 1B=27% sjelden=0% FF=0% top=69% dist=23% ascii=92% memMOV=0% avgL=1.9 R=0% n=26 [statistik over 0F10h-0F3Fh] ---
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
0FF0h  54 3a 20 03 00 00 00 00 00 00 00 00 00 00 00 00 |T: .............|
1000h  00 02 00 ff ff 00 00 00 00 00 00 00 00 00 1e 00 |................|
1010h  43 43 50 4d 20 20 20 20 53 59 53 00 00 00 00 00 |CCPM    SYS.....|
1020h  00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 |................|
1030h  00 00 00 65 72 72 6f 72 3a 20 34 32 20 20 20 20 |...error: 42    |
1040h  6c 6f 67 6f 6e 20 65 72 72 6f 72 20 20 20 20 20 |logon error     |
1050h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
1060h  0d 0a 65 72 72 6f 72 3a 20 34 32 20 20 20 20 4e |..error: 42    N|
1070h  44 4f 53 20 65 72 72 6f 72 20 28 6d 75 6c 74 69 |DOS error (multi|
1080h  73 65 63 74 6f 72 29 20 20 20 20 20 20 20 20 0d |sector)        .|
1090h  0a 65 72 72 6f 72 3a 20 34 32 20 20 20 20 6f 70 |.error: 42    op|
10A0h  65 6e 66 69 6c 65 20 65 72 72 6f 72 20 20 20 20 |enfile error    |
10B0h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 0d 0a |              ..|
10C0h  65 72 72 6f 72 3a 20 34 32 20 20 20 20 72 65 61 |error: 42    rea|
10D0h  64 66 69 6c 65 20 65 72 72 6f 72 20 20 20 20 20 |dfile error     |
10E0h  20 20 20 20 20 20 20 20 20 20 20 20 20 0d 0a 65 |             ..e|
10F0h  72 72 6f 72 3a 20 34 32 20 20 20 20 63 6c 6f 73 |rror: 42    clos|
1100h  65 66 69 6c 65 20 65 72 72 6f 72 20 20 20 20 20 |efile error     |
1110h  20 20 20 20 20 20 20 20 20 20 20 20 0d 0a 65 72 |            ..er|
1120h  72 6f 72 3a 20 34 31 20 20 20 20 74 72 61 6e 73 |ror: 41    trans|
1130h  6d 69 73 73 69 6f 6e 20 65 72 72 6f 72 20 20 20 |mission error   |
1140h  20 20 20 20 20 20 20 20 20 20 20 0d 0a 65 72 72 |           ..err|
1150h  6f 72 3a 20 34 33 20 20 20 20 6e 6f 64 65 20 20 |or: 43    node  |
1160h  63 6f 6e 66 6c 69 63 74 20 65 72 72 6f 72 20 20 |conflict error  |
1170h  20 20 20 20 20 20 20 20 20 20 0d 0a 65 72 72 6f |          ..erro|
1180h  72 3a 20 34 34 20 20 20 20 6e 6f 20 63 6f 6e 6e |r: 44    no conn|
1190h  65 63 74 69 6f 6e 20 74 6f 20 73 65 72 76 65 72 |ection to server|
11A0h  20 20 20 20 20 20 20 20 20 0d 0a 65 72 72 6f 72 |         ..error|
11B0h  3a 20 34 35 20 20 20 20 6e 6f 20 4e 44 4f 53 2d |: 45    no NDOS-|
11C0h  61 6e 73 77 65 72 20 66 72 6f 6d 20 73 65 72 76 |answer from serv|
11D0h  65 72 20 20 20 20 20 20 0d 0a 65 72 72 6f 72 3a |er      ..error:|
11E0h  20 34 32 20 20 20 20 4e 44 4f 53 20 65 72 72 6f | 42    NDOS erro|
11F0h  72 20 28 62 75 66 73 69 7a 65 29 20 20 20 20 20 |r (bufsize)     |
1200h  20 20 20 20 20 20 20 0d 0a 65 72 72 6f 72 3a 20 |       ..error: |
1210h  34 36 20 20 20 20 45 74 68 65 72 6e 65 74 20 63 |46    Ethernet c|
1220h  6f 6e 74 72 6f 6c 6c 65 72 20 69 6e 69 74 69 61 |ontroller initia|
1230h  6c 69 7a 61 74 69 6f 6e 20 65 72 72 6f 72 0d 0a |lization error..|
1240h  65 72 72 6f 72 3a 20 34 37 20 20 20 20 4f 70 65 |error: 47    Ope|
1250h  72 61 74 69 6e 67 20 53 79 73 74 65 6d 20 74 6f |rating System to|
1260h  6f 20 62 69 67 20 20 20 20 20 20 20 20 0d 0a ff |o big        ...|
1270h  00 00 00 00 00 00 66 00 47 aa 17 61 60 47 aa 17 |......f.G..a`G..|
1280h  61 10 a1 0a 00 00 00 00 41 02 00 00 00 00 00 02 |a.......A.......|
1290h  02 50 41 53 53 57 4f 52 44 02 43 43 50 4d 20 20 |.PASSWORD.CCPM  |
12A0h  20 20 00 00 00 00 00 00 00 00 00 00 00 00 00 1d |  ..............|
12B0h  ff 3c 31 3e 20 4c 6f 63 61 6c 20 6e 6f 64 65 20 |.<1> Local node |
12C0h  69 64 2e 20 20 20 20 20 20 20 20 20 20 20 20 20 |id.             |
12D0h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
12E0h  20 20 20 20 20 20 20 0d 0a 00 31 1e ff 3c 32 3e |       ...1..<2>|
12F0h  20 53 65 72 76 65 72 20 6e 6f 64 65 20 69 64 2e | Server node id.|
1300h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
1310h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
1320h  20 20 20 0d 0a 00 32 19 ff 3c 33 3e 20 4c 6f 61 |   ...2..<3> Loa|
1330h  64 20 6d 65 64 69 75 6d 20 20 3c 73 65 65 20 62 |d medium  <see b|
1340h  65 6c 6f 77 3e 20 20 20 20 20 20 20 20 20 20 20 |elow>           |
1350h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 0d |               .|
1360h  0a 06 33 0b ff 3c 34 3e 20 44 6f 77 6e 6c 69 6e |..3..<4> Downlin|
1370h  65 2d 6c 6f 61 64 20 66 69 6c 65 6e 61 6d 65 20 |e-load filename |
1380h  3c 74 79 70 65 20 69 73 3a 20 2e 53 59 53 3e 20 |<type is: .SYS> |
1390h  20 20 20 20 20 20 20 20 20 20 20 0d 0a 02 34 01 |           ...4.|
13A0h  ff 3c 35 3e 20 4d 61 63 68 69 6e 65 20 69 64 65 |.<5> Machine ide|
13B0h  6e 74 69 66 69 63 61 74 69 6f 6e 20 20 20 20 20 |ntification     |
13C0h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
13D0h  20 20 4b 42 4e 3a 20 0d 0a 03 35 05 ff 3c 36 3e |  KBN: ...5..<6>|
13E0h  20 6d 61 63 68 69 6e 65 20 53 65 72 69 61 6c 20 | machine Serial |
13F0h  4e 75 6d 62 65 72 20 20 20 20 20 20 20 20 20 20 |Number          |
1400h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
1410h  20 20 20 0d 0a 04 36 0f 0f 3c 45 3e 20 45 78 69 |   ...6..<E> Exi|
1420h  74 20 61 6e 64 20 55 70 64 61 74 65 20 20 20 20 |t and Update    |
1430h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 |                |
1440h  20 20 20 20 20 20 20 20 20 20 20 20 20 20 20 0d |               .|
1450h  0a 05 45 ff 43 6f 6e 66 69 67 75 72 61 74 69 6f |..E.Configuratio|
1460h  6e 20 6f 66 20 4e 65 74 20 50 61 72 61 6d 65 74 |n of Net Paramet|
1470h  65 72 73 3a 0d 0a 59 0d 0a 4e 0d 0a 20 43 43 50 |ers:..Y..N.. CCP|
1480h  4d 0d 0a 53 65 6c 65 63 74 3a 20 20 0d 0a 54 79 |M..Select:  ..Ty|
1490h  70 65 20 6e 65 77 20 76 61 6c 75 65 20 61 6e 64 |pe new value and|
14A0h  20 70 72 65 73 73 20 3c 52 45 54 55 52 4e 3e 0d | press <RETURN>.|
14B0h  0a 20 20 20 41 76 61 69 6c 61 62 6c 65 20 6c 6f |.   Available lo|
14C0h  61 64 6d 65 64 69 61 3a 20 20 20 20 20 20 20 20 |admedia:        |
14D0h  20 20 20 20 20 0d 0a 20 20 20 44 6f 77 6e 6c 69 |     ..   Downli|
14E0h  6e 65 2d 6c 6f 61 64 3a 20 4e 20 20 20 20 20 20 |ne-load: N      |
14F0h  20 20 20 0d 0a 20 20 20 44 69 73 6b 73 3a 20 20 |   ..   Disks:  |
1500h  20 20 20 20 20 20 20 ff ff ff ff ff ff ff ff ff |       .........|
1510h  00 f8 00 00 ba 38 ff b8 3f 00 ef ba 3a ff ef ba |.....8..?...:...|

; --- [KODE] 1520h-154Fh  (fysisk F9520h-F954Fh, 48 B)  nået R=19 P=2  MOV=56% CTRL=0% DB=0% 1B=40% sjelden=0% FF=6% top=15% dist=46% ascii=12% memMOV=0% avgL=1.9 R=92% n=25 [statistik over 1510h-153Fh] ---
1522h  b8 cd 00             F952h:0002h    R MOV AX, 00CD
1525h  ef                   F952h:0005h    R OUT DX, AX
1526h  ba 76 00             F952h:0006h    R MOV DX, 0076
1529h  b0 82                F952h:0009h    R MOV AL, 82
152Bh  ee                   F952h:000Bh    R OUT DX, AL
152Ch  b0 0d                F952h:000Ch    R MOV AL, 0D
152Eh  ee                   F952h:000Eh    R OUT DX, AL
152Fh  b0 0f                F952h:000Fh    R MOV AL, 0F
1531h  ee                   F953h:0001h    R OUT DX, AL
1532h  b0 08                F953h:0002h    R MOV AL, 08
1534h  ee                   F953h:0004h    R OUT DX, AL
1535h  b0 0b                F953h:0005h    R MOV AL, 0B
1537h  ee                   F953h:0007h    R OUT DX, AL
1538h  ba 70 00             F953h:0008h    R MOV DX, 0070
153Bh  b0 1b                F953h:000Bh    R MOV AL, 1B
153Dh  ee                   F953h:000Dh    R OUT DX, AL
153Eh  b0 9f                F953h:000Eh    R MOV AL, 9F
1540h  bf 35 00             F954h:0000h    R MOV DI, 0035
1543h  eb 15                F954h:0003h    R JMPS 155A
1545h  b0 bf bf 3c 00 eb 0e                            ? |...<...|
154Ch  b0 df                F954h:000Ch    P MOV AL, DF
154Eh  bf 43 00             F954h:000Eh    P MOV DI, 0043

; --- [DATA] 1550h-155Fh  (fysisk F9550h-F955Fh, 16 B)  nået R=3 P=1  MOV=48% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=17% dist=50% ascii=15% memMOV=0% avgL=2.3 R=56% n=21 [statistik over 1540h-156Fh] ---
1550h  00 eb 07 b0 ff bf 6e 00 eb 00 86 e0 e4 56 b9 1e |......n......V..|

; --- [KODE] 1560h-157Fh  (fysisk F9560h-F957Fh, 32 B)  nået R=13 P=0  MOV=38% CTRL=0% DB=0% 1B=0% sjelden=0% FF=4% top=17% dist=44% ascii=10% memMOV=0% avgL=2.3 R=75% n=21 [statistik over 1550h-157Fh] ---
1561h  e2 fe                F956h:0001h    R LOOP 1561
1563h  b0 00                F956h:0003h    R MOV AL, 00
1565h  e6 5c                F956h:0005h    R OUT 5C, AL
1567h  b9 1e 00             F956h:0007h    R MOV CX, 001E
156Ah  e2 fe                F956h:000Ah    R LOOP 156A
156Ch  86 e0                F956h:000Ch    R XCHG AL, AH
156Eh  e6 5a                F956h:000Eh    R OUT 5A, AL
1570h  b9 1e 00             F957h:0000h    R MOV CX, 001E
1573h  e2 fe                F957h:0003h    R LOOP 1573
1575h  e6 56                F957h:0005h    R OUT 56, AL
1577h  b9 1e 00             F957h:0007h    R MOV CX, 001E
157Ah  e2 fe                F957h:000Ah    R LOOP 157A
157Ch  ff e7                F957h:000Ch    R JMP DI
157Eh  ba 10                                           ? |..|

; --- [DATA] 1580h-15AFh  (fysisk F9580h-F95AFh, 48 B)  nået R=0 P=16  MOV=54% CTRL=0% DB=0% 1B=29% sjelden=0% FF=4% top=17% dist=46% ascii=8% memMOV=0% avgL=2.0 R=29% n=24 [statistik over 1570h-159Fh] ---
1580h  02 b0 47 ee b0 19 ba 00 00 ee b0 20 ba 02 00 ee |..G........ ....|
1590h  b0 00 ee b0 1d ee b0 ed ee ba 50 ff b8 00 00 ef |..........P.....|
15A0h  83 c2 02 b8 a0 0f ef 83 c2 02 ef 83 c2 02 b0 30 |...............0|

; --- [UKLAR] 15B0h-15BFh  (fysisk F95B0h-F95BFh, 16 B)  nået R=0 P=9  MOV=30% CTRL=0% DB=0% 1B=17% sjelden=0% FF=4% top=8% dist=54% ascii=19% memMOV=0% avgL=2.1 R=0% n=23 [statistik over 15A0h-15CFh] ---
15B0h  e6 46                F95Bh:0000h    P ? OUT 46, AL
15B2h  b0 ff                F95Bh:0002h    P ? MOV AL, FF
15B4h  e6 40                F95Bh:0004h    P ? OUT 40, AL
15B6h  b8 02 c0             F95Bh:0006h    P ? MOV AX, C002
15B9h  ef                   F95Bh:0009h    P ? OUT DX, AX
15BAh  b0 7f                F95Bh:000Ah    P ? MOV AL, 7F
15BCh  e6 40                F95Bh:000Ch    P ? OUT 40, AL
15BEh  ba 56 ff             F95Bh:000Eh    P ? MOV DX, FF56

; --- [KODE] 15C0h-15EFh  (fysisk F95C0h-F95EFh, 48 B)  nået R=0 P=20  MOV=36% CTRL=0% DB=0% 1B=9% sjelden=0% FF=6% top=8% dist=60% ascii=25% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 15B0h-15DFh] ---
15C1h  ed                   F95Ch:0001h    P IN AX, DX
15C2h  a9 20 00             F95Ch:0002h    P TEST AX, 0020
15C5h  74 fa                F95Ch:0005h    P JZ 15C1
15C7h  b0 00                F95Ch:0007h    P MOV AL, 00
15C9h  e6 46                F95Ch:0009h    P OUT 46, AL
15CBh  e4 40                F95Ch:000Bh    P IN AL, 40
15CDh  86 c4                F95Ch:000Dh    P XCHG AH, AL
15CFh  e4 40                F95Ch:000Fh    P IN AL, 40
15D1h  86 c4                F95Dh:0001h    P XCHG AH, AL
15D3h  8b d8                F95Dh:0003h    P MOV BX, AX
15D5h  b8 ff 7f             F95Dh:0005h    P MOV AX, 7FFF
15D8h  2b c3                F95Dh:0008h    P SUB AX, BX
15DAh  bb 08 00             F95Dh:000Ah    P MOV BX, 0008
15DDh  3d b8 24             F95Dh:000Dh    P CMP AX, 24B8
15E0h  72 03                F95Eh:0000h    P JC 15E5
15E2h  bb 06 00             F95Eh:0002h    P MOV BX, 0006
15E5h  b9 1a 00             F95Eh:0005h    P MOV CX, 001A
15E8h  83 fb 08             F95Eh:0008h    P CMP BX, +08
15EBh  74 03                F95Eh:000Bh    P JZ 15F0
15EDh  b9 14 00             F95Eh:000Dh    P MOV CX, 0014

; --- [DATA] 15F0h-164Fh  (fysisk F95F0h-F964Fh, 96 B)  nået R=0 P=49  MOV=43% CTRL=0% DB=0% 1B=29% sjelden=0% FF=4% top=15% dist=50% ascii=10% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 15E0h-160Fh] ---
15F0h  ba 50 ff b8 00 00 ef 83 c2 02 8b c1 ef 83 c2 02 |.P..............|
1600h  48 ef 83 c2 02 b8 03 c0 ef ba 58 ff b8 00 00 ef |H.........X.....|
1610h  83 c2 02 b8 e8 03 ef 83 c2 02 ef 83 c2 02 b8 02 |................|
1620h  c0 ef b0 36 ba 46 00 ee b0 76 ee b0 b2 ee ba 40 |...6.F...v.....@|
1630h  00 b0 1a ee b0 00 ee ba 42 00 b0 1a ee b0 00 ee |........B.......|
1640h  ba 44 00 b8 50 c3 ee 86 c4 ee bb 73 01 e9 00 00 |.D..P......s....|

; --- [UKLAR] 1650h-166Fh  (fysisk F9650h-F966Fh, 32 B)  nået R=0 P=13  MOV=55% CTRL=0% DB=0% 1B=20% sjelden=0% FF=2% top=21% dist=69% ascii=21% memMOV=18% avgL=2.4 R=0% n=20 [statistik over 1640h-166Fh] ---
1650h  2e a1 00 00          F965h:0000h    P ? MOV AX, [CS:0000]
1654h  8e c0                F965h:0004h    P ? MOV ES, AX
1656h  bf 02 00             F965h:0006h    P ? MOV DI, 0002
1659h  ba 36 00             F965h:0009h    P ? MOV DX, 0036
165Ch  b9 02 00             F965h:000Ch    P ? MOV CX, 0002
165Fh  26 8a 05             F965h:000Fh    P ? MOV AL, BYTE [ES:DI]
1662h  3c ff                F966h:0002h    P ? CMP AL, FF
1664h  74 04                F966h:0004h    P ? JZ 166A
1666h  ee                   F966h:0006h    P ? OUT DX, AL
1667h  47                   F966h:0007h    P ? INC DI
1668h  eb f5                F966h:0008h    P ? JMPS 165F
166Ah  bf 0f 00             F966h:000Ah    P ? MOV DI, 000F
166Dh  ba 34 00             F966h:000Dh    P ? MOV DX, 0034

; --- [KODE] 1670h-168Fh  (fysisk F9670h-F968Fh, 32 B)  nået R=0 P=10  MOV=41% CTRL=0% DB=0% 1B=18% sjelden=0% FF=4% top=12% dist=71% ascii=15% memMOV=0% avgL=2.1 R=0% n=22 [statistik over 1660h-168Fh] ---
1670h  e2 ed                F967h:0000h    P LOOP 165F
1672h  e4 72                F967h:0002h    P IN AL, 72
1674h  a8 80                F967h:0004h    P TEST AL, 80
1676h  75 09                F967h:0006h    P JNZ 1681
1678h  ba 36 00             F967h:0008h    P MOV DX, 0036
167Bh  b0 05                F967h:000Bh    P MOV AL, 05
167Dh  ee                   F967h:000Dh    P OUT DX, AL
167Eh  b0 aa                F967h:000Eh    P MOV AL, AA
1680h  ee                   F968h:0000h    P OUT DX, AL
1681h  ff e3                F968h:0001h    P JMP BX
1683h  bb 00 00 b9 10 00 b0 f0 ba 80 01 03 d3          ? |.............|

; --- [UKLAR] 1690h-16CFh  (fysisk F9690h-F96CFh, 64 B)  nået R=0 P=5  MOV=41% CTRL=0% DB=0% 1B=18% sjelden=0% FF=2% top=17% dist=75% ascii=10% memMOV=11% avgL=2.3 R=0% n=22 [statistik over 1680h-16AFh] ---
1690h  ee f6 d0 43 43 e2 f4 f7 c5 00 02 75 17 b8 00 00 ? |...CC......u....|
16A0h  8b d8 b9 08 00 8e c0 26 89 07 e2 fb 05 00 10 3d ? |.......&.......=|
16B0h  00 00 75 ee 2e a1 00 00 8e d8 bb 71 06 b9 ff ff ? |..u........q....|
16C0h  bf d8 05 e9 00 00                               ? |......|
16C6h  e4 72                F96Ch:0006h    P ? IN AL, 72
16C8h  a8 80                F96Ch:0008h    P ? TEST AL, 80
16CAh  75 1e                F96Ch:000Ah    P ? JNZ 16EA
16CCh  ba 36 00             F96Ch:000Ch    P ? MOV DX, 0036
16CFh  b0 10                F96Ch:000Fh    P ? MOV AL, 10

; --- [KODE] 16D0h-170Fh  (fysisk F96D0h-F970Fh, 64 B)  nået R=0 P=32  MOV=29% CTRL=0% DB=0% 1B=21% sjelden=0% FF=0% top=10% dist=67% ascii=31% memMOV=14% avgL=2.0 R=0% n=24 [statistik over 16C0h-16EFh] ---
16D1h  ee                   F96Dh:0001h    P OUT DX, AL
16D2h  ec                   F96Dh:0002h    P IN AL, DX
16D3h  a8 08                F96Dh:0003h    P TEST AL, 08
16D5h  74 13                F96Dh:0005h    P JZ 16EA
16D7h  24 24                F96Dh:0007h    P AND AL, 24
16D9h  3c 24                F96Dh:0009h    P CMP AL, 24
16DBh  75 f2                F96Dh:000Bh    P JNZ 16CF
16DDh  ba 32 00             F96Dh:000Dh    P MOV DX, 0032
16E0h  8a 07                F96Eh:0000h    P MOV AL, BYTE [BX]
16E2h  ee                   F96Eh:0002h    P OUT DX, AL
16E3h  3c 0a                F96Eh:0003h    P CMP AL, 0A
16E5h  74 03                F96Eh:0005h    P JZ 16EA
16E7h  43                   F96Eh:0007h    P INC BX
16E8h  e2 dc                F96Eh:0008h    P LOOP 16C6
16EAh  ba 36 00             F96Eh:000Ah    P MOV DX, 0036
16EDh  b0 28                F96Eh:000Dh    P MOV AL, 28
16EFh  ee                   F96Eh:000Fh    P OUT DX, AL
16F0h  ff e7                F96Fh:0000h    P JMP DI
16F2h  e4 72                F96Fh:0002h    P IN AL, 72
16F4h  a8 80                F96Fh:0004h    P TEST AL, 80
16F6h  75 43                F96Fh:0006h    P JNZ 173B
16F8h  b4 02                F96Fh:0008h    P MOV AH, 02
16FAh  b7 03                F96Fh:000Ah    P MOV BH, 03
16FCh  8a dd                F96Fh:000Ch    P MOV BL, CH
16FEh  d0 c5                F96Fh:000Eh    P ROL CH, 1
1700h  d0 c5                F970h:0000h    P ROL CH, 1
1702h  d0 c5                F970h:0002h    P ROL CH, 1
1704h  d0 c5                F970h:0004h    P ROL CH, 1
1706h  fe cf                F970h:0006h    P DEC BH
1708h  74 2b                F970h:0008h    P JZ 1735
170Ah  80 e5 0f             F970h:000Ah    P AND CH, 0F
170Dh  80 fd 0a             F970h:000Dh    P CMP CH, 0A

; --- [UKLAR] 1710h-171Fh  (fysisk F9710h-F971Fh, 16 B)  nået R=0 P=7  MOV=18% CTRL=0% DB=0% 1B=9% sjelden=0% FF=0% top=12% dist=69% ascii=27% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 1700h-172Fh] ---
1710h  73 05                F971h:0000h    P ? JNC 1717
1712h  80 c5 30             F971h:0002h    P ? ADD CH, 30
1715h  eb 03                F971h:0005h    P ? JMPS 171A
1717h  80 c5 37             F971h:0007h    P ? ADD CH, 37
171Ah  ba 36 00             F971h:000Ah    P ? MOV DX, 0036
171Dh  b0 10                F971h:000Dh    P ? MOV AL, 10
171Fh  ee                   F971h:000Fh    P ? OUT DX, AL

; --- [KODE] 1720h-187Fh  (fysisk F9720h-F987Fh, 352 B)  nået R=0 P=179  MOV=35% CTRL=0% DB=0% 1B=13% sjelden=0% FF=0% top=6% dist=65% ascii=29% memMOV=0% avgL=2.1 R=0% n=23 [statistik over 1710h-173Fh] ---
1720h  ec                   F972h:0000h    P IN AL, DX
1721h  a8 08                F972h:0001h    P TEST AL, 08
1723h  74 16                F972h:0003h    P JZ 173B
1725h  24 24                F972h:0005h    P AND AL, 24
1727h  3c 24                F972h:0007h    P CMP AL, 24
1729h  75 ef                F972h:0009h    P JNZ 171A
172Bh  8a c5                F972h:000Bh    P MOV AL, CH
172Dh  ba 32 00             F972h:000Dh    P MOV DX, 0032
1730h  ee                   F973h:0000h    P OUT DX, AL
1731h  8a eb                F973h:0001h    P MOV CH, BL
1733h  eb d1                F973h:0003h    P JMPS 1706
1735h  8a e9                F973h:0005h    P MOV CH, CL
1737h  fe cc                F973h:0007h    P DEC AH
1739h  75 bf                F973h:0009h    P JNZ 16FA
173Bh  ba 36 00             F973h:000Bh    P MOV DX, 0036
173Eh  b0 28                F973h:000Eh    P MOV AL, 28
1740h  ee                   F974h:0000h    P OUT DX, AL
1741h  ff e7                F974h:0001h    P JMP DI
1743h  50                   F974h:0003h    P PUSH AX
1744h  52                   F974h:0004h    P PUSH DX
1745h  86 c4                F974h:0005h    P XCHG AH, AL
1747h  e4 72                F974h:0007h    P IN AL, 72
1749h  a8 80                F974h:0009h    P TEST AL, 80
174Bh  75 17                F974h:000Bh    P JNZ 1764
174Dh  ba 36 00             F974h:000Dh    P MOV DX, 0036
1750h  b0 10                F975h:0000h    P MOV AL, 10
1752h  ee                   F975h:0002h    P OUT DX, AL
1753h  ec                   F975h:0003h    P IN AL, DX
1754h  a8 08                F975h:0004h    P TEST AL, 08
1756h  74 0c                F975h:0006h    P JZ 1764
1758h  24 24                F975h:0008h    P AND AL, 24
175Ah  3c 24                F975h:000Ah    P CMP AL, 24
175Ch  75 ef                F975h:000Ch    P JNZ 174D
175Eh  86 c4                F975h:000Eh    P XCHG AH, AL
1760h  ba 32 00             F976h:0000h    P MOV DX, 0032
1763h  ee                   F976h:0003h    P OUT DX, AL
1764h  ba 36 00             F976h:0004h    P MOV DX, 0036
1767h  b0 28                F976h:0007h    P MOV AL, 28
1769h  ee                   F976h:0009h    P OUT DX, AL
176Ah  5a                   F976h:000Ah    P POP DX
176Bh  58                   F976h:000Bh    P POP AX
176Ch  c3                   F976h:000Ch    P RETN
176Dh  52                   F976h:000Dh    P PUSH DX
176Eh  ba 36 00             F976h:000Eh    P MOV DX, 0036
1771h  ec                   F977h:0001h    P IN AL, DX
1772h  a8 01                F977h:0002h    P TEST AL, 01
1774h  74 fb                F977h:0004h    P JZ 1771
1776h  ba 32 00             F977h:0006h    P MOV DX, 0032
1779h  ec                   F977h:0009h    P IN AL, DX
177Ah  24 7f                F977h:000Ah    P AND AL, 7F
177Ch  3c 61                F977h:000Ch    P CMP AL, 61
177Eh  72 02                F977h:000Eh    P JC 1782
1780h  2c 20                F978h:0000h    P SUB AL, 20
1782h  5a                   F978h:0002h    P POP DX
1783h  c3                   F978h:0003h    P RETN
1784h  50                   F978h:0004h    P PUSH AX
1785h  53                   F978h:0005h    P PUSH BX
1786h  52                   F978h:0006h    P PUSH DX
1787h  06                   F978h:0007h    P PUSH ES
1788h  a1 3c 01             F978h:0008h    P MOV AX, [013C]
178Bh  8e c0                F978h:000Bh    P MOV ES, AX
178Dh  bb 00 20             F978h:000Dh    P MOV BX, 2000
1790h  b0 01                F979h:0000h    P MOV AL, 01
1792h  f0 26 86 07          F979h:0002h    P LOCK XCHG BYTE [ES:BX], AL
1796h  3c 01                F979h:0006h    P CMP AL, 01
1798h  74 f6                F979h:0008h    P JZ 1790
179Ah  43                   F979h:000Ah    P INC BX
179Bh  26 c6 07 01          F979h:000Bh    P MOV BYTE [ES:BX], 01
179Fh  43                   F979h:000Fh    P INC BX
17A0h  b0 40                F97Ah:0000h    P MOV AL, 40
17A2h  f7 06 2d 01 00 20    F97Ah:0002h    P TEST WORD [012D], 2000
17A8h  74 02                F97Ah:0008h    P JZ 17AC
17AAh  b0 c0                F97Ah:000Ah    P MOV AL, C0
17ACh  26 88 07             F97Ah:000Ch    P MOV BYTE [ES:BX], AL
17AFh  ba 40 02             F97Ah:000Fh    P MOV DX, 0240
17B2h  ef                   F97Bh:0002h    P OUT DX, AX
17B3h  07                   F97Bh:0003h    P POP ES
17B4h  5a                   F97Bh:0004h    P POP DX
17B5h  5b                   F97Bh:0005h    P POP BX
17B6h  58                   F97Bh:0006h    P POP AX
17B7h  c3                   F97Bh:0007h    P RETN
17B8h  50                   F97Bh:0008h    P PUSH AX
17B9h  51                   F97Bh:0009h    P PUSH CX
17BAh  56                   F97Bh:000Ah    P PUSH SI
17BBh  57                   F97Bh:000Bh    P PUSH DI
17BCh  06                   F97Bh:000Ch    P PUSH ES
17BDh  1e                   F97Bh:000Dh    P PUSH DS
17BEh  55                   F97Bh:000Eh    P PUSH BP
17BFh  2e a1 02 00          F97Bh:000Fh    P MOV AX, [CS:0002]
17C3h  8e d8                F97Ch:0003h    P MOV DS, AX
17C5h  bd 37 01             F97Ch:0005h    P MOV BP, 0137
17C8h  3e 8b 46 00          F97Ch:0008h    P MOV AX, WORD [DS:BP+00]
17CCh  80 fc 18             F97Ch:000Ch    P CMP AH, 18
17CFh  73 28                F97Ch:000Fh    P JNC 17F9
17D1h  80 fc 17             F97Dh:0001h    P CMP AH, 17
17D4h  72 4e                F97Dh:0004h    P JC 1824
17D6h  fe cc                F97Dh:0006h    P DEC AH
17D8h  3e 89 46 00          F97Dh:0008h    P MOV WORD [DS:BP+00], AX
17DCh  be 44 31             F97Dh:000Ch    P MOV SI, 3144
17DFh  bf a4 30             F97Dh:000Fh    P MOV DI, 30A4
17E2h  b9 df 06             F97Eh:0002h    P MOV CX, 06DF
17E5h  fc                   F97Eh:0005h    P CLD
17E6h  a1 3c 01             F97Eh:0006h    P MOV AX, [013C]
17E9h  8e c0                F97Eh:0009h    P MOV ES, AX
17EBh  8e d8                F97Eh:000Bh    P MOV DS, AX
17EDh  eb 00                F97Eh:000Dh    P JMPS 17EF
17EFh  f3 a5                F97Eh:000Fh    P REP MOVSW
17F1h  b0 20                F97Fh:0001h    P MOV AL, 20
17F3h  26 88 47 04          F97Fh:0003h    P MOV BYTE [ES:BX+04], AL
17F7h  eb 2b                F97Fh:0007h    P JMPS 1824
17F9h  80 fc 2f             F97Fh:0009h    P CMP AH, 2F
17FCh  72 26                F97Fh:000Ch    P JC 1824
17FEh  80 fc 30             F97Fh:000Eh    P CMP AH, 30
1801h  73 21                F980h:0001h    P JNC 1824
1803h  fe cc                F980h:0003h    P DEC AH
1805h  3e 89 46 00          F980h:0005h    P MOV WORD [DS:BP+00], AX
1809h  be 44 41             F980h:0009h    P MOV SI, 4144
180Ch  bf a4 40             F980h:000Ch    P MOV DI, 40A4
180Fh  b9 df 06             F980h:000Fh    P MOV CX, 06DF
1812h  fc                   F981h:0002h    P CLD
1813h  a1 3c 01             F981h:0003h    P MOV AX, [013C]
1816h  8e c0                F981h:0006h    P MOV ES, AX
1818h  8e d8                F981h:0008h    P MOV DS, AX
181Ah  eb 00                F981h:000Ah    P JMPS 181C
181Ch  f3 a5                F981h:000Ch    P REP MOVSW
181Eh  b0 20                F981h:000Eh    P MOV AL, 20
1820h  26 88 47 04          F982h:0000h    P MOV BYTE [ES:BX+04], AL
1824h  5d                   F982h:0004h    P POP BP
1825h  1f                   F982h:0005h    P POP DS
1826h  07                   F982h:0006h    P POP ES
1827h  5f                   F982h:0007h    P POP DI
1828h  5e                   F982h:0008h    P POP SI
1829h  59                   F982h:0009h    P POP CX
182Ah  58                   F982h:000Ah    P POP AX
182Bh  c3                   F982h:000Bh    P RETN
182Ch  1e                   F982h:000Ch    P PUSH DS
182Dh  55                   F982h:000Dh    P PUSH BP
182Eh  2e a1 02 00          F982h:000Eh    P MOV AX, [CS:0002]
1832h  8e d8                F983h:0002h    P MOV DS, AX
1834h  bd 37 01             F983h:0004h    P MOV BP, 0137
1837h  3e 8b 46 00          F983h:0007h    P MOV AX, WORD [DS:BP+00]
183Bh  5d                   F983h:000Bh    P POP BP
183Ch  1f                   F983h:000Ch    P POP DS
183Dh  c3                   F983h:000Dh    P RETN
183Eh  53                   F983h:000Eh    P PUSH BX
183Fh  1e                   F983h:000Fh    P PUSH DS
1840h  55                   F984h:0000h    P PUSH BP
1841h  3c 50                F984h:0001h    P CMP AL, 50
1843h  72 06                F984h:0003h    P JC 184B
1845h  2c 50                F984h:0005h    P SUB AL, 50
1847h  fe c4                F984h:0007h    P INC AH
1849h  eb f6                F984h:0009h    P JMPS 1841
184Bh  2e 8b 1e 02 00       F984h:000Bh    P MOV BX, WORD [CS:0002]
1850h  8e db                F985h:0000h    P MOV DS, BX
1852h  bd 37 01             F985h:0002h    P MOV BP, 0137
1855h  3e 89 46 00          F985h:0005h    P MOV WORD [DS:BP+00], AX
1859h  5d                   F985h:0009h    P POP BP
185Ah  1f                   F985h:000Ah    P POP DS
185Bh  5b                   F985h:000Bh    P POP BX
185Ch  c3                   F985h:000Ch    P RETN
185Dh  50                   F985h:000Dh    P PUSH AX
185Eh  53                   F985h:000Eh    P PUSH BX
185Fh  52                   F985h:000Fh    P PUSH DX
1860h  1e                   F986h:0000h    P PUSH DS
1861h  06                   F986h:0001h    P PUSH ES
1862h  55                   F986h:0002h    P PUSH BP
1863h  2e 8b 1e 02 00       F986h:0003h    P MOV BX, WORD [CS:0002]
1868h  8e db                F986h:0008h    P MOV DS, BX
186Ah  8b 1e 3c 01          F986h:000Ah    P MOV BX, WORD [013C]
186Eh  8e c3                F986h:000Eh    P MOV ES, BX
1870h  bd 37 01             F987h:0000h    P MOV BP, 0137
1873h  bb 00 30             F987h:0003h    P MOV BX, 3000
1876h  3e 8b 56 00          F987h:0006h    P MOV DX, WORD [DS:BP+00]
187Ah  80 fe 30             F987h:000Ah    P CMP DH, 30
187Dh  75 07                F987h:000Dh    P JNZ 1886
187Fh  bb 00 50             F987h:000Fh    P MOV BX, 5000

; --- [UKLAR] 1880h-188Fh  (fysisk F9880h-F988Fh, 16 B)  nået R=0 P=6  MOV=38% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=15% dist=52% ascii=27% memMOV=17% avgL=3.1 R=0% n=16 [statistik over 1870h-189Fh] ---
1882h  b6 00                F988h:0002h    P ? MOV DH, 00
1884h  eb 0b                F988h:0004h    P ? JMPS 1891
1886h  80 fe 18             F988h:0006h    P ? CMP DH, 18
1889h  72 06                F988h:0009h    P ? JC 1891
188Bh  bb 00 40             F988h:000Bh    P ? MOV BX, 4000
188Eh  80 ee 18             F988h:000Eh    P ? SUB DH, 18

; --- [KODE] 1890h-193Fh  (fysisk F9890h-F993Fh, 176 B)  nået R=0 P=79  MOV=12% CTRL=12% DB=0% 1B=0% sjelden=0% FF=0% top=12% dist=58% ascii=25% memMOV=0% avgL=3.0 R=0% n=16 [statistik over 1880h-18AFh] ---
1891h  f7 06 2d 01 00 01    F989h:0001h    P TEST WORD [012D], 0100
1897h  75 12                F989h:0007h    P JNZ 18AB
1899h  f7 06 2d 01 00 80    F989h:0009h    P TEST WORD [012D], 8000
189Fh  75 07                F989h:000Fh    P JNZ 18A8
18A1h  80 3e 20 01 00       F98Ah:0001h    P CMP BYTE [0120], 00
18A6h  74 03                F98Ah:0006h    P JZ 18AB
18A8h  e8 98 fe             F98Ah:0008h    P CALL 1743
18ABh  3c 0a                F98Ah:000Bh    P CMP AL, 0A
18ADh  75 0c                F98Ah:000Dh    P JNZ 18BB
18AFh  e8 7a ff             F98Ah:000Fh    P CALL 182C
18B2h  32 c0                F98Bh:0002h    P XOR AL, AL
18B4h  fe c4                F98Bh:0004h    P INC AH
18B6h  e8 85 ff             F98Bh:0006h    P CALL 183E
18B9h  eb 30                F98Bh:0009h    P JMPS 18EB
18BBh  02 da                F98Bh:000Bh    P ADD BL, DL
18BDh  02 da                F98Bh:000Dh    P ADD BL, DL
18BFh  81 c3 a0 00          F98Bh:000Fh    P ADD BX, 00A0
18C3h  fe ce                F98Ch:0003h    P DEC DH
18C5h  80 fe 00             F98Ch:0005h    P CMP DH, 00
18C8h  7d f5                F98Ch:0008h    P JGE 18BF
18CAh  81 eb a0 00          F98Ch:000Ah    P SUB BX, 00A0
18CEh  8a e0                F98Ch:000Eh    P MOV AH, AL
18D0h  80 e4 7f             F98Dh:0000h    P AND AH, 7F
18D3h  80 fc 61             F98Dh:0003h    P CMP AH, 61
18D6h  72 05                F98Dh:0006h    P JC 18DD
18D8h  80 ec 20             F98Dh:0008h    P SUB AH, 20
18DBh  8a c4                F98Dh:000Bh    P MOV AL, AH
18DDh  26 88 47 04          F98Dh:000Dh    P MOV BYTE [ES:BX+04], AL
18E1h  e8 48 ff             F98Eh:0001h    P CALL 182C
18E4h  40                   F98Eh:0004h    P INC AX
18E5h  e8 56 ff             F98Eh:0005h    P CALL 183E
18E8h  e8 cd fe             F98Eh:0008h    P CALL 17B8
18EBh  5d                   F98Eh:000Bh    P POP BP
18ECh  07                   F98Eh:000Ch    P POP ES
18EDh  1f                   F98Eh:000Dh    P POP DS
18EEh  5a                   F98Eh:000Eh    P POP DX
18EFh  5b                   F98Eh:000Fh    P POP BX
18F0h  58                   F98Fh:0000h    P POP AX
18F1h  c3                   F98Fh:0001h    P RETN
18F2h  50                   F98Fh:0002h    P PUSH AX
18F3h  53                   F98Fh:0003h    P PUSH BX
18F4h  51                   F98Fh:0004h    P PUSH CX
18F5h  8b c8                F98Fh:0005h    P MOV CX, AX
18F7h  b4 02                F98Fh:0007h    P MOV AH, 02
18F9h  b7 03                F98Fh:0009h    P MOV BH, 03
18FBh  8a dd                F98Fh:000Bh    P MOV BL, CH
18FDh  d0 c5                F98Fh:000Dh    P ROL CH, 1
18FFh  d0 c5                F98Fh:000Fh    P ROL CH, 1
1901h  d0 c5                F990h:0001h    P ROL CH, 1
1903h  d0 c5                F990h:0003h    P ROL CH, 1
1905h  fe cf                F990h:0005h    P DEC BH
1907h  74 19                F990h:0007h    P JZ 1922
1909h  80 e5 0f             F990h:0009h    P AND CH, 0F
190Ch  80 fd 0a             F990h:000Ch    P CMP CH, 0A
190Fh  73 05                F990h:000Fh    P JNC 1916
1911h  80 c5 30             F991h:0001h    P ADD CH, 30
1914h  eb 03                F991h:0004h    P JMPS 1919
1916h  80 c5 37             F991h:0006h    P ADD CH, 37
1919h  8a c5                F991h:0009h    P MOV AL, CH
191Bh  e8 3f ff             F991h:000Bh    P CALL 185D
191Eh  8a eb                F991h:000Eh    P MOV CH, BL
1920h  eb e3                F992h:0000h    P JMPS 1905
1922h  8a e9                F992h:0002h    P MOV CH, CL
1924h  fe cc                F992h:0004h    P DEC AH
1926h  75 d1                F992h:0006h    P JNZ 18F9
1928h  59                   F992h:0008h    P POP CX
1929h  5b                   F992h:0009h    P POP BX
192Ah  58                   F992h:000Ah    P POP AX
192Bh  c3                   F992h:000Bh    P RETN
192Ch  10 27 e8 03 64 00 0a 00 01 00 00 00 53 52       ? |.'..d.......SR|
193Ah  56                   F993h:000Ah    P PUSH SI
193Bh  be 00 00             F993h:000Bh    P MOV SI, 0000
193Eh  2b d2                F993h:000Eh    P SUB DX, DX

; --- [UKLAR] 1940h-194Fh  (fysisk F9940h-F994Fh, 16 B)  nået R=0 P=7  MOV=19% CTRL=8% DB=0% 1B=42% sjelden=0% FF=2% top=15% dist=75% ascii=35% memMOV=20% avgL=1.9 R=0% n=26 [statistik over 1930h-195Fh] ---
1940h  2e f7 bc 1c 04       F994h:0000h    P ? IDIV WORD [CS:SI+041C]
1945h  b3 30                F994h:0005h    P ? MOV BL, 30
1947h  02 c3                F994h:0007h    P ? ADD AL, BL
1949h  e8 11 ff             F994h:0009h    P ? CALL 185D
194Ch  46                   F994h:000Ch    P ? INC SI
194Dh  46                   F994h:000Dh    P ? INC SI
194Eh  8b c2                F994h:000Eh    P ? MOV AX, DX

; --- [KODE] 1950h-1A9Fh  (fysisk F9950h-F9A9Fh, 336 B)  nået R=0 P=83  MOV=23% CTRL=12% DB=0% 1B=42% sjelden=0% FF=2% top=4% dist=81% ascii=31% memMOV=33% avgL=1.9 R=0% n=26 [statistik over 1940h-196Fh] ---
1950h  83 fe 0a             F995h:0000h    P CMP SI, +0A
1953h  75 e9                F995h:0003h    P JNZ 193E
1955h  5e                   F995h:0005h    P POP SI
1956h  5a                   F995h:0006h    P POP DX
1957h  5b                   F995h:0007h    P POP BX
1958h  c3                   F995h:0008h    P RETN
1959h  50                   F995h:0009h    P PUSH AX
195Ah  53                   F995h:000Ah    P PUSH BX
195Bh  51                   F995h:000Bh    P PUSH CX
195Ch  1e                   F995h:000Ch    P PUSH DS
195Dh  8b d8                F995h:000Dh    P MOV BX, AX
195Fh  2e a1 00 00          F995h:000Fh    P MOV AX, [CS:0000]
1963h  8e d8                F996h:0003h    P MOV DS, AX
1965h  8a 07                F996h:0005h    P MOV AL, BYTE [BX]
1967h  e8 f3 fe             F996h:0007h    P CALL 185D
196Ah  3c 0a                F996h:000Ah    P CMP AL, 0A
196Ch  74 03                F996h:000Ch    P JZ 1971
196Eh  43                   F996h:000Eh    P INC BX
196Fh  e2 f4                F996h:000Fh    P LOOP 1965
1971h  1f                   F997h:0001h    P POP DS
1972h  59                   F997h:0002h    P POP CX
1973h  5b                   F997h:0003h    P POP BX
1974h  58                   F997h:0004h    P POP AX
1975h  c3                   F997h:0005h    P RETN
1976h  1e                   F997h:0006h    P PUSH DS
1977h  06                   F997h:0007h    P PUSH ES
1978h  2e 8e 1e 02 00       F997h:0008h    P MOV DS, WORD [CS:0002]
197Dh  2e 8e 06 00 00       F997h:000Dh    P MOV ES, WORD [CS:0000]
1982h  80 3e 32 01 ff       F998h:0002h    P CMP BYTE [0132], FF
1987h  74 05                F998h:0007h    P JZ 198E
1989h  fb                   F998h:0009h    P STI
198Ah  f4                   F998h:000Ah    P HLT
198Bh  fa eb f4                                        ? |...|
198Eh  c6 06 32 01 00       F998h:000Eh    P MOV BYTE [0132], 00
1993h  a0 33 01             F999h:0003h    P MOV AL, [0133]
1996h  07                   F999h:0006h    P POP ES
1997h  1f                   F999h:0007h    P POP DS
1998h  c3                   F999h:0008h    P RETN
1999h  3c 0e 75 0d 80 3e 2f 01 02 72 06 e8 f2 07 e9 51 ? |<.u..>/..r.....Q|
19A9h  0a 3c 1d 75 04 fe 06 2f 01 3c 9d                ? |.<.u.../.<.|
19B4h  75 04                F99Bh:0004h    P JNZ 19BA
19B6h  fe 0e 2f 01          F99Bh:0006h    P DEC BYTE [012F]
19BAh  3c 37                F99Bh:000Ah    P CMP AL, 37
19BCh  75 04                F99Bh:000Ch    P JNZ 19C2
19BEh  fe 06 2f 01          F99Bh:000Eh    P INC BYTE [012F]
19C2h  3c b7                F99Ch:0002h    P CMP AL, B7
19C4h  75 04                F99Ch:0004h    P JNZ 19CA
19C6h  fe 0e 2f 01          F99Ch:0006h    P DEC BYTE [012F]
19CAh  c3                   F99Ch:000Ah    P RETN
19CBh  1e 06 50 53 52 2e a1 02 00 8e d8 2e a1 00 00 8e ? |..PSR...........|
19DBh  c0 ba 20 00 ec a2 34 01 80 3e 3b 01 ff 74 58 e8 ? |.. ...4..>;..tX.|
19EBh  ac ff 80 3e 65 00 aa 75 07 f6 d0 a2 65 00 eb 0a ? |...>e..u....e...|
19FBh  80 3e 66 00 ff 75 0d a2 66 00 c6 06 32 01 00 e8 ? |.>f..u..f...2...|
1A0Bh  3e 00 eb 33 bb 27 04 26 8a 27 80 fc 00 75 05 e8 ? |>..3.'.&.'...u..|
1A1Bh  2e 00 eb 23 3a c4 74 04 43 43 eb eb 43 26 8a 07 ? |...#:.t.CC..C&..|
1A2Bh  a2 33 01 f7 06 2d 01 00 20 75 07 3c 20 74 03 a2 ? |.3...-.. u.< t..|
1A3Bh  67 00 c6 06 32 01 ff e8 54 07 5a 5b 58 07 1f cf ? |g...2...T.Z[X...|
1A4Bh  3c 80 72 05 3c e4 73 01 c3 b8 a0 0f e8 1a 00 c3 ? |<.r.<.s.........|
1A5Bh  50                   F9A5h:000Bh    P PUSH AX
1A5Ch  e8 0e fd             F9A5h:000Ch    P CALL 176D
1A5Fh  50                   F9A5h:000Fh    P PUSH AX
1A60h  e4 72                F9A6h:0000h    P IN AL, 72
1A62h  a8 80                F9A6h:0002h    P TEST AL, 80
1A64h  58                   F9A6h:0004h    P POP AX
1A65h  75 08                F9A6h:0005h    P JNZ 1A6F
1A67h  c6 06 32 01 ff       F9A6h:0007h    P MOV BYTE [0132], FF
1A6Ch  a2 33 01             F9A6h:000Ch    P MOV [0133], AL
1A6Fh  e8 0a 07             F9A6h:000Fh    P CALL 217C
1A72h  58                   F9A7h:0002h    P POP AX
1A73h  cf                   F9A7h:0003h    P IRET
1A74h  50                   F9A7h:0004h    P PUSH AX
1A75h  52                   F9A7h:0005h    P PUSH DX
1A76h  50                   F9A7h:0006h    P PUSH AX
1A77h  ba 58 ff             F9A7h:0007h    P MOV DX, FF58
1A7Ah  b8 00 00             F9A7h:000Ah    P MOV AX, 0000
1A7Dh  ef                   F9A7h:000Dh    P OUT DX, AX
1A7Eh  83 c2 02             F9A7h:000Eh    P ADD DX, +02
1A81h  58                   F9A8h:0001h    P POP AX
1A82h  ef                   F9A8h:0002h    P OUT DX, AX
1A83h  83 c2 02             F9A8h:0003h    P ADD DX, +02
1A86h  ef                   F9A8h:0006h    P OUT DX, AX
1A87h  83 c2 02             F9A8h:0007h    P ADD DX, +02
1A8Ah  b8 03 c0             F9A8h:000Ah    P MOV AX, C003
1A8Dh  ef                   F9A8h:000Dh    P OUT DX, AX
1A8Eh  b8 10 27             F9A8h:000Eh    P MOV AX, 2710
1A91h  e8 eb 07             F9A9h:0001h    P CALL 227F
1A94h  b8 02 c0             F9A9h:0004h    P MOV AX, C002
1A97h  ef                   F9A9h:0007h    P OUT DX, AX
1A98h  5a                   F9A9h:0008h    P POP DX
1A99h  58                   F9A9h:0009h    P POP AX
1A9Ah  c3                   F9A9h:000Ah    P RETN
1A9Bh  03 00 e0 00 e0                                  ? |.....|

; --- [DATA] 1AA0h-1ABFh  (fysisk F9AA0h-F9ABFh, 32 B)  nået R=0 P=8  MOV=7% CTRL=7% DB=0% 1B=48% sjelden=0% FF=0% top=27% dist=58% ascii=25% memMOV=0% avgL=1.7 R=0% n=27 [statistik over 1A90h-1ABFh] ---
1AA0h  00 e0 02 00 e0 00 d0 00 b0 01 00 b0 00 90 00 70 |...............p|
1AB0h  00 00 70 00 50 00 30 50 53 51 57 06 9c fd 32 c0 |..p.P.0PSQW...2.|

; --- [UKLAR] 1AC0h-1ACFh  (fysisk F9AC0h-F9ACFh, 16 B)  nået R=0 P=8  MOV=18% CTRL=0% DB=0% 1B=50% sjelden=0% FF=8% top=12% dist=62% ascii=23% memMOV=0% avgL=1.7 R=0% n=28 [statistik over 1AB0h-1ADFh] ---
1AC0h  bf ff ff             F9ACh:0000h    P ? MOV DI, FFFF
1AC3h  8e c2                F9ACh:0003h    P ? MOV ES, DX
1AC5h  b9 10 00             F9ACh:0005h    P ? MOV CX, 0010
1AC8h  aa                   F9ACh:0008h    P ? STOSB
1AC9h  fe c0                F9ACh:0009h    P ? INC AL
1ACBh  e2 fb                F9ACh:000Bh    P ? LOOP 1AC8
1ACDh  32 c0                F9ACh:000Dh    P ? XOR AL, AL
1ACFh  bf ff ff             F9ACh:000Fh    P ? MOV DI, FFFF

; --- [KODE] 1AD0h-1B2Fh  (fysisk F9AD0h-F9B2Fh, 96 B)  nået R=0 P=16  MOV=29% CTRL=4% DB=0% 1B=46% sjelden=0% FF=10% top=10% dist=65% ascii=12% memMOV=0% avgL=1.8 R=0% n=28 [statistik over 1AC0h-1AEFh] ---
1AD2h  b9 10 00             F9ADh:0002h    P MOV CX, 0010
1AD5h  ae                   F9ADh:0005h    P SCASB
1AD6h  75 0c                F9ADh:0006h    P JNZ 1AE4
1AD8h  fe c0                F9ADh:0008h    P INC AL
1ADAh  e2 f9                F9ADh:000Ah    P LOOP 1AD5
1ADCh  9d                   F9ADh:000Ch    P POPF
1ADDh  f8                   F9ADh:000Dh    P CLC
1ADEh  07                   F9ADh:000Eh    P POP ES
1ADFh  5f                   F9ADh:000Fh    P POP DI
1AE0h  59                   F9AEh:0000h    P POP CX
1AE1h  5b                   F9AEh:0001h    P POP BX
1AE2h  58                   F9AEh:0002h    P POP AX
1AE3h  c3                   F9AEh:0003h    P RETN
1AE4h  9d                   F9AEh:0004h    P POPF
1AE5h  f9                   F9AEh:0005h    P STC
1AE6h  eb f6                F9AEh:0006h    P JMPS 1ADE
1AE8h  fa b8 00 f0 8e c0 bb ff ff b8 00 40 d1 e0 48 8b ? |...........@..H.|
1AF8h  d3 2b d0 4b 33 c0 8b c8 26 8b 0f 02 e5 02 c1 4b ? |.+.K3...&......K|
1B08h  4b 3b da 73 f3 3d 00 00 74 4d 8b c8 2e a1 02 00 ? |K;.s.=..tM......|
1B18h  8e d8 89 0e 25 01 c6 06 20 01 01 2e a1 00 00 8e ? |....%... .......|
1B28h  d8 bf 1f 06 e9 c3 fb bb                         ? |........|

; --- [UKLAR] 1B30h-1B3Fh  (fysisk F9B30h-F9B3Fh, 16 B)  intet nået  MOV=65% CTRL=0% DB=0% 1B=6% sjelden=6% FF=4% top=10% dist=65% ascii=19% memMOV=27% avgL=2.8 R=0% n=17 [statistik over 1B20h-1B4Fh] ---
1B30h  8f 04 b9 ff ff bf 7e 07 e9 8b fb fa a1 3c 01 8e ? |......~......<..|

; --- [KODE] 1B40h-1B4Fh  (fysisk F9B40h-F9B4Fh, 16 B)  intet nået  MOV=59% CTRL=0% DB=0% 1B=18% sjelden=6% FF=4% top=12% dist=75% ascii=27% memMOV=40% avgL=2.7 R=0% n=17 [statistik over 1B30h-1B5Fh] ---
1B40h  c0 bb 00 20 b0 01 f0 26 86 07 3c 01 74 f6 26 c6 ? |... ...&..<.t.&.|

; --- [UKLAR] 1B50h-1B5Fh  (fysisk F9B50h-F9B5Fh, 16 B)  intet nået  MOV=61% CTRL=0% DB=0% 1B=11% sjelden=6% FF=0% top=10% dist=75% ascii=25% memMOV=27% avgL=2.7 R=0% n=18 [statistik over 1B40h-1B6Fh] ---
1B50h  47 01 03 ba 40 02 ef 8b 2e 2d 01 8b 26 30 01 fd ? |G...@....-..&0..|

; --- [KODE] 1B60h-1B7Fh  (fysisk F9B60h-F9B7Fh, 32 B)  intet nået  MOV=40% CTRL=0% DB=0% 1B=25% sjelden=0% FF=6% top=6% dist=67% ascii=19% memMOV=25% avgL=2.3 R=0% n=20 [statistik over 1B50h-1B7Fh] ---
1B60h  b8 aa 55 b1 02 ba 00 f0 8e c2 bf fe 7f f7 d0 f7 ? |..U.............|
1B70h  d0 ab 83 ff fe 73 0e ab 83 ff fe 73 08 ab 83 ff ? |.....s.....s....|

; --- [UKLAR] 1B80h-1BBFh  (fysisk F9B80h-F9BBFh, 64 B)  intet nået  MOV=18% CTRL=0% DB=0% 1B=18% sjelden=0% FF=6% top=12% dist=60% ascii=19% memMOV=0% avgL=2.1 R=0% n=22 [statistik over 1B70h-1B9Fh] ---
1B80h  fe 73 02 eb ea 8e da be fe 7f b8 aa 55 80 f9 02 ? |.s..........U...|
1B90h  74 02 f7 d0 8b d0 ad 3b c2 75 2e 83 fe fe 73 18 ? |t......;.u....s.|
1BA0h  ad 3b c2 75 24 83 fe fe 73 0e ad 3b c2 75 1a 83 ? |.;.u$...s..;.u..|
1BB0h  fe fe 73 04 f7 d2 eb de fe c9 80 f9 00 74 07 b8 ? |..s..........t..|

; --- [KODE] 1BC0h-1C0Fh  (fysisk F9BC0h-F9C0Fh, 80 B)  nået R=0 P=1  MOV=40% CTRL=0% DB=0% 1B=10% sjelden=0% FF=0% top=10% dist=71% ascii=12% memMOV=12% avgL=2.4 R=0% n=20 [statistik over 1BB0h-1BDFh] ---
1BC0h  aa 55 f7 d0 eb 9f e9 ba 00 46 46 8e d2 8e c0 2e ? |.U.......FF.....|
1BD0h  a1 00 00 8e d8 bb a6 04 b9 11 00 bf d1 06 e9 e5 ? |................|
1BE0h  fa bb a0 06 b9 08 00 bf dd 06 e9 d9 fa b9 00 f0 ? |................|
1BF0h  2e a1 02 00 8e d8 89 0e 27 01 c6 06 20 01 02 2e ? |........'... ...|
1C00h  a1 00 00 8e d8 bf fb 06 e9 e7 fa bb b8 04       ? |..............|
1C0Eh  b9 01 00             F9C0h:000Eh    P MOV CX, 0001

; --- [UKLAR] 1C10h-1C1Fh  (fysisk F9C10h-F9C1Fh, 16 B)  nået R=0 P=2  MOV=81% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=12% dist=54% ascii=6% memMOV=23% avgL=2.9 R=0% n=16 [statistik over 1C00h-1C2Fh] ---
1C11h  bf 07 07             F9C1h:0001h    P ? MOV DI, 0707
1C14h  e9 af fa             F9C1h:0004h    P ? JMPN 16C6
1C17h  8b ce 2e a1 02 00 8e d8 89                      ? |.........|

; --- [KODE] 1C20h-1CEFh  (fysisk F9C20h-F9CEFh, 208 B)  intet nået  MOV=81% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=10% dist=56% ascii=10% memMOV=31% avgL=3.0 R=0% n=16 [statistik over 1C10h-1C3Fh] ---
1C20h  0e 21 01 2e a1 00 00 8e d8 bf 1f 07 e9 c3 fa bb ? |.!..............|
1C30h  a8 06 b9 08 00 bf 2b 07 e9 8b fa 8c d1 2e a1 02 ? |......+.........|
1C40h  00 8e d8 89 0e 23 01 2e a1 00 00 8e d8 bf 43 07 ? |.....#........C.|
1C50h  e9 9f fa bb b0 06 b9 08 00 bf 4f 07 e9 67 fa 8c ? |..........O..g..|
1C60h  c1 2e a1 02 00 8e d8 89 0e 25 01 2e a1 00 00 8e ? |.........%......|
1C70h  d8 bf 67 07 e9 7b fa bb 90 06 b9 ff ff bf 7e 07 ? |..g..{........~.|
1C80h  e9 43 fa 2e a1 02 00 8e d8 c6 06 20 01 00 2e a1 ? |.C......... ....|
1C90h  02 00 8e d8 b8 00 f0 8e c0 33 ff 33 f6 b9 00 40 ? |.........3.3...@|
1CA0h  33 c0 26 89 05 8b 04 46 46 47 47 e2 f3 8b dc 8b ? |3.&....FFGG.....|
1CB0h  d5 b8 00 f0 8e d0 bc 00 80 bd f8 7f 52 53 a0 20 ? |............RS. |
1CC0h  01 50 e8 1a 05 2e a1 00 00 8e d8 bb 7f 00 b1 05 ? |.P..............|
1CD0h  32 e4 8a 07 d3 e0 8b f8 b9 10 00 43 8a 27 b0 00 ? |2..........C.'..|
1CE0h  26 89 05 47 47 e2 f4 43 80 3f 00 75 e1 bf 00 30 ? |&..GG..C.?.u...0|

; --- [UKLAR] 1CF0h-1CFFh  (fysisk F9CF0h-F9CFFh, 16 B)  nået R=0 P=7  MOV=41% CTRL=0% DB=0% 1B=23% sjelden=0% FF=0% top=12% dist=52% ascii=27% memMOV=11% avgL=2.2 R=0% n=22 [statistik over 1CE0h-1D0Fh] ---
1CF0h  b8 00 8e             F9CFh:0000h    P ? MOV AX, 8E00
1CF3h  ab                   F9CFh:0003h    P ? STOSW
1CF4h  33 c0                F9CFh:0004h    P ? XOR AX, AX
1CF6h  b9 d0 07             F9CFh:0006h    P ? MOV CX, 07D0
1CF9h  f3 ab                F9CFh:0009h    P ? REP STOSW
1CFBh  bf 00 40             F9CFh:000Bh    P ? MOV DI, 4000
1CFEh  b8 00 8e             F9CFh:000Eh    P ? MOV AX, 8E00

; --- [DATA] 1D00h-1D0Fh  (fysisk F9D00h-F9D0Fh, 16 B)  nået R=0 P=7  MOV=58% CTRL=0% DB=0% 1B=11% sjelden=0% FF=2% top=15% dist=44% ascii=17% memMOV=9% avgL=2.5 R=0% n=19 [statistik over 1CF0h-1D1Fh] ---
1D00h  8e ab 33 c0 b9 d0 07 f3 ab 33 c0 bf 00 50 b9 50 |..3......3...P.P|

; --- [UKLAR] 1D10h-1D4Fh  (fysisk F9D10h-F9D4Fh, 64 B)  nået R=0 P=23  MOV=71% CTRL=0% DB=0% 1B=6% sjelden=0% FF=2% top=17% dist=52% ascii=19% memMOV=25% avgL=2.8 R=0% n=17 [statistik over 1D00h-1D2Fh] ---
1D11h  f3 ab                F9D1h:0001h    P ? REP STOSW
1D13h  bb ff 0f             F9D1h:0003h    P ? MOV BX, 0FFF
1D16h  8e c3                F9D1h:0006h    P ? MOV ES, BX
1D18h  bb 0e 00             F9D1h:0008h    P ? MOV BX, 000E
1D1Bh  26 c7 07 00 60       F9D1h:000Bh    P ? MOV WORD [ES:BX], 6000
1D20h  26 c7 47 02 0f 00    F9D2h:0000h    P ? MOV WORD [ES:BX+02], 000F
1D26h  b8 00 f0             F9D2h:0006h    P ? MOV AX, F000
1D29h  8e c0                F9D2h:0009h    P ? MOV ES, AX
1D2Bh  2e a1 00 00          F9D2h:000Bh    P ? MOV AX, [CS:0000]
1D2Fh  8e d8                F9D2h:000Fh    P ? MOV DS, AX
1D31h  bf 00 60             F9D3h:0001h    P ? MOV DI, 6000
1D34h  be 1c 00             F9D3h:0004h    P ? MOV SI, 001C
1D37h  b9 07 00             F9D3h:0007h    P ? MOV CX, 0007
1D3Ah  fc                   F9D3h:000Ah    P ? CLD
1D3Bh  eb 00                F9D3h:000Bh    P ? JMPS 1D3D
1D3Dh  f3 a4                F9D3h:000Dh    P ? REP MOVSB
1D3Fh  b8 00 f0             F9D3h:000Fh    P ? MOV AX, F000
1D42h  8e c0                F9D4h:0002h    P ? MOV ES, AX
1D44h  bf 00 20             F9D4h:0004h    P ? MOV DI, 2000
1D47h  be 23 00             F9D4h:0007h    P ? MOV SI, 0023
1D4Ah  b9 5c 00             F9D4h:000Ah    P ? MOV CX, 005C
1D4Dh  fc                   F9D4h:000Dh    P ? CLD
1D4Eh  eb 00                F9D4h:000Eh    P ? JMPS 1D50

; --- [KODE] 1D50h-1D5Fh  (fysisk F9D50h-F9D5Fh, 16 B)  nået R=0 P=8  MOV=45% CTRL=0% DB=0% 1B=30% sjelden=0% FF=0% top=10% dist=56% ascii=42% memMOV=44% avgL=2.3 R=0% n=20 [statistik over 1D40h-1D6Fh] ---
1D50h  f3 a4                F9D5h:0000h    P REP MOVSB
1D52h  e4 72                F9D5h:0002h    P IN AL, 72
1D54h  a8 40                F9D5h:0004h    P TEST AL, 40
1D56h  75 3f                F9D5h:0006h    P JNZ 1D97
1D58h  bf 26 20             F9D5h:0008h    P MOV DI, 2026
1D5Bh  47                   F9D5h:000Bh    P INC DI
1D5Ch  47                   F9D5h:000Ch    P INC DI
1D5Dh  26 c6 05 05          F9D5h:000Dh    P MOV BYTE [ES:DI], 05

; --- [UKLAR] 1D60h-1D9Fh  (fysisk F9D60h-F9D9Fh, 64 B)  nået R=0 P=24  MOV=45% CTRL=0% DB=0% 1B=35% sjelden=0% FF=0% top=17% dist=42% ascii=52% memMOV=78% avgL=2.5 R=0% n=20 [statistik over 1D50h-1D7Fh] ---
1D61h  47                   F9D6h:0001h    P ? INC DI
1D62h  26 c6 05 3d          F9D6h:0002h    P ? MOV BYTE [ES:DI], 3D
1D66h  47                   F9D6h:0006h    P ? INC DI
1D67h  26 c6 05 3a          F9D6h:0007h    P ? MOV BYTE [ES:DI], 3A
1D6Bh  47                   F9D6h:000Bh    P ? INC DI
1D6Ch  26 c6 05 0d          F9D6h:000Ch    P ? MOV BYTE [ES:DI], 0D
1D70h  47                   F9D7h:0000h    P ? INC DI
1D71h  26 c6 05 3c          F9D7h:0001h    P ? MOV BYTE [ES:DI], 3C
1D75h  47                   F9D7h:0005h    P ? INC DI
1D76h  26 c6 05 0b          F9D7h:0006h    P ? MOV BYTE [ES:DI], 0B
1D7Ah  bf 40 20             F9D7h:000Ah    P ? MOV DI, 2040
1D7Dh  26 c7 05 ae 01       F9D7h:000Dh    P ? MOV WORD [ES:DI], 01AE
1D82h  47                   F9D8h:0002h    P ? INC DI
1D83h  47                   F9D8h:0003h    P ? INC DI
1D84h  26 c7 05 06 00       F9D8h:0004h    P ? MOV WORD [ES:DI], 0006
1D89h  47                   F9D8h:0009h    P ? INC DI
1D8Ah  47                   F9D8h:000Ah    P ? INC DI
1D8Bh  26 c7 05 30 00       F9D8h:000Bh    P ? MOV WORD [ES:DI], 0030
1D90h  47                   F9D9h:0000h    P ? INC DI
1D91h  47                   F9D9h:0001h    P ? INC DI
1D92h  26 c7 05 80 01       F9D9h:0002h    P ? MOV WORD [ES:DI], 0180
1D97h  b9 02 00             F9D9h:0007h    P ? MOV CX, 0002
1D9Ah  8b 46 06             F9D9h:000Ah    P ? MOV AX, WORD [BP+06]
1D9Dh  a9 00 02             F9D9h:000Dh    P ? TEST AX, 0200

; --- [KODE] 1DA0h-1DCFh  (fysisk F9DA0h-F9DCFh, 48 B)  nået R=0 P=14  MOV=75% CTRL=0% DB=0% 1B=12% sjelden=0% FF=0% top=12% dist=56% ascii=35% memMOV=67% avgL=3.3 R=0% n=16 [statistik over 1D90h-1DBFh] ---
1DA0h  74 23                F9DAh:0000h    P JZ 1DC5
1DA2h  2e a1 02 00          F9DAh:0002h    P MOV AX, [CS:0002]
1DA6h  8e c0                F9DAh:0006h    P MOV ES, AX
1DA8h  bf 58 00             F9DAh:0008h    P MOV DI, 0058
1DABh  26 8b 1d             F9DAh:000Bh    P MOV BX, WORD [ES:DI]
1DAEh  26 8b 55 02          F9DAh:000Eh    P MOV DX, WORD [ES:DI+02]
1DB2h  8e c2                F9DBh:0002h    P MOV ES, DX
1DB4h  26 c6 47 01 05       F9DBh:0004h    P MOV BYTE [ES:BX+01], 05
1DB9h  26 c7 47 0e 00 20    F9DBh:0009h    P MOV WORD [ES:BX+0E], 2000
1DBFh  26 c7 47 10 0f 00    F9DBh:000Fh    P MOV WORD [ES:BX+10], 000F
1DC5h  2e a1 02 00          F9DCh:0005h    P MOV AX, [CS:0002]
1DC9h  8e d8                F9DCh:0009h    P MOV DS, AX
1DCBh  a1 3c 01             F9DCh:000Bh    P MOV AX, [013C]
1DCEh  8e c0                F9DCh:000Eh    P MOV ES, AX

; --- [UKLAR] 1DD0h-1DDFh  (fysisk F9DD0h-F9DDFh, 16 B)  nået R=0 P=7  MOV=65% CTRL=0% DB=0% 1B=12% sjelden=6% FF=0% top=10% dist=65% ascii=23% memMOV=27% avgL=2.5 R=0% n=17 [statistik over 1DC0h-1DEFh] ---
1DD0h  bb 00 20             F9DDh:0000h    P ? MOV BX, 2000
1DD3h  e2 df                F9DDh:0003h    P ? LOOP 1DB4
1DD5h  b8 00 f0             F9DDh:0005h    P ? MOV AX, F000
1DD8h  8e c0                F9DDh:0008h    P ? MOV ES, AX
1DDAh  ba 40 02             F9DDh:000Ah    P ? MOV DX, 0240
1DDDh  ef                   F9DDh:000Dh    P ? OUT DX, AX
1DDEh  bb 00 20             F9DDh:000Eh    P ? MOV BX, 2000

; --- [DATA] 1DE0h-1DEFh  (fysisk F9DE0h-F9DEFh, 16 B)  nået R=0 P=6  MOV=43% CTRL=0% DB=0% 1B=24% sjelden=10% FF=0% top=8% dist=52% ascii=29% memMOV=11% avgL=2.3 R=0% n=21 [statistik over 1DD0h-1DFFh] ---
1DE0h  20 b0 01 f0 26 86 07 3c 01 74 f6 43 26 c6 07 06 | ...&..<.t.C&...|

; --- [UKLAR] 1DF0h-1DFFh  (fysisk F9DF0h-F9DFFh, 16 B)  nået R=0 P=9  MOV=40% CTRL=0% DB=0% 1B=30% sjelden=10% FF=0% top=10% dist=50% ascii=33% memMOV=50% avgL=2.4 R=0% n=20 [statistik over 1DE0h-1E0Fh] ---
1DF0h  ba 40 02             F9DFh:0000h    P ? MOV DX, 0240
1DF3h  ef                   F9DFh:0003h    P ? OUT DX, AX
1DF4h  4b                   F9DFh:0004h    P ? DEC BX
1DF5h  b0 01                F9DFh:0005h    P ? MOV AL, 01
1DF7h  f0 26 86 07          F9DFh:0007h    P ? LOCK XCHG BYTE [ES:BX], AL
1DFBh  3c 01                F9DFh:000Bh    P ? CMP AL, 01
1DFDh  74 f6                F9DFh:000Dh    P ? JZ 1DF5
1DFFh  43                   F9DFh:000Fh    P ? INC BX

; --- [KODE] 1E00h-1ECFh  (fysisk F9E00h-F9ECFh, 208 B)  nået R=0 P=92  MOV=45% CTRL=0% DB=0% 1B=32% sjelden=5% FF=0% top=10% dist=69% ascii=27% memMOV=40% avgL=2.2 R=0% n=22 [statistik over 1DF0h-1E1Fh] ---
1E00h  26 c6 07 01          F9E0h:0000h    P MOV BYTE [ES:BX], 01
1E04h  ba 40 02             F9E0h:0004h    P MOV DX, 0240
1E07h  ef                   F9E0h:0007h    P OUT DX, AX
1E08h  8b 56 02             F9E0h:0008h    P MOV DX, WORD [BP+02]
1E0Bh  1e                   F9E0h:000Bh    P PUSH DS
1E0Ch  2e a1 02 00          F9E0h:000Ch    P MOV AX, [CS:0002]
1E10h  8e d8                F9E1h:0000h    P MOV DS, AX
1E12h  88 16 20 01          F9E1h:0002h    P MOV BYTE [0120], DL
1E16h  1f                   F9E1h:0006h    P POP DS
1E17h  ba 20 02             F9E1h:0007h    P MOV DX, 0220
1E1Ah  ec                   F9E1h:000Ah    P IN AL, DX
1E1Bh  24 c0                F9E1h:000Bh    P AND AL, C0
1E1Dh  f6 d0                F9E1h:000Dh    P NOT AL
1E1Fh  b1 06                F9E1h:000Fh    P MOV CL, 06
1E21h  d2 e8                F9E2h:0001h    P SHR AL, CL
1E23h  bb 8b 05             F9E2h:0003h    P MOV BX, 058B
1E26h  2e 8a 8f 00 00       F9E2h:0006h    P MOV CL, BYTE [CS:BX+0000]
1E2Bh  3a c8                F9E2h:000Bh    P CMP CL, AL
1E2Dh  74 0a                F9E2h:000Dh    P JZ 1E39
1E2Fh  80 f9 00             F9E2h:000Fh    P CMP CL, 00
1E32h  74 05                F9E3h:0002h    P JZ 1E39
1E34h  83 c3 07             F9E3h:0004h    P ADD BX, +07
1E37h  eb ed                F9E3h:0007h    P JMPS 1E26
1E39h  b9 02 00             F9E3h:0009h    P MOV CX, 0002
1E3Ch  43                   F9E3h:000Ch    P INC BX
1E3Dh  2e 8b 97 00 00       F9E3h:000Dh    P MOV DX, WORD [CS:BX+0000]
1E42h  e8 72 fc             F9E4h:0002h    P CALL 1AB7
1E45h  73 05                F9E4h:0005h    P JNC 1E4C
1E47h  83 c3 02             F9E4h:0007h    P ADD BX, +02
1E4Ah  e2 f1                F9E4h:000Ah    P LOOP 1E3D
1E4Ch  2e 8b 97 00 00       F9E4h:000Ch    P MOV DX, WORD [CS:BX+0000]
1E51h  52                   F9E5h:0001h    P PUSH DX
1E52h  ba 20 00             F9E5h:0002h    P MOV DX, 0020
1E55h  ec                   F9E5h:0005h    P IN AL, DX
1E56h  8b 5e 06             F9E5h:0006h    P MOV BX, WORD [BP+06]
1E59h  f7 c3 00 02          F9E5h:0009h    P TEST BX, 0200
1E5Dh  74 03                F9E5h:000Dh    P JZ 1E62
1E5Fh  e9 03 02             F9E5h:000Fh    P JMPN 2065
1E62h  b8 40 9c             F9E6h:0002h    P MOV AX, 9C40
1E65h  e8 17 04             F9E6h:0005h    P CALL 227F
1E68h  b8 00 f0             F9E6h:0008h    P MOV AX, F000
1E6Bh  8e d8                F9E6h:000Bh    P MOV DS, AX
1E6Dh  bf 04 30             F9E6h:000Dh    P MOV DI, 3004
1E70h  2e a1 00 00          F9E7h:0000h    P MOV AX, [CS:0000]
1E74h  8e c0                F9E7h:0004h    P MOV ES, AX
1E76h  be 5c 06             F9E7h:0006h    P MOV SI, 065C
1E79h  b9 15 00             F9E7h:0009h    P MOV CX, 0015
1E7Ch  32 e4                F9E7h:000Ch    P XOR AH, AH
1E7Eh  26 8a 04             F9E7h:000Eh    P MOV AL, BYTE [ES:SI]
1E81h  89 05                F9E8h:0001h    P MOV WORD [DI], AX
1E83h  46                   F9E8h:0003h    P INC SI
1E84h  47                   F9E8h:0004h    P INC DI
1E85h  47                   F9E8h:0005h    P INC DI
1E86h  e2 f6                F9E8h:0006h    P LOOP 1E7E
1E88h  2e a1 02 00          F9E8h:0008h    P MOV AX, [CS:0002]
1E8Ch  8e d8                F9E8h:000Ch    P MOV DS, AX
1E8Eh  80 3e 20 01 00       F9E8h:000Eh    P CMP BYTE [0120], 00
1E93h  74 03                F9E9h:0003h    P JZ 1E98
1E95h  e9 cd 01             F9E9h:0005h    P JMPN 2065
1E98h  fd                   F9E9h:0008h    P STD
1E99h  b8 aa 55             F9E9h:0009h    P MOV AX, 55AA
1E9Ch  b1 02                F9E9h:000Ch    P MOV CL, 02
1E9Eh  8b 56 00             F9E9h:000Eh    P MOV DX, WORD [BP+00]
1EA1h  8e c2                F9EAh:0001h    P MOV ES, DX
1EA3h  bf ff ff             F9EAh:0003h    P MOV DI, FFFF
1EA6h  4f                   F9EAh:0006h    P DEC DI
1EA7h  bb fe ff             F9EAh:0007h    P MOV BX, FFFE
1EAAh  f7 d0                F9EAh:000Ah    P NOT AX
1EACh  f7 d0                F9EAh:000Ch    P NOT AX
1EAEh  ab                   F9EAh:000Eh    P STOSW
1EAFh  3b fb                F9EAh:000Fh    P CMP DI, BX
1EB1h  74 0c                F9EBh:0001h    P JZ 1EBF
1EB3h  ab                   F9EBh:0003h    P STOSW
1EB4h  3b fb                F9EBh:0004h    P CMP DI, BX
1EB6h  74 25                F9EBh:0006h    P JZ 1EDD
1EB8h  ab                   F9EBh:0008h    P STOSW
1EB9h  3b fb                F9EBh:0009h    P CMP DI, BX
1EBBh  74 3e                F9EBh:000Bh    P JZ 1EFB
1EBDh  eb ed                F9EBh:000Dh    P JMPS 1EAC
1EBFh  8a e8                F9EBh:000Fh    P MOV CH, AL
1EC1h  8c c0                F9ECh:0001h    P MOV AX, ES
1EC3h  3d 00 10             F9ECh:0003h    P CMP AX, 1000
1EC6h  75 03                F9ECh:0006h    P JNZ 1ECB
1EC8h  bb 0a 00             F9ECh:0008h    P MOV BX, 000A
1ECBh  3d 00 00             F9ECh:000Bh    P CMP AX, 0000
1ECEh  74 49                F9ECh:000Eh    P JZ 1F19

; --- [DATA] 1ED0h-1EFFh  (fysisk F9ED0h-F9EFFh, 48 B)  nået R=0 P=22  MOV=40% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=21% dist=46% ascii=25% memMOV=0% avgL=2.4 R=0% n=20 [statistik over 1EC0h-1EEFh] ---
1ED0h  2d 00 10 8e c0 8a c5 8a e0 f6 d4 eb d6 8a e8 8c |-...............|
1EE0h  c0 3d 00 10 75 03 bb 0a 00 3d 00 00 74 2b 2d 00 |.=..u....=..t+-.|
1EF0h  10 8e c0 8a c5 8a e0 f6 d4 eb bd 8a e8 8c c0 3d |...............=|

; --- [UKLAR] 1F00h-1F0Fh  (fysisk F9F00h-F9F0Fh, 16 B)  nået R=0 P=7  MOV=57% CTRL=0% DB=0% 1B=0% sjelden=0% FF=4% top=10% dist=54% ascii=10% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 1EF0h-1F1Fh] ---
1F02h  75 03                F9F0h:0002h    P ? JNZ 1F07
1F04h  bb 0a 00             F9F0h:0004h    P ? MOV BX, 000A
1F07h  3d 00 00             F9F0h:0007h    P ? CMP AX, 0000
1F0Ah  74 0d                F9F0h:000Ah    P ? JZ 1F19
1F0Ch  2d 00 10             F9F0h:000Ch    P ? SUB AX, 1000
1F0Fh  8e c0                F9F0h:000Fh    P ? MOV ES, AX

; --- [KODE] 1F10h-1F2Fh  (fysisk F9F10h-F9F2Fh, 32 B)  nået R=0 P=18  MOV=43% CTRL=0% DB=0% 1B=10% sjelden=0% FF=6% top=10% dist=73% ascii=17% memMOV=0% avgL=2.2 R=0% n=21 [statistik over 1F00h-1F2Fh] ---
1F11h  8a c5                F9F1h:0001h    P MOV AL, CH
1F13h  8a e0                F9F1h:0003h    P MOV AH, AL
1F15h  f6 d4                F9F1h:0005h    P NOT AH
1F17h  eb a4                F9F1h:0007h    P JMPS 1EBD
1F19h  bb fe ff             F9F1h:0009h    P MOV BX, FFFE
1F1Ch  8e da                F9F1h:000Ch    P MOV DS, DX
1F1Eh  be ff ff             F9F1h:000Eh    P MOV SI, FFFF
1F21h  b8 aa 55             F9F2h:0001h    P MOV AX, 55AA
1F24h  4e                   F9F2h:0004h    P DEC SI
1F25h  80 f9 02             F9F2h:0005h    P CMP CL, 02
1F28h  74 02                F9F2h:0008h    P JZ 1F2C
1F2Ah  f7 d0                F9F2h:000Ah    P NOT AX
1F2Ch  8b d0                F9F2h:000Ch    P MOV DX, AX
1F2Eh  ad                   F9F2h:000Eh    P LODSW
1F2Fh  3b c2                F9F2h:000Fh    P CMP AX, DX

; --- [UKLAR] 1F30h-1F4Fh  (fysisk F9F30h-F9F4Fh, 32 B)  nået R=0 P=17  MOV=12% CTRL=0% DB=0% 1B=16% sjelden=0% FF=2% top=12% dist=60% ascii=44% memMOV=0% avgL=2.0 R=0% n=25 [statistik over 1F20h-1F4Fh] ---
1F31h  75 6b                F9F3h:0001h    P ? JNZ 1F9E
1F33h  3b f3                F9F3h:0003h    P ? CMP SI, BX
1F35h  74 16                F9F3h:0005h    P ? JZ 1F4D
1F37h  ad                   F9F3h:0007h    P ? LODSW
1F38h  3b c2                F9F3h:0008h    P ? CMP AX, DX
1F3Ah  75 62                F9F3h:000Ah    P ? JNZ 1F9E
1F3Ch  3b f3                F9F3h:000Ch    P ? CMP SI, BX
1F3Eh  74 23                F9F3h:000Eh    P ? JZ 1F63
1F40h  ad                   F9F4h:0000h    P ? LODSW
1F41h  3b c2                F9F4h:0001h    P ? CMP AX, DX
1F43h  75 59                F9F4h:0003h    P ? JNZ 1F9E
1F45h  3b f3                F9F4h:0005h    P ? CMP SI, BX
1F47h  74 30                F9F4h:0007h    P ? JZ 1F79
1F49h  f7 d2                F9F4h:0009h    P ? NOT DX
1F4Bh  eb e1                F9F4h:000Bh    P ? JMPS 1F2E
1F4Dh  8c d8                F9F4h:000Dh    P ? MOV AX, DS
1F4Fh  3d 00 10             F9F4h:000Fh    P ? CMP AX, 1000

; --- [DATA] 1F50h-1F7Fh  (fysisk F9F50h-F9F7Fh, 48 B)  nået R=0 P=19  MOV=24% CTRL=0% DB=0% 1B=5% sjelden=0% FF=0% top=19% dist=50% ascii=31% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 1F40h-1F6Fh] ---
1F50h  00 10 75 03 bb 0a 00 3d 00 00 74 33 2d 00 10 8e |..u....=..t3-...|
1F60h  d8 eb d4 8c d8 3d 00 10 75 03 bb 0a 00 3d 00 00 |.....=..u....=..|
1F70h  74 1d 2d 00 10 8e d8 eb c7 8c d8 3d 00 10 75 03 |t.-........=..u.|

; --- [UKLAR] 1F80h-1F9Fh  (fysisk F9F80h-F9F9Fh, 32 B)  nået R=0 P=15  MOV=24% CTRL=0% DB=0% 1B=10% sjelden=0% FF=2% top=17% dist=62% ascii=23% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 1F70h-1F9Fh] ---
1F80h  bb 0a 00             F9F8h:0000h    P ? MOV BX, 000A
1F83h  3d 00 00             F9F8h:0003h    P ? CMP AX, 0000
1F86h  74 07                F9F8h:0006h    P ? JZ 1F8F
1F88h  2d 00 10             F9F8h:0008h    P ? SUB AX, 1000
1F8Bh  8e d8                F9F8h:000Bh    P ? MOV DS, AX
1F8Dh  eb ba                F9F8h:000Dh    P ? JMPS 1F49
1F8Fh  fe c9                F9F8h:000Fh    P ? DEC CL
1F91h  80 f9 00             F9F9h:0001h    P ? CMP CL, 00
1F94h  74 0c                F9F9h:0004h    P ? JZ 1FA2
1F96h  b8 aa 55             F9F9h:0006h    P ? MOV AX, 55AA
1F99h  f7 d0                F9F9h:0009h    P ? NOT AX
1F9Bh  e9 00 ff             F9F9h:000Bh    P ? JMPN 1E9E
1F9Eh  46                   F9F9h:000Eh    P ? INC SI
1F9Fh  46                   F9F9h:000Fh    P ? INC SI

; --- [KODE] 1FA0h-21EFh  (fysisk F9FA0h-FA1EFh, 592 B)  nået R=0 P=159  MOV=35% CTRL=4% DB=0% 1B=30% sjelden=0% FF=2% top=15% dist=79% ascii=19% memMOV=25% avgL=2.1 R=0% n=23 [statistik over 1F90h-1FBFh] ---
1FA0h  eb 05                F9FAh:0000h    P JMPS 1FA7
1FA2h  b0 00                F9FAh:0002h    P MOV AL, 00
1FA4h  e9 b3 00             F9FAh:0004h    P JMPN 205A
1FA7h  50                   F9FAh:0007h    P PUSH AX
1FA8h  52                   F9FAh:0008h    P PUSH DX
1FA9h  56                   F9FAh:0009h    P PUSH SI
1FAAh  1e                   F9FAh:000Ah    P PUSH DS
1FABh  2e a1 00 00          F9FAh:000Bh    P MOV AX, [CS:0000]
1FAFh  8e d8                F9FAh:000Fh    P MOV DS, AX
1FB1h  bb a6 04             F9FBh:0001h    P MOV BX, 04A6
1FB4h  b9 11 00             F9FBh:0004h    P MOV CX, 0011
1FB7h  8a 07                F9FBh:0007h    P MOV AL, BYTE [BX]
1FB9h  e8 87 f7             F9FBh:0009h    P CALL 1743
1FBCh  43                   F9FBh:000Ch    P INC BX
1FBDh  e2 f8                F9FBh:000Dh    P LOOP 1FB7
1FBFh  bb a0 06             F9FBh:000Fh    P MOV BX, 06A0
1FC2h  b9 08 00             F9FCh:0002h    P MOV CX, 0008
1FC5h  8a 07                F9FCh:0005h    P MOV AL, BYTE [BX]
1FC7h  e8 79 f7             F9FCh:0007h    P CALL 1743
1FCAh  43                   F9FCh:000Ah    P INC BX
1FCBh  e2 f8                F9FCh:000Bh    P LOOP 1FC5
1FCDh  59                   F9FCh:000Dh    P POP CX
1FCEh  2e a1 02 00          F9FCh:000Eh    P MOV AX, [CS:0002]
1FD2h  8e d8                F9FDh:0002h    P MOV DS, AX
1FD4h  89 0e 27 01          F9FDh:0004h    P MOV WORD [0127], CX
1FD8h  2e a1 00 00          F9FDh:0008h    P MOV AX, [CS:0000]
1FDCh  8e d8                F9FDh:000Ch    P MOV DS, AX
1FDEh  bf d4 0a             F9FDh:000Eh    P MOV DI, 0AD4
1FE1h  e9 0e f7             F9FEh:0001h    P JMPN 16F2
1FE4h  b0 3a e8 5a f7 59 2e a1 02 00                   ? |.:.Z.Y....|
1FEEh  8e d8                F9FEh:000Eh    P MOV DS, AX
1FF0h  89 0e 21 01          F9FFh:0000h    P MOV WORD [0121], CX
1FF4h  2e a1 00 00          F9FFh:0004h    P MOV AX, [CS:0000]
1FF8h  8e d8                F9FFh:0008h    P MOV DS, AX
1FFAh  bf f0 0a             F9FFh:000Ah    P MOV DI, 0AF0
1FFDh  e9 f2 f6             F9FFh:000Dh    P JMPN 16F2
2000h  bb a8 06 b9 08 00 8a 07 e8 38 f7 43 e2 f8 59 2e ? |.........8.C..Y.|
2010h  a1 02 00 8e d8 89 0e 23 01 2e a1 00 00 8e d8 bf ? |.......#........|
2020h  15 0b e9 cd f6 bb b0 06 b9 08 00 8a 07 e8 13 f7 ? |................|
2030h  43 e2 f8 59 2e a1 02 00 8e d8 89 0e 25 01 2e a1 ? |C..Y........%...|
2040h  00 00 8e d8 bf 3a 0b e9 a8 f6 bb 90 06 b9 02 00 ? |.....:..........|
2050h  8a 07 e8 ee f6 43 e2 f8 b0 02                   ? |.....C....|
205Ah  50                   FA05h:000Ah    P PUSH AX
205Bh  2e a1 02 00          FA05h:000Bh    P MOV AX, [CS:0002]
205Fh  8e d8                FA05h:000Fh    P MOV DS, AX
2061h  58                   FA06h:0001h    P POP AX
2062h  a2 20 01             FA06h:0002h    P MOV [0120], AL
2065h  2e a1 02 00          FA06h:0005h    P MOV AX, [CS:0002]
2069h  8e d8                FA06h:0009h    P MOV DS, AX
206Bh  8b 46 00             FA06h:000Bh    P MOV AX, WORD [BP+00]
206Eh  b1 0c                FA06h:000Eh    P MOV CL, 0C
2070h  d3 e8                FA07h:0000h    P SHR AX, CL
2072h  40                   FA07h:0002h    P INC AX
2073h  bb 50 00             FA07h:0003h    P MOV BX, 0050
2076h  89 47 02             FA07h:0006h    P MOV WORD [BX+02], AX
2079h  8b 46 04             FA07h:0009h    P MOV AX, WORD [BP+04]
207Ch  a3 30 01             FA07h:000Ch    P MOV [0130], AX
207Fh  8b 46 06             FA07h:000Fh    P MOV AX, WORD [BP+06]
2082h  a3 2d 01             FA08h:0002h    P MOV [012D], AX
2085h  e9 10 02             FA08h:0005h    P JMPN 2298
2088h  50                   FA08h:0008h    P PUSH AX
2089h  52                   FA08h:0009h    P PUSH DX
208Ah  ba 36 00             FA08h:000Ah    P MOV DX, 0036
208Dh  b0 28                FA08h:000Dh    P MOV AL, 28
208Fh  ee                   FA08h:000Fh    P OUT DX, AL
2090h  e8 e9 00             FA09h:0000h    P CALL 217C
2093h  5a                   FA09h:0003h    P POP DX
2094h  58                   FA09h:0004h    P POP AX
2095h  cf                   FA09h:0005h    P IRET
2096h  50 52 ba 36 00 b0 10 ee e8 db 00 5a 58 cf 50 52 ? |PR.6.......ZX.PR|
20A6h  ba 32 00 ec ec ba 36 00 eb 0a 50 52 ba 30 00 ec ? |.2....6...PR.0..|
20B6h  ec ba 34 00 b0 01 ee ec b0 30 ee e8 b8 00 5a 58 ? |..4......0....ZX|
20C6h  cf 50 52 ba 34 00 b0 28 ee e8 aa 00 c6 06 20 01 ? |.PR.4..(...... .|
20D6h  05 a3 21 01 5a 58 cf 50 52 ba 34 00 b0 10 ee e8 ? |..!.ZX.PR.4.....|
20E6h  94 00 5a 58 cf 50 52 ba 30 00 ed e8 88 00 5a 58 ? |..ZX.PR.0.....ZX|
20F6h  cf 50 53 52 56 06 1e 2e a1 02 00 8e d8 a1 3c 01 ? |.PSRV.........<.|
2106h  8e c0 bb 00 20 b0 01 f0 26 86 07 3c 01 74 f6 43 ? |.... ...&..<.t.C|
2116h  26 c6 07 08 ba 40 02                            ? |&....@.|
211Dh  ef                   FA11h:000Dh    P OUT DX, AX
211Eh  4b                   FA11h:000Eh    P DEC BX
211Fh  be 14 00             FA11h:000Fh    P MOV SI, 0014
2122h  26 8b 00             FA12h:0002h    P MOV AX, WORD [ES:BX+SI]
2125h  a9 64 00             FA12h:0005h    P TEST AX, 0064
2128h  75 09                FA12h:0008h    P JNZ 2133
212Ah  a1 35 01             FA12h:000Ah    P MOV AX, [0135]
212Dh  40                   FA12h:000Dh    P INC AX
212Eh  a3 35 01             FA12h:000Eh    P MOV [0135], AX
2131h  eb 08                FA13h:0001h    P JMPS 213B
2133h  a3 25 01             FA13h:0003h    P MOV [0125], AX
2136h  c6 06 20 01 10       FA13h:0006h    P MOV BYTE [0120], 10
213Bh  ba 30 02             FA13h:000Bh    P MOV DX, 0230
213Eh  ef                   FA13h:000Eh    P OUT DX, AX
213Fh  e8 57 00             FA13h:000Fh    P CALL 2199
2142h  a3 39 01             FA14h:0002h    P MOV [0139], AX
2145h  1f                   FA14h:0005h    P POP DS
2146h  07                   FA14h:0006h    P POP ES
2147h  5e                   FA14h:0007h    P POP SI
2148h  5a                   FA14h:0008h    P POP DX
2149h  5b                   FA14h:0009h    P POP BX
214Ah  58                   FA14h:000Ah    P POP AX
214Bh  cf                   FA14h:000Bh    P IRET
214Ch  c6 06 20 01 08 cf 50 e8 43 00 58 cf 50 51 b9 02 ? |.. ...P.C.X.PQ..|
215Ch  00 b8 e8 03 e8 11 f9 b8 50 c3 e8 16 01 e2 f2 59 ? |........P......Y|
216Ch  58 cf 50 e8 27 00 a3 21 01 c6 06 20 01 05 58 cf ? |X.P.'..!... ..X.|
217Ch  52                   FA17h:000Ch    P PUSH DX
217Dh  ba 36 00             FA17h:000Dh    P MOV DX, 0036
2180h  b0 02                FA18h:0000h    P MOV AL, 02
2182h  ee                   FA18h:0002h    P OUT DX, AL
2183h  b4 40                FA18h:0003h    P MOV AH, 40
2185h  ec                   FA18h:0005h    P IN AL, DX
2186h  24 07                FA18h:0006h    P AND AL, 07
2188h  02 c4                FA18h:0008h    P ADD AL, AH
218Ah  32 e4                FA18h:000Ah    P XOR AH, AH
218Ch  50                   FA18h:000Ch    P PUSH AX
218Dh  ba 34 00             FA18h:000Dh    P MOV DX, 0034
2190h  b0 38                FA19h:0000h    P MOV AL, 38
2192h  ee                   FA19h:0002h    P OUT DX, AL
2193h  e8 03 00             FA19h:0003h    P CALL 2199
2196h  58                   FA19h:0006h    P POP AX
2197h  5a                   FA19h:0007h    P POP DX
2198h  c3                   FA19h:0008h    P RETN
2199h  51                   FA19h:0009h    P PUSH CX
219Ah  52                   FA19h:000Ah    P PUSH DX
219Bh  ba 00 00             FA19h:000Bh    P MOV DX, 0000
219Eh  b0 0b                FA19h:000Eh    P MOV AL, 0B
21A0h  ee                   FA1Ah:0000h    P OUT DX, AL
21A1h  ec                   FA1Ah:0001h    P IN AL, DX
21A2h  b4 ff                FA1Ah:0002h    P MOV AH, FF
21A4h  fe c4                FA1Ah:0004h    P INC AH
21A6h  80 fc 08             FA1Ah:0006h    P CMP AH, 08
21A9h  74 10                FA1Ah:0009h    P JZ 21BB
21ABh  d0 e8                FA1Ah:000Bh    P SHR AL, 1
21ADh  73 f5                FA1Ah:000Dh    P JNC 21A4
21AFh  b5 00                FA1Ah:000Fh    P MOV CH, 00
21B1h  8a cc                FA1Bh:0001h    P MOV CL, AH
21B3h  80 c1 20             FA1Bh:0003h    P ADD CL, 20
21B6h  b0 20                FA1Bh:0006h    P MOV AL, 20
21B8h  ee                   FA1Bh:0008h    P OUT DX, AL
21B9h  eb 18                FA1Bh:0009h    P JMPS 21D3
21BBh  ba 2c ff             FA1Bh:000Bh    P MOV DX, FF2C
21BEh  ed                   FA1Bh:000Eh    P IN AX, DX
21BFh  b4 ff                FA1Bh:000Fh    P MOV AH, FF
21C1h  fe c4                FA1Ch:0001h    P INC AH
21C3h  80 fc 08             FA1Ch:0003h    P CMP AH, 08
21C6h  74 04                FA1Ch:0006h    P JZ 21CC
21C8h  d0 e8                FA1Ch:0008h    P SHR AL, 1
21CAh  73 f5                FA1Ch:000Ah    P JNC 21C1
21CCh  b5 00                FA1Ch:000Ch    P MOV CH, 00
21CEh  8a cc                FA1Ch:000Eh    P MOV CL, AH
21D0h  80 c1 08             FA1Dh:0000h    P ADD CL, 08
21D3h  ba 22 ff             FA1Dh:0003h    P MOV DX, FF22
21D6h  b8 00 80             FA1Dh:0006h    P MOV AX, 8000
21D9h  ef                   FA1Dh:0009h    P OUT DX, AX
21DAh  5a                   FA1Dh:000Ah    P POP DX
21DBh  8b c1                FA1Dh:000Bh    P MOV AX, CX
21DDh  59                   FA1Dh:000Dh    P POP CX
21DEh  c3                   FA1Dh:000Eh    P RETN
21DFh  50                   FA1Dh:000Fh    P PUSH AX
21E0h  51                   FA1Eh:0000h    P PUSH CX
21E1h  56                   FA1Eh:0001h    P PUSH SI
21E2h  57                   FA1Eh:0002h    P PUSH DI
21E3h  1e                   FA1Eh:0003h    P PUSH DS
21E4h  06                   FA1Eh:0004h    P PUSH ES
21E5h  2e a1 00 00          FA1Eh:0005h    P MOV AX, [CS:0000]
21E9h  8e d8                FA1Eh:0009h    P MOV DS, AX
21EBh  fc                   FA1Eh:000Bh    P CLD
21ECh  be 05 05             FA1Eh:000Ch    P MOV SI, 0505
21EFh  bf 00 00             FA1Eh:000Fh    P MOV DI, 0000

; --- [DATA] 21F0h-220Fh  (fysisk FA1F0h-FA20Fh, 32 B)  nået R=0 P=12  MOV=55% CTRL=0% DB=0% 1B=27% sjelden=0% FF=0% top=21% dist=52% ascii=19% memMOV=8% avgL=2.2 R=0% n=22 [statistik over 21E0h-220Fh] ---
21F0h  00 00 8e c7 b9 50 00 eb 00 f3 a4 be 55 05 bf 80 |.....P......U...|
2200h  00 b9 20 00 eb 00 f3 a4 be 75 05 bf 00 01 b9 20 |.. ......u..... |

; --- [KODE] 2210h-221Fh  (fysisk FA210h-FA21Fh, 16 B)  nået R=0 P=13  MOV=25% CTRL=7% DB=0% 1B=54% sjelden=0% FF=0% top=15% dist=67% ascii=25% memMOV=14% avgL=1.7 R=0% n=28 [statistik over 2200h-222Fh] ---
2211h  eb 00                FA21h:0001h    P JMPS 2213
2213h  f3 a4                FA21h:0003h    P REP MOVSB
2215h  07                   FA21h:0005h    P POP ES
2216h  1f                   FA21h:0006h    P POP DS
2217h  5f                   FA21h:0007h    P POP DI
2218h  5e                   FA21h:0008h    P POP SI
2219h  59                   FA21h:0009h    P POP CX
221Ah  58                   FA21h:000Ah    P POP AX
221Bh  c3                   FA21h:000Bh    P RETN
221Ch  06                   FA21h:000Ch    P PUSH ES
221Dh  57                   FA21h:000Dh    P PUSH DI
221Eh  fc                   FA21h:000Eh    P CLD
221Fh  8b f8                FA21h:000Fh    P MOV DI, AX

; --- [UKLAR] 2220h-223Fh  (fysisk FA220h-FA23Fh, 32 B)  nået R=0 P=18  MOV=19% CTRL=6% DB=0% 1B=61% sjelden=0% FF=0% top=8% dist=52% ascii=27% memMOV=33% avgL=1.5 R=0% n=31 [statistik over 2210h-223Fh] ---
2221h  2e a1 02 00          FA22h:0001h    P ? MOV AX, [CS:0002]
2225h  8e c0                FA22h:0005h    P ? MOV ES, AX
2227h  33 c0                FA22h:0007h    P ? XOR AX, AX
2229h  ab                   FA22h:0009h    P ? STOSW
222Ah  40                   FA22h:000Ah    P ? INC AX
222Bh  e2 fc                FA22h:000Bh    P ? LOOP 2229
222Dh  5f                   FA22h:000Dh    P ? POP DI
222Eh  07                   FA22h:000Eh    P ? POP ES
222Fh  c3                   FA22h:000Fh    P ? RETN
2230h  06                   FA23h:0000h    P ? PUSH ES
2231h  57                   FA23h:0001h    P ? PUSH DI
2232h  fc                   FA23h:0002h    P ? CLD
2233h  8b f8                FA23h:0003h    P ? MOV DI, AX
2235h  2e a1 02 00          FA23h:0005h    P ? MOV AX, [CS:0002]
2239h  8e c0                FA23h:0009h    P ? MOV ES, AX
223Bh  33 c0                FA23h:000Bh    P ? XOR AX, AX
223Dh  f3 ab                FA23h:000Dh    P ? REP STOSW
223Fh  5f                   FA23h:000Fh    P ? POP DI

; --- [KODE] 2240h-22AFh  (fysisk FA240h-FA2AFh, 112 B)  nået R=0 P=55  MOV=36% CTRL=4% DB=0% 1B=40% sjelden=0% FF=0% top=10% dist=62% ascii=21% memMOV=22% avgL=2.0 R=0% n=25 [statistik over 2230h-225Fh] ---
2240h  07                   FA24h:0000h    P POP ES
2241h  c3                   FA24h:0001h    P RETN
2242h  57                   FA24h:0002h    P PUSH DI
2243h  56                   FA24h:0003h    P PUSH SI
2244h  8b f0                FA24h:0004h    P MOV SI, AX
2246h  8b fb                FA24h:0006h    P MOV DI, BX
2248h  06                   FA24h:0008h    P PUSH ES
2249h  b0 00                FA24h:0009h    P MOV AL, 00
224Bh  f7 06 2d 01 00 04    FA24h:000Bh    P TEST WORD [012D], 0400
2251h  75 28                FA25h:0001h    P JNZ 227B
2253h  2e a1 02 00          FA25h:0003h    P MOV AX, [CS:0002]
2257h  8e c0                FA25h:0007h    P MOV ES, AX
2259h  fc                   FA25h:0009h    P CLD
225Ah  f3 a7                FA25h:000Ah    P REP CMPSW
225Ch  b0 00                FA25h:000Ch    P MOV AL, 00
225Eh  83 f9 00             FA25h:000Eh    P CMP CX, +00
2261h  74 18                FA26h:0001h    P JZ 227B
2263h  83 ef 02             FA26h:0003h    P SUB DI, +02
2266h  83 ee 02             FA26h:0006h    P SUB SI, +02
2269h  8b 05                FA26h:0009h    P MOV AX, WORD [DI]
226Bh  a3 25 01             FA26h:000Bh    P MOV [0125], AX
226Eh  8b 04                FA26h:000Eh    P MOV AX, WORD [SI]
2270h  a3 23 01             FA27h:0000h    P MOV [0123], AX
2273h  2b fb                FA27h:0003h    P SUB DI, BX
2275h  89 3e 21 01          FA27h:0005h    P MOV WORD [0121], DI
2279h  b0 ff                FA27h:0009h    P MOV AL, FF
227Bh  07                   FA27h:000Bh    P POP ES
227Ch  5e                   FA27h:000Ch    P POP SI
227Dh  5f                   FA27h:000Dh    P POP DI
227Eh  c3                   FA27h:000Eh    P RETN
227Fh  51                   FA27h:000Fh    P PUSH CX
2280h  b1 f0                FA28h:0000h    P MOV CL, F0
2282h  d2 e9                FA28h:0002h    P SHR CL, CL
2284h  48                   FA28h:0004h    P DEC AX
2285h  75 f9                FA28h:0005h    P JNZ 2280
2287h  59                   FA28h:0007h    P POP CX
2288h  c3                   FA28h:0008h    P RETN
2289h  c7 06 35 01 00 00    FA28h:0009h    P MOV WORD [0135], 0000
228Fh  fb                   FA28h:000Fh    P STI
2290h  3b 06 35 01          FA29h:0000h    P CMP AX, WORD [0135]
2294h  77 fa                FA29h:0004h    P JA 2290
2296h  fa                   FA29h:0006h    P CLI
2297h  c3                   FA29h:0007h    P RETN
2298h  fa                   FA29h:0008h    P CLI
2299h  b8 00 10             FA29h:0009h    P MOV AX, 1000
229Ch  8e d0                FA29h:000Ch    P MOV SS, AX
229Eh  bc 20 03             FA29h:000Eh    P MOV SP, 0320
22A1h  8b ec                FA2Ah:0001h    P MOV BP, SP
22A3h  2e a1 02 00          FA2Ah:0003h    P MOV AX, [CS:0002]
22A7h  8e d8                FA2Ah:0007h    P MOV DS, AX
22A9h  a1 52 00             FA2Ah:0009h    P MOV AX, [0052]
22ACh  48                   FA2Ah:000Ch    P DEC AX
22ADh  b1 0c                FA2Ah:000Dh    P MOV CL, 0C
22AFh  d3 e0                FA2Ah:000Fh    P SHL AX, CL

; --- [UKLAR] 22B0h-22CFh  (fysisk FA2B0h-FA2CFh, 32 B)  nået R=0 P=13  MOV=75% CTRL=0% DB=0% 1B=10% sjelden=0% FF=0% top=17% dist=60% ascii=17% memMOV=27% avgL=2.4 R=0% n=20 [statistik over 22A0h-22CFh] ---
22B1h  a3 3c 01             FA2Bh:0001h    P ? MOV [013C], AX
22B4h  a1 3c 01             FA2Bh:0004h    P ? MOV AX, [013C]
22B7h  8e c0                FA2Bh:0007h    P ? MOV ES, AX
22B9h  b8 00 f0             FA2Bh:0009h    P ? MOV AX, F000
22BCh  8e d8                FA2Bh:000Ch    P ? MOV DS, AX
22BEh  be 00 20             FA2Bh:000Eh    P ? MOV SI, 2000
22C1h  bf 00 20             FA2Ch:0001h    P ? MOV DI, 2000
22C4h  b9 00 20             FA2Ch:0004h    P ? MOV CX, 2000
22C7h  fc                   FA2Ch:0007h    P ? CLD
22C8h  eb 00                FA2Ch:0008h    P ? JMPS 22CA
22CAh  f3 a5                FA2Ch:000Ah    P ? REP MOVSW
22CCh  b8 00 f0             FA2Ch:000Ch    P ? MOV AX, F000
22CFh  8e c0                FA2Ch:000Fh    P ? MOV ES, AX

; --- [DATA] 22D0h-22DFh  (fysisk FA2D0h-FA2DFh, 16 B)  nået R=0 P=6  MOV=63% CTRL=0% DB=0% 1B=11% sjelden=5% FF=0% top=17% dist=58% ascii=21% memMOV=8% avgL=2.6 R=0% n=19 [statistik over 22C0h-22EFh] ---
22D0h  c0 bb 00 20 b0 01 f0 26 86 07 3c 01 74 f6 26 c6 |... ...&..<.t.&.|

; --- [UKLAR] 22E0h-22EFh  (fysisk FA2E0h-FA2EFh, 16 B)  nået R=0 P=6  MOV=63% CTRL=0% DB=0% 1B=16% sjelden=5% FF=0% top=10% dist=69% ascii=27% memMOV=33% avgL=2.6 R=0% n=19 [statistik over 22D0h-22FFh] ---
22E3h  ba 40 02             FA2Eh:0003h    P ? MOV DX, 0240
22E6h  ef                   FA2Eh:0006h    P ? OUT DX, AX
22E7h  b8 00 f0             FA2Eh:0007h    P ? MOV AX, F000
22EAh  8e c0                FA2Eh:000Ah    P ? MOV ES, AX
22ECh  bf 00 00             FA2Eh:000Ch    P ? MOV DI, 0000
22EFh  b9 00 10             FA2Eh:000Fh    P ? MOV CX, 1000

; --- [KODE] 22F0h-247Fh  (fysisk FA2F0h-FA47Fh, 400 B)  nået R=0 P=145  MOV=74% CTRL=0% DB=0% 1B=21% sjelden=0% FF=0% top=15% dist=67% ascii=23% memMOV=36% avgL=2.4 R=0% n=19 [statistik over 22E0h-230Fh] ---
22F2h  26 8b 05             FA2Fh:0002h    P MOV AX, WORD [ES:DI]
22F5h  b0 3f                FA2Fh:0005h    P MOV AL, 3F
22F7h  26 89 05             FA2Fh:0007h    P MOV WORD [ES:DI], AX
22FAh  47                   FA2Fh:000Ah    P INC DI
22FBh  47                   FA2Fh:000Bh    P INC DI
22FCh  e2 f4                FA2Fh:000Ch    P LOOP 22F2
22FEh  2e a1 02 00          FA2Fh:000Eh    P MOV AX, [CS:0002]
2302h  8e d8                FA30h:0002h    P MOV DS, AX
2304h  a1 52 00             FA30h:0004h    P MOV AX, [0052]
2307h  48                   FA30h:0007h    P DEC AX
2308h  8b 1e 3c 01          FA30h:0008h    P MOV BX, WORD [013C]
230Ch  8e db                FA30h:000Ch    P MOV DS, BX
230Eh  bb 00 20             FA30h:000Eh    P MOV BX, 2000
2311h  89 47 08             FA31h:0001h    P MOV WORD [BX+08], AX
2314h  89 47 0c             FA31h:0004h    P MOV WORD [BX+0C], AX
2317h  89 47 10             FA31h:0007h    P MOV WORD [BX+10], AX
231Ah  89 47 20             FA31h:000Ah    P MOV WORD [BX+20], AX
231Dh  89 47 24             FA31h:000Dh    P MOV WORD [BX+24], AX
2320h  83 c3 54             FA32h:0000h    P ADD BX, +54
2323h  89 47 02             FA32h:0003h    P MOV WORD [BX+02], AX
2326h  89 47 06             FA32h:0006h    P MOV WORD [BX+06], AX
2329h  bb 00 20             FA32h:0009h    P MOV BX, 2000
232Ch  26 89 47 10          FA32h:000Ch    P MOV WORD [ES:BX+10], AX
2330h  b0 01                FA33h:0000h    P MOV AL, 01
2332h  f0 26 86 07          FA33h:0002h    P LOCK XCHG BYTE [ES:BX], AL
2336h  3c 01                FA33h:0006h    P CMP AL, 01
2338h  74 f6                FA33h:0008h    P JZ 2330
233Ah  26 c6 47 01 05       FA33h:000Ah    P MOV BYTE [ES:BX+01], 05
233Fh  ba 40 02             FA33h:000Fh    P MOV DX, 0240
2342h  ef                   FA34h:0002h    P OUT DX, AX
2343h  2e a1 02 00          FA34h:0003h    P MOV AX, [CS:0002]
2347h  8e d8                FA34h:0007h    P MOV DS, AX
2349h  a1 3c 01             FA34h:0009h    P MOV AX, [013C]
234Ch  8e c0                FA34h:000Ch    P MOV ES, AX
234Eh  b0 01                FA34h:000Eh    P MOV AL, 01
2350h  f0 26 86 07          FA35h:0000h    P LOCK XCHG BYTE [ES:BX], AL
2354h  3c 01                FA35h:0004h    P CMP AL, 01
2356h  74 f6                FA35h:0006h    P JZ 234E
2358h  26 c6 47 01 01       FA35h:0008h    P MOV BYTE [ES:BX+01], 01
235Dh  ba 40 02             FA35h:000Dh    P MOV DX, 0240
2360h  ef                   FA36h:0000h    P OUT DX, AX
2361h  ba 34 00             FA36h:0001h    P MOV DX, 0034
2364h  b0 10                FA36h:0004h    P MOV AL, 10
2366h  ee                   FA36h:0006h    P OUT DX, AL
2367h  ec                   FA36h:0007h    P IN AL, DX
2368h  e8 11 fe             FA36h:0008h    P CALL 217C
236Bh  2e a1 02 00          FA36h:000Bh    P MOV AX, [CS:0002]
236Fh  8e d8                FA36h:000Fh    P MOV DS, AX
2371h  2e a1 00 00          FA37h:0001h    P MOV AX, [CS:0000]
2375h  8e c0                FA37h:0005h    P MOV ES, AX
2377h  e8 65 fe             FA37h:0007h    P CALL 21DF
237Ah  e8 4f 05             FA37h:000Ah    P CALL 28CC
237Dh  c6 06 2f 01 00       FA37h:000Dh    P MOV BYTE [012F], 00
2382h  c6 06 32 01 00       FA38h:0002h    P MOV BYTE [0132], 00
2387h  c6 06 65 00 aa       FA38h:0007h    P MOV BYTE [0065], AA
238Ch  c6 06 66 00 ff       FA38h:000Ch    P MOV BYTE [0066], FF
2391h  c6 06 3b 01 00       FA39h:0001h    P MOV BYTE [013B], 00
2396h  f7 06 2d 01 00 02    FA39h:0006h    P TEST WORD [012D], 0200
239Ch  75 57                FA39h:000Ch    P JNZ 23F5
239Eh  b0 00                FA39h:000Eh    P MOV AL, 00
23A0h  b4 18                FA3Ah:0000h    P MOV AH, 18
23A2h  e8 99 f4             FA3Ah:0002h    P CALL 183E
23A5h  b8 71 06             FA3Ah:0005h    P MOV AX, 0671
23A8h  b9 ff ff             FA3Ah:0008h    P MOV CX, FFFF
23ABh  e8 ab f5             FA3Ah:000Bh    P CALL 1959
23AEh  b8 b9 04             FA3Ah:000Eh    P MOV AX, 04B9
23B1h  b9 0d 00             FA3Bh:0001h    P MOV CX, 000D
23B4h  e8 a2 f5             FA3Bh:0004h    P CALL 1959
23B7h  e8 ca f3             FA3Bh:0007h    P CALL 1784
23BAh  e8 8f 06             FA3Bh:000Ah    P CALL 2A4C
23BDh  b8 00 04             FA3Bh:000Dh    P MOV AX, 0400
23C0h  b9 00 10             FA3Ch:0000h    P MOV CX, 1000
23C3h  e8 56 fe             FA3Ch:0003h    P CALL 221C
23C6h  e8 7e 07             FA3Ch:0006h    P CALL 2B47
23C9h  b8 06 00             FA3Ch:0009h    P MOV AX, 0006
23CCh  e8 ba fe             FA3Ch:000Ch    P CALL 2289
23CFh  c6 06 20 01 00       FA3Ch:000Fh    P MOV BYTE [0120], 00
23D4h  fb                   FA3Dh:0004h    P STI
23D5h  90                   FA3Dh:0005h    P NOP
23D6h  fa                   FA3Dh:0006h    P CLI
23D7h  a1 2d 01             FA3Dh:0007h    P MOV AX, [012D]
23DAh  a9 00 40             FA3Dh:000Ah    P TEST AX, 4000
23DDh  75 2e                FA3Dh:000Dh    P JNZ 240D
23DFh  fe c0                FA3Dh:000Fh    P INC AL
23E1h  3c 0b                FA3Eh:0001h    P CMP AL, 0B
23E3h  72 28                FA3Eh:0003h    P JC 240D
23E5h  a9 00 10             FA3Eh:0005h    P TEST AX, 1000
23E8h  75 0b                FA3Eh:0008h    P JNZ 23F5
23EAh  ba 0f 00             FA3Eh:000Ah    P MOV DX, 000F
23EDh  3a c2                FA3Eh:000Dh    P CMP AL, DL
23EFh  72 1c                FA3Eh:000Fh    P JC 240D
23F1h  32 c0                FA3Fh:0001h    P XOR AL, AL
23F3h  eb 18                FA3Fh:0003h    P JMPS 240D
23F5h  b8 06 00             FA3Fh:0005h    P MOV AX, 0006
23F8h  e8 8e fe             FA3Fh:0008h    P CALL 2289
23FBh  b8 00 90             FA3Fh:000Bh    P MOV AX, 9000
23FEh  0d 00 01             FA3Fh:000Eh    P OR AX, 0100
2401h  a3 2d 01             FA40h:0001h    P MOV [012D], AX
2404h  e8 7d f3             FA40h:0004h    P CALL 1784
2407h  e8 24 07             FA40h:0007h    P CALL 2B2E
240Ah  e9 95 15             FA40h:000Ah    P JMPN 39A2
240Dh  a3 2d 01             FA40h:000Dh    P MOV [012D], AX
2410h  e8 e7 03             FA41h:0000h    P CALL 27FA
2413h  e8 58 07             FA41h:0003h    P CALL 2B6E
2416h  e8 33 06             FA41h:0006h    P CALL 2A4C
2419h  eb b9                FA41h:0009h    P JMPS 23D4
241Bh  30 31 32 33 34 35 36 37 38 39 41 42 43 44 45 46 ? |0123456789ABCDEF|
242Bh  53                   FA42h:000Bh    P PUSH BX
242Ch  51                   FA42h:000Ch    P PUSH CX
242Dh  52                   FA42h:000Dh    P PUSH DX
242Eh  56                   FA42h:000Eh    P PUSH SI
242Fh  bf ff ff             FA42h:000Fh    P MOV DI, FFFF
2432h  b5 04                FA43h:0002h    P MOV CH, 04
2434h  b1 04                FA43h:0004h    P MOV CL, 04
2436h  ba 00 00             FA43h:0006h    P MOV DX, 0000
2439h  bb 0b 0f             FA43h:0009h    P MOV BX, 0F0B
243Ch  52                   FA43h:000Ch    P PUSH DX
243Dh  e8 36 f5             FA43h:000Dh    P CALL 1976
2440h  be 00 00             FA44h:0000h    P MOV SI, 0000
2443h  b2 00                FA44h:0003h    P MOV DL, 00
2445h  3c 58                FA44h:0005h    P CMP AL, 58
2447h  75 0e                FA44h:0007h    P JNZ 2457
2449h  5a                   FA44h:0009h    P POP DX
244Ah  d3 ea                FA44h:000Ah    P SHR DX, CL
244Ch  81 e2 f0 ff          FA44h:000Ch    P AND DX, FFF0
2450h  fe c5                FA45h:0000h    P INC CH
2452h  e8 08 f4             FA45h:0002h    P CALL 185D
2455h  eb e5                FA45h:0005h    P JMPS 243C
2457h  2e 8a b0 00 00       FA45h:0007h    P MOV DH, BYTE [CS:BX+SI+0000]
245Ch  3a c6                FA45h:000Ch    P CMP AL, DH
245Eh  74 1b                FA45h:000Eh    P JZ 247B
2460h  46                   FA46h:0000h    P INC SI
2461h  fe c2                FA46h:0001h    P INC DL
2463h  80 fa 10             FA46h:0003h    P CMP DL, 10
2466h  75 ef                FA46h:0006h    P JNZ 2457
2468h  8a e5                FA46h:0008h    P MOV AH, CH
246Ah  8b f8                FA46h:000Ah    P MOV DI, AX
246Ch  b0 20                FA46h:000Ch    P MOV AL, 20
246Eh  e8 ec f3             FA46h:000Eh    P CALL 185D
2471h  fe cd                FA47h:0001h    P DEC CH
2473h  75 f9                FA47h:0003h    P JNZ 246E
2475h  5a                   FA47h:0005h    P POP DX
2476h  d3 ea                FA47h:0006h    P SHR DX, CL
2478h  e9 10 00             FA47h:0008h    P JMPN 248B
247Bh  e8 df f3             FA47h:000Bh    P CALL 185D
247Eh  8a c2                FA47h:000Eh    P MOV AL, DL

; --- [UKLAR] 2480h-248Fh  (fysisk FA480h-FA48Fh, 16 B)  nået R=0 P=10  MOV=14% CTRL=7% DB=0% 1B=52% sjelden=0% FF=0% top=6% dist=83% ascii=31% memMOV=0% avgL=1.6 R=0% n=29 [statistik over 2470h-249Fh] ---
2480h  5a                   FA48h:0000h    P ? POP DX
2481h  02 d0                FA48h:0001h    P ? ADD DL, AL
2483h  fe cd                FA48h:0003h    P ? DEC CH
2485h  74 04                FA48h:0005h    P ? JZ 248B
2487h  d3 e2                FA48h:0007h    P ? SHL DX, CL
2489h  eb b1                FA48h:0009h    P ? JMPS 243C
248Bh  8b c2                FA48h:000Bh    P ? MOV AX, DX
248Dh  5e                   FA48h:000Dh    P ? POP SI
248Eh  5a                   FA48h:000Eh    P ? POP DX
248Fh  59                   FA48h:000Fh    P ? POP CX

; --- [KODE] 2490h-259Fh  (fysisk FA490h-FA59Fh, 272 B)  nået R=0 P=120  MOV=18% CTRL=11% DB=0% 1B=50% sjelden=0% FF=2% top=4% dist=92% ascii=33% memMOV=20% avgL=1.7 R=0% n=28 [statistik over 2480h-24AFh] ---
2490h  5b                   FA49h:0000h    P POP BX
2491h  c3                   FA49h:0001h    P RETN
2492h  1e                   FA49h:0002h    P PUSH DS
2493h  50                   FA49h:0003h    P PUSH AX
2494h  53                   FA49h:0004h    P PUSH BX
2495h  51                   FA49h:0005h    P PUSH CX
2496h  52                   FA49h:0006h    P PUSH DX
2497h  56                   FA49h:0007h    P PUSH SI
2498h  57                   FA49h:0008h    P PUSH DI
2499h  55                   FA49h:0009h    P PUSH BP
249Ah  b8 95 05             FA49h:000Ah    P MOV AX, 0595
249Dh  b9 0c 00             FA49h:000Dh    P MOV CX, 000C
24A0h  e8 b6 f4             FA4Ah:0000h    P CALL 1959
24A3h  bb b4 05             FA4Ah:0003h    P MOV BX, 05B4
24A6h  26 8a 07             FA4Ah:0006h    P MOV AL, BYTE [ES:BX]
24A9h  3c ff                FA4Ah:0009h    P CMP AL, FF
24ABh  74 06                FA4Ah:000Bh    P JZ 24B3
24ADh  e8 ad f3             FA4Ah:000Dh    P CALL 185D
24B0h  43                   FA4Bh:0000h    P INC BX
24B1h  eb f3                FA4Bh:0001h    P JMPS 24A6
24B3h  e8 c0 f4             FA4Bh:0003h    P CALL 1976
24B6h  e8 a4 f3             FA4Bh:0006h    P CALL 185D
24B9h  8b f0                FA4Bh:0009h    P MOV SI, AX
24BBh  3c 4e                FA4Bh:000Bh    P CMP AL, 4E
24BDh  74 61                FA4Bh:000Dh    P JZ 2520
24BFh  3c 4d                FA4Bh:000Fh    P CMP AL, 4D
24C1h  74 5d                FA4Ch:0001h    P JZ 2520
24C3h  3c 49                FA4Ch:0003h    P CMP AL, 49
24C5h  74 0b                FA4Ch:0005h    P JZ 24D2
24C7h  3c 4f                FA4Ch:0007h    P CMP AL, 4F
24C9h  74 07                FA4Ch:0009h    P JZ 24D2
24CBh  3c 58                FA4Ch:000Bh    P CMP AL, 58
24CDh  75 d4                FA4Ch:000Dh    P JNZ 24A3
24CFh  e9 71 01             FA4Ch:000Fh    P JMPN 2643
24D2h  b8 90 06             FA4Dh:0002h    P MOV AX, 0690
24D5h  b9 ff ff             FA4Dh:0005h    P MOV CX, FFFF
24D8h  e8 7e f4             FA4Dh:0008h    P CALL 1959
24DBh  b8 43 06             FA4Dh:000Bh    P MOV AX, 0643
24DEh  b9 06 00             FA4Dh:000Eh    P MOV CX, 0006
24E1h  e8 75 f4             FA4Eh:0001h    P CALL 1959
24E4h  e8 44 ff             FA4Eh:0004h    P CALL 242B
24E7h  8b cf                FA4Eh:0007h    P MOV CX, DI
24E9h  80 fd 04             FA4Eh:0009h    P CMP CH, 04
24ECh  74 2f                FA4Eh:000Ch    P JZ 251D
24EEh  8b d0                FA4Eh:000Eh    P MOV DX, AX
24F0h  b8 49 06             FA4Fh:0000h    P MOV AX, 0649
24F3h  b9 07 00             FA4Fh:0003h    P MOV CX, 0007
24F6h  e8 60 f4             FA4Fh:0006h    P CALL 1959
24F9h  8b c6                FA4Fh:0009h    P MOV AX, SI
24FBh  3c 49                FA4Fh:000Bh    P CMP AL, 49
24FDh  74 0d                FA4Fh:000Dh    P JZ 250C
24FFh  e8 29 ff             FA4Fh:000Fh    P CALL 242B
2502h  8b cf                FA50h:0002h    P MOV CX, DI
2504h  80 fd 04             FA50h:0004h    P CMP CH, 04
2507h  74 14                FA50h:0007h    P JZ 251D
2509h  ef                   FA50h:0009h    P OUT DX, AX
250Ah  eb 04                FA50h:000Ah    P JMPS 2510
250Ch  ed                   FA50h:000Ch    P IN AX, DX
250Dh  e8 e2 f3             FA50h:000Dh    P CALL 18F2
2510h  e8 63 f4             FA51h:0000h    P CALL 1976
2513h  e8 47 f3             FA51h:0003h    P CALL 185D
2516h  3c 2c                FA51h:0006h    P CMP AL, 2C
2518h  74 b8                FA51h:0008h    P JZ 24D2
251Ah  e9 9c ff             FA51h:000Ah    P JMPN 24B9
251Dh  e9 83 ff             FA51h:000Dh    P JMPN 24A3
2520h  b8 90 06             FA52h:0000h    P MOV AX, 0690
2523h  b9 ff ff             FA52h:0003h    P MOV CX, FFFF
2526h  e8 30 f4             FA52h:0006h    P CALL 1959
2529h  b8 50 06             FA52h:0009h    P MOV AX, 0650
252Ch  b9 06 00             FA52h:000Ch    P MOV CX, 0006
252Fh  e8 27 f4             FA52h:000Fh    P CALL 1959
2532h  e8 f6 fe             FA53h:0002h    P CALL 242B
2535h  8b cf                FA53h:0005h    P MOV CX, DI
2537h  80 fd 04             FA53h:0007h    P CMP CH, 04
253Ah  74 e1                FA53h:000Ah    P JZ 251D
253Ch  8e d8                FA53h:000Ch    P MOV DS, AX
253Eh  b8 a0 06             FA53h:000Eh    P MOV AX, 06A0
2541h  b9 08 00             FA54h:0001h    P MOV CX, 0008
2544h  e8 12 f4             FA54h:0004h    P CALL 1959
2547h  e8 e1 fe             FA54h:0007h    P CALL 242B
254Ah  8b cf                FA54h:000Ah    P MOV CX, DI
254Ch  80 fd 04             FA54h:000Ch    P CMP CH, 04
254Fh  74 cc                FA54h:000Fh    P JZ 251D
2551h  8b d8                FA55h:0001h    P MOV BX, AX
2553h  b6 14                FA55h:0003h    P MOV DH, 14
2555h  b8 90 06             FA55h:0005h    P MOV AX, 0690
2558h  b9 ff ff             FA55h:0008h    P MOV CX, FFFF
255Bh  e8 fb f3             FA55h:000Bh    P CALL 1959
255Eh  b8 90 06             FA55h:000Eh    P MOV AX, 0690
2561h  b9 ff ff             FA56h:0001h    P MOV CX, FFFF
2564h  e8 f2 f3             FA56h:0004h    P CALL 1959
2567h  bd 00 64             FA56h:0007h    P MOV BP, 6400
256Ah  8c d8                FA56h:000Ah    P MOV AX, DS
256Ch  e8 83 f3             FA56h:000Ch    P CALL 18F2
256Fh  b0 3a                FA56h:000Fh    P MOV AL, 3A
2571h  e8 e9 f2             FA57h:0001h    P CALL 185D
2574h  8b c3                FA57h:0004h    P MOV AX, BX
2576h  e8 79 f3             FA57h:0006h    P CALL 18F2
2579h  b0 3d                FA57h:0009h    P MOV AL, 3D
257Bh  e8 df f2             FA57h:000Bh    P CALL 185D
257Eh  b2 05                FA57h:000Eh    P MOV DL, 05
2580h  f0 8a 07             FA58h:0000h    P LOCK MOV AL, BYTE [BX]
2583h  f0 8a 67 01          FA58h:0003h    P LOCK MOV AH, BYTE [BX+01]
2587h  50                   FA58h:0007h    P PUSH AX
2588h  e8 67 f3             FA58h:0008h    P CALL 18F2
258Bh  b0 2f                FA58h:000Bh    P MOV AL, 2F
258Dh  e8 cd f2             FA58h:000Dh    P CALL 185D
2590h  58                   FA59h:0000h    P POP AX
2591h  3c 7f                FA59h:0001h    P CMP AL, 7F
2593h  73 04                FA59h:0003h    P JNC 2599
2595h  3c 20                FA59h:0005h    P CMP AL, 20
2597h  73 02                FA59h:0007h    P JNC 259B
2599h  b0 2e                FA59h:0009h    P MOV AL, 2E
259Bh  1e                   FA59h:000Bh    P PUSH DS
259Ch  2e 8b 0e 02 00       FA59h:000Ch    P MOV CX, WORD [CS:0002]

; --- [UKLAR] 25A0h-25AFh  (fysisk FA5A0h-FA5AFh, 16 B)  nået R=0 P=8  MOV=36% CTRL=0% DB=0% 1B=23% sjelden=0% FF=0% top=8% dist=46% ascii=42% memMOV=50% avgL=2.2 R=0% n=22 [statistik over 2590h-25BFh] ---
25A1h  8e d9                FA5Ah:0001h    P ? MOV DS, CX
25A3h  3e 88 46 00          FA5Ah:0003h    P ? MOV BYTE [DS:BP+00], AL
25A7h  45                   FA5Ah:0007h    P ? INC BP
25A8h  1f                   FA5Ah:0008h    P ? POP DS
25A9h  86 e0                FA5Ah:0009h    P ? XCHG AL, AH
25ABh  3c 7f                FA5Ah:000Bh    P ? CMP AL, 7F
25ADh  73 04                FA5Ah:000Dh    P ? JNC 25B3
25AFh  3c 20                FA5Ah:000Fh    P ? CMP AL, 20

; --- [KODE] 25B0h-28CFh  (fysisk FA5B0h-FA8CFh, 800 B)  nået R=0 P=363  MOV=41% CTRL=5% DB=0% 1B=23% sjelden=0% FF=0% top=10% dist=60% ascii=35% memMOV=33% avgL=2.2 R=0% n=22 [statistik over 25A0h-25CFh] ---
25B1h  73 02                FA5Bh:0001h    P JNC 25B5
25B3h  b0 2e                FA5Bh:0003h    P MOV AL, 2E
25B5h  1e                   FA5Bh:0005h    P PUSH DS
25B6h  2e 8b 0e 02 00       FA5Bh:0006h    P MOV CX, WORD [CS:0002]
25BBh  8e d9                FA5Bh:000Bh    P MOV DS, CX
25BDh  3e 88 46 00          FA5Bh:000Dh    P MOV BYTE [DS:BP+00], AL
25C1h  45                   FA5Ch:0001h    P INC BP
25C2h  1f                   FA5Ch:0002h    P POP DS
25C3h  b0 20                FA5Ch:0003h    P MOV AL, 20
25C5h  b9 06 00             FA5Ch:0005h    P MOV CX, 0006
25C8h  e8 92 f2             FA5Ch:0008h    P CALL 185D
25CBh  8b c6                FA5Ch:000Bh    P MOV AX, SI
25CDh  3c 4e                FA5Ch:000Dh    P CMP AL, 4E
25CFh  75 2a                FA5Ch:000Fh    P JNZ 25FB
25D1h  e8 57 fe             FA5Dh:0001h    P CALL 242B
25D4h  8b cf                FA5Dh:0004h    P MOV CX, DI
25D6h  80 fd 04             FA5Dh:0006h    P CMP CH, 04
25D9h  74 0c                FA5Dh:0009h    P JZ 25E7
25DBh  f0 88 07             FA5Dh:000Bh    P LOCK MOV BYTE [BX], AL
25DEh  f0 88 67 01          FA5Dh:000Eh    P LOCK MOV BYTE [BX+01], AH
25E2h  80 f9 ff             FA5Eh:0002h    P CMP CL, FF
25E5h  74 06                FA5Eh:0005h    P JZ 25ED
25E7h  8b c1                FA5Eh:0007h    P MOV AX, CX
25E9h  3c 2c                FA5Eh:0009h    P CMP AL, 2C
25EBh  75 53                FA5Eh:000Bh    P JNZ 2640
25EDh  b0 20                FA5Eh:000Dh    P MOV AL, 20
25EFh  e8 6b f2             FA5Eh:000Fh    P CALL 185D
25F2h  43                   FA5Fh:0002h    P INC BX
25F3h  43                   FA5Fh:0003h    P INC BX
25F4h  fe ca                FA5Fh:0004h    P DEC DL
25F6h  75 88                FA5Fh:0006h    P JNZ 2580
25F8h  e9 63 ff             FA5Fh:0008h    P JMPN 255E
25FBh  b0 20                FA5Fh:000Bh    P MOV AL, 20
25FDh  e2 c9                FA5Fh:000Dh    P LOOP 25C8
25FFh  43                   FA5Fh:000Fh    P INC BX
2600h  43                   FA60h:0000h    P INC BX
2601h  fe ca                FA60h:0001h    P DEC DL
2603h  74 03                FA60h:0003h    P JZ 2608
2605h  e9 78 ff             FA60h:0005h    P JMPN 2580
2608h  b0 20                FA60h:0008h    P MOV AL, 20
260Ah  e8 50 f2             FA60h:000Ah    P CALL 185D
260Dh  b0 3c                FA60h:000Dh    P MOV AL, 3C
260Fh  e8 4b f2             FA60h:000Fh    P CALL 185D
2612h  1e                   FA61h:0002h    P PUSH DS
2613h  2e a1 02 00          FA61h:0003h    P MOV AX, [CS:0002]
2617h  8e d8                FA61h:0007h    P MOV DS, AX
2619h  b9 0a 00             FA61h:0009h    P MOV CX, 000A
261Ch  bd 00 64             FA61h:000Ch    P MOV BP, 6400
261Fh  3e 8a 46 00          FA61h:000Fh    P MOV AL, BYTE [DS:BP+00]
2623h  e8 37 f2             FA62h:0003h    P CALL 185D
2626h  45                   FA62h:0006h    P INC BP
2627h  e2 f6                FA62h:0007h    P LOOP 261F
2629h  1f                   FA62h:0009h    P POP DS
262Ah  b0 3e                FA62h:000Ah    P MOV AL, 3E
262Ch  e8 2e f2             FA62h:000Ch    P CALL 185D
262Fh  fe ce                FA62h:000Fh    P DEC DH
2631h  75 c5                FA63h:0001h    P JNZ 25F8
2633h  e8 40 f3             FA63h:0003h    P CALL 1976
2636h  e8 24 f2             FA63h:0006h    P CALL 185D
2639h  3c 2c                FA63h:0009h    P CMP AL, 2C
263Bh  75 03                FA63h:000Bh    P JNZ 2640
263Dh  e9 13 ff             FA63h:000Dh    P JMPN 2553
2640h  e9 76 fe             FA64h:0000h    P JMPN 24B9
2643h  b8 90 06             FA64h:0003h    P MOV AX, 0690
2646h  b9 ff ff             FA64h:0006h    P MOV CX, FFFF
2649h  e8 0d f3             FA64h:0009h    P CALL 1959
264Ch  b8 a1 05             FA64h:000Ch    P MOV AX, 05A1
264Fh  b9 ff ff             FA64h:000Fh    P MOV CX, FFFF
2652h  e8 04 f3             FA65h:0002h    P CALL 1959
2655h  5d                   FA65h:0005h    P POP BP
2656h  5f                   FA65h:0006h    P POP DI
2657h  5e                   FA65h:0007h    P POP SI
2658h  5a                   FA65h:0008h    P POP DX
2659h  59                   FA65h:0009h    P POP CX
265Ah  5b                   FA65h:000Ah    P POP BX
265Bh  58                   FA65h:000Bh    P POP AX
265Ch  1f                   FA65h:000Ch    P POP DS
265Dh  c3                   FA65h:000Dh    P RETN
265Eh  0a 00                                           ? |..|
2660h  52                   FA66h:0000h    P PUSH DX
2661h  53                   FA66h:0001h    P PUSH BX
2662h  e8 f4 f2             FA66h:0002h    P CALL 1959
2665h  8b c3                FA66h:0005h    P MOV AX, BX
2667h  e8 ce f2             FA66h:0007h    P CALL 1938
266Ah  b0 2f                FA66h:000Ah    P MOV AL, 2F
266Ch  e8 ee f1             FA66h:000Ch    P CALL 185D
266Fh  ba 00 00             FA66h:000Fh    P MOV DX, 0000
2672h  8b ca                FA67h:0002h    P MOV CX, DX
2674h  e8 ff f2             FA67h:0004h    P CALL 1976
2677h  3c 0d                FA67h:0007h    P CMP AL, 0D
2679h  74 3a                FA67h:0009h    P JZ 26B5
267Bh  e8 df f1             FA67h:000Bh    P CALL 185D
267Eh  3c 58                FA67h:000Eh    P CMP AL, 58
2680h  75 0d                FA68h:0000h    P JNZ 268F
2682h  8b c1                FA68h:0002h    P MOV AX, CX
2684h  2e f7 36 4e 11       FA68h:0004h    P DIV WORD [CS:114E]
2689h  8b c8                FA68h:0009h    P MOV CX, AX
268Bh  8b d8                FA68h:000Bh    P MOV BX, AX
268Dh  eb e5                FA68h:000Dh    P JMPS 2674
268Fh  3c 30                FA68h:000Fh    P CMP AL, 30
2691h  72 e1                FA69h:0001h    P JC 2674
2693h  3c 3a                FA69h:0003h    P CMP AL, 3A
2695h  73 dd                FA69h:0005h    P JNC 2674
2697h  50                   FA69h:0007h    P PUSH AX
2698h  8b c1                FA69h:0008h    P MOV AX, CX
269Ah  2e f7 26 4e 11       FA69h:000Ah    P MUL WORD [CS:114E]
269Fh  8b c8                FA69h:000Fh    P MOV CX, AX
26A1h  58                   FA6Ah:0001h    P POP AX
26A2h  72 09                FA6Ah:0002h    P JC 26AD
26A4h  2c 30                FA6Ah:0004h    P SUB AL, 30
26A6h  98                   FA6Ah:0006h    P CBW
26A7h  03 c8                FA6Ah:0007h    P ADD CX, AX
26A9h  8b d9                FA6Ah:0009h    P MOV BX, CX
26ABh  73 c7                FA6Ah:000Bh    P JNC 2674
26ADh  bb ff ff             FA6Ah:000Dh    P MOV BX, FFFF
26B0h  b0 3f                FA6Bh:0000h    P MOV AL, 3F
26B2h  e8 a8 f1             FA6Bh:0002h    P CALL 185D
26B5h  b8 90 06             FA6Bh:0005h    P MOV AX, 0690
26B8h  b9 ff ff             FA6Bh:0008h    P MOV CX, FFFF
26BBh  e8 9b f2             FA6Bh:000Bh    P CALL 1959
26BEh  8b c3                FA6Bh:000Eh    P MOV AX, BX
26C0h  5b                   FA6Ch:0000h    P POP BX
26C1h  5a                   FA6Ch:0001h    P POP DX
26C2h  c3                   FA6Ch:0002h    P RETN
26C3h  e8 93 f2             FA6Ch:0003h    P CALL 1959
26C6h  b8 e0 06             FA6Ch:0006h    P MOV AX, 06E0
26C9h  b9 0a 00             FA6Ch:0009h    P MOV CX, 000A
26CCh  e8 8a f2             FA6Ch:000Ch    P CALL 1959
26CFh  a1 2d 01             FA6Ch:000Fh    P MOV AX, [012D]
26D2h  b0 59                FA6Dh:0002h    P MOV AL, 59
26D4h  22 e7                FA6Dh:0004h    P AND AH, BH
26D6h  75 02                FA6Dh:0006h    P JNZ 26DA
26D8h  b0 4e                FA6Dh:0008h    P MOV AL, 4E
26DAh  e8 80 f1             FA6Dh:000Ah    P CALL 185D
26DDh  b0 2f                FA6Dh:000Dh    P MOV AL, 2F
26DFh  e8 7b f1             FA6Dh:000Fh    P CALL 185D
26E2h  e8 91 f2             FA6Eh:0002h    P CALL 1976
26E5h  e8 75 f1             FA6Eh:0005h    P CALL 185D
26E8h  8b 0e 2d 01          FA6Eh:0008h    P MOV CX, WORD [012D]
26ECh  3c 59                FA6Eh:000Ch    P CMP AL, 59
26EEh  75 04                FA6Eh:000Eh    P JNZ 26F4
26F0h  0a ef                FA6Fh:0000h    P OR CH, BH
26F2h  eb 08                FA6Fh:0002h    P JMPS 26FC
26F4h  3c 4e                FA6Fh:0004h    P CMP AL, 4E
26F6h  75 08                FA6Fh:0006h    P JNZ 2700
26F8h  f6 d7                FA6Fh:0008h    P NOT BH
26FAh  22 ef                FA6Fh:000Ah    P AND CH, BH
26FCh  89 0e 2d 01          FA6Fh:000Ch    P MOV WORD [012D], CX
2700h  b8 90 06             FA70h:0000h    P MOV AX, 0690
2703h  b9 ff ff             FA70h:0003h    P MOV CX, FFFF
2706h  e8 50 f2             FA70h:0006h    P CALL 1959
2709h  c3                   FA70h:0009h    P RETN
270Ah  50                   FA70h:000Ah    P PUSH AX
270Bh  53                   FA70h:000Bh    P PUSH BX
270Ch  51                   FA70h:000Ch    P PUSH CX
270Dh  b8 ea 06             FA70h:000Dh    P MOV AX, 06EA
2710h  b9 ff ff             FA71h:0000h    P MOV CX, FFFF
2713h  e8 43 f2             FA71h:0003h    P CALL 1959
2716h  b8 fa 06             FA71h:0006h    P MOV AX, 06FA
2719h  b9 15 00             FA71h:0009h    P MOV CX, 0015
271Ch  bb 00 80             FA71h:000Ch    P MOV BX, 8000
271Fh  e8 a1 ff             FA71h:000Fh    P CALL 26C3
2722h  b8 0f 07             FA72h:0002h    P MOV AX, 070F
2725h  b9 15 00             FA72h:0005h    P MOV CX, 0015
2728h  bb 00 40             FA72h:0008h    P MOV BX, 4000
272Bh  e8 95 ff             FA72h:000Bh    P CALL 26C3
272Eh  b8 24 07             FA72h:000Eh    P MOV AX, 0724
2731h  b9 15 00             FA73h:0001h    P MOV CX, 0015
2734h  bb 00 10             FA73h:0004h    P MOV BX, 1000
2737h  e8 89 ff             FA73h:0007h    P CALL 26C3
273Ah  b8 39 07             FA73h:000Ah    P MOV AX, 0739
273Dh  b9 15 00             FA73h:000Dh    P MOV CX, 0015
2740h  bb 00 08             FA74h:0000h    P MOV BX, 0800
2743h  e8 7d ff             FA74h:0003h    P CALL 26C3
2746h  b8 4e 07             FA74h:0006h    P MOV AX, 074E
2749h  b9 15 00             FA74h:0009h    P MOV CX, 0015
274Ch  bb 00 04             FA74h:000Ch    P MOV BX, 0400
274Fh  e8 71 ff             FA74h:000Fh    P CALL 26C3
2752h  8b 1e 2d 01          FA75h:0002h    P MOV BX, WORD [012D]
2756h  53                   FA75h:0006h    P PUSH BX
2757h  81 e3 ff 00          FA75h:0007h    P AND BX, 00FF
275Bh  b8 64 07             FA75h:000Bh    P MOV AX, 0764
275Eh  b9 0a 00             FA75h:000Eh    P MOV CX, 000A
2761h  e8 fc fe             FA76h:0001h    P CALL 2660
2764h  5b                   FA76h:0004h    P POP BX
2765h  3d 0f 00             FA76h:0005h    P CMP AX, 000F
2768h  72 07                FA76h:0008h    P JC 2771
276Ah  b0 07                FA76h:000Ah    P MOV AL, 07
276Ch  e8 12 00             FA76h:000Ch    P CALL 2781
276Fh  eb e1                FA76h:000Fh    P JMPS 2752
2771h  8a d8                FA77h:0001h    P MOV BL, AL
2773h  89 1e 2d 01          FA77h:0003h    P MOV WORD [012D], BX
2777h  c7 06 30 01 00 00    FA77h:0007h    P MOV WORD [0130], 0000
277Dh  59                   FA77h:000Dh    P POP CX
277Eh  5b                   FA77h:000Eh    P POP BX
277Fh  58                   FA77h:000Fh    P POP AX
2780h  c3                   FA78h:0000h    P RETN
2781h  53                   FA78h:0001h    P PUSH BX
2782h  51                   FA78h:0002h    P PUSH CX
2783h  55                   FA78h:0003h    P PUSH BP
2784h  56                   FA78h:0004h    P PUSH SI
2785h  bb e6 08             FA78h:0005h    P MOV BX, 08E6
2788h  be 03 00             FA78h:0008h    P MOV SI, 0003
278Bh  26 3a 07             FA78h:000Bh    P CMP AL, BYTE [ES:BX]
278Eh  74 04                FA78h:000Eh    P JZ 2794
2790h  03 de                FA79h:0000h    P ADD BX, SI
2792h  eb f7                FA79h:0002h    P JMPS 278B
2794h  43                   FA79h:0004h    P INC BX
2795h  26 8b 2f             FA79h:0005h    P MOV BP, WORD [ES:BX]
2798h  b5 00                FA79h:0008h    P MOV CH, 00
279Ah  26 8a 4e 00          FA79h:000Ah    P MOV CL, BYTE [ES:BP+00]
279Eh  8b f1                FA79h:000Eh    P MOV SI, CX
27A0h  45                   FA7Ah:0000h    P INC BP
27A1h  8b c5                FA7Ah:0001h    P MOV AX, BP
27A3h  e8 b3 f1             FA7Ah:0003h    P CALL 1959
27A6h  26 8a 02             FA7Ah:0006h    P MOV AL, BYTE [ES:BP+SI]
27A9h  3c ff                FA7Ah:0009h    P CMP AL, FF
27ABh  74 03                FA7Ah:000Bh    P JZ 27B0
27ADh  e8 0e 00             FA7Ah:000Dh    P CALL 27BE
27B0h  5e                   FA7Bh:0000h    P POP SI
27B1h  b8 90 06             FA7Bh:0001h    P MOV AX, 0690
27B4h  b9 ff ff             FA7Bh:0004h    P MOV CX, FFFF
27B7h  e8 9f f1             FA7Bh:0007h    P CALL 1959
27BAh  5d                   FA7Bh:000Ah    P POP BP
27BBh  59                   FA7Bh:000Bh    P POP CX
27BCh  5b                   FA7Bh:000Ch    P POP BX
27BDh  c3                   FA7Bh:000Dh    P RETN
27BEh  55                   FA7Bh:000Eh    P PUSH BP
27BFh  53                   FA7Bh:000Fh    P PUSH BX
27C0h  51                   FA7Ch:0000h    P PUSH CX
27C1h  56                   FA7Ch:0001h    P PUSH SI
27C2h  32 e4                FA7Ch:0002h    P XOR AH, AH
27C4h  8b c8                FA7Ch:0004h    P MOV CX, AX
27C6h  bb 6d 08             FA7Ch:0006h    P MOV BX, 086D
27C9h  be 05 00             FA7Ch:0009h    P MOV SI, 0005
27CCh  03 de                FA7Ch:000Ch    P ADD BX, SI
27CEh  e2 fc                FA7Ch:000Eh    P LOOP 27CC
27D0h  2b de                FA7Dh:0000h    P SUB BX, SI
27D2h  26 8b 07             FA7Dh:0002h    P MOV AX, WORD [ES:BX]
27D5h  b9 08 00             FA7Dh:0005h    P MOV CX, 0008
27D8h  e8 7e f1             FA7Dh:0008h    P CALL 1959
27DBh  83 c3 02             FA7Dh:000Bh    P ADD BX, +02
27DEh  26 8b 37             FA7Dh:000Eh    P MOV SI, WORD [ES:BX]
27E1h  8d 2e 21 01          FA7Eh:0001h    P LEA BP, WORD [0121]
27E5h  3e 8b 02             FA7Eh:0005h    P MOV AX, WORD [DS:BP+SI]
27E8h  e8 07 f1             FA7Eh:0008h    P CALL 18F2
27EBh  83 c3 02             FA7Eh:000Bh    P ADD BX, +02
27EEh  26 8a 07             FA7Eh:000Eh    P MOV AL, BYTE [ES:BX]
27F1h  3c ff                FA7Fh:0001h    P CMP AL, FF
27F3h  75 cd                FA7Fh:0003h    P JNZ 27C2
27F5h  5e                   FA7Fh:0005h    P POP SI
27F6h  59                   FA7Fh:0006h    P POP CX
27F7h  5b                   FA7Fh:0007h    P POP BX
27F8h  5d                   FA7Fh:0008h    P POP BP
27F9h  c3                   FA7Fh:0009h    P RETN
27FAh  50                   FA7Fh:000Ah    P PUSH AX
27FBh  53                   FA7Fh:000Bh    P PUSH BX
27FCh  51                   FA7Fh:000Ch    P PUSH CX
27FDh  80 3e 32 01 ff       FA7Fh:000Dh    P CMP BYTE [0132], FF
2802h  75 58                FA80h:0002h    P JNZ 285C
2804h  a0 33 01             FA80h:0004h    P MOV AL, [0133]
2807h  3c 20                FA80h:0007h    P CMP AL, 20
2809h  75 51                FA80h:0009h    P JNZ 285C
280Bh  81 0e 2d 01 00 20    FA80h:000Bh    P OR WORD [012D], 2000
2811h  e8 70 ef             FA81h:0001h    P CALL 1784
2814h  3c 34                FA81h:0004h    P CMP AL, 34
2816h  75 03                FA81h:0006h    P JNZ 281B
2818h  e8 b3 01             FA81h:0008h    P CALL 29CE
281Bh  3c 33                FA81h:000Bh    P CMP AL, 33
281Dh  75 03                FA81h:000Dh    P JNZ 2822
281Fh  e8 e8 fe             FA81h:000Fh    P CALL 270A
2822h  3c 32                FA82h:0002h    P CMP AL, 32
2824h  75 03                FA82h:0004h    P JNZ 2829
2826h  e8 69 fc             FA82h:0006h    P CALL 2492
2829h  3c 31                FA82h:0009h    P CMP AL, 31
282Bh  75 03                FA82h:000Bh    P JNZ 2830
282Dh  e8 35 00             FA82h:000Dh    P CALL 2865
2830h  3c 30                FA83h:0000h    P CMP AL, 30
2832h  74 28                FA83h:0002h    P JZ 285C
2834h  bb 8e 07             FA83h:0004h    P MOV BX, 078E
2837h  26 8a 07             FA83h:0007h    P MOV AL, BYTE [ES:BX]
283Ah  3c ff                FA83h:000Ah    P CMP AL, FF
283Ch  74 06                FA83h:000Ch    P JZ 2844
283Eh  e8 1c f0             FA83h:000Eh    P CALL 185D
2841h  43                   FA84h:0001h    P INC BX
2842h  eb f3                FA84h:0002h    P JMPS 2837
2844h  c6 06 32 01 00       FA84h:0004h    P MOV BYTE [0132], 00
2849h  e8 2a f1             FA84h:0009h    P CALL 1976
284Ch  e8 0e f0             FA84h:000Ch    P CALL 185D
284Fh  50                   FA84h:000Fh    P PUSH AX
2850h  b8 90 06             FA85h:0000h    P MOV AX, 0690
2853h  b9 ff ff             FA85h:0003h    P MOV CX, FFFF
2856h  e8 00 f1             FA85h:0006h    P CALL 1959
2859h  58                   FA85h:0009h    P POP AX
285Ah  eb b8                FA85h:000Ah    P JMPS 2814
285Ch  c6 06 32 01 00       FA85h:000Ch    P MOV BYTE [0132], 00
2861h  59                   FA86h:0001h    P POP CX
2862h  5b                   FA86h:0002h    P POP BX
2863h  58                   FA86h:0003h    P POP AX
2864h  c3                   FA86h:0004h    P RETN
2865h  50                   FA86h:0005h    P PUSH AX
2866h  51                   FA86h:0006h    P PUSH CX
2867h  53                   FA86h:0007h    P PUSH BX
2868h  52                   FA86h:0008h    P PUSH DX
2869h  55                   FA86h:0009h    P PUSH BP
286Ah  56                   FA86h:000Ah    P PUSH SI
286Bh  b8 b8 07             FA86h:000Bh    P MOV AX, 07B8
286Eh  b9 ff ff             FA86h:000Eh    P MOV CX, FFFF
2871h  e8 e5 f0             FA87h:0001h    P CALL 1959
2874h  b9 0e 00             FA87h:0004h    P MOV CX, 000E
2877h  8b c1                FA87h:0007h    P MOV AX, CX
2879h  e8 bc f0             FA87h:0009h    P CALL 1938
287Ch  b0 3d                FA87h:000Ch    P MOV AL, 3D
287Eh  e8 dc ef             FA87h:000Eh    P CALL 185D
2881h  83 f9 00             FA88h:0001h    P CMP CX, +00
2884h  74 36                FA88h:0004h    P JZ 28BC
2886h  51                   FA88h:0006h    P PUSH CX
2887h  bb ae 08             FA88h:0007h    P MOV BX, 08AE
288Ah  be 04 00             FA88h:000Ah    P MOV SI, 0004
288Dh  03 de                FA88h:000Dh    P ADD BX, SI
288Fh  e2 fc                FA88h:000Fh    P LOOP 288D
2891h  2b de                FA89h:0001h    P SUB BX, SI
2893h  26 8b 07             FA89h:0003h    P MOV AX, WORD [ES:BX]
2896h  26 8b 4f 02          FA89h:0006h    P MOV CX, WORD [ES:BX+02]
289Ah  49                   FA89h:000Ah    P DEC CX
289Bh  e8 bb f0             FA89h:000Bh    P CALL 1959
289Eh  59                   FA89h:000Eh    P POP CX
289Fh  51                   FA89h:000Fh    P PUSH CX
28A0h  d1 d9                FA8Ah:0000h    P RCR CX, 1
28A2h  73 0b                FA8Ah:0002h    P JNC 28AF
28A4h  b8 90 06             FA8Ah:0004h    P MOV AX, 0690
28A7h  b9 ff ff             FA8Ah:0007h    P MOV CX, FFFF
28AAh  e8 ac f0             FA8Ah:000Ah    P CALL 1959
28ADh  eb 08                FA8Ah:000Dh    P JMPS 28B7
28AFh  e8 7a ef             FA8Ah:000Fh    P CALL 182C
28B2h  b0 28                FA8Bh:0002h    P MOV AL, 28
28B4h  e8 87 ef             FA8Bh:0004h    P CALL 183E
28B7h  59                   FA8Bh:0007h    P POP CX
28B8h  49                   FA8Bh:0008h    P DEC CX
28B9h  e9 bb ff             FA8Bh:0009h    P JMPN 2877
28BCh  b8 b9 04             FA8Bh:000Ch    P MOV AX, 04B9
28BFh  b9 0c 00             FA8Bh:000Fh    P MOV CX, 000C
28C2h  e8 94 f0             FA8Ch:0002h    P CALL 1959
28C5h  5e                   FA8Ch:0005h    P POP SI
28C6h  5d                   FA8Ch:0006h    P POP BP
28C7h  5a                   FA8Ch:0007h    P POP DX
28C8h  5b                   FA8Ch:0008h    P POP BX
28C9h  59                   FA8Ch:0009h    P POP CX
28CAh  58                   FA8Ch:000Ah    P POP AX
28CBh  c3                   FA8Ch:000Bh    P RETN
28CCh  50                   FA8Ch:000Ch    P PUSH AX
28CDh  53                   FA8Ch:000Dh    P PUSH BX
28CEh  51                   FA8Ch:000Eh    P PUSH CX
28CFh  52                   FA8Ch:000Fh    P PUSH DX

; --- [UKLAR] 28D0h-28FFh  (fysisk FA8D0h-FA8FFh, 48 B)  nået R=0 P=26  MOV=29% CTRL=7% DB=0% 1B=64% sjelden=0% FF=0% top=17% dist=62% ascii=40% memMOV=62% avgL=1.7 R=0% n=28 [statistik over 28C0h-28EFh] ---
28D0h  bb 54 00             FA8Dh:0000h    P ? MOV BX, 0054
28D3h  b9 11 00             FA8Dh:0003h    P ? MOV CX, 0011
28D6h  c6 07 00             FA8Dh:0006h    P ? MOV BYTE [BX], 00
28D9h  43                   FA8Dh:0009h    P ? INC BX
28DAh  e2 fa                FA8Dh:000Ah    P ? LOOP 28D6
28DCh  bb 50 00             FA8Dh:000Ch    P ? MOV BX, 0050
28DFh  c7 07 00 00          FA8Dh:000Fh    P ? MOV WORD [BX], 0000
28E3h  43                   FA8Eh:0003h    P ? INC BX
28E4h  43                   FA8Eh:0004h    P ? INC BX
28E5h  8b 17                FA8Eh:0005h    P ? MOV DX, WORD [BX]
28E7h  43                   FA8Eh:0007h    P ? INC BX
28E8h  43                   FA8Eh:0008h    P ? INC BX
28E9h  c7 07 00 80          FA8Eh:0009h    P ? MOV WORD [BX], 8000
28EDh  43                   FA8Eh:000Dh    P ? INC BX
28EEh  43                   FA8Eh:000Eh    P ? INC BX
28EFh  89 17                FA8Eh:000Fh    P ? MOV WORD [BX], DX
28F1h  43                   FA8Fh:0001h    P ? INC BX
28F2h  43                   FA8Fh:0002h    P ? INC BX
28F3h  c7 07 00 20          FA8Fh:0003h    P ? MOV WORD [BX], 2000
28F7h  43                   FA8Fh:0007h    P ? INC BX
28F8h  43                   FA8Fh:0008h    P ? INC BX
28F9h  4a                   FA8Fh:0009h    P ? DEC DX
28FAh  89 17                FA8Fh:000Ah    P ? MOV WORD [BX], DX
28FCh  43                   FA8Fh:000Ch    P ? INC BX
28FDh  43                   FA8Fh:000Dh    P ? INC BX
28FEh  ba 20 02             FA8Fh:000Eh    P ? MOV DX, 0220

; --- [KODE] 2900h-2C9Fh  (fysisk FA900h-FAC9Fh, 928 B)  nået R=0 P=334  MOV=36% CTRL=0% DB=0% 1B=40% sjelden=0% FF=2% top=15% dist=65% ascii=33% memMOV=44% avgL=1.9 R=0% n=25 [statistik over 28F0h-291Fh] ---
2901h  ec                   FA90h:0001h    P IN AL, DX
2902h  b2 20                FA90h:0002h    P MOV DL, 20
2904h  84 c2                FA90h:0004h    P TEST DL, AL
2906h  75 03                FA90h:0006h    P JNZ 290B
2908h  c6 07 ff             FA90h:0008h    P MOV BYTE [BX], FF
290Bh  43                   FA90h:000Bh    P INC BX
290Ch  d0 da                FA90h:000Ch    P RCR DL, 1
290Eh  73 f4                FA90h:000Eh    P JNC 2904
2910h  ba 72 00             FA91h:0000h    P MOV DX, 0072
2913h  ec                   FA91h:0003h    P IN AL, DX
2914h  b1 05                FA91h:0004h    P MOV CL, 05
2916h  d2 e8                FA91h:0006h    P SHR AL, CL
2918h  24 03                FA91h:0008h    P AND AL, 03
291Ah  a2 62 00             FA91h:000Ah    P MOV [0062], AL
291Dh  ba 10 02             FA91h:000Dh    P MOV DX, 0210
2920h  b0 47                FA92h:0000h    P MOV AL, 47
2922h  ee                   FA92h:0002h    P OUT DX, AL
2923h  b9 02 00             FA92h:0003h    P MOV CX, 0002
2926h  ba 00 02             FA92h:0006h    P MOV DX, 0200
2929h  ec                   FA92h:0009h    P IN AL, DX
292Ah  a8 80                FA92h:000Ah    P TEST AL, 80
292Ch  75 06                FA92h:000Ch    P JNZ 2934
292Eh  fe 06 63 00          FA92h:000Eh    P INC BYTE [0063]
2932h  eb 07                FA93h:0002h    P JMPS 293B
2934h  51                   FA93h:0004h    P PUSH CX
2935h  e8 54 2d             FA93h:0005h    P CALL 568C
2938h  59                   FA93h:0008h    P POP CX
2939h  73 f3                FA93h:0009h    P JNC 292E
293Bh  ba 10 02             FA93h:000Bh    P MOV DX, 0210
293Eh  b0 46                FA93h:000Eh    P MOV AL, 46
2940h  ee                   FA94h:0000h    P OUT DX, AL
2941h  e2 e3                FA94h:0001h    P LOOP 2926
2943h  b0 00                FA94h:0003h    P MOV AL, 00
2945h  e6 10                FA94h:0005h    P OUT 10, AL
2947h  b0 06                FA94h:0007h    P MOV AL, 06
2949h  e6 76                FA94h:0009h    P OUT 76, AL
294Bh  b0 01                FA94h:000Bh    P MOV AL, 01
294Dh  e6 76                FA94h:000Dh    P OUT 76, AL
294Fh  b3 ff                FA94h:000Fh    P MOV BL, FF
2951h  fe cb                FA95h:0001h    P DEC BL
2953h  0a db                FA95h:0003h    P OR BL, BL
2955h  75 fa                FA95h:0005h    P JNZ 2951
2957h  b0 00                FA95h:0007h    P MOV AL, 00
2959h  e6 76                FA95h:0009h    P OUT 76, AL
295Bh  b4 01                FA95h:000Bh    P MOV AH, 01
295Dh  b9 08 00             FA95h:000Dh    P MOV CX, 0008
2960h  50                   FA96h:0000h    P PUSH AX
2961h  b8 10 27             FA96h:0001h    P MOV AX, 2710
2964h  e8 18 f9             FA96h:0004h    P CALL 227F
2967h  58                   FA96h:0007h    P POP AX
2968h  49                   FA96h:0008h    P DEC CX
2969h  b3 ff                FA96h:0009h    P MOV BL, FF
296Bh  fe cb                FA96h:000Bh    P DEC BL
296Dh  0a db                FA96h:000Dh    P OR BL, BL
296Fh  75 07                FA96h:000Fh    P JNZ 2978
2971h  c6 06 20 01 23       FA97h:0001h    P MOV BYTE [0120], 23
2976h  eb 51                FA97h:0006h    P JMPS 29C9
2978h  e4 72                FA97h:0008h    P IN AL, 72
297Ah  24 08                FA97h:000Ah    P AND AL, 08
297Ch  75 ed                FA97h:000Ch    P JNZ 296B
297Eh  8a c4                FA97h:000Eh    P MOV AL, AH
2980h  e6 10                FA98h:0000h    P OUT 10, AL
2982h  b0 07                FA98h:0002h    P MOV AL, 07
2984h  e6 76                FA98h:0004h    P OUT 76, AL
2986h  bb ff ff             FA98h:0006h    P MOV BX, FFFF
2989h  4b                   FA98h:0009h    P DEC BX
298Ah  0b db                FA98h:000Ah    P OR BX, BX
298Ch  74 2b                FA98h:000Ch    P JZ 29B9
298Eh  e4 72                FA98h:000Eh    P IN AL, 72
2990h  24 08                FA99h:0000h    P AND AL, 08
2992h  74 f5                FA99h:0002h    P JZ 2989
2994h  8a 16 64 00          FA99h:0004h    P MOV DL, BYTE [0064]
2998h  0a d4                FA99h:0008h    P OR DL, AH
299Ah  88 16 64 00          FA99h:000Ah    P MOV BYTE [0064], DL
299Eh  b0 06                FA99h:000Eh    P MOV AL, 06
29A0h  e6 76                FA9Ah:0000h    P OUT 76, AL
29A2h  d0 e4                FA9Ah:0002h    P SHL AH, 1
29A4h  b0 01                FA9Ah:0004h    P MOV AL, 01
29A6h  e6 76                FA9Ah:0006h    P OUT 76, AL
29A8h  b3 ff                FA9Ah:0008h    P MOV BL, FF
29AAh  fe cb                FA9Ah:000Ah    P DEC BL
29ACh  0a db                FA9Ah:000Ch    P OR BL, BL
29AEh  75 fa                FA9Ah:000Eh    P JNZ 29AA
29B0h  b0 00                FA9Bh:0000h    P MOV AL, 00
29B2h  e6 76                FA9Bh:0002h    P OUT 76, AL
29B4h  e3 13                FA9Bh:0004h    P JCXZ 29C9
29B6h  e9 a7 ff             FA9Bh:0006h    P JMPN 2960
29B9h  8a c4                FA9Bh:0009h    P MOV AL, AH
29BBh  f6 d0                FA9Bh:000Bh    P NOT AL
29BDh  8a 16 64 00          FA9Bh:000Dh    P MOV DL, BYTE [0064]
29C1h  22 d0                FA9Ch:0001h    P AND DL, AL
29C3h  88 16 64 00          FA9Ch:0003h    P MOV BYTE [0064], DL
29C7h  eb d5                FA9Ch:0007h    P JMPS 299E
29C9h  5a                   FA9Ch:0009h    P POP DX
29CAh  59                   FA9Ch:000Ah    P POP CX
29CBh  5b                   FA9Ch:000Bh    P POP BX
29CCh  58                   FA9Ch:000Ch    P POP AX
29CDh  c3                   FA9Ch:000Dh    P RETN
29CEh  50                   FA9Ch:000Eh    P PUSH AX
29CFh  53                   FA9Ch:000Fh    P PUSH BX
29D0h  51                   FA9Dh:0000h    P PUSH CX
29D1h  b8 2a 08             FA9Dh:0001h    P MOV AX, 082A
29D4h  b9 ff ff             FA9Dh:0004h    P MOV CX, FFFF
29D7h  e8 7f ef             FA9Dh:0007h    P CALL 1959
29DAh  b9 29 00             FA9Dh:000Ah    P MOV CX, 0029
29DDh  b0 2d                FA9Dh:000Dh    P MOV AL, 2D
29DFh  e8 7b ee             FA9Dh:000Fh    P CALL 185D
29E2h  e2 f9                FA9Eh:0002h    P LOOP 29DD
29E4h  b8 90 06             FA9Eh:0004h    P MOV AX, 0690
29E7h  b9 ff ff             FA9Eh:0007h    P MOV CX, FFFF
29EAh  e8 6c ef             FA9Eh:000Ah    P CALL 1959
29EDh  bb 54 00             FA9Eh:000Dh    P MOV BX, 0054
29F0h  8b 47 02             FA9Fh:0000h    P MOV AX, WORD [BX+02]
29F3h  b1 06                FA9Fh:0003h    P MOV CL, 06
29F5h  d3 e0                FA9Fh:0005h    P SHL AX, CL
29F7h  8b 17                FA9Fh:0007h    P MOV DX, WORD [BX]
29F9h  b1 0a                FA9Fh:0009h    P MOV CL, 0A
29FBh  d3 ea                FA9Fh:000Bh    P SHR DX, CL
29FDh  03 c2                FA9Fh:000Dh    P ADD AX, DX
29FFh  e8 36 ef             FA9Fh:000Fh    P CALL 1938
2A02h  b8 55 08             FAA0h:0002h    P MOV AX, 0855
2A05h  b9 0c 00             FAA0h:0005h    P MOV CX, 000C
2A08h  80 3e 5d 00 ff       FAA0h:0008h    P CMP BYTE [005D], FF
2A0Dh  74 02                FAA0h:000Dh    P JZ 2A11
2A0Fh  03 c1                FAA0h:000Fh    P ADD AX, CX
2A11h  e8 45 ef             FAA1h:0001h    P CALL 1959
2A14h  b4 00                FAA1h:0004h    P MOV AH, 00
2A16h  a0 63 00             FAA1h:0006h    P MOV AL, [0063]
2A19h  e8 1c ef             FAA1h:0009h    P CALL 1938
2A1Ch  b9 06 00             FAA1h:000Ch    P MOV CX, 0006
2A1Fh  b0 20                FAA1h:000Fh    P MOV AL, 20
2A21h  e8 39 ee             FAA2h:0001h    P CALL 185D
2A24h  e2 f9                FAA2h:0004h    P LOOP 2A1F
2A26h  b9 08 00             FAA2h:0006h    P MOV CX, 0008
2A29h  a0 64 00             FAA2h:0009h    P MOV AL, [0064]
2A2Ch  d0 e0                FAA2h:000Ch    P SHL AL, 1
2A2Eh  73 0d                FAA2h:000Eh    P JNC 2A3D
2A30h  50                   FAA3h:0000h    P PUSH AX
2A31h  8b c1                FAA3h:0001h    P MOV AX, CX
2A33h  48                   FAA3h:0003h    P DEC AX
2A34h  e8 bb ee             FAA3h:0004h    P CALL 18F2
2A37h  b0 20                FAA3h:0007h    P MOV AL, 20
2A39h  e8 21 ee             FAA3h:0009h    P CALL 185D
2A3Ch  58                   FAA3h:000Ch    P POP AX
2A3Dh  e2 ed                FAA3h:000Dh    P LOOP 2A2C
2A3Fh  b8 90 06             FAA3h:000Fh    P MOV AX, 0690
2A42h  b9 ff ff             FAA4h:0002h    P MOV CX, FFFF
2A45h  e8 11 ef             FAA4h:0005h    P CALL 1959
2A48h  59                   FAA4h:0008h    P POP CX
2A49h  5b                   FAA4h:0009h    P POP BX
2A4Ah  58                   FAA4h:000Ah    P POP AX
2A4Bh  c3                   FAA4h:000Bh    P RETN
2A4Ch  50                   FAA4h:000Ch    P PUSH AX
2A4Dh  51                   FAA4h:000Dh    P PUSH CX
2A4Eh  52                   FAA4h:000Eh    P PUSH DX
2A4Fh  e8 dc 00             FAA4h:000Fh    P CALL 2B2E
2A52h  a0 20 01             FAA5h:0002h    P MOV AL, [0120]
2A55h  3c 00                FAA5h:0005h    P CMP AL, 00
2A57h  75 0c                FAA5h:0007h    P JNZ 2A65
2A59h  b8 9b 06             FAA5h:0009h    P MOV AX, 069B
2A5Ch  b9 ff ff             FAA5h:000Ch    P MOV CX, FFFF
2A5Fh  e8 f7 ee             FAA5h:000Fh    P CALL 1959
2A62h  e9 8f 00             FAA6h:0002h    P JMPN 2AF4
2A65h  e8 19 fd             FAA6h:0005h    P CALL 2781
2A68h  e8 c1 ed             FAA6h:0008h    P CALL 182C
2A6Bh  50                   FAA6h:000Bh    P PUSH AX
2A6Ch  06                   FAA6h:000Ch    P PUSH ES
2A6Dh  53                   FAA6h:000Dh    P PUSH BX
2A6Eh  a1 3c 01             FAA6h:000Eh    P MOV AX, [013C]
2A71h  8e c0                FAA7h:0001h    P MOV ES, AX
2A73h  bb 00 50             FAA7h:0003h    P MOV BX, 5000
2A76h  26 c7 07 00 8e       FAA7h:0006h    P MOV WORD [ES:BX], 8E00
2A7Bh  26 c7 47 02 00 04    FAA7h:000Bh    P MOV WORD [ES:BX+02], 0400
2A81h  5b                   FAA8h:0001h    P POP BX
2A82h  07                   FAA8h:0002h    P POP ES
2A83h  b0 00                FAA8h:0003h    P MOV AL, 00
2A85h  b4 30                FAA8h:0005h    P MOV AH, 30
2A87h  e8 b4 ed             FAA8h:0007h    P CALL 183E
2A8Ah  b8 92 06             FAA8h:000Ah    P MOV AX, 0692
2A8Dh  b9 07 00             FAA8h:000Dh    P MOV CX, 0007
2A90h  e8 c6 ee             FAA9h:0000h    P CALL 1959
2A93h  b4 00                FAA9h:0003h    P MOV AH, 00
2A95h  a0 20 01             FAA9h:0005h    P MOV AL, [0120]
2A98h  e8 9d ee             FAA9h:0008h    P CALL 1938
2A9Bh  b0 0d                FAA9h:000Bh    P MOV AL, 0D
2A9Dh  e8 bd ed             FAA9h:000Dh    P CALL 185D
2AA0h  b0 0a                FAAAh:0000h    P MOV AL, 0A
2AA2h  e8 b8 ed             FAAAh:0002h    P CALL 185D
2AA5h  58                   FAAAh:0005h    P POP AX
2AA6h  e8 95 ed             FAAAh:0006h    P CALL 183E
2AA9h  a1 2d 01             FAAAh:0009h    P MOV AX, [012D]
2AACh  25 00 80             FAAAh:000Ch    P AND AX, 8000
2AAFh  74 43                FAAAh:000Fh    P JZ 2AF4
2AB1h  b8 77 07             FAABh:0001h    P MOV AX, 0777
2AB4h  b9 ff ff             FAABh:0004h    P MOV CX, FFFF
2AB7h  e8 9f ee             FAABh:0007h    P CALL 1959
2ABAh  fb                   FAABh:000Ah    P STI
2ABBh  e8 3f 00             FAABh:000Bh    P CALL 2AFD
2ABEh  fa                   FAABh:000Eh    P CLI
2ABFh  c7 06 35 01 00 00    FAABh:000Fh    P MOV WORD [0135], 0000
2AC5h  fb                   FAACh:0005h    P STI
2AC6h  81 3e 35 01 58 02    FAACh:0006h    P CMP WORD [0135], 0258
2ACCh  fa                   FAACh:000Ch    P CLI
2ACDh  73 eb                FAACh:000Dh    P JNC 2ABA
2ACFh  a0 32 01             FAACh:000Fh    P MOV AL, [0132]
2AD2h  3c ff                FAADh:0002h    P CMP AL, FF
2AD4h  75 ef                FAADh:0004h    P JNZ 2AC5
2AD6h  80 3e 33 01 20       FAADh:0006h    P CMP BYTE [0133], 20
2ADBh  75 e8                FAADh:000Bh    P JNZ 2AC5
2ADDh  e8 1a fd             FAADh:000Dh    P CALL 27FA
2AE0h  a1 2d 01             FAAEh:0000h    P MOV AX, [012D]
2AE3h  a9 00 40             FAAEh:0003h    P TEST AX, 4000
2AE6h  75 0c                FAAEh:0006h    P JNZ 2AF4
2AE8h  83 3e 30 01 00       FAAEh:0008h    P CMP WORD [0130], +00
2AEDh  75 05                FAAEh:000Dh    P JNZ 2AF4
2AEFh  fe c8                FAAEh:000Fh    P DEC AL
2AF1h  a3 2d 01             FAAFh:0001h    P MOV [012D], AX
2AF4h  c6 06 20 01 00       FAAFh:0004h    P MOV BYTE [0120], 00
2AF9h  5a                   FAAFh:0009h    P POP DX
2AFAh  59                   FAAFh:000Ah    P POP CX
2AFBh  58                   FAAFh:000Bh    P POP AX
2AFCh  c3                   FAAFh:000Ch    P RETN
2AFDh  50                   FAAFh:000Dh    P PUSH AX
2AFEh  53                   FAAFh:000Eh    P PUSH BX
2AFFh  51                   FAAFh:000Fh    P PUSH CX
2B00h  b5 00                FAB0h:0000h    P MOV CH, 00
2B02h  8a 0e 20 01          FAB0h:0002h    P MOV CL, BYTE [0120]
2B06h  b3 01                FAB0h:0006h    P MOV BL, 01
2B08h  80 3e 32 01 ff       FAB0h:0008h    P CMP BYTE [0132], FF
2B0Dh  74 1b                FAB0h:000Dh    P JZ 2B2A
2B0Fh  b8 e8 03             FAB0h:000Fh    P MOV AX, 03E8
2B12h  80 e3 03             FAB1h:0002h    P AND BL, 03
2B15h  75 03                FAB1h:0005h    P JNZ 2B1A
2B17h  05 e8 03             FAB1h:0007h    P ADD AX, 03E8
2B1Ah  9c                   FAB1h:000Ah    P PUSHF
2B1Bh  fa                   FAB1h:000Bh    P CLI
2B1Ch  e8 55 ef             FAB1h:000Ch    P CALL 1A74
2B1Fh  9d                   FAB1h:000Fh    P POPF
2B20h  fe c3                FAB2h:0000h    P INC BL
2B22h  b8 50 c3             FAB2h:0002h    P MOV AX, C350
2B25h  e8 57 f7             FAB2h:0005h    P CALL 227F
2B28h  e2 de                FAB2h:0008h    P LOOP 2B08
2B2Ah  59                   FAB2h:000Ah    P POP CX
2B2Bh  5b                   FAB2h:000Bh    P POP BX
2B2Ch  58                   FAB2h:000Ch    P POP AX
2B2Dh  c3                   FAB2h:000Dh    P RETN
2B2Eh  06                   FAB2h:000Eh    P PUSH ES
2B2Fh  50                   FAB2h:000Fh    P PUSH AX
2B30h  51                   FAB3h:0000h    P PUSH CX
2B31h  57                   FAB3h:0001h    P PUSH DI
2B32h  fc                   FAB3h:0002h    P CLD
2B33h  a1 3c 01             FAB3h:0003h    P MOV AX, [013C]
2B36h  8e c0                FAB3h:0006h    P MOV ES, AX
2B38h  bf 00 50             FAB3h:0008h    P MOV DI, 5000
2B3Bh  b9 50 00             FAB3h:000Bh    P MOV CX, 0050
2B3Eh  33 c0                FAB3h:000Eh    P XOR AX, AX
2B40h  f3 ab                FAB4h:0000h    P REP STOSW
2B42h  5f                   FAB4h:0002h    P POP DI
2B43h  59                   FAB4h:0003h    P POP CX
2B44h  58                   FAB4h:0004h    P POP AX
2B45h  07                   FAB4h:0005h    P POP ES
2B46h  c3                   FAB4h:0006h    P RETN
2B47h  a1 2d 01             FAB4h:0007h    P MOV AX, [012D]
2B4Ah  50                   FAB4h:000Ah    P PUSH AX
2B4Bh  0d 00 80             FAB4h:000Bh    P OR AX, 8000
2B4Eh  a3 2d 01             FAB4h:000Eh    P MOV [012D], AX
2B51h  b8 83 07             FAB5h:0001h    P MOV AX, 0783
2B54h  b9 0b 00             FAB5h:0004h    P MOV CX, 000B
2B57h  e8 ff ed             FAB5h:0007h    P CALL 1959
2B5Ah  a1 30 01             FAB5h:000Ah    P MOV AX, [0130]
2B5Dh  e8 d8 ed             FAB5h:000Dh    P CALL 1938
2B60h  b8 90 06             FAB6h:0000h    P MOV AX, 0690
2B63h  b9 ff ff             FAB6h:0003h    P MOV CX, FFFF
2B66h  e8 f0 ed             FAB6h:0006h    P CALL 1959
2B69h  58                   FAB6h:0009h    P POP AX
2B6Ah  a3 2d 01             FAB6h:000Ah    P MOV [012D], AX
2B6Dh  c3                   FAB6h:000Dh    P RETN
2B6Eh  50                   FAB6h:000Eh    P PUSH AX
2B6Fh  53                   FAB6h:000Fh    P PUSH BX
2B70h  51                   FAB7h:0000h    P PUSH CX
2B71h  57                   FAB7h:0001h    P PUSH DI
2B72h  56                   FAB7h:0002h    P PUSH SI
2B73h  8b 0e 2d 01          FAB7h:0003h    P MOV CX, WORD [012D]
2B77h  e8 b2 ec             FAB7h:0007h    P CALL 182C
2B7Ah  50                   FAB7h:000Ah    P PUSH AX
2B7Bh  8a c1                FAB7h:000Bh    P MOV AL, CL
2B7Dh  fe c8                FAB7h:000Dh    P DEC AL
2B7Fh  b4 02                FAB7h:000Fh    P MOV AH, 02
2B81h  e8 ba ec             FAB8h:0001h    P CALL 183E
2B84h  b0 2a                FAB8h:0004h    P MOV AL, 2A
2B86h  e8 d4 ec             FAB8h:0006h    P CALL 185D
2B89h  58                   FAB8h:0009h    P POP AX
2B8Ah  e8 b1 ec             FAB8h:000Ah    P CALL 183E
2B8Dh  f7 c1 ff 00          FAB8h:000Dh    P TEST CX, 00FF
2B91h  75 09                FAB9h:0001h    P JNZ 2B9C
2B93h  ff 06 30 01          FAB9h:0003h    P INC WORD [0130]
2B97h  e8 ad ff             FAB9h:0007h    P CALL 2B47
2B9Ah  eb 06                FAB9h:000Ah    P JMPS 2BA2
2B9Ch  f7 c1 00 40          FAB9h:000Ch    P TEST CX, 4000
2BA0h  75 f1                FABAh:0000h    P JNZ 2B93
2BA2h  8b 0e 2d 01          FABAh:0002h    P MOV CX, WORD [012D]
2BA6h  81 e1 ff 00          FABAh:0006h    P AND CX, 00FF
2BAAh  8b f9                FABAh:000Ah    P MOV DI, CX
2BACh  80 f9 00             FABAh:000Ch    P CMP CL, 00
2BAFh  74 23                FABAh:000Fh    P JZ 2BD4
2BB1h  bb ae 08             FABBh:0001h    P MOV BX, 08AE
2BB4h  be 04 00             FABBh:0004h    P MOV SI, 0004
2BB7h  03 de                FABBh:0007h    P ADD BX, SI
2BB9h  e2 fc                FABBh:0009h    P LOOP 2BB7
2BBBh  2b de                FABBh:000Bh    P SUB BX, SI
2BBDh  26 8b 07             FABBh:000Dh    P MOV AX, WORD [ES:BX]
2BC0h  26 8b 4f 02          FABCh:0000h    P MOV CX, WORD [ES:BX+02]
2BC4h  e8 92 ed             FABCh:0004h    P CALL 1959
2BC7h  d1 e7                FABCh:0007h    P SHL DI, 1
2BC9h  26 ff 95 90 08       FABCh:0009h    P CALL WORD [ES:DI+0890]
2BCEh  5e                   FABCh:000Eh    P POP SI
2BCFh  5f                   FABCh:000Fh    P POP DI
2BD0h  59                   FABDh:0000h    P POP CX
2BD1h  5b                   FABDh:0001h    P POP BX
2BD2h  58                   FABDh:0002h    P POP AX
2BD3h  c3                   FABDh:0003h    P RETN
2BD4h  52                   FABDh:0004h    P PUSH DX
2BD5h  50                   FABDh:0005h    P PUSH AX
2BD6h  ba 76 00             FABDh:0006h    P MOV DX, 0076
2BD9h  b0 0e                FABDh:0009h    P MOV AL, 0E
2BDBh  ee                   FABDh:000Bh    P OUT DX, AL
2BDCh  b8 78 00             FABDh:000Ch    P MOV AX, 0078
2BDFh  e8 a7 f6             FABDh:000Fh    P CALL 2289
2BE2h  ba 76 00             FABEh:0002h    P MOV DX, 0076
2BE5h  b0 0f                FABEh:0005h    P MOV AL, 0F
2BE7h  ee                   FABEh:0007h    P OUT DX, AL
2BE8h  58                   FABEh:0008h    P POP AX
2BE9h  5a                   FABEh:0009h    P POP DX
2BEAh  eb dd                FABEh:000Ah    P JMPS 2BC9
2BECh  8d 06 00 04 b9 00 10 e8 26 f6 b9 02 00 f7 06 2d ? |........&......-|
2BFCh  01 00 40 74 03 b9 3c 00 b8 50 c3 e8 75 f6 e2 f8 ? |..@t..<..P..u...|
2C0Ch  f7 06 2d 01 00 04 75 1e b9 64 00 51 8d 1e 00 04 ? |..-...u..d.Q....|
2C1Ch  b9 00 10 be 00 00 b8 00 00 3b 00 75 0a 83 c6 02 ? |.........;.u....|
2C2Ch  40 e2 f6 59 e2 e5 c3 59 89 36 21 01 a3 23 01 8b ? |@..Y...Y.6!..#..|
2C3Ch  00 a3 25 01 c6 06 20 01 09 c3 ba 60 ff b8 00 00 ? |..%... ....`....|
2C4Ch  ef ba 62 ff b8 10 27 a3 23 01 ef ba 66 ff b8 00 ? |..b...'.#...f...|
2C5Ch  c0 ef bb e8 03 ed a9 20 00 75 0d b1 f0 d2 e9 ed ? |....... .u......|
2C6Ch  a9 20 00 75 1d 4b 75 f3 f7 06 2d 01 00 08 75 10 ? |. .u.Ku...-...u.|
2C7Ch  c6 06 20 01 0a 83 ea 06 89 16 21 01 ed a3 25 01 ? |.. .......!...%.|
2C8Ch  eb 4b ba 58 ff b8 00 00 ef ba 5a ff b8 05 00 a3 ? |.K.X......Z.....|
2C9Ch  23 01 ef ba                                     ? |#...|

; --- [DATA] 2CA0h-2CAFh  (fysisk FACA0h-FACAFh, 16 B)  intet nået  MOV=65% CTRL=0% DB=0% 1B=30% sjelden=0% FF=12% top=15% dist=38% ascii=17% memMOV=8% avgL=2.4 R=0% n=20 [statistik over 2C90h-2CBFh] ---
2CA0h  5e ff b8 08 c0 ef ba 60 ff b8 00 00 ef ba 62 ff |^......`......b.|

; --- [KODE] 2CB0h-2CDFh  (fysisk FACB0h-FACDFh, 48 B)  intet nået  MOV=48% CTRL=0% DB=0% 1B=29% sjelden=0% FF=10% top=10% dist=56% ascii=19% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 2CA0h-2CCFh] ---
2CB0h  b8 10 27 ef ba 66 ff b8 00 c0 05 01 00 ef ba 5e ? |..'..f.........^|
2CC0h  ff bb 50 c3 ed a9 20 00 75 aa b1 f0 d2 e9 ed a9 ? |..P... .u.......|
2CD0h  20 00 75 05 4b 75 f3 eb 9b ba 60 ff b8 00 00 ef ? | .u.Ku....`.....|

; --- [DATA] 2CE0h-2CEFh  (fysisk FACE0h-FACEFh, 16 B)  nået R=0 P=7  MOV=43% CTRL=0% DB=0% 1B=33% sjelden=0% FF=8% top=12% dist=50% ascii=19% memMOV=0% avgL=2.2 R=0% n=21 [statistik over 2CD0h-2CFFh] ---
2CE0h  ba 62 ff b8 10 27 ef ba 66 ff b8 00 c0 ef ba 58 |.b...'..f......X|

; --- [KODE] 2CF0h-2D2Fh  (fysisk FACF0h-FAD2Fh, 64 B)  nået R=0 P=14  MOV=41% CTRL=9% DB=0% 1B=41% sjelden=0% FF=6% top=12% dist=44% ascii=17% memMOV=0% avgL=2.2 R=0% n=22 [statistik over 2CE0h-2D0Fh] ---
2CF1h  b8 00 00             FACFh:0001h    P MOV AX, 0000
2CF4h  ef                   FACFh:0004h    P OUT DX, AX
2CF5h  83 c2 02             FACFh:0005h    P ADD DX, +02
2CF8h  b8 e8 03             FACFh:0008h    P MOV AX, 03E8
2CFBh  ef                   FACFh:000Bh    P OUT DX, AX
2CFCh  83 c2 02             FACFh:000Ch    P ADD DX, +02
2CFFh  ef                   FACFh:000Fh    P OUT DX, AX
2D00h  83 c2 02             FAD0h:0000h    P ADD DX, +02
2D03h  b8 02 c0             FAD0h:0003h    P MOV AX, C002
2D06h  ef                   FAD0h:0006h    P OUT DX, AX
2D07h  b8 50 c3             FAD0h:0007h    P MOV AX, C350
2D0Ah  e8 72 f5             FAD0h:000Ah    P CALL 227F
2D0Dh  c3                   FAD0h:000Dh    P RETN
2D0Eh  50 53 51 52 ba c0 ff b1 04 8c db 81 e3 ff 0f d3 ? |PSQR............|
2D1Eh  e3 b8 00 04 03 c3 ef 8c d8 25 00 f0 86 c4 d2 e8 ? |.........%......|
2D2Eh  83 c2 02             FAD2h:000Eh    P ADD DX, +02

; --- [DATA] 2D30h-2D3Fh  (fysisk FAD30h-FAD3Fh, 16 B)  nået R=0 P=7  MOV=19% CTRL=0% DB=0% 1B=19% sjelden=0% FF=0% top=10% dist=44% ascii=6% memMOV=0% avgL=2.2 R=0% n=21 [statistik over 2D20h-2D4Fh] ---
2D30h  02 ef b8 00 24 03 c3 83 c2 02 ef 8c d8 25 00 f0 |....$........%..|

; --- [KODE] 2D40h-2D6Fh  (fysisk FAD40h-FAD6Fh, 48 B)  nået R=0 P=21  MOV=32% CTRL=0% DB=0% 1B=23% sjelden=0% FF=2% top=10% dist=60% ascii=4% memMOV=0% avgL=2.3 R=0% n=22 [statistik over 2D30h-2D5Fh] ---
2D40h  86 c4                FAD4h:0000h    P XCHG AH, AL
2D42h  d2 e8                FAD4h:0002h    P SHR AL, CL
2D44h  83 c2 02             FAD4h:0004h    P ADD DX, +02
2D47h  ef                   FAD4h:0007h    P OUT DX, AX
2D48h  b8 00 10             FAD4h:0008h    P MOV AX, 1000
2D4Bh  d1 e0                FAD4h:000Bh    P SHL AX, 1
2D4Dh  83 c2 02             FAD4h:000Dh    P ADD DX, +02
2D50h  ef                   FAD5h:0000h    P OUT DX, AX
2D51h  b8 06 b6             FAD5h:0001h    P MOV AX, B606
2D54h  83 c2 02             FAD5h:0004h    P ADD DX, +02
2D57h  ef                   FAD5h:0007h    P OUT DX, AX
2D58h  ba d0 ff             FAD5h:0008h    P MOV DX, FFD0
2D5Bh  b1 04                FAD5h:000Bh    P MOV CL, 04
2D5Dh  8c db                FAD5h:000Dh    P MOV BX, DS
2D5Fh  81 e3 ff 0f          FAD5h:000Fh    P AND BX, 0FFF
2D63h  d3 e3                FAD6h:0003h    P SHL BX, CL
2D65h  b8 00 04             FAD6h:0005h    P MOV AX, 0400
2D68h  05 ff 1f             FAD6h:0008h    P ADD AX, 1FFF
2D6Bh  03 c3                FAD6h:000Bh    P ADD AX, BX
2D6Dh  ef                   FAD6h:000Dh    P OUT DX, AX
2D6Eh  8c d8                FAD6h:000Eh    P MOV AX, DS

; --- [DATA] 2D70h-2D7Fh  (fysisk FAD70h-FAD7Fh, 16 B)  nået R=0 P=7  MOV=20% CTRL=0% DB=0% 1B=15% sjelden=0% FF=6% top=8% dist=50% ascii=6% memMOV=0% avgL=2.2 R=0% n=20 [statistik over 2D60h-2D8Fh] ---
2D70h  25 00 f0 86 c4 d2 e8 83 c2 02 ef b8 00 44 05 ff |%............D..|

; --- [UKLAR] 2D80h-2D8Fh  (fysisk FAD80h-FAD8Fh, 16 B)  nået R=0 P=9  MOV=19% CTRL=0% DB=0% 1B=19% sjelden=0% FF=2% top=8% dist=52% ascii=6% memMOV=0% avgL=2.3 R=0% n=21 [statistik over 2D70h-2D9Fh] ---
2D81h  03 c3                FAD8h:0001h    P ? ADD AX, BX
2D83h  83 c2 02             FAD8h:0003h    P ? ADD DX, +02
2D86h  ef                   FAD8h:0006h    P ? OUT DX, AX
2D87h  8c d8                FAD8h:0007h    P ? MOV AX, DS
2D89h  25 00 f0             FAD8h:0009h    P ? AND AX, F000
2D8Ch  86 c4                FAD8h:000Ch    P ? XCHG AH, AL
2D8Eh  d2 e8                FAD8h:000Eh    P ? SHR AL, CL

; --- [KODE] 2D90h-2E5Fh  (fysisk FAD90h-FAE5Fh, 208 B)  nået R=0 P=15  MOV=21% CTRL=8% DB=0% 1B=38% sjelden=0% FF=0% top=8% dist=58% ascii=12% memMOV=0% avgL=2.0 R=0% n=24 [statistik over 2D80h-2DAFh] ---
2D90h  83 c2 02             FAD9h:0000h    P ADD DX, +02
2D93h  ef                   FAD9h:0003h    P OUT DX, AX
2D94h  b8 00 10             FAD9h:0004h    P MOV AX, 1000
2D97h  d1 e0                FAD9h:0007h    P SHL AX, 1
2D99h  83 c2 02             FAD9h:0009h    P ADD DX, +02
2D9Ch  ef                   FAD9h:000Ch    P OUT DX, AX
2D9Dh  b8 06 da             FAD9h:000Dh    P MOV AX, DA06
2DA0h  83 c2 02             FADAh:0000h    P ADD DX, +02
2DA3h  ef                   FADAh:0003h    P OUT DX, AX
2DA4h  5a                   FADAh:0004h    P POP DX
2DA5h  59                   FADAh:0005h    P POP CX
2DA6h  5b                   FADAh:0006h    P POP BX
2DA7h  58                   FADAh:0007h    P POP AX
2DA8h  c3                   FADAh:0008h    P RETN
2DA9h  b8 00 24 b9 00 10 e8 7e f4 b8 00 44 b9 00 10 e8 ? |..$....~...D....|
2DB9h  75 f4 e8 50 ff b8 d0 07 e8 bb f4 ba c8 ff ed 3d ? |u..P...........=|
2DC9h  00 00 75 09 ba d8 ff ed 3d 00 00 74 1b f7 06 2d ? |..u.....=..t...-|
2DD9h  01 00 08 75 12 c6 06 20 01 04 89 16 21 01 c7 06 ? |...u... ....!...|
2DE9h  23 01 00 00 a3 25 01 c3 b8 00 04 bb 00 24 b9 00 ? |#....%.......$..|
2DF9h  10 e8 45 f4 3c 00 74 06 c6 06 20 01 03 c3 b8 00 ? |..E.<.t... .....|
2E09h  04 bb 00 44 b9 00 10 e8 2f f4 3c 00 74 ef eb e8 ? |...D..../.<.t...|
2E19h  50 e8 7c f3 a3 39 01 58 cf fb b8 50 c3 e8 56 f4 ? |P.|..9.X...P..V.|
2E29h  fa f7 06 2d 01 00 08 75 1b a1 39 01 3d ff ff 75 ? |...-...u..9.=..u|
2E39h  06 c6 06 20 01 06 c3 3d 24 00 74 08 c6 06 20 01 ? |... ...=$.t... .|
2E49h  0b a3 21 01 c3 52 50 ba 60 ff b8 00 00 ef ba 62 ? |..!..RP.`......b|
2E59h  ff b8 01 00 ef ba 66                            ? |......f|

; --- [UKLAR] 2E60h-2E7Fh  (fysisk FAE60h-FAE7Fh, 32 B)  intet nået  MOV=62% CTRL=5% DB=0% 1B=38% sjelden=0% FF=10% top=17% dist=56% ascii=17% memMOV=15% avgL=2.3 R=0% n=21 [statistik over 2E50h-2E7Fh] ---
2E60h  ff b8 00 e0 ef 58 5a c3 1e 06 c7 06 39 01 ff ff ? |.....XZ.....9...|
2E70h  2e a1 00 00 8e d8 b8 00 00 8e c0 be d7 09 bf 4c ? |...............L|

; --- [KODE] 2E80h-2F0Fh  (fysisk FAE80h-FAF0Fh, 144 B)  intet nået  MOV=43% CTRL=9% DB=0% 1B=39% sjelden=0% FF=4% top=17% dist=71% ascii=10% memMOV=10% avgL=2.1 R=0% n=23 [statistik over 2E70h-2E9Fh] ---
2E80h  00 b9 04 00 fc eb 00 f3 a4 07 1f ba 28 ff ed 50 ? |............(..P|
2E90h  b8 fc 00 ef e8 b7 ff fb b8 a0 0f e8 e1 f3 fa 58 ? |...............X|
2EA0h  ba 28 ff ef e8 38 f3 f7 06 2d 01 00 08 75 0d a1 ? |.(...8...-...u..|
2EB0h  39 01 3d ff ff 75 06 c6 06 20 01 0c c3 3d 08 00 ? |9.=..u... ...=..|
2EC0h  74 09 c6 06 20 01 0d a3 21 01 c3 c3 f7 06 2d 01 ? |t... ...!.....-.|
2ED0h  00 08 75 1f a0 65 00 3c aa 75 0a b8 6f 0a b9 14 ? |..u..e.<.u..o...|
2EE0h  00 e8 75 ea c3 3c 00 74 0a c6 06 20 01 11 b4 00 ? |..u..<.t... ....|
2EF0h  a3 25 01 c3 ba 76 00 b0 0b ee ba 70 00 ec 50 b3 ? |.%...v.....p..P.|
2F00h  00 8a c3 ee f6 d0 ec 3a c3 75 2d 80 fb 00 75 04 ? |.......:.u-...u.|

; --- [DATA] 2F10h-2F1Fh  (fysisk FAF10h-FAF1Fh, 16 B)  intet nået  MOV=20% CTRL=0% DB=0% 1B=16% sjelden=0% FF=4% top=8% dist=50% ascii=19% memMOV=0% avgL=1.9 R=0% n=25 [statistik over 2F00h-2F2Fh] ---
2F10h  b3 01 eb ed d0 e3 73 e9 b3 ff 8a c3 ee f6 d0 ec |......s.........|

; --- [KODE] 2F20h-329Fh  (fysisk FAF20h-FB29Fh, 896 B)  nået R=0 P=301  MOV=21% CTRL=4% DB=0% 1B=25% sjelden=0% FF=4% top=6% dist=67% ascii=19% memMOV=0% avgL=2.0 R=0% n=24 [statistik over 2F10h-2F3Fh] ---
2F20h  3a c3 75 14 80 fb ff 75 04 b3 fe eb ed d0 e3 72 ? |:.u....u.......r|
2F30h  e9 58 ee ba 30 02 ef c3 f7 06 2d 01 00 04 75 f1 ? |.X..0.....-...u.|
2F40h  c6 06 20 01 12 b4 00 b7 00 89 1e 23 01 a3 25 01 ? |.. ........#..%.|
2F50h  eb df b8 00 00 b3 00 b7 03 b9 20 00 50 e8 4e 2c ? |.......... .P.N,|
2F60h  02 d8 58 fe c0 e2 f5 fe c4 b0 00 b9 20 00 fe cf ? |..X......... ...|
2F70h  75 ea 80 fb aa 74 13 f7 06 2d 01 00 04 75 0b c6 ? |u....t...-...u..|
2F80h  06 20 01 13                                     ? |. ..|
2F84h  b7 00                FAF8h:0004h    P MOV BH, 00
2F86h  89 1e 25 01          FAF8h:0006h    P MOV WORD [0125], BX
2F8Ah  c3                   FAF8h:000Ah    P RETN
2F8Bh  f7 06 2d 01 00 10 75 1f ba 60 02 bb fb 0a b9 04 ? |..-...u..`......|
2F9Bh  00                                              ? |.|
2F9Ch  26 8a 07             FAF9h:000Ch    P MOV AL, BYTE [ES:BX]
2F9Fh  ee                   FAF9h:000Fh    P OUT DX, AL
2FA0h  b8 0f 00             FAFAh:0000h    P MOV AX, 000F
2FA3h  e8 e3 f2             FAFAh:0003h    P CALL 2289
2FA6h  43                   FAFAh:0006h    P INC BX
2FA7h  ec                   FAFAh:0007h    P IN AL, DX
2FA8h  24 60                FAFAh:0008h    P AND AL, 60
2FAAh  26 3a 07             FAFAh:000Ah    P CMP AL, BYTE [ES:BX]
2FADh  75 41                FAFAh:000Dh    P JNZ 2FF0
2FAFh  43                   FAFAh:000Fh    P INC BX
2FB0h  e2 ea                FAFBh:0000h    P LOOP 2F9C
2FB2h  ba 50 02             FAFBh:0002h    P MOV DX, 0250
2FB5h  b3 00                FAFBh:0005h    P MOV BL, 00
2FB7h  8a c3                FAFBh:0007h    P MOV AL, BL
2FB9h  ee                   FAFBh:0009h    P OUT DX, AL
2FBAh  a1 35 01             FAFBh:000Ah    P MOV AX, [0135]
2FBDh  ec                   FAFBh:000Dh    P IN AL, DX
2FBEh  3a c3                FAFBh:000Eh    P CMP AL, BL
2FC0h  75 42                FAFCh:0000h    P JNZ 3004
2FC2h  80 fb 00             FAFCh:0002h    P CMP BL, 00
2FC5h  75 04                FAFCh:0005h    P JNZ 2FCB
2FC7h  b3 01                FAFCh:0007h    P MOV BL, 01
2FC9h  eb ec                FAFCh:0009h    P JMPS 2FB7
2FCBh  d0 e3                FAFCh:000Bh    P SHL BL, 1
2FCDh  73 e8                FAFCh:000Dh    P JNC 2FB7
2FCFh  b3 ff                FAFCh:000Fh    P MOV BL, FF
2FD1h  8a c3                FAFDh:0001h    P MOV AL, BL
2FD3h  ee                   FAFDh:0003h    P OUT DX, AL
2FD4h  a1 35 01             FAFDh:0004h    P MOV AX, [0135]
2FD7h  ec                   FAFDh:0007h    P IN AL, DX
2FD8h  3a c3                FAFDh:0008h    P CMP AL, BL
2FDAh  75 28                FAFDh:000Ah    P JNZ 3004
2FDCh  80 fb ff             FAFDh:000Ch    P CMP BL, FF
2FDFh  75 04                FAFDh:000Fh    P JNZ 2FE5
2FE1h  b3 fe                FAFEh:0001h    P MOV BL, FE
2FE3h  eb ec                FAFEh:0003h    P JMPS 2FD1
2FE5h  d0 e3                FAFEh:0005h    P SHL BL, 1
2FE7h  72 e8                FAFEh:0007h    P JC 2FD1
2FE9h  ba 60 02             FAFEh:0009h    P MOV DX, 0260
2FECh  32 c0                FAFEh:000Ch    P XOR AL, AL
2FEEh  ee                   FAFEh:000Eh    P OUT DX, AL
2FEFh  c3                   FAFEh:000Fh    P RETN
2FF0h  f7 06 2d 01 00 08    FAFFh:0000h    P TEST WORD [012D], 0800
2FF6h  75 ba                FAFFh:0006h    P JNZ 2FB2
2FF8h  26 8a 27             FAFFh:0008h    P MOV AH, BYTE [ES:BX]
2FFBh  8a dc                FAFFh:000Bh    P MOV BL, AH
2FFDh  c6 06 20 01 18       FAFFh:000Dh    P MOV BYTE [0120], 18
3002h  eb 0d                FB00h:0002h    P JMPS 3011
3004h  f7 06 2d 01 00 04    FB00h:0004h    P TEST WORD [012D], 0400
300Ah  75 dd                FB00h:000Ah    P JNZ 2FE9
300Ch  c6 06 20 01 19       FB00h:000Ch    P MOV BYTE [0120], 19
3011h  32 e4                FB01h:0001h    P XOR AH, AH
3013h  32 ff                FB01h:0003h    P XOR BH, BH
3015h  89 1e 23 01          FB01h:0005h    P MOV WORD [0123], BX
3019h  a3 25 01             FB01h:0009h    P MOV [0125], AX
301Ch  eb cb                FB01h:000Ch    P JMPS 2FE9
301Eh  50 1e 2e 8e 1e 02 00 60 c6 06 78 64 ff bb 0a 64 ? |P......`..xd...d|
302Eh  80 3e 78 64 01 74 12                            ? |.>xd.t.|
3035h  b8 70 07             FB03h:0005h    P MOV AX, 0770
3038h  b9 ff ff             FB03h:0008h    P MOV CX, FFFF
303Bh  85 47 02             FB03h:000Bh    P TEST WORD [BX+02], AX
303Eh  74 07                FB03h:000Eh    P JZ 3047
3040h  e2 f9                FB04h:0000h    P LOOP 303B
3042h  c6 06 78 64 00       FB04h:0002h    P MOV BYTE [6478], 00
3047h  8b 07                FB04h:0007h    P MOV AX, WORD [BX]
3049h  a3 76 64             FB04h:0009h    P MOV [6476], AX
304Ch  25 00 f0             FB04h:000Ch    P AND AX, F000
304Fh  8b 4f 02             FB04h:000Fh    P MOV CX, WORD [BX+02]
3052h  0b c1                FB05h:0002h    P OR AX, CX
3054h  89 47 02             FB05h:0004h    P MOV WORD [BX+02], AX
3057h  ba 00 01             FB05h:0007h    P MOV DX, 0100
305Ah  ec                   FB05h:000Ah    P IN AL, DX
305Bh  8b 47 02             FB05h:000Bh    P MOV AX, WORD [BX+02]
305Eh  0b c0                FB05h:000Eh    P OR AX, AX
3060h  75 f9                FB06h:0000h    P JNZ 305B
3062h  e8 34 f1             FB06h:0002h    P CALL 2199
3065h  61                   FB06h:0005h    P POPA
3066h  1f                   FB06h:0006h    P POP DS
3067h  58                   FB06h:0007h    P POP AX
3068h  cf                   FB06h:0008h    P IRET
3069h  c6 06 78 64 00       FB06h:0009h    P MOV BYTE [6478], 00
306Eh  ba 00 01             FB06h:000Eh    P MOV DX, 0100
3071h  ec                   FB07h:0001h    P IN AL, DX
3072h  b9 ff ff             FB07h:0002h    P MOV CX, FFFF
3075h  fb                   FB07h:0005h    P STI
3076h  80 3e 78 64 ff       FB07h:0006h    P CMP BYTE [6478], FF
307Bh  fa                   FB07h:000Bh    P CLI
307Ch  74 0a                FB07h:000Ch    P JZ 3088
307Eh  e2 f5                FB07h:000Eh    P LOOP 3075
3080h  c6 06 20 01 27       FB08h:0000h    P MOV BYTE [0120], 27
3085h  b0 ff                FB08h:0005h    P MOV AL, FF
3087h  c3                   FB08h:0007h    P RETN
3088h  b0 00                FB08h:0008h    P MOV AL, 00
308Ah  c3                   FB08h:000Ah    P RETN
308Bh  c7 07 00 00          FB08h:000Bh    P MOV WORD [BX], 0000
308Fh  c7 47 02 80 00       FB08h:000Fh    P MOV WORD [BX+02], 0080
3094h  ba 00 01             FB09h:0004h    P MOV DX, 0100
3097h  ec                   FB09h:0007h    P IN AL, DX
3098h  b9 e8 03             FB09h:0008h    P MOV CX, 03E8
309Bh  e2 fe                FB09h:000Bh    P LOOP 309B
309Dh  bb 0a 64             FB09h:000Dh    P MOV BX, 640A
30A0h  c7 07 00 00          FB0Ah:0000h    P MOV WORD [BX], 0000
30A4h  c7 47 02 00 00       FB0Ah:0004h    P MOV WORD [BX+02], 0000
30A9h  e8 bd ff             FB0Ah:0009h    P CALL 3069
30ACh  c3                   FB0Ah:000Ch    P RETN
30ADh  ba 20 02 ec f6 d0 a8 10 75 0a b8 0e 0b b9 ff ff ? |. ......u.......|
30BDh  e8 99 e8 c3 1e 06 b8 00 30 8e d8 bb f6 ff c7 07 ? |........0.......|
30CDh  00 00 c7 47 06 e0 ff c7 47 08 03 00 bb e0 ff    ? |...G....G......|
30DCh  2e a1 02 00          FB0Dh:000Ch    P MOV AX, [CS:0002]
30E0h  50                   FB0Eh:0000h    P PUSH AX
30E1h  b1 0c                FB0Eh:0001h    P MOV CL, 0C
30E3h  d3 e8                FB0Eh:0003h    P SHR AX, CL
30E5h  89 47 06             FB0Eh:0005h    P MOV WORD [BX+06], AX
30E8h  58                   FB0Eh:0008h    P POP AX
30E9h  b1 04                FB0Eh:0009h    P MOV CL, 04
30EBh  d3 e0                FB0Eh:000Bh    P SHL AX, CL
30EDh  89 47 04             FB0Eh:000Dh    P MOV WORD [BX+04], AX
30F0h  c7 47 02 0a 64       FB0Fh:0000h    P MOV WORD [BX+02], 640A
30F5h  c7 07 01 00          FB0Fh:0005h    P MOV WORD [BX], 0001
30F9h  83 fb e0             FB0Fh:0009h    P CMP BX, -20
30FCh  75 0a                FB0Fh:000Ch    P JNZ 3108
30FEh  bb 00 60             FB0Fh:000Eh    P MOV BX, 6000
3101h  b8 00 f0             FB10h:0001h    P MOV AX, F000
3104h  8e d8                FB10h:0004h    P MOV DS, AX
3106h  eb d4                FB10h:0006h    P JMPS 30DC
3108h  2e a1 02 00          FB10h:0008h    P MOV AX, [CS:0002]
310Ch  8e c0                FB10h:000Ch    P MOV ES, AX
310Eh  2e a1 00 00          FB10h:000Eh    P MOV AX, [CS:0000]
3112h  8e d8                FB11h:0002h    P MOV DS, AX
3114h  bf 0a 64             FB11h:0004h    P MOV DI, 640A
3117h  be 92 0b             FB11h:0007h    P MOV SI, 0B92
311Ah  b9 10 00             FB11h:000Ah    P MOV CX, 0010
311Dh  fc                   FB11h:000Dh    P CLD
311Eh  f3 a4                FB11h:000Eh    P REP MOVSB
3120h  33 c0                FB12h:0000h    P XOR AX, AX
3122h  8e c0                FB12h:0002h    P MOV ES, AX
3124h  bf 94 00             FB12h:0004h    P MOV DI, 0094
3127h  b8 0e 1b             FB12h:0007h    P MOV AX, 1B0E
312Ah  ab                   FB12h:000Ah    P STOSW
312Bh  8c c8                FB12h:000Bh    P MOV AX, CS
312Dh  ab                   FB12h:000Dh    P STOSW
312Eh  07                   FB12h:000Eh    P POP ES
312Fh  1f                   FB12h:000Fh    P POP DS
3130h  ba 02 00             FB13h:0000h    P MOV DX, 0002
3133h  ec                   FB13h:0003h    P IN AL, DX
3134h  50                   FB13h:0004h    P PUSH AX
3135h  b0 df                FB13h:0005h    P MOV AL, DF
3137h  ee                   FB13h:0007h    P OUT DX, AL
3138h  b8 00 24             FB13h:0008h    P MOV AX, 2400
313Bh  b9 08 00             FB13h:000Bh    P MOV CX, 0008
313Eh  e8 ef f0             FB13h:000Eh    P CALL 2230
3141h  c6 06 78 64 01       FB14h:0001h    P MOV BYTE [6478], 01
3146h  ba 00 01             FB14h:0006h    P MOV DX, 0100
3149h  ec                   FB14h:0009h    P IN AL, DX
314Ah  b9 ff ff             FB14h:000Ah    P MOV CX, FFFF
314Dh  e8 25 ff             FB14h:000Dh    P CALL 3075
3150h  3c ff                FB15h:0000h    P CMP AL, FF
3152h  75 03                FB15h:0002h    P JNZ 3157
3154h  e9 02 01             FB15h:0004h    P JMPN 3259
3157h  1e                   FB15h:0007h    P PUSH DS
3158h  06                   FB15h:0008h    P PUSH ES
3159h  1f                   FB15h:0009h    P POP DS
315Ah  07                   FB15h:000Ah    P POP ES
315Bh  bf 1a 64             FB15h:000Bh    P MOV DI, 641A
315Eh  be a2 0b             FB15h:000Eh    P MOV SI, 0BA2
3161h  b9 12 00             FB16h:0001h    P MOV CX, 0012
3164h  f3 a4                FB16h:0004h    P REP MOVSB
3166h  1e                   FB16h:0006h    P PUSH DS
3167h  06                   FB16h:0007h    P PUSH ES
3168h  1f                   FB16h:0008h    P POP DS
3169h  07                   FB16h:0009h    P POP ES
316Ah  bb 0a 64             FB16h:000Ah    P MOV BX, 640A
316Dh  c7 07 00 00          FB16h:000Dh    P MOV WORD [BX], 0000
3171h  c7 47 02 00 01       FB17h:0001h    P MOV WORD [BX+02], 0100
3176h  e8 f0 fe             FB17h:0006h    P CALL 3069
3179h  3c ff                FB17h:0009h    P CMP AL, FF
317Bh  75 03                FB17h:000Bh    P JNZ 3180
317Dh  e9 d9 00             FB17h:000Dh    P JMPN 3259
3180h  bb 1a 64             FB18h:0000h    P MOV BX, 641A
3183h  c7 07 00 00          FB18h:0003h    P MOV WORD [BX], 0000
3187h  c7 47 02 07 e0       FB18h:0007h    P MOV WORD [BX+02], E007
318Ch  c7 47 04 00 00       FB18h:000Ch    P MOV WORD [BX+04], 0000
3191h  bb 0a 64             FB19h:0001h    P MOV BX, 640A
3194h  c7 07 00 00          FB19h:0004h    P MOV WORD [BX], 0000
3198h  c7 47 02 00 01       FB19h:0008h    P MOV WORD [BX+02], 0100
319Dh  e8 c9 fe             FB19h:000Dh    P CALL 3069
31A0h  3c ff                FB1Ah:0000h    P CMP AL, FF
31A2h  75 03                FB1Ah:0002h    P JNZ 31A7
31A4h  e9 b2 00             FB1Ah:0004h    P JMPN 3259
31A7h  bb 1a 64             FB1Ah:0007h    P MOV BX, 641A
31AAh  8b 07                FB1Ah:000Ah    P MOV AX, WORD [BX]
31ACh  a9 00 20             FB1Ah:000Ch    P TEST AX, 2000
31AFh  75 03                FB1Ah:000Fh    P JNZ 31B4
31B1h  e9 ce 00             FB1Bh:0001h    P JMPN 3282
31B4h  bb 0a 64             FB1Bh:0004h    P MOV BX, 640A
31B7h  e8 d1 fe             FB1Bh:0007h    P CALL 308B
31BAh  3c ff                FB1Bh:000Ah    P CMP AL, FF
31BCh  75 03                FB1Bh:000Ch    P JNZ 31C1
31BEh  e9 98 00             FB1Bh:000Eh    P JMPN 3259
31C1h  1e                   FB1Ch:0001h    P PUSH DS
31C2h  06                   FB1Ch:0002h    P PUSH ES
31C3h  1f                   FB1Ch:0003h    P POP DS
31C4h  07                   FB1Ch:0004h    P POP ES
31C5h  bf 1a 64             FB1Ch:0005h    P MOV DI, 641A
31C8h  be a2 0b             FB1Ch:0008h    P MOV SI, 0BA2
31CBh  b9 12 00             FB1Ch:000Bh    P MOV CX, 0012
31CEh  f3 a4                FB1Ch:000Eh    P REP MOVSB
31D0h  1e                   FB1Dh:0000h    P PUSH DS
31D1h  06                   FB1Dh:0001h    P PUSH ES
31D2h  1f                   FB1Dh:0002h    P POP DS
31D3h  07                   FB1Dh:0003h    P POP ES
31D4h  e4 72                FB1Dh:0004h    P IN AL, 72
31D6h  a8 80                FB1Dh:0006h    P TEST AL, 80
31D8h  75 07                FB1Dh:0008h    P JNZ 31E1
31DAh  bb 1a 64             FB1Dh:000Ah    P MOV BX, 641A
31DDh  c6 47 09 52          FB1Dh:000Dh    P MOV BYTE [BX+09], 52
31E1h  bb 0a 64             FB1Eh:0001h    P MOV BX, 640A
31E4h  c7 07 00 00          FB1Eh:0004h    P MOV WORD [BX], 0000
31E8h  c7 47 02 00 01       FB1Eh:0008h    P MOV WORD [BX+02], 0100
31EDh  e8 79 fe             FB1Eh:000Dh    P CALL 3069
31F0h  3c ff                FB1Fh:0000h    P CMP AL, FF
31F2h  74 65                FB1Fh:0002h    P JZ 3259
31F4h  1e                   FB1Fh:0004h    P PUSH DS
31F5h  06                   FB1Fh:0005h    P PUSH ES
31F6h  1f                   FB1Fh:0006h    P POP DS
31F7h  07                   FB1Fh:0007h    P POP ES
31F8h  bf 4c 64             FB1Fh:0008h    P MOV DI, 644C
31FBh  be cc 0b             FB1Fh:000Bh    P MOV SI, 0BCC
31FEh  b9 20 00             FB1Fh:000Eh    P MOV CX, 0020
3201h  f3 a4                FB20h:0001h    P REP MOVSB
3203h  bf 1a 64             FB20h:0003h    P MOV DI, 641A
3206h  be b4 0b             FB20h:0006h    P MOV SI, 0BB4
3209h  b9 10 00             FB20h:0009h    P MOV CX, 0010
320Ch  f3 a4                FB20h:000Ch    P REP MOVSB
320Eh  bf 38 64             FB20h:000Eh    P MOV DI, 6438
3211h  be c4 0b             FB21h:0001h    P MOV SI, 0BC4
3214h  b9 08 00             FB21h:0004h    P MOV CX, 0008
3217h  f3 a4                FB21h:0007h    P REP MOVSB
3219h  1e                   FB21h:0009h    P PUSH DS
321Ah  06                   FB21h:000Ah    P PUSH ES
321Bh  1f                   FB21h:000Bh    P POP DS
321Ch  07                   FB21h:000Ch    P POP ES
321Dh  bb 0a 64             FB21h:000Dh    P MOV BX, 640A
3220h  c7 07 00 00          FB22h:0000h    P MOV WORD [BX], 0000
3224h  c7 47 02 10 01       FB22h:0004h    P MOV WORD [BX+02], 0110
3229h  e8 3d fe             FB22h:0009h    P CALL 3069
322Ch  3c ff                FB22h:000Ch    P CMP AL, FF
322Eh  74 29                FB22h:000Eh    P JZ 3259
3230h  bb 1a 64             FB23h:0000h    P MOV BX, 641A
3233h  8b 07                FB23h:0003h    P MOV AX, WORD [BX]
3235h  a9 00 20             FB23h:0005h    P TEST AX, 2000
3238h  74 5b                FB23h:0008h    P JZ 3295
323Ah  bb 4c 64             FB23h:000Ah    P MOV BX, 644C
323Dh  8b 07                FB23h:000Dh    P MOV AX, WORD [BX]
323Fh  a9 00 20             FB23h:000Fh    P TEST AX, 2000
3242h  74 64                FB24h:0002h    P JZ 32A8
3244h  b8 00 04             FB24h:0004h    P MOV AX, 0400
3247h  bb 00 24             FB24h:0007h    P MOV BX, 2400
324Ah  b9 08 00             FB24h:000Ah    P MOV CX, 0008
324Dh  e8 f2 ef             FB24h:000Dh    P CALL 2242
3250h  3c 00                FB25h:0000h    P CMP AL, 00
3252h  74 05                FB25h:0002h    P JZ 3259
3254h  c6 06 20 01 26       FB25h:0004h    P MOV BYTE [0120], 26
3259h  bb 0a 64             FB25h:0009h    P MOV BX, 640A
325Ch  c7 07 00 00          FB25h:000Ch    P MOV WORD [BX], 0000
3260h  c7 47 02 80 00       FB26h:0000h    P MOV WORD [BX+02], 0080
3265h  ba 00 01             FB26h:0005h    P MOV DX, 0100
3268h  ec                   FB26h:0008h    P IN AL, DX
3269h  fb                   FB26h:0009h    P STI
326Ah  b9 e8 03             FB26h:000Ah    P MOV CX, 03E8
326Dh  e2 fe                FB26h:000Dh    P LOOP 326D
326Fh  fa                   FB26h:000Fh    P CLI
3270h  80 3e 20 01 05       FB27h:0000h    P CMP BYTE [0120], 05
3275h  75 05                FB27h:0005h    P JNZ 327C
3277h  c6 06 20 01 00       FB27h:0007h    P MOV BYTE [0120], 00
327Ch  ba 02 00             FB27h:000Ch    P MOV DX, 0002
327Fh  58                   FB27h:000Fh    P POP AX
3280h  ee                   FB28h:0000h    P OUT DX, AL
3281h  c3                   FB28h:0001h    P RETN
3282h  f7 06 2d 01 00 08    FB28h:0002h    P TEST WORD [012D], 0800
3288h  75 cf                FB28h:0008h    P JNZ 3259
328Ah  c6 06 20 01 24       FB28h:000Ah    P MOV BYTE [0120], 24
328Fh  a3 25 01             FB28h:000Fh    P MOV [0125], AX
3292h  e9 c4 ff             FB29h:0002h    P JMPN 3259
3295h  f7 06 2d 01 00 08    FB29h:0005h    P TEST WORD [012D], 0800
329Bh  75 bc                FB29h:000Bh    P JNZ 3259
329Dh  c6 06 20 01 25       FB29h:000Dh    P MOV BYTE [0120], 25

; --- [UKLAR] 32A0h-32AFh  (fysisk FB2A0h-FB2AFh, 16 B)  nået R=0 P=6  MOV=25% CTRL=0% DB=0% 1B=31% sjelden=0% FF=6% top=15% dist=50% ascii=31% memMOV=100% avgL=2.9 R=0% n=16 [statistik over 3290h-32BFh] ---
32A2h  a3 25 01             FB2Ah:0002h    P ? MOV [0125], AX
32A5h  e9 b1 ff             FB2Ah:0005h    P ? JMPN 3259
32A8h  f7 06 2d 01 00 08    FB2Ah:0008h    P ? TEST WORD [012D], 0800
32AEh  75 a9                FB2Ah:000Eh    P ? JNZ 3259

; --- [KODE] 32B0h-32CFh  (fysisk FB2B0h-FB2CFh, 32 B)  nået R=0 P=15  MOV=47% CTRL=0% DB=0% 1B=32% sjelden=0% FF=4% top=10% dist=67% ascii=25% memMOV=44% avgL=2.5 R=0% n=19 [statistik over 32A0h-32CFh] ---
32B0h  c6 06 20 01 28       FB2Bh:0000h    P MOV BYTE [0120], 28
32B5h  a3 25 01             FB2Bh:0005h    P MOV [0125], AX
32B8h  e9 9e ff             FB2Bh:0008h    P JMPN 3259
32BBh  50                   FB2Bh:000Bh    P PUSH AX
32BCh  51                   FB2Bh:000Ch    P PUSH CX
32BDh  56                   FB2Bh:000Dh    P PUSH SI
32BEh  57                   FB2Bh:000Eh    P PUSH DI
32BFh  1e                   FB2Bh:000Fh    P PUSH DS
32C0h  06                   FB2Ch:0000h    P PUSH ES
32C1h  2e a1 00 00          FB2Ch:0001h    P MOV AX, [CS:0000]
32C5h  8e d8                FB2Ch:0005h    P MOV DS, AX
32C7h  b8 00 00             FB2Ch:0007h    P MOV AX, 0000
32CAh  8e c0                FB2Ch:000Ah    P MOV ES, AX
32CCh  be 82 0c             FB2Ch:000Ch    P MOV SI, 0C82
32CFh  bf 00 01             FB2Ch:000Fh    P MOV DI, 0100

; --- [UKLAR] 32D0h-32EFh  (fysisk FB2D0h-FB2EFh, 32 B)  nået R=0 P=20  MOV=37% CTRL=4% DB=0% 1B=52% sjelden=0% FF=0% top=19% dist=71% ascii=25% memMOV=10% avgL=1.8 R=0% n=27 [statistik over 32C0h-32EFh] ---
32D2h  b9 20 00             FB2Dh:0002h    P ? MOV CX, 0020
32D5h  fc                   FB2Dh:0005h    P ? CLD
32D6h  eb 00                FB2Dh:0006h    P ? JMPS 32D8
32D8h  f3 a4                FB2Dh:0008h    P ? REP MOVSB
32DAh  07                   FB2Dh:000Ah    P ? POP ES
32DBh  1f                   FB2Dh:000Bh    P ? POP DS
32DCh  5f                   FB2Dh:000Ch    P ? POP DI
32DDh  5e                   FB2Dh:000Dh    P ? POP SI
32DEh  59                   FB2Dh:000Eh    P ? POP CX
32DFh  58                   FB2Dh:000Fh    P ? POP AX
32E0h  c3                   FB2Eh:0000h    P ? RETN
32E1h  50                   FB2Eh:0001h    P ? PUSH AX
32E2h  52                   FB2Eh:0002h    P ? PUSH DX
32E3h  ba 36 00             FB2Eh:0003h    P ? MOV DX, 0036
32E6h  eb 05                FB2Eh:0006h    P ? JMPS 32ED
32E8h  50                   FB2Eh:0008h    P ? PUSH AX
32E9h  52                   FB2Eh:0009h    P ? PUSH DX
32EAh  ba 34 00             FB2Eh:000Ah    P ? MOV DX, 0034
32EDh  b0 01                FB2Eh:000Dh    P ? MOV AL, 01
32EFh  ee                   FB2Eh:000Fh    P ? OUT DX, AL

; --- [KODE] 32F0h-34BFh  (fysisk FB2F0h-FB4BFh, 464 B)  nået R=0 P=165  MOV=29% CTRL=8% DB=0% 1B=42% sjelden=0% FF=0% top=8% dist=62% ascii=33% memMOV=43% avgL=2.0 R=0% n=24 [statistik over 32E0h-330Fh] ---
32F0h  ec                   FB2Fh:0000h    P IN AL, DX
32F1h  a8 10                FB2Fh:0001h    P TEST AL, 10
32F3h  74 07                FB2Fh:0003h    P JZ 32FC
32F5h  c6 06 20 01 0e       FB2Fh:0005h    P MOV BYTE [0120], 0E
32FAh  eb 09                FB2Fh:000Ah    P JMPS 3305
32FCh  a8 20                FB2Fh:000Ch    P TEST AL, 20
32FEh  74 05                FB2Fh:000Eh    P JZ 3305
3300h  c6 06 20 01 0f       FB30h:0000h    P MOV BYTE [0120], 0F
3305h  b0 30                FB30h:0005h    P MOV AL, 30
3307h  ee                   FB30h:0007h    P OUT DX, AL
3308h  e8 71 ee             FB30h:0008h    P CALL 217C
330Bh  a3 21 01             FB30h:000Bh    P MOV [0121], AX
330Eh  5a                   FB30h:000Eh    P POP DX
330Fh  58                   FB30h:000Fh    P POP AX
3310h  cf                   FB31h:0000h    P IRET
3311h  50                   FB31h:0001h    P PUSH AX
3312h  52                   FB31h:0002h    P PUSH DX
3313h  ba 34 00             FB31h:0003h    P MOV DX, 0034
3316h  b0 10                FB31h:0006h    P MOV AL, 10
3318h  ee                   FB31h:0008h    P OUT DX, AL
3319h  ec                   FB31h:0009h    P IN AL, DX
331Ah  24 28                FB31h:000Ah    P AND AL, 28
331Ch  3c 28                FB31h:000Ch    P CMP AL, 28
331Eh  74 12                FB31h:000Eh    P JZ 3332
3320h  c6 06 20 01 16       FB32h:0000h    P MOV BYTE [0120], 16
3325h  89 16 21 01          FB32h:0005h    P MOV WORD [0121], DX
3329h  c7 06 23 01 28 00    FB32h:0009h    P MOV WORD [0123], 0028
332Fh  a3 25 01             FB32h:000Fh    P MOV [0125], AX
3332h  e8 47 ee             FB33h:0002h    P CALL 217C
3335h  5a                   FB33h:0005h    P POP DX
3336h  58                   FB33h:0006h    P POP AX
3337h  cf                   FB33h:0007h    P IRET
3338h  50                   FB33h:0008h    P PUSH AX
3339h  52                   FB33h:0009h    P PUSH DX
333Ah  ba 36 00             FB33h:000Ah    P MOV DX, 0036
333Dh  eb d7                FB33h:000Dh    P JMPS 3316
333Fh  50                   FB33h:000Fh    P PUSH AX
3340h  53                   FB34h:0000h    P PUSH BX
3341h  52                   FB34h:0001h    P PUSH DX
3342h  8b 1e 7c 64          FB34h:0002h    P MOV BX, WORD [647C]
3346h  ba 30 00             FB34h:0006h    P MOV DX, 0030
3349h  ec                   FB34h:0009h    P IN AL, DX
334Ah  88 07                FB34h:000Ah    P MOV BYTE [BX], AL
334Ch  43                   FB34h:000Ch    P INC BX
334Dh  89 1e 7c 64          FB34h:000Dh    P MOV WORD [647C], BX
3351h  ff 06 7e 64          FB35h:0001h    P INC WORD [647E]
3355h  e8 24 ee             FB35h:0005h    P CALL 217C
3358h  8b 1e 7a 64          FB35h:0008h    P MOV BX, WORD [647A]
335Ch  43                   FB35h:000Ch    P INC BX
335Dh  89 1e 7a 64          FB35h:000Dh    P MOV WORD [647A], BX
3361h  81 fb 00 24          FB36h:0001h    P CMP BX, 2400
3365h  73 10                FB36h:0005h    P JNC 3377
3367h  ba 30 00             FB36h:0007h    P MOV DX, 0030
336Ah  8a 07                FB36h:000Ah    P MOV AL, BYTE [BX]
336Ch  ee                   FB36h:000Ch    P OUT DX, AL
336Dh  5a                   FB36h:000Dh    P POP DX
336Eh  5b                   FB36h:000Eh    P POP BX
336Fh  58                   FB36h:000Fh    P POP AX
3370h  cf                   FB37h:0000h    P IRET
3371h  50                   FB37h:0001h    P PUSH AX
3372h  53                   FB37h:0002h    P PUSH BX
3373h  52                   FB37h:0003h    P PUSH DX
3374h  e8 05 ee             FB37h:0004h    P CALL 217C
3377h  ba 34 00             FB37h:0007h    P MOV DX, 0034
337Ah  b0 28                FB37h:000Ah    P MOV AL, 28
337Ch  ee                   FB37h:000Ch    P OUT DX, AL
337Dh  5a                   FB37h:000Dh    P POP DX
337Eh  5b                   FB37h:000Eh    P POP BX
337Fh  58                   FB37h:000Fh    P POP AX
3380h  cf                   FB38h:0000h    P IRET
3381h  50                   FB38h:0001h    P PUSH AX
3382h  51                   FB38h:0002h    P PUSH CX
3383h  52                   FB38h:0003h    P PUSH DX
3384h  ba 60 02             FB38h:0004h    P MOV DX, 0260
3387h  b0 06                FB38h:0007h    P MOV AL, 06
3389h  ee                   FB38h:0009h    P OUT DX, AL
338Ah  b9 08 00             FB38h:000Ah    P MOV CX, 0008
338Dh  b0 0a                FB38h:000Dh    P MOV AL, 0A
338Fh  ee                   FB38h:000Fh    P OUT DX, AL
3390h  b8 0a 00             FB39h:0000h    P MOV AX, 000A
3393h  e8 e9 ee             FB39h:0003h    P CALL 227F
3396h  b0 06                FB39h:0006h    P MOV AL, 06
3398h  ee                   FB39h:0008h    P OUT DX, AL
3399h  b8 0a 00             FB39h:0009h    P MOV AX, 000A
339Ch  e8 e0 ee             FB39h:000Ch    P CALL 227F
339Fh  e2 ec                FB39h:000Fh    P LOOP 338D
33A1h  5a                   FB3Ah:0001h    P POP DX
33A2h  59                   FB3Ah:0002h    P POP CX
33A3h  58                   FB3Ah:0003h    P POP AX
33A4h  c3                   FB3Ah:0004h    P RETN
33A5h  ba 60 02 b0 00 ee ec a8 10 75 08 b0 02 ee ec a8 ? |.`.......u......|
33B5h  10 75 12 b8 f6 0b b9 ff ff e8 98 e5 b8 5a 00 e8 ? |.u...........Z..|
33C5h  c2 ee e9 c1 01 2e a1 00 00 8e c0 bf a2 0c ba 36 ? |...............6|
33D5h  00 b9 02 00 26 8a 05 3c ff 74 04 ee 47 eb f5 bf ? |....&..<.t..G...|
33E5h  af 0c ba 34 00 e2 ed e8 92 ff ba 30 00 b0 55 ee ? |...4.......0..U.|
33F5h  ba 34 00 b0 10 ee ee ec 24 29 c7 06 23 01 28 00 ? |.4......$)..#.(.|
3405h  b9 ff ff e2 fe a8 20 74 74 b0 05 ee b0 6a ee e8 ? |...... tt....j..|
3415h  6a ff ba 30 00 b0 55 ee ba 34 00                ? |j..0..U..4.|
3420h  b0 10                FB42h:0000h    P MOV AL, 10
3422h  ee                   FB42h:0002h    P OUT DX, AL
3423h  ee                   FB42h:0003h    P OUT DX, AL
3424h  ec                   FB42h:0004h    P IN AL, DX
3425h  24 29                FB42h:0005h    P AND AL, 29
3427h  c7 06 23 01 01 00    FB42h:0007h    P MOV WORD [0123], 0001
342Dh  b9 ff ff             FB42h:000Dh    P MOV CX, FFFF
3430h  e2 fe                FB43h:0000h    P LOOP 3430
3432h  a8 28                FB43h:0002h    P TEST AL, 28
3434h  75 4c                FB43h:0004h    P JNZ 3482
3436h  a8 01                FB43h:0006h    P TEST AL, 01
3438h  74 48                FB43h:0008h    P JZ 3482
343Ah  ba 30 00             FB43h:000Ah    P MOV DX, 0030
343Dh  ec                   FB43h:000Dh    P IN AL, DX
343Eh  ba 34 00             FB43h:000Eh    P MOV DX, 0034
3441h  b0 05                FB44h:0001h    P MOV AL, 05
3443h  ee                   FB44h:0003h    P OUT DX, AL
3444h  b0 68                FB44h:0004h    P MOV AL, 68
3446h  ee                   FB44h:0006h    P OUT DX, AL
3447h  e8 37 ff             FB44h:0007h    P CALL 3381
344Ah  e8 34 ff             FB44h:000Ah    P CALL 3381
344Dh  b0 10                FB44h:000Dh    P MOV AL, 10
344Fh  ee                   FB44h:000Fh    P OUT DX, AL
3450h  ee                   FB45h:0000h    P OUT DX, AL
3451h  ec                   FB45h:0001h    P IN AL, DX
3452h  24 29                FB45h:0002h    P AND AL, 29
3454h  c7 06 23 01 09 00    FB45h:0004h    P MOV WORD [0123], 0009
345Ah  b9 ff ff             FB45h:000Ah    P MOV CX, FFFF
345Dh  e2 fe                FB45h:000Dh    P LOOP 345D
345Fh  a8 08                FB45h:000Fh    P TEST AL, 08
3461h  74 1f                FB46h:0001h    P JZ 3482
3463h  ba 60 02             FB46h:0003h    P MOV DX, 0260
3466h  b0 04                FB46h:0006h    P MOV AL, 04
3468h  ee                   FB46h:0008h    P OUT DX, AL
3469h  ba 34 00             FB46h:0009h    P MOV DX, 0034
346Ch  b0 10                FB46h:000Ch    P MOV AL, 10
346Eh  ee                   FB46h:000Eh    P OUT DX, AL
346Fh  ee                   FB46h:000Fh    P OUT DX, AL
3470h  b0 30                FB47h:0000h    P MOV AL, 30
3472h  ee                   FB47h:0002h    P OUT DX, AL
3473h  ba 30 00             FB47h:0003h    P MOV DX, 0030
3476h  ec                   FB47h:0006h    P IN AL, DX
3477h  b9 ff ff             FB47h:0007h    P MOV CX, FFFF
347Ah  e2 fe                FB47h:000Ah    P LOOP 347A
347Ch  ec                   FB47h:000Ch    P IN AL, DX
347Dh  e8 fc ec             FB47h:000Dh    P CALL 217C
3480h  eb 1b                FB48h:0000h    P JMPS 349D
3482h  f7 06 2d 01 00 08    FB48h:0002h    P TEST WORD [012D], 0800
3488h  75 13                FB48h:0008h    P JNZ 349D
348Ah  c6 06 20 01 15       FB48h:000Ah    P MOV BYTE [0120], 15
348Fh  89 16 21 01          FB48h:000Fh    P MOV WORD [0121], DX
3493h  32 e4                FB49h:0003h    P XOR AH, AH
3495h  24 29                FB49h:0005h    P AND AL, 29
3497h  a3 25 01             FB49h:0007h    P MOV [0125], AX
349Ah  e9 ee 00             FB49h:000Ah    P JMPN 358B
349Dh  ba 34 00             FB49h:000Dh    P MOV DX, 0034
34A0h  bb 7f 0c             FB4Ah:0000h    P MOV BX, 0C7F
34A3h  bd 79 0c             FB4Ah:0003h    P MOV BP, 0C79
34A6h  b9 03 00             FB4Ah:0006h    P MOV CX, 0003
34A9h  b0 05                FB4Ah:0009h    P MOV AL, 05
34ABh  ee                   FB4Ah:000Bh    P OUT DX, AL
34ACh  26 8a 46 00          FB4Ah:000Ch    P MOV AL, BYTE [ES:BP+00]
34B0h  ee                   FB4Bh:0000h    P OUT DX, AL
34B1h  b0 10                FB4Bh:0001h    P MOV AL, 10
34B3h  ee                   FB4Bh:0003h    P OUT DX, AL
34B4h  ec                   FB4Bh:0004h    P IN AL, DX
34B5h  24 28                FB4Bh:0005h    P AND AL, 28
34B7h  45                   FB4Bh:0007h    P INC BP
34B8h  26 3a 46 00          FB4Bh:0008h    P CMP AL, BYTE [ES:BP+00]
34BCh  75 13                FB4Bh:000Ch    P JNZ 34D1
34BEh  52                   FB4Bh:000Eh    P PUSH DX
34BFh  ba 10 02             FB4Bh:000Fh    P MOV DX, 0210

; --- [UKLAR] 34C0h-34CFh  (fysisk FB4C0h-FB4CFh, 16 B)  nået R=0 P=9  MOV=17% CTRL=0% DB=0% 1B=39% sjelden=0% FF=0% top=6% dist=71% ascii=46% memMOV=50% avgL=2.2 R=0% n=23 [statistik over 34B0h-34DFh] ---
34C2h  ec                   FB4Ch:0002h    P ? IN AL, DX
34C3h  5a                   FB4Ch:0003h    P ? POP DX
34C4h  24 0c                FB4Ch:0004h    P ? AND AL, 0C
34C6h  26 3a 07             FB4Ch:0006h    P ? CMP AL, BYTE [ES:BX]
34C9h  75 29                FB4Ch:0009h    P ? JNZ 34F4
34CBh  45                   FB4Ch:000Bh    P ? INC BP
34CCh  43                   FB4Ch:000Ch    P ? INC BX
34CDh  e2 da                FB4Ch:000Dh    P ? LOOP 34A9
34CFh  eb 28                FB4Ch:000Fh    P ? JMPS 34F9

; --- [KODE] 34D0h-354Fh  (fysisk FB4D0h-FB54Fh, 128 B)  nået R=0 P=41  MOV=28% CTRL=0% DB=0% 1B=22% sjelden=0% FF=0% top=8% dist=79% ascii=40% memMOV=100% avgL=2.6 R=0% n=18 [statistik over 34C0h-34EFh] ---
34D1h  26 8a 4e 00          FB4Dh:0001h    P MOV CL, BYTE [ES:BP+00]
34D5h  f7 06 2d 01 00 08    FB4Dh:0005h    P TEST WORD [012D], 0800
34DBh  75 1c                FB4Dh:000Bh    P JNZ 34F9
34DDh  c6 06 20 01 16       FB4Dh:000Dh    P MOV BYTE [0120], 16
34E2h  89 16 21 01          FB4Eh:0002h    P MOV WORD [0121], DX
34E6h  32 e4                FB4Eh:0006h    P XOR AH, AH
34E8h  a3 25 01             FB4Eh:0008h    P MOV [0125], AX
34EBh  32 ed                FB4Eh:000Bh    P XOR CH, CH
34EDh  89 0e 23 01          FB4Eh:000Dh    P MOV WORD [0123], CX
34F1h  e9 97 00             FB4Fh:0001h    P JMPN 358B
34F4h  26 8a 0f             FB4Fh:0004h    P MOV CL, BYTE [ES:BX]
34F7h  eb dc                FB4Fh:0007h    P JMPS 34D5
34F9h  b8 00 24             FB4Fh:0009h    P MOV AX, 2400
34FCh  b9 00 10             FB4Fh:000Ch    P MOV CX, 1000
34FFh  e8 2e ed             FB4Fh:000Fh    P CALL 2230
3502h  e8 b6 fd             FB50h:0002h    P CALL 32BB
3505h  b8 00 04             FB50h:0005h    P MOV AX, 0400
3508h  a3 7a 64             FB50h:0008h    P MOV [647A], AX
350Bh  b8 00 24             FB50h:000Bh    P MOV AX, 2400
350Eh  a3 7c 64             FB50h:000Eh    P MOV [647C], AX
3511h  c7 06 7e 64 00 00    FB51h:0001h    P MOV WORD [647E], 0000
3517h  8b 1e 7a 64          FB51h:0007h    P MOV BX, WORD [647A]
351Bh  8a 07                FB51h:000Bh    P MOV AL, BYTE [BX]
351Dh  ba 30 00             FB51h:000Dh    P MOV DX, 0030
3520h  ee                   FB52h:0000h    P OUT DX, AL
3521h  c7 06 35 01 00 00    FB52h:0001h    P MOV WORD [0135], 0000
3527h  fb                   FB52h:0007h    P STI
3528h  bb 00 44             FB52h:0008h    P MOV BX, 4400
352Bh  a1 7c 64             FB52h:000Bh    P MOV AX, [647C]
352Eh  3b c3                FB52h:000Eh    P CMP AX, BX
3530h  72 19                FB53h:0000h    P JC 354B
3532h  fa                   FB53h:0002h    P CLI
3533h  b8 00 04             FB53h:0003h    P MOV AX, 0400
3536h  bb 00 24             FB53h:0006h    P MOV BX, 2400
3539h  b9 00 10             FB53h:0009h    P MOV CX, 1000
353Ch  e8 03 ed             FB53h:000Ch    P CALL 2242
353Fh  3c 00                FB53h:000Fh    P CMP AL, 00
3541h  74 05                FB54h:0001h    P JZ 3548
3543h  c6 06 20 01 14       FB54h:0003h    P MOV BYTE [0120], 14
3548h  e9 40 00             FB54h:0008h    P JMPN 358B
354Bh  80 3e 20 01 00       FB54h:000Bh    P CMP BYTE [0120], 00

; --- [UKLAR] 3550h-355Fh  (fysisk FB550h-FB55Fh, 16 B)  nået R=0 P=5  MOV=21% CTRL=0% DB=0% 1B=14% sjelden=0% FF=0% top=12% dist=54% ascii=33% memMOV=100% avgL=3.6 R=0% n=14 [statistik over 3540h-356Fh] ---
3550h  74 0e                FB55h:0000h    P ? JZ 3560
3552h  fa                   FB55h:0002h    P ? CLI
3553h  f7 06 2d 01 00 08    FB55h:0003h    P ? TEST WORD [012D], 0800
3559h  74 ed                FB55h:0009h    P ? JZ 3548
355Bh  c6 06 20 01 00       FB55h:000Bh    P ? MOV BYTE [0120], 00

; --- [KODE] 3560h-37BFh  (fysisk FB560h-FB7BFh, 608 B)  nået R=0 P=240  MOV=33% CTRL=7% DB=0% 1B=13% sjelden=0% FF=0% top=12% dist=65% ascii=33% memMOV=60% avgL=3.2 R=0% n=15 [statistik over 3550h-357Fh] ---
3560h  fa                   FB56h:0000h    P CLI
3561h  83 3e 35 01 3c       FB56h:0001h    P CMP WORD [0135], +3C
3566h  72 bf                FB56h:0006h    P JC 3527
3568h  c7 06 21 01 46 00    FB56h:0008h    P MOV WORD [0121], 0046
356Eh  83 3e 7e 64 00       FB56h:000Eh    P CMP WORD [647E], +00
3573h  74 11                FB57h:0003h    P JZ 3586
3575h  b0 2a                FB57h:0005h    P MOV AL, 2A
3577h  e8 e3 e2             FB57h:0007h    P CALL 185D
357Ah  b8 00 00             FB57h:000Ah    P MOV AX, 0000
357Dh  a3 35 01             FB57h:000Dh    P MOV [0135], AX
3580h  a3 7e 64             FB58h:0000h    P MOV [647E], AX
3583h  e9 a1 ff             FB58h:0003h    P JMPN 3527
3586h  c6 06 20 01 17       FB58h:0006h    P MOV BYTE [0120], 17
358Bh  ba 34 00             FB58h:000Bh    P MOV DX, 0034
358Eh  b0 28                FB58h:000Eh    P MOV AL, 28
3590h  ee                   FB59h:0000h    P OUT DX, AL
3591h  ee                   FB59h:0001h    P OUT DX, AL
3592h  bb 88 20             FB59h:0002h    P MOV BX, 2088
3595h  e9 b8 e0             FB59h:0005h    P JMPN 1650
3598h  e8 44 ec c3                                     ? |.D..|
359Ch  b9 0a 00             FB59h:000Ch    P MOV CX, 000A
359Fh  fb                   FB59h:000Fh    P STI
35A0h  b8 50 c3             FB5Ah:0000h    P MOV AX, C350
35A3h  e8 d9 ec             FB5Ah:0003h    P CALL 227F
35A6h  fa                   FB5Ah:0006h    P CLI
35A7h  e2 f6                FB5Ah:0007h    P LOOP 359F
35A9h  80 3e 33 01 31       FB5Ah:0009h    P CMP BYTE [0133], 31
35AEh  74 ec                FB5Ah:000Eh    P JZ 359C
35B0h  c3                   FB5Bh:0000h    P RETN
35B1h  a1 2d 01 50 25 ff 7f a3 2d 01 e8 70 f5 e8 6b e2 ? |.-.P%...-..p..k.|
35C1h  50 b0 00 b4 30 e8 75 e2 b8 ca 0c b9 1c 00 e8 87 ? |P...0.u.........|
35D1h  e3 58 e8 68 e2 b9 f0 00                         ? |.X.h....|
35D9h  bb 7f 00             FB5Dh:0009h    P MOV BX, 007F
35DCh  be 11 00             FB5Dh:000Ch    P MOV SI, 0011
35DFh  26 8a 07             FB5Dh:000Fh    P MOV AL, BYTE [ES:BX]
35E2h  3c 00                FB5Eh:0002h    P CMP AL, 00
35E4h  74 07                FB5Eh:0004h    P JZ 35ED
35E6h  e8 74 e2             FB5Eh:0006h    P CALL 185D
35E9h  03 de                FB5Eh:0009h    P ADD BX, SI
35EBh  eb f2                FB5Eh:000Bh    P JMPS 35DF
35EDh  e2 ea                FB5Eh:000Dh    P LOOP 35D9
35EFh  e8 aa ff             FB5Eh:000Fh    P CALL 359C
35F2h  b9 12 08             FB5Fh:0002h    P MOV CX, 0812
35F5h  b0 48                FB5Fh:0005h    P MOV AL, 48
35F7h  e8 63 e2             FB5Fh:0007h    P CALL 185D
35FAh  e2 fb                FB5Fh:000Ah    P LOOP 35F7
35FCh  e8 9d ff             FB5Fh:000Ch    P CALL 359C
35FFh  bb 00 00             FB5Fh:000Fh    P MOV BX, 0000
3602h  b9 20 00             FB60h:0002h    P MOV CX, 0020
3605h  b0 f0                FB60h:0005h    P MOV AL, F0
3607h  ba 80 01             FB60h:0007h    P MOV DX, 0180
360Ah  03 d3                FB60h:000Ah    P ADD DX, BX
360Ch  ee                   FB60h:000Ch    P OUT DX, AL
360Dh  fe c0                FB60h:000Dh    P INC AL
360Fh  43                   FB60h:000Fh    P INC BX
3610h  43                   FB61h:0000h    P INC BX
3611h  2c 10                FB61h:0001h    P SUB AL, 10
3613h  e2 f2                FB61h:0003h    P LOOP 3607
3615h  b9 1a 00             FB61h:0005h    P MOV CX, 001A
3618h  51                   FB61h:0008h    P PUSH CX
3619h  b8 90 06             FB61h:0009h    P MOV AX, 0690
361Ch  b9 ff ff             FB61h:000Ch    P MOV CX, FFFF
361Fh  e8 37 e3             FB61h:000Fh    P CALL 1959
3622h  59                   FB62h:0002h    P POP CX
3623h  e2 f3                FB62h:0003h    P LOOP 3618
3625h  06                   FB62h:0005h    P PUSH ES
3626h  a1 3c 01             FB62h:0006h    P MOV AX, [013C]
3629h  8e c0                FB62h:0009h    P MOV ES, AX
362Bh  bb 00 40             FB62h:000Bh    P MOV BX, 4000
362Eh  81 c3 80 02          FB62h:000Eh    P ADD BX, 0280
3632h  32 e4                FB63h:0002h    P XOR AH, AH
3634h  b9 20 00             FB63h:0004h    P MOV CX, 0020
3637h  51                   FB63h:0007h    P PUSH CX
3638h  b9 04 00             FB63h:0008h    P MOV CX, 0004
363Bh  51                   FB63h:000Bh    P PUSH CX
363Ch  b0 30                FB63h:000Ch    P MOV AL, 30
363Eh  b9 0a 00             FB63h:000Eh    P MOV CX, 000A
3641h  26 89 47 04          FB64h:0001h    P MOV WORD [ES:BX+04], AX
3645h  fe c0                FB64h:0005h    P INC AL
3647h  43                   FB64h:0007h    P INC BX
3648h  43                   FB64h:0008h    P INC BX
3649h  e2 f6                FB64h:0009h    P LOOP 3641
364Bh  59                   FB64h:000Bh    P POP CX
364Ch  e2 ed                FB64h:000Ch    P LOOP 363B
364Eh  80 c4 04             FB64h:000Eh    P ADD AH, 04
3651h  59                   FB65h:0001h    P POP CX
3652h  e2 e3                FB65h:0002h    P LOOP 3637
3654h  07                   FB65h:0004h    P POP ES
3655h  e8 44 ff             FB65h:0005h    P CALL 359C
3658h  06                   FB65h:0008h    P PUSH ES
3659h  a1 3c 01             FB65h:0009h    P MOV AX, [013C]
365Ch  8e c0                FB65h:000Ch    P MOV ES, AX
365Eh  bf 00 40             FB65h:000Eh    P MOV DI, 4000
3661h  81 c7 a0 00          FB66h:0001h    P ADD DI, 00A0
3665h  b9 30 07             FB66h:0005h    P MOV CX, 0730
3668h  33 c0                FB66h:0008h    P XOR AX, AX
366Ah  fc                   FB66h:000Ah    P CLD
366Bh  f3 ab                FB66h:000Bh    P REP STOSW
366Dh  07                   FB66h:000Dh    P POP ES
366Eh  b9 d0 07             FB66h:000Eh    P MOV CX, 07D0
3671h  b0 80                FB67h:0001h    P MOV AL, 80
3673h  3c 83                FB67h:0003h    P CMP AL, 83
3675h  77 fa                FB67h:0005h    P JA 3671
3677h  e8 e3 e1             FB67h:0007h    P CALL 185D
367Ah  fe c0                FB67h:000Ah    P INC AL
367Ch  e2 f5                FB67h:000Ch    P LOOP 3673
367Eh  e8 1b ff             FB67h:000Eh    P CALL 359C
3681h  ba 76 00             FB68h:0001h    P MOV DX, 0076
3684h  b0 0c                FB68h:0004h    P MOV AL, 0C
3686h  ee                   FB68h:0006h    P OUT DX, AL
3687h  e8 12 ff             FB68h:0007h    P CALL 359C
368Ah  b9 1a 00             FB68h:000Ah    P MOV CX, 001A
368Dh  51                   FB68h:000Dh    P PUSH CX
368Eh  b8 90 06             FB68h:000Eh    P MOV AX, 0690
3691h  b9 ff ff             FB69h:0001h    P MOV CX, FFFF
3694h  e8 c2 e2             FB69h:0004h    P CALL 1959
3697h  59                   FB69h:0007h    P POP CX
3698h  e2 f3                FB69h:0008h    P LOOP 368D
369Ah  e8 ff fe             FB69h:000Ah    P CALL 359C
369Dh  ba 76 00             FB69h:000Dh    P MOV DX, 0076
36A0h  b0 0d                FB6Ah:0000h    P MOV AL, 0D
36A2h  ee                   FB6Ah:0002h    P OUT DX, AL
36A3h  e8 88 f4             FB6Ah:0003h    P CALL 2B2E
36A6h  bb 00 00             FB6Ah:0006h    P MOV BX, 0000
36A9h  b9 10 00             FB6Ah:0009h    P MOV CX, 0010
36ACh  b0 f0                FB6Ah:000Ch    P MOV AL, F0
36AEh  ba 80 01             FB6Ah:000Eh    P MOV DX, 0180
36B1h  03 d3                FB6Bh:0001h    P ADD DX, BX
36B3h  ee                   FB6Bh:0003h    P OUT DX, AL
36B4h  f6 d0                FB6Bh:0004h    P NOT AL
36B6h  43                   FB6Bh:0006h    P INC BX
36B7h  43                   FB6Bh:0007h    P INC BX
36B8h  e2 f4                FB6Bh:0008h    P LOOP 36AE
36BAh  58                   FB6Bh:000Ah    P POP AX
36BBh  a3 2d 01             FB6Bh:000Bh    P MOV [012D], AX
36BEh  c3                   FB6Bh:000Eh    P RETN
36BFh  50 53 51 52 56 bb 80 64 be 00 00 ba 10 02 b0 46 ? |PSQRV..d.......F|
36CFh  ee b9 02 00 c6 00 00 ba 00 02 ec a8 80 75 03 c6 ? |.............u..|
36DFh  00 ff ba 10 02 b0 47 ee 46 e2 e9 5e 5a 59 5b 58 ? |......G.F..^ZY[X|
36EFh  c3                                              ? |.|
36F0h  53                   FB6Fh:0000h    P PUSH BX
36F1h  51                   FB6Fh:0001h    P PUSH CX
36F2h  52                   FB6Fh:0002h    P PUSH DX
36F3h  1e                   FB6Fh:0003h    P PUSH DS
36F4h  ba 00 3a             FB6Fh:0004h    P MOV DX, 3A00
36F7h  8e da                FB6Fh:0007h    P MOV DS, DX
36F9h  8a 1e 30 00          FB6Fh:0009h    P MOV BL, BYTE [0030]
36FDh  b0 46                FB6Fh:000Dh    P MOV AL, 46
36FFh  80 fb 00             FB6Fh:000Fh    P CMP BL, 00
3702h  74 02                FB70h:0002h    P JZ 3706
3704h  b0 47                FB70h:0004h    P MOV AL, 47
3706h  ba 10 02             FB70h:0006h    P MOV DX, 0210
3709h  ee                   FB70h:0009h    P OUT DX, AL
370Ah  b0 1c                FB70h:000Ah    P MOV AL, 1C
370Ch  a2 03 00             FB70h:000Ch    P MOV [0003], AL
370Fh  e8 9b 1f             FB70h:000Fh    P CALL 56AD
3712h  72 26                FB71h:0002h    P JC 373A
3714h  2e a1 02 00          FB71h:0004h    P MOV AX, [CS:0002]
3718h  bb 00 24             FB71h:0008h    P MOV BX, 2400
371Bh  e8 78 24             FB71h:000Bh    P CALL 5B96
371Eh  06                   FB71h:000Eh    P PUSH ES
371Fh  b8 00 00             FB71h:000Fh    P MOV AX, 0000
3722h  8e c0                FB72h:0002h    P MOV ES, AX
3724h  26 8b 1e 6b 00       FB72h:0004h    P MOV BX, WORD [ES:006B]
3729h  07                   FB72h:0009h    P POP ES
372Ah  8a 16 01 00          FB72h:000Ah    P MOV DL, BYTE [0001]
372Eh  d0 e2                FB72h:000Eh    P SHL DL, 1
3730h  b0 8c                FB73h:0000h    P MOV AL, 8C
3732h  a2 03 00             FB73h:0002h    P MOV [0003], AL
3735h  0a c2                FB73h:0005h    P OR AL, DL
3737h  e8 ab 1f             FB73h:0007h    P CALL 56E5
373Ah  1f                   FB73h:000Ah    P POP DS
373Bh  5a                   FB73h:000Bh    P POP DX
373Ch  59                   FB73h:000Ch    P POP CX
373Dh  5b                   FB73h:000Dh    P POP BX
373Eh  c3                   FB73h:000Eh    P RETN
373Fh  b8 2e 0d b9 0a 00 e8 11 e2 c3 e8 73 ff bd 80 64 ? |...........s...d|
374Fh  b8 00 24 b9 00 10 e8 d8 ea 3e 83 7e 00 00 74 e0 ? |..$......>.~..t.|
375Fh  b9 02 00                                        ? |...|
3762h  8b c1                FB76h:0002h    P MOV AX, CX
3764h  48                   FB76h:0004h    P DEC AX
3765h  8b f0                FB76h:0005h    P MOV SI, AX
3767h  3e 80 3a 00          FB76h:0007h    P CMP BYTE [DS:BP+SI], 00
376Bh  74 42                FB76h:000Bh    P JZ 37AF
376Dh  51                   FB76h:000Dh    P PUSH CX
376Eh  50                   FB76h:000Eh    P PUSH AX
376Fh  b8 d8 06             FB76h:000Fh    P MOV AX, 06D8
3772h  b9 08 00             FB77h:0002h    P MOV CX, 0008
3775h  e8 e1 e1             FB77h:0005h    P CALL 1959
3778h  58                   FB77h:0008h    P POP AX
3779h  50                   FB77h:0009h    P PUSH AX
377Ah  04 41                FB77h:000Ah    P ADD AL, 41
377Ch  e8 de e0             FB77h:000Ch    P CALL 185D
377Fh  b0 20                FB77h:000Fh    P MOV AL, 20
3781h  e8 d9 e0             FB78h:0001h    P CALL 185D
3784h  58                   FB78h:0004h    P POP AX
3785h  59                   FB78h:0005h    P POP CX
3786h  1e                   FB78h:0006h    P PUSH DS
3787h  ba 00 3a             FB78h:0007h    P MOV DX, 3A00
378Ah  8e da                FB78h:000Ah    P MOV DS, DX
378Ch  a2 30 00             FB78h:000Ch    P MOV [0030], AL
378Fh  c6 06 03 00 1c       FB78h:000Fh    P MOV BYTE [0003], 1C
3794h  51                   FB79h:0004h    P PUSH CX
3795h  06                   FB79h:0005h    P PUSH ES
3796h  ba 00 00             FB79h:0006h    P MOV DX, 0000
3799h  8e c2                FB79h:0009h    P MOV ES, DX
379Bh  e8 8e e0             FB79h:000Bh    P CALL 182C
379Eh  50                   FB79h:000Eh    P PUSH AX
379Fh  e8 fe 1d             FB79h:000Fh    P CALL 55A0
37A2h  91                   FB7Ah:0002h    P XCHG AX, CX
37A3h  58                   FB7Ah:0003h    P POP AX
37A4h  9c                   FB7Ah:0004h    P PUSHF
37A5h  e8 96 e0             FB7Ah:0005h    P CALL 183E
37A8h  9d                   FB7Ah:0008h    P POPF
37A9h  91                   FB7Ah:0009h    P XCHG AX, CX
37AAh  07                   FB7Ah:000Ah    P POP ES
37ABh  59                   FB7Ah:000Bh    P POP CX
37ACh  1f                   FB7Ah:000Ch    P POP DS
37ADh  72 45                FB7Ah:000Dh    P JC 37F4
37AFh  bb 39 0d             FB7Ah:000Fh    P MOV BX, 0D39
37B2h  1e                   FB7Bh:0002h    P PUSH DS
37B3h  ba 00 3a             FB7Bh:0003h    P MOV DX, 3A00
37B6h  8e da                FB7Bh:0006h    P MOV DS, DX
37B8h  26 8a 07             FB7Bh:0008h    P MOV AL, BYTE [ES:BX]
37BBh  a2 00 00             FB7Bh:000Bh    P MOV [0000], AL
37BEh  43                   FB7Bh:000Eh    P INC BX
37BFh  26 8a 07             FB7Bh:000Fh    P MOV AL, BYTE [ES:BX]

; --- [UKLAR] 37C0h-37CFh  (fysisk FB7C0h-FB7CFh, 16 B)  nået R=0 P=7  MOV=59% CTRL=0% DB=0% 1B=32% sjelden=0% FF=0% top=15% dist=50% ascii=27% memMOV=54% avgL=2.2 R=0% n=22 [statistik over 37B0h-37DFh] ---
37C2h  a2 02 00             FB7Ch:0002h    P ? MOV [0002], AL
37C5h  43                   FB7Ch:0005h    P ? INC BX
37C6h  26 8a 07             FB7Ch:0006h    P ? MOV AL, BYTE [ES:BX]
37C9h  a2 01 00             FB7Ch:0009h    P ? MOV [0001], AL
37CCh  43                   FB7Ch:000Ch    P ? INC BX
37CDh  1f                   FB7Ch:000Dh    P ? POP DS
37CEh  8b c1                FB7Ch:000Eh    P ? MOV AX, CX

; --- [KODE] 37D0h-3B3Fh  (fysisk FB7D0h-FBB3Fh, 880 B)  nået R=0 P=352  MOV=38% CTRL=5% DB=0% 1B=29% sjelden=0% FF=2% top=10% dist=71% ascii=25% memMOV=50% avgL=2.2 R=0% n=21 [statistik over 37C0h-37EFh] ---
37D0h  48                   FB7Dh:0000h    P DEC AX
37D1h  8b f0                FB7Dh:0001h    P MOV SI, AX
37D3h  3e 80 3a 00          FB7Dh:0003h    P CMP BYTE [DS:BP+SI], 00
37D7h  74 0f                FB7Dh:0007h    P JZ 37E8
37D9h  1e                   FB7Dh:0009h    P PUSH DS
37DAh  ba 00 3a             FB7Dh:000Ah    P MOV DX, 3A00
37DDh  8e da                FB7Dh:000Dh    P MOV DS, DX
37DFh  a2 30 00             FB7Dh:000Fh    P MOV [0030], AL
37E2h  1f                   FB7Eh:0002h    P POP DS
37E3h  e8 0a ff             FB7Eh:0003h    P CALL 36F0
37E6h  72 0c                FB7Eh:0006h    P JC 37F4
37E8h  81 fb 54 0d          FB7Eh:0008h    P CMP BX, 0D54
37ECh  72 c4                FB7Eh:000Ch    P JC 37B2
37EEh  e2 01                FB7Eh:000Eh    P LOOP 37F1
37F0h  c3                   FB7Fh:0000h    P RETN
37F1h  e9 6e ff             FB7Fh:0001h    P JMPN 3762
37F4h  32 e4                FB7Fh:0004h    P XOR AH, AH
37F6h  a3 25 01             FB7Fh:0006h    P MOV [0125], AX
37F9h  f7 06 2d 01 00 08    FB7Fh:0009h    P TEST WORD [012D], 0800
37FFh  75 ef                FB7Fh:000Fh    P JNZ 37F0
3801h  1e                   FB80h:0001h    P PUSH DS
3802h  ba 00 3a             FB80h:0002h    P MOV DX, 3A00
3805h  8e da                FB80h:0005h    P MOV DS, DX
3807h  80 3e 03 00 1c       FB80h:0007h    P CMP BYTE [0003], 1C
380Ch  1f                   FB80h:000Ch    P POP DS
380Dh  75 07                FB80h:000Dh    P JNZ 3816
380Fh  c6 06 20 01 1d       FB80h:000Fh    P MOV BYTE [0120], 1D
3814h  eb da                FB81h:0004h    P JMPS 37F0
3816h  a8 1c                FB81h:0006h    P TEST AL, 1C
3818h  74 1d                FB81h:0008h    P JZ 3837
381Ah  a8 04                FB81h:000Ah    P TEST AL, 04
381Ch  74 05                FB81h:000Ch    P JZ 3823
381Eh  c6 06 20 01 1a       FB81h:000Eh    P MOV BYTE [0120], 1A
3823h  a8 08                FB82h:0003h    P TEST AL, 08
3825h  74 05                FB82h:0005h    P JZ 382C
3827h  c6 06 20 01 1b       FB82h:0007h    P MOV BYTE [0120], 1B
382Ch  a8 10                FB82h:000Ch    P TEST AL, 10
382Eh  74 c0                FB82h:000Eh    P JZ 37F0
3830h  c6 06 20 01 1c       FB83h:0000h    P MOV BYTE [0120], 1C
3835h  eb b9                FB83h:0005h    P JMPS 37F0
3837h  c6 06 20 01 1e       FB83h:0007h    P MOV BYTE [0120], 1E
383Ch  eb b2                FB83h:000Ch    P JMPS 37F0
383Eh  1e ba 00 3a 8e da 06 b8 00 00 8e c0             ? |...:........|
384Ah  e8 46 1c             FB84h:000Ah    P CALL 5493
384Dh  07                   FB84h:000Dh    P POP ES
384Eh  1f                   FB84h:000Eh    P POP DS
384Fh  a0 86 64             FB84h:000Fh    P MOV AL, [6486]
3852h  04 41                FB85h:0002h    P ADD AL, 41
3854h  80 3e 64 00 00       FB85h:0004h    P CMP BYTE [0064], 00
3859h  74 41                FB85h:0009h    P JZ 389C
385Bh  f7 06 2d 01 00 40    FB85h:000Bh    P TEST WORD [012D], 4000
3861h  75 07                FB86h:0001h    P JNZ 386A
3863h  a0 63 00             FB86h:0003h    P MOV AL, [0063]
3866h  04 41                FB86h:0006h    P ADD AL, 41
3868h  eb 43                FB86h:0008h    P JMPS 38AD
386Ah  83 3e 30 01 01       FB86h:000Ah    P CMP WORD [0130], +01
386Fh  77 3c                FB86h:000Fh    P JA 38AD
3871h  b8 17 08             FB87h:0001h    P MOV AX, 0817
3874h  b9 07 00             FB87h:0004h    P MOV CX, 0007
3877h  e8 df e0             FB87h:0007h    P CALL 1959
387Ah  b8 d8 06             FB87h:000Ah    P MOV AX, 06D8
387Dh  b9 08 00             FB87h:000Dh    P MOV CX, 0008
3880h  e8 d6 e0             FB88h:0000h    P CALL 1959
3883h  e8 f0 e0             FB88h:0003h    P CALL 1976
3886h  e8 d4 df             FB88h:0006h    P CALL 185D
3889h  50                   FB88h:0009h    P PUSH AX
388Ah  b8 90 06             FB88h:000Ah    P MOV AX, 0690
388Dh  b9 ff ff             FB88h:000Dh    P MOV CX, FFFF
3890h  e8 c6 e0             FB89h:0000h    P CALL 1959
3893h  58                   FB89h:0003h    P POP AX
3894h  3c 41                FB89h:0004h    P CMP AL, 41
3896h  72 04                FB89h:0006h    P JC 389C
3898h  3c 50                FB89h:0008h    P CMP AL, 50
389Ah  76 11                FB89h:000Ah    P JBE 38AD
389Ch  b8 f0 0d             FB89h:000Ch    P MOV AX, 0DF0
389Fh  b9 13 00             FB89h:000Fh    P MOV CX, 0013
38A2h  e8 b4 e0             FB8Ah:0002h    P CALL 1959
38A5h  b0 20                FB8Ah:0005h    P MOV AL, 20
38A7h  e8 b3 df             FB8Ah:0007h    P CALL 185D
38AAh  e9 ab 00             FB8Ah:000Ah    P JMPN 3958
38ADh  2c 41                FB8Ah:000Dh    P SUB AL, 41
38AFh  a2 86 64             FB8Ah:000Fh    P MOV [6486], AL
38B2h  1e                   FB8Bh:0002h    P PUSH DS
38B3h  ba 00 3a             FB8Bh:0003h    P MOV DX, 3A00
38B6h  8e da                FB8Bh:0006h    P MOV DS, DX
38B8h  a2 30 00             FB8Bh:0008h    P MOV [0030], AL
38BBh  32 e4                FB8Bh:000Bh    P XOR AH, AH
38BDh  8b f0                FB8Bh:000Dh    P MOV SI, AX
38BFh  bb 2b 00             FB8Bh:000Fh    P MOV BX, 002B
38C2h  8a 00                FB8Ch:0002h    P MOV AL, BYTE [BX+SI]
38C4h  1f                   FB8Ch:0004h    P POP DS
38C5h  3c 00                FB8Ch:0005h    P CMP AL, 00
38C7h  74 d3                FB8Ch:0007h    P JZ 389C
38C9h  3c 10                FB8Ch:0009h    P CMP AL, 10
38CBh  75 cf                FB8Ch:000Bh    P JNZ 389C
38CDh  ba 02 00             FB8Ch:000Dh    P MOV DX, 0002
38D0h  b0 fb                FB8Dh:0000h    P MOV AL, FB
38D2h  ee                   FB8Dh:0002h    P OUT DX, AL
38D3h  b8 00 24             FB8Dh:0003h    P MOV AX, 2400
38D6h  b9 00 10             FB8Dh:0006h    P MOV CX, 1000
38D9h  e8 54 e9             FB8Dh:0009h    P CALL 2230
38DCh  1e                   FB8Dh:000Ch    P PUSH DS
38DDh  ba 00 3a             FB8Dh:000Dh    P MOV DX, 3A00
38E0h  8e da                FB8Eh:0000h    P MOV DS, DX
38E2h  c6 06 05 00 00       FB8Eh:0002h    P MOV BYTE [0005], 00
38E7h  b8 d8 06             FB8Eh:0007h    P MOV AX, 06D8
38EAh  b9 08 00             FB8Eh:000Ah    P MOV CX, 0008
38EDh  e8 69 e0             FB8Eh:000Dh    P CALL 1959
38F0h  a0 30 00             FB8Fh:0000h    P MOV AL, [0030]
38F3h  04 41                FB8Fh:0003h    P ADD AL, 41
38F5h  e8 65 df             FB8Fh:0005h    P CALL 185D
38F8h  b0 20                FB8Fh:0008h    P MOV AL, 20
38FAh  e8 60 df             FB8Fh:000Ah    P CALL 185D
38FDh  06                   FB8Fh:000Dh    P PUSH ES
38FEh  b8 00 00             FB8Fh:000Eh    P MOV AX, 0000
3901h  8e c0                FB90h:0001h    P MOV ES, AX
3903h  fc                   FB90h:0003h    P CLD
3904h  bf 88 00             FB90h:0004h    P MOV DI, 0088
3907h  b8 76 43             FB90h:0007h    P MOV AX, 4376
390Ah  ab                   FB90h:000Ah    P STOSW
390Bh  8c c8                FB90h:000Bh    P MOV AX, CS
390Dh  ab                   FB90h:000Dh    P STOSW
390Eh  fb                   FB90h:000Eh    P STI
390Fh  e8 72 1e             FB90h:000Fh    P CALL 5784
3912h  07                   FB91h:0002h    P POP ES
3913h  1f                   FB91h:0003h    P POP DS
3914h  72 4a                FB91h:0004h    P JC 3960
3916h  bd c1 0d             FB91h:0006h    P MOV BP, 0DC1
3919h  1e                   FB91h:0009h    P PUSH DS
391Ah  ba 00 3a             FB91h:000Ah    P MOV DX, 3A00
391Dh  8e da                FB91h:000Dh    P MOV DS, DX
391Fh  bb 00 24             FB91h:000Fh    P MOV BX, 2400
3922h  2e a1 02 00          FB92h:0002h    P MOV AX, [CS:0002]
3926h  e8 6d 22             FB92h:0006h    P CALL 5B96
3929h  b8 10 00             FB92h:0009h    P MOV AX, 0010
392Ch  b9 00 20             FB92h:000Ch    P MOV CX, 2000
392Fh  e8 f0 21             FB92h:000Fh    P CALL 5B22
3932h  bf 06 00             FB93h:0002h    P MOV DI, 0006
3935h  b0 00                FB93h:0005h    P MOV AL, 00
3937h  88 45 01             FB93h:0007h    P MOV BYTE [DI+01], AL
393Ah  26 8b 46 00          FB93h:000Ah    P MOV AX, WORD [ES:BP+00]
393Eh  88 65 02             FB93h:000Eh    P MOV BYTE [DI+02], AH
3941h  88 45 03             FB94h:0001h    P MOV BYTE [DI+03], AL
3944h  b8 10 00             FB94h:0004h    P MOV AX, 0010
3947h  88 45 04             FB94h:0007h    P MOV BYTE [DI+04], AL
394Ah  e8 49 20             FB94h:000Ah    P CALL 5996
394Dh  1f                   FB94h:000Dh    P POP DS
394Eh  72 10                FB94h:000Eh    P JC 3960
3950h  45                   FB95h:0000h    P INC BP
3951h  45                   FB95h:0001h    P INC BP
3952h  81 fd c9 0d          FB95h:0002h    P CMP BP, 0DC9
3956h  72 c1                FB95h:0006h    P JC 3919
3958h  fa                   FB95h:0008h    P CLI
3959h  ba 02 00             FB95h:0009h    P MOV DX, 0002
395Ch  b0 ed                FB95h:000Ch    P MOV AL, ED
395Eh  ee                   FB95h:000Eh    P OUT DX, AL
395Fh  c3                   FB95h:000Fh    P RETN
3960h  f7 06 2d 01 00 08    FB96h:0000h    P TEST WORD [012D], 0800
3966h  75 f0                FB96h:0006h    P JNZ 3958
3968h  1e                   FB96h:0008h    P PUSH DS
3969h  ba 00 3a             FB96h:0009h    P MOV DX, 3A00
396Ch  8e da                FB96h:000Ch    P MOV DS, DX
396Eh  bf 06 00             FB96h:000Eh    P MOV DI, 0006
3971h  b7 00                FB97h:0001h    P MOV BH, 00
3973h  8a 1e 30 00          FB97h:0003h    P MOV BL, BYTE [0030]
3977h  e8 d2 20             FB97h:0007h    P CALL 5A4C
397Ah  1f                   FB97h:000Ah    P POP DS
397Bh  fa                   FB97h:000Bh    P CLI
397Ch  73 07                FB97h:000Ch    P JNC 3985
397Eh  c6 06 20 01 23       FB97h:000Eh    P MOV BYTE [0120], 23
3983h  eb d3                FB98h:0003h    P JMPS 3958
3985h  bb 82 64             FB98h:0005h    P MOV BX, 6482
3988h  8a 07                FB98h:0008h    P MOV AL, BYTE [BX]
398Ah  8a e0                FB98h:000Ah    P MOV AH, AL
398Ch  b1 04                FB98h:000Ch    P MOV CL, 04
398Eh  d2 e8                FB98h:000Eh    P SHR AL, CL
3990h  24 03                FB99h:0000h    P AND AL, 03
3992h  b3 1f                FB99h:0002h    P MOV BL, 1F
3994h  02 c3                FB99h:0004h    P ADD AL, BL
3996h  a2 20 01             FB99h:0006h    P MOV [0120], AL
3999h  86 c4                FB99h:0009h    P XCHG AH, AL
399Bh  32 e4                FB99h:000Bh    P XOR AH, AH
399Dh  a3 25 01             FB99h:000Dh    P MOV [0125], AX
39A0h  eb b6                FB9Ah:0000h    P JMPS 3958
39A2h  fa                   FB9Ah:0002h    P CLI
39A3h  33 c0                FB9Ah:0003h    P XOR AX, AX
39A5h  8e c0                FB9Ah:0005h    P MOV ES, AX
39A7h  b8 00 3a             FB9Ah:0007h    P MOV AX, 3A00
39AAh  8e d8                FB9Ah:000Ah    P MOV DS, AX
39ACh  8e d0                FB9Ah:000Ch    P MOV SS, AX
39AEh  bc 00 5f             FB9Ah:000Eh    P MOV SP, 5F00
39B1h  26 c6 06 3b 01 ff    FB9Bh:0001h    P MOV BYTE [ES:013B], FF
39B7h  e8 2c 23             FB9Bh:0007h    P CALL 5CE6
39BAh  e8 40 23             FB9Bh:000Ah    P CALL 5CFD
39BDh  e8 d3 1a             FB9Bh:000Dh    P CALL 5493
39C0h  c6 06 2a 00 00       FB9Ch:0000h    P MOV BYTE [002A], 00
39C5h  ba ca ff             FB9Ch:0005h    P MOV DX, FFCA
39C8h  b8 04 00             FB9Ch:0008h    P MOV AX, 0004
39CBh  ef                   FB9Ch:000Bh    P OUT DX, AX
39CCh  ba da ff             FB9Ch:000Ch    P MOV DX, FFDA
39CFh  ef                   FB9Ch:000Fh    P OUT DX, AX
39D0h  ba 02 00             FB9Dh:0000h    P MOV DX, 0002
39D3h  b0 f9                FB9Dh:0003h    P MOV AL, F9
39D5h  ee                   FB9Dh:0005h    P OUT DX, AL
39D6h  ba 22 ff             FB9Dh:0006h    P MOV DX, FF22
39D9h  b8 00 80             FB9Dh:0009h    P MOV AX, 8000
39DCh  ef                   FB9Dh:000Ch    P OUT DX, AX
39DDh  fb                   FB9Dh:000Dh    P STI
39DEh  26 a0 67 00          FB9Dh:000Eh    P MOV AL, [ES:0067]
39E2h  e8 7e 1a             FB9Eh:0002h    P CALL 5463
39E5h  73 1c                FB9Eh:0005h    P JNC 3A03
39E7h  b4 00                FB9Eh:0007h    P MOV AH, 00
39E9h  b0 19                FB9Eh:0009h    P MOV AL, 19
39EBh  e8 c0 21             FB9Eh:000Bh    P CALL 5BAE
39EEh  e8 72 1a             FB9Eh:000Eh    P CALL 5463
39F1h  73 10                FB9Fh:0001h    P JNC 3A03
39F3h  80 3e 2b 00 00       FB9Fh:0003h    P CMP BYTE [002B], 00
39F8h  74 05                FB9Fh:0008h    P JZ 39FF
39FAh  b0 00                FB9Fh:000Ah    P MOV AL, 00
39FCh  e9 04 00             FB9Fh:000Ch    P JMPN 3A03
39FFh  b0 06                FB9Fh:000Fh    P MOV AL, 06
3A01h  eb 00                FBA0h:0001h    P JMPS 3A03
3A03h  32 e4                FBA0h:0003h    P XOR AH, AH
3A05h  50                   FBA0h:0005h    P PUSH AX
3A06h  06                   FBA0h:0006h    P PUSH ES
3A07h  b8 00 00             FBA0h:0007h    P MOV AX, 0000
3A0Ah  e8 31 de             FBA0h:000Ah    P CALL 183E
3A0Dh  b8 c9 0d             FBA0h:000Dh    P MOV AX, 0DC9
3A10h  b9 ff ff             FBA1h:0000h    P MOV CX, FFFF
3A13h  e8 43 df             FBA1h:0003h    P CALL 1959
3A16h  07                   FBA1h:0006h    P POP ES
3A17h  58                   FBA1h:0007h    P POP AX
3A18h  3c 08                FBA1h:0008h    P CMP AL, 08
3A1Ah  74 30                FBA1h:000Ah    P JZ 3A4C
3A1Ch  e8 f8 22             FBA1h:000Ch    P CALL 5D17
3A1Fh  bf 2c 25             FBA1h:000Fh    P MOV DI, 252C
3A22h  d1 e0                FBA2h:0002h    P SHL AX, 1
3A24h  03 f8                FBA2h:0004h    P ADD DI, AX
3A26h  2e ff 95 00 00       FBA2h:0006h    P CALL WORD [CS:DI+0000]
3A2Bh  80 3e 2a 00 ff       FBA2h:000Bh    P CMP BYTE [002A], FF
3A30h  75 29                FBA3h:0000h    P JNZ 3A5B
3A32h  ba 76 00             FBA3h:0002h    P MOV DX, 0076
3A35h  b0 0a                FBA3h:0005h    P MOV AL, 0A
3A37h  ee                   FBA3h:0007h    P OUT DX, AL
3A38h  ff 2e 31 00          FBA3h:0008h    P JMPF WORD [0031]
3A3Ch  7b 25 7b 25 7b 25 7b 25 7b 25 83 38 a8 25 44 4d ? |{%{%{%{%{%.8.%DM|
3A4Ch  b8 01 30             FBA4h:000Ch    P MOV AX, 3001
3A4Fh  e8 ec dd             FBA4h:000Fh    P CALL 183E
3A52h  b8 45 0e             FBA5h:0002h    P MOV AX, 0E45
3A55h  b9 0c 00             FBA5h:0005h    P MOV CX, 000C
3A58h  e8 fe de             FBA5h:0008h    P CALL 1959
3A5Bh  32 c0                FBA5h:000Bh    P XOR AL, AL
3A5Dh  26 a2 67 00          FBA5h:000Dh    P MOV [ES:0067], AL
3A61h  b8 41 30             FBA6h:0001h    P MOV AX, 3041
3A64h  e8 d7 dd             FBA6h:0004h    P CALL 183E
3A67h  b8 3a 0e             FBA6h:0007h    P MOV AX, 0E3A
3A6Ah  b9 0b 00             FBA6h:000Ah    P MOV CX, 000B
3A6Dh  e8 e9 de             FBA6h:000Dh    P CALL 1959
3A70h  33 c0                FBA7h:0000h    P XOR AX, AX
3A72h  8e c0                FBA7h:0002h    P MOV ES, AX
3A74h  26 c6 06 3b 01 00    FBA7h:0004h    P MOV BYTE [ES:013B], 00
3A7Ah  ba 02 00             FBA7h:000Ah    P MOV DX, 0002
3A7Dh  b0 fd                FBA7h:000Dh    P MOV AL, FD
3A7Fh  ee                   FBA7h:000Fh    P OUT DX, AL
3A80h  ba 22 ff             FBA8h:0000h    P MOV DX, FF22
3A83h  b8 00 80             FBA8h:0003h    P MOV AX, 8000
3A86h  ef                   FBA8h:0006h    P OUT DX, AX
3A87h  fb                   FBA8h:0007h    P STI
3A88h  e9 fd ff             FBA8h:0008h    P JMPN 3A88
3A8Bh  d0 e8 50 a2 30 00 04 41                         ? |..P.0..A|
3A93h  26 a2 67 00          FBA9h:0003h    P MOV [ES:0067], AL
3A97h  58                   FBA9h:0007h    P POP AX
3A98h  bb 2b 00             FBA9h:0008h    P MOV BX, 002B
3A9Bh  d7                   FBA9h:000Bh    P XLAT
3A9Ch  3c 00                FBA9h:000Ch    P CMP AL, 00
3A9Eh  bb 69 00             FBA9h:000Eh    P MOV BX, 0069
3AA1h  75 03                FBAAh:0001h    P JNZ 3AA6
3AA3h  e9 44 19             FBAAh:0003h    P JMPN 53EA
3AA6h  3c 01                FBAAh:0006h    P CMP AL, 01
3AA8h  74 07                FBAAh:0008h    P JZ 3AB1
3AAAh  26 c6 07 10          FBAAh:000Ah    P MOV BYTE [ES:BX], 10
3AAEh  e9 49 19             FBAAh:000Eh    P JMPN 53FA
3AB1h  26 c6 07 01          FBABh:0001h    P MOV BYTE [ES:BX], 01
3AB5h  e9 a3 18             FBABh:0005h    P JMPN 535B
3AB8h  2e a1 02 00                                     ? |....|
3ABCh  8e c0                FBABh:000Ch    P MOV ES, AX
3ABEh  26 80 3e 5d 00 ff    FBABh:000Eh    P CMP BYTE [ES:005D], FF
3AC4h  74 10                FBACh:0004h    P JZ 3AD6
3AC6h  b8 01 30             FBACh:0006h    P MOV AX, 3001
3AC9h  e8 72 dd             FBACh:0009h    P CALL 183E
3ACCh  b8 f0 0d             FBACh:000Ch    P MOV AX, 0DF0
3ACFh  b9 13 00             FBACh:000Fh    P MOV CX, 0013
3AD2h  e8 84 de             FBADh:0002h    P CALL 1959
3AD5h  c3                   FBADh:0005h    P RETN
3AD6h  e9 fe 0f             FBADh:0006h    P JMPN 4AD7
3AD9h  60                   FBADh:0009h    P PUSHA
3ADAh  b8 00 3a             FBADh:000Ah    P MOV AX, 3A00
3ADDh  8e c0                FBADh:000Dh    P MOV ES, AX
3ADFh  bf 0e 01             FBADh:000Fh    P MOV DI, 010E
3AE2h  b9 03 00             FBAEh:0002h    P MOV CX, 0003
3AE5h  f3 a5                FBAEh:0005h    P REP MOVSW
3AE7h  61                   FBAEh:0007h    P POPA
3AE8h  c3                   FBAEh:0008h    P RETN
3AE9h  9c                   FBAEh:0009h    P PUSHF
3AEAh  fa                   FBAEh:000Ah    P CLI
3AEBh  83 3e f8 00 00       FBAEh:000Bh    P CMP WORD [00F8], +00
3AF0h  75 f9                FBAFh:0000h    P JNZ 3AEB
3AF2h  a3 f8 00             FBAFh:0002h    P MOV [00F8], AX
3AF5h  ba 00 01             FBAFh:0005h    P MOV DX, 0100
3AF8h  ec                   FBAFh:0008h    P IN AL, DX
3AF9h  9d                   FBAFh:0009h    P POPF
3AFAh  c3                   FBAFh:000Ah    P RETN
3AFBh  86 cd                FBAFh:000Bh    P XCHG CH, CL
3AFDh  89 0e 14 01          FBAFh:000Dh    P MOV WORD [0114], CX
3B01h  86 cd                FBB0h:0001h    P XCHG CH, CL
3B03h  83 f9 2e             FBB0h:0003h    P CMP CX, +2E
3B06h  73 03                FBB0h:0006h    P JNC 3B0B
3B08h  b9 2e 00             FBB0h:0008h    P MOV CX, 002E
3B0Bh  81 c9 00 80          FBB0h:000Bh    P OR CX, 8000
3B0Fh  89 0e 16 01          FBB0h:000Fh    P MOV WORD [0116], CX
3B13h  c7 06 08 01 04 80    FBB1h:0003h    P MOV WORD [0108], 8004
3B19h  b8 00 01             FBB1h:0009h    P MOV AX, 0100
3B1Ch  e8 ca ff             FBB1h:000Ch    P CALL 3AE9
3B1Fh  e8 c1 07             FBB1h:000Fh    P CALL 42E3
3B22h  0a c0                FBB2h:0002h    P OR AL, AL
3B24h  75 07                FBB2h:0004h    P JNZ 3B2D
3B26h  c7 06 06 01 00 00    FBB2h:0006h    P MOV WORD [0106], 0000
3B2Ch  c3                   FBB2h:000Ch    P RETN
3B2Dh  c3                   FBB2h:000Dh    P RETN
3B2Eh  95 27 9e 27 95 27 59 28 24 28 c6 06 51 4b ff e8 ? |.'.'.'Y($(..QK..|
3B3Eh  dd 03                                           ? |..|

; --- [UKLAR] 3B40h-3B4Fh  (fysisk FBB40h-FBB4Fh, 16 B)  nået R=0 P=7  MOV=13% CTRL=0% DB=4% 1B=48% sjelden=9% FF=2% top=10% dist=71% ascii=38% memMOV=67% avgL=2.1 R=0% n=23 [statistik over 3B30h-3B5Fh] ---
3B40h  0a c0 75 1f 9c                                  ? |..u..|
3B45h  fa                   FBB4h:0005h    P ? CLI
3B46h  c6 06 6d 4b 00       FBB4h:0006h    P ? MOV BYTE [4B6D], 00
3B4Bh  33 c9                FBB4h:000Bh    P ? XOR CX, CX
3B4Dh  87 0e 37 4b          FBB4h:000Dh    P ? XCHG WORD [4B37], CX

; --- [KODE] 3B50h-3B9Fh  (fysisk FBB50h-FBB9Fh, 80 B)  nået R=0 P=33  MOV=35% CTRL=0% DB=0% 1B=24% sjelden=0% FF=0% top=12% dist=67% ascii=31% memMOV=67% avgL=2.9 R=0% n=17 [statistik over 3B40h-3B6Fh] ---
3B51h  bb 00 00             FBB5h:0001h    P MOV BX, 0000
3B54h  87 1e 39 4b          FBB5h:0004h    P XCHG WORD [4B39], BX
3B58h  c7 06 3b 4b 00 00    FBB5h:0008h    P MOV WORD [4B3B], 0000
3B5Eh  9d                   FBB5h:000Eh    P POPF
3B5Fh  0b c9                FBB5h:000Fh    P OR CX, CX
3B61h  75 15                FBB6h:0001h    P JNZ 3B78
3B63h  06                   FBB6h:0003h    P PUSH ES
3B64h  2e a1 02 00          FBB6h:0004h    P MOV AX, [CS:0002]
3B68h  8e c0                FBB6h:0008h    P MOV ES, AX
3B6Ah  26 a1 35 01          FBB6h:000Ah    P MOV AX, [ES:0135]
3B6Eh  07                   FBB6h:000Eh    P POP ES
3B6Fh  3b 06 4f 4b          FBB6h:000Fh    P CMP AX, WORD [4B4F]
3B73h  72 c8                FBB7h:0003h    P JC 3B3D
3B75h  b0 01                FBB7h:0005h    P MOV AL, 01
3B77h  c3                   FBB7h:0007h    P RETN
3B78h  e8 9b 00             FBB7h:0008h    P CALL 3C16
3B7Bh  51                   FBB7h:000Bh    P PUSH CX
3B7Ch  8b 77 04             FBB7h:000Ch    P MOV SI, WORD [BX+04]
3B7Fh  56                   FBB7h:000Fh    P PUSH SI
3B80h  8b 77 06             FBB8h:0000h    P MOV SI, WORD [BX+06]
3B83h  f7 04 00 80          FBB8h:0003h    P TEST WORD [SI], 8000
3B87h  75 05                FBB8h:0007h    P JNZ 3B8E
3B89h  e8 e9 03             FBB8h:0009h    P CALL 3F75
3B8Ch  eb 5f                FBB8h:000Ch    P JMPS 3BED
3B8Eh  8b 7c 04             FBB8h:000Eh    P MOV DI, WORD [SI+04]
3B91h  8b 44 06             FBB9h:0001h    P MOV AX, WORD [SI+06]
3B94h  57                   FBB9h:0004h    P PUSH DI
3B95h  b9 04 00             FBB9h:0005h    P MOV CX, 0004
3B98h  f8                   FBB9h:0008h    P CLC
3B99h  d1 d8                FBB9h:0009h    P RCR AX, 1
3B9Bh  d1 df                FBB9h:000Bh    P RCR DI, 1
3B9Dh  e2 f9                FBB9h:000Dh    P LOOP 3B98
3B9Fh  8e c7                FBB9h:000Fh    P MOV ES, DI

; --- [UKLAR] 3BA0h-3BBFh  (fysisk FBBA0h-FBBBFh, 32 B)  nået R=0 P=10  MOV=17% CTRL=0% DB=0% 1B=17% sjelden=0% FF=0% top=8% dist=71% ascii=40% memMOV=33% avgL=2.7 R=0% n=18 [statistik over 3B90h-3BBFh] ---
3BA1h  5f                   FBBAh:0001h    P ? POP DI
3BA2h  81 e7 0f 00          FBBAh:0002h    P ? AND DI, 000F
3BA6h  26 80 3d 08          FBBAh:0006h    P ? CMP BYTE [ES:DI], 08
3BAAh  75 3e                FBBAh:000Ah    P ? JNZ 3BEA
3BACh  26 80 7d 01 08       FBBAh:000Ch    P ? CMP BYTE [ES:DI+01], 08
3BB1h  75 37                FBBBh:0001h    P ? JNZ 3BEA
3BB3h  26 80 7d 02 03       FBBBh:0003h    P ? CMP BYTE [ES:DI+02], 03
3BB8h  75 30                FBBBh:0008h    P ? JNZ 3BEA
3BBAh  80 3e 51 4b 00       FBBBh:000Ah    P ? CMP BYTE [4B51], 00
3BBFh  74 19                FBBBh:000Fh    P ? JZ 3BDA

; --- [KODE] 3BC0h-3FDFh  (fysisk FBBC0h-FBFDFh, 1056 B)  nået R=0 P=259  MOV=12% CTRL=6% DB=0% 1B=12% sjelden=0% FF=4% top=8% dist=71% ascii=50% memMOV=50% avgL=2.8 R=0% n=17 [statistik over 3BB0h-3BDFh] ---
3BC1h  a0 59 4b             FBBCh:0001h    P MOV AL, [4B59]
3BC4h  26 38 45 03          FBBCh:0004h    P CMP BYTE [ES:DI+03], AL
3BC8h  75 10                FBBCh:0008h    P JNZ 3BDA
3BCAh  53                   FBBCh:000Ah    P PUSH BX
3BCBh  8a d8                FBBCh:000Bh    P MOV BL, AL
3BCDh  32 ff                FBBCh:000Dh    P XOR BH, BH
3BCFh  d1 e3                FBBCh:000Fh    P SHL BX, 1
3BD1h  2e ff 97 1e 26       FBBDh:0001h    P CALL WORD [CS:BX+261E]
3BD6h  5b                   FBBDh:0006h    P POP BX
3BD7h  e9 13 00             FBBDh:0007h    P JMPN 3BED
3BDAh  26 80 7d 03 01       FBBDh:000Ah    P CMP BYTE [ES:DI+03], 01
3BDFh  74 1d                FBBDh:000Fh    P JZ 3BFE
3BE1h  26 80 7d 03 03       FBBEh:0001h    P CMP BYTE [ES:DI+03], 03
3BE6h  b0 03                FBBEh:0006h    P MOV AL, 03
3BE8h  74 e0                FBBEh:0008h    P JZ 3BCA
3BEAh  e8 88 03             FBBEh:000Ah    P CALL 3F75
3BEDh  5b                   FBBEh:000Dh    P POP BX
3BEEh  59                   FBBEh:000Eh    P POP CX
3BEFh  e2 87                FBBEh:000Fh    P LOOP 3B78
3BF1h  80 3e 51 4b ff       FBBFh:0001h    P CMP BYTE [4B51], FF
3BF6h  75 03                FBBFh:0006h    P JNZ 3BFB
3BF8h  e9 42 ff             FBBFh:0008h    P JMPN 3B3D
3BFBh  32 c0                FBBFh:000Bh    P XOR AL, AL
3BFDh  c3                   FBBFh:000Dh    P RETN
3BFEh  e8 83 00             FBBFh:000Eh    P CALL 3C84
3C01h  0a c0                FBC0h:0001h    P OR AL, AL
3C03h  75 e5                FBC0h:0003h    P JNZ 3BEA
3C05h  a0 5a 4b             FBC0h:0005h    P MOV AL, [4B5A]
3C08h  26 38 45 08          FBC0h:0008h    P CMP BYTE [ES:DI+08], AL
3C0Ch  75 dc                FBC0h:000Ch    P JNZ 3BEA
3C0Eh  60                   FBC0h:000Eh    P PUSHA
3C0Fh  e8 ea 07             FBC0h:000Fh    P CALL 43FC
3C12h  61                   FBC1h:0002h    P POPA
3C13h  e9 d4 ff             FBC1h:0003h    P JMPN 3BEA
3C16h  60                   FBC1h:0006h    P PUSHA
3C17h  80 3e 36 4b 00       FBC1h:0007h    P CMP BYTE [4B36], 00
3C1Ch  74 4d                FBC1h:000Ch    P JZ 3C6B
3C1Eh  80 3e 42 4b 04       FBC1h:000Eh    P CMP BYTE [4B42], 04
3C23h  72 46                FBC2h:0003h    P JC 3C6B
3C25h  80 3e 41 4b 04       FBC2h:0005h    P CMP BYTE [4B41], 04
3C2Ah  72 3f                FBC2h:000Ah    P JC 3C6B
3C2Ch  9c                   FBC2h:000Ch    P PUSHF
3C2Dh  fa                   FBC2h:000Dh    P CLI
3C2Eh  8b 36 3d 4b          FBC2h:000Eh    P MOV SI, WORD [4B3D]
3C32h  8b 3e 43 4b          FBC3h:0002h    P MOV DI, WORD [4B43]
3C36h  89 7c 06             FBC3h:0006h    P MOV WORD [SI+06], DI
3C39h  89 36 fc 00          FBC3h:0009h    P MOV WORD [00FC], SI
3C3Dh  c6 06 42 4b 00       FBC3h:000Dh    P MOV BYTE [4B42], 00
3C42h  c7 06 3d 4b 00 00    FBC4h:0002h    P MOV WORD [4B3D], 0000
3C48h  c7 06 3f 4b 00 00    FBC4h:0008h    P MOV WORD [4B3F], 0000
3C4Eh  c6 06 41 4b 00       FBC4h:000Eh    P MOV BYTE [4B41], 00
3C53h  c7 06 43 4b 00 00    FBC5h:0003h    P MOV WORD [4B43], 0000
3C59h  c7 06 45 4b 00 00    FBC5h:0009h    P MOV WORD [4B45], 0000
3C5Fh  c6 06 36 4b 00       FBC5h:000Fh    P MOV BYTE [4B36], 00
3C64h  9d                   FBC6h:0004h    P POPF
3C65h  b8 10 00             FBC6h:0005h    P MOV AX, 0010
3C68h  e8 7e fe             FBC6h:0008h    P CALL 3AE9
3C6Bh  61                   FBC6h:000Bh    P POPA
3C6Ch  c3                   FBC6h:000Ch    P RETN
3C6Dh  06 60 b8 00 3a 8e c0 bf 6e 4b 8b f3 83 c6 0e b9 ? |.`..:...nK......|
3C7Dh  06 00 f3 a4 61 07 c3                            ? |....a..|
3C84h  57                   FBC8h:0004h    P PUSH DI
3C85h  56                   FBC8h:0005h    P PUSH SI
3C86h  be 6e 4b             FBC8h:0006h    P MOV SI, 4B6E
3C89h  8b fb                FBC8h:0009h    P MOV DI, BX
3C8Bh  83 c7 0e             FBC8h:000Bh    P ADD DI, +0E
3C8Eh  b9 06 00             FBC8h:000Eh    P MOV CX, 0006
3C91h  8a 05                FBC9h:0001h    P MOV AL, BYTE [DI]
3C93h  38 04                FBC9h:0003h    P CMP BYTE [SI], AL
3C95h  75 09                FBC9h:0005h    P JNZ 3CA0
3C97h  47                   FBC9h:0007h    P INC DI
3C98h  46                   FBC9h:0008h    P INC SI
3C99h  e2 f6                FBC9h:0009h    P LOOP 3C91
3C9Bh  32 c0                FBC9h:000Bh    P XOR AL, AL
3C9Dh  5e                   FBC9h:000Dh    P POP SI
3C9Eh  5f                   FBC9h:000Eh    P POP DI
3C9Fh  c3                   FBC9h:000Fh    P RETN
3CA0h  b0 01                FBCAh:0000h    P MOV AL, 01
3CA2h  5e                   FBCAh:0002h    P POP SI
3CA3h  5f                   FBCAh:0003h    P POP DI
3CA4h  c3                   FBCAh:0004h    P RETN
3CA5h  8b ec                                           ? |..|
3CA7h  8b 5e 02             FBCAh:0007h    P MOV BX, WORD [BP+02]
3CAAh  e8 c8 02             FBCAh:000Ah    P CALL 3F75
3CADh  c3                   FBCAh:000Dh    P RETN
3CAEh  a0 5a 4b 26 38 45 08 75 57 26 8a 45 11 a2 5c 4b ? |.ZK&8E.uW&.E..\K|
3CBEh  26 8a 45 12 a2 9c 4b 57 8b f7 83 c6 09 b9 08 00 ? |&.E...KW........|
3CCEh  bf 5d 4b 06 b8 00 3a 8e c0 1f f3 a4 1e 07 b8 00 ? |.]K...:.........|
3CDEh  3a 8e d8 5f 26 8a 45 04 a2 66 4b 8b ec 8b 5e 02 ? |:.._&.E..fK...^.|
3CEEh  e8 7c ff c6 06 69 4b 00 c6 06 68 4b 00          ? |.|...iK...hK.|
3CFBh  e8 fe 06             FBCFh:000Bh    P CALL 43FC
3CFEh  8b ec                FBCFh:000Eh    P MOV BP, SP
3D00h  8b 5e 02             FBD0h:0000h    P MOV BX, WORD [BP+02]
3D03h  e8 6f 02             FBD0h:0003h    P CALL 3F75
3D06h  32 c0                FBD0h:0006h    P XOR AL, AL
3D08h  c6 06 51 4b 00       FBD0h:0008h    P MOV BYTE [4B51], 00
3D0Dh  c3                   FBD0h:000Dh    P RETN
3D0Eh  a0 5b 4b 26 38 45 08 74 0b 8b ec 8b 5e 02 e8 56 ? |.[K&8E.t....^..V|
3D1Eh  02 b0 01 c3 b8 00 30 e8 16 db b8 4d 11 b9 ff ff ? |......0....M....|
3D2Eh  e8 28 dc b0 02 c3 8b ec 8b 5e 02 e8 48 ff 0a c0 ? |.(.......^..H...|
3D3Eh  75 0e a0 68 4b 26 3a 45 04 75 05 32 c0 e9 0b 00 ? |u..hK&:E.u.2....|
3D4Eh  8b ec 8b 5e 02 e8 1f 02 b0 01 c3 8b ec 8b 5e 02 ? |...^..........^.|
3D5Eh  e8 14 02 b0 00 c6 06 51 4b 00 c3 8b ec 8b 5e 02 ? |.......QK.....^.|
3D6Eh  e8 13 ff 0a c0 75 6d 26 80 7d 01 08 75 66 26 80 ? |.....um&.}..uf&.|
3D7Eh  3d 08 75 60 26 80 7d 02 03 75 59 26 8a 45 04 38 ? |=.u`&.}..uY&.E.8|
3D8Eh  06 69 4b 75 48 a0 bf 4b 26 3a 45 0b 75 36 26 8a ? |.iKuH..K&:E.u6&.|
3D9Eh  45 06 3c 07 75 2e c6 06 c0 4b ff fe 06 69 4b 80 ? |E.<.u....K...iK.|
3DAEh  26 69 4b 01 c6 06 51 4b 00 8c 06 47 4b          ? |&iK...QK...GK|
3DBBh  89 3e 49 4b          FBDBh:000Bh    P MOV WORD [4B49], DI
3DBFh  06                   FBDBh:000Fh    P PUSH ES
3DC0h  57                   FBDCh:0000h    P PUSH DI
3DC1h  e8 6e 06             FBDCh:0001h    P CALL 4432
3DC4h  5f                   FBDCh:0004h    P POP DI
3DC5h  07                   FBDCh:0005h    P POP ES
3DC6h  8b ec                FBDCh:0006h    P MOV BP, SP
3DC8h  8b 5e 02             FBDCh:0008h    P MOV BX, WORD [BP+02]
3DCBh  89 1e 4b 4b          FBDCh:000Bh    P MOV WORD [4B4B], BX
3DCFh  32 c0                FBDCh:000Fh    P XOR AL, AL
3DD1h  c3                   FBDDh:0001h    P RETN
3DD2h  fe 06 69 4b 80 26 69 4b 01 06 57 e8 52 06 5f 07 ? |..iK.&iK..W.R._.|
3DE2h  8b ec 8b 5e 02 e8 8b 01 b0 01 c3                ? |...^.......|
3DEDh  c7 06 06 01 00 00    FBDEh:000Dh    P MOV WORD [0106], 0000
3DF3h  c7 06 08 01 00 00    FBDFh:0003h    P MOV WORD [0108], 0000
3DF9h  c7 06 0a 01 00 00    FBDFh:0009h    P MOV WORD [010A], 0000
3DFFh  b8 16 01             FBDFh:000Fh    P MOV AX, 0116
3E02h  a3 0c 01             FBE0h:0002h    P MOV [010C], AX
3E05h  c7 06 14 01 00 00    FBE0h:0005h    P MOV WORD [0114], 0000
3E0Bh  c7 06 16 01 00 80    FBE0h:000Bh    P MOV WORD [0116], 8000
3E11h  c7 06 18 01 00 00    FBE1h:0001h    P MOV WORD [0118], 0000
3E17h  bf 00 4b             FBE1h:0007h    P MOV DI, 4B00
3E1Ah  c7 05 00 00          FBE1h:000Ah    P MOV WORD [DI], 0000
3E1Eh  c7 45 02 02 00       FBE1h:000Eh    P MOV WORD [DI+02], 0002
3E23h  c7 45 04 0a 4b       FBE2h:0003h    P MOV WORD [DI+04], 4B0A
3E28h  c7 45 06 04 0a       FBE2h:0008h    P MOV WORD [DI+06], 0A04
3E2Dh  c7 45 08 00 66       FBE2h:000Dh    P MOV WORD [DI+08], 6600
3E32h  c7 45 0a 00 00       FBE3h:0002h    P MOV WORD [DI+0A], 0000
3E37h  b8 01 00             FBE3h:0007h    P MOV AX, 0001
3E3Ah  89 45 0c             FBE3h:000Ah    P MOV WORD [DI+0C], AX
3E3Dh  b8 16 4b             FBE3h:000Dh    P MOV AX, 4B16
3E40h  89 45 0e             FBE4h:0000h    P MOV WORD [DI+0E], AX
3E43h  c7 45 16 00 00       FBE4h:0003h    P MOV WORD [DI+16], 0000
3E48h  b8 03 00             FBE4h:0008h    P MOV AX, 0003
3E4Bh  89 45 18             FBE4h:000Bh    P MOV WORD [DI+18], AX
3E4Eh  c7 45 1a 24 4b       FBE4h:000Eh    P MOV WORD [DI+1A], 4B24
3E53h  c7 45 1c 06 00       FBE5h:0003h    P MOV WORD [DI+1C], 0006
3E58h  c7 45 1e 03 00       FBE5h:0008h    P MOV WORD [DI+1E], 0003
3E5Dh  c7 45 20 00 00       FBE5h:000Dh    P MOV WORD [DI+20], 0000
3E62h  c7 45 22 00 00       FBE6h:0002h    P MOV WORD [DI+22], 0000
3E67h  c7 45 24 00 00       FBE6h:0007h    P MOV WORD [DI+24], 0000
3E6Ch  c7 45 26 02 80       FBE6h:000Ch    P MOV WORD [DI+26], 8002
3E71h  c7 45 28 0a 4b       FBE7h:0001h    P MOV WORD [DI+28], 4B0A
3E76h  c7 45 2a 04 0a       FBE7h:0006h    P MOV WORD [DI+2A], 0A04
3E7Bh  c7 45 2c 00 26       FBE7h:000Bh    P MOV WORD [DI+2C], 2600
3E80h  c7 06 f6 00 00 00    FBE8h:0000h    P MOV WORD [00F6], 0000
3E86h  c7 06 f8 00 00 00    FBE8h:0006h    P MOV WORD [00F8], 0000
3E8Ch  c7 06 fa 00 00 4b    FBE8h:000Ch    P MOV WORD [00FA], 4B00
3E92h  c7 06 fc 00 80 05    FBE9h:0002h    P MOV WORD [00FC], 0580
3E98h  c7 06 fe 00 00 00    FBE9h:0008h    P MOV WORD [00FE], 0000
3E9Eh  c7 06 00 01 00 00    FBE9h:000Eh    P MOV WORD [0100], 0000
3EA4h  c7 06 02 01 00 00    FBEAh:0004h    P MOV WORD [0102], 0000
3EAAh  c7 06 04 01 00 00    FBEAh:000Ah    P MOV WORD [0104], 0000
3EB0h  b9 10 00             FBEBh:0000h    P MOV CX, 0010
3EB3h  bb 00 00             FBEBh:0003h    P MOV BX, 0000
3EB6h  bf 80 05             FBEBh:0006h    P MOV DI, 0580
3EB9h  be e0 06             FBEBh:0009h    P MOV SI, 06E0
3EBCh  c7 05 00 00          FBEBh:000Ch    P MOV WORD [DI], 0000
3EC0h  c7 45 02 00 00       FBECh:0000h    P MOV WORD [DI+02], 0000
3EC5h  8b c7                FBECh:0005h    P MOV AX, DI
3EC7h  05 16 00             FBECh:0007h    P ADD AX, 0016
3ECAh  89 45 04             FBECh:000Ah    P MOV WORD [DI+04], AX
3ECDh  c7 45 06 ff ff       FBECh:000Dh    P MOV WORD [DI+06], FFFF
3ED2h  c7 45 14 00 00       FBEDh:0002h    P MOV WORD [DI+14], 0000
3ED7h  83 c7 16             FBEDh:0007h    P ADD DI, +16
3EDAh  e2 e0                FBEDh:000Ah    P LOOP 3EBC
3EDCh  83 ef 16             FBEDh:000Ch    P SUB DI, +16
3EDFh  c7 45 04 00 00       FBEDh:000Fh    P MOV WORD [DI+04], 0000
3EE4h  c7 45 02 00 80       FBEEh:0004h    P MOV WORD [DI+02], 8000
3EE9h  bf 80 05             FBEEh:0009h    P MOV DI, 0580
3EECh  c7 45 06 e0 06       FBEEh:000Ch    P MOV WORD [DI+06], 06E0
3EF1h  b9 10 00             FBEFh:0001h    P MOV CX, 0010
3EF4h  bf e0 06             FBEFh:0004h    P MOV DI, 06E0
3EF7h  c7 05 00 00          FBEFh:0007h    P MOV WORD [DI], 0000
3EFBh  8b c7                FBEFh:000Bh    P MOV AX, DI
3EFDh  05 0a 00             FBEFh:000Dh    P ADD AX, 000A
3F00h  89 45 02             FBF0h:0000h    P MOV WORD [DI+02], AX
3F03h  b8 38 04             FBF0h:0003h    P MOV AX, 0438
3F06h  89 45 08             FBF0h:0006h    P MOV WORD [DI+08], AX
3F09h  83 c7 0a             FBF0h:0009h    P ADD DI, +0A
3F0Ch  e2 e9                FBF0h:000Ch    P LOOP 3EF7
3F0Eh  83 ef 0a             FBF0h:000Eh    P SUB DI, +0A
3F11h  c7 45 02 00 00       FBF1h:0001h    P MOV WORD [DI+02], 0000
3F16h  05 00 80             FBF1h:0006h    P ADD AX, 8000
3F19h  89 45 08             FBF1h:0009h    P MOV WORD [DI+08], AX
3F1Ch  c3                   FBF1h:000Ch    P RETN
3F1Dh  80 3e 36 4b 00       FBF1h:000Dh    P CMP BYTE [4B36], 00
3F22h  74 4d                FBF2h:0002h    P JZ 3F71
3F24h  80 3e 42 4b 00       FBF2h:0004h    P CMP BYTE [4B42], 00
3F29h  74 46                FBF2h:0009h    P JZ 3F71
3F2Bh  80 3e 41 4b 00       FBF2h:000Bh    P CMP BYTE [4B41], 00
3F30h  74 3f                FBF3h:0000h    P JZ 3F71
3F32h  9c                   FBF3h:0002h    P PUSHF
3F33h  fa                   FBF3h:0003h    P CLI
3F34h  8b 36 3d 4b          FBF3h:0004h    P MOV SI, WORD [4B3D]
3F38h  8b 3e 43 4b          FBF3h:0008h    P MOV DI, WORD [4B43]
3F3Ch  89 7c 06             FBF3h:000Ch    P MOV WORD [SI+06], DI
3F3Fh  89 36 fc 00          FBF3h:000Fh    P MOV WORD [00FC], SI
3F43h  c6 06 42 4b 00       FBF4h:0003h    P MOV BYTE [4B42], 00
3F48h  c7 06 3d 4b 00 00    FBF4h:0008h    P MOV WORD [4B3D], 0000
3F4Eh  c7 06 3f 4b 00 00    FBF4h:000Eh    P MOV WORD [4B3F], 0000
3F54h  c6 06 41 4b 00       FBF5h:0004h    P MOV BYTE [4B41], 00
3F59h  c7 06 43 4b 00 00    FBF5h:0009h    P MOV WORD [4B43], 0000
3F5Fh  c7 06 45 4b 00 00    FBF5h:000Fh    P MOV WORD [4B45], 0000
3F65h  c6 06 36 4b 00       FBF6h:0005h    P MOV BYTE [4B36], 00
3F6Ah  9d                   FBF6h:000Ah    P POPF
3F6Bh  b8 10 00             FBF6h:000Bh    P MOV AX, 0010
3F6Eh  e8 78 fb             FBF6h:000Eh    P CALL 3AE9
3F71h  e8 92 03             FBF7h:0001h    P CALL 4306
3F74h  c3                   FBF7h:0004h    P RETN
3F75h  1e                   FBF7h:0005h    P PUSH DS
3F76h  53                   FBF7h:0006h    P PUSH BX
3F77h  cd 29                FBF7h:0007h    P INT 29
3F79h  5b                   FBF7h:0009h    P POP BX
3F7Ah  1f                   FBF7h:000Ah    P POP DS
3F7Bh  c3                   FBF7h:000Bh    P RETN
3F7Ch  bb 1e 01             FBF7h:000Ch    P MOV BX, 011E
3F7Fh  bf 16 01             FBF7h:000Fh    P MOV DI, 0116
3F82h  e8 35 01             FBF8h:0002h    P CALL 40BA
3F85h  bb 80 07             FBF8h:0005h    P MOV BX, 0780
3F88h  b9 10 00             FBF8h:0008h    P MOV CX, 0010
3F8Bh  bf e0 06             FBF8h:000Bh    P MOV DI, 06E0
3F8Eh  51                   FBF8h:000Eh    P PUSH CX
3F8Fh  e8 28 01             FBF8h:000Fh    P CALL 40BA
3F92h  59                   FBF9h:0002h    P POP CX
3F93h  83 c7 0a             FBF9h:0003h    P ADD DI, +0A
3F96h  81 c3 38 04          FBF9h:0006h    P ADD BX, 0438
3F9Ah  e2 f2                FBF9h:000Ah    P LOOP 3F8E
3F9Ch  b8 00 30             FBF9h:000Ch    P MOV AX, 3000
3F9Fh  8e c0                FBF9h:000Fh    P MOV ES, AX
3FA1h  bf f6 ff             FBFAh:0001h    P MOV DI, FFF6
3FA4h  26 c7 05 00 00       FBFAh:0004h    P MOV WORD [ES:DI], 0000
3FA9h  b8 00 30             FBFAh:0009h    P MOV AX, 3000
3FACh  bb e0 ff             FBFAh:000Ch    P MOV BX, FFE0
3FAFh  b1 04                FBFAh:000Fh    P MOV CL, 04
3FB1h  d3 c0                FBFBh:0001h    P ROL AX, CL
3FB3h  8a e8                FBFBh:0003h    P MOV CH, AL
3FB5h  24 f0                FBFBh:0005h    P AND AL, F0
3FB7h  03 c3                FBFBh:0007h    P ADD AX, BX
3FB9h  80 d5 00             FBFBh:0009h    P ADC CH, 00
3FBCh  80 e5 0f             FBFBh:000Ch    P AND CH, 0F
3FBFh  86 e9                FBFBh:000Fh    P XCHG CL, CH
3FC1h  32 ed                FBFCh:0001h    P XOR CH, CH
3FC3h  26 89 45 06          FBFCh:0003h    P MOV WORD [ES:DI+06], AX
3FC7h  26 89 4d 08          FBFCh:0007h    P MOV WORD [ES:DI+08], CX
3FCBh  1e                   FBFCh:000Bh    P PUSH DS
3FCCh  b8 00 f0             FBFCh:000Ch    P MOV AX, F000
3FCFh  8e d8                FBFCh:000Fh    P MOV DS, AX
3FD1h  b8 00 3a             FBFDh:0001h    P MOV AX, 3A00
3FD4h  8e c0                FBFDh:0004h    P MOV ES, AX
3FD6h  bf 2e 4b             FBFDh:0006h    P MOV DI, 4B2E
3FD9h  be 00 60             FBFDh:0009h    P MOV SI, 6000
3FDCh  b9 04 00             FBFDh:000Ch    P MOV CX, 0004
3FDFh  8c d8                FBFDh:000Fh    P MOV AX, DS

; --- [UKLAR] 3FE0h-400Fh  (fysisk FBFE0h-FC00Fh, 48 B)  nået R=0 P=20  MOV=89% CTRL=0% DB=0% 1B=6% sjelden=0% FF=0% top=12% dist=54% ascii=21% memMOV=19% avgL=2.7 R=0% n=18 [statistik over 3FD0h-3FFFh] ---
3FE1h  1f                   FBFEh:0001h    P ? POP DS
3FE2h  8e c0                FBFEh:0002h    P ? MOV ES, AX
3FE4h  bf 00 60             FBFEh:0004h    P ? MOV DI, 6000
3FE7h  26 c7 05 01 00       FBFEh:0007h    P ? MOV WORD [ES:DI], 0001
3FECh  b8 f6 00             FBFEh:000Ch    P ? MOV AX, 00F6
3FEFh  26 89 45 02          FBFEh:000Fh    P ? MOV WORD [ES:DI+02], AX
3FF3h  8c d8                FBFFh:0003h    P ? MOV AX, DS
3FF5h  b1 04                FBFFh:0005h    P ? MOV CL, 04
3FF7h  d3 e0                FBFFh:0007h    P ? SHL AX, CL
3FF9h  26 89 45 04          FBFFh:0009h    P ? MOV WORD [ES:DI+04], AX
3FFDh  8c d8                FBFFh:000Dh    P ? MOV AX, DS
3FFFh  b1 0c                FBFFh:000Fh    P ? MOV CL, 0C
4001h  d3 e8                FC00h:0001h    P ? SHR AX, CL
4003h  26 89 45 06          FC00h:0003h    P ? MOV WORD [ES:DI+06], AX
4007h  b8 00 30             FC00h:0007h    P ? MOV AX, 3000
400Ah  8e c0                FC00h:000Ah    P ? MOV ES, AX
400Ch  bf e0 ff             FC00h:000Ch    P ? MOV DI, FFE0
400Fh  26 c7 05 01 00       FC00h:000Fh    P ? MOV WORD [ES:DI], 0001

; --- [KODE] 4010h-411Fh  (fysisk FC010h-FC11Fh, 272 B)  nået R=0 P=101  MOV=76% CTRL=0% DB=0% 1B=6% sjelden=0% FF=2% top=10% dist=52% ascii=21% memMOV=38% avgL=2.8 R=0% n=17 [statistik over 4000h-402Fh] ---
4014h  b8 f6 00             FC01h:0004h    P MOV AX, 00F6
4017h  26 89 45 02          FC01h:0007h    P MOV WORD [ES:DI+02], AX
401Bh  8c d8                FC01h:000Bh    P MOV AX, DS
401Dh  b1 04                FC01h:000Dh    P MOV CL, 04
401Fh  d3 e0                FC01h:000Fh    P SHL AX, CL
4021h  26 89 45 04          FC02h:0001h    P MOV WORD [ES:DI+04], AX
4025h  8c d8                FC02h:0005h    P MOV AX, DS
4027h  b1 0c                FC02h:0007h    P MOV CL, 0C
4029h  d3 e8                FC02h:0009h    P SHR AX, CL
402Bh  26 89 45 06          FC02h:000Bh    P MOV WORD [ES:DI+06], AX
402Fh  fa                   FC02h:000Fh    P CLI
4030h  33 c0                FC03h:0000h    P XOR AX, AX
4032h  8e c0                FC03h:0002h    P MOV ES, AX
4034h  b8 f2 2b             FC03h:0004h    P MOV AX, 2BF2
4037h  bf 94 00             FC03h:0007h    P MOV DI, 0094
403Ah  ab                   FC03h:000Ah    P STOSW
403Bh  8c c8                FC03h:000Bh    P MOV AX, CS
403Dh  ab                   FC03h:000Dh    P STOSW
403Eh  b8 49 2d             FC03h:000Eh    P MOV AX, 2D49
4041h  bf a4 00             FC04h:0001h    P MOV DI, 00A4
4044h  ab                   FC04h:0004h    P STOSW
4045h  8c c8                FC04h:0005h    P MOV AX, CS
4047h  ab                   FC04h:0007h    P STOSW
4048h  ba 02 00             FC04h:0008h    P MOV DX, 0002
404Bh  b0 cf                FC04h:000Bh    P MOV AL, CF
404Dh  ee                   FC04h:000Dh    P OUT DX, AL
404Eh  fb                   FC04h:000Eh    P STI
404Fh  8c d8                FC04h:000Fh    P MOV AX, DS
4051h  8e c0                FC05h:0001h    P MOV ES, AX
4053h  ba 00 01             FC05h:0003h    P MOV DX, 0100
4056h  ec                   FC05h:0006h    P IN AL, DX
4057h  e8 89 02             FC05h:0007h    P CALL 42E3
405Ah  c7 06 f6 00 00 00    FC05h:000Ah    P MOV WORD [00F6], 0000
4060h  8c d8                FC06h:0000h    P MOV AX, DS
4062h  8e c0                FC06h:0002h    P MOV ES, AX
4064h  bf 10 4b             FC06h:0004h    P MOV DI, 4B10
4067h  e8 6d 00             FC06h:0007h    P CALL 40D7
406Ah  b8 00 01             FC06h:000Ah    P MOV AX, 0100
406Dh  e8 79 fa             FC06h:000Dh    P CALL 3AE9
4070h  e8 70 02             FC07h:0000h    P CALL 42E3
4073h  be 00 4b             FC07h:0003h    P MOV SI, 4B00
4076h  81 3c 00 a0          FC07h:0006h    P CMP WORD [SI], A000
407Ah  74 03                FC07h:000Ah    P JZ 407F
407Ch  e9 29 00             FC07h:000Ch    P JMPN 40A8
407Fh  be 16 4b             FC07h:000Fh    P MOV SI, 4B16
4082h  81 3c 00 a0          FC08h:0002h    P CMP WORD [SI], A000
4086h  74 03                FC08h:0006h    P JZ 408B
4088h  e9 1d 00             FC08h:0008h    P JMPN 40A8
408Bh  fa                   FC08h:000Bh    P CLI
408Ch  33 c0                FC08h:000Ch    P XOR AX, AX
408Eh  8e c0                FC08h:000Eh    P MOV ES, AX
4090h  b8 2a 2c             FC09h:0000h    P MOV AX, 2C2A
4093h  bf 94 00             FC09h:0003h    P MOV DI, 0094
4096h  ab                   FC09h:0006h    P STOSW
4097h  8c c8                FC09h:0007h    P MOV AX, CS
4099h  ab                   FC09h:0009h    P STOSW
409Ah  8c d8                FC09h:000Ah    P MOV AX, DS
409Ch  8e c0                FC09h:000Ch    P MOV ES, AX
409Eh  fb                   FC09h:000Eh    P STI
409Fh  c7 06 fa 00 06 01    FC09h:000Fh    P MOV WORD [00FA], 0106
40A5h  32 c0                FC0Ah:0005h    P XOR AL, AL
40A7h  c3                   FC0Ah:0007h    P RETN
40A8h  b8 00 30             FC0Ah:0008h    P MOV AX, 3000
40ABh  e8 90 d7             FC0Ah:000Bh    P CALL 183E
40AEh  b8 09 12             FC0Ah:000Eh    P MOV AX, 1209
40B1h  b9 ff ff             FC0Bh:0001h    P MOV CX, FFFF
40B4h  e8 a2 d8             FC0Bh:0004h    P CALL 1959
40B7h  b0 01                FC0Bh:0007h    P MOV AL, 01
40B9h  c3                   FC0Bh:0009h    P RETN
40BAh  8c d8                FC0Bh:000Ah    P MOV AX, DS
40BCh  b1 04                FC0Bh:000Ch    P MOV CL, 04
40BEh  d3 c0                FC0Bh:000Eh    P ROL AX, CL
40C0h  8a e8                FC0Ch:0000h    P MOV CH, AL
40C2h  24 f0                FC0Ch:0002h    P AND AL, F0
40C4h  03 c3                FC0Ch:0004h    P ADD AX, BX
40C6h  80 d5 00             FC0Ch:0006h    P ADC CH, 00
40C9h  80 e5 0f             FC0Ch:0009h    P AND CH, 0F
40CCh  86 e9                FC0Ch:000Ch    P XCHG CL, CH
40CEh  32 ed                FC0Ch:000Eh    P XOR CH, CH
40D0h  89 45 04             FC0Dh:0000h    P MOV WORD [DI+04], AX
40D3h  89 4d 06             FC0Dh:0003h    P MOV WORD [DI+06], CX
40D6h  c3                   FC0Dh:0006h    P RETN
40D7h  be 52 4b             FC0Dh:0007h    P MOV SI, 4B52
40DAh  8b 44 04             FC0Dh:000Ah    P MOV AX, WORD [SI+04]
40DDh  8b 14                FC0Dh:000Dh    P MOV DX, WORD [SI]
40DFh  d1 e2                FC0Dh:000Fh    P SHL DX, 1
40E1h  f8                   FC0Eh:0001h    P CLC
40E2h  d1 d0                FC0Eh:0002h    P RCL AX, 1
40E4h  73 01                FC0Eh:0004h    P JNC 40E7
40E6h  42                   FC0Eh:0006h    P INC DX
40E7h  be c2 4b             FC0Eh:0007h    P MOV SI, 4BC2
40EAh  03 04                FC0Eh:000Ah    P ADD AX, WORD [SI]
40ECh  89 05                FC0Eh:000Ch    P MOV WORD [DI], AX
40EEh  13 54 02             FC0Eh:000Eh    P ADC DX, WORD [SI+02]
40F1h  89 55 02             FC0Fh:0001h    P MOV WORD [DI+02], DX
40F4h  b8 00 00             FC0Fh:0004h    P MOV AX, 0000
40F7h  13 44 04             FC0Fh:0007h    P ADC AX, WORD [SI+04]
40FAh  89 45 04             FC0Fh:000Ah    P MOV WORD [DI+04], AX
40FDh  8c d8                FC0Fh:000Dh    P MOV AX, DS
40FFh  8e c0                FC0Fh:000Fh    P MOV ES, AX
4101h  c3                   FC10h:0001h    P RETN
4102h  fa 60 1e b8 00 3a 8e d8 80 3e bc 4b 02 74 09 b8 ? |.`...:...>.K.t..|
4112h  70 07 23 06 f8 00 75 fa a1 f6 00 25 00 f0       ? |p.#...u....%..|

; --- [UKLAR] 4120h-413Fh  (fysisk FC120h-FC13Fh, 32 B)  intet nået  MOV=43% CTRL=5% DB=0% 1B=38% sjelden=0% FF=2% top=17% dist=71% ascii=21% memMOV=33% avgL=2.2 R=0% n=21 [statistik over 4110h-413Fh] ---
4120h  a3 f8 00 c6 06 bc 4b 01 ba 00 01 ec b0 20 e6 00 ? |......K...... ..|
4130h  ba 22 ff b8 00 80 ef 1f 61 cf fa 60 1e b8 00 3a ? |."......a..`...:|

; --- [KODE] 4140h-415Fh  (fysisk FC140h-FC15Fh, 32 B)  intet nået  MOV=35% CTRL=5% DB=0% 1B=35% sjelden=0% FF=2% top=19% dist=73% ascii=19% memMOV=43% avgL=2.6 R=0% n=20 [statistik over 4130h-415Fh] ---
4140h  8e d8 83 3e f8 00 00 75 f9 a1 f6 00 25 00 f0 a3 ? |...>...u....%...|
4150h  f8 00 f7 06 f8 00 00 a0 74 05 c6 06 bc 4b 01 f7 ? |........t....K..|

; --- [UKLAR] 4160h-417Fh  (fysisk FC160h-FC17Fh, 32 B)  intet nået  MOV=15% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=25% dist=56% ascii=19% memMOV=100% avgL=3.8 R=0% n=13 [statistik over 4150h-417Fh] ---
4160h  06 f8 00 00 50 75 09 81 0e f8 00 00 00 e9 d6 00 ? |....Pu..........|
4170h  8b 1e fc 00 83 fb 00 74 6a f7 07 00 40 75 56 81 ? |.......tj...@uV.|

; --- [KODE] 4180h-41EFh  (fysisk FC180h-FC1EFh, 112 B)  intet nået  MOV=33% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=10% dist=62% ascii=46% memMOV=100% avgL=3.3 R=0% n=15 [statistik over 4170h-419Fh] ---
4180h  3f 00 a0 75 31 ff 06 37 4b 83 3e 39 4b 00 75 0a ? |?..u1..7K.>9K.u.|
4190h  89 1e 39 4b 89 1e 3b 4b eb 0b 8b 36 3b 4b 89 5c ? |..9K..;K...6;K.\|
41A0h  04 89 1e 3b 4b f7 47 02 00 80 74 05 bb 00 00 eb ? |...;K.G...t.....|
41B0h  24 8b 5f 04 eb c3 8b 77 04 8b 47 02 1e 53 c7 07 ? |$._....w..G..S..|
41C0h  ff 00 cd 29 83 c4 04 a9 00 80 74 05 bb 00 00 eb ? |...)......t.....|
41D0h  04 8b de eb a4 89 1e fc 00 c6 06 bd 4b 01 c6 06 ? |............K...|
41E0h  6d 4b ff f7 06 f8 00 00 10 75 09 81 0e f8 00 00 ? |mK.......u......|

; --- [UKLAR] 41F0h-41FFh  (fysisk FC1F0h-FC1FFh, 16 B)  intet nået  MOV=18% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=21% dist=52% ascii=42% memMOV=100% avgL=4.1 R=0% n=11 [statistik over 41E0h-420Fh] ---
41F0h  00 e9 52 00 80 3e 42 4b 00 74 40 80 3e 41 4b 00 ? |..R..>BK.t@.>AK.|

; --- [KODE] 4200h-473Fh  (fysisk FC200h-FC73Fh, 1344 B)  nået R=0 P=431  MOV=50% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=17% dist=52% ascii=48% memMOV=100% avgL=4.1 R=0% n=12 [statistik over 41F0h-421Fh] ---
4200h  74 39 81 0e f8 00 10 00 8b 36 3d 4b 8b 3e 43 4b ? |t9.......6=K.>CK|
4210h  89 7c 06 89 36 fc 00 c6 06 42 4b 00 c7 06 3d 4b ? |.|..6....BK...=K|
4220h  00 00 c7 06 3f 4b 00 00 c6 06 41 4b 00 c7 06 43 ? |....?K....AK...C|
4230h  4b 00 00 c7 06 45 4b 00 00 eb 0b 81 0e f8 00 00 ? |K....EK.........|
4240h  00 c6 06 36 4b ff ba 00 01 ec b0 20 e6 00 ba 22 ? |...6K...... ..."|
4250h  ff b8 00 80 ef 1f 61 cf cf fa 60 8b ec 1e c5 5e ? |......a...`....^|
4260h  16 8b 7f 06 83 ff ff 74 44 80 3e 41 4b 00 75 06 ? |.......tD.>AK.u.|
4270h  89 3e 43 4b eb 0c 8b 36 45 4b 81 64 08 ff 7f 89 ? |.>CK...6EK.d....|
4280h  7c 02 fe 06 41 4b f7 45 08 00 80 75 13 f7 05 00 ? ||...AK.E...u....|
4290h  80 75 0d fe 06 41 4b c7 05 00 00 8b 7d 02 eb e6 ? |.u...AK.....}...|
42A0h  c7 05 00 00 81 4d 08 00 80 89 3e 45 4b fe 06 42 ? |.....M....>EK..B|
42B0h  4b c7 07 00 00 c7 47 02 00 80 c7 47 06 ff ff 80 ? |K.....G....G....|
42C0h  3e 42 4b 01 75 0a                               ? |>BK.u.|
42C6h  89 1e 3d 4b          FC2Ch:0006h    P MOV WORD [4B3D], BX
42CAh  89 1e 3f 4b          FC2Ch:000Ah    P MOV WORD [4B3F], BX
42CEh  eb 10                FC2Ch:000Eh    P JMPS 42E0
42D0h  8b 36 3f 4b c7 44 02 00 00 89 5c 04 89 1e 3f 4b ? |.6?K.D....\...?K|
42E0h  1f                   FC2Eh:0000h    P POP DS
42E1h  61                   FC2Eh:0001h    P POPA
42E2h  cf                   FC2Eh:0002h    P IRET
42E3h  c7 06 4d 4b ff 0f    FC2Eh:0003h    P MOV WORD [4B4D], 0FFF
42E9h  fa                   FC2Eh:0009h    P CLI
42EAh  80 3e bc 4b 01       FC2Eh:000Ah    P CMP BYTE [4BBC], 01
42EFh  74 09                FC2Eh:000Fh    P JZ 42FA
42F1h  fb                   FC2Fh:0001h    P STI
42F2h  ff 0e 4d 4b          FC2Fh:0002h    P DEC WORD [4B4D]
42F6h  74 0b                FC2Fh:0006h    P JZ 4303
42F8h  eb ef                FC2Fh:0008h    P JMPS 42E9
42FAh  32 c0                FC2Fh:000Ah    P XOR AL, AL
42FCh  c6 06 bc 4b 00       FC2Fh:000Ch    P MOV BYTE [4BBC], 00
4301h  fb                   FC30h:0001h    P STI
4302h  c3                   FC30h:0002h    P RETN
4303h  b0 01                FC30h:0003h    P MOV AL, 01
4305h  c3                   FC30h:0005h    P RETN
4306h  c7 06 4d 4b ff 0f    FC30h:0006h    P MOV WORD [4B4D], 0FFF
430Ch  fa                   FC30h:000Ch    P CLI
430Dh  80 3e bd 4b 01       FC30h:000Dh    P CMP BYTE [4BBD], 01
4312h  7d 09                FC31h:0002h    P JGE 431D
4314h  fb                   FC31h:0004h    P STI
4315h  ff 0e 4d 4b          FC31h:0005h    P DEC WORD [4B4D]
4319h  74 06                FC31h:0009h    P JZ 4321
431Bh  eb ef                FC31h:000Bh    P JMPS 430C
431Dh  32 c0                FC31h:000Dh    P XOR AL, AL
431Fh  fb                   FC31h:000Fh    P STI
4320h  c3                   FC32h:0000h    P RETN
4321h  b0 01                FC32h:0001h    P MOV AL, 01
4323h  c3                   FC32h:0003h    P RETN
4324h  32 e4                FC32h:0004h    P XOR AH, AH
4326h  b0 1d                FC32h:0006h    P MOV AL, 1D
4328h  e8 83 18             FC32h:0008h    P CALL 5BAE
432Bh  a2 5b 4b             FC32h:000Bh    P MOV [4B5B], AL
432Eh  b0 1e                FC32h:000Eh    P MOV AL, 1E
4330h  32 e4                FC33h:0000h    P XOR AH, AH
4332h  e8 79 18             FC33h:0002h    P CALL 5BAE
4335h  a2 5a 4b             FC33h:0005h    P MOV [4B5A], AL
4338h  b9 06 00             FC33h:0008h    P MOV CX, 0006
433Bh  32 e4                FC33h:000Bh    P XOR AH, AH
433Dh  b0 01                FC33h:000Dh    P MOV AL, 01
433Fh  be 52 4b             FC33h:000Fh    P MOV SI, 4B52
4342h  51                   FC34h:0002h    P PUSH CX
4343h  50                   FC34h:0003h    P PUSH AX
4344h  56                   FC34h:0004h    P PUSH SI
4345h  e8 66 18             FC34h:0005h    P CALL 5BAE
4348h  5e                   FC34h:0008h    P POP SI
4349h  88 04                FC34h:0009h    P MOV BYTE [SI], AL
434Bh  58                   FC34h:000Bh    P POP AX
434Ch  59                   FC34h:000Ch    P POP CX
434Dh  fe c0                FC34h:000Dh    P INC AL
434Fh  46                   FC34h:000Fh    P INC SI
4350h  e2 f0                FC35h:0000h    P LOOP 4342
4352h  b0 1f                FC35h:0002h    P MOV AL, 1F
4354h  e8 57 18             FC35h:0004h    P CALL 5BAE
4357h  a2 65 4b             FC35h:0007h    P MOV [4B65], AL
435Ah  1e                   FC35h:000Ah    P PUSH DS
435Bh  06                   FC35h:000Bh    P PUSH ES
435Ch  b8 00 3a             FC35h:000Ch    P MOV AX, 3A00
435Fh  8e c0                FC35h:000Fh    P MOV ES, AX
4361h  be 0f 10             FC36h:0001h    P MOV SI, 100F
4364h  bf 75 4b             FC36h:0004h    P MOV DI, 4B75
4367h  2e a1 00 00          FC36h:0007h    P MOV AX, [CS:0000]
436Bh  8e d8                FC36h:000Bh    P MOV DS, AX
436Dh  b9 24 00             FC36h:000Dh    P MOV CX, 0024
4370h  f3 a4                FC37h:0000h    P REP MOVSB
4372h  07                   FC37h:0002h    P POP ES
4373h  1f                   FC37h:0003h    P POP DS
4374h  b4 01                FC37h:0004h    P MOV AH, 01
4376h  b0 0b                FC37h:0006h    P MOV AL, 0B
4378h  e8 33 18             FC37h:0008h    P CALL 5BAE
437Bh  0a c0                FC37h:000Bh    P OR AL, AL
437Dh  74 1a                FC37h:000Dh    P JZ 4399
437Fh  b9 08 00             FC37h:000Fh    P MOV CX, 0008
4382h  b4 01                FC38h:0002h    P MOV AH, 01
4384h  b0 0b                FC38h:0004h    P MOV AL, 0B
4386h  bf 76 4b             FC38h:0006h    P MOV DI, 4B76
4389h  50                   FC38h:0009h    P PUSH AX
438Ah  51                   FC38h:000Ah    P PUSH CX
438Bh  57                   FC38h:000Bh    P PUSH DI
438Ch  e8 1f 18             FC38h:000Ch    P CALL 5BAE
438Fh  5f                   FC38h:000Fh    P POP DI
4390h  59                   FC39h:0000h    P POP CX
4391h  88 05                FC39h:0001h    P MOV BYTE [DI], AL
4393h  58                   FC39h:0003h    P POP AX
4394h  47                   FC39h:0004h    P INC DI
4395h  fe c0                FC39h:0005h    P INC AL
4397h  e2 f0                FC39h:0007h    P LOOP 4389
4399h  c3                   FC39h:0009h    P RETN
439Ah  be 52 05             FC39h:000Ah    P MOV SI, 0552
439Dh  a0 6a 4b             FC39h:000Dh    P MOV AL, [4B6A]
43A0h  3c fe                FC3Ah:0000h    P CMP AL, FE
43A2h  74 04                FC3Ah:0002h    P JZ 43A8
43A4h  fe 06 6a 4b          FC3Ah:0004h    P INC BYTE [4B6A]
43A8h  be 52 05             FC3Ah:0008h    P MOV SI, 0552
43ABh  c6 04 08             FC3Ah:000Bh    P MOV BYTE [SI], 08
43AEh  c6 44 01 08          FC3Ah:000Eh    P MOV BYTE [SI+01], 08
43B2h  c6 44 02 03          FC3Bh:0002h    P MOV BYTE [SI+02], 03
43B6h  b4 00                FC3Bh:0006h    P MOV AH, 00
43B8h  88 64 03             FC3Bh:0008h    P MOV BYTE [SI+03], AH
43BBh  c6 44 04 00          FC3Bh:000Bh    P MOV BYTE [SI+04], 00
43BFh  88 44 05             FC3Bh:000Fh    P MOV BYTE [SI+05], AL
43C2h  c7 44 06 ff ff       FC3Ch:0002h    P MOV WORD [SI+06], FFFF
43C7h  a0 5b 4b             FC3Ch:0007h    P MOV AL, [4B5B]
43CAh  88 44 08             FC3Ch:000Ah    P MOV BYTE [SI+08], AL
43CDh  bb 52 05             FC3Ch:000Dh    P MOV BX, 0552
43D0h  bf 16 01             FC3Dh:0000h    P MOV DI, 0116
43D3h  e8 e4 fc             FC3Dh:0003h    P CALL 40BA
43D6h  80 3e c8 4b ff       FC3Dh:0006h    P CMP BYTE [4BC8], FF
43DBh  74 05                FC3Dh:000Bh    P JZ 43E2
43DDh  be ae 4b             FC3Dh:000Dh    P MOV SI, 4BAE
43E0h  eb 03                FC3Eh:0000h    P JMPS 43E5
43E2h  be 6e 4b             FC3Eh:0002h    P MOV SI, 4B6E
43E5h  1e                   FC3Eh:0005h    P PUSH DS
43E6h  07                   FC3Eh:0006h    P POP ES
43E7h  bf 0e 01             FC3Eh:0007h    P MOV DI, 010E
43EAh  b9 03 00             FC3Eh:000Ah    P MOV CX, 0003
43EDh  f3 a5                FC3Eh:000Dh    P REP MOVSW
43EFh  c7 06 16 01 2e 80    FC3Eh:000Fh    P MOV WORD [0116], 802E
43F5h  b9 2e 00             FC3Fh:0005h    P MOV CX, 002E
43F8h  e8 00 f7             FC3Fh:0008h    P CALL 3AFB
43FBh  c3                   FC3Fh:000Bh    P RETN
43FCh  be 1e 01             FC3Fh:000Ch    P MOV SI, 011E
43FFh  c6 04 08             FC3Fh:000Fh    P MOV BYTE [SI], 08
4402h  c6 44 01 08          FC40h:0002h    P MOV BYTE [SI+01], 08
4406h  c6 44 02 03          FC40h:0006h    P MOV BYTE [SI+02], 03
440Ah  b0 02                FC40h:000Ah    P MOV AL, 02
440Ch  88 44 03             FC40h:000Ch    P MOV BYTE [SI+03], AL
440Fh  a0 67 4b             FC40h:000Fh    P MOV AL, [4B67]
4412h  88 44 04             FC41h:0002h    P MOV BYTE [SI+04], AL
4415h  26 8a 45 04          FC41h:0005h    P MOV AL, BYTE [ES:DI+04]
4419h  88 44 05             FC41h:0009h    P MOV BYTE [SI+05], AL
441Ch  bb 1e 01             FC41h:000Ch    P MOV BX, 011E
441Fh  bf 16 01             FC41h:000Fh    P MOV DI, 0116
4422h  e8 95 fc             FC42h:0002h    P CALL 40BA
4425h  be 6e 4b             FC42h:0005h    P MOV SI, 4B6E
4428h  e8 ae f6             FC42h:0008h    P CALL 3AD9
442Bh  b9 06 00             FC42h:000Bh    P MOV CX, 0006
442Eh  e8 ca f6             FC42h:000Eh    P CALL 3AFB
4431h  c3                   FC43h:0001h    P RETN
4432h  be 1e 01             FC43h:0002h    P MOV SI, 011E
4435h  c6 04 08             FC43h:0005h    P MOV BYTE [SI], 08
4438h  c6 44 01 08          FC43h:0008h    P MOV BYTE [SI+01], 08
443Ch  c6 44 02 03          FC43h:000Ch    P MOV BYTE [SI+02], 03
4440h  b0 04                FC44h:0000h    P MOV AL, 04
4442h  88 44 03             FC44h:0002h    P MOV BYTE [SI+03], AL
4445h  26 8a 45 04          FC44h:0005h    P MOV AL, BYTE [ES:DI+04]
4449h  88 44 04             FC44h:0009h    P MOV BYTE [SI+04], AL
444Ch  a0 66 4b             FC44h:000Ch    P MOV AL, [4B66]
444Fh  88 44 05             FC44h:000Fh    P MOV BYTE [SI+05], AL
4452h  bb 1e 01             FC45h:0002h    P MOV BX, 011E
4455h  bf 16 01             FC45h:0005h    P MOV DI, 0116
4458h  e8 5f fc             FC45h:0008h    P CALL 40BA
445Bh  06                   FC45h:000Bh    P PUSH ES
445Ch  be 6e 4b             FC45h:000Ch    P MOV SI, 4B6E
445Fh  e8 77 f6             FC45h:000Fh    P CALL 3AD9
4462h  07                   FC46h:0002h    P POP ES
4463h  b9 06 00             FC46h:0003h    P MOV CX, 0006
4466h  e8 92 f6             FC46h:0006h    P CALL 3AFB
4469h  c3                   FC46h:0009h    P RETN
446Ah  51                   FC46h:000Ah    P PUSH CX
446Bh  bb 1e 01             FC46h:000Bh    P MOV BX, 011E
446Eh  c6 07 08             FC46h:000Eh    P MOV BYTE [BX], 08
4471h  c6 47 01 08          FC47h:0001h    P MOV BYTE [BX+01], 08
4475h  c6 47 02 03          FC47h:0005h    P MOV BYTE [BX+02], 03
4479h  c6 47 03 03          FC47h:0009h    P MOV BYTE [BX+03], 03
447Dh  a0 68 4b             FC47h:000Dh    P MOV AL, [4B68]
4480h  88 47 04             FC48h:0000h    P MOV BYTE [BX+04], AL
4483h  a0 66 4b             FC48h:0003h    P MOV AL, [4B66]
4486h  88 47 05             FC48h:0006h    P MOV BYTE [BX+05], AL
4489h  bb 1e 01             FC48h:0009h    P MOV BX, 011E
448Ch  bf 16 01             FC48h:000Ch    P MOV DI, 0116
448Fh  e8 28 fc             FC48h:000Fh    P CALL 40BA
4492h  06                   FC49h:0002h    P PUSH ES
4493h  be 6e 4b             FC49h:0003h    P MOV SI, 4B6E
4496h  e8 40 f6             FC49h:0006h    P CALL 3AD9
4499h  07                   FC49h:0009h    P POP ES
449Ah  59                   FC49h:000Ah    P POP CX
449Bh  e8 5d f6             FC49h:000Bh    P CALL 3AFB
449Eh  c3                   FC49h:000Eh    P RETN
449Fh  80 3e 36 4b 00       FC49h:000Fh    P CMP BYTE [4B36], 00
44A4h  74 4d                FC4Ah:0004h    P JZ 44F3
44A6h  80 3e 42 4b 00       FC4Ah:0006h    P CMP BYTE [4B42], 00
44ABh  74 46                FC4Ah:000Bh    P JZ 44F3
44ADh  80 3e 41 4b 00       FC4Ah:000Dh    P CMP BYTE [4B41], 00
44B2h  74 3f                FC4Bh:0002h    P JZ 44F3
44B4h  9c                   FC4Bh:0004h    P PUSHF
44B5h  fa                   FC4Bh:0005h    P CLI
44B6h  8b 36 3d 4b          FC4Bh:0006h    P MOV SI, WORD [4B3D]
44BAh  8b 3e 43 4b          FC4Bh:000Ah    P MOV DI, WORD [4B43]
44BEh  89 7c 06             FC4Bh:000Eh    P MOV WORD [SI+06], DI
44C1h  89 36 fc 00          FC4Ch:0001h    P MOV WORD [00FC], SI
44C5h  c6 06 42 4b 00       FC4Ch:0005h    P MOV BYTE [4B42], 00
44CAh  c7 06 3d 4b 00 00    FC4Ch:000Ah    P MOV WORD [4B3D], 0000
44D0h  c7 06 3f 4b 00 00    FC4Dh:0000h    P MOV WORD [4B3F], 0000
44D6h  c6 06 41 4b 00       FC4Dh:0006h    P MOV BYTE [4B41], 00
44DBh  c7 06 43 4b 00 00    FC4Dh:000Bh    P MOV WORD [4B43], 0000
44E1h  c7 06 45 4b 00 00    FC4Eh:0001h    P MOV WORD [4B45], 0000
44E7h  c6 06 36 4b 00       FC4Eh:0007h    P MOV BYTE [4B36], 00
44ECh  9d                   FC4Eh:000Ch    P POPF
44EDh  b8 10 00             FC4Eh:000Dh    P MOV AX, 0010
44F0h  e8 f6 f5             FC4Fh:0000h    P CALL 3AE9
44F3h  c6 06 c0 4b 00       FC4Fh:0003h    P MOV BYTE [4BC0], 00
44F8h  c6 06 9b 4b 0f       FC4Fh:0008h    P MOV BYTE [4B9B], 0F
44FDh  c6 06 c0 4b 00       FC4Fh:000Dh    P MOV BYTE [4BC0], 00
4502h  80 3e 9b 4b 00       FC50h:0002h    P CMP BYTE [4B9B], 00
4507h  75 03                FC50h:0007h    P JNZ 450C
4509h  e9 84 00             FC50h:0009h    P JMPN 4590
450Ch  fe 0e 9b 4b          FC50h:000Ch    P DEC BYTE [4B9B]
4510h  51                   FC51h:0000h    P PUSH CX
4511h  e8 56 ff             FC51h:0001h    P CALL 446A
4514h  b0 04                FC51h:0004h    P MOV AL, 04
4516h  a2 59 4b             FC51h:0006h    P MOV [4B59], AL
4519h  06                   FC51h:0009h    P PUSH ES
451Ah  2e a1 02 00          FC51h:000Ah    P MOV AX, [CS:0002]
451Eh  8e c0                FC51h:000Eh    P MOV ES, AX
4520h  26 a1 35 01          FC52h:0000h    P MOV AX, [ES:0135]
4524h  07                   FC52h:0004h    P POP ES
4525h  c7 06 4f 4b 7d 00    FC52h:0005h    P MOV WORD [4B4F], 007D
452Bh  01 06 4f 4b          FC52h:000Bh    P ADD WORD [4B4F], AX
452Fh  e8 06 f6             FC52h:000Fh    P CALL 3B38
4532h  59                   FC53h:0002h    P POP CX
4533h  80 3e c0 4b ff       FC53h:0003h    P CMP BYTE [4BC0], FF
4538h  74 04                FC53h:0008h    P JZ 453E
453Ah  0a c0                FC53h:000Ah    P OR AL, AL
453Ch  75 c4                FC53h:000Ch    P JNZ 4502
453Eh  fe 06 68 4b          FC53h:000Eh    P INC BYTE [4B68]
4542h  80 26 68 4b 01       FC54h:0002h    P AND BYTE [4B68], 01
4547h  80 3e c0 4b ff       FC54h:0007h    P CMP BYTE [4BC0], FF
454Ch  74 22                FC54h:000Ch    P JZ 4570
454Eh  b0 03                FC54h:000Eh    P MOV AL, 03
4550h  a2 59 4b             FC55h:0000h    P MOV [4B59], AL
4553h  06                   FC55h:0003h    P PUSH ES
4554h  2e a1 02 00          FC55h:0004h    P MOV AX, [CS:0002]
4558h  8e c0                FC55h:0008h    P MOV ES, AX
455Ah  26 a1 35 01          FC55h:000Ah    P MOV AX, [ES:0135]
455Eh  07                   FC55h:000Eh    P POP ES
455Fh  c7 06 4f 4b a6 0e    FC55h:000Fh    P MOV WORD [4B4F], 0EA6
4565h  01 06 4f 4b          FC56h:0005h    P ADD WORD [4B4F], AX
4569h  e8 cc f5             FC56h:0009h    P CALL 3B38
456Ch  0a c0                FC56h:000Ch    P OR AL, AL
456Eh  75 0e                FC56h:000Eh    P JNZ 457E
4570h  e8 2f 00             FC57h:0000h    P CALL 45A2
4573h  8e 06 47 4b          FC57h:0003h    P MOV ES, WORD [4B47]
4577h  8b 3e 49 4b          FC57h:0007h    P MOV DI, WORD [4B49]
457Bh  32 c0                FC57h:000Bh    P XOR AL, AL
457Dh  c3                   FC57h:000Dh    P RETN
457Eh  b8 00 30             FC57h:000Eh    P MOV AX, 3000
4581h  e8 ba d2             FC58h:0001h    P CALL 183E
4584h  b8 ab 11             FC58h:0004h    P MOV AX, 11AB
4587h  b9 ff ff             FC58h:0007h    P MOV CX, FFFF
458Ah  e8 cc d3             FC58h:000Ah    P CALL 1959
458Dh  b0 01                FC58h:000Dh    P MOV AL, 01
458Fh  c3                   FC58h:000Fh    P RETN
4590h  b8 00 30             FC59h:0000h    P MOV AX, 3000
4593h  e8 a8 d2             FC59h:0003h    P CALL 183E
4596h  b8 1e 11             FC59h:0006h    P MOV AX, 111E
4599h  b9 ff ff             FC59h:0009h    P MOV CX, FFFF
459Ch  e8 ba d3             FC59h:000Ch    P CALL 1959
459Fh  b0 01                FC59h:000Fh    P MOV AL, 01
45A1h  c3                   FC5Ah:0001h    P RETN
45A2h  06                   FC5Ah:0002h    P PUSH ES
45A3h  2e a1 02 00          FC5Ah:0003h    P MOV AX, [CS:0002]
45A7h  8e c0                FC5Ah:0007h    P MOV ES, AX
45A9h  26 81 3e 35 01 e8 03 FC5Ah:0009h    P CMP WORD [ES:0135], 03E8
45B0h  07                   FC5Bh:0000h    P POP ES
45B1h  7d 01                FC5Bh:0001h    P JGE 45B4
45B3h  c3                   FC5Bh:0003h    P RETN
45B4h  60                   FC5Bh:0004h    P PUSHA
45B5h  e8 e2 fd             FC5Bh:0005h    P CALL 439A
45B8h  b9 05 00             FC5Bh:0008h    P MOV CX, 0005
45BBh  51                   FC5Bh:000Bh    P PUSH CX
45BCh  e8 21 01             FC5Bh:000Ch    P CALL 46E0
45BFh  e8 a8 fe             FC5Bh:000Fh    P CALL 446A
45C2h  c6 06 59 4b 04       FC5Ch:0002h    P MOV BYTE [4B59], 04
45C7h  06                   FC5Ch:0007h    P PUSH ES
45C8h  2e a1 02 00          FC5Ch:0008h    P MOV AX, [CS:0002]
45CCh  8e c0                FC5Ch:000Ch    P MOV ES, AX
45CEh  26 a1 35 01          FC5Ch:000Eh    P MOV AX, [ES:0135]
45D2h  07                   FC5Dh:0002h    P POP ES
45D3h  c7 06 4f 4b 7d 00    FC5Dh:0003h    P MOV WORD [4B4F], 007D
45D9h  01 06 4f 4b          FC5Dh:0009h    P ADD WORD [4B4F], AX
45DDh  e8 58 f5             FC5Dh:000Dh    P CALL 3B38
45E0h  0a c0                FC5Eh:0000h    P OR AL, AL
45E2h  59                   FC5Eh:0002h    P POP CX
45E3h  75 0c                FC5Eh:0003h    P JNZ 45F1
45E5h  fe 06 68 4b          FC5Eh:0005h    P INC BYTE [4B68]
45E9h  80 26 68 4b 01       FC5Eh:0009h    P AND BYTE [4B68], 01
45EEh  e9 02 00             FC5Eh:000Eh    P JMPN 45F3
45F1h  e2 c8                FC5Fh:0001h    P LOOP 45BB
45F3h  06                   FC5Fh:0003h    P PUSH ES
45F4h  2e a1 02 00          FC5Fh:0004h    P MOV AX, [CS:0002]
45F8h  8e c0                FC5Fh:0008h    P MOV ES, AX
45FAh  26 c7 06 35 01 00 00 FC5Fh:000Ah    P MOV WORD [ES:0135], 0000
4601h  07                   FC60h:0001h    P POP ES
4602h  61                   FC60h:0002h    P POPA
4603h  c3                   FC60h:0003h    P RETN
4604h  60                   FC60h:0004h    P PUSHA
4605h  06                   FC60h:0005h    P PUSH ES
4606h  c6 06 ad 4b 00       FC60h:0006h    P MOV BYTE [4BAD], 00
460Bh  2e a1 02 00          FC60h:000Bh    P MOV AX, [CS:0002]
460Fh  8e c0                FC60h:000Fh    P MOV ES, AX
4611h  26 a1 3c 01          FC61h:0001h    P MOV AX, [ES:013C]
4615h  3d 00 30             FC61h:0005h    P CMP AX, 3000
4618h  74 2c                FC61h:0008h    P JZ 4646
461Ah  b1 06                FC61h:000Ah    P MOV CL, 06
461Ch  d3 e8                FC61h:000Ch    P SHR AX, CL
461Eh  50                   FC61h:000Eh    P PUSH AX
461Fh  b8 00 3a             FC61h:000Fh    P MOV AX, 3A00
4622h  d3 e8                FC62h:0002h    P SHR AX, CL
4624h  8b d8                FC62h:0004h    P MOV BX, AX
4626h  b8 00 60             FC62h:0006h    P MOV AX, 6000
4629h  b1 0a                FC62h:0009h    P MOV CL, 0A
462Bh  d3 e8                FC62h:000Bh    P SHR AX, CL
462Dh  03 d8                FC62h:000Dh    P ADD BX, AX
462Fh  58                   FC62h:000Fh    P POP AX
4630h  2b c3                FC63h:0000h    P SUB AX, BX
4632h  a3 ab 4b             FC63h:0002h    P MOV [4BAB], AX
4635h  b8 00 3a             FC63h:0005h    P MOV AX, 3A00
4638h  2b 06 a3 4b          FC63h:0008h    P SUB AX, WORD [4BA3]
463Ch  b1 06                FC63h:000Ch    P MOV CL, 06
463Eh  d3 e8                FC63h:000Eh    P SHR AX, CL
4640h  a3 a9 4b             FC64h:0000h    P MOV [4BA9], AX
4643h  07                   FC64h:0003h    P POP ES
4644h  61                   FC64h:0004h    P POPA
4645h  c3                   FC64h:0005h    P RETN
4646h  2b 06 a3 4b          FC64h:0006h    P SUB AX, WORD [4BA3]
464Ah  b1 06                FC64h:000Ah    P MOV CL, 06
464Ch  d3 e8                FC64h:000Ch    P SHR AX, CL
464Eh  a3 a9 4b             FC64h:000Eh    P MOV [4BA9], AX
4651h  c7 06 ab 4b 00 00    FC65h:0001h    P MOV WORD [4BAB], 0000
4657h  07                   FC65h:0007h    P POP ES
4658h  61                   FC65h:0008h    P POPA
4659h  c3                   FC65h:0009h    P RETN
465Ah  60                   FC65h:000Ah    P PUSHA
465Bh  a1 a9 4b             FC65h:000Bh    P MOV AX, [4BA9]
465Eh  39 06 a7 4b          FC65h:000Eh    P CMP WORD [4BA7], AX
4662h  7c 2a                FC66h:0002h    P JL 468E
4664h  7f 1b                FC66h:0004h    P JG 4681
4666h  83 3e ab 4b 00       FC66h:0006h    P CMP WORD [4BAB], +00
466Bh  74 28                FC66h:000Bh    P JZ 4695
466Dh  c6 06 ad 4b ff       FC66h:000Dh    P MOV BYTE [4BAD], FF
4672h  b8 00 3a             FC67h:0002h    P MOV AX, 3A00
4675h  a3 a3 4b             FC67h:0005h    P MOV [4BA3], AX
4678h  b8 00 60             FC67h:0008h    P MOV AX, 6000
467Bh  a3 a5 4b             FC67h:000Bh    P MOV [4BA5], AX
467Eh  e9 0d 00             FC67h:000Eh    P JMPN 468E
4681h  a1 a9 4b             FC68h:0001h    P MOV AX, [4BA9]
4684h  03 06 ab 4b          FC68h:0004h    P ADD AX, WORD [4BAB]
4688h  39 06 a7 4b          FC68h:0008h    P CMP WORD [4BA7], AX
468Ch  7d 07                FC68h:000Ch    P JGE 4695
468Eh  ff 06 a7 4b          FC68h:000Eh    P INC WORD [4BA7]
4692h  61                   FC69h:0002h    P POPA
4693h  f8                   FC69h:0003h    P CLC
4694h  c3                   FC69h:0004h    P RETN
4695h  61                   FC69h:0005h    P POPA
4696h  f9                   FC69h:0006h    P STC
4697h  c3                   FC69h:0007h    P RETN
4698h  56                   FC69h:0008h    P PUSH SI
4699h  53                   FC69h:0009h    P PUSH BX
469Ah  8b f7                FC69h:000Ah    P MOV SI, DI
469Ch  83 c6 33             FC69h:000Ch    P ADD SI, +33
469Fh  26 80 3c 01          FC69h:000Fh    P CMP BYTE [ES:SI], 01
46A3h  75 37                FC6Ah:0003h    P JNZ 46DC
46A5h  26 8b 5c 01          FC6Ah:0005h    P MOV BX, WORD [ES:SI+01]
46A9h  26 8b 44 03          FC6Ah:0009h    P MOV AX, WORD [ES:SI+03]
46ADh  03 d8                FC6Ah:000Dh    P ADD BX, AX
46AFh  a3 9f 4b             FC6Ah:000Fh    P MOV [4B9F], AX
46B2h  c7 06 9d 4b 00 00    FC6Bh:0002h    P MOV WORD [4B9D], 0000
46B8h  2d 08 00             FC6Bh:0008h    P SUB AX, 0008
46BBh  a3 a3 4b             FC6Bh:000Bh    P MOV [4BA3], AX
46BEh  c7 06 a5 4b 00 00    FC6Bh:000Eh    P MOV WORD [4BA5], 0000
46C4h  26 8b 44 0c          FC6Ch:0004h    P MOV AX, WORD [ES:SI+0C]
46C8h  3b c3                FC6Ch:0008h    P CMP AX, BX
46CAh  75 10                FC6Ch:000Ah    P JNZ 46DC
46CCh  a3 a1 4b             FC6Ch:000Ch    P MOV [4BA1], AX
46CFh  e8 32 ff             FC6Ch:000Fh    P CALL 4604
46D2h  c7 06 a7 4b 00 00    FC6Dh:0002h    P MOV WORD [4BA7], 0000
46D8h  f8                   FC6Dh:0008h    P CLC
46D9h  5b                   FC6Dh:0009h    P POP BX
46DAh  5e                   FC6Dh:000Ah    P POP SI
46DBh  c3                   FC6Dh:000Bh    P RETN
46DCh  f9                   FC6Dh:000Ch    P STC
46DDh  5b                   FC6Dh:000Dh    P POP BX
46DEh  5e                   FC6Dh:000Eh    P POP SI
46DFh  c3                   FC6Dh:000Fh    P RETN
46E0h  bb 1e 01             FC6Eh:0000h    P MOV BX, 011E
46E3h  c6 47 06 06          FC6Eh:0003h    P MOV BYTE [BX+06], 06
46E7h  a0 5a 4b             FC6Eh:0007h    P MOV AL, [4B5A]
46EAh  32 e4                FC6Eh:000Ah    P XOR AH, AH
46ECh  89 47 07             FC6Eh:000Ch    P MOV WORD [BX+07], AX
46EFh  a0 5b 4b             FC6Eh:000Fh    P MOV AL, [4B5B]
46F2h  b4 ff                FC6Fh:0002h    P MOV AH, FF
46F4h  89 47 09             FC6Fh:0004h    P MOV WORD [BX+09], AX
46F7h  c6 47 0b 4d          FC6Fh:0007h    P MOV BYTE [BX+0B], 4D
46FBh  c7 47 0c 00 00       FC6Fh:000Bh    P MOV WORD [BX+0C], 0000
4700h  c6 47 0e 00          FC70h:0000h    P MOV BYTE [BX+0E], 00
4704h  b9 10 00             FC70h:0004h    P MOV CX, 0010
4707h  c3                   FC70h:0007h    P RETN
4708h  c6 06 bf 4b 40       FC70h:0008h    P MOV BYTE [4BBF], 40
470Dh  bb 1e 01             FC70h:000Dh    P MOV BX, 011E
4710h  c6 47 06 06          FC71h:0000h    P MOV BYTE [BX+06], 06
4714h  a0 5a 4b             FC71h:0004h    P MOV AL, [4B5A]
4717h  32 e4                FC71h:0007h    P XOR AH, AH
4719h  89 47 07             FC71h:0009h    P MOV WORD [BX+07], AX
471Ch  a0 5b 4b             FC71h:000Ch    P MOV AL, [4B5B]
471Fh  8a 26 c1 4b          FC71h:000Fh    P MOV AH, BYTE [4BC1]
4723h  89 47 09             FC72h:0003h    P MOV WORD [BX+09], AX
4726h  c6 47 0b 40          FC72h:0006h    P MOV BYTE [BX+0B], 40
472Ah  c7 47 0c 14 00       FC72h:000Ah    P MOV WORD [BX+0C], 0014
472Fh  bf 2c 01             FC72h:000Fh    P MOV DI, 012C
4732h  be 5d 4b             FC73h:0002h    P MOV SI, 4B5D
4735h  1e                   FC73h:0005h    P PUSH DS
4736h  07                   FC73h:0006h    P POP ES
4737h  b9 08 00             FC73h:0007h    P MOV CX, 0008
473Ah  f3 a4                FC73h:000Ah    P REP MOVSB
473Ch  a0 5b 4b             FC73h:000Ch    P MOV AL, [4B5B]
473Fh  88 05                FC73h:000Fh    P MOV BYTE [DI], AL

; --- [UKLAR] 4740h-474Fh  (fysisk FC740h-FC74Fh, 16 B)  nået R=0 P=7  MOV=59% CTRL=0% DB=0% 1B=27% sjelden=0% FF=2% top=10% dist=52% ascii=25% memMOV=46% avgL=2.1 R=0% n=22 [statistik over 4730h-475Fh] ---
4741h  47                   FC74h:0001h    P ? INC DI
4742h  c7 05 00 00          FC74h:0002h    P ? MOV WORD [DI], 0000
4746h  47                   FC74h:0006h    P ? INC DI
4747h  be b4 4b             FC74h:0007h    P ? MOV SI, 4BB4
474Ah  b9 08 00             FC74h:000Ah    P ? MOV CX, 0008
474Dh  f3 a4                FC74h:000Dh    P ? REP MOVSB
474Fh  32 c0                FC74h:000Fh    P ? XOR AL, AL

; --- [KODE] 4750h-4D1Fh  (fysisk FC750h-FCD1Fh, 1488 B)  nået R=0 P=531  MOV=65% CTRL=5% DB=0% 1B=25% sjelden=0% FF=2% top=10% dist=58% ascii=25% memMOV=54% avgL=2.4 R=0% n=20 [statistik over 4740h-476Fh] ---
4751h  88 05                FC75h:0001h    P MOV BYTE [DI], AL
4753h  47                   FC75h:0003h    P INC DI
4754h  b0 02                FC75h:0004h    P MOV AL, 02
4756h  88 05                FC75h:0006h    P MOV BYTE [DI], AL
4758h  b0 ff                FC75h:0008h    P MOV AL, FF
475Ah  47                   FC75h:000Ah    P INC DI
475Bh  88 05                FC75h:000Bh    P MOV BYTE [DI], AL
475Dh  b9 23 00             FC75h:000Dh    P MOV CX, 0023
4760h  c3                   FC76h:0000h    P RETN
4761h  c6 06 bf 4b 41       FC76h:0001h    P MOV BYTE [4BBF], 41
4766h  bb 1e 01             FC76h:0006h    P MOV BX, 011E
4769h  c6 47 06 06          FC76h:0009h    P MOV BYTE [BX+06], 06
476Dh  a0 5a 4b             FC76h:000Dh    P MOV AL, [4B5A]
4770h  32 e4                FC77h:0000h    P XOR AH, AH
4772h  89 47 07             FC77h:0002h    P MOV WORD [BX+07], AX
4775h  a0 5b 4b             FC77h:0005h    P MOV AL, [4B5B]
4778h  8a 26 c1 4b          FC77h:0008h    P MOV AH, BYTE [4BC1]
477Ch  89 47 09             FC77h:000Ch    P MOV WORD [BX+09], AX
477Fh  c6 47 0b 41          FC77h:000Fh    P MOV BYTE [BX+0B], 41
4783h  c7 47 0c 09 00       FC78h:0003h    P MOV WORD [BX+0C], 0009
4788h  bf 2c 01             FC78h:0008h    P MOV DI, 012C
478Bh  be 5d 4b             FC78h:000Bh    P MOV SI, 4B5D
478Eh  1e                   FC78h:000Eh    P PUSH DS
478Fh  07                   FC78h:000Fh    P POP ES
4790h  b9 08 00             FC79h:0000h    P MOV CX, 0008
4793h  f3 a4                FC79h:0003h    P REP MOVSB
4795h  a0 5b 4b             FC79h:0005h    P MOV AL, [4B5B]
4798h  88 05                FC79h:0008h    P MOV BYTE [DI], AL
479Ah  47                   FC79h:000Ah    P INC DI
479Bh  c7 05 00 00          FC79h:000Bh    P MOV WORD [DI], 0000
479Fh  b9 18 00             FC79h:000Fh    P MOV CX, 0018
47A2h  c3                   FC7Ah:0002h    P RETN
47A3h  c6 06 bf 4b 2c       FC7Ah:0003h    P MOV BYTE [4BBF], 2C
47A8h  bf 1e 01             FC7Ah:0008h    P MOV DI, 011E
47ABh  c6 45 06 06          FC7Ah:000Bh    P MOV BYTE [DI+06], 06
47AFh  a0 5a 4b             FC7Ah:000Fh    P MOV AL, [4B5A]
47B2h  32 e4                FC7Bh:0002h    P XOR AH, AH
47B4h  89 45 07             FC7Bh:0004h    P MOV WORD [DI+07], AX
47B7h  a0 5b 4b             FC7Bh:0007h    P MOV AL, [4B5B]
47BAh  8a 26 c1 4b          FC7Bh:000Ah    P MOV AH, BYTE [4BC1]
47BEh  89 45 09             FC7Bh:000Eh    P MOV WORD [DI+09], AX
47C1h  c6 45 0b 2c          FC7Ch:0001h    P MOV BYTE [DI+0B], 2C
47C5h  c7 45 0c 01 00       FC7Ch:0005h    P MOV WORD [DI+0C], 0001
47CAh  c6 45 0e 08          FC7Ch:000Ah    P MOV BYTE [DI+0E], 08
47CEh  47                   FC7Ch:000Eh    P INC DI
47CFh  c6 45 0e 08          FC7Ch:000Fh    P MOV BYTE [DI+0E], 08
47D3h  b9 10 00             FC7Dh:0003h    P MOV CX, 0010
47D6h  c3                   FC7Dh:0006h    P RETN
47D7h  c6 06 bf 4b 4b       FC7Dh:0007h    P MOV BYTE [4BBF], 4B
47DCh  bf 1e 01             FC7Dh:000Ch    P MOV DI, 011E
47DFh  c6 45 06 06          FC7Dh:000Fh    P MOV BYTE [DI+06], 06
47E3h  a0 5a 4b             FC7Eh:0003h    P MOV AL, [4B5A]
47E6h  32 e4                FC7Eh:0006h    P XOR AH, AH
47E8h  89 45 07             FC7Eh:0008h    P MOV WORD [DI+07], AX
47EBh  a0 5b 4b             FC7Eh:000Bh    P MOV AL, [4B5B]
47EEh  8a 26 c1 4b          FC7Eh:000Eh    P MOV AH, BYTE [4BC1]
47F2h  89 45 09             FC7Fh:0002h    P MOV WORD [DI+09], AX
47F5h  c6 45 0b 4b          FC7Fh:0005h    P MOV BYTE [DI+0B], 4B
47F9h  c7 45 0c 01 00       FC7Fh:0009h    P MOV WORD [DI+0C], 0001
47FEh  c7 45 0e 2e 04       FC7Fh:000Eh    P MOV WORD [DI+0E], 042E
4803h  b9 10 00             FC80h:0003h    P MOV CX, 0010
4806h  c3                   FC80h:0006h    P RETN
4807h  c6 06 bf 4b 0f       FC80h:0007h    P MOV BYTE [4BBF], 0F
480Ch  bf 1e 01             FC80h:000Ch    P MOV DI, 011E
480Fh  c6 45 06 06          FC80h:000Fh    P MOV BYTE [DI+06], 06
4813h  a0 5a 4b             FC81h:0003h    P MOV AL, [4B5A]
4816h  32 e4                FC81h:0006h    P XOR AH, AH
4818h  89 45 07             FC81h:0008h    P MOV WORD [DI+07], AX
481Bh  a0 5b 4b             FC81h:000Bh    P MOV AL, [4B5B]
481Eh  8a 26 c1 4b          FC81h:000Eh    P MOV AH, BYTE [4BC1]
4822h  89 45 09             FC82h:0002h    P MOV WORD [DI+09], AX
4825h  c6 45 0b 0f          FC82h:0005h    P MOV BYTE [DI+0B], 0F
4829h  c7 45 0c 2c 00       FC82h:0009h    P MOV WORD [DI+0C], 002C
482Eh  c6 45 0e 00          FC82h:000Eh    P MOV BYTE [DI+0E], 00
4832h  83 c7 0f             FC83h:0002h    P ADD DI, +0F
4835h  be 75 4b             FC83h:0005h    P MOV SI, 4B75
4838h  80 4c 06 80          FC83h:0008h    P OR BYTE [SI+06], 80
483Ch  a0 5c 4b             FC83h:000Ch    P MOV AL, [4B5C]
483Fh  80 3e 9c 4b 00       FC83h:000Fh    P CMP BYTE [4B9C], 00
4844h  74 03                FC84h:0004h    P JZ 4849
4846h  a0 9c 4b             FC84h:0006h    P MOV AL, [4B9C]
4849h  fe c0                FC84h:0009h    P INC AL
484Bh  88 04                FC84h:000Bh    P MOV BYTE [SI], AL
484Dh  1e                   FC84h:000Dh    P PUSH DS
484Eh  07                   FC84h:000Eh    P POP ES
484Fh  b9 24 00             FC84h:000Fh    P MOV CX, 0024
4852h  f3 a4                FC85h:0002h    P REP MOVSB
4854h  be b4 4b             FC85h:0004h    P MOV SI, 4BB4
4857h  b9 08 00             FC85h:0007h    P MOV CX, 0008
485Ah  f3 a4                FC85h:000Ah    P REP MOVSB
485Ch  b9 3b 00             FC85h:000Ch    P MOV CX, 003B
485Fh  c3                   FC85h:000Fh    P RETN
4860h  c6 06 bf 4b 14       FC86h:0000h    P MOV BYTE [4BBF], 14
4865h  bf 1e 01             FC86h:0005h    P MOV DI, 011E
4868h  c6 45 06 06          FC86h:0008h    P MOV BYTE [DI+06], 06
486Ch  a0 5a 4b             FC86h:000Ch    P MOV AL, [4B5A]
486Fh  32 e4                FC86h:000Fh    P XOR AH, AH
4871h  89 45 07             FC87h:0001h    P MOV WORD [DI+07], AX
4874h  a0 5b 4b             FC87h:0004h    P MOV AL, [4B5B]
4877h  8a 26 c1 4b          FC87h:0007h    P MOV AH, BYTE [4BC1]
487Bh  89 45 09             FC87h:000Bh    P MOV WORD [DI+09], AX
487Eh  c6 45 0b 14          FC87h:000Eh    P MOV BYTE [DI+0B], 14
4882h  c7 45 0c 24 00       FC88h:0002h    P MOV WORD [DI+0C], 0024
4887h  c6 45 0e 00          FC88h:0007h    P MOV BYTE [DI+0E], 00
488Bh  83 c7 0f             FC88h:000Bh    P ADD DI, +0F
488Eh  1e                   FC88h:000Eh    P PUSH DS
488Fh  07                   FC88h:000Fh    P POP ES
4890h  be 75 4b             FC89h:0000h    P MOV SI, 4B75
4893h  b9 24 00             FC89h:0003h    P MOV CX, 0024
4896h  f3 a4                FC89h:0006h    P REP MOVSB
4898h  b9 33 00             FC89h:0008h    P MOV CX, 0033
489Bh  c3                   FC89h:000Bh    P RETN
489Ch  c6 06 bf 4b 10       FC89h:000Ch    P MOV BYTE [4BBF], 10
48A1h  bf 1e 01             FC8Ah:0001h    P MOV DI, 011E
48A4h  c6 45 06 06          FC8Ah:0004h    P MOV BYTE [DI+06], 06
48A8h  a0 5a 4b             FC8Ah:0008h    P MOV AL, [4B5A]
48ABh  32 e4                FC8Ah:000Bh    P XOR AH, AH
48ADh  89 45 07             FC8Ah:000Dh    P MOV WORD [DI+07], AX
48B0h  a0 5b 4b             FC8Bh:0000h    P MOV AL, [4B5B]
48B3h  8a 26 c1 4b          FC8Bh:0003h    P MOV AH, BYTE [4BC1]
48B7h  89 45 09             FC8Bh:0007h    P MOV WORD [DI+09], AX
48BAh  c6 45 0b 10          FC8Bh:000Ah    P MOV BYTE [DI+0B], 10
48BEh  c7 45 0c 2c 00       FC8Bh:000Eh    P MOV WORD [DI+0C], 002C
48C3h  83 c7 0f             FC8Ch:0003h    P ADD DI, +0F
48C6h  be 75 4b             FC8Ch:0006h    P MOV SI, 4B75
48C9h  1e                   FC8Ch:0009h    P PUSH DS
48CAh  07                   FC8Ch:000Ah    P POP ES
48CBh  b9 24 00             FC8Ch:000Bh    P MOV CX, 0024
48CEh  f3 a4                FC8Ch:000Eh    P REP MOVSB
48D0h  b9 3b 00             FC8Dh:0000h    P MOV CX, 003B
48D3h  c3                   FC8Dh:0003h    P RETN
48D4h  26 80 7d 0e 00       FC8Dh:0004h    P CMP BYTE [ES:DI+0E], 00
48D9h  75 0a                FC8Dh:0009h    P JNZ 48E5
48DBh  8b 1e 4b 4b          FC8Dh:000Bh    P MOV BX, WORD [4B4B]
48DFh  e8 93 f6             FC8Dh:000Fh    P CALL 3F75
48E2h  32 c0                FC8Eh:0002h    P XOR AL, AL
48E4h  c3                   FC8Eh:0004h    P RETN
48E5h  b8 00 30             FC8Eh:0005h    P MOV AX, 3000
48E8h  e8 53 cf             FC8Eh:0008h    P CALL 183E
48EBh  b8 33 10             FC8Eh:000Bh    P MOV AX, 1033
48EEh  b9 ff ff             FC8Eh:000Eh    P MOV CX, FFFF
48F1h  e8 65 d0             FC8Fh:0001h    P CALL 1959
48F4h  b0 01                FC8Fh:0004h    P MOV AL, 01
48F6h  c3                   FC8Fh:0006h    P RETN
48F7h  c3                   FC8Fh:0007h    P RETN
48F8h  26 80 7d 0e 00       FC8Fh:0008h    P CMP BYTE [ES:DI+0E], 00
48FDh  75 0a                FC8Fh:000Dh    P JNZ 4909
48FFh  8b 1e 4b 4b          FC8Fh:000Fh    P MOV BX, WORD [4B4B]
4903h  e8 6f f6             FC90h:0003h    P CALL 3F75
4906h  32 c0                FC90h:0006h    P XOR AL, AL
4908h  c3                   FC90h:0008h    P RETN
4909h  b8 00 30             FC90h:0009h    P MOV AX, 3000
490Ch  e8 2f cf             FC90h:000Ch    P CALL 183E
490Fh  b8 62 10             FC90h:000Fh    P MOV AX, 1062
4912h  b9 ff ff             FC91h:0002h    P MOV CX, FFFF
4915h  e8 41 d0             FC91h:0005h    P CALL 1959
4918h  b0 01                FC91h:0008h    P MOV AL, 01
491Ah  c3                   FC91h:000Ah    P RETN
491Bh  26 80 7d 0e 00       FC91h:000Bh    P CMP BYTE [ES:DI+0E], 00
4920h  75 0a                FC92h:0000h    P JNZ 492C
4922h  8b 1e 4b 4b          FC92h:0002h    P MOV BX, WORD [4B4B]
4926h  e8 4c f6             FC92h:0006h    P CALL 3F75
4929h  32 c0                FC92h:0009h    P XOR AL, AL
492Bh  c3                   FC92h:000Bh    P RETN
492Ch  b8 00 30             FC92h:000Ch    P MOV AX, 3000
492Fh  e8 0c cf             FC92h:000Fh    P CALL 183E
4932h  b8 da 11             FC93h:0002h    P MOV AX, 11DA
4935h  b9 ff ff             FC93h:0005h    P MOV CX, FFFF
4938h  e8 1e d0             FC93h:0008h    P CALL 1959
493Bh  b0 01                FC93h:000Bh    P MOV AL, 01
493Dh  c3                   FC93h:000Dh    P RETN
493Eh  26 80 7d 0e 00       FC93h:000Eh    P CMP BYTE [ES:DI+0E], 00
4943h  75 1f                FC94h:0003h    P JNZ 4964
4945h  06                   FC94h:0005h    P PUSH ES
4946h  1e                   FC94h:0006h    P PUSH DS
4947h  07                   FC94h:0007h    P POP ES
4948h  1f                   FC94h:0008h    P POP DS
4949h  8b f7                FC94h:0009h    P MOV SI, DI
494Bh  83 c6 0f             FC94h:000Bh    P ADD SI, +0F
494Eh  bf 75 4b             FC94h:000Eh    P MOV DI, 4B75
4951h  b9 24 00             FC95h:0001h    P MOV CX, 0024
4954h  f3 a4                FC95h:0004h    P REP MOVSB
4956h  06                   FC95h:0006h    P PUSH ES
4957h  1e                   FC95h:0007h    P PUSH DS
4958h  07                   FC95h:0008h    P POP ES
4959h  1f                   FC95h:0009h    P POP DS
495Ah  8b 1e 4b 4b          FC95h:000Ah    P MOV BX, WORD [4B4B]
495Eh  e8 14 f6             FC95h:000Eh    P CALL 3F75
4961h  32 c0                FC96h:0001h    P XOR AL, AL
4963h  c3                   FC96h:0003h    P RETN
4964h  80 3e 9c 4b 00       FC96h:0004h    P CMP BYTE [4B9C], 00
4969h  75 0f                FC96h:0009h    P JNZ 497A
496Bh  b8 00 30             FC96h:000Bh    P MOV AX, 3000
496Eh  e8 cd ce             FC96h:000Eh    P CALL 183E
4971h  b8 91 10             FC97h:0001h    P MOV AX, 1091
4974h  b9 ff ff             FC97h:0004h    P MOV CX, FFFF
4977h  e8 df cf             FC97h:0007h    P CALL 1959
497Ah  b0 01                FC97h:000Ah    P MOV AL, 01
497Ch  c3                   FC97h:000Ch    P RETN
497Dh  26 80 7d 0e 02       FC97h:000Dh    P CMP BYTE [ES:DI+0E], 02
4982h  7c 03                FC98h:0002h    P JL 4987
4984h  e9 8a 00             FC98h:0004h    P JMPN 4A11
4987h  26 80 7d 0e 01       FC98h:0007h    P CMP BYTE [ES:DI+0E], 01
498Ch  75 05                FC98h:000Ch    P JNZ 4993
498Eh  c6 06 74 4b 01       FC98h:000Eh    P MOV BYTE [4B74], 01
4993h  80 3e be 4b ff       FC99h:0003h    P CMP BYTE [4BBE], FF
4998h  75 0d                FC99h:0008h    P JNZ 49A7
499Ah  e8 fb fc             FC99h:000Ah    P CALL 4698
499Dh  c6 06 be 4b 00       FC99h:000Dh    P MOV BYTE [4BBE], 00
49A2h  73 03                FC9Ah:0002h    P JNC 49A7
49A4h  e9 55 00             FC9Ah:0004h    P JMPN 49FC
49A7h  e8 b0 fc             FC9Ah:0007h    P CALL 465A
49AAh  72 53                FC9Ah:000Ah    P JC 49FF
49ACh  06                   FC9Ah:000Ch    P PUSH ES
49ADh  1f                   FC9Ah:000Dh    P POP DS
49AEh  8b f7                FC9Ah:000Eh    P MOV SI, DI
49B0h  b8 00 3a             FC9Bh:0000h    P MOV AX, 3A00
49B3h  8e c0                FC9Bh:0003h    P MOV ES, AX
49B5h  83 c6 0f             FC9Bh:0005h    P ADD SI, +0F
49B8h  bf 75 4b             FC9Bh:0008h    P MOV DI, 4B75
49BBh  b9 12 00             FC9Bh:000Bh    P MOV CX, 0012
49BEh  f3 a5                FC9Bh:000Eh    P REP MOVSW
49C0h  60                   FC9Ch:0000h    P PUSHA
49C1h  26 8b 3e a5 4b       FC9Ch:0001h    P MOV DI, WORD [ES:4BA5]
49C6h  26 8e 06 a3 4b       FC9Ch:0006h    P MOV ES, WORD [ES:4BA3]
49CBh  b9 00 02             FC9Ch:000Bh    P MOV CX, 0200
49CEh  f3 a5                FC9Ch:000Eh    P REP MOVSW
49D0h  b8 00 3a             FC9Dh:0000h    P MOV AX, 3A00
49D3h  8e d8                FC9Dh:0003h    P MOV DS, AX
49D5h  81 3e a5 4b 00 fc    FC9Dh:0005h    P CMP WORD [4BA5], FC00
49DBh  74 08                FC9Dh:000Bh    P JZ 49E5
49DDh  81 06 a5 4b 00 04    FC9Dh:000Dh    P ADD WORD [4BA5], 0400
49E3h  eb 0c                FC9Eh:0003h    P JMPS 49F1
49E5h  81 06 a3 4b 00 10    FC9Eh:0005h    P ADD WORD [4BA3], 1000
49EBh  c7 06 a5 4b 00 00    FC9Eh:000Bh    P MOV WORD [4BA5], 0000
49F1h  61                   FC9Fh:0001h    P POPA
49F2h  8b 1e 4b 4b          FC9Fh:0002h    P MOV BX, WORD [4B4B]
49F6h  e8 7c f5             FC9Fh:0006h    P CALL 3F75
49F9h  32 c0                FC9Fh:0009h    P XOR AL, AL
49FBh  c3                   FC9Fh:000Bh    P RETN
49FCh  b0 01                FC9Fh:000Ch    P MOV AL, 01
49FEh  c3                   FC9Fh:000Eh    P RETN
49FFh  b8 00 30             FC9Fh:000Fh    P MOV AX, 3000
4A02h  e8 39 ce             FCA0h:0002h    P CALL 183E
4A05h  b8 40 12             FCA0h:0005h    P MOV AX, 1240
4A08h  b9 ff ff             FCA0h:0008h    P MOV CX, FFFF
4A0Bh  e8 4b cf             FCA0h:000Bh    P CALL 1959
4A0Eh  b0 01                FCA0h:000Eh    P MOV AL, 01
4A10h  c3                   FCA1h:0000h    P RETN
4A11h  b8 00 30             FCA1h:0001h    P MOV AX, 3000
4A14h  e8 27 ce             FCA1h:0004h    P CALL 183E
4A17h  b8 c0 10             FCA1h:0007h    P MOV AX, 10C0
4A1Ah  b9 ff ff             FCA1h:000Ah    P MOV CX, FFFF
4A1Dh  e8 39 cf             FCA1h:000Dh    P CALL 1959
4A20h  b0 01                FCA2h:0000h    P MOV AL, 01
4A22h  c3                   FCA2h:0002h    P RETN
4A23h  26 80 7d 0e 00       FCA2h:0003h    P CMP BYTE [ES:DI+0E], 00
4A28h  75 0a                FCA2h:0008h    P JNZ 4A34
4A2Ah  8b 1e 4b 4b          FCA2h:000Ah    P MOV BX, WORD [4B4B]
4A2Eh  e8 44 f5             FCA2h:000Eh    P CALL 3F75
4A31h  32 c0                FCA3h:0001h    P XOR AL, AL
4A33h  c3                   FCA3h:0003h    P RETN
4A34h  b8 00 30             FCA3h:0004h    P MOV AX, 3000
4A37h  e8 04 ce             FCA3h:0007h    P CALL 183E
4A3Ah  b8 ef 10             FCA3h:000Ah    P MOV AX, 10EF
4A3Dh  b9 ff ff             FCA3h:000Dh    P MOV CX, FFFF
4A40h  e8 16 cf             FCA4h:0000h    P CALL 1959
4A43h  b0 01                FCA4h:0003h    P MOV AL, 01
4A45h  c3                   FCA4h:0005h    P RETN
4A46h  60 1e 06 9c 33 c0 8e c0 26 81 3e 58 00 00 20 75 ? |`...3...&.>X.. u|
4A56h  08 26 83 3e 5a 00 03 74 46 8b ec b0 0d e8 f7 cd ? |.&.>Z..tF.......|
4A66h  b0 0a e8 f2 cd b9 0d 00 51 8b 46 00 e8 7d ce b0 ? |........Q.F..}..|
4A76h  20 e8 e3 cd 83 c5 02 59 e2 ee 33 c0 8e c0 26 c6 ? | ......Y..3...&.|
4A86h  06 3b 01 00 ba 02 00 b0 fd ee ba 22 ff b8 00 80 ? |.;........."....|
4A96h  ef fb 33 c0 8e d8 2e a1 00 00 8e c0 e8 ed d9    ? |..3............|
4AA5h  9d                   FCAAh:0005h    P POPF
4AA6h  07                   FCAAh:0006h    P POP ES
4AA7h  1f                   FCAAh:0007h    P POP DS
4AA8h  61                   FCAAh:0008h    P POPA
4AA9h  cb                   FCAAh:0009h    P RETF
4AAAh  64 00 0a 00 01 00 00 00 53 52                   ? |d.......SR|
4AB4h  56                   FCABh:0004h    P PUSH SI
4AB5h  33 f6                FCABh:0005h    P XOR SI, SI
4AB7h  33 c0                FCABh:0007h    P XOR AX, AX
4AB9h  a0 5a 4b             FCABh:0009h    P MOV AL, [4B5A]
4ABCh  33 d2                FCABh:000Ch    P XOR DX, DX
4ABEh  2e f7 bc 9a 35       FCABh:000Eh    P IDIV WORD [CS:SI+359A]
4AC3h  b3 30                FCACh:0003h    P MOV BL, 30
4AC5h  02 c3                FCACh:0005h    P ADD AL, BL
4AC7h  e8 93 cd             FCACh:0007h    P CALL 185D
4ACAh  46                   FCACh:000Ah    P INC SI
4ACBh  46                   FCACh:000Bh    P INC SI
4ACCh  8b c2                FCACh:000Ch    P MOV AX, DX
4ACEh  83 fe 06             FCACh:000Eh    P CMP SI, +06
4AD1h  75 e9                FCADh:0001h    P JNZ 4ABC
4AD3h  5e                   FCADh:0003h    P POP SI
4AD4h  5a                   FCADh:0004h    P POP DX
4AD5h  5b                   FCADh:0005h    P POP BX
4AD6h  c3                   FCADh:0006h    P RETN
4AD7h  fc                   FCADh:0007h    P CLD
4AD8h  2e a1 00 00          FCADh:0008h    P MOV AX, [CS:0000]
4ADCh  8e d8                FCADh:000Ch    P MOV DS, AX
4ADEh  b8 00 3a             FCADh:000Eh    P MOV AX, 3A00
4AE1h  8e c0                FCAEh:0001h    P MOV ES, AX
4AE3h  be f3 0f             FCAEh:0003h    P MOV SI, 0FF3
4AE6h  bf ae 4b             FCAEh:0006h    P MOV DI, 4BAE
4AE9h  b9 1c 00             FCAEh:0009h    P MOV CX, 001C
4AECh  f3 a4                FCAEh:000Ch    P REP MOVSB
4AEEh  1e                   FCAEh:000Eh    P PUSH DS
4AEFh  06                   FCAEh:000Fh    P PUSH ES
4AF0h  1f                   FCAFh:0000h    P POP DS
4AF1h  07                   FCAFh:0001h    P POP ES
4AF2h  b0 00                FCAFh:0002h    P MOV AL, 00
4AF4h  e8 a4 0a             FCAFh:0004h    P CALL 559B
4AF7h  c6 06 67 4b 00       FCAFh:0007h    P MOV BYTE [4B67], 00
4AFCh  e8 25 f8             FCAFh:000Ch    P CALL 4324
4AFFh  a0 5a 4b             FCAFh:000Fh    P MOV AL, [4B5A]
4B02h  3a 06 5b 4b          FCB0h:0002h    P CMP AL, BYTE [4B5B]
4B06h  75 12                FCB0h:0006h    P JNZ 4B1A
4B08h  b8 00 30             FCB0h:0008h    P MOV AX, 3000
4B0Bh  e8 30 cd             FCB0h:000Bh    P CALL 183E
4B0Eh  b8 4d 11             FCB0h:000Eh    P MOV AX, 114D
4B11h  b9 ff ff             FCB1h:0001h    P MOV CX, FFFF
4B14h  e8 42 ce             FCB1h:0004h    P CALL 1959
4B17h  e9 68 02             FCB1h:0007h    P JMPN 4D82
4B1Ah  b8 80 05             FCB1h:000Ah    P MOV AX, 0580
4B1Dh  a3 34 4b             FCB1h:000Dh    P MOV [4B34], AX
4B20h  a3 3d 4b             FCB2h:0000h    P MOV [4B3D], AX
4B23h  b8 e0 06             FCB2h:0003h    P MOV AX, 06E0
4B26h  a3 43 4b             FCB2h:0006h    P MOV [4B43], AX
4B29h  e8 c1 f2             FCB2h:0009h    P CALL 3DED
4B2Ch  c6 06 36 4b 00       FCB2h:000Ch    P MOV BYTE [4B36], 00
4B31h  c7 06 37 4b 00 00    FCB3h:0001h    P MOV WORD [4B37], 0000
4B37h  e8 42 f4             FCB3h:0007h    P CALL 3F7C
4B3Ah  0a c0                FCB3h:000Ah    P OR AL, AL
4B3Ch  74 03                FCB3h:000Ch    P JZ 4B41
4B3Eh  e9 41 02             FCB3h:000Eh    P JMPN 4D82
4B41h  9c                   FCB4h:0001h    P PUSHF
4B42h  fa                   FCB4h:0002h    P CLI
4B43h  8b 36 3d 4b          FCB4h:0003h    P MOV SI, WORD [4B3D]
4B47h  8b 3e 43 4b          FCB4h:0007h    P MOV DI, WORD [4B43]
4B4Bh  89 7c 06             FCB4h:000Bh    P MOV WORD [SI+06], DI
4B4Eh  89 36 fc 00          FCB4h:000Eh    P MOV WORD [00FC], SI
4B52h  c6 06 42 4b 00       FCB5h:0002h    P MOV BYTE [4B42], 00
4B57h  c7 06 3d 4b 00 00    FCB5h:0007h    P MOV WORD [4B3D], 0000
4B5Dh  c7 06 3f 4b 00 00    FCB5h:000Dh    P MOV WORD [4B3F], 0000
4B63h  c6 06 41 4b 00       FCB6h:0003h    P MOV BYTE [4B41], 00
4B68h  c7 06 43 4b 00 00    FCB6h:0008h    P MOV WORD [4B43], 0000
4B6Eh  c7 06 45 4b 00 00    FCB6h:000Eh    P MOV WORD [4B45], 0000
4B74h  c7 06 37 4b 00 00    FCB7h:0004h    P MOV WORD [4B37], 0000
4B7Ah  c7 06 39 4b 00 00    FCB7h:000Ah    P MOV WORD [4B39], 0000
4B80h  c7 06 3b 4b 00 00    FCB8h:0000h    P MOV WORD [4B3B], 0000
4B86h  9d                   FCB8h:0006h    P POPF
4B87h  b8 10 00             FCB8h:0007h    P MOV AX, 0010
4B8Ah  e8 5c ef             FCB8h:000Ah    P CALL 3AE9
4B8Dh  c6 06 6a 4b 00       FCB8h:000Dh    P MOV BYTE [4B6A], 00
4B92h  06                   FCB9h:0002h    P PUSH ES
4B93h  2e a1 02 00          FCB9h:0003h    P MOV AX, [CS:0002]
4B97h  8e c0                FCB9h:0007h    P MOV ES, AX
4B99h  26 c7 06 35 01 00 00 FCB9h:0009h    P MOV WORD [ES:0135], 0000
4BA0h  07                   FCBAh:0000h    P POP ES
4BA1h  b8 02 02             FCBAh:0001h    P MOV AX, 0202
4BA4h  e8 97 cc             FCBAh:0004h    P CALL 183E
4BA7h  b8 51 0e             FCBAh:0007h    P MOV AX, 0E51
4BAAh  b9 31 00             FCBAh:000Ah    P MOV CX, 0031
4BADh  e8 a9 cd             FCBAh:000Dh    P CALL 1959
4BB0h  b8 1c 02             FCBBh:0000h    P MOV AX, 021C
4BB3h  e8 88 cc             FCBBh:0003h    P CALL 183E
4BB6h  e8 f9 fe             FCBBh:0006h    P CALL 4AB2
4BB9h  33 c0                FCBBh:0009h    P XOR AX, AX
4BBBh  50                   FCBBh:000Bh    P PUSH AX
4BBCh  b8 2e 02             FCBBh:000Ch    P MOV AX, 022E
4BBFh  e8 7c cc             FCBBh:000Fh    P CALL 183E
4BC2h  e8 d5 f7             FCBCh:0002h    P CALL 439A
4BC5h  b0 01                FCBCh:0005h    P MOV AL, 01
4BC7h  a2 59 4b             FCBCh:0007h    P MOV [4B59], AL
4BCAh  06                   FCBCh:000Ah    P PUSH ES
4BCBh  2e a1 02 00          FCBCh:000Bh    P MOV AX, [CS:0002]
4BCFh  8e c0                FCBCh:000Fh    P MOV ES, AX
4BD1h  26 a1 35 01          FCBDh:0001h    P MOV AX, [ES:0135]
4BD5h  07                   FCBDh:0005h    P POP ES
4BD6h  c7 06 4f 4b 7d 00    FCBDh:0006h    P MOV WORD [4B4F], 007D
4BDCh  01 06 4f 4b          FCBDh:000Ch    P ADD WORD [4B4F], AX
4BE0h  e8 55 ef             FCBEh:0000h    P CALL 3B38
4BE3h  0a c0                FCBEh:0003h    P OR AL, AL
4BE5h  58                   FCBEh:0005h    P POP AX
4BE6h  74 16                FCBEh:0006h    P JZ 4BFE
4BE8h  40                   FCBEh:0008h    P INC AX
4BE9h  50                   FCBEh:0009h    P PUSH AX
4BEAh  e8 4b cd             FCBEh:000Ah    P CALL 1938
4BEDh  9c                   FCBEh:000Dh    P PUSHF
4BEEh  1e                   FCBEh:000Eh    P PUSH DS
4BEFh  33 c0                FCBEh:000Fh    P XOR AX, AX
4BF1h  8e d8                FCBFh:0001h    P MOV DS, AX
4BF3h  b8 78 00             FCBFh:0003h    P MOV AX, 0078
4BF6h  e8 90 d6             FCBFh:0006h    P CALL 2289
4BF9h  1f                   FCBFh:0009h    P POP DS
4BFAh  9d                   FCBFh:000Ah    P POPF
4BFBh  58                   FCBFh:000Bh    P POP AX
4BFCh  eb bd                FCBFh:000Ch    P JMPS 4BBB
4BFEh  c6 06 c8 4b ff       FCBFh:000Eh    P MOV BYTE [4BC8], FF
4C03h  b8 02 02             FCC0h:0003h    P MOV AX, 0202
4C06h  e8 35 cc             FCC0h:0006h    P CALL 183E
4C09h  b8 82 0e             FCC0h:0009h    P MOV AX, 0E82
4C0Ch  b9 31 00             FCC0h:000Ch    P MOV CX, 0031
4C0Fh  e8 47 cd             FCC0h:000Fh    P CALL 1959
4C12h  b8 1b 02             FCC1h:0002h    P MOV AX, 021B
4C15h  e8 26 cc             FCC1h:0005h    P CALL 183E
4C18h  e8 97 fe             FCC1h:0008h    P CALL 4AB2
4C1Bh  e8 ea fa             FCC1h:000Bh    P CALL 4708
4C1Eh  e8 7e f8             FCC1h:000Eh    P CALL 449F
4C21h  0a c0                FCC2h:0001h    P OR AL, AL
4C23h  74 03                FCC2h:0003h    P JZ 4C28
4C25h  e9 5a 01             FCC2h:0005h    P JMPN 4D82
4C28h  e8 a9 fc             FCC2h:0008h    P CALL 48D4
4C2Bh  0a c0                FCC2h:000Bh    P OR AL, AL
4C2Dh  74 03                FCC2h:000Dh    P JZ 4C32
4C2Fh  e9 50 01             FCC2h:000Fh    P JMPN 4D82
4C32h  e8 d2 fb             FCC3h:0002h    P CALL 4807
4C35h  e8 67 f8             FCC3h:0005h    P CALL 449F
4C38h  0a c0                FCC3h:0008h    P OR AL, AL
4C3Ah  74 03                FCC3h:000Ah    P JZ 4C3F
4C3Ch  e9 43 01             FCC3h:000Ch    P JMPN 4D82
4C3Fh  e8 fc fc             FCC3h:000Fh    P CALL 493E
4C42h  0a c0                FCC4h:0002h    P OR AL, AL
4C44h  74 0f                FCC4h:0004h    P JZ 4C55
4C46h  80 3e 9c 4b 00       FCC4h:0006h    P CMP BYTE [4B9C], 00
4C4Bh  c6 06 9c 4b 00       FCC4h:000Bh    P MOV BYTE [4B9C], 00
4C50h  75 e0                FCC5h:0000h    P JNZ 4C32
4C52h  e9 2d 01             FCC5h:0002h    P JMPN 4D82
4C55h  e8 7f fb             FCC5h:0005h    P CALL 47D7
4C58h  e8 44 f8             FCC5h:0008h    P CALL 449F
4C5Bh  0a c0                FCC5h:000Bh    P OR AL, AL
4C5Dh  74 03                FCC5h:000Dh    P JZ 4C62
4C5Fh  e9 20 01             FCC5h:000Fh    P JMPN 4D82
4C62h  e8 b6 fc             FCC6h:0002h    P CALL 491B
4C65h  0a c0                FCC6h:0005h    P OR AL, AL
4C67h  74 03                FCC6h:0007h    P JZ 4C6C
4C69h  e9 16 01             FCC6h:0009h    P JMPN 4D82
4C6Ch  e8 34 fb             FCC6h:000Ch    P CALL 47A3
4C6Fh  e8 2d f8             FCC6h:000Fh    P CALL 449F
4C72h  0a c0                FCC7h:0002h    P OR AL, AL
4C74h  74 03                FCC7h:0004h    P JZ 4C79
4C76h  e9 09 01             FCC7h:0006h    P JMPN 4D82
4C79h  e8 7c fc             FCC7h:0009h    P CALL 48F8
4C7Ch  0a c0                FCC7h:000Ch    P OR AL, AL
4C7Eh  74 03                FCC7h:000Eh    P JZ 4C83
4C80h  e9 ff 00             FCC8h:0000h    P JMPN 4D82
4C83h  c6 06 74 4b 00       FCC8h:0003h    P MOV BYTE [4B74], 00
4C88h  b8 00 03             FCC8h:0008h    P MOV AX, 0300
4C8Bh  e8 b0 cb             FCC8h:000Bh    P CALL 183E
4C8Eh  b0 2a                FCC8h:000Eh    P MOV AL, 2A
4C90h  e8 ca cb             FCC9h:0000h    P CALL 185D
4C93h  80 3e 74 4b 01       FCC9h:0003h    P CMP BYTE [4B74], 01
4C98h  74 17                FCC9h:0008h    P JZ 4CB1
4C9Ah  e8 c3 fb             FCC9h:000Ah    P CALL 4860
4C9Dh  e8 ff f7             FCC9h:000Dh    P CALL 449F
4CA0h  0a c0                FCCAh:0000h    P OR AL, AL
4CA2h  74 03                FCCAh:0002h    P JZ 4CA7
4CA4h  e9 db 00             FCCAh:0004h    P JMPN 4D82
4CA7h  e8 d3 fc             FCCAh:0007h    P CALL 497D
4CAAh  0a c0                FCCAh:000Ah    P OR AL, AL
4CACh  74 e0                FCCAh:000Ch    P JZ 4C8E
4CAEh  e9 d1 00             FCCAh:000Eh    P JMPN 4D82
4CB1h  e8 e8 fb             FCCBh:0001h    P CALL 489C
4CB4h  e8 e8 f7             FCCBh:0004h    P CALL 449F
4CB7h  0a c0                FCCBh:0007h    P OR AL, AL
4CB9h  74 03                FCCBh:0009h    P JZ 4CBE
4CBBh  e9 c4 00             FCCBh:000Bh    P JMPN 4D82
4CBEh  e8 62 fd             FCCBh:000Eh    P CALL 4A23
4CC1h  0a c0                FCCCh:0001h    P OR AL, AL
4CC3h  74 03                FCCCh:0003h    P JZ 4CC8
4CC5h  e9 ba 00             FCCCh:0005h    P JMPN 4D82
4CC8h  e8 96 fa             FCCCh:0008h    P CALL 4761
4CCBh  e8 d1 f7             FCCCh:000Bh    P CALL 449F
4CCEh  0a c0                FCCCh:000Eh    P OR AL, AL
4CD0h  74 03                FCCDh:0000h    P JZ 4CD5
4CD2h  e9 ad 00             FCCDh:0002h    P JMPN 4D82
4CD5h  e8 1f fc             FCCDh:0005h    P CALL 48F7
4CD8h  b8 80 00             FCCDh:0008h    P MOV AX, 0080
4CDBh  e8 0b ee             FCCDh:000Bh    P CALL 3AE9
4CDEh  b9 64 00             FCCDh:000Eh    P MOV CX, 0064
4CE1h  e2 fe                FCCEh:0001h    P LOOP 4CE1
4CE3h  b9 64 00             FCCEh:0003h    P MOV CX, 0064
4CE6h  e4 20                FCCEh:0006h    P IN AL, 20
4CE8h  e2 fc                FCCEh:0008h    P LOOP 4CE6
4CEAh  a0 ad 4b             FCCEh:000Ah    P MOV AL, [4BAD]
4CEDh  3c ff                FCCEh:000Dh    P CMP AL, FF
4CEFh  75 57                FCCEh:000Fh    P JNZ 4D48
4CF1h  1e                   FCCFh:0001h    P PUSH DS
4CF2h  2e a1 02 00          FCCFh:0002h    P MOV AX, [CS:0002]
4CF6h  8e d8                FCCFh:0006h    P MOV DS, AX
4CF8h  a1 3c 01             FCCFh:0008h    P MOV AX, [013C]
4CFBh  1f                   FCCFh:000Bh    P POP DS
4CFCh  8e d0                FCCFh:000Ch    P MOV SS, AX
4CFEh  bc fe ff             FCCFh:000Eh    P MOV SP, FFFE
4D01h  a1 9f 4b             FCD0h:0001h    P MOV AX, [4B9F]
4D04h  50                   FCD0h:0004h    P PUSH AX
4D05h  a1 9d 4b             FCD0h:0005h    P MOV AX, [4B9D]
4D08h  50                   FCD0h:0008h    P PUSH AX
4D09h  a1 a1 4b             FCD0h:0009h    P MOV AX, [4BA1]
4D0Ch  50                   FCD0h:000Ch    P PUSH AX
4D0Dh  a1 ab 4b             FCD0h:000Dh    P MOV AX, [4BAB]
4D10h  50                   FCD1h:0000h    P PUSH AX
4D11h  b8 00 3a             FCD1h:0001h    P MOV AX, 3A00
4D14h  8e c0                FCD1h:0004h    P MOV ES, AX
4D16h  b1 04                FCD1h:0006h    P MOV CL, 04
4D18h  bb 00 60             FCD1h:0008h    P MOV BX, 6000
4D1Bh  d3 eb                FCD1h:000Bh    P SHR BX, CL
4D1Dh  03 c3                FCD1h:000Dh    P ADD AX, BX
4D1Fh  8e d8                FCD1h:000Fh    P MOV DS, AX

; --- [DATA] 4D20h-4D2Fh  (fysisk FCD20h-FCD2Fh, 16 B)  nået R=0 P=8  MOV=48% CTRL=0% DB=0% 1B=22% sjelden=0% FF=0% top=21% dist=65% ascii=12% memMOV=0% avgL=2.1 R=0% n=23 [statistik over 4D10h-4D3Fh] ---
4D20h  d8 bf 00 00 be 00 00 fc 59 fa 51 b9 00 04 f3 a4 |........Y.Q.....|

; --- [UKLAR] 4D30h-4D3Fh  (fysisk FCD30h-FCD3Fh, 16 B)  nået R=0 P=7  MOV=33% CTRL=4% DB=0% 1B=38% sjelden=0% FF=2% top=17% dist=65% ascii=12% memMOV=12% avgL=2.1 R=0% n=24 [statistik over 4D20h-4D4Fh] ---
4D30h  83 fe 00             FCD3h:0000h    P ? CMP SI, +00
4D33h  75 0e                FCD3h:0003h    P ? JNZ 4D43
4D35h  8c d8                FCD3h:0005h    P ? MOV AX, DS
4D37h  05 00 10             FCD3h:0007h    P ? ADD AX, 1000
4D3Ah  8e d8                FCD3h:000Ah    P ? MOV DS, AX
4D3Ch  8c c0                FCD3h:000Ch    P ? MOV AX, ES
4D3Eh  05 00 10             FCD3h:000Eh    P ? ADD AX, 1000

; --- [KODE] 4D40h-4D5Fh  (fysisk FCD40h-FCD5Fh, 32 B)  nået R=0 P=9  MOV=48% CTRL=5% DB=0% 1B=24% sjelden=0% FF=2% top=12% dist=60% ascii=17% memMOV=10% avgL=2.3 R=0% n=21 [statistik over 4D30h-4D5Fh] ---
4D41h  8e c0                FCD4h:0001h    P MOV ES, AX
4D43h  59                   FCD4h:0003h    P POP CX
4D44h  e2 e4                FCD4h:0004h    P LOOP 4D2A
4D46h  1f                   FCD4h:0006h    P POP DS
4D47h  cb                   FCD4h:0007h    P RETF
4D48h  1e                   FCD4h:0008h    P PUSH DS
4D49h  07                   FCD4h:0009h    P POP ES
4D4Ah  8e 1e a1 4b          FCD4h:000Ah    P MOV DS, WORD [4BA1]
4D4Eh  26 ff 2e 9d 4b       FCD4h:000Eh    P JMPF WORD [ES:4B9D]
4D53h  b8 40 00 8e d8 b8 00 44 8e c0 b9 03 00          ? |.@.....D.....|

; --- [DATA] 4D60h-4D6Fh  (fysisk FCD60h-FCD6Fh, 16 B)  intet nået  MOV=68% CTRL=0% DB=0% 1B=11% sjelden=0% FF=0% top=23% dist=52% ascii=15% memMOV=0% avgL=2.4 R=0% n=19 [statistik over 4D50h-4D7Fh] ---
4D60h  51 be 00 00 bf 00 00 b9 00 80 f3 a5 8c c0 05 00 |Q...............|

; --- [KODE] 4D70h-4DCFh  (fysisk FCD70h-FCDCFh, 96 B)  nået R=0 P=6  MOV=60% CTRL=5% DB=0% 1B=10% sjelden=0% FF=0% top=21% dist=56% ascii=12% memMOV=8% avgL=2.5 R=0% n=20 [statistik over 4D60h-4D8Fh] ---
4D70h  10 8e c0 8c d8 05 00 10 8e d8 59 e2 e3 b8 00 3a ? |..........Y....:|
4D80h  8e d8                                           ? |..|
4D82h  b8 80 00             FCD8h:0002h    P MOV AX, 0080
4D85h  e8 61 ed             FCD8h:0005h    P CALL 3AE9
4D88h  b9 64 00             FCD8h:0008h    P MOV CX, 0064
4D8Bh  e2 fe                FCD8h:000Bh    P LOOP 4D8B
4D8Dh  c6 06 2a 00 00       FCD8h:000Dh    P MOV BYTE [002A], 00
4D92h  c3                   FCD9h:0002h    P RETN
4D93h  33 c0 8e c0 26 a1 52 00 48 b1 0c d3 e0 05 00 0a ? |3...&.R.H.......|
4DA3h  26 a3 00 03 8e c0 8e d8 fa ba 02 00 b0 fd ee ba ? |&...............|
4DB3h  22 ff b8 00 80 ef 1e 06 fc 33 c0 8e c0 bf 80 03 ? |"........3......|
4DC3h  b8 91 3a ab 8c c8 ab b8 91 3a ab 8c c8          ? |..:......:...|

; --- [UKLAR] 4DD0h-4DDFh  (fysisk FCDD0h-FCDDFh, 16 B)  intet nået  MOV=55% CTRL=5% DB=0% 1B=40% sjelden=0% FF=0% top=12% dist=44% ascii=19% memMOV=36% avgL=2.6 R=0% n=20 [statistik over 4DC0h-4DEFh] ---
4DD0h  ab b8 91 3a ab 8c c8 ab e8 5b 01 07 1f c7 06 37 ? |...:.....[.....7|

; --- [KODE] 4DE0h-4EAFh  (fysisk FCDE0h-FCEAFh, 208 B)  nået R=0 P=18  MOV=60% CTRL=7% DB=0% 1B=33% sjelden=0% FF=0% top=27% dist=46% ascii=21% memMOV=78% avgL=3.5 R=0% n=15 [statistik over 4DD0h-4DFFh] ---
4DE0h  00 80 00 c7 06 39 00 40 00 c7 06 3b 00 40 00 c7 ? |.....9.@...;.@..|
4DF0h  06 3d 00 00 00 c6 06 3f 00 00 c6 06 40 00 00 c7 ? |.=.....?....@...|
4E00h  06 42 00 00 00 bb 44 00 c7 07 40 00 c7 47 02 00 ? |.B....D...@..G..|
4E10h  00 c6 47 03 00 c6 06 49 00 00 c7 06 4a 00 40 00 ? |..G....I....J.@.|
4E20h  1e 8c c8 8e d8 ba 92 39 e8 2a 02 1f b0 08 e8 37 ? |.......9.*.....7|
4E30h  01 e8 52 01 e8 23 03 3d ff ff 75 1a b8 01 30 e8 ? |..R..#.=..u...0.|
4E40h  fc c9 b8 c6 0e b9 11 00 e8 0e cb b8 00 3a 8e d8 ? |.............:..|
4E50h  c6 06 2a 00 00 c3 e8 81 02 33 c0 8e c0 26 a1 00 ? |..*......3...&..|
4E60h  03 8e c0 26 a1 35 00 8e d8 26 ff 2e 31 00       ? |...&.5...&..1.|
4E6Eh  ba be 39             FCE6h:000Eh    P MOV DX, 39BE
4E71h  1e                   FCE7h:0001h    P PUSH DS
4E72h  8c c8                FCE7h:0002h    P MOV AX, CS
4E74h  8e d8                FCE7h:0004h    P MOV DS, AX
4E76h  e8 dc 01             FCE7h:0006h    P CALL 5055
4E79h  eb 18                FCE7h:0009h    P JMPS 4E93
4E7Bh  ba fa 39 1e 8c c8 8e d8 e8 cf 01 eb 0b          ? |..9..........|
4E88h  ba ec 39             FCE8h:0008h    P MOV DX, 39EC
4E8Bh  1e                   FCE8h:000Bh    P PUSH DS
4E8Ch  8c c8                FCE8h:000Ch    P MOV AX, CS
4E8Eh  8e d8                FCE8h:000Eh    P MOV DS, AX
4E90h  e8 c2 01             FCE9h:0000h    P CALL 5055
4E93h  ba d0 39             FCE9h:0003h    P MOV DX, 39D0
4E96h  e8 bc 01             FCE9h:0006h    P CALL 5055
4E99h  1f                   FCE9h:0009h    P POP DS
4E9Ah  33 c0                FCE9h:000Ah    P XOR AX, AX
4E9Ch  8e c0                FCE9h:000Ch    P MOV ES, AX
4E9Eh  b8 ff ff             FCE9h:000Eh    P MOV AX, FFFF
4EA1h  c3                   FCEAh:0001h    P RETN
4EA2h  0c 52 43 37 35 30 20 56 32 34 20 44 4f 57       ? |.RC750 V24 DOW|

; --- [DATA] 4EB0h-4F1Fh  (fysisk FCEB0h-FCF1Fh, 112 B)  nået R=0 P=39  MOV=0% CTRL=4% DB=0% 1B=64% sjelden=4% FF=2% top=12% dist=60% ascii=90% memMOV=0% avgL=1.7 R=0% n=28 [statistik over 4EA0h-4ECFh] ---
4EB0h  4e 4c 49 4e 45 20 4c 4f 41 44 45 52 20 20 56 45 |NLINE LOADER  VE|
4EC0h  52 2e 20 38 33 2e 31 30 2e 30 36 0d 0a 24 42 41 |R. 83.10.06..$BA|
4ED0h  44 20 46 49 4c 45 20 48 45 41 44 45 52 0a 0d 24 |D FILE HEADER..$|
4EE0h  56 32 34 20 44 4f 57 4e 4c 49 4e 45 20 4c 4f 41 |V24 DOWNLINE LOA|
4EF0h  44 20 41 42 4f 52 54 45 44 0d 0a 24 52 45 41 44 |D ABORTED..$READ|
4F00h  20 45 52 52 4f 52 53 0d 0a 24 43 4f 4d 4d 55 4e | ERRORS..$COMMUN|
4F10h  49 43 41 54 49 4f 4e 20 45 52 52 4f 52 0d 0a 24 |ICATION ERROR..$|

; --- [UKLAR] 4F20h-4F3Fh  (fysisk FCF20h-FCF3Fh, 32 B)  nået R=0 P=15  MOV=0% CTRL=0% DB=0% 1B=52% sjelden=0% FF=4% top=8% dist=65% ascii=38% memMOV=0% avgL=1.8 R=0% n=27 [statistik over 4F10h-4F3Fh] ---
4F20h  18 14                FCF2h:0000h    P ? SBB BYTE [SI], DL
4F22h  4c                   FCF2h:0002h    P ? DEC SP
4F23h  05 ea 01             FCF2h:0003h    P ? ADD AX, 01EA
4F26h  00 03                FCF2h:0006h    P ? ADD BYTE [BP+DI], AL
4F28h  c1 ff 18             FCF2h:0008h    P ? SAR DI, 18
4F2Bh  14 4c                FCF2h:000Bh    P ? ADC AL, 4C
4F2Dh  05 ea 02             FCF2h:000Dh    P ? ADD AX, 02EA
4F30h  30 01                FCF3h:0000h    P ? XOR BYTE [BX+DI], AL
4F32h  00 03                FCF3h:0002h    P ? ADD BYTE [BP+DI], AL
4F34h  c1 ff ba             FCF3h:0004h    P ? SAR DI, BA
4F37h  40                   FCF3h:0007h    P ? INC AX
4F38h  00 b8 1a 00          FCF3h:0008h    P ? ADD BYTE [BX+SI+001A], BH
4F3Ch  ee                   FCF3h:000Ch    P ? OUT DX, AL
4F3Dh  86 c4                FCF3h:000Dh    P ? XCHG AH, AL
4F3Fh  ee                   FCF3h:000Fh    P ? OUT DX, AL

; --- [KODE] 4F40h-4FDFh  (fysisk FCF40h-FCFDFh, 160 B)  nået R=0 P=53  MOV=22% CTRL=0% DB=0% 1B=30% sjelden=0% FF=4% top=15% dist=62% ascii=17% memMOV=20% avgL=2.2 R=0% n=23 [statistik over 4F30h-4F5Fh] ---
4F40h  86 c4                FCF4h:0000h    P XCHG AH, AL
4F42h  83 c2 02             FCF4h:0002h    P ADD DX, +02
4F45h  ee                   FCF4h:0005h    P OUT DX, AL
4F46h  86 c4                FCF4h:0006h    P XCHG AH, AL
4F48h  ee                   FCF4h:0008h    P OUT DX, AL
4F49h  bf 10 3a             FCF4h:0009h    P MOV DI, 3A10
4F4Ch  ba 36 00             FCF4h:000Ch    P MOV DX, 0036
4F4Fh  b9 02 00             FCF4h:000Fh    P MOV CX, 0002
4F52h  2e 8a 85 00 00       FCF5h:0002h    P MOV AL, BYTE [CS:DI+0000]
4F57h  3c ff                FCF5h:0007h    P CMP AL, FF
4F59h  74 04                FCF5h:0009h    P JZ 4F5F
4F5Bh  ee                   FCF5h:000Bh    P OUT DX, AL
4F5Ch  47                   FCF5h:000Ch    P INC DI
4F5Dh  eb f3                FCF5h:000Dh    P JMPS 4F52
4F5Fh  bf 1a 3a             FCF5h:000Fh    P MOV DI, 3A1A
4F62h  ba 34 00             FCF6h:0002h    P MOV DX, 0034
4F65h  e2 eb                FCF6h:0005h    P LOOP 4F52
4F67h  c3                   FCF6h:0007h    P RETN
4F68h  50                   FCF6h:0008h    P PUSH AX
4F69h  52                   FCF6h:0009h    P PUSH DX
4F6Ah  86 c4                FCF6h:000Ah    P XCHG AH, AL
4F6Ch  ba 34 00             FCF6h:000Ch    P MOV DX, 0034
4F6Fh  b0 10                FCF6h:000Fh    P MOV AL, 10
4F71h  ee                   FCF7h:0001h    P OUT DX, AL
4F72h  ec                   FCF7h:0002h    P IN AL, DX
4F73h  24 04                FCF7h:0003h    P AND AL, 04
4F75h  74 f5                FCF7h:0005h    P JZ 4F6C
4F77h  86 c4                FCF7h:0007h    P XCHG AH, AL
4F79h  ba 30 00             FCF7h:0009h    P MOV DX, 0030
4F7Ch  ee                   FCF7h:000Ch    P OUT DX, AL
4F7Dh  ba 34 00             FCF7h:000Dh    P MOV DX, 0034
4F80h  b0 28                FCF8h:0000h    P MOV AL, 28
4F82h  ee                   FCF8h:0002h    P OUT DX, AL
4F83h  5a                   FCF8h:0003h    P POP DX
4F84h  58                   FCF8h:0004h    P POP AX
4F85h  c3                   FCF8h:0005h    P RETN
4F86h  52                   FCF8h:0006h    P PUSH DX
4F87h  ba 34 00             FCF8h:0007h    P MOV DX, 0034
4F8Ah  ec                   FCF8h:000Ah    P IN AL, DX
4F8Bh  a8 01                FCF8h:000Bh    P TEST AL, 01
4F8Dh  74 fb                FCF8h:000Dh    P JZ 4F8A
4F8Fh  ba 30 00             FCF8h:000Fh    P MOV DX, 0030
4F92h  ec                   FCF9h:0002h    P IN AL, DX
4F93h  5a                   FCF9h:0003h    P POP DX
4F94h  c3                   FCF9h:0004h    P RETN
4F95h  33 c0 33 db 8b d8 1f 5e 5c 8e d6 cf fa 8c d6 8b ? |3.3....^\.......|
4FA5h  fc 33 c0 8e c0 26 a1 00 03 8e c0 8e d0 bc 00 5f ? |.3...&........._|
4FB5h  57 56 1e 80 f9 3b 7f d8 32 ed 8b f9 d1 e7 2e ff ? |WV...;..2.......|
4FC5h  95 bb 3a e9 ce ff 85 3a 33 3b 3c 3b 85 3a 85 3a ? |..:....:3;<;.:.:|
4FD5h  85 3a 85 3a 85 3a 85 3a                         ? |.:.:.:.:|
4FDDh  45                   FCFDh:000Dh    P INC BP
4FDEh  3b 55 3b             FCFDh:000Eh    P CMP DX, WORD [DI+3B]

; --- [DATA] 4FE0h-502Fh  (fysisk FCFE0h-FD02Fh, 80 B)  nået R=0 P=28  MOV=0% CTRL=0% DB=0% 1B=12% sjelden=0% FF=0% top=33% dist=23% ascii=54% memMOV=0% avgL=2.8 R=0% n=17 [statistik over 4FD0h-4FFFh] ---
4FE0h  3b 90 3b 93 3b 85 3a 85 3a 9f 3b ca 3b 85 3a 85 |;.;.;.:.:.;.;.:.|
4FF0h  3a 85 3a d5 3b 85 3a 85 3a 85 3a 85 3a 85 3a f4 |:.:.;.:.:.:.:.:.|
5000h  3b 85 3a 85 3a 85 3a 85 3a 85 3a 85 3a 85 3a 85 |;.:.:.:.:.:.:.:.|
5010h  3a fa 3b 85 3a 85 3a 85 3a 85 3a 85 3a 85 3a 85 |:.;.:.:.:.:.:.:.|
5020h  3a 85 3a 85 3a 13 3c 85 3a 85 3a 85 3a 98 3b 85 |:.:.:.<.:.:.:.;.|

; --- [KODE] 5030h-549Fh  (fysisk FD030h-FD49Fh, 1136 B)  nået R=0 P=300  MOV=5% CTRL=21% DB=0% 1B=16% sjelden=0% FF=4% top=25% dist=40% ascii=46% memMOV=0% avgL=2.5 R=0% n=19 [statistik over 5020h-504Fh] ---
5030h  3a 14                FD03h:0000h    P CMP DL, BYTE [SI]
5032h  3c 85                FD03h:0002h    P CMP AL, 85
5034h  3a 85 3a 85          FD03h:0004h    P CMP AL, BYTE [DI-7AC6]
5038h  3a 1a                FD03h:0008h    P CMP BL, BYTE [BP+SI]
503Ah  3c 85                FD03h:000Ah    P CMP AL, 85
503Ch  3a 40 3c             FD03h:000Ch    P CMP AL, BYTE [BX+SI+3C]
503Fh  85 3a                FD03h:000Fh    P TEST WORD [BP+SI], DI
5041h  4a                   FD04h:0001h    P DEC DX
5042h  3c b0                FD04h:0002h    P CMP AL, B0
5044h  07                   FD04h:0004h    P POP ES
5045h  e8 20 ff             FD04h:0005h    P CALL 4F68
5048h  e8 3b ff             FD04h:0008h    P CALL 4F86
504Bh  c3                   FD04h:000Bh    P RETN
504Ch  8a c2                FD04h:000Ch    P MOV AL, DL
504Eh  e8 17 ff             FD04h:000Eh    P CALL 4F68
5051h  e8 32 ff             FD05h:0001h    P CALL 4F86
5054h  c3                   FD05h:0004h    P RETN
5055h  8b f2                FD05h:0005h    P MOV SI, DX
5057h  8a 14                FD05h:0007h    P MOV DL, BYTE [SI]
5059h  80 fa 24             FD05h:0009h    P CMP DL, 24
505Ch  74 06                FD05h:000Ch    P JZ 5064
505Eh  e8 eb ff             FD05h:000Eh    P CALL 504C
5061h  46                   FD06h:0001h    P INC SI
5062h  eb f3                FD06h:0002h    P JMPS 5057
5064h  c3                   FD06h:0004h    P RETN
5065h  8b fa b0 06 e8 fc fe 8a 05 e8 f7 fe 47 e8 11 ff ? |............G...|
5075h  8a c8 32 ed 88 05 0a c0 74 09 47 e8 03 ff 88 05 ? |..2.....t.G.....|
5085h  47 e2 f8 c3 b9 80 00 32 db e8 f5 fe 88 05 02 d8 ? |G......2........|
5095h  47 e2 f6 e8 eb fe 02 d8 8a c3 c3 33 c0 c3 b0 30 ? |G..........3...0|
50A5h  b4 14 c3 b9 02 00 b8 ff ff c3 8b f2 b0 01 e8 b2 ? |................|
50B5h  fe b9 0c 00                                     ? |....|
50B9h  8a 04                FD0Bh:0009h    P MOV AL, BYTE [SI]
50BBh  e8 aa fe             FD0Bh:000Bh    P CALL 4F68
50BEh  46                   FD0Bh:000Eh    P INC SI
50BFh  e2 f8                FD0Bh:000Fh    P LOOP 50B9
50C1h  e8 c2 fe             FD0Ch:0001h    P CALL 4F86
50C4h  3c ff                FD0Ch:0004h    P CMP AL, FF
50C6h  74 0d                FD0Ch:0006h    P JZ 50D5
50C8h  b9 14 00             FD0Ch:0008h    P MOV CX, 0014
50CBh  32 c0                FD0Ch:000Bh    P XOR AL, AL
50CDh  88 04                FD0Ch:000Dh    P MOV BYTE [SI], AL
50CFh  46                   FD0Ch:000Fh    P INC SI
50D0h  e2 fb                FD0Dh:0000h    P LOOP 50CD
50D2h  33 c0                FD0Dh:0002h    P XOR AX, AX
50D4h  c3                   FD0Dh:0004h    P RETN
50D5h  b0 ff                FD0Dh:0005h    P MOV AL, FF
50D7h  32 e4                FD0Dh:0007h    P XOR AH, AH
50D9h  c3                   FD0Dh:0009h    P RETN
50DAh  b0 05 e8 89 fe e8 a4 fe 32 e4 c3 26 c5 3e 37 00 ? |........2..&.>7.|
50EAh  b0 03 e8 79 fe e8 94 fe 3c 00 75 0b e8 90 ff 0a ? |...y....<.u.....|
50FAh  c0 74 03 e9 7b fd c3 32 e4 c3 26 89 16 37 00 c3 ? |.t..{..2..&..7..|
510Ah  8b fa b0 02 e8 57 fe e8 72 fe 88 45 21 e8 6c fe ? |.....W..r..E!.l.|
511Ah  88 45 22 32 c0 88 45 23 c3 c3 26 89 16 39 00 c3 ? |.E"2..E#..&..9..|
512Ah  8b f2 26 a1 4a 00 89 04 03 44 02 06 50 33 c0 8e ? |..&.J....D..P3..|
513Ah  c0 58 26 3b 06 00 03 07 73 07 26 a3 4a 00 33 c0 ? |.X&;....s.&.J.3.|
514Ah  c3 b0 ff 32 e4 c3 b8 40 00 26 a3 4a 00 33 c0 c3 ? |...2...@.&.J.3..|
515Ah  8c c0 8e d8 bf 4c 00 b0 03 e8 02 fe e8 1d fe 3c ? |.....L.........<|
516Ah  00 74 07 e9 18 fd 8c c0 8e d8 e8 12 ff 0a c0 74 ? |.t.............t|
517Ah  03 e9 fd fc bf 4c 00 33 c0 c6 06 49 00 00 03 45 ? |.....L.3...I...E|
518Ah  01 fe 06 49 00 83 c7 09 80 3d 00 75 f1 ba 44 00 ? |...I.....=.u..D.|
519Ah  8b da 89 47 02 e8 88 ff 0a c0 74 03 e9 7e 01 26 ? |...G......t..~.&|
51AAh  c5 3e 42 00 b0 03 e8 b5 fd e8 d0 fd 3c ff 75 03 ? |.>B.........<.u.|
51BAh  e9 cb fc             FD1Bh:000Ah    P JMPN 4E88
51BDh  3c 01 74 0a e8 c5 fe 0a c0 74 e6 e9 b0 fc 26 80 ? |<.t......t....&.|
51CDh  3e 49 00 01 74 03 e9 41 00 26 a1 44 00 26 a3 33 ? |>I..t..A.&.D.&.3|
51DDh  00 26 c7 06 31 00 00 01 26 a3 35 00 8e d8 e8 49 ? |.&..1...&.5....I|
51EDh  01 26 8b 44 01 89 05 89 45 06 26 a1 44 00 89 45 ? |.&.D....E.&.D..E|
51FDh  03 89 45 09 c6 45 05 01 c6 45 0b 01 e8 0b 01 83 ? |..E..E...E......|
520Dh  c7 06 e8 05 01 26 a1 44 00                      ? |.....&.D.|
5216h  c3                   FD21h:0006h    P RETN
5217h  be 4c 00             FD21h:0007h    P MOV SI, 004C
521Ah  26 8a 04             FD21h:000Ah    P MOV AL, BYTE [ES:SI]
521Dh  3c 01                FD21h:000Dh    P CMP AL, 01
521Fh  74 06                FD21h:000Fh    P JZ 5227
5221h  83 c6 09             FD22h:0001h    P ADD SI, +09
5224h  e9 f0 ff             FD22h:0004h    P JMPN 5217
5227h  26 a1 44 00          FD22h:0007h    P MOV AX, [ES:0044]
522Bh  26 a3 33 00          FD22h:000Bh    P MOV [ES:0033], AX
522Fh  26 c7 06 31 00 00 00 FD22h:000Fh    P MOV WORD [ES:0031], 0000
5236h  26 8b 44 01          FD23h:0006h    P MOV AX, WORD [ES:SI+01]
523Ah  26 03 06 44 00       FD23h:000Ah    P ADD AX, WORD [ES:0044]
523Fh  a3 35 00             FD23h:000Fh    P MOV [0035], AX
5242h  8e d8                FD24h:0002h    P MOV DS, AX
5244h  e8 f0 00             FD24h:0004h    P CALL 5337
5247h  b2 01                FD24h:0007h    P MOV DL, 01
5249h  e8 94 00             FD24h:0009h    P CALL 52E0
524Ch  0a c0                FD24h:000Ch    P OR AL, AL
524Eh  74 03                FD24h:000Eh    P JZ 5253
5250h  e9 1b fc             FD25h:0000h    P JMPN 4E6E
5253h  26 8b 44 01          FD25h:0003h    P MOV AX, WORD [ES:SI+01]
5257h  89 05                FD25h:0007h    P MOV WORD [DI], AX
5259h  e8 bb 00             FD25h:0009h    P CALL 5317
525Ch  26 a1 44 00          FD25h:000Ch    P MOV AX, [ES:0044]
5260h  89 45 03             FD26h:0000h    P MOV WORD [DI+03], AX
5263h  b2 02                FD26h:0003h    P MOV DL, 02
5265h  e8 78 00             FD26h:0005h    P CALL 52E0
5268h  0a c0                FD26h:0008h    P OR AL, AL
526Ah  74 03                FD26h:000Ah    P JZ 526F
526Ch  e9 ff fb             FD26h:000Ch    P JMPN 4E6E
526Fh  26 8b 44 01          FD26h:000Fh    P MOV AX, WORD [ES:SI+01]
5273h  26 a3 3d 00          FD27h:0003h    P MOV [ES:003D], AX
5277h  bf 06 00             FD27h:0007h    P MOV DI, 0006
527Ah  89 05                FD27h:000Ah    P MOV WORD [DI], AX
527Ch  e8 98 00             FD27h:000Ch    P CALL 5317
527Fh  8c d8                FD27h:000Fh    P MOV AX, DS
5281h  89 45 03             FD28h:0001h    P MOV WORD [DI+03], AX
5284h  26 80 3e 49 00 02    FD28h:0004h    P CMP BYTE [ES:0049], 02
528Ah  75 03                FD28h:000Ah    P JNZ 528F
528Ch  8c d8                FD28h:000Ch    P MOV AX, DS
528Eh  c3                   FD28h:000Eh    P RETN
528Fh  26 fe 0e 49 00       FD28h:000Fh    P DEC BYTE [ES:0049]
5294h  26 fe 0e 49 00       FD29h:0004h    P DEC BYTE [ES:0049]
5299h  8c d8                FD29h:0009h    P MOV AX, DS
529Bh  26 03 06 3d 00       FD29h:000Bh    P ADD AX, WORD [ES:003D]
52A0h  26 a3 3d 00          FD2Ah:0000h    P MOV [ES:003D], AX
52A4h  b2 03                FD2Ah:0004h    P MOV DL, 03
52A6h  26 88 16 3f 00       FD2Ah:0006h    P MOV BYTE [ES:003F], DL
52ABh  bf 12 00             FD2Ah:000Bh    P MOV DI, 0012
52AEh  26 c6 06 40 00 06    FD2Ah:000Eh    P MOV BYTE [ES:0040], 06
52B4h  e8 29 00             FD2Bh:0004h    P CALL 52E0
52B7h  0a c0                FD2Bh:0007h    P OR AL, AL
52B9h  75 0a                FD2Bh:0009h    P JNZ 52C5
52BBh  e8 41 00             FD2Bh:000Bh    P CALL 52FF
52BEh  26 fe 0e 49 00       FD2Bh:000Eh    P DEC BYTE [ES:0049]
52C3h  74 18                FD2Ch:0003h    P JZ 52DD
52C5h  26 fe 0e 40 00       FD2Ch:0005h    P DEC BYTE [ES:0040]
52CAh  74 06                FD2Ch:000Ah    P JZ 52D2
52CCh  83 c7 06             FD2Ch:000Ch    P ADD DI, +06
52CFh  e9 e2 ff             FD2Ch:000Fh    P JMPN 52B4
52D2h  26 a0 49 00          FD2Dh:0002h    P MOV AL, [ES:0049]
52D6h  0a c0                FD2Dh:0006h    P OR AL, AL
52D8h  74 03                FD2Dh:0008h    P JZ 52DD
52DAh  e9 91 fb             FD2Dh:000Ah    P JMPN 4E6E
52DDh  8c d8                FD2Dh:000Dh    P MOV AX, DS
52DFh  c3                   FD2Dh:000Fh    P RETN
52E0h  32 f6                FD2Eh:0000h    P XOR DH, DH
52E2h  be 4c 00             FD2Eh:0002h    P MOV SI, 004C
52E5h  26 8a 04             FD2Eh:0005h    P MOV AL, BYTE [ES:SI]
52E8h  3a c2                FD2Eh:0008h    P CMP AL, DL
52EAh  74 10                FD2Eh:000Ah    P JZ 52FC
52ECh  fe c6                FD2Eh:000Ch    P INC DH
52EEh  80 fe 09             FD2Eh:000Eh    P CMP DH, 09
52F1h  74 06                FD2Fh:0001h    P JZ 52F9
52F3h  83 c6 09             FD2Fh:0003h    P ADD SI, +09
52F6h  e9 ec ff             FD2Fh:0006h    P JMPN 52E5
52F9h  b0 ff                FD2Fh:0009h    P MOV AL, FF
52FBh  c3                   FD2Fh:000Bh    P RETN
52FCh  32 c0                FD2Fh:000Ch    P XOR AL, AL
52FEh  c3                   FD2Fh:000Eh    P RETN
52FFh  26 8b 44 01          FD2Fh:000Fh    P MOV AX, WORD [ES:SI+01]
5303h  89 05                FD30h:0003h    P MOV WORD [DI], AX
5305h  e8 0f 00             FD30h:0005h    P CALL 5317
5308h  26 8b 1e 3d 00       FD30h:0008h    P MOV BX, WORD [ES:003D]
530Dh  89 5d 03             FD30h:000Dh    P MOV WORD [DI+03], BX
5310h  03 c3                FD31h:0000h    P ADD AX, BX
5312h  26 a3 3d 00          FD31h:0002h    P MOV [ES:003D], AX
5316h  c3                   FD31h:0006h    P RETN
5317h  51                   FD31h:0007h    P PUSH CX
5318h  f8                   FD31h:0008h    P CLC
5319h  b9 04 00             FD31h:0009h    P MOV CX, 0004
531Ch  d1 25                FD31h:000Ch    P SHL WORD [DI], 1
531Eh  d0 65 02             FD31h:000Eh    P SHL BYTE [DI+02], 1
5321h  e2 f9                FD32h:0001h    P LOOP 531C
5323h  ff 0d                FD32h:0003h    P DEC WORD [DI]
5325h  59                   FD32h:0005h    P POP CX
5326h  c3                   FD32h:0006h    P RETN
5327h  b8 ff ff b9 12 00 c3                            ? |.......|
532Eh  b9 0b 00             FD32h:000Eh    P MOV CX, 000B
5331h  b0 20                FD33h:0001h    P MOV AL, 20
5333h  fc                   FD33h:0003h    P CLD
5334h  f3 aa                FD33h:0004h    P REP STOSB
5336h  c3                   FD33h:0006h    P RETN
5337h  06                   FD33h:0007h    P PUSH ES
5338h  8c d8                FD33h:0008h    P MOV AX, DS
533Ah  8e c0                FD33h:000Ah    P MOV ES, AX
533Ch  bf 00 00             FD33h:000Ch    P MOV DI, 0000
533Fh  b9 80 00             FD33h:000Fh    P MOV CX, 0080
5342h  33 c0                FD34h:0002h    P XOR AX, AX
5344h  fc                   FD34h:0004h    P CLD
5345h  f3 ab                FD34h:0005h    P REP STOSW
5347h  bf 5d 00             FD34h:0007h    P MOV DI, 005D
534Ah  e8 e1 ff             FD34h:000Ah    P CALL 532E
534Dh  bf 6d 00             FD34h:000Dh    P MOV DI, 006D
5350h  e8 db ff             FD35h:0000h    P CALL 532E
5353h  07                   FD35h:0003h    P POP ES
5354h  be 4c 00             FD35h:0004h    P MOV SI, 004C
5357h  bf 00 00             FD35h:0007h    P MOV DI, 0000
535Ah  c3                   FD35h:000Ah    P RETN
535Bh  e8 42 02             FD35h:000Bh    P CALL 55A0
535Eh  72 4e                FD35h:000Eh    P JC 53AE
5360h  e8 53 09             FD36h:0000h    P CALL 5CB6
5363h  73 03                FD36h:0003h    P JNC 5368
5365h  e9 56 00             FD36h:0005h    P JMPN 53BE
5368h  a1 f0 00             FD36h:0008h    P MOV AX, [00F0]
536Bh  8b 1e f2 00          FD36h:000Bh    P MOV BX, WORD [00F2]
536Fh  e8 24 08             FD36h:000Fh    P CALL 5B96
5372h  26 8b 1e 6d 00       FD37h:0002h    P MOV BX, WORD [ES:006D]
5377h  26 2b 1e 6b 00       FD37h:0007h    P SUB BX, WORD [ES:006B]
537Ch  53                   FD37h:000Ch    P PUSH BX
537Dh  b0 9c                FD37h:000Dh    P MOV AL, 9C
537Fh  e8 63 03             FD37h:000Fh    P CALL 56E5
5382h  5b                   FD38h:0002h    P POP BX
5383h  72 29                FD38h:0003h    P JC 53AE
5385h  01 1e 1a 00          FD38h:0005h    P ADD WORD [001A], BX
5389h  c6 06 02 00 01       FD38h:0009h    P MOV BYTE [0002], 01
538Eh  26 8b 1e 6d 00       FD38h:000Eh    P MOV BX, WORD [ES:006D]
5393h  b0 9e                FD39h:0003h    P MOV AL, 9E
5395h  e8 4d 03             FD39h:0005h    P CALL 56E5
5398h  72 14                FD39h:0008h    P JC 53AE
539Ah  bb 31 00             FD39h:000Ah    P MOV BX, 0031
539Dh  a1 f4 00             FD39h:000Dh    P MOV AX, [00F4]
53A0h  89 07                FD3Ah:0000h    P MOV WORD [BX], AX
53A2h  a1 f0 00             FD3Ah:0002h    P MOV AX, [00F0]
53A5h  89 47 02             FD3Ah:0005h    P MOV WORD [BX+02], AX
53A8h  c6 06 2a 00 ff       FD3Ah:0008h    P MOV BYTE [002A], FF
53ADh  c3                   FD3Ah:000Dh    P RETN
53AEh  1e                   FD3Ah:000Eh    P PUSH DS
53AFh  33 d2                FD3Ah:000Fh    P XOR DX, DX
53B1h  8e da                FD3Bh:0001h    P MOV DS, DX
53B3h  e8 3e e4             FD3Bh:0003h    P CALL 37F4
53B6h  1f                   FD3Bh:0006h    P POP DS
53B7h  e8 17 00             FD3Bh:0007h    P CALL 53D1
53BAh  e8 c8 02             FD3Bh:000Ah    P CALL 5685
53BDh  c3                   FD3Bh:000Dh    P RETN
53BEh  b8 01 30             FD3Bh:000Eh    P MOV AX, 3001
53C1h  e8 7a c4             FD3Ch:0001h    P CALL 183E
53C4h  b8 12 0e             FD3Ch:0004h    P MOV AX, 0E12
53C7h  b9 16 00             FD3Ch:0007h    P MOV CX, 0016
53CAh  e8 8c c5             FD3Ch:000Ah    P CALL 1959
53CDh  e8 b5 02             FD3Ch:000Dh    P CALL 5685
53D0h  c3                   FD3Dh:0000h    P RETN
53D1h  b8 00 30             FD3Dh:0001h    P MOV AX, 3000
53D4h  e8 67 c4             FD3Dh:0004h    P CALL 183E
53D7h  b8 92 06             FD3Dh:0007h    P MOV AX, 0692
53DAh  b9 07 00             FD3Dh:000Ah    P MOV CX, 0007
53DDh  e8 79 c5             FD3Dh:000Dh    P CALL 1959
53E0h  26 a0 20 01          FD3Eh:0000h    P MOV AL, [ES:0120]
53E4h  32 e4                FD3Eh:0004h    P XOR AH, AH
53E6h  e8 4f c5             FD3Eh:0006h    P CALL 1938
53E9h  c3                   FD3Eh:0009h    P RETN
53EAh  b8 01 30             FD3Eh:000Ah    P MOV AX, 3001
53EDh  e8 4e c4             FD3Eh:000Dh    P CALL 183E
53F0h  b8 f0 0d             FD3Fh:0000h    P MOV AX, 0DF0
53F3h  b9 13 00             FD3Fh:0003h    P MOV CX, 0013
53F6h  e8 60 c5             FD3Fh:0006h    P CALL 1959
53F9h  c3                   FD3Fh:0009h    P RETN
53FAh  fb                   FD3Fh:000Ah    P STI
53FBh  e8 86 03             FD3Fh:000Bh    P CALL 5784
53FEh  72 46                FD3Fh:000Eh    P JC 5446
5400h  e8 b3 08             FD40h:0000h    P CALL 5CB6
5403h  72 4e                FD40h:0003h    P JC 5453
5405h  8b 1e f2 00          FD40h:0005h    P MOV BX, WORD [00F2]
5409h  a1 f0 00             FD40h:0009h    P MOV AX, [00F0]
540Ch  e8 87 07             FD40h:000Ch    P CALL 5B96
540Fh  b8 10 00             FD40h:000Fh    P MOV AX, 0010
5412h  b9 00 3c             FD41h:0002h    P MOV CX, 3C00
5415h  e8 0a 07             FD41h:0005h    P CALL 5B22
5418h  bf 06 00             FD41h:0008h    P MOV DI, 0006
541Bh  b0 00                FD41h:000Bh    P MOV AL, 00
541Dh  88 45 01             FD41h:000Dh    P MOV BYTE [DI+01], AL
5420h  88 45 02             FD42h:0000h    P MOV BYTE [DI+02], AL
5423h  fe c0                FD42h:0003h    P INC AL
5425h  88 45 03             FD42h:0005h    P MOV BYTE [DI+03], AL
5428h  b0 1e                FD42h:0008h    P MOV AL, 1E
542Ah  88 45 04             FD42h:000Ah    P MOV BYTE [DI+04], AL
542Dh  e8 66 05             FD42h:000Dh    P CALL 5996
5430h  72 14                FD43h:0000h    P JC 5446
5432h  bb 31 00             FD43h:0002h    P MOV BX, 0031
5435h  a1 f4 00             FD43h:0005h    P MOV AX, [00F4]
5438h  89 07                FD43h:0008h    P MOV WORD [BX], AX
543Ah  a1 f0 00             FD43h:000Ah    P MOV AX, [00F0]
543Dh  89 47 02             FD43h:000Dh    P MOV WORD [BX+02], AX
5440h  c6 06 2a 00 ff       FD44h:0000h    P MOV BYTE [002A], FF
5445h  c3                   FD44h:0005h    P RETN
5446h  1e                   FD44h:0006h    P PUSH DS
5447h  33 d2                FD44h:0007h    P XOR DX, DX
5449h  8e da                FD44h:0009h    P MOV DS, DX
544Bh  e8 12 e5             FD44h:000Bh    P CALL 3960
544Eh  1f                   FD44h:000Eh    P POP DS
544Fh  e8 7f ff             FD44h:000Fh    P CALL 53D1
5452h  c3                   FD45h:0002h    P RETN
5453h  b8 01 30             FD45h:0003h    P MOV AX, 3001
5456h  e8 e5 c3             FD45h:0006h    P CALL 183E
5459h  b8 28 0e             FD45h:0009h    P MOV AX, 0E28
545Ch  b9 12 00             FD45h:000Ch    P MOV CX, 0012
545Fh  e8 f7 c4             FD45h:000Fh    P CALL 1959
5462h  c3                   FD46h:0002h    P RETN
5463h  24 df                FD46h:0003h    P AND AL, DF
5465h  3c 41                FD46h:0005h    P CMP AL, 41
5467h  72 28                FD46h:0007h    P JC 5491
5469h  3c 45                FD46h:0009h    P CMP AL, 45
546Bh  77 04                FD46h:000Bh    P JA 5471
546Dh  2c 41                FD46h:000Dh    P SUB AL, 41
546Fh  f8                   FD46h:000Fh    P CLC
5470h  c3                   FD47h:0000h    P RETN
5471h  3c 50                FD47h:0001h    P CMP AL, 50
5473h  75 04                FD47h:0003h    P JNZ 5479
5475h  f8                   FD47h:0005h    P CLC
5476h  b0 05                FD47h:0006h    P MOV AL, 05
5478h  c3                   FD47h:0008h    P RETN
5479h  3c 4e                FD47h:0009h    P CMP AL, 4E
547Bh  75 04                FD47h:000Bh    P JNZ 5481
547Dh  f8                   FD47h:000Dh    P CLC
547Eh  b0 06                FD47h:000Eh    P MOV AL, 06
5480h  c3                   FD48h:0000h    P RETN
5481h  3c 4b                FD48h:0001h    P CMP AL, 4B
5483h  75 04                FD48h:0003h    P JNZ 5489
5485h  f8                   FD48h:0005h    P CLC
5486h  b0 07                FD48h:0006h    P MOV AL, 07
5488h  c3                   FD48h:0008h    P RETN
5489h  3c 51                FD48h:0009h    P CMP AL, 51
548Bh  75 04                FD48h:000Bh    P JNZ 5491
548Dh  f8                   FD48h:000Dh    P CLC
548Eh  b0 08                FD48h:000Eh    P MOV AL, 08
5490h  c3                   FD49h:0000h    P RETN
5491h  f9                   FD49h:0001h    P STC
5492h  c3                   FD49h:0002h    P RETN
5493h  50                   FD49h:0003h    P PUSH AX
5494h  56                   FD49h:0004h    P PUSH SI
5495h  51                   FD49h:0005h    P PUSH CX
5496h  53                   FD49h:0006h    P PUSH BX
5497h  fa                   FD49h:0007h    P CLI
5498h  c6 06 05 00 00       FD49h:0008h    P MOV BYTE [0005], 00
549Dh  fc                   FD49h:000Dh    P CLD
549Eh  bf 88 00             FD49h:000Eh    P MOV DI, 0088

; --- [UKLAR] 54A0h-54CFh  (fysisk FD4A0h-FD4CFh, 48 B)  nået R=0 P=23  MOV=42% CTRL=8% DB=0% 1B=58% sjelden=0% FF=2% top=17% dist=71% ascii=19% memMOV=18% avgL=1.8 R=0% n=26 [statistik over 5490h-54BFh] ---
54A1h  b8 76 43             FD4Ah:0001h    P ? MOV AX, 4376
54A4h  ab                   FD4Ah:0004h    P ? STOSW
54A5h  8c c8                FD4Ah:0005h    P ? MOV AX, CS
54A7h  ab                   FD4Ah:0007h    P ? STOSW
54A8h  ba 02 00             FD4Ah:0008h    P ? MOV DX, 0002
54ABh  b0 e9                FD4Ah:000Bh    P ? MOV AL, E9
54ADh  ee                   FD4Ah:000Dh    P ? OUT DX, AL
54AEh  ba 22 ff             FD4Ah:000Eh    P ? MOV DX, FF22
54B1h  b8 00 80             FD4Bh:0001h    P ? MOV AX, 8000
54B4h  ef                   FD4Bh:0004h    P ? OUT DX, AX
54B5h  fb                   FD4Bh:0005h    P ? STI
54B6h  be 2b 00             FD4Bh:0006h    P ? MOV SI, 002B
54B9h  56                   FD4Bh:0009h    P ? PUSH SI
54BAh  b9 05 00             FD4Bh:000Ah    P ? MOV CX, 0005
54BDh  c6 04 00             FD4Bh:000Dh    P ? MOV BYTE [SI], 00
54C0h  46                   FD4Ch:0000h    P ? INC SI
54C1h  e2 fa                FD4Ch:0001h    P ? LOOP 54BD
54C3h  5e                   FD4Ch:0003h    P ? POP SI
54C4h  26 a0 63 00          FD4Ch:0004h    P ? MOV AL, [ES:0063]
54C8h  3c 00                FD4Ch:0008h    P ? CMP AL, 00
54CAh  74 0b                FD4Ch:000Ah    P ? JZ 54D7
54CCh  fe c8                FD4Ch:000Ch    P ? DEC AL
54CEh  c6 04 01             FD4Ch:000Eh    P ? MOV BYTE [SI], 01

; --- [KODE] 54D0h-550Fh  (fysisk FD4D0h-FD50Fh, 64 B)  nået R=0 P=24  MOV=41% CTRL=0% DB=0% 1B=12% sjelden=0% FF=0% top=17% dist=62% ascii=29% memMOV=100% avgL=2.8 R=0% n=17 [statistik over 54C0h-54EFh] ---
54D1h  74 04                FD4Dh:0001h    P JZ 54D7
54D3h  c6 44 01 01          FD4Dh:0003h    P MOV BYTE [SI+01], 01
54D7h  c6 06 ef 00 00       FD4Dh:0007h    P MOV BYTE [00EF], 00
54DCh  26 a0 64 00          FD4Dh:000Ch    P MOV AL, [ES:0064]
54E0h  0a c0                FD4Eh:0000h    P OR AL, AL
54E2h  75 03                FD4Eh:0002h    P JNZ 54E7
54E4h  e9 ae 00             FD4Eh:0004h    P JMPN 5595
54E7h  26 8a 16 63 00       FD4Eh:0007h    P MOV DL, BYTE [ES:0063]
54ECh  88 16 30 00          FD4Eh:000Ch    P MOV BYTE [0030], DL
54F0h  32 f6                FD4Fh:0000h    P XOR DH, DH
54F2h  bf 11 00             FD4Fh:0002h    P MOV DI, 0011
54F5h  bb 0c 00             FD4Fh:0005h    P MOV BX, 000C
54F8h  03 f2                FD4Fh:0008h    P ADD SI, DX
54FAh  03 fa                FD4Fh:000Ah    P ADD DI, DX
54FCh  03 da                FD4Fh:000Ch    P ADD BX, DX
54FEh  a8 01                FD4Fh:000Eh    P TEST AL, 01
5500h  74 04                FD50h:0000h    P JZ 5506
5502h  b4 01                FD50h:0002h    P MOV AH, 01
5504h  eb 06                FD50h:0004h    P JMPS 550C
5506h  a8 02                FD50h:0006h    P TEST AL, 02
5508h  74 11                FD50h:0008h    P JZ 551B
550Ah  b4 02                FD50h:000Ah    P MOV AH, 02
550Ch  88 25                FD50h:000Ch    P MOV BYTE [DI], AH
550Eh  c6 07 00             FD50h:000Eh    P MOV BYTE [BX], 00

; --- [UKLAR] 5510h-551Fh  (fysisk FD510h-FD51Fh, 16 B)  nået R=0 P=8  MOV=38% CTRL=0% DB=0% 1B=21% sjelden=0% FF=0% top=10% dist=50% ascii=27% memMOV=56% avgL=2.0 R=0% n=24 [statistik over 5500h-552Fh] ---
5511h  c6 04 10             FD51h:0001h    P ? MOV BYTE [SI], 10
5514h  46                   FD51h:0004h    P ? INC SI
5515h  43                   FD51h:0005h    P ? INC BX
5516h  47                   FD51h:0006h    P ? INC DI
5517h  fe 06 30 00          FD51h:0007h    P ? INC BYTE [0030]
551Bh  a8 04                FD51h:000Bh    P ? TEST AL, 04
551Dh  74 04                FD51h:000Dh    P ? JZ 5523
551Fh  b4 04                FD51h:000Fh    P ? MOV AH, 04

; --- [KODE] 5520h-554Fh  (fysisk FD520h-FD54Fh, 48 B)  nået R=0 P=27  MOV=29% CTRL=8% DB=0% 1B=38% sjelden=0% FF=0% top=10% dist=67% ascii=29% memMOV=43% avgL=2.0 R=0% n=24 [statistik over 5510h-553Fh] ---
5521h  eb 06                FD52h:0001h    P JMPS 5529
5523h  a8 08                FD52h:0003h    P TEST AL, 08
5525h  74 58                FD52h:0005h    P JZ 557F
5527h  b4 08                FD52h:0007h    P MOV AH, 08
5529h  c6 07 00             FD52h:0009h    P MOV BYTE [BX], 00
552Ch  88 25                FD52h:000Ch    P MOV BYTE [DI], AH
552Eh  53                   FD52h:000Eh    P PUSH BX
552Fh  57                   FD52h:000Fh    P PUSH DI
5530h  56                   FD53h:0000h    P PUSH SI
5531h  50                   FD53h:0001h    P PUSH AX
5532h  b9 0f 00             FD53h:0002h    P MOV CX, 000F
5535h  51                   FD53h:0005h    P PUSH CX
5536h  e8 fd 02             FD53h:0006h    P CALL 5836
5539h  bf 06 00             FD53h:0009h    P MOV DI, 0006
553Ch  e8 11 04             FD53h:000Ch    P CALL 5950
553Fh  59                   FD53h:000Fh    P POP CX
5540h  73 02                FD54h:0000h    P JNC 5544
5542h  e2 f1                FD54h:0002h    P LOOP 5535
5544h  58                   FD54h:0004h    P POP AX
5545h  5e                   FD54h:0005h    P POP SI
5546h  5f                   FD54h:0006h    P POP DI
5547h  5b                   FD54h:0007h    P POP BX
5548h  72 0a                FD54h:0008h    P JC 5554
554Ah  c6 04 10             FD54h:000Ah    P MOV BYTE [SI], 10
554Dh  46                   FD54h:000Dh    P INC SI
554Eh  47                   FD54h:000Eh    P INC DI
554Fh  43                   FD54h:000Fh    P INC BX

; --- [UKLAR] 5550h-556Fh  (fysisk FD550h-FD56Fh, 32 B)  nået R=0 P=16  MOV=19% CTRL=7% DB=0% 1B=52% sjelden=0% FF=0% top=6% dist=75% ascii=40% memMOV=60% avgL=1.8 R=0% n=27 [statistik over 5540h-556Fh] ---
5550h  fe 06 30 00          FD55h:0000h    P ? INC BYTE [0030]
5554h  c6 07 01             FD55h:0004h    P ? MOV BYTE [BX], 01
5557h  88 25                FD55h:0007h    P ? MOV BYTE [DI], AH
5559h  53                   FD55h:0009h    P ? PUSH BX
555Ah  57                   FD55h:000Ah    P ? PUSH DI
555Bh  56                   FD55h:000Bh    P ? PUSH SI
555Ch  50                   FD55h:000Ch    P ? PUSH AX
555Dh  b9 0a 00             FD55h:000Dh    P ? MOV CX, 000A
5560h  51                   FD56h:0000h    P ? PUSH CX
5561h  e8 d2 02             FD56h:0001h    P ? CALL 5836
5564h  bf 06 00             FD56h:0004h    P ? MOV DI, 0006
5567h  e8 e6 03             FD56h:0007h    P ? CALL 5950
556Ah  59                   FD56h:000Ah    P ? POP CX
556Bh  73 02                FD56h:000Bh    P ? JNC 556F
556Dh  e2 f1                FD56h:000Dh    P ? LOOP 5560
556Fh  58                   FD56h:000Fh    P ? POP AX

; --- [KODE] 5570h-565Fh  (fysisk FD570h-FD65Fh, 240 B)  nået R=0 P=97  MOV=23% CTRL=8% DB=0% 1B=35% sjelden=0% FF=0% top=6% dist=71% ascii=35% memMOV=50% avgL=1.9 R=0% n=26 [statistik over 5560h-558Fh] ---
5570h  5e                   FD57h:0000h    P POP SI
5571h  5f                   FD57h:0001h    P POP DI
5572h  5b                   FD57h:0002h    P POP BX
5573h  72 0a                FD57h:0003h    P JC 557F
5575h  c6 04 10             FD57h:0005h    P MOV BYTE [SI], 10
5578h  46                   FD57h:0008h    P INC SI
5579h  47                   FD57h:0009h    P INC DI
557Ah  43                   FD57h:000Ah    P INC BX
557Bh  fe 06 30 00          FD57h:000Bh    P INC BYTE [0030]
557Fh  a8 10                FD57h:000Fh    P TEST AL, 10
5581h  74 04                FD58h:0001h    P JZ 5587
5583h  b4 10                FD58h:0003h    P MOV AH, 10
5585h  eb 06                FD58h:0005h    P JMPS 558D
5587h  a8 20                FD58h:0007h    P TEST AL, 20
5589h  74 0a                FD58h:0009h    P JZ 5595
558Bh  b4 20                FD58h:000Bh    P MOV AH, 20
558Dh  88 25                FD58h:000Dh    P MOV BYTE [DI], AH
558Fh  c6 07 00             FD58h:000Fh    P MOV BYTE [BX], 00
5592h  c6 04 10             FD59h:0002h    P MOV BYTE [SI], 10
5595h  fa                   FD59h:0005h    P CLI
5596h  5b                   FD59h:0006h    P POP BX
5597h  59                   FD59h:0007h    P POP CX
5598h  5e                   FD59h:0008h    P POP SI
5599h  58                   FD59h:0009h    P POP AX
559Ah  c3                   FD59h:000Ah    P RETN
559Bh  0c 0a                FD59h:000Bh    P OR AL, 0A
559Dh  e6 76                FD59h:000Dh    P OUT 76, AL
559Fh  c3                   FD59h:000Fh    P RETN
55A0h  b0 00                FD5Ah:0000h    P MOV AL, 00
55A2h  e8 f6 ff             FD5Ah:0002h    P CALL 559B
55A5h  c6 06 00 00 00       FD5Ah:0005h    P MOV BYTE [0000], 00
55AAh  c6 06 02 00 01       FD5Ah:000Ah    P MOV BYTE [0002], 01
55AFh  c6 06 01 00 00       FD5Ah:000Fh    P MOV BYTE [0001], 00
55B4h  c7 06 1d 00 c6 ff    FD5Bh:0004h    P MOV WORD [001D], FFC6
55BAh  c7 06 1f 00 c4 ff    FD5Bh:000Ah    P MOV WORD [001F], FFC4
55C0h  c7 06 21 00 c2 ff    FD5Ch:0000h    P MOV WORD [0021], FFC2
55C6h  c7 06 23 00 c0 ff    FD5Ch:0006h    P MOV WORD [0023], FFC0
55CCh  c7 06 25 00 c8 ff    FD5Ch:000Ch    P MOV WORD [0025], FFC8
55D2h  c7 06 27 00 ca ff    FD5Dh:0002h    P MOV WORD [0027], FFCA
55D8h  b4 05                FD5Dh:0008h    P MOV AH, 05
55DAh  e8 ac 05             FD5Dh:000Ah    P CALL 5B89
55DDh  ba 10 02             FD5Dh:000Dh    P MOV DX, 0210
55E0h  b0 42                FD5Eh:0000h    P MOV AL, 42
55E2h  80 3e 30 00 00       FD5Eh:0002h    P CMP BYTE [0030], 00
55E7h  74 02                FD5Eh:0007h    P JZ 55EB
55E9h  b0 45                FD5Eh:0009h    P MOV AL, 45
55EBh  ee                   FD5Eh:000Bh    P OUT DX, AL
55ECh  b0 01                FD5Eh:000Ch    P MOV AL, 01
55EEh  e8 81 00             FD5Eh:000Eh    P CALL 5672
55F1h  ba 00 02             FD5Fh:0001h    P MOV DX, 0200
55F4h  ec                   FD5Fh:0004h    P IN AL, DX
55F5h  24 80                FD5Fh:0005h    P AND AL, 80
55F7h  74 1a                FD5Fh:0007h    P JZ 5613
55F9h  b8 01 30             FD5Fh:0009h    P MOV AX, 3001
55FCh  e8 3f c2             FD5Fh:000Ch    P CALL 183E
55FFh  b8 03 0e             FD5Fh:000Fh    P MOV AX, 0E03
5602h  b9 0f 00             FD60h:0002h    P MOV CX, 000F
5605h  e8 51 c3             FD60h:0005h    P CALL 1959
5608h  ba 00 02             FD60h:0008h    P MOV DX, 0200
560Bh  ec                   FD60h:000Bh    P IN AL, DX
560Ch  24 80                FD60h:000Ch    P AND AL, 80
560Eh  75 fb                FD60h:000Eh    P JNZ 560B
5610h  e8 d3 06             FD61h:0000h    P CALL 5CE6
5613h  e8 76 00             FD61h:0003h    P CALL 568C
5616h  72 54                FD61h:0006h    P JC 566C
5618h  b0 03                FD61h:0008h    P MOV AL, 03
561Ah  50                   FD61h:000Ah    P PUSH AX
561Bh  8c d8                FD61h:000Bh    P MOV AX, DS
561Dh  bb cc 00             FD61h:000Dh    P MOV BX, 00CC
5620h  e8 73 05             FD62h:0000h    P CALL 5B96
5623h  bb 00 04             FD62h:0003h    P MOV BX, 0400
5626h  b0 8c                FD62h:0006h    P MOV AL, 8C
5628h  e8 ba 00             FD62h:0008h    P CALL 56E5
562Bh  58                   FD62h:000Bh    P POP AX
562Ch  73 10                FD62h:000Ch    P JNC 563E
562Eh  fe c8                FD62h:000Eh    P DEC AL
5630h  74 09                FD63h:0000h    P JZ 563B
5632h  50                   FD63h:0002h    P PUSH AX
5633h  b0 0a                FD63h:0003h    P MOV AL, 0A
5635h  e8 3a 00             FD63h:0005h    P CALL 5672
5638h  58                   FD63h:0008h    P POP AX
5639h  eb df                FD63h:0009h    P JMPS 561A
563Bh  f9                   FD63h:000Bh    P STC
563Ch  eb 2e                FD63h:000Ch    P JMPS 566C
563Eh  e8 72 04             FD63h:000Eh    P CALL 5AB3
5641h  a1 eb 00             FD64h:0001h    P MOV AX, [00EB]
5644h  d1 e8                FD64h:0004h    P SHR AX, 1
5646h  26 a3 75 00          FD64h:0006h    P MOV [ES:0075], AX
564Ah  26 a1 6d 00          FD64h:000Ah    P MOV AX, [ES:006D]
564Eh  50                   FD64h:000Eh    P PUSH AX
564Fh  b9 02 00             FD64h:000Fh    P MOV CX, 0002
5652h  f7 e1                FD65h:0002h    P MUL CX
5654h  33 d2                FD65h:0004h    P XOR DX, DX
5656h  26 f7 36 7a 00       FD65h:0006h    P DIV WORD [ES:007A]
565Bh  26 a3 7c 00          FD65h:000Bh    P MOV [ES:007C], AX
565Fh  58                   FD65h:000Fh    P POP AX

; --- [UKLAR] 5660h-566Fh  (fysisk FD660h-FD66Fh, 16 B)  nået R=0 P=5  MOV=26% CTRL=5% DB=0% 1B=37% sjelden=0% FF=4% top=15% dist=52% ascii=33% memMOV=60% avgL=2.4 R=0% n=19 [statistik over 5650h-567Fh] ---
5660h  33 d2                FD66h:0000h    P ? XOR DX, DX
5662h  26 f7 36 7a 00       FD66h:0002h    P ? DIV WORD [ES:007A]
5667h  26 a3 80 00          FD66h:0007h    P ? MOV [ES:0080], AX
566Bh  f8                   FD66h:000Bh    P ? CLC
566Ch  c6 06 02 00 02       FD66h:000Ch    P ? MOV BYTE [0002], 02

; --- [KODE] 5670h-572Fh  (fysisk FD670h-FD72Fh, 192 B)  nået R=0 P=108  MOV=30% CTRL=13% DB=0% 1B=43% sjelden=0% FF=4% top=10% dist=67% ascii=25% memMOV=29% avgL=2.1 R=0% n=23 [statistik over 5660h-568Fh] ---
5671h  c3                   FD67h:0001h    P RETN
5672h  50                   FD67h:0002h    P PUSH AX
5673h  b9 ff ff             FD67h:0003h    P MOV CX, FFFF
5676h  51                   FD67h:0006h    P PUSH CX
5677h  b9 0a 00             FD67h:0007h    P MOV CX, 000A
567Ah  e2 fe                FD67h:000Ah    P LOOP 567A
567Ch  59                   FD67h:000Ch    P POP CX
567Dh  e2 f7                FD67h:000Dh    P LOOP 5676
567Fh  58                   FD67h:000Fh    P POP AX
5680h  fe c8                FD68h:0000h    P DEC AL
5682h  75 ee                FD68h:0002h    P JNZ 5672
5684h  c3                   FD68h:0004h    P RETN
5685h  ba 10 02             FD68h:0005h    P MOV DX, 0210
5688h  b0 40                FD68h:0008h    P MOV AL, 40
568Ah  ee                   FD68h:000Ah    P OUT DX, AL
568Bh  c3                   FD68h:000Bh    P RETN
568Ch  b9 05 00             FD68h:000Ch    P MOV CX, 0005
568Fh  52                   FD68h:000Fh    P PUSH DX
5690h  51                   FD69h:0000h    P PUSH CX
5691h  b0 00                FD69h:0001h    P MOV AL, 00
5693h  ba 00 02             FD69h:0003h    P MOV DX, 0200
5696h  ee                   FD69h:0006h    P OUT DX, AL
5697h  e8 87 00             FD69h:0007h    P CALL 5721
569Ah  59                   FD69h:000Ah    P POP CX
569Bh  5a                   FD69h:000Bh    P POP DX
569Ch  a8 04                FD69h:000Ch    P TEST AL, 04
569Eh  74 02                FD69h:000Eh    P JZ 56A2
56A0h  f8                   FD6Ah:0000h    P CLC
56A1h  c3                   FD6Ah:0001h    P RETN
56A2h  51                   FD6Ah:0002h    P PUSH CX
56A3h  b9 09 00             FD6Ah:0003h    P MOV CX, 0009
56A6h  e2 fe                FD6Ah:0006h    P LOOP 56A6
56A8h  59                   FD6Ah:0008h    P POP CX
56A9h  e2 e4                FD6Ah:0009h    P LOOP 568F
56ABh  f9                   FD6Ah:000Bh    P STC
56ACh  c3                   FD6Ah:000Ch    P RETN
56ADh  b9 05 00             FD6Ah:000Dh    P MOV CX, 0005
56B0h  52                   FD6Bh:0000h    P PUSH DX
56B1h  ba 02 02             FD6Bh:0001h    P MOV DX, 0202
56B4h  ec                   FD6Bh:0004h    P IN AL, DX
56B5h  3a 06 00 00          FD6Bh:0005h    P CMP AL, BYTE [0000]
56B9h  5a                   FD6Bh:0009h    P POP DX
56BAh  75 02                FD6Bh:000Ah    P JNZ 56BE
56BCh  f8                   FD6Bh:000Ch    P CLC
56BDh  c3                   FD6Bh:000Dh    P RETN
56BEh  52                   FD6Bh:000Eh    P PUSH DX
56BFh  51                   FD6Bh:000Fh    P PUSH CX
56C0h  a0 00 00             FD6Ch:0000h    P MOV AL, [0000]
56C3h  ba 06 02             FD6Ch:0003h    P MOV DX, 0206
56C6h  ee                   FD6Ch:0006h    P OUT DX, AL
56C7h  b0 1c                FD6Ch:0007h    P MOV AL, 1C
56C9h  ba 00 02             FD6Ch:0009h    P MOV DX, 0200
56CCh  ee                   FD6Ch:000Ch    P OUT DX, AL
56CDh  e8 51 00             FD6Ch:000Dh    P CALL 5721
56D0h  59                   FD6Dh:0000h    P POP CX
56D1h  5a                   FD6Dh:0001h    P POP DX
56D2h  a8 99                FD6Dh:0002h    P TEST AL, 99
56D4h  74 0d                FD6Dh:0004h    P JZ 56E3
56D6h  51                   FD6Dh:0006h    P PUSH CX
56D7h  50                   FD6Dh:0007h    P PUSH AX
56D8h  e8 b1 ff             FD6Dh:0008h    P CALL 568C
56DBh  58                   FD6Dh:000Bh    P POP AX
56DCh  59                   FD6Dh:000Ch    P POP CX
56DDh  72 02                FD6Dh:000Dh    P JC 56E1
56DFh  e2 dd                FD6Dh:000Fh    P LOOP 56BE
56E1h  f9                   FD6Eh:0001h    P STC
56E2h  c3                   FD6Eh:0002h    P RETN
56E3h  f8                   FD6Eh:0003h    P CLC
56E4h  c3                   FD6Eh:0004h    P RETN
56E5h  b9 0a 00             FD6Eh:0005h    P MOV CX, 000A
56E8h  a2 03 00             FD6Eh:0008h    P MOV [0003], AL
56EBh  52                   FD6Eh:000Bh    P PUSH DX
56ECh  51                   FD6Eh:000Ch    P PUSH CX
56EDh  b8 06 02             FD6Eh:000Dh    P MOV AX, 0206
56F0h  8b cb                FD6Fh:0000h    P MOV CX, BX
56F2h  e8 2d 04             FD6Fh:0002h    P CALL 5B22
56F5h  ba 04 02             FD6Fh:0005h    P MOV DX, 0204
56F8h  a0 02 00             FD6Fh:0008h    P MOV AL, [0002]
56FBh  ee                   FD6Fh:000Bh    P OUT DX, AL
56FCh  ba 00 02             FD6Fh:000Ch    P MOV DX, 0200
56FFh  a0 03 00             FD6Fh:000Fh    P MOV AL, [0003]
5702h  ee                   FD70h:0002h    P OUT DX, AL
5703h  e8 4d 00             FD70h:0003h    P CALL 5753
5706h  59                   FD70h:0006h    P POP CX
5707h  5a                   FD70h:0007h    P POP DX
5708h  a8 10                FD70h:0008h    P TEST AL, 10
570Ah  74 0b                FD70h:000Ah    P JZ 5717
570Ch  50                   FD70h:000Ch    P PUSH AX
570Dh  8b 16 25 00          FD70h:000Dh    P MOV DX, WORD [0025]
5711h  ed                   FD71h:0001h    P IN AX, DX
5712h  0b c0                FD71h:0002h    P OR AX, AX
5714h  58                   FD71h:0004h    P POP AX
5715h  75 04                FD71h:0005h    P JNZ 571B
5717h  a8 8f                FD71h:0007h    P TEST AL, 8F
5719h  74 04                FD71h:0009h    P JZ 571F
571Bh  e2 ce                FD71h:000Bh    P LOOP 56EB
571Dh  f9                   FD71h:000Dh    P STC
571Eh  c3                   FD71h:000Eh    P RETN
571Fh  f8                   FD71h:000Fh    P CLC
5720h  c3                   FD72h:0000h    P RETN
5721h  51                   FD72h:0001h    P PUSH CX
5722h  52                   FD72h:0002h    P PUSH DX
5723h  ba 00 02             FD72h:0003h    P MOV DX, 0200
5726h  b9 0b 00             FD72h:0006h    P MOV CX, 000B
5729h  e2 fe                FD72h:0009h    P LOOP 5729
572Bh  b9 ff ff             FD72h:000Bh    P MOV CX, FFFF
572Eh  ec                   FD72h:000Eh    P IN AL, DX
572Fh  a8 01                FD72h:000Fh    P TEST AL, 01

; --- [DATA] 5730h-574Fh  (fysisk FD730h-FD74Fh, 32 B)  nået R=0 P=16  MOV=36% CTRL=4% DB=0% 1B=36% sjelden=0% FF=4% top=12% dist=50% ascii=10% memMOV=0% avgL=1.9 R=0% n=25 [statistik over 5720h-574Fh] ---
5730h  01 74 1d e2 f9 ba 00 02 b0 d8 ee b9 09 00 e2 fe |.t..............|
5740h  ec 50 b9 09 00 e2 fe b0 d0 ee b9 09 00 e2 fe 58 |.P.............X|

; --- [UKLAR] 5750h-576Fh  (fysisk FD750h-FD76Fh, 32 B)  nået R=0 P=17  MOV=31% CTRL=4% DB=0% 1B=42% sjelden=0% FF=0% top=17% dist=58% ascii=21% memMOV=12% avgL=1.9 R=0% n=26 [statistik over 5740h-576Fh] ---
5750h  5a                   FD75h:0000h    P ? POP DX
5751h  59                   FD75h:0001h    P ? POP CX
5752h  c3                   FD75h:0002h    P ? RETN
5753h  51                   FD75h:0003h    P ? PUSH CX
5754h  52                   FD75h:0004h    P ? PUSH DX
5755h  b9 09 00             FD75h:0005h    P ? MOV CX, 0009
5758h  e2 fe                FD75h:0008h    P ? LOOP 5758
575Ah  ba 00 02             FD75h:000Ah    P ? MOV DX, 0200
575Dh  ec                   FD75h:000Dh    P ? IN AL, DX
575Eh  a8 01                FD75h:000Eh    P ? TEST AL, 01
5760h  74 1f                FD76h:0000h    P ? JZ 5781
5762h  8b 16 25 00          FD76h:0002h    P ? MOV DX, WORD [0025]
5766h  ed                   FD76h:0006h    P ? IN AX, DX
5767h  3d 00 00             FD76h:0007h    P ? CMP AX, 0000
576Ah  75 ee                FD76h:000Ah    P ? JNZ 575A
576Ch  ba 00 02             FD76h:000Ch    P ? MOV DX, 0200
576Fh  b0 d8                FD76h:000Fh    P ? MOV AL, D8

; --- [KODE] 5770h-58AFh  (fysisk FD770h-FD8AFh, 320 B)  nået R=0 P=115  MOV=41% CTRL=9% DB=0% 1B=27% sjelden=0% FF=2% top=15% dist=67% ascii=15% memMOV=33% avgL=2.4 R=0% n=22 [statistik over 5760h-578Fh] ---
5771h  ee                   FD77h:0001h    P OUT DX, AL
5772h  b9 09 00             FD77h:0002h    P MOV CX, 0009
5775h  e2 fe                FD77h:0005h    P LOOP 5775
5777h  b0 d0                FD77h:0007h    P MOV AL, D0
5779h  ee                   FD77h:0009h    P OUT DX, AL
577Ah  b9 09 00             FD77h:000Ah    P MOV CX, 0009
577Dh  e2 fe                FD77h:000Dh    P LOOP 577D
577Fh  33 c0                FD77h:000Fh    P XOR AX, AX
5781h  5a                   FD78h:0001h    P POP DX
5782h  59                   FD78h:0002h    P POP CX
5783h  c3                   FD78h:0003h    P RETN
5784h  b0 01                FD78h:0004h    P MOV AL, 01
5786h  e8 12 fe             FD78h:0006h    P CALL 559B
5789h  c7 06 1d 00 d6 ff    FD78h:0009h    P MOV WORD [001D], FFD6
578Fh  c7 06 1f 00 d4 ff    FD78h:000Fh    P MOV WORD [001F], FFD4
5795h  c7 06 21 00 d2 ff    FD79h:0005h    P MOV WORD [0021], FFD2
579Bh  c7 06 23 00 d0 ff    FD79h:000Bh    P MOV WORD [0023], FFD0
57A1h  c7 06 25 00 d8 ff    FD7Ah:0001h    P MOV WORD [0025], FFD8
57A7h  c7 06 27 00 da ff    FD7Ah:0007h    P MOV WORD [0027], FFDA
57ADh  b4 00                FD7Ah:000Dh    P MOV AH, 00
57AFh  e8 d7 03             FD7Ah:000Fh    P CALL 5B89
57B2h  8c d8                FD7Bh:0002h    P MOV AX, DS
57B4h  bb cc 00             FD7Bh:0004h    P MOV BX, 00CC
57B7h  e8 dc 03             FD7Bh:0007h    P CALL 5B96
57BAh  be 11 00             FD7Bh:000Ah    P MOV SI, 0011
57BDh  8a 1e 30 00          FD7Bh:000Dh    P MOV BL, BYTE [0030]
57C1h  32 ff                FD7Ch:0001h    P XOR BH, BH
57C3h  8a 00                FD7Ch:0003h    P MOV AL, BYTE [BX+SI]
57C5h  a8 15                FD7Ch:0005h    P TEST AL, 15
57C7h  75 07                FD7Ch:0007h    P JNZ 57D0
57C9h  c6 06 ef 00 05       FD7Ch:0009h    P MOV BYTE [00EF], 05
57CEh  eb 05                FD7Ch:000Eh    P JMPS 57D5
57D0h  c6 06 ef 00 00       FD7Dh:0000h    P MOV BYTE [00EF], 00
57D5h  b9 0a 00             FD7Dh:0005h    P MOV CX, 000A
57D8h  51                   FD7Dh:0008h    P PUSH CX
57D9h  e8 5a 00             FD7Dh:0009h    P CALL 5836
57DCh  bf 06 00             FD7Dh:000Ch    P MOV DI, 0006
57DFh  e8 6e 01             FD7Dh:000Fh    P CALL 5950
57E2h  59                   FD7Eh:0002h    P POP CX
57E3h  73 04                FD7Eh:0003h    P JNC 57E9
57E5h  e2 f1                FD7Eh:0005h    P LOOP 57D8
57E7h  eb 4b                FD7Eh:0007h    P JMPS 5834
57E9h  b8 10 00             FD7Eh:0009h    P MOV AX, 0010
57ECh  b9 00 04             FD7Eh:000Ch    P MOV CX, 0400
57EFh  e8 30 03             FD7Eh:000Fh    P CALL 5B22
57F2h  bf 06 00             FD7Fh:0002h    P MOV DI, 0006
57F5h  b0 00                FD7Fh:0005h    P MOV AL, 00
57F7h  88 45 01             FD7Fh:0007h    P MOV BYTE [DI+01], AL
57FAh  88 45 02             FD7Fh:000Ah    P MOV BYTE [DI+02], AL
57FDh  88 45 03             FD7Fh:000Dh    P MOV BYTE [DI+03], AL
5800h  fe c0                FD80h:0000h    P INC AL
5802h  88 45 04             FD80h:0002h    P MOV BYTE [DI+04], AL
5805h  e8 8e 01             FD80h:0005h    P CALL 5996
5808h  72 2a                FD80h:0008h    P JC 5834
580Ah  bf 06 00             FD80h:000Ah    P MOV DI, 0006
580Dh  e8 c9 01             FD80h:000Dh    P CALL 59D9
5810h  72 22                FD81h:0000h    P JC 5834
5812h  a0 ef 00             FD81h:0002h    P MOV AL, [00EF]
5815h  26 a2 68 00          FD81h:0005h    P MOV [ES:0068], AL
5819h  e8 97 02             FD81h:0009h    P CALL 5AB3
581Ch  a1 eb 00             FD81h:000Ch    P MOV AX, [00EB]
581Fh  f7 26 de 00          FD81h:000Fh    P MUL WORD [00DE]
5823h  26 a3 75 00          FD82h:0003h    P MOV [ES:0075], AX
5827h  33 d2                FD82h:0007h    P XOR DX, DX
5829h  26 f7 36 7e 00       FD82h:0009h    P DIV WORD [ES:007E]
582Eh  26 a3 77 00          FD82h:000Eh    P MOV [ES:0077], AX
5832h  f8                   FD83h:0002h    P CLC
5833h  c3                   FD83h:0003h    P RETN
5834h  f9                   FD83h:0004h    P STC
5835h  c3                   FD83h:0005h    P RETN
5836h  50                   FD83h:0006h    P PUSH AX
5837h  53                   FD83h:0007h    P PUSH BX
5838h  b0 01                FD83h:0008h    P MOV AL, 01
583Ah  e6 76                FD83h:000Ah    P OUT 76, AL
583Ch  32 c0                FD83h:000Ch    P XOR AL, AL
583Eh  e6 76                FD83h:000Eh    P OUT 76, AL
5840h  b3 ff                FD84h:0000h    P MOV BL, FF
5842h  fe cb                FD84h:0002h    P DEC BL
5844h  0a db                FD84h:0004h    P OR BL, BL
5846h  75 fa                FD84h:0006h    P JNZ 5842
5848h  5b                   FD84h:0008h    P POP BX
5849h  58                   FD84h:0009h    P POP AX
584Ah  c3                   FD84h:000Ah    P RETN
584Bh  fa                   FD84h:000Bh    P CLI
584Ch  32 ff                FD84h:000Ch    P XOR BH, BH
584Eh  8a 1e 30 00          FD84h:000Eh    P MOV BL, BYTE [0030]
5852h  b1 ff                FD85h:0002h    P MOV CL, FF
5854h  fe c9                FD85h:0004h    P DEC CL
5856h  80 f9 00             FD85h:0006h    P CMP CL, 00
5859h  74 26                FD85h:0009h    P JZ 5881
585Bh  e4 72                FD85h:000Bh    P IN AL, 72
585Dh  24 1f                FD85h:000Dh    P AND AL, 1F
585Fh  75 f3                FD85h:000Fh    P JNZ 5854
5861h  8a 47 11             FD86h:0001h    P MOV AL, BYTE [BX+11]
5864h  e6 10                FD86h:0004h    P OUT 10, AL
5866h  b0 07                FD86h:0006h    P MOV AL, 07
5868h  e6 76                FD86h:0008h    P OUT 76, AL
586Ah  b9 ff ff             FD86h:000Ah    P MOV CX, FFFF
586Dh  49                   FD86h:000Dh    P DEC CX
586Eh  0b c9                FD86h:000Eh    P OR CX, CX
5870h  74 0f                FD87h:0000h    P JZ 5881
5872h  e4 72                FD87h:0002h    P IN AL, 72
5874h  24 08                FD87h:0004h    P AND AL, 08
5876h  74 f5                FD87h:0006h    P JZ 586D
5878h  b0 06                FD87h:0008h    P MOV AL, 06
587Ah  e6 76                FD87h:000Ah    P OUT 76, AL
587Ch  b0 00                FD87h:000Ch    P MOV AL, 00
587Eh  fb                   FD87h:000Eh    P STI
587Fh  f8                   FD87h:000Fh    P CLC
5880h  c3                   FD88h:0000h    P RETN
5881h  fb                   FD88h:0001h    P STI
5882h  f9                   FD88h:0002h    P STC
5883h  b0 01                FD88h:0003h    P MOV AL, 01
5885h  c3                   FD88h:0005h    P RETN
5886h  fa 60 ba 00 00 b0 20 ee ba 22 ff b8 00 80 ef e4 ? |.`.... .."......|
5896h  72 24 1f 3c 18 75 14 8b 3e 17 00 8a 05 ff 06 17 ? |r$.<.u..>.......|
58A6h  00 e6 10 c6 06 19 00 01 e9 58                   ? |.........X|

; --- [UKLAR] 58B0h-58BFh  (fysisk FD8B0h-FD8BFh, 16 B)  intet nået  MOV=22% CTRL=0% DB=0% 1B=0% sjelden=0% FF=2% top=17% dist=54% ascii=21% memMOV=75% avgL=2.6 R=0% n=18 [statistik over 58A0h-58CFh] ---
58B0h  00 e4 72 24 1b 3c 08 75 17 c6 06 19 00 02 e4 74 ? |..r$.<.u.......t|

; --- [KODE] 58C0h-58CFh  (fysisk FD8C0h-FD8CFh, 16 B)  intet nået  MOV=20% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=12% dist=56% ascii=27% memMOV=75% avgL=2.5 R=0% n=20 [statistik over 58B0h-58DFh] ---
58C0h  24 04 74 05 e4 10 e9 40 00 b0 00 e6 10 e9 39 00 ? |$.t....@......9.|

; --- [UKLAR] 58D0h-58DFh  (fysisk FD8D0h-FD8DFh, 16 B)  intet nået  MOV=19% CTRL=0% DB=0% 1B=0% sjelden=0% FF=0% top=12% dist=54% ascii=27% memMOV=75% avgL=2.5 R=0% n=21 [statistik over 58C0h-58EFh] ---
58D0h  e4 72 24 1f 3c 1c 75 0d e4 10 a2 16 00 c6 06 19 ? |.r$.<.u.........|

; --- [KODE] 58E0h-5B1Fh  (fysisk FD8E0h-FDB1Fh, 576 B)  nået R=0 P=208  MOV=26% CTRL=5% DB=0% 1B=16% sjelden=0% FF=2% top=12% dist=52% ascii=21% memMOV=100% avgL=2.6 R=0% n=19 [statistik over 58D0h-58FFh] ---
58E0h  00 03 e9 24 00 e4 72 24 1f                      ? |...$..r$.|
58E9h  3c 1e                FD8Eh:0009h    P CMP AL, 1E
58EBh  75 0f                FD8Eh:000Bh    P JNZ 58FC
58EDh  e4 10                FD8Eh:000Dh    P IN AL, 10
58EFh  c6 06 19 00 04       FD8Eh:000Fh    P MOV BYTE [0019], 04
58F4h  c6 06 05 00 ff       FD8Fh:0004h    P MOV BYTE [0005], FF
58F9h  61                   FD8Fh:0009h    P POPA
58FAh  fb                   FD8Fh:000Ah    P STI
58FBh  cf                   FD8Fh:000Bh    P IRET
58FCh  c6 06 19 00 05       FD8Fh:000Ch    P MOV BYTE [0019], 05
5901h  c6 06 05 00 ff       FD90h:0001h    P MOV BYTE [0005], FF
5906h  61                   FD90h:0006h    P POPA
5907h  fb                   FD90h:0007h    P STI
5908h  cf                   FD90h:0008h    P IRET
5909h  61 fb cf 32 ff 8a 1e 30 00                      ? |a..2...0.|
5912h  c6 05 00             FD91h:0002h    P MOV BYTE [DI], 00
5915h  8a 47 0c             FD91h:0005h    P MOV AL, BYTE [BX+0C]
5918h  b1 05                FD91h:0008h    P MOV CL, 05
591Ah  d2 e0                FD91h:000Ah    P SHL AL, CL
591Ch  88 45 01             FD91h:000Ch    P MOV BYTE [DI+01], AL
591Fh  c6 45 02 00          FD91h:000Fh    P MOV BYTE [DI+02], 00
5923h  c6 45 03 00          FD92h:0003h    P MOV BYTE [DI+03], 00
5927h  c6 45 04 00          FD92h:0007h    P MOV BYTE [DI+04], 00
592Bh  c6 45 05 00          FD92h:000Bh    P MOV BYTE [DI+05], 00
592Fh  bf 06 00             FD92h:000Fh    P MOV DI, 0006
5932h  89 3e 17 00          FD93h:0002h    P MOV WORD [0017], DI
5936h  e8 12 ff             FD93h:0006h    P CALL 584B
5939h  72 13                FD93h:0009h    P JC 594E
593Bh  e8 68 01             FD93h:000Bh    P CALL 5AA6
593Eh  80 3e 19 00 04       FD93h:000Eh    P CMP BYTE [0019], 04
5943h  75 09                FD94h:0003h    P JNZ 594E
5945h  f6 06 16 00 03       FD94h:0005h    P TEST BYTE [0016], 03
594Ah  75 02                FD94h:000Ah    P JNZ 594E
594Ch  f8                   FD94h:000Ch    P CLC
594Dh  c3                   FD94h:000Dh    P RETN
594Eh  f9                   FD94h:000Eh    P STC
594Fh  c3                   FD94h:000Fh    P RETN
5950h  32 ff                FD95h:0000h    P XOR BH, BH
5952h  8a 1e 30 00          FD95h:0002h    P MOV BL, BYTE [0030]
5956h  c6 05 01             FD95h:0006h    P MOV BYTE [DI], 01
5959h  8a 47 0c             FD95h:0009h    P MOV AL, BYTE [BX+0C]
595Ch  b1 05                FD95h:000Ch    P MOV CL, 05
595Eh  d2 e0                FD95h:000Eh    P SHL AL, CL
5960h  88 45 01             FD96h:0000h    P MOV BYTE [DI+01], AL
5963h  c6 45 02 00          FD96h:0003h    P MOV BYTE [DI+02], 00
5967h  c6 45 03 00          FD96h:0007h    P MOV BYTE [DI+03], 00
596Bh  c6 45 04 00          FD96h:000Bh    P MOV BYTE [DI+04], 00
596Fh  a0 ef 00             FD96h:000Fh    P MOV AL, [00EF]
5972h  88 45 05             FD97h:0002h    P MOV BYTE [DI+05], AL
5975h  bf 06 00             FD97h:0005h    P MOV DI, 0006
5978h  89 3e 17 00          FD97h:0008h    P MOV WORD [0017], DI
597Ch  e8 cc fe             FD97h:000Ch    P CALL 584B
597Fh  72 13                FD97h:000Fh    P JC 5994
5981h  e8 22 01             FD98h:0001h    P CALL 5AA6
5984h  80 3e 19 00 04       FD98h:0004h    P CMP BYTE [0019], 04
5989h  75 09                FD98h:0009h    P JNZ 5994
598Bh  f6 06 16 00 03       FD98h:000Bh    P TEST BYTE [0016], 03
5990h  75 02                FD99h:0000h    P JNZ 5994
5992h  f8                   FD99h:0002h    P CLC
5993h  c3                   FD99h:0003h    P RETN
5994h  f9                   FD99h:0004h    P STC
5995h  c3                   FD99h:0005h    P RETN
5996h  32 ff                FD99h:0006h    P XOR BH, BH
5998h  8a 1e 30 00          FD99h:0008h    P MOV BL, BYTE [0030]
599Ch  c6 06 19 00 00       FD99h:000Ch    P MOV BYTE [0019], 00
59A1h  c6 05 08             FD9Ah:0001h    P MOV BYTE [DI], 08
59A4h  8a 47 0c             FD9Ah:0004h    P MOV AL, BYTE [BX+0C]
59A7h  b1 05                FD9Ah:0007h    P MOV CL, 05
59A9h  d2 e0                FD9Ah:0009h    P SHL AL, CL
59ABh  08 45 01             FD9Ah:000Bh    P OR BYTE [DI+01], AL
59AEh  a0 ef 00             FD9Ah:000Eh    P MOV AL, [00EF]
59B1h  88 45 05             FD9Bh:0001h    P MOV BYTE [DI+05], AL
59B4h  b0 05                FD9Bh:0004h    P MOV AL, 05
59B6h  e6 76                FD9Bh:0006h    P OUT 76, AL
59B8h  bf 06 00             FD9Bh:0008h    P MOV DI, 0006
59BBh  89 3e 17 00          FD9Bh:000Bh    P MOV WORD [0017], DI
59BFh  e8 89 fe             FD9Bh:000Fh    P CALL 584B
59C2h  72 13                FD9Ch:0002h    P JC 59D7
59C4h  e8 df 00             FD9Ch:0004h    P CALL 5AA6
59C7h  80 3e 19 00 04       FD9Ch:0007h    P CMP BYTE [0019], 04
59CCh  75 09                FD9Ch:000Ch    P JNZ 59D7
59CEh  f6 06 16 00 03       FD9Ch:000Eh    P TEST BYTE [0016], 03
59D3h  75 02                FD9Dh:0003h    P JNZ 59D7
59D5h  f8                   FD9Dh:0005h    P CLC
59D6h  c3                   FD9Dh:0006h    P RETN
59D7h  f9                   FD9Dh:0007h    P STC
59D8h  c3                   FD9Dh:0008h    P RETN
59D9h  32 ff                FD9Dh:0009h    P XOR BH, BH
59DBh  8a 1e 30 00          FD9Dh:000Bh    P MOV BL, BYTE [0030]
59DFh  bf 06 00             FD9Dh:000Fh    P MOV DI, 0006
59E2h  8a 47 11             FD9Eh:0002h    P MOV AL, BYTE [BX+11]
59E5h  24 2a                FD9Eh:0005h    P AND AL, 2A
59E7h  74 05                FD9Eh:0007h    P JZ 59EE
59E9h  c6 05 0c             FD9Eh:0009h    P MOV BYTE [DI], 0C
59ECh  eb 03                FD9Eh:000Ch    P JMPS 59F1
59EEh  c6 05 c2             FD9Eh:000Eh    P MOV BYTE [DI], C2
59F1h  8a 47 0c             FD9Fh:0001h    P MOV AL, BYTE [BX+0C]
59F4h  b1 05                FD9Fh:0004h    P MOV CL, 05
59F6h  d2 e0                FD9Fh:0006h    P SHL AL, CL
59F8h  88 45 01             FD9Fh:0008h    P MOV BYTE [DI+01], AL
59FBh  b4 00                FD9Fh:000Bh    P MOV AH, 00
59FDh  88 65 02             FD9Fh:000Dh    P MOV BYTE [DI+02], AH
5A00h  88 65 03             FDA0h:0000h    P MOV BYTE [DI+03], AH
5A03h  88 65 04             FDA0h:0003h    P MOV BYTE [DI+04], AH
5A06h  8a 26 ef 00          FDA0h:0006h    P MOV AH, BYTE [00EF]
5A0Ah  88 65 05             FDA0h:000Ah    P MOV BYTE [DI+05], AH
5A0Dh  53                   FDA0h:000Dh    P PUSH BX
5A0Eh  8c d8                FDA0h:000Eh    P MOV AX, DS
5A10h  bb d2 00             FDA1h:0000h    P MOV BX, 00D2
5A13h  e8 80 01             FDA1h:0003h    P CALL 5B96
5A16h  80 3d 0c             FDA1h:0006h    P CMP BYTE [DI], 0C
5A19h  74 05                FDA1h:0009h    P JZ 5A20
5A1Bh  b9 0a 00             FDA1h:000Bh    P MOV CX, 000A
5A1Eh  eb 03                FDA1h:000Eh    P JMPS 5A23
5A20h  b9 08 00             FDA2h:0000h    P MOV CX, 0008
5A23h  e8 2e 01             FDA2h:0003h    P CALL 5B54
5A26h  b0 04                FDA2h:0006h    P MOV AL, 04
5A28h  e6 76                FDA2h:0008h    P OUT 76, AL
5A2Ah  5b                   FDA2h:000Ah    P POP BX
5A2Bh  bf 06 00             FDA2h:000Bh    P MOV DI, 0006
5A2Eh  89 3e 17 00          FDA2h:000Eh    P MOV WORD [0017], DI
5A32h  e8 16 fe             FDA3h:0002h    P CALL 584B
5A35h  72 13                FDA3h:0005h    P JC 5A4A
5A37h  e8 6c 00             FDA3h:0007h    P CALL 5AA6
5A3Ah  80 3e 19 00 04       FDA3h:000Ah    P CMP BYTE [0019], 04
5A3Fh  75 09                FDA3h:000Fh    P JNZ 5A4A
5A41h  f6 06 16 00 03       FDA4h:0001h    P TEST BYTE [0016], 03
5A46h  75 02                FDA4h:0006h    P JNZ 5A4A
5A48h  f8                   FDA4h:0008h    P CLC
5A49h  c3                   FDA4h:0009h    P RETN
5A4Ah  f9                   FDA4h:000Ah    P STC
5A4Bh  c3                   FDA4h:000Bh    P RETN
5A4Ch  c6 05 03             FDA4h:000Ch    P MOV BYTE [DI], 03
5A4Fh  8a 47 0c             FDA4h:000Fh    P MOV AL, BYTE [BX+0C]
5A52h  b1 05                FDA5h:0002h    P MOV CL, 05
5A54h  d2 e8                FDA5h:0004h    P SHR AL, CL
5A56h  88 45 01             FDA5h:0006h    P MOV BYTE [DI+01], AL
5A59h  c6 45 02 00          FDA5h:0009h    P MOV BYTE [DI+02], 00
5A5Dh  c6 45 03 00          FDA5h:000Dh    P MOV BYTE [DI+03], 00
5A61h  c6 45 04 04          FDA6h:0001h    P MOV BYTE [DI+04], 04
5A65h  8a 26 ef 00          FDA6h:0005h    P MOV AH, BYTE [00EF]
5A69h  88 65 05             FDA6h:0009h    P MOV BYTE [DI+05], AH
5A6Ch  53                   FDA6h:000Ch    P PUSH BX
5A6Dh  2e a1 02 00          FDA6h:000Dh    P MOV AX, [CS:0002]
5A71h  bb 82 64             FDA7h:0001h    P MOV BX, 6482
5A74h  e8 1f 01             FDA7h:0004h    P CALL 5B96
5A77h  b9 04 00             FDA7h:0007h    P MOV CX, 0004
5A7Ah  b8 10 00             FDA7h:000Ah    P MOV AX, 0010
5A7Dh  e8 a2 00             FDA7h:000Dh    P CALL 5B22
5A80h  b0 05                FDA8h:0000h    P MOV AL, 05
5A82h  e6 76                FDA8h:0002h    P OUT 76, AL
5A84h  5b                   FDA8h:0004h    P POP BX
5A85h  bf 06 00             FDA8h:0005h    P MOV DI, 0006
5A88h  89 3e 17 00          FDA8h:0008h    P MOV WORD [0017], DI
5A8Ch  e8 bc fd             FDA8h:000Ch    P CALL 584B
5A8Fh  72 13                FDA8h:000Fh    P JC 5AA4
5A91h  e8 12 00             FDA9h:0001h    P CALL 5AA6
5A94h  80 3e 19 00 04       FDA9h:0004h    P CMP BYTE [0019], 04
5A99h  75 09                FDA9h:0009h    P JNZ 5AA4
5A9Bh  f6 06 16 00 03       FDA9h:000Bh    P TEST BYTE [0016], 03
5AA0h  75 02                FDAAh:0000h    P JNZ 5AA4
5AA2h  f8                   FDAAh:0002h    P CLC
5AA3h  c3                   FDAAh:0003h    P RETN
5AA4h  f9                   FDAAh:0004h    P STC
5AA5h  c3                   FDAAh:0005h    P RETN
5AA6h  80 3e 05 00 ff       FDAAh:0006h    P CMP BYTE [0005], FF
5AABh  75 f9                FDAAh:000Bh    P JNZ 5AA6
5AADh  c6 06 05 00 00       FDAAh:000Dh    P MOV BYTE [0005], 00
5AB2h  c3                   FDABh:0002h    P RETN
5AB3h  b8 01 00             FDABh:0003h    P MOV AX, 0001
5AB6h  8a 0e ed 00          FDABh:0006h    P MOV CL, BYTE [00ED]
5ABAh  d3 e0                FDABh:000Ah    P SHL AX, CL
5ABCh  b9 80 00             FDABh:000Ch    P MOV CX, 0080
5ABFh  f7 e1                FDABh:000Fh    P MUL CX
5AC1h  26 a3 6b 00          FDACh:0001h    P MOV [ES:006B], AX
5AC5h  8b 0e de 00          FDACh:0005h    P MOV CX, WORD [00DE]
5AC9h  26 88 0e 6a 00       FDACh:0009h    P MOV BYTE [ES:006A], CL
5ACEh  f7 e1                FDACh:000Eh    P MUL CX
5AD0h  26 a3 6d 00          FDADh:0000h    P MOV [ES:006D], AX
5AD4h  b8 01 00             FDADh:0004h    P MOV AX, 0001
5AD7h  8a 0e e0 00          FDADh:0007h    P MOV CL, BYTE [00E0]
5ADBh  d3 e0                FDADh:000Bh    P SHL AX, CL
5ADDh  b9 80 00             FDADh:000Dh    P MOV CX, 0080
5AE0h  f7 e1                FDAEh:0000h    P MUL CX
5AE2h  26 a3 7a 00          FDAEh:0002h    P MOV [ES:007A], AX
5AE6h  a1 e5 00             FDAEh:0006h    P MOV AX, [00E5]
5AE9h  40                   FDAEh:0009h    P INC AX
5AEAh  26 a3 6f 00          FDAEh:000Ah    P MOV [ES:006F], AX
5AEEh  b9 20 00             FDAEh:000Eh    P MOV CX, 0020
5AF1h  f7 e1                FDAFh:0001h    P MUL CX
5AF3h  26 a3 73 00          FDAFh:0003h    P MOV [ES:0073], AX
5AF7h  ba 00 00             FDAFh:0007h    P MOV DX, 0000
5AFAh  26 8b 0e 6b 00       FDAFh:000Ah    P MOV CX, WORD [ES:006B]
5AFFh  f7 f1                FDAFh:000Fh    P DIV CX
5B01h  83 fa 00             FDB0h:0001h    P CMP DX, +00
5B04h  74 01                FDB0h:0004h    P JZ 5B07
5B06h  40                   FDB0h:0006h    P INC AX
5B07h  26 a3 71 00          FDB0h:0007h    P MOV [ES:0071], AX
5B0Bh  a0 e2 00             FDB0h:000Bh    P MOV AL, [00E2]
5B0Eh  26 a2 79 00          FDB0h:000Eh    P MOV [ES:0079], AL
5B12h  26 a1 7a 00          FDB1h:0002h    P MOV AX, [ES:007A]
5B16h  33 d2                FDB1h:0006h    P XOR DX, DX
5B18h  26 f7 36 6b 00       FDB1h:0008h    P DIV WORD [ES:006B]
5B1Dh  26 a3 7e 00          FDB1h:000Dh    P MOV [ES:007E], AX

; --- [UKLAR] 5B20h-5B6Fh  (fysisk FDB20h-FDB6Fh, 80 B)  nået R=0 P=37  MOV=40% CTRL=5% DB=0% 1B=40% sjelden=0% FF=0% top=19% dist=60% ascii=33% memMOV=100% avgL=2.5 R=0% n=20 [statistik over 5B10h-5B3Fh] ---
5B21h  c3                   FDB2h:0001h    P ? RETN
5B22h  52                   FDB2h:0002h    P ? PUSH DX
5B23h  51                   FDB2h:0003h    P ? PUSH CX
5B24h  50                   FDB2h:0004h    P ? PUSH AX
5B25h  8b 16 1f 00          FDB2h:0005h    P ? MOV DX, WORD [001F]
5B29h  a1 1a 00             FDB2h:0009h    P ? MOV AX, [001A]
5B2Ch  ef                   FDB2h:000Ch    P ? OUT DX, AX
5B2Dh  8b 16 1d 00          FDB2h:000Dh    P ? MOV DX, WORD [001D]
5B31h  32 e4                FDB3h:0001h    P ? XOR AH, AH
5B33h  a0 1c 00             FDB3h:0003h    P ? MOV AL, [001C]
5B36h  ef                   FDB3h:0006h    P ? OUT DX, AX
5B37h  8b 16 23 00          FDB3h:0007h    P ? MOV DX, WORD [0023]
5B3Bh  58                   FDB3h:000Bh    P ? POP AX
5B3Ch  ef                   FDB3h:000Ch    P ? OUT DX, AX
5B3Dh  33 c0                FDB3h:000Dh    P ? XOR AX, AX
5B3Fh  8b 16 21 00          FDB3h:000Fh    P ? MOV DX, WORD [0021]
5B43h  ef                   FDB4h:0003h    P ? OUT DX, AX
5B44h  8b 16 25 00          FDB4h:0004h    P ? MOV DX, WORD [0025]
5B48h  58                   FDB4h:0008h    P ? POP AX
5B49h  ef                   FDB4h:0009h    P ? OUT DX, AX
5B4Ah  8b 16 27 00          FDB4h:000Ah    P ? MOV DX, WORD [0027]
5B4Eh  b8 66 ae             FDB4h:000Eh    P ? MOV AX, AE66
5B51h  ef                   FDB5h:0001h    P ? OUT DX, AX
5B52h  5a                   FDB5h:0002h    P ? POP DX
5B53h  c3                   FDB5h:0003h    P ? RETN
5B54h  52                   FDB5h:0004h    P ? PUSH DX
5B55h  50                   FDB5h:0005h    P ? PUSH AX
5B56h  8b 16 23 00          FDB5h:0006h    P ? MOV DX, WORD [0023]
5B5Ah  a1 1a 00             FDB5h:000Ah    P ? MOV AX, [001A]
5B5Dh  ef                   FDB5h:000Dh    P ? OUT DX, AX
5B5Eh  8b 16 21 00          FDB5h:000Eh    P ? MOV DX, WORD [0021]
5B62h  32 e4                FDB6h:0002h    P ? XOR AH, AH
5B64h  a0 1c 00             FDB6h:0004h    P ? MOV AL, [001C]
5B67h  ef                   FDB6h:0007h    P ? OUT DX, AX
5B68h  8b 16 1f 00          FDB6h:0008h    P ? MOV DX, WORD [001F]
5B6Ch  b8 10 00             FDB6h:000Ch    P ? MOV AX, 0010
5B6Fh  ef                   FDB6h:000Fh    P ? OUT DX, AX

; --- [KODE] 5B70h-5CBFh  (fysisk FDB70h-FDCBFh, 336 B)  nået R=0 P=139  MOV=41% CTRL=5% DB=0% 1B=41% sjelden=0% FF=0% top=15% dist=58% ascii=23% memMOV=56% avgL=2.1 R=0% n=22 [statistik over 5B60h-5B8Fh] ---
5B70h  33 c0                FDB7h:0000h    P XOR AX, AX
5B72h  8b 16 1d 00          FDB7h:0002h    P MOV DX, WORD [001D]
5B76h  ef                   FDB7h:0006h    P OUT DX, AX
5B77h  8b 16 25 00          FDB7h:0007h    P MOV DX, WORD [0025]
5B7Bh  8b c1                FDB7h:000Bh    P MOV AX, CX
5B7Dh  ef                   FDB7h:000Dh    P OUT DX, AX
5B7Eh  8b 16 27 00          FDB7h:000Eh    P MOV DX, WORD [0027]
5B82h  b8 a6 76             FDB8h:0002h    P MOV AX, 76A6
5B85h  ef                   FDB8h:0005h    P OUT DX, AX
5B86h  58                   FDB8h:0006h    P POP AX
5B87h  5a                   FDB8h:0007h    P POP DX
5B88h  c3                   FDB8h:0008h    P RETN
5B89h  51                   FDB8h:0009h    P PUSH CX
5B8Ah  b5 c0                FDB8h:000Ah    P MOV CH, C0
5B8Ch  e4 70                FDB8h:000Ch    P IN AL, 70
5B8Eh  22 c5                FDB8h:000Eh    P AND AL, CH
5B90h  0a c4                FDB9h:0000h    P OR AL, AH
5B92h  e6 70                FDB9h:0002h    P OUT 70, AL
5B94h  59                   FDB9h:0004h    P POP CX
5B95h  c3                   FDB9h:0005h    P RETN
5B96h  b1 04                FDB9h:0006h    P MOV CL, 04
5B98h  d3 c0                FDB9h:0008h    P ROL AX, CL
5B9Ah  8a e8                FDB9h:000Ah    P MOV CH, AL
5B9Ch  24 f0                FDB9h:000Ch    P AND AL, F0
5B9Eh  03 c3                FDB9h:000Eh    P ADD AX, BX
5BA0h  80 d5 00             FDBAh:0000h    P ADC CH, 00
5BA3h  80 e5 0f             FDBAh:0003h    P AND CH, 0F
5BA6h  a3 1a 00             FDBAh:0006h    P MOV [001A], AX
5BA9h  88 2e 1c 00          FDBAh:0009h    P MOV BYTE [001C], CH
5BADh  c3                   FDBAh:000Dh    P RETN
5BAEh  52                   FDBAh:000Eh    P PUSH DX
5BAFh  51                   FDBAh:000Fh    P PUSH CX
5BB0h  50                   FDBBh:0000h    P PUSH AX
5BB1h  e8 1e 00             FDBBh:0001h    P CALL 5BD2
5BB4h  ba 80 00             FDBBh:0004h    P MOV DX, 0080
5BB7h  58                   FDBBh:0007h    P POP AX
5BB8h  d0 e0                FDBBh:0008h    P SHL AL, 1
5BBAh  d0 e0                FDBBh:000Ah    P SHL AL, 1
5BBCh  32 e4                FDBBh:000Ch    P XOR AH, AH
5BBEh  03 d0                FDBBh:000Eh    P ADD DX, AX
5BC0h  ec                   FDBCh:0000h    P IN AL, DX
5BC1h  83 c2 02             FDBCh:0001h    P ADD DX, +02
5BC4h  86 e0                FDBCh:0004h    P XCHG AL, AH
5BC6h  ec                   FDBCh:0006h    P IN AL, DX
5BC7h  b1 04                FDBCh:0007h    P MOV CL, 04
5BC9h  d2 e4                FDBCh:0009h    P SHL AH, CL
5BCBh  24 0f                FDBCh:000Bh    P AND AL, 0F
5BCDh  0a c4                FDBCh:000Dh    P OR AL, AH
5BCFh  59                   FDBCh:000Fh    P POP CX
5BD0h  5a                   FDBDh:0000h    P POP DX
5BD1h  c3                   FDBDh:0001h    P RETN
5BD2h  ba 70 00             FDBDh:0002h    P MOV DX, 0070
5BD5h  ec                   FDBDh:0005h    P IN AL, DX
5BD6h  24 3f                FDBDh:0006h    P AND AL, 3F
5BD8h  b1 06                FDBDh:0008h    P MOV CL, 06
5BDAh  d2 e4                FDBDh:000Ah    P SHL AH, CL
5BDCh  0a c4                FDBDh:000Ch    P OR AL, AH
5BDEh  ee                   FDBDh:000Eh    P OUT DX, AL
5BDFh  c3                   FDBDh:000Fh    P RETN
5BE0h  fa ba 02 00 b0 fd ee ba 22 ff b8 00 80 ef fb b8 ? |........".......|
5BF0h  02 02 e8 49 bc b9 32 00 b0 20 e8 60 bc e2 fb b8 ? |...I..2.. .`....|
5C00h  02 02 e8 39 bc b9 ff ff b8 e5 0e e8 4b bd e8 7d ? |...9........K..}|
5C10h  00 bb 2b 00 33 f6 b9 05 00                      ? |..+.3....|
5C19h  51                   FDC1h:0009h    P PUSH CX
5C1Ah  80 3f 00             FDC1h:000Ah    P CMP BYTE [BX], 00
5C1Dh  74 03                FDC1h:000Dh    P JZ 5C22
5C1Fh  e8 76 00             FDC1h:000Fh    P CALL 5C98
5C22h  59                   FDC2h:0002h    P POP CX
5C23h  43                   FDC2h:0003h    P INC BX
5C24h  46                   FDC2h:0004h    P INC SI
5C25h  e2 f2                FDC2h:0005h    P LOOP 5C19
5C27h  33 c0                FDC2h:0007h    P XOR AX, AX
5C29h  8e c0                FDC2h:0009h    P MOV ES, AX
5C2Bh  26 80 3e 5d 00 ff    FDC2h:000Bh    P CMP BYTE [ES:005D], FF
5C31h  75 0c                FDC3h:0001h    P JNZ 5C3F
5C33h  be 06 00             FDC3h:0003h    P MOV SI, 0006
5C36h  e8 5f 00             FDC3h:0006h    P CALL 5C98
5C39h  be 07 00             FDC3h:0009h    P MOV SI, 0007
5C3Ch  e8 59 00             FDC3h:000Ch    P CALL 5C98
5C3Fh  b8 02 14             FDC3h:000Fh    P MOV AX, 1402
5C42h  e8 f9 bb             FDC4h:0002h    P CALL 183E
5C45h  b8 eb 0f             FDC4h:0005h    P MOV AX, 0FEB
5C48h  b9 08 00             FDC4h:0008h    P MOV CX, 0008
5C4Bh  e8 0b bd             FDC4h:000Bh    P CALL 1959
5C4Eh  50                   FDC4h:000Eh    P PUSH AX
5C4Fh  58                   FDC4h:000Fh    P POP AX
5C50h  e8 23 bd             FDC5h:0000h    P CALL 1976
5C53h  50                   FDC5h:0003h    P PUSH AX
5C54h  3c 4e                FDC5h:0004h    P CMP AL, 4E
5C56h  74 25                FDC5h:0006h    P JZ 5C7D
5C58h  3c 4b                FDC5h:0008h    P CMP AL, 4B
5C5Ah  74 29                FDC5h:000Ah    P JZ 5C85
5C5Ch  3c 50                FDC5h:000Ch    P CMP AL, 50
5C5Eh  74 25                FDC5h:000Eh    P JZ 5C85
5C60h  2c 41                FDC6h:0000h    P SUB AL, 41
5C62h  3c 04                FDC6h:0002h    P CMP AL, 04
5C64h  7f e9                FDC6h:0004h    P JG 5C4F
5C66h  3c 00                FDC6h:0006h    P CMP AL, 00
5C68h  72 e5                FDC6h:0008h    P JC 5C4F
5C6Ah  bb 2b 00             FDC6h:000Ah    P MOV BX, 002B
5C6Dh  d7                   FDC6h:000Dh    P XLAT
5C6Eh  3c 00                FDC6h:000Eh    P CMP AL, 00
5C70h  74 dd                FDC7h:0000h    P JZ 5C4F
5C72h  58                   FDC7h:0002h    P POP AX
5C73h  50                   FDC7h:0003h    P PUSH AX
5C74h  e8 e6 bb             FDC7h:0004h    P CALL 185D
5C77h  58                   FDC7h:0007h    P POP AX
5C78h  26 a2 67 00          FDC7h:0008h    P MOV [ES:0067], AL
5C7Ch  c3                   FDC7h:000Ch    P RETN
5C7Dh  26 80 3e 5d 00 ff    FDC7h:000Dh    P CMP BYTE [ES:005D], FF
5C83h  75 ca                FDC8h:0003h    P JNZ 5C4F
5C85h  e8 d5 bb             FDC8h:0005h    P CALL 185D
5C88h  58                   FDC8h:0008h    P POP AX
5C89h  26 a2 67 00          FDC8h:0009h    P MOV [ES:0067], AL
5C8Dh  c3                   FDC8h:000Dh    P RETN
5C8Eh  b8 f8 0e             FDC8h:000Eh    P MOV AX, 0EF8
5C91h  b9 ff ff             FDC9h:0001h    P MOV CX, FFFF
5C94h  e8 c2 bc             FDC9h:0004h    P CALL 1959
5C97h  c3                   FDC9h:0007h    P RETN
5C98h  1e                   FDC9h:0008h    P PUSH DS
5C99h  53                   FDC9h:0009h    P PUSH BX
5C9Ah  50                   FDC9h:000Ah    P PUSH AX
5C9Bh  56                   FDC9h:000Bh    P PUSH SI
5C9Ch  b8 00 f8             FDC9h:000Ch    P MOV AX, F800
5C9Fh  8e d8                FDC9h:000Fh    P MOV DS, AX
5CA1h  d1 e6                FDCAh:0001h    P SHL SI, 1
5CA3h  bb fa 0e             FDCAh:0003h    P MOV BX, 0EFA
5CA6h  b9 ff ff             FDCAh:0006h    P MOV CX, FFFF
5CA9h  8b 00                FDCAh:0009h    P MOV AX, WORD [BX+SI]
5CABh  e8 ab bc             FDCAh:000Bh    P CALL 1959
5CAEh  e8 dd ff             FDCAh:000Eh    P CALL 5C8E
5CB1h  5e                   FDCBh:0001h    P POP SI
5CB2h  58                   FDCBh:0002h    P POP AX
5CB3h  5b                   FDCBh:0003h    P POP BX
5CB4h  1f                   FDCBh:0004h    P POP DS
5CB5h  c3                   FDCBh:0005h    P RETN
5CB6h  50                   FDCBh:0006h    P PUSH AX
5CB7h  56                   FDCBh:0007h    P PUSH SI
5CB8h  be cc 00             FDCBh:0008h    P MOV SI, 00CC
5CBBh  fc                   FDCBh:000Bh    P CLD
5CBCh  ac                   FDCBh:000Ch    P LODSB
5CBDh  3c 52                FDCBh:000Dh    P CMP AL, 52
5CBFh  75 21                FDCBh:000Fh    P JNZ 5CE2

; --- [DATA] 5CC0h-5CCFh  (fysisk FDCC0h-FDCCFh, 16 B)  nået R=0 P=9  MOV=3% CTRL=3% DB=0% 1B=52% sjelden=0% FF=2% top=15% dist=58% ascii=60% memMOV=0% avgL=1.5 R=0% n=31 [statistik over 5CB0h-5CDFh] ---
5CC0h  21 ac 3c 43 75 1c ac 3c 37 75 17 ac 3c 35 75 12 |!.<Cu..<7u..<5u.|

; --- [KODE] 5CD0h-61AFh  (fysisk FDCD0h-FE1AFh, 1248 B)  nået R=0 P=262  MOV=7% CTRL=10% DB=0% 1B=50% sjelden=0% FF=0% top=12% dist=56% ascii=58% memMOV=0% avgL=1.6 R=0% n=30 [statistik over 5CC0h-5CEFh] ---
5CD0h  ac                   FDCDh:0000h    P LODSB
5CD1h  3c 30                FDCDh:0001h    P CMP AL, 30
5CD3h  74 04                FDCDh:0003h    P JZ 5CD9
5CD5h  3c 58                FDCDh:0005h    P CMP AL, 58
5CD7h  75 09                FDCDh:0007h    P JNZ 5CE2
5CD9h  ac                   FDCDh:0009h    P LODSB
5CDAh  3c 20                FDCDh:000Ah    P CMP AL, 20
5CDCh  75 04                FDCDh:000Ch    P JNZ 5CE2
5CDEh  5e                   FDCDh:000Eh    P POP SI
5CDFh  58                   FDCDh:000Fh    P POP AX
5CE0h  f8                   FDCEh:0000h    P CLC
5CE1h  c3                   FDCEh:0001h    P RETN
5CE2h  5e                   FDCEh:0002h    P POP SI
5CE3h  58                   FDCEh:0003h    P POP AX
5CE4h  f9                   FDCEh:0004h    P STC
5CE5h  c3                   FDCEh:0005h    P RETN
5CE6h  50                   FDCEh:0006h    P PUSH AX
5CE7h  51                   FDCEh:0007h    P PUSH CX
5CE8h  b8 00 30             FDCEh:0008h    P MOV AX, 3000
5CEBh  e8 50 bb             FDCEh:000Bh    P CALL 183E
5CEEh  b9 50 00             FDCEh:000Eh    P MOV CX, 0050
5CF1h  33 c0                FDCFh:0001h    P XOR AX, AX
5CF3h  b0 20                FDCFh:0003h    P MOV AL, 20
5CF5h  e8 65 bb             FDCFh:0005h    P CALL 185D
5CF8h  e2 f7                FDCFh:0008h    P LOOP 5CF1
5CFAh  59                   FDCFh:000Ah    P POP CX
5CFBh  58                   FDCFh:000Bh    P POP AX
5CFCh  c3                   FDCFh:000Ch    P RETN
5CFDh  50                   FDCFh:000Dh    P PUSH AX
5CFEh  51                   FDCFh:000Eh    P PUSH CX
5CFFh  b8 00 00             FDCFh:000Fh    P MOV AX, 0000
5D02h  05 00 01             FDD0h:0002h    P ADD AX, 0100
5D05h  e8 36 bb             FDD0h:0005h    P CALL 183E
5D08h  b9 80 07             FDD0h:0008h    P MOV CX, 0780
5D0Bh  33 c0                FDD0h:000Bh    P XOR AX, AX
5D0Dh  b0 20                FDD0h:000Dh    P MOV AL, 20
5D0Fh  e8 4b bb             FDD0h:000Fh    P CALL 185D
5D12h  e2 fb                FDD1h:0002h    P LOOP 5D0F
5D14h  59                   FDD1h:0004h    P POP CX
5D15h  58                   FDD1h:0005h    P POP AX
5D16h  c3                   FDD1h:0006h    P RETN
5D17h  3c 08                FDD1h:0007h    P CMP AL, 08
5D19h  74 08                FDD1h:0009h    P JZ 5D23
5D1Bh  3c 07                FDD1h:000Bh    P CMP AL, 07
5D1Dh  74 04                FDD1h:000Dh    P JZ 5D23
5D1Fh  3c 06                FDD1h:000Fh    P CMP AL, 06
5D21h  75 01                FDD2h:0001h    P JNZ 5D24
5D23h  c3                   FDD2h:0003h    P RETN
5D24h  1e                   FDD2h:0004h    P PUSH DS
5D25h  53                   FDD2h:0005h    P PUSH BX
5D26h  51                   FDD2h:0006h    P PUSH CX
5D27h  56                   FDD2h:0007h    P PUSH SI
5D28h  50                   FDD2h:0008h    P PUSH AX
5D29h  b8 00 02             FDD2h:0009h    P MOV AX, 0200
5D2Ch  e8 0f bb             FDD2h:000Ch    P CALL 183E
5D2Fh  b8 d7 0e             FDD2h:000Fh    P MOV AX, 0ED7
5D32h  b9 0e 00             FDD3h:0002h    P MOV CX, 000E
5D35h  e8 21 bc             FDD3h:0005h    P CALL 1959
5D38h  5e                   FDD3h:0008h    P POP SI
5D39h  56                   FDD3h:0009h    P PUSH SI
5D3Ah  b8 00 f8             FDD3h:000Ah    P MOV AX, F800
5D3Dh  8e d8                FDD3h:000Dh    P MOV DS, AX
5D3Fh  bb fa 0e             FDD3h:000Fh    P MOV BX, 0EFA
5D42h  d1 e6                FDD4h:0002h    P SHL SI, 1
5D44h  8b 00                FDD4h:0004h    P MOV AX, WORD [BX+SI]
5D46h  05 03 00             FDD4h:0006h    P ADD AX, 0003
5D49h  b9 ff ff             FDD4h:0009h    P MOV CX, FFFF
5D4Ch  e8 0a bc             FDD4h:000Ch    P CALL 1959
5D4Fh  58                   FDD4h:000Fh    P POP AX
5D50h  5e                   FDD5h:0000h    P POP SI
5D51h  59                   FDD5h:0001h    P POP CX
5D52h  5b                   FDD5h:0002h    P POP BX
5D53h  1f                   FDD5h:0003h    P POP DS
5D54h  c3                   FDD5h:0004h    P RETN
5D55h  b9 40 00 bb 92 64 33 c0 83 f9 20 75 04 b4 01 32 ? |.@...d3... u...2|
5D65h  c0 60 e8 44 fe 88 07 61 43 40 e2 ec c3 b9 3f 00 ? |.`.D...aC@....?.|
5D75h  bb 93 64 33 c0 fe c0 83 f9 20 75 04 b4 01 32 c0 ? |..d3..... u...2.|
5D85h  60 8a 0f e8 8a 00 61 43 fe c0 e2 eb c3 50 b8 00 ? |`.....aC.....P..|
5D95h  00 b3 00 b7 03 b9 20 00 50 e8 0d fe 02 d8 58 fe ? |...... .P.....X.|
5DA5h  c0 e2 f5 fe c4 b0 00 b9 20 00 fe cf 75 ea 80 fb ? |........ ...u...|
5DB5h  aa 74 03 f9 58 c3 f8 58 c3 b9 3f 00 ba 93 64 bb ? |.t..X..X..?...d.|
5DC5h  70 12 26 8b 07 53 8b da 89 07 5b 42 43 e2 f3 c3 ? |p.&..S....[BC...|
5DD5h  8b ed b4 00 e8 f6 fd e8 27 00 b4 01 e8 ee fd e8 ? |........'.......|
5DE5h  1f 00 b4 02 e8 e6 fd e8 17 00 b4 03 e8 de fd e8 ? |................|
5DF5h  0f 00 b4 00 e8 d6 fd ba 80 00 b0 0a ee 42 42 ee ? |.............BB.|
5E05h  c3 ba 80 00 32 c0 b9 40 00 ee 83 c2 02 e2 fa c3 ? |....2..@........|
5E15h  52 53 51 50 e8 92 fd 8a d8 b4 00 b0 00 e8 89 fd ? |RSQP............|
5E25h  8a f8 58 50 e8 a6 fd 58 ba 80 00                ? |..XP...X...|
5E30h  d0 e0                FDE3h:0000h    P SHL AL, 1
5E32h  d0 e0                FDE3h:0002h    P SHL AL, 1
5E34h  32 e4                FDE3h:0004h    P XOR AH, AH
5E36h  03 d0                FDE3h:0006h    P ADD DX, AX
5E38h  59                   FDE3h:0008h    P POP CX
5E39h  51                   FDE3h:0009h    P PUSH CX
5E3Ah  8a c1                FDE3h:000Ah    P MOV AL, CL
5E3Ch  b1 04                FDE3h:000Ch    P MOV CL, 04
5E3Eh  d2 e8                FDE3h:000Eh    P SHR AL, CL
5E40h  ee                   FDE4h:0000h    P OUT DX, AL
5E41h  59                   FDE4h:0001h    P POP CX
5E42h  8a c1                FDE4h:0002h    P MOV AL, CL
5E44h  24 0f                FDE4h:0004h    P AND AL, 0F
5E46h  83 c2 02             FDE4h:0006h    P ADD DX, +02
5E49h  ee                   FDE4h:0009h    P OUT DX, AL
5E4Ah  2a d9                FDE4h:000Ah    P SUB BL, CL
5E4Ch  02 fb                FDE4h:000Ch    P ADD BH, BL
5E4Eh  b4 00                FDE4h:000Eh    P MOV AH, 00
5E50h  e8 7f fd             FDE5h:0000h    P CALL 5BD2
5E53h  ba 80 00             FDE5h:0003h    P MOV DX, 0080
5E56h  8a c7                FDE5h:0006h    P MOV AL, BH
5E58h  b1 04                FDE5h:0008h    P MOV CL, 04
5E5Ah  d2 e8                FDE5h:000Ah    P SHR AL, CL
5E5Ch  ee                   FDE5h:000Ch    P OUT DX, AL
5E5Dh  8a c7                FDE5h:000Dh    P MOV AL, BH
5E5Fh  24 0f                FDE5h:000Fh    P AND AL, 0F
5E61h  83 c2 02             FDE6h:0001h    P ADD DX, +02
5E64h  ee                   FDE6h:0004h    P OUT DX, AL
5E65h  5b                   FDE6h:0005h    P POP BX
5E66h  5a                   FDE6h:0006h    P POP DX
5E67h  c3                   FDE6h:0007h    P RETN
5E68h  e8 92 fe e8 65 03 b8 00 00 e8 ca b9 b8 c9 0d b9 ? |....e...........|
5E78h  ff ff e8 dc ba b8 00 02 a3 8f 64 e8 b8 b9 b8 54 ? |..........d....T|
5E88h  14 b9 ff ff e8 ca ba 81 06 8f 64 00 02 bf af 12 ? |..........d.....|
5E98h  a1 8f 64 e8 a0 b9 26 80 3d ff 74 39 8b c7 b9 ff ? |..d...&.=.t9....|
5EA8h  ff 05 02 00 57 e8 a9 ba 5f 26 80 7d 3a 05 74 1a ? |....W..._&.}:.t.|
5EB8h  a1 8f 64 05 36 00 e8 7d b9 26 8a 5d 3a 32 ff d1 ? |..d.6..}.&.]:2..|
5EC8h  e3 57 b0 00 2e ff 97 5e 4a 5f 83 c7 3c 81 06 8f ? |.W.....^J_..<...|
5ED8h  64 00 01 eb bb c3 b8 e8 03 e8 90 bb b8 00 11 e8 ? |d...............|
5EE8h  54 b9 b8 83 14 b9 ff ff e8 66 ba e8 80 ba bf af ? |T........f......|
5EF8h  12 26 38 45 3b 74 0b 83 c7 3c 26 80 3d ff 75 f1 ? |.&8E;t...<&.=.u.|
5F08h  eb d4 57 e8 ef fd 5f 57 26 80 7d 3b 33 75 03 e8 ? |..W..._W&.};3u..|
5F18h  b9 02 b8 00 00 e8 1e b9                         ? |........|
5F20h  b8 c9 0d             FDF2h:0000h    P MOV AX, 0DC9
5F23h  b9 ff ff             FDF2h:0003h    P MOV CX, FFFF
5F26h  e8 30 ba             FDF2h:0006h    P CALL 1959
5F29h  5f                   FDF2h:0009h    P POP DI
5F2Ah  c3                   FDF2h:000Ah    P RETN
5F2Bh  57 26 80 7d 3a 05 74 2a b8 00 11 e8 05 b9 b8 8e ? |W&.}:.t*........|
5F3Bh  14 b9 ff ff e8 17 ba b8 00 04 e8 f6 b8 5f 57 8b ? |............._W.|
5F4Bh  c7 05 05 00                                     ? |....|
5F4Fh  b9 ff ff             FDF4h:000Fh    P MOV CX, FFFF
5F52h  e8 04 ba             FDF5h:0002h    P CALL 1959
5F55h  5f                   FDF5h:0005h    P POP DI
5F56h  57                   FDF5h:0006h    P PUSH DI
5F57h  b8 33 04             FDF5h:0007h    P MOV AX, 0433
5F5Ah  e8 e1 b8             FDF5h:000Ah    P CALL 183E
5F5Dh  26 8a 5d 3a          FDF5h:000Dh    P MOV BL, BYTE [ES:DI+3A]
5F61h  32 ff                FDF6h:0001h    P XOR BH, BH
5F63h  d1 e3                FDF6h:0003h    P SHL BX, 1
5F65h  b0 01                FDF6h:0005h    P MOV AL, 01
5F67h  2e ff 97 5e 4a       FDF6h:0007h    P CALL WORD [CS:BX+4A5E]
5F6Ch  5f                   FDF6h:000Ch    P POP DI
5F6Dh  c3                   FDF6h:000Dh    P RETN
5F6Eh  6c 4a 35 4b 97 4b 05 4b bb 4a 11 4c 31 4c 57 50 ? |lJ5K.K.K.J.L1LWP|
5F7Eh  be 92 64 26 8a 05 32 e4 03 f0 8a 1c 32 ff 58 0a ? |..d&..2.....2.X.|
5F8Eh  c0 75 07 8b c3 e8 a2 b9 5f c3 53 56 b9 01 00 b8 ? |.u......_.SV....|
5F9Eh  7c 14 e8 bd c6 3d ff 00 73 06                   ? ||....=..s.|
5FA8h  5e                   FDFAh:0008h    P POP SI
5FA9h  88 04                FDFAh:0009h    P MOV BYTE [SI], AL
5FABh  5b                   FDFAh:000Bh    P POP BX
5FACh  5f                   FDFAh:000Ch    P POP DI
5FADh  c3                   FDFAh:000Dh    P RETN
5FAEh  b8 33 04 e8 8a b8 b9 1d 00 b0 20 e8 a1 b8 e2 f9 ? |.3........ .....|
5FBEh  b8 33 04 e8 7a b8 5e 5b 5f b0 01 eb b1 57 50 be ? |.3..z.^[_....WP.|
5FCEh  92 64 26 8a 05 32 e4 03 f0 8b 1c 58 0a c0 75 07 ? |.d&..2.....X..u.|
5FDEh  8b c3 e8 55 b9 5f c3 56 b9 01 00 b8 7c 14 e8 71 ? |...U._.V....|..q|
5FEEh  c6 3d 01 40 73 05 5e 89 04 5f c3 b8 33 04 e8 3f ? |.=.@s.^.._..3..?|
5FFEh  b8 b9 1d 00 b0 20 e8 56 b8 e2 f9 b8 33 04 e8 2f ? |..... .V....3../|
600Eh  b8 5e 5f b0 01 eb b6 57 50                      ? |.^_....WP|
6017h  be 92 64             FE01h:0007h    P MOV SI, 6492
601Ah  26 8a 05             FE01h:000Ah    P MOV AL, BYTE [ES:DI]
601Dh  32 e4                FE01h:000Dh    P XOR AH, AH
601Fh  03 f0                FE01h:000Fh    P ADD SI, AX
6021h  8b 1c                FE02h:0001h    P MOV BX, WORD [SI]
6023h  81 c3 c3 02          FE02h:0003h    P ADD BX, 02C3
6027h  58                   FE02h:0007h    P POP AX
6028h  0a c0                FE02h:0008h    P OR AL, AL
602Ah  75 07                FE02h:000Ah    P JNZ 6033
602Ch  8b c3                FE02h:000Ch    P MOV AX, BX
602Eh  e8 07 b9             FE02h:000Eh    P CALL 1938
6031h  5f                   FE03h:0001h    P POP DI
6032h  c3                   FE03h:0002h    P RETN
6033h  56                   FE03h:0003h    P PUSH SI
6034h  b9 01 00             FE03h:0004h    P MOV CX, 0001
6037h  b8 7c 14             FE03h:0007h    P MOV AX, 147C
603Ah  e8 23 c6             FE03h:000Ah    P CALL 2660
603Dh  2d c3 02             FE03h:000Dh    P SUB AX, 02C3
6040h  5e                   FE04h:0000h    P POP SI
6041h  89 04                FE04h:0001h    P MOV WORD [SI], AX
6043h  5f                   FE04h:0003h    P POP DI
6044h  c3                   FE04h:0004h    P RETN
6045h  57                   FE04h:0005h    P PUSH DI
6046h  50                   FE04h:0006h    P PUSH AX
6047h  be 92 64             FE04h:0007h    P MOV SI, 6492
604Ah  26 8a 05             FE04h:000Ah    P MOV AL, BYTE [ES:DI]
604Dh  32 e4                FE04h:000Dh    P XOR AH, AH
604Fh  03 f0                FE04h:000Fh    P ADD SI, AX
6051h  56                   FE05h:0001h    P PUSH SI
6052h  8a 04                FE05h:0002h    P MOV AL, BYTE [SI]
6054h  26 22 45 01          FE05h:0004h    P AND AL, BYTE [ES:DI+01]
6058h  b8 79 14             FE05h:0008h    P MOV AX, 1479
605Bh  74 03                FE05h:000Bh    P JZ 6060
605Dh  b8 76 14             FE05h:000Dh    P MOV AX, 1476
6060h  b9 01 00             FE06h:0000h    P MOV CX, 0001
6063h  e8 f3 b8             FE06h:0003h    P CALL 1959
6066h  5e                   FE06h:0006h    P POP SI
6067h  58                   FE06h:0007h    P POP AX
6068h  0a c0                FE06h:0008h    P OR AL, AL
606Ah  75 02                FE06h:000Ah    P JNZ 606E
606Ch  5f                   FE06h:000Ch    P POP DI
606Dh  c3                   FE06h:000Dh    P RETN
606Eh  56                   FE06h:000Eh    P PUSH SI
606Fh  b0 2f                FE06h:000Fh    P MOV AL, 2F
6071h  e8 e9 b7             FE07h:0001h    P CALL 185D
6074h  e8 ff b8             FE07h:0004h    P CALL 1976
6077h  3c 0d                FE07h:0007h    P CMP AL, 0D
6079h  74 29                FE07h:0009h    P JZ 60A4
607Bh  50                   FE07h:000Bh    P PUSH AX
607Ch  e8 de b7             FE07h:000Ch    P CALL 185D
607Fh  e8 f4 b8             FE07h:000Fh    P CALL 1976
6082h  58                   FE08h:0002h    P POP AX
6083h  3c 4e                FE08h:0003h    P CMP AL, 4E
6085h  74 08                FE08h:0005h    P JZ 608F
6087h  3c 59                FE08h:0007h    P CMP AL, 59
6089h  74 10                FE08h:0009h    P JZ 609B
608Bh  5e                   FE08h:000Bh    P POP SI
608Ch  5f                   FE08h:000Ch    P POP DI
608Dh  eb b6                FE08h:000Dh    P JMPS 6045
608Fh  5e                   FE08h:000Fh    P POP SI
6090h  5f                   FE09h:0000h    P POP DI
6091h  26 8a 65 01          FE09h:0001h    P MOV AH, BYTE [ES:DI+01]
6095h  80 f4 ff             FE09h:0005h    P XOR AH, FF
6098h  20 24                FE09h:0008h    P AND BYTE [SI], AH
609Ah  c3                   FE09h:000Ah    P RETN
609Bh  5e                   FE09h:000Bh    P POP SI
609Ch  5f                   FE09h:000Ch    P POP DI
609Dh  26 8a 65 01          FE09h:000Dh    P MOV AH, BYTE [ES:DI+01]
60A1h  08 24                FE0Ah:0001h    P OR BYTE [SI], AH
60A3h  c3                   FE0Ah:0003h    P RETN
60A4h  5e                   FE0Ah:0004h    P POP SI
60A5h  5f                   FE0Ah:0005h    P POP DI
60A6h  c3                   FE0Ah:0006h    P RETN
60A7h  57 50 be 92 64 26 8a 05 32 e4 03 f0 83 c6 20 80 ? |WP..d&..2..... .|
60B7h  3c 00                                           ? |<.|
60B9h  75 10                FE0Bh:0009h    P JNZ 60CB
60BBh  b8 7d 14             FE0Bh:000Bh    P MOV AX, 147D
60BEh  b9 ff ff             FE0Bh:000Eh    P MOV CX, FFFF
60C1h  e8 95 b8             FE0Ch:0001h    P CALL 1959
60C4h  58                   FE0Ch:0004h    P POP AX
60C5h  0a c0                FE0Ch:0005h    P OR AL, AL
60C7h  75 1e                FE0Ch:0007h    P JNZ 60E7
60C9h  5f                   FE0Ch:0009h    P POP DI
60CAh  c3                   FE0Ch:000Ah    P RETN
60CBh  56                   FE0Ch:000Bh    P PUSH SI
60CCh  b9 08 00             FE0Ch:000Ch    P MOV CX, 0008
60CFh  32 e4                FE0Ch:000Fh    P XOR AH, AH
60D1h  8a 04                FE0Dh:0001h    P MOV AL, BYTE [SI]
60D3h  3c 20                FE0Dh:0003h    P CMP AL, 20
60D5h  74 08                FE0Dh:0005h    P JZ 60DF
60D7h  60                   FE0Dh:0007h    P PUSHA
60D8h  e8 82 b7             FE0Dh:0008h    P CALL 185D
60DBh  61                   FE0Dh:000Bh    P POPA
60DCh  46                   FE0Dh:000Ch    P INC SI
60DDh  e2 f2                FE0Dh:000Dh    P LOOP 60D1
60DFh  5e                   FE0Dh:000Fh    P POP SI
60E0h  58                   FE0Eh:0000h    P POP AX
60E1h  0a c0                FE0Eh:0001h    P OR AL, AL
60E3h  75 02                FE0Eh:0003h    P JNZ 60E7
60E5h  5f                   FE0Eh:0005h    P POP DI
60E6h  c3                   FE0Eh:0006h    P RETN
60E7h  56                   FE0Eh:0007h    P PUSH SI
60E8h  b0 2f                FE0Eh:0008h    P MOV AL, 2F
60EAh  e8 70 b7             FE0Eh:000Ah    P CALL 185D
60EDh  b9 08 00             FE0Eh:000Dh    P MOV CX, 0008
60F0h  be 87 64             FE0Fh:0000h    P MOV SI, 6487
60F3h  e8 80 b8             FE0Fh:0003h    P CALL 1976
60F6h  3c 0d                FE0Fh:0006h    P CMP AL, 0D
60F8h  74 17                FE0Fh:0008h    P JZ 6111
60FAh  88 04                FE0Fh:000Ah    P MOV BYTE [SI], AL
60FCh  e8 5e b7             FE0Fh:000Ch    P CALL 185D
60FFh  46                   FE0Fh:000Fh    P INC SI
6100h  e2 f1                FE10h:0000h    P LOOP 60F3
6102h  5f                   FE10h:0002h    P POP DI
6103h  06                   FE10h:0003h    P PUSH ES
6104h  1e                   FE10h:0004h    P PUSH DS
6105h  07                   FE10h:0005h    P POP ES
6106h  b9 08 00             FE10h:0006h    P MOV CX, 0008
6109h  be 87 64             FE10h:0009h    P MOV SI, 6487
610Ch  f3 a4                FE10h:000Ch    P REP MOVSB
610Eh  07                   FE10h:000Eh    P POP ES
610Fh  5f                   FE10h:000Fh    P POP DI
6110h  c3                   FE11h:0000h    P RETN
6111h  83 f9 08             FE11h:0001h    P CMP CX, +08
6114h  75 03                FE11h:0004h    P JNZ 6119
6116h  5e                   FE11h:0006h    P POP SI
6117h  5f                   FE11h:0007h    P POP DI
6118h  c3                   FE11h:0008h    P RETN
6119h  c6 04 20             FE11h:0009h    P MOV BYTE [SI], 20
611Ch  46                   FE11h:000Ch    P INC SI
611Dh  e2 fa                FE11h:000Dh    P LOOP 6119
611Fh  eb e1                FE11h:000Fh    P JMPS 6102
6121h  26 80 7d 3b 4e 74 03 e8 47 fc c6 06 91 64 00 b8 ? |&.};Nt..G....d..|
6131h  00 02 e8 08 b7 b0 20 b9 40 06 e8 1f b7 e2 fb c3 ? |...... .@.......|
6141h  57 50 be 92 64 26 8a 05 32 e4 03 f0 8a 1c 32 ff ? |WP..d&..2.....2.|
6151h  8b c3 e8 07 b7 58 0a c0 75 02 5f c3 56 b0 2f e8 ? |.....X..u._.V./.|
6161h  fa b6 e8 10 b8 3c 0d 74 30 50 e8 ef b6 e8 05 b8 ? |.....<.t0P......|
6171h  58 50 e8 27 00 58 73 1c b8 33 04 e8 bf b6 b9 1d ? |XP.'.Xs..3......|
6181h  00 b0 20 e8 d6 b6 e2 f9 b8 33 04 e8 af b6 5e 5f ? |.. ......3....^_|
6191h  b0 01 eb ac 5e 5f 88 04 c3 5e 5f c3 50 53 3c 4e ? |....^_...^_.PS<N|
61A1h  74 1b 2c 41 3c 05 7d 26 1e 50 b8 00 3a 8e d8    ? |t.,A<.}&.P..:..|

; --- [UKLAR] 61B0h-61BFh  (fysisk FE1B0h-FE1BFh, 16 B)  intet nået  MOV=19% CTRL=4% DB=0% 1B=52% sjelden=4% FF=0% top=15% dist=71% ascii=44% memMOV=0% avgL=1.7 R=0% n=27 [statistik over 61A0h-61CFh] ---
61B0h  58 bb 2b 00 d7 1f 3c 00 74 15 f8 5b 58 c3 06 50 ? |X.+...<.t..[X..P|

; --- [KODE] 61C0h-620Fh  (fysisk FE1C0h-FE20Fh, 80 B)  intet nået  MOV=22% CTRL=15% DB=0% 1B=56% sjelden=4% FF=4% top=15% dist=67% ascii=31% memMOV=0% avgL=1.9 R=0% n=27 [statistik over 61B0h-61DFh] ---
61C0h  b8 00 00 8e c0 26 80 3e 5d 00 00 58 07 75 eb f9 ? |.....&.>]..X.u..|
61D0h  5b 58 c3 b8 00 14 e8 65 b6 b8 b1 14 b9 ff ff e8 ? |[X.....e........|
61E0h  77 b7 b8 00 15 05 0a 00 e8 53 b6 b8 f5 14 b9 12 ? |w........S......|
61F0h  00 e8 65 b7 1e b8 00 3a 8e d8 bb 2b 00 32 c0 b9 ? |..e....:...+.2..|
6200h  05 00 50 d7 3c 00 58 74 04 fe c0 e2 f5 1f 83 f9 ? |..P.<.Xt........|

; --- [UKLAR] 6210h-621Fh  (fysisk FE210h-FE21Fh, 16 B)  nået R=0 P=8  MOV=15% CTRL=7% DB=0% 1B=44% sjelden=4% FF=0% top=6% dist=67% ascii=38% memMOV=0% avgL=1.7 R=0% n=27 [statistik over 6200h-622Fh] ---
6210h  05 74 1f                                        ? |.t.|
6213h  b8 05 00             FE21h:0003h    P ? MOV AX, 0005
6216h  2b c1                FE21h:0006h    P ? SUB AX, CX
6218h  8b c8                FE21h:0008h    P ? MOV CX, AX
621Ah  b0 41                FE21h:000Ah    P ? MOV AL, 41
621Ch  eb 09                FE21h:000Ch    P ? JMPS 6227
621Eh  51                   FE21h:000Eh    P ? PUSH CX
621Fh  50                   FE21h:000Fh    P ? PUSH AX

; --- [KODE] 6220h-629Fh  (fysisk FE220h-FE29Fh, 128 B)  nået R=0 P=25  MOV=20% CTRL=8% DB=0% 1B=40% sjelden=0% FF=0% top=6% dist=75% ascii=40% memMOV=0% avgL=1.9 R=0% n=25 [statistik over 6210h-623Fh] ---
6220h  b0 2c                FE22h:0000h    P MOV AL, 2C
6222h  e8 38 b6             FE22h:0002h    P CALL 185D
6225h  58                   FE22h:0005h    P POP AX
6226h  59                   FE22h:0006h    P POP CX
6227h  51                   FE22h:0007h    P PUSH CX
6228h  50                   FE22h:0008h    P PUSH AX
6229h  e8 31 b6             FE22h:0009h    P CALL 185D
622Ch  58                   FE22h:000Ch    P POP AX
622Dh  59                   FE22h:000Dh    P POP CX
622Eh  04 01                FE22h:000Eh    P ADD AL, 01
6230h  e2 ec                FE23h:0000h    P LOOP 621E
6232h  06                   FE23h:0002h    P PUSH ES
6233h  33 c0                FE23h:0003h    P XOR AX, AX
6235h  8e c0                FE23h:0005h    P MOV ES, AX
6237h  26 80 3e 5d 00 00    FE23h:0007h    P CMP BYTE [ES:005D], 00
623Dh  07                   FE23h:000Dh    P POP ES
623Eh  75 01                FE23h:000Eh    P JNZ 6241
6240h  c3                   FE24h:0000h    P RETN
6241h  b8 00 16             FE24h:0001h    P MOV AX, 1600
6244h  05 0a 00             FE24h:0004h    P ADD AX, 000A
6247h  e8 f4 b5             FE24h:0007h    P CALL 183E
624Ah  b8 d7 14             FE24h:000Ah    P MOV AX, 14D7
624Dh  b9 ff ff             FE24h:000Dh    P MOV CX, FFFF
6250h  e8 06 b7             FE25h:0000h    P CALL 1959
6253h  c3                   FE25h:0003h    P RETN
6254h  1e 06 33 c0 8e c0 26 a2 67 00 26 c6 06 3b 01 00 ? |..3...&.g.&..;..|
6264h  2e a1 00 00 8e c0 2e a1 02 00 8e d8 60 e8 1e fb ? |............`...|
6274h  73 09 e8 5c fb e8 42 fb e8 f3 fa e8 d3 fa c6 06 ? |s..\..B.........|
6284h  91 64 01 e8 de fb e8 51 fc e8 9b fc 80 3e 91 64 ? |.d.....Q.....>.d|
6294h  01 74 f0 33 c0 8e c0 26 a2 67 00 61             ? |.t.3...&.g.a|

; --- [UKLAR] 62A0h-62AFh  (fysisk FE2A0h-FE2AFh, 16 B)  nået R=0 P=9  MOV=10% CTRL=0% DB=55% 1B=70% sjelden=0% FF=34% top=34% dist=66% ascii=22% memMOV=50% avgL=1.6 R=0% n=20 [statistik over 6290h-62AFh] ---
62A0h  07                                              ? |.|
62A1h  1f                   FE2Ah:0001h    P ? POP DS
62A2h  e9 fd d6             FE2Ah:0002h    P ? JMPN 39A2
62A5h  ff ff ff ff                                     ? |....|
62A9h  ff                   FE2Ah:0009h    P ? DB FF
62AAh  ff                   FE2Ah:000Ah    P ? DB FF
62ABh  ff                   FE2Ah:000Bh    P ? DB FF
62ACh  ff                   FE2Ah:000Ch    P ? DB FF
62ADh  ff                   FE2Ah:000Dh    P ? DB FF
62AEh  ff                   FE2Ah:000Eh    P ? DB FF
62AFh  ff                   FE2Ah:000Fh    P ? DB FF

; --- [TOM] 62B0h-7F7Fh  (fysisk FE2B0h-FFF7Fh, 7376 B)  nået R=0 P=7376  FF=100% i blokken selv [statistik over 62B0h-62BFh] ---
62B0h  ff                   FE2Bh:0000h    P ? DB FF
62B1h  ff                   FE2Bh:0001h    P ? DB FF
62B2h  ff                   FE2Bh:0002h    P ? DB FF
62B3h  ff                   FE2Bh:0003h    P ? DB FF
62B4h  ff                   FE2Bh:0004h    P ? DB FF
62B5h  ff                   FE2Bh:0005h    P ? DB FF
62B6h  ff                   FE2Bh:0006h    P ? DB FF
62B7h  ff                   FE2Bh:0007h    P ? DB FF
62B8h  ff                   FE2Bh:0008h    P ? DB FF
62B9h  ff                   FE2Bh:0009h    P ? DB FF
62BAh  ff                   FE2Bh:000Ah    P ? DB FF
62BBh  ff                   FE2Bh:000Bh    P ? DB FF
62BCh  ff                   FE2Bh:000Ch    P ? DB FF
62BDh  ff                   FE2Bh:000Dh    P ? DB FF
62BEh  ff                   FE2Bh:000Eh    P ? DB FF
62BFh  ff                   FE2Bh:000Fh    P ? DB FF
62C0h  ff                   FE2Ch:0000h    P ? DB FF
62C1h  ff                   FE2Ch:0001h    P ? DB FF
62C2h  ff                   FE2Ch:0002h    P ? DB FF
62C3h  ff                   FE2Ch:0003h    P ? DB FF
62C4h  ff                   FE2Ch:0004h    P ? DB FF
62C5h  ff                   FE2Ch:0005h    P ? DB FF
62C6h  ff                   FE2Ch:0006h    P ? DB FF
62C7h  ff                   FE2Ch:0007h    P ? DB FF
62C8h  ff                   FE2Ch:0008h    P ? DB FF
62C9h  ff                   FE2Ch:0009h    P ? DB FF
62CAh  ff                   FE2Ch:000Ah    P ? DB FF
62CBh  ff                   FE2Ch:000Bh    P ? DB FF
62CCh  ff                   FE2Ch:000Ch    P ? DB FF
62CDh  ff                   FE2Ch:000Dh    P ? DB FF
62CEh  ff                   FE2Ch:000Eh    P ? DB FF
62CFh  ff                   FE2Ch:000Fh    P ? DB FF
62D0h  ff                   FE2Dh:0000h    P ? DB FF
62D1h  ff                   FE2Dh:0001h    P ? DB FF
62D2h  ff                   FE2Dh:0002h    P ? DB FF
62D3h  ff                   FE2Dh:0003h    P ? DB FF
62D4h  ff                   FE2Dh:0004h    P ? DB FF
62D5h  ff                   FE2Dh:0005h    P ? DB FF
62D6h  ff                   FE2Dh:0006h    P ? DB FF
62D7h  ff                   FE2Dh:0007h    P ? DB FF
62D8h  ff                   FE2Dh:0008h    P ? DB FF
62D9h  ff                   FE2Dh:0009h    P ? DB FF
62DAh  ff                   FE2Dh:000Ah    P ? DB FF
62DBh  ff                   FE2Dh:000Bh    P ? DB FF
62DCh  ff                   FE2Dh:000Ch    P ? DB FF
62DDh  ff                   FE2Dh:000Dh    P ? DB FF
62DEh  ff                   FE2Dh:000Eh    P ? DB FF
62DFh  ff                   FE2Dh:000Fh    P ? DB FF
62E0h  ff                   FE2Eh:0000h    P ? DB FF
62E1h  ff                   FE2Eh:0001h    P ? DB FF
62E2h  ff                   FE2Eh:0002h    P ? DB FF
62E3h  ff                   FE2Eh:0003h    P ? DB FF
62E4h  ff                   FE2Eh:0004h    P ? DB FF
62E5h  ff                   FE2Eh:0005h    P ? DB FF
62E6h  ff                   FE2Eh:0006h    P ? DB FF
62E7h  ff                   FE2Eh:0007h    P ? DB FF
62E8h  ff                   FE2Eh:0008h    P ? DB FF
62E9h  ff                   FE2Eh:0009h    P ? DB FF
62EAh  ff                   FE2Eh:000Ah    P ? DB FF
62EBh  ff                   FE2Eh:000Bh    P ? DB FF
62ECh  ff                   FE2Eh:000Ch    P ? DB FF
62EDh  ff                   FE2Eh:000Dh    P ? DB FF
62EEh  ff                   FE2Eh:000Eh    P ? DB FF
62EFh  ff                   FE2Eh:000Fh    P ? DB FF
62F0h  ff                   FE2Fh:0000h    P ? DB FF
62F1h  ff                   FE2Fh:0001h    P ? DB FF
62F2h  ff                   FE2Fh:0002h    P ? DB FF
62F3h  ff                   FE2Fh:0003h    P ? DB FF
62F4h  ff                   FE2Fh:0004h    P ? DB FF
62F5h  ff                   FE2Fh:0005h    P ? DB FF
62F6h  ff                   FE2Fh:0006h    P ? DB FF
62F7h  ff                   FE2Fh:0007h    P ? DB FF
62F8h  ff                   FE2Fh:0008h    P ? DB FF
62F9h  ff                   FE2Fh:0009h    P ? DB FF
62FAh  ff                   FE2Fh:000Ah    P ? DB FF
62FBh  ff                   FE2Fh:000Bh    P ? DB FF
62FCh  ff                   FE2Fh:000Ch    P ? DB FF
62FDh  ff                   FE2Fh:000Dh    P ? DB FF
62FEh  ff                   FE2Fh:000Eh    P ? DB FF
62FFh  ff                   FE2Fh:000Fh    P ? DB FF
6300h  ff                   FE30h:0000h    P ? DB FF
6301h  ff                   FE30h:0001h    P ? DB FF
6302h  ff                   FE30h:0002h    P ? DB FF
6303h  ff                   FE30h:0003h    P ? DB FF
6304h  ff                   FE30h:0004h    P ? DB FF
6305h  ff                   FE30h:0005h    P ? DB FF
6306h  ff                   FE30h:0006h    P ? DB FF
6307h  ff                   FE30h:0007h    P ? DB FF
6308h  ff                   FE30h:0008h    P ? DB FF
6309h  ff                   FE30h:0009h    P ? DB FF
630Ah  ff                   FE30h:000Ah    P ? DB FF
630Bh  ff                   FE30h:000Bh    P ? DB FF
630Ch  ff                   FE30h:000Ch    P ? DB FF
630Dh  ff                   FE30h:000Dh    P ? DB FF
630Eh  ff                   FE30h:000Eh    P ? DB FF
630Fh  ff                   FE30h:000Fh    P ? DB FF
6310h  ff                   FE31h:0000h    P ? DB FF
6311h  ff                   FE31h:0001h    P ? DB FF
6312h  ff                   FE31h:0002h    P ? DB FF
6313h  ff                   FE31h:0003h    P ? DB FF
6314h  ff                   FE31h:0004h    P ? DB FF
6315h  ff                   FE31h:0005h    P ? DB FF
6316h  ff                   FE31h:0006h    P ? DB FF
6317h  ff                   FE31h:0007h    P ? DB FF
6318h  ff                   FE31h:0008h    P ? DB FF
6319h  ff                   FE31h:0009h    P ? DB FF
631Ah  ff                   FE31h:000Ah    P ? DB FF
631Bh  ff                   FE31h:000Bh    P ? DB FF
631Ch  ff                   FE31h:000Ch    P ? DB FF
631Dh  ff                   FE31h:000Dh    P ? DB FF
631Eh  ff                   FE31h:000Eh    P ? DB FF
631Fh  ff                   FE31h:000Fh    P ? DB FF
6320h  ff                   FE32h:0000h    P ? DB FF
6321h  ff                   FE32h:0001h    P ? DB FF
6322h  ff                   FE32h:0002h    P ? DB FF
6323h  ff                   FE32h:0003h    P ? DB FF
6324h  ff                   FE32h:0004h    P ? DB FF
6325h  ff                   FE32h:0005h    P ? DB FF
6326h  ff                   FE32h:0006h    P ? DB FF
6327h  ff                   FE32h:0007h    P ? DB FF
6328h  ff                   FE32h:0008h    P ? DB FF
6329h  ff                   FE32h:0009h    P ? DB FF
632Ah  ff                   FE32h:000Ah    P ? DB FF
632Bh  ff                   FE32h:000Bh    P ? DB FF
632Ch  ff                   FE32h:000Ch    P ? DB FF
632Dh  ff                   FE32h:000Dh    P ? DB FF
632Eh  ff                   FE32h:000Eh    P ? DB FF
632Fh  ff                   FE32h:000Fh    P ? DB FF
6330h  ff                   FE33h:0000h    P ? DB FF
6331h  ff                   FE33h:0001h    P ? DB FF
6332h  ff                   FE33h:0002h    P ? DB FF
6333h  ff                   FE33h:0003h    P ? DB FF
6334h  ff                   FE33h:0004h    P ? DB FF
6335h  ff                   FE33h:0005h    P ? DB FF
6336h  ff                   FE33h:0006h    P ? DB FF
6337h  ff                   FE33h:0007h    P ? DB FF
6338h  ff                   FE33h:0008h    P ? DB FF
6339h  ff                   FE33h:0009h    P ? DB FF
633Ah  ff                   FE33h:000Ah    P ? DB FF
633Bh  ff                   FE33h:000Bh    P ? DB FF
633Ch  ff                   FE33h:000Ch    P ? DB FF
633Dh  ff                   FE33h:000Dh    P ? DB FF
633Eh  ff                   FE33h:000Eh    P ? DB FF
633Fh  ff                   FE33h:000Fh    P ? DB FF
6340h  ff                   FE34h:0000h    P ? DB FF
6341h  ff                   FE34h:0001h    P ? DB FF
6342h  ff                   FE34h:0002h    P ? DB FF
6343h  ff                   FE34h:0003h    P ? DB FF
6344h  ff                   FE34h:0004h    P ? DB FF
6345h  ff                   FE34h:0005h    P ? DB FF
6346h  ff                   FE34h:0006h    P ? DB FF
6347h  ff                   FE34h:0007h    P ? DB FF
6348h  ff                   FE34h:0008h    P ? DB FF
6349h  ff                   FE34h:0009h    P ? DB FF
634Ah  ff                   FE34h:000Ah    P ? DB FF
634Bh  ff                   FE34h:000Bh    P ? DB FF
634Ch  ff                   FE34h:000Ch    P ? DB FF
634Dh  ff                   FE34h:000Dh    P ? DB FF
634Eh  ff                   FE34h:000Eh    P ? DB FF
634Fh  ff                   FE34h:000Fh    P ? DB FF
6350h  ff                   FE35h:0000h    P ? DB FF
6351h  ff                   FE35h:0001h    P ? DB FF
6352h  ff                   FE35h:0002h    P ? DB FF
6353h  ff                   FE35h:0003h    P ? DB FF
6354h  ff                   FE35h:0004h    P ? DB FF
6355h  ff                   FE35h:0005h    P ? DB FF
6356h  ff                   FE35h:0006h    P ? DB FF
6357h  ff                   FE35h:0007h    P ? DB FF
6358h  ff                   FE35h:0008h    P ? DB FF
6359h  ff                   FE35h:0009h    P ? DB FF
635Ah  ff                   FE35h:000Ah    P ? DB FF
635Bh  ff                   FE35h:000Bh    P ? DB FF
635Ch  ff                   FE35h:000Ch    P ? DB FF
635Dh  ff                   FE35h:000Dh    P ? DB FF
635Eh  ff                   FE35h:000Eh    P ? DB FF
635Fh  ff                   FE35h:000Fh    P ? DB FF
6360h  ff                   FE36h:0000h    P ? DB FF
6361h  ff                   FE36h:0001h    P ? DB FF
6362h  ff                   FE36h:0002h    P ? DB FF
6363h  ff                   FE36h:0003h    P ? DB FF
6364h  ff                   FE36h:0004h    P ? DB FF
6365h  ff                   FE36h:0005h    P ? DB FF
6366h  ff                   FE36h:0006h    P ? DB FF
6367h  ff                   FE36h:0007h    P ? DB FF
6368h  ff                   FE36h:0008h    P ? DB FF
6369h  ff                   FE36h:0009h    P ? DB FF
636Ah  ff                   FE36h:000Ah    P ? DB FF
636Bh  ff                   FE36h:000Bh    P ? DB FF
636Ch  ff                   FE36h:000Ch    P ? DB FF
636Dh  ff                   FE36h:000Dh    P ? DB FF
636Eh  ff                   FE36h:000Eh    P ? DB FF
636Fh  ff                   FE36h:000Fh    P ? DB FF
6370h  ff                   FE37h:0000h    P ? DB FF
6371h  ff                   FE37h:0001h    P ? DB FF
6372h  ff                   FE37h:0002h    P ? DB FF
6373h  ff                   FE37h:0003h    P ? DB FF
6374h  ff                   FE37h:0004h    P ? DB FF
6375h  ff                   FE37h:0005h    P ? DB FF
6376h  ff                   FE37h:0006h    P ? DB FF
6377h  ff                   FE37h:0007h    P ? DB FF
6378h  ff                   FE37h:0008h    P ? DB FF
6379h  ff                   FE37h:0009h    P ? DB FF
637Ah  ff                   FE37h:000Ah    P ? DB FF
637Bh  ff                   FE37h:000Bh    P ? DB FF
637Ch  ff                   FE37h:000Ch    P ? DB FF
637Dh  ff                   FE37h:000Dh    P ? DB FF
637Eh  ff                   FE37h:000Eh    P ? DB FF
637Fh  ff                   FE37h:000Fh    P ? DB FF
6380h  ff                   FE38h:0000h    P ? DB FF
6381h  ff                   FE38h:0001h    P ? DB FF
6382h  ff                   FE38h:0002h    P ? DB FF
6383h  ff                   FE38h:0003h    P ? DB FF
6384h  ff                   FE38h:0004h    P ? DB FF
6385h  ff                   FE38h:0005h    P ? DB FF
6386h  ff                   FE38h:0006h    P ? DB FF
6387h  ff                   FE38h:0007h    P ? DB FF
6388h  ff                   FE38h:0008h    P ? DB FF
6389h  ff                   FE38h:0009h    P ? DB FF
638Ah  ff                   FE38h:000Ah    P ? DB FF
638Bh  ff                   FE38h:000Bh    P ? DB FF
638Ch  ff                   FE38h:000Ch    P ? DB FF
638Dh  ff                   FE38h:000Dh    P ? DB FF
638Eh  ff                   FE38h:000Eh    P ? DB FF
638Fh  ff                   FE38h:000Fh    P ? DB FF
6390h  ff                   FE39h:0000h    P ? DB FF
6391h  ff                   FE39h:0001h    P ? DB FF
6392h  ff                   FE39h:0002h    P ? DB FF
6393h  ff                   FE39h:0003h    P ? DB FF
6394h  ff                   FE39h:0004h    P ? DB FF
6395h  ff                   FE39h:0005h    P ? DB FF
6396h  ff                   FE39h:0006h    P ? DB FF
6397h  ff                   FE39h:0007h    P ? DB FF
6398h  ff                   FE39h:0008h    P ? DB FF
6399h  ff                   FE39h:0009h    P ? DB FF
639Ah  ff                   FE39h:000Ah    P ? DB FF
639Bh  ff                   FE39h:000Bh    P ? DB FF
639Ch  ff                   FE39h:000Ch    P ? DB FF
639Dh  ff                   FE39h:000Dh    P ? DB FF
639Eh  ff                   FE39h:000Eh    P ? DB FF
639Fh  ff                   FE39h:000Fh    P ? DB FF
63A0h  ff                   FE3Ah:0000h    P ? DB FF
63A1h  ff                   FE3Ah:0001h    P ? DB FF
63A2h  ff                   FE3Ah:0002h    P ? DB FF
63A3h  ff                   FE3Ah:0003h    P ? DB FF
63A4h  ff                   FE3Ah:0004h    P ? DB FF
63A5h  ff                   FE3Ah:0005h    P ? DB FF
63A6h  ff                   FE3Ah:0006h    P ? DB FF
63A7h  ff                   FE3Ah:0007h    P ? DB FF
63A8h  ff                   FE3Ah:0008h    P ? DB FF
63A9h  ff                   FE3Ah:0009h    P ? DB FF
63AAh  ff                   FE3Ah:000Ah    P ? DB FF
63ABh  ff                   FE3Ah:000Bh    P ? DB FF
63ACh  ff                   FE3Ah:000Ch    P ? DB FF
63ADh  ff                   FE3Ah:000Dh    P ? DB FF
63AEh  ff                   FE3Ah:000Eh    P ? DB FF
63AFh  ff                   FE3Ah:000Fh    P ? DB FF
63B0h  ff                   FE3Bh:0000h    P ? DB FF
63B1h  ff                   FE3Bh:0001h    P ? DB FF
63B2h  ff                   FE3Bh:0002h    P ? DB FF
63B3h  ff                   FE3Bh:0003h    P ? DB FF
63B4h  ff                   FE3Bh:0004h    P ? DB FF
63B5h  ff                   FE3Bh:0005h    P ? DB FF
63B6h  ff                   FE3Bh:0006h    P ? DB FF
63B7h  ff                   FE3Bh:0007h    P ? DB FF
63B8h  ff                   FE3Bh:0008h    P ? DB FF
63B9h  ff                   FE3Bh:0009h    P ? DB FF
63BAh  ff                   FE3Bh:000Ah    P ? DB FF
63BBh  ff                   FE3Bh:000Bh    P ? DB FF
63BCh  ff                   FE3Bh:000Ch    P ? DB FF
63BDh  ff                   FE3Bh:000Dh    P ? DB FF
63BEh  ff                   FE3Bh:000Eh    P ? DB FF
63BFh  ff                   FE3Bh:000Fh    P ? DB FF
63C0h  ff                   FE3Ch:0000h    P ? DB FF
63C1h  ff                   FE3Ch:0001h    P ? DB FF
63C2h  ff                   FE3Ch:0002h    P ? DB FF
63C3h  ff                   FE3Ch:0003h    P ? DB FF
63C4h  ff                   FE3Ch:0004h    P ? DB FF
63C5h  ff                   FE3Ch:0005h    P ? DB FF
63C6h  ff                   FE3Ch:0006h    P ? DB FF
63C7h  ff                   FE3Ch:0007h    P ? DB FF
63C8h  ff                   FE3Ch:0008h    P ? DB FF
63C9h  ff                   FE3Ch:0009h    P ? DB FF
63CAh  ff                   FE3Ch:000Ah    P ? DB FF
63CBh  ff                   FE3Ch:000Bh    P ? DB FF
63CCh  ff                   FE3Ch:000Ch    P ? DB FF
63CDh  ff                   FE3Ch:000Dh    P ? DB FF
63CEh  ff                   FE3Ch:000Eh    P ? DB FF
63CFh  ff                   FE3Ch:000Fh    P ? DB FF
63D0h  ff                   FE3Dh:0000h    P ? DB FF
63D1h  ff                   FE3Dh:0001h    P ? DB FF
63D2h  ff                   FE3Dh:0002h    P ? DB FF
63D3h  ff                   FE3Dh:0003h    P ? DB FF
63D4h  ff                   FE3Dh:0004h    P ? DB FF
63D5h  ff                   FE3Dh:0005h    P ? DB FF
63D6h  ff                   FE3Dh:0006h    P ? DB FF
63D7h  ff                   FE3Dh:0007h    P ? DB FF
63D8h  ff                   FE3Dh:0008h    P ? DB FF
63D9h  ff                   FE3Dh:0009h    P ? DB FF
63DAh  ff                   FE3Dh:000Ah    P ? DB FF
63DBh  ff                   FE3Dh:000Bh    P ? DB FF
63DCh  ff                   FE3Dh:000Ch    P ? DB FF
63DDh  ff                   FE3Dh:000Dh    P ? DB FF
63DEh  ff                   FE3Dh:000Eh    P ? DB FF
63DFh  ff                   FE3Dh:000Fh    P ? DB FF
63E0h  ff                   FE3Eh:0000h    P ? DB FF
63E1h  ff                   FE3Eh:0001h    P ? DB FF
63E2h  ff                   FE3Eh:0002h    P ? DB FF
63E3h  ff                   FE3Eh:0003h    P ? DB FF
63E4h  ff                   FE3Eh:0004h    P ? DB FF
63E5h  ff                   FE3Eh:0005h    P ? DB FF
63E6h  ff                   FE3Eh:0006h    P ? DB FF
63E7h  ff                   FE3Eh:0007h    P ? DB FF
63E8h  ff                   FE3Eh:0008h    P ? DB FF
63E9h  ff                   FE3Eh:0009h    P ? DB FF
63EAh  ff                   FE3Eh:000Ah    P ? DB FF
63EBh  ff                   FE3Eh:000Bh    P ? DB FF
63ECh  ff                   FE3Eh:000Ch    P ? DB FF
63EDh  ff                   FE3Eh:000Dh    P ? DB FF
63EEh  ff                   FE3Eh:000Eh    P ? DB FF
63EFh  ff                   FE3Eh:000Fh    P ? DB FF
63F0h  ff                   FE3Fh:0000h    P ? DB FF
63F1h  ff                   FE3Fh:0001h    P ? DB FF
63F2h  ff                   FE3Fh:0002h    P ? DB FF
63F3h  ff                   FE3Fh:0003h    P ? DB FF
63F4h  ff                   FE3Fh:0004h    P ? DB FF
63F5h  ff                   FE3Fh:0005h    P ? DB FF
63F6h  ff                   FE3Fh:0006h    P ? DB FF
63F7h  ff                   FE3Fh:0007h    P ? DB FF
63F8h  ff                   FE3Fh:0008h    P ? DB FF
63F9h  ff                   FE3Fh:0009h    P ? DB FF
63FAh  ff                   FE3Fh:000Ah    P ? DB FF
63FBh  ff                   FE3Fh:000Bh    P ? DB FF
63FCh  ff                   FE3Fh:000Ch    P ? DB FF
63FDh  ff                   FE3Fh:000Dh    P ? DB FF
63FEh  ff                   FE3Fh:000Eh    P ? DB FF
63FFh  ff                   FE3Fh:000Fh    P ? DB FF
6400h  ff                   FE40h:0000h    P ? DB FF
6401h  ff                   FE40h:0001h    P ? DB FF
6402h  ff                   FE40h:0002h    P ? DB FF
6403h  ff                   FE40h:0003h    P ? DB FF
6404h  ff                   FE40h:0004h    P ? DB FF
6405h  ff                   FE40h:0005h    P ? DB FF
6406h  ff                   FE40h:0006h    P ? DB FF
6407h  ff                   FE40h:0007h    P ? DB FF
6408h  ff                   FE40h:0008h    P ? DB FF
6409h  ff                   FE40h:0009h    P ? DB FF
640Ah  ff                   FE40h:000Ah    P ? DB FF
640Bh  ff                   FE40h:000Bh    P ? DB FF
640Ch  ff                   FE40h:000Ch    P ? DB FF
640Dh  ff                   FE40h:000Dh    P ? DB FF
640Eh  ff                   FE40h:000Eh    P ? DB FF
640Fh  ff                   FE40h:000Fh    P ? DB FF
6410h  ff                   FE41h:0000h    P ? DB FF
6411h  ff                   FE41h:0001h    P ? DB FF
6412h  ff                   FE41h:0002h    P ? DB FF
6413h  ff                   FE41h:0003h    P ? DB FF
6414h  ff                   FE41h:0004h    P ? DB FF
6415h  ff                   FE41h:0005h    P ? DB FF
6416h  ff                   FE41h:0006h    P ? DB FF
6417h  ff                   FE41h:0007h    P ? DB FF
6418h  ff                   FE41h:0008h    P ? DB FF
6419h  ff                   FE41h:0009h    P ? DB FF
641Ah  ff                   FE41h:000Ah    P ? DB FF
641Bh  ff                   FE41h:000Bh    P ? DB FF
641Ch  ff                   FE41h:000Ch    P ? DB FF
641Dh  ff                   FE41h:000Dh    P ? DB FF
641Eh  ff                   FE41h:000Eh    P ? DB FF
641Fh  ff                   FE41h:000Fh    P ? DB FF
6420h  ff                   FE42h:0000h    P ? DB FF
6421h  ff                   FE42h:0001h    P ? DB FF
6422h  ff                   FE42h:0002h    P ? DB FF
6423h  ff                   FE42h:0003h    P ? DB FF
6424h  ff                   FE42h:0004h    P ? DB FF
6425h  ff                   FE42h:0005h    P ? DB FF
6426h  ff                   FE42h:0006h    P ? DB FF
6427h  ff                   FE42h:0007h    P ? DB FF
6428h  ff                   FE42h:0008h    P ? DB FF
6429h  ff                   FE42h:0009h    P ? DB FF
642Ah  ff                   FE42h:000Ah    P ? DB FF
642Bh  ff                   FE42h:000Bh    P ? DB FF
642Ch  ff                   FE42h:000Ch    P ? DB FF
642Dh  ff                   FE42h:000Dh    P ? DB FF
642Eh  ff                   FE42h:000Eh    P ? DB FF
642Fh  ff                   FE42h:000Fh    P ? DB FF
6430h  ff                   FE43h:0000h    P ? DB FF
6431h  ff                   FE43h:0001h    P ? DB FF
6432h  ff                   FE43h:0002h    P ? DB FF
6433h  ff                   FE43h:0003h    P ? DB FF
6434h  ff                   FE43h:0004h    P ? DB FF
6435h  ff                   FE43h:0005h    P ? DB FF
6436h  ff                   FE43h:0006h    P ? DB FF
6437h  ff                   FE43h:0007h    P ? DB FF
6438h  ff                   FE43h:0008h    P ? DB FF
6439h  ff                   FE43h:0009h    P ? DB FF
643Ah  ff                   FE43h:000Ah    P ? DB FF
643Bh  ff                   FE43h:000Bh    P ? DB FF
643Ch  ff                   FE43h:000Ch    P ? DB FF
643Dh  ff                   FE43h:000Dh    P ? DB FF
643Eh  ff                   FE43h:000Eh    P ? DB FF
643Fh  ff                   FE43h:000Fh    P ? DB FF
6440h  ff                   FE44h:0000h    P ? DB FF
6441h  ff                   FE44h:0001h    P ? DB FF
6442h  ff                   FE44h:0002h    P ? DB FF
6443h  ff                   FE44h:0003h    P ? DB FF
6444h  ff                   FE44h:0004h    P ? DB FF
6445h  ff                   FE44h:0005h    P ? DB FF
6446h  ff                   FE44h:0006h    P ? DB FF
6447h  ff                   FE44h:0007h    P ? DB FF
6448h  ff                   FE44h:0008h    P ? DB FF
6449h  ff                   FE44h:0009h    P ? DB FF
644Ah  ff                   FE44h:000Ah    P ? DB FF
644Bh  ff                   FE44h:000Bh    P ? DB FF
644Ch  ff                   FE44h:000Ch    P ? DB FF
644Dh  ff                   FE44h:000Dh    P ? DB FF
644Eh  ff                   FE44h:000Eh    P ? DB FF
644Fh  ff                   FE44h:000Fh    P ? DB FF
6450h  ff                   FE45h:0000h    P ? DB FF
6451h  ff                   FE45h:0001h    P ? DB FF
6452h  ff                   FE45h:0002h    P ? DB FF
6453h  ff                   FE45h:0003h    P ? DB FF
6454h  ff                   FE45h:0004h    P ? DB FF
6455h  ff                   FE45h:0005h    P ? DB FF
6456h  ff                   FE45h:0006h    P ? DB FF
6457h  ff                   FE45h:0007h    P ? DB FF
6458h  ff                   FE45h:0008h    P ? DB FF
6459h  ff                   FE45h:0009h    P ? DB FF
645Ah  ff                   FE45h:000Ah    P ? DB FF
645Bh  ff                   FE45h:000Bh    P ? DB FF
645Ch  ff                   FE45h:000Ch    P ? DB FF
645Dh  ff                   FE45h:000Dh    P ? DB FF
645Eh  ff                   FE45h:000Eh    P ? DB FF
645Fh  ff                   FE45h:000Fh    P ? DB FF
6460h  ff                   FE46h:0000h    P ? DB FF
6461h  ff                   FE46h:0001h    P ? DB FF
6462h  ff                   FE46h:0002h    P ? DB FF
6463h  ff                   FE46h:0003h    P ? DB FF
6464h  ff                   FE46h:0004h    P ? DB FF
6465h  ff                   FE46h:0005h    P ? DB FF
6466h  ff                   FE46h:0006h    P ? DB FF
6467h  ff                   FE46h:0007h    P ? DB FF
6468h  ff                   FE46h:0008h    P ? DB FF
6469h  ff                   FE46h:0009h    P ? DB FF
646Ah  ff                   FE46h:000Ah    P ? DB FF
646Bh  ff                   FE46h:000Bh    P ? DB FF
646Ch  ff                   FE46h:000Ch    P ? DB FF
646Dh  ff                   FE46h:000Dh    P ? DB FF
646Eh  ff                   FE46h:000Eh    P ? DB FF
646Fh  ff                   FE46h:000Fh    P ? DB FF
6470h  ff                   FE47h:0000h    P ? DB FF
6471h  ff                   FE47h:0001h    P ? DB FF
6472h  ff                   FE47h:0002h    P ? DB FF
6473h  ff                   FE47h:0003h    P ? DB FF
6474h  ff                   FE47h:0004h    P ? DB FF
6475h  ff                   FE47h:0005h    P ? DB FF
6476h  ff                   FE47h:0006h    P ? DB FF
6477h  ff                   FE47h:0007h    P ? DB FF
6478h  ff                   FE47h:0008h    P ? DB FF
6479h  ff                   FE47h:0009h    P ? DB FF
647Ah  ff                   FE47h:000Ah    P ? DB FF
647Bh  ff                   FE47h:000Bh    P ? DB FF
647Ch  ff                   FE47h:000Ch    P ? DB FF
647Dh  ff                   FE47h:000Dh    P ? DB FF
647Eh  ff                   FE47h:000Eh    P ? DB FF
647Fh  ff                   FE47h:000Fh    P ? DB FF
6480h  ff                   FE48h:0000h    P ? DB FF
6481h  ff                   FE48h:0001h    P ? DB FF
6482h  ff                   FE48h:0002h    P ? DB FF
6483h  ff                   FE48h:0003h    P ? DB FF
6484h  ff                   FE48h:0004h    P ? DB FF
6485h  ff                   FE48h:0005h    P ? DB FF
6486h  ff                   FE48h:0006h    P ? DB FF
6487h  ff                   FE48h:0007h    P ? DB FF
6488h  ff                   FE48h:0008h    P ? DB FF
6489h  ff                   FE48h:0009h    P ? DB FF
648Ah  ff                   FE48h:000Ah    P ? DB FF
648Bh  ff                   FE48h:000Bh    P ? DB FF
648Ch  ff                   FE48h:000Ch    P ? DB FF
648Dh  ff                   FE48h:000Dh    P ? DB FF
648Eh  ff                   FE48h:000Eh    P ? DB FF
648Fh  ff                   FE48h:000Fh    P ? DB FF
6490h  ff                   FE49h:0000h    P ? DB FF
6491h  ff                   FE49h:0001h    P ? DB FF
6492h  ff                   FE49h:0002h    P ? DB FF
6493h  ff                   FE49h:0003h    P ? DB FF
6494h  ff                   FE49h:0004h    P ? DB FF
6495h  ff                   FE49h:0005h    P ? DB FF
6496h  ff                   FE49h:0006h    P ? DB FF
6497h  ff                   FE49h:0007h    P ? DB FF
6498h  ff                   FE49h:0008h    P ? DB FF
6499h  ff                   FE49h:0009h    P ? DB FF
649Ah  ff                   FE49h:000Ah    P ? DB FF
649Bh  ff                   FE49h:000Bh    P ? DB FF
649Ch  ff                   FE49h:000Ch    P ? DB FF
649Dh  ff                   FE49h:000Dh    P ? DB FF
649Eh  ff                   FE49h:000Eh    P ? DB FF
649Fh  ff                   FE49h:000Fh    P ? DB FF
64A0h  ff                   FE4Ah:0000h    P ? DB FF
64A1h  ff                   FE4Ah:0001h    P ? DB FF
64A2h  ff                   FE4Ah:0002h    P ? DB FF
64A3h  ff                   FE4Ah:0003h    P ? DB FF
64A4h  ff                   FE4Ah:0004h    P ? DB FF
64A5h  ff                   FE4Ah:0005h    P ? DB FF
64A6h  ff                   FE4Ah:0006h    P ? DB FF
64A7h  ff                   FE4Ah:0007h    P ? DB FF
64A8h  ff                   FE4Ah:0008h    P ? DB FF
64A9h  ff                   FE4Ah:0009h    P ? DB FF
64AAh  ff                   FE4Ah:000Ah    P ? DB FF
64ABh  ff                   FE4Ah:000Bh    P ? DB FF
64ACh  ff                   FE4Ah:000Ch    P ? DB FF
64ADh  ff                   FE4Ah:000Dh    P ? DB FF
64AEh  ff                   FE4Ah:000Eh    P ? DB FF
64AFh  ff                   FE4Ah:000Fh    P ? DB FF
64B0h  ff                   FE4Bh:0000h    P ? DB FF
64B1h  ff                   FE4Bh:0001h    P ? DB FF
64B2h  ff                   FE4Bh:0002h    P ? DB FF
64B3h  ff                   FE4Bh:0003h    P ? DB FF
64B4h  ff                   FE4Bh:0004h    P ? DB FF
64B5h  ff                   FE4Bh:0005h    P ? DB FF
64B6h  ff                   FE4Bh:0006h    P ? DB FF
64B7h  ff                   FE4Bh:0007h    P ? DB FF
64B8h  ff                   FE4Bh:0008h    P ? DB FF
64B9h  ff                   FE4Bh:0009h    P ? DB FF
64BAh  ff                   FE4Bh:000Ah    P ? DB FF
64BBh  ff                   FE4Bh:000Bh    P ? DB FF
64BCh  ff                   FE4Bh:000Ch    P ? DB FF
64BDh  ff                   FE4Bh:000Dh    P ? DB FF
64BEh  ff                   FE4Bh:000Eh    P ? DB FF
64BFh  ff                   FE4Bh:000Fh    P ? DB FF
64C0h  ff                   FE4Ch:0000h    P ? DB FF
64C1h  ff                   FE4Ch:0001h    P ? DB FF
64C2h  ff                   FE4Ch:0002h    P ? DB FF
64C3h  ff                   FE4Ch:0003h    P ? DB FF
64C4h  ff                   FE4Ch:0004h    P ? DB FF
64C5h  ff                   FE4Ch:0005h    P ? DB FF
64C6h  ff                   FE4Ch:0006h    P ? DB FF
64C7h  ff                   FE4Ch:0007h    P ? DB FF
64C8h  ff                   FE4Ch:0008h    P ? DB FF
64C9h  ff                   FE4Ch:0009h    P ? DB FF
64CAh  ff                   FE4Ch:000Ah    P ? DB FF
64CBh  ff                   FE4Ch:000Bh    P ? DB FF
64CCh  ff                   FE4Ch:000Ch    P ? DB FF
64CDh  ff                   FE4Ch:000Dh    P ? DB FF
64CEh  ff                   FE4Ch:000Eh    P ? DB FF
64CFh  ff                   FE4Ch:000Fh    P ? DB FF
64D0h  ff                   FE4Dh:0000h    P ? DB FF
64D1h  ff                   FE4Dh:0001h    P ? DB FF
64D2h  ff                   FE4Dh:0002h    P ? DB FF
64D3h  ff                   FE4Dh:0003h    P ? DB FF
64D4h  ff                   FE4Dh:0004h    P ? DB FF
64D5h  ff                   FE4Dh:0005h    P ? DB FF
64D6h  ff                   FE4Dh:0006h    P ? DB FF
64D7h  ff                   FE4Dh:0007h    P ? DB FF
64D8h  ff                   FE4Dh:0008h    P ? DB FF
64D9h  ff                   FE4Dh:0009h    P ? DB FF
64DAh  ff                   FE4Dh:000Ah    P ? DB FF
64DBh  ff                   FE4Dh:000Bh    P ? DB FF
64DCh  ff                   FE4Dh:000Ch    P ? DB FF
64DDh  ff                   FE4Dh:000Dh    P ? DB FF
64DEh  ff                   FE4Dh:000Eh    P ? DB FF
64DFh  ff                   FE4Dh:000Fh    P ? DB FF
64E0h  ff                   FE4Eh:0000h    P ? DB FF
64E1h  ff                   FE4Eh:0001h    P ? DB FF
64E2h  ff                   FE4Eh:0002h    P ? DB FF
64E3h  ff                   FE4Eh:0003h    P ? DB FF
64E4h  ff                   FE4Eh:0004h    P ? DB FF
64E5h  ff                   FE4Eh:0005h    P ? DB FF
64E6h  ff                   FE4Eh:0006h    P ? DB FF
64E7h  ff                   FE4Eh:0007h    P ? DB FF
64E8h  ff                   FE4Eh:0008h    P ? DB FF
64E9h  ff                   FE4Eh:0009h    P ? DB FF
64EAh  ff                   FE4Eh:000Ah    P ? DB FF
64EBh  ff                   FE4Eh:000Bh    P ? DB FF
64ECh  ff                   FE4Eh:000Ch    P ? DB FF
64EDh  ff                   FE4Eh:000Dh    P ? DB FF
64EEh  ff                   FE4Eh:000Eh    P ? DB FF
64EFh  ff                   FE4Eh:000Fh    P ? DB FF
64F0h  ff                   FE4Fh:0000h    P ? DB FF
64F1h  ff                   FE4Fh:0001h    P ? DB FF
64F2h  ff                   FE4Fh:0002h    P ? DB FF
64F3h  ff                   FE4Fh:0003h    P ? DB FF
64F4h  ff                   FE4Fh:0004h    P ? DB FF
64F5h  ff                   FE4Fh:0005h    P ? DB FF
64F6h  ff                   FE4Fh:0006h    P ? DB FF
64F7h  ff                   FE4Fh:0007h    P ? DB FF
64F8h  ff                   FE4Fh:0008h    P ? DB FF
64F9h  ff                   FE4Fh:0009h    P ? DB FF
64FAh  ff                   FE4Fh:000Ah    P ? DB FF
64FBh  ff                   FE4Fh:000Bh    P ? DB FF
64FCh  ff                   FE4Fh:000Ch    P ? DB FF
64FDh  ff                   FE4Fh:000Dh    P ? DB FF
64FEh  ff                   FE4Fh:000Eh    P ? DB FF
64FFh  ff                   FE4Fh:000Fh    P ? DB FF
6500h  ff                   FE50h:0000h    P ? DB FF
6501h  ff                   FE50h:0001h    P ? DB FF
6502h  ff                   FE50h:0002h    P ? DB FF
6503h  ff                   FE50h:0003h    P ? DB FF
6504h  ff                   FE50h:0004h    P ? DB FF
6505h  ff                   FE50h:0005h    P ? DB FF
6506h  ff                   FE50h:0006h    P ? DB FF
6507h  ff                   FE50h:0007h    P ? DB FF
6508h  ff                   FE50h:0008h    P ? DB FF
6509h  ff                   FE50h:0009h    P ? DB FF
650Ah  ff                   FE50h:000Ah    P ? DB FF
650Bh  ff                   FE50h:000Bh    P ? DB FF
650Ch  ff                   FE50h:000Ch    P ? DB FF
650Dh  ff                   FE50h:000Dh    P ? DB FF
650Eh  ff                   FE50h:000Eh    P ? DB FF
650Fh  ff                   FE50h:000Fh    P ? DB FF
6510h  ff                   FE51h:0000h    P ? DB FF
6511h  ff                   FE51h:0001h    P ? DB FF
6512h  ff                   FE51h:0002h    P ? DB FF
6513h  ff                   FE51h:0003h    P ? DB FF
6514h  ff                   FE51h:0004h    P ? DB FF
6515h  ff                   FE51h:0005h    P ? DB FF
6516h  ff                   FE51h:0006h    P ? DB FF
6517h  ff                   FE51h:0007h    P ? DB FF
6518h  ff                   FE51h:0008h    P ? DB FF
6519h  ff                   FE51h:0009h    P ? DB FF
651Ah  ff                   FE51h:000Ah    P ? DB FF
651Bh  ff                   FE51h:000Bh    P ? DB FF
651Ch  ff                   FE51h:000Ch    P ? DB FF
651Dh  ff                   FE51h:000Dh    P ? DB FF
651Eh  ff                   FE51h:000Eh    P ? DB FF
651Fh  ff                   FE51h:000Fh    P ? DB FF
6520h  ff                   FE52h:0000h    P ? DB FF
6521h  ff                   FE52h:0001h    P ? DB FF
6522h  ff                   FE52h:0002h    P ? DB FF
6523h  ff                   FE52h:0003h    P ? DB FF
6524h  ff                   FE52h:0004h    P ? DB FF
6525h  ff                   FE52h:0005h    P ? DB FF
6526h  ff                   FE52h:0006h    P ? DB FF
6527h  ff                   FE52h:0007h    P ? DB FF
6528h  ff                   FE52h:0008h    P ? DB FF
6529h  ff                   FE52h:0009h    P ? DB FF
652Ah  ff                   FE52h:000Ah    P ? DB FF
652Bh  ff                   FE52h:000Bh    P ? DB FF
652Ch  ff                   FE52h:000Ch    P ? DB FF
652Dh  ff                   FE52h:000Dh    P ? DB FF
652Eh  ff                   FE52h:000Eh    P ? DB FF
652Fh  ff                   FE52h:000Fh    P ? DB FF
6530h  ff                   FE53h:0000h    P ? DB FF
6531h  ff                   FE53h:0001h    P ? DB FF
6532h  ff                   FE53h:0002h    P ? DB FF
6533h  ff                   FE53h:0003h    P ? DB FF
6534h  ff                   FE53h:0004h    P ? DB FF
6535h  ff                   FE53h:0005h    P ? DB FF
6536h  ff                   FE53h:0006h    P ? DB FF
6537h  ff                   FE53h:0007h    P ? DB FF
6538h  ff                   FE53h:0008h    P ? DB FF
6539h  ff                   FE53h:0009h    P ? DB FF
653Ah  ff                   FE53h:000Ah    P ? DB FF
653Bh  ff                   FE53h:000Bh    P ? DB FF
653Ch  ff                   FE53h:000Ch    P ? DB FF
653Dh  ff                   FE53h:000Dh    P ? DB FF
653Eh  ff                   FE53h:000Eh    P ? DB FF
653Fh  ff                   FE53h:000Fh    P ? DB FF
6540h  ff                   FE54h:0000h    P ? DB FF
6541h  ff                   FE54h:0001h    P ? DB FF
6542h  ff                   FE54h:0002h    P ? DB FF
6543h  ff                   FE54h:0003h    P ? DB FF
6544h  ff                   FE54h:0004h    P ? DB FF
6545h  ff                   FE54h:0005h    P ? DB FF
6546h  ff                   FE54h:0006h    P ? DB FF
6547h  ff                   FE54h:0007h    P ? DB FF
6548h  ff                   FE54h:0008h    P ? DB FF
6549h  ff                   FE54h:0009h    P ? DB FF
654Ah  ff                   FE54h:000Ah    P ? DB FF
654Bh  ff                   FE54h:000Bh    P ? DB FF
654Ch  ff                   FE54h:000Ch    P ? DB FF
654Dh  ff                   FE54h:000Dh    P ? DB FF
654Eh  ff                   FE54h:000Eh    P ? DB FF
654Fh  ff                   FE54h:000Fh    P ? DB FF
6550h  ff                   FE55h:0000h    P ? DB FF
6551h  ff                   FE55h:0001h    P ? DB FF
6552h  ff                   FE55h:0002h    P ? DB FF
6553h  ff                   FE55h:0003h    P ? DB FF
6554h  ff                   FE55h:0004h    P ? DB FF
6555h  ff                   FE55h:0005h    P ? DB FF
6556h  ff                   FE55h:0006h    P ? DB FF
6557h  ff                   FE55h:0007h    P ? DB FF
6558h  ff                   FE55h:0008h    P ? DB FF
6559h  ff                   FE55h:0009h    P ? DB FF
655Ah  ff                   FE55h:000Ah    P ? DB FF
655Bh  ff                   FE55h:000Bh    P ? DB FF
655Ch  ff                   FE55h:000Ch    P ? DB FF
655Dh  ff                   FE55h:000Dh    P ? DB FF
655Eh  ff                   FE55h:000Eh    P ? DB FF
655Fh  ff                   FE55h:000Fh    P ? DB FF
6560h  ff                   FE56h:0000h    P ? DB FF
6561h  ff                   FE56h:0001h    P ? DB FF
6562h  ff                   FE56h:0002h    P ? DB FF
6563h  ff                   FE56h:0003h    P ? DB FF
6564h  ff                   FE56h:0004h    P ? DB FF
6565h  ff                   FE56h:0005h    P ? DB FF
6566h  ff                   FE56h:0006h    P ? DB FF
6567h  ff                   FE56h:0007h    P ? DB FF
6568h  ff                   FE56h:0008h    P ? DB FF
6569h  ff                   FE56h:0009h    P ? DB FF
656Ah  ff                   FE56h:000Ah    P ? DB FF
656Bh  ff                   FE56h:000Bh    P ? DB FF
656Ch  ff                   FE56h:000Ch    P ? DB FF
656Dh  ff                   FE56h:000Dh    P ? DB FF
656Eh  ff                   FE56h:000Eh    P ? DB FF
656Fh  ff                   FE56h:000Fh    P ? DB FF
6570h  ff                   FE57h:0000h    P ? DB FF
6571h  ff                   FE57h:0001h    P ? DB FF
6572h  ff                   FE57h:0002h    P ? DB FF
6573h  ff                   FE57h:0003h    P ? DB FF
6574h  ff                   FE57h:0004h    P ? DB FF
6575h  ff                   FE57h:0005h    P ? DB FF
6576h  ff                   FE57h:0006h    P ? DB FF
6577h  ff                   FE57h:0007h    P ? DB FF
6578h  ff                   FE57h:0008h    P ? DB FF
6579h  ff                   FE57h:0009h    P ? DB FF
657Ah  ff                   FE57h:000Ah    P ? DB FF
657Bh  ff                   FE57h:000Bh    P ? DB FF
657Ch  ff                   FE57h:000Ch    P ? DB FF
657Dh  ff                   FE57h:000Dh    P ? DB FF
657Eh  ff                   FE57h:000Eh    P ? DB FF
657Fh  ff                   FE57h:000Fh    P ? DB FF
6580h  ff                   FE58h:0000h    P ? DB FF
6581h  ff                   FE58h:0001h    P ? DB FF
6582h  ff                   FE58h:0002h    P ? DB FF
6583h  ff                   FE58h:0003h    P ? DB FF
6584h  ff                   FE58h:0004h    P ? DB FF
6585h  ff                   FE58h:0005h    P ? DB FF
6586h  ff                   FE58h:0006h    P ? DB FF
6587h  ff                   FE58h:0007h    P ? DB FF
6588h  ff                   FE58h:0008h    P ? DB FF
6589h  ff                   FE58h:0009h    P ? DB FF
658Ah  ff                   FE58h:000Ah    P ? DB FF
658Bh  ff                   FE58h:000Bh    P ? DB FF
658Ch  ff                   FE58h:000Ch    P ? DB FF
658Dh  ff                   FE58h:000Dh    P ? DB FF
658Eh  ff                   FE58h:000Eh    P ? DB FF
658Fh  ff                   FE58h:000Fh    P ? DB FF
6590h  ff                   FE59h:0000h    P ? DB FF
6591h  ff                   FE59h:0001h    P ? DB FF
6592h  ff                   FE59h:0002h    P ? DB FF
6593h  ff                   FE59h:0003h    P ? DB FF
6594h  ff                   FE59h:0004h    P ? DB FF
6595h  ff                   FE59h:0005h    P ? DB FF
6596h  ff                   FE59h:0006h    P ? DB FF
6597h  ff                   FE59h:0007h    P ? DB FF
6598h  ff                   FE59h:0008h    P ? DB FF
6599h  ff                   FE59h:0009h    P ? DB FF
659Ah  ff                   FE59h:000Ah    P ? DB FF
659Bh  ff                   FE59h:000Bh    P ? DB FF
659Ch  ff                   FE59h:000Ch    P ? DB FF
659Dh  ff                   FE59h:000Dh    P ? DB FF
659Eh  ff                   FE59h:000Eh    P ? DB FF
659Fh  ff                   FE59h:000Fh    P ? DB FF
65A0h  ff                   FE5Ah:0000h    P ? DB FF
65A1h  ff                   FE5Ah:0001h    P ? DB FF
65A2h  ff                   FE5Ah:0002h    P ? DB FF
65A3h  ff                   FE5Ah:0003h    P ? DB FF
65A4h  ff                   FE5Ah:0004h    P ? DB FF
65A5h  ff                   FE5Ah:0005h    P ? DB FF
65A6h  ff                   FE5Ah:0006h    P ? DB FF
65A7h  ff                   FE5Ah:0007h    P ? DB FF
65A8h  ff                   FE5Ah:0008h    P ? DB FF
65A9h  ff                   FE5Ah:0009h    P ? DB FF
65AAh  ff                   FE5Ah:000Ah    P ? DB FF
65ABh  ff                   FE5Ah:000Bh    P ? DB FF
65ACh  ff                   FE5Ah:000Ch    P ? DB FF
65ADh  ff                   FE5Ah:000Dh    P ? DB FF
65AEh  ff                   FE5Ah:000Eh    P ? DB FF
65AFh  ff                   FE5Ah:000Fh    P ? DB FF
65B0h  ff                   FE5Bh:0000h    P ? DB FF
65B1h  ff                   FE5Bh:0001h    P ? DB FF
65B2h  ff                   FE5Bh:0002h    P ? DB FF
65B3h  ff                   FE5Bh:0003h    P ? DB FF
65B4h  ff                   FE5Bh:0004h    P ? DB FF
65B5h  ff                   FE5Bh:0005h    P ? DB FF
65B6h  ff                   FE5Bh:0006h    P ? DB FF
65B7h  ff                   FE5Bh:0007h    P ? DB FF
65B8h  ff                   FE5Bh:0008h    P ? DB FF
65B9h  ff                   FE5Bh:0009h    P ? DB FF
65BAh  ff                   FE5Bh:000Ah    P ? DB FF
65BBh  ff                   FE5Bh:000Bh    P ? DB FF
65BCh  ff                   FE5Bh:000Ch    P ? DB FF
65BDh  ff                   FE5Bh:000Dh    P ? DB FF
65BEh  ff                   FE5Bh:000Eh    P ? DB FF
65BFh  ff                   FE5Bh:000Fh    P ? DB FF
65C0h  ff                   FE5Ch:0000h    P ? DB FF
65C1h  ff                   FE5Ch:0001h    P ? DB FF
65C2h  ff                   FE5Ch:0002h    P ? DB FF
65C3h  ff                   FE5Ch:0003h    P ? DB FF
65C4h  ff                   FE5Ch:0004h    P ? DB FF
65C5h  ff                   FE5Ch:0005h    P ? DB FF
65C6h  ff                   FE5Ch:0006h    P ? DB FF
65C7h  ff                   FE5Ch:0007h    P ? DB FF
65C8h  ff                   FE5Ch:0008h    P ? DB FF
65C9h  ff                   FE5Ch:0009h    P ? DB FF
65CAh  ff                   FE5Ch:000Ah    P ? DB FF
65CBh  ff                   FE5Ch:000Bh    P ? DB FF
65CCh  ff                   FE5Ch:000Ch    P ? DB FF
65CDh  ff                   FE5Ch:000Dh    P ? DB FF
65CEh  ff                   FE5Ch:000Eh    P ? DB FF
65CFh  ff                   FE5Ch:000Fh    P ? DB FF
65D0h  ff                   FE5Dh:0000h    P ? DB FF
65D1h  ff                   FE5Dh:0001h    P ? DB FF
65D2h  ff                   FE5Dh:0002h    P ? DB FF
65D3h  ff                   FE5Dh:0003h    P ? DB FF
65D4h  ff                   FE5Dh:0004h    P ? DB FF
65D5h  ff                   FE5Dh:0005h    P ? DB FF
65D6h  ff                   FE5Dh:0006h    P ? DB FF
65D7h  ff                   FE5Dh:0007h    P ? DB FF
65D8h  ff                   FE5Dh:0008h    P ? DB FF
65D9h  ff                   FE5Dh:0009h    P ? DB FF
65DAh  ff                   FE5Dh:000Ah    P ? DB FF
65DBh  ff                   FE5Dh:000Bh    P ? DB FF
65DCh  ff                   FE5Dh:000Ch    P ? DB FF
65DDh  ff                   FE5Dh:000Dh    P ? DB FF
65DEh  ff                   FE5Dh:000Eh    P ? DB FF
65DFh  ff                   FE5Dh:000Fh    P ? DB FF
65E0h  ff                   FE5Eh:0000h    P ? DB FF
65E1h  ff                   FE5Eh:0001h    P ? DB FF
65E2h  ff                   FE5Eh:0002h    P ? DB FF
65E3h  ff                   FE5Eh:0003h    P ? DB FF
65E4h  ff                   FE5Eh:0004h    P ? DB FF
65E5h  ff                   FE5Eh:0005h    P ? DB FF
65E6h  ff                   FE5Eh:0006h    P ? DB FF
65E7h  ff                   FE5Eh:0007h    P ? DB FF
65E8h  ff                   FE5Eh:0008h    P ? DB FF
65E9h  ff                   FE5Eh:0009h    P ? DB FF
65EAh  ff                   FE5Eh:000Ah    P ? DB FF
65EBh  ff                   FE5Eh:000Bh    P ? DB FF
65ECh  ff                   FE5Eh:000Ch    P ? DB FF
65EDh  ff                   FE5Eh:000Dh    P ? DB FF
65EEh  ff                   FE5Eh:000Eh    P ? DB FF
65EFh  ff                   FE5Eh:000Fh    P ? DB FF
65F0h  ff                   FE5Fh:0000h    P ? DB FF
65F1h  ff                   FE5Fh:0001h    P ? DB FF
65F2h  ff                   FE5Fh:0002h    P ? DB FF
65F3h  ff                   FE5Fh:0003h    P ? DB FF
65F4h  ff                   FE5Fh:0004h    P ? DB FF
65F5h  ff                   FE5Fh:0005h    P ? DB FF
65F6h  ff                   FE5Fh:0006h    P ? DB FF
65F7h  ff                   FE5Fh:0007h    P ? DB FF
65F8h  ff                   FE5Fh:0008h    P ? DB FF
65F9h  ff                   FE5Fh:0009h    P ? DB FF
65FAh  ff                   FE5Fh:000Ah    P ? DB FF
65FBh  ff                   FE5Fh:000Bh    P ? DB FF
65FCh  ff                   FE5Fh:000Ch    P ? DB FF
65FDh  ff                   FE5Fh:000Dh    P ? DB FF
65FEh  ff                   FE5Fh:000Eh    P ? DB FF
65FFh  ff                   FE5Fh:000Fh    P ? DB FF
6600h  ff                   FE60h:0000h    P ? DB FF
6601h  ff                   FE60h:0001h    P ? DB FF
6602h  ff                   FE60h:0002h    P ? DB FF
6603h  ff                   FE60h:0003h    P ? DB FF
6604h  ff                   FE60h:0004h    P ? DB FF
6605h  ff                   FE60h:0005h    P ? DB FF
6606h  ff                   FE60h:0006h    P ? DB FF
6607h  ff                   FE60h:0007h    P ? DB FF
6608h  ff                   FE60h:0008h    P ? DB FF
6609h  ff                   FE60h:0009h    P ? DB FF
660Ah  ff                   FE60h:000Ah    P ? DB FF
660Bh  ff                   FE60h:000Bh    P ? DB FF
660Ch  ff                   FE60h:000Ch    P ? DB FF
660Dh  ff                   FE60h:000Dh    P ? DB FF
660Eh  ff                   FE60h:000Eh    P ? DB FF
660Fh  ff                   FE60h:000Fh    P ? DB FF
6610h  ff                   FE61h:0000h    P ? DB FF
6611h  ff                   FE61h:0001h    P ? DB FF
6612h  ff                   FE61h:0002h    P ? DB FF
6613h  ff                   FE61h:0003h    P ? DB FF
6614h  ff                   FE61h:0004h    P ? DB FF
6615h  ff                   FE61h:0005h    P ? DB FF
6616h  ff                   FE61h:0006h    P ? DB FF
6617h  ff                   FE61h:0007h    P ? DB FF
6618h  ff                   FE61h:0008h    P ? DB FF
6619h  ff                   FE61h:0009h    P ? DB FF
661Ah  ff                   FE61h:000Ah    P ? DB FF
661Bh  ff                   FE61h:000Bh    P ? DB FF
661Ch  ff                   FE61h:000Ch    P ? DB FF
661Dh  ff                   FE61h:000Dh    P ? DB FF
661Eh  ff                   FE61h:000Eh    P ? DB FF
661Fh  ff                   FE61h:000Fh    P ? DB FF
6620h  ff                   FE62h:0000h    P ? DB FF
6621h  ff                   FE62h:0001h    P ? DB FF
6622h  ff                   FE62h:0002h    P ? DB FF
6623h  ff                   FE62h:0003h    P ? DB FF
6624h  ff                   FE62h:0004h    P ? DB FF
6625h  ff                   FE62h:0005h    P ? DB FF
6626h  ff                   FE62h:0006h    P ? DB FF
6627h  ff                   FE62h:0007h    P ? DB FF
6628h  ff                   FE62h:0008h    P ? DB FF
6629h  ff                   FE62h:0009h    P ? DB FF
662Ah  ff                   FE62h:000Ah    P ? DB FF
662Bh  ff                   FE62h:000Bh    P ? DB FF
662Ch  ff                   FE62h:000Ch    P ? DB FF
662Dh  ff                   FE62h:000Dh    P ? DB FF
662Eh  ff                   FE62h:000Eh    P ? DB FF
662Fh  ff                   FE62h:000Fh    P ? DB FF
6630h  ff                   FE63h:0000h    P ? DB FF
6631h  ff                   FE63h:0001h    P ? DB FF
6632h  ff                   FE63h:0002h    P ? DB FF
6633h  ff                   FE63h:0003h    P ? DB FF
6634h  ff                   FE63h:0004h    P ? DB FF
6635h  ff                   FE63h:0005h    P ? DB FF
6636h  ff                   FE63h:0006h    P ? DB FF
6637h  ff                   FE63h:0007h    P ? DB FF
6638h  ff                   FE63h:0008h    P ? DB FF
6639h  ff                   FE63h:0009h    P ? DB FF
663Ah  ff                   FE63h:000Ah    P ? DB FF
663Bh  ff                   FE63h:000Bh    P ? DB FF
663Ch  ff                   FE63h:000Ch    P ? DB FF
663Dh  ff                   FE63h:000Dh    P ? DB FF
663Eh  ff                   FE63h:000Eh    P ? DB FF
663Fh  ff                   FE63h:000Fh    P ? DB FF
6640h  ff                   FE64h:0000h    P ? DB FF
6641h  ff                   FE64h:0001h    P ? DB FF
6642h  ff                   FE64h:0002h    P ? DB FF
6643h  ff                   FE64h:0003h    P ? DB FF
6644h  ff                   FE64h:0004h    P ? DB FF
6645h  ff                   FE64h:0005h    P ? DB FF
6646h  ff                   FE64h:0006h    P ? DB FF
6647h  ff                   FE64h:0007h    P ? DB FF
6648h  ff                   FE64h:0008h    P ? DB FF
6649h  ff                   FE64h:0009h    P ? DB FF
664Ah  ff                   FE64h:000Ah    P ? DB FF
664Bh  ff                   FE64h:000Bh    P ? DB FF
664Ch  ff                   FE64h:000Ch    P ? DB FF
664Dh  ff                   FE64h:000Dh    P ? DB FF
664Eh  ff                   FE64h:000Eh    P ? DB FF
664Fh  ff                   FE64h:000Fh    P ? DB FF
6650h  ff                   FE65h:0000h    P ? DB FF
6651h  ff                   FE65h:0001h    P ? DB FF
6652h  ff                   FE65h:0002h    P ? DB FF
6653h  ff                   FE65h:0003h    P ? DB FF
6654h  ff                   FE65h:0004h    P ? DB FF
6655h  ff                   FE65h:0005h    P ? DB FF
6656h  ff                   FE65h:0006h    P ? DB FF
6657h  ff                   FE65h:0007h    P ? DB FF
6658h  ff                   FE65h:0008h    P ? DB FF
6659h  ff                   FE65h:0009h    P ? DB FF
665Ah  ff                   FE65h:000Ah    P ? DB FF
665Bh  ff                   FE65h:000Bh    P ? DB FF
665Ch  ff                   FE65h:000Ch    P ? DB FF
665Dh  ff                   FE65h:000Dh    P ? DB FF
665Eh  ff                   FE65h:000Eh    P ? DB FF
665Fh  ff                   FE65h:000Fh    P ? DB FF
6660h  ff                   FE66h:0000h    P ? DB FF
6661h  ff                   FE66h:0001h    P ? DB FF
6662h  ff                   FE66h:0002h    P ? DB FF
6663h  ff                   FE66h:0003h    P ? DB FF
6664h  ff                   FE66h:0004h    P ? DB FF
6665h  ff                   FE66h:0005h    P ? DB FF
6666h  ff                   FE66h:0006h    P ? DB FF
6667h  ff                   FE66h:0007h    P ? DB FF
6668h  ff                   FE66h:0008h    P ? DB FF
6669h  ff                   FE66h:0009h    P ? DB FF
666Ah  ff                   FE66h:000Ah    P ? DB FF
666Bh  ff                   FE66h:000Bh    P ? DB FF
666Ch  ff                   FE66h:000Ch    P ? DB FF
666Dh  ff                   FE66h:000Dh    P ? DB FF
666Eh  ff                   FE66h:000Eh    P ? DB FF
666Fh  ff                   FE66h:000Fh    P ? DB FF
6670h  ff                   FE67h:0000h    P ? DB FF
6671h  ff                   FE67h:0001h    P ? DB FF
6672h  ff                   FE67h:0002h    P ? DB FF
6673h  ff                   FE67h:0003h    P ? DB FF
6674h  ff                   FE67h:0004h    P ? DB FF
6675h  ff                   FE67h:0005h    P ? DB FF
6676h  ff                   FE67h:0006h    P ? DB FF
6677h  ff                   FE67h:0007h    P ? DB FF
6678h  ff                   FE67h:0008h    P ? DB FF
6679h  ff                   FE67h:0009h    P ? DB FF
667Ah  ff                   FE67h:000Ah    P ? DB FF
667Bh  ff                   FE67h:000Bh    P ? DB FF
667Ch  ff                   FE67h:000Ch    P ? DB FF
667Dh  ff                   FE67h:000Dh    P ? DB FF
667Eh  ff                   FE67h:000Eh    P ? DB FF
667Fh  ff                   FE67h:000Fh    P ? DB FF
6680h  ff                   FE68h:0000h    P ? DB FF
6681h  ff                   FE68h:0001h    P ? DB FF
6682h  ff                   FE68h:0002h    P ? DB FF
6683h  ff                   FE68h:0003h    P ? DB FF
6684h  ff                   FE68h:0004h    P ? DB FF
6685h  ff                   FE68h:0005h    P ? DB FF
6686h  ff                   FE68h:0006h    P ? DB FF
6687h  ff                   FE68h:0007h    P ? DB FF
6688h  ff                   FE68h:0008h    P ? DB FF
6689h  ff                   FE68h:0009h    P ? DB FF
668Ah  ff                   FE68h:000Ah    P ? DB FF
668Bh  ff                   FE68h:000Bh    P ? DB FF
668Ch  ff                   FE68h:000Ch    P ? DB FF
668Dh  ff                   FE68h:000Dh    P ? DB FF
668Eh  ff                   FE68h:000Eh    P ? DB FF
668Fh  ff                   FE68h:000Fh    P ? DB FF
6690h  ff                   FE69h:0000h    P ? DB FF
6691h  ff                   FE69h:0001h    P ? DB FF
6692h  ff                   FE69h:0002h    P ? DB FF
6693h  ff                   FE69h:0003h    P ? DB FF
6694h  ff                   FE69h:0004h    P ? DB FF
6695h  ff                   FE69h:0005h    P ? DB FF
6696h  ff                   FE69h:0006h    P ? DB FF
6697h  ff                   FE69h:0007h    P ? DB FF
6698h  ff                   FE69h:0008h    P ? DB FF
6699h  ff                   FE69h:0009h    P ? DB FF
669Ah  ff                   FE69h:000Ah    P ? DB FF
669Bh  ff                   FE69h:000Bh    P ? DB FF
669Ch  ff                   FE69h:000Ch    P ? DB FF
669Dh  ff                   FE69h:000Dh    P ? DB FF
669Eh  ff                   FE69h:000Eh    P ? DB FF
669Fh  ff                   FE69h:000Fh    P ? DB FF
66A0h  ff                   FE6Ah:0000h    P ? DB FF
66A1h  ff                   FE6Ah:0001h    P ? DB FF
66A2h  ff                   FE6Ah:0002h    P ? DB FF
66A3h  ff                   FE6Ah:0003h    P ? DB FF
66A4h  ff                   FE6Ah:0004h    P ? DB FF
66A5h  ff                   FE6Ah:0005h    P ? DB FF
66A6h  ff                   FE6Ah:0006h    P ? DB FF
66A7h  ff                   FE6Ah:0007h    P ? DB FF
66A8h  ff                   FE6Ah:0008h    P ? DB FF
66A9h  ff                   FE6Ah:0009h    P ? DB FF
66AAh  ff                   FE6Ah:000Ah    P ? DB FF
66ABh  ff                   FE6Ah:000Bh    P ? DB FF
66ACh  ff                   FE6Ah:000Ch    P ? DB FF
66ADh  ff                   FE6Ah:000Dh    P ? DB FF
66AEh  ff                   FE6Ah:000Eh    P ? DB FF
66AFh  ff                   FE6Ah:000Fh    P ? DB FF
66B0h  ff                   FE6Bh:0000h    P ? DB FF
66B1h  ff                   FE6Bh:0001h    P ? DB FF
66B2h  ff                   FE6Bh:0002h    P ? DB FF
66B3h  ff                   FE6Bh:0003h    P ? DB FF
66B4h  ff                   FE6Bh:0004h    P ? DB FF
66B5h  ff                   FE6Bh:0005h    P ? DB FF
66B6h  ff                   FE6Bh:0006h    P ? DB FF
66B7h  ff                   FE6Bh:0007h    P ? DB FF
66B8h  ff                   FE6Bh:0008h    P ? DB FF
66B9h  ff                   FE6Bh:0009h    P ? DB FF
66BAh  ff                   FE6Bh:000Ah    P ? DB FF
66BBh  ff                   FE6Bh:000Bh    P ? DB FF
66BCh  ff                   FE6Bh:000Ch    P ? DB FF
66BDh  ff                   FE6Bh:000Dh    P ? DB FF
66BEh  ff                   FE6Bh:000Eh    P ? DB FF
66BFh  ff                   FE6Bh:000Fh    P ? DB FF
66C0h  ff                   FE6Ch:0000h    P ? DB FF
66C1h  ff                   FE6Ch:0001h    P ? DB FF
66C2h  ff                   FE6Ch:0002h    P ? DB FF
66C3h  ff                   FE6Ch:0003h    P ? DB FF
66C4h  ff                   FE6Ch:0004h    P ? DB FF
66C5h  ff                   FE6Ch:0005h    P ? DB FF
66C6h  ff                   FE6Ch:0006h    P ? DB FF
66C7h  ff                   FE6Ch:0007h    P ? DB FF
66C8h  ff                   FE6Ch:0008h    P ? DB FF
66C9h  ff                   FE6Ch:0009h    P ? DB FF
66CAh  ff                   FE6Ch:000Ah    P ? DB FF
66CBh  ff                   FE6Ch:000Bh    P ? DB FF
66CCh  ff                   FE6Ch:000Ch    P ? DB FF
66CDh  ff                   FE6Ch:000Dh    P ? DB FF
66CEh  ff                   FE6Ch:000Eh    P ? DB FF
66CFh  ff                   FE6Ch:000Fh    P ? DB FF
66D0h  ff                   FE6Dh:0000h    P ? DB FF
66D1h  ff                   FE6Dh:0001h    P ? DB FF
66D2h  ff                   FE6Dh:0002h    P ? DB FF
66D3h  ff                   FE6Dh:0003h    P ? DB FF
66D4h  ff                   FE6Dh:0004h    P ? DB FF
66D5h  ff                   FE6Dh:0005h    P ? DB FF
66D6h  ff                   FE6Dh:0006h    P ? DB FF
66D7h  ff                   FE6Dh:0007h    P ? DB FF
66D8h  ff                   FE6Dh:0008h    P ? DB FF
66D9h  ff                   FE6Dh:0009h    P ? DB FF
66DAh  ff                   FE6Dh:000Ah    P ? DB FF
66DBh  ff                   FE6Dh:000Bh    P ? DB FF
66DCh  ff                   FE6Dh:000Ch    P ? DB FF
66DDh  ff                   FE6Dh:000Dh    P ? DB FF
66DEh  ff                   FE6Dh:000Eh    P ? DB FF
66DFh  ff                   FE6Dh:000Fh    P ? DB FF
66E0h  ff                   FE6Eh:0000h    P ? DB FF
66E1h  ff                   FE6Eh:0001h    P ? DB FF
66E2h  ff                   FE6Eh:0002h    P ? DB FF
66E3h  ff                   FE6Eh:0003h    P ? DB FF
66E4h  ff                   FE6Eh:0004h    P ? DB FF
66E5h  ff                   FE6Eh:0005h    P ? DB FF
66E6h  ff                   FE6Eh:0006h    P ? DB FF
66E7h  ff                   FE6Eh:0007h    P ? DB FF
66E8h  ff                   FE6Eh:0008h    P ? DB FF
66E9h  ff                   FE6Eh:0009h    P ? DB FF
66EAh  ff                   FE6Eh:000Ah    P ? DB FF
66EBh  ff                   FE6Eh:000Bh    P ? DB FF
66ECh  ff                   FE6Eh:000Ch    P ? DB FF
66EDh  ff                   FE6Eh:000Dh    P ? DB FF
66EEh  ff                   FE6Eh:000Eh    P ? DB FF
66EFh  ff                   FE6Eh:000Fh    P ? DB FF
66F0h  ff                   FE6Fh:0000h    P ? DB FF
66F1h  ff                   FE6Fh:0001h    P ? DB FF
66F2h  ff                   FE6Fh:0002h    P ? DB FF
66F3h  ff                   FE6Fh:0003h    P ? DB FF
66F4h  ff                   FE6Fh:0004h    P ? DB FF
66F5h  ff                   FE6Fh:0005h    P ? DB FF
66F6h  ff                   FE6Fh:0006h    P ? DB FF
66F7h  ff                   FE6Fh:0007h    P ? DB FF
66F8h  ff                   FE6Fh:0008h    P ? DB FF
66F9h  ff                   FE6Fh:0009h    P ? DB FF
66FAh  ff                   FE6Fh:000Ah    P ? DB FF
66FBh  ff                   FE6Fh:000Bh    P ? DB FF
66FCh  ff                   FE6Fh:000Ch    P ? DB FF
66FDh  ff                   FE6Fh:000Dh    P ? DB FF
66FEh  ff                   FE6Fh:000Eh    P ? DB FF
66FFh  ff                   FE6Fh:000Fh    P ? DB FF
6700h  ff                   FE70h:0000h    P ? DB FF
6701h  ff                   FE70h:0001h    P ? DB FF
6702h  ff                   FE70h:0002h    P ? DB FF
6703h  ff                   FE70h:0003h    P ? DB FF
6704h  ff                   FE70h:0004h    P ? DB FF
6705h  ff                   FE70h:0005h    P ? DB FF
6706h  ff                   FE70h:0006h    P ? DB FF
6707h  ff                   FE70h:0007h    P ? DB FF
6708h  ff                   FE70h:0008h    P ? DB FF
6709h  ff                   FE70h:0009h    P ? DB FF
670Ah  ff                   FE70h:000Ah    P ? DB FF
670Bh  ff                   FE70h:000Bh    P ? DB FF
670Ch  ff                   FE70h:000Ch    P ? DB FF
670Dh  ff                   FE70h:000Dh    P ? DB FF
670Eh  ff                   FE70h:000Eh    P ? DB FF
670Fh  ff                   FE70h:000Fh    P ? DB FF
6710h  ff                   FE71h:0000h    P ? DB FF
6711h  ff                   FE71h:0001h    P ? DB FF
6712h  ff                   FE71h:0002h    P ? DB FF
6713h  ff                   FE71h:0003h    P ? DB FF
6714h  ff                   FE71h:0004h    P ? DB FF
6715h  ff                   FE71h:0005h    P ? DB FF
6716h  ff                   FE71h:0006h    P ? DB FF
6717h  ff                   FE71h:0007h    P ? DB FF
6718h  ff                   FE71h:0008h    P ? DB FF
6719h  ff                   FE71h:0009h    P ? DB FF
671Ah  ff                   FE71h:000Ah    P ? DB FF
671Bh  ff                   FE71h:000Bh    P ? DB FF
671Ch  ff                   FE71h:000Ch    P ? DB FF
671Dh  ff                   FE71h:000Dh    P ? DB FF
671Eh  ff                   FE71h:000Eh    P ? DB FF
671Fh  ff                   FE71h:000Fh    P ? DB FF
6720h  ff                   FE72h:0000h    P ? DB FF
6721h  ff                   FE72h:0001h    P ? DB FF
6722h  ff                   FE72h:0002h    P ? DB FF
6723h  ff                   FE72h:0003h    P ? DB FF
6724h  ff                   FE72h:0004h    P ? DB FF
6725h  ff                   FE72h:0005h    P ? DB FF
6726h  ff                   FE72h:0006h    P ? DB FF
6727h  ff                   FE72h:0007h    P ? DB FF
6728h  ff                   FE72h:0008h    P ? DB FF
6729h  ff                   FE72h:0009h    P ? DB FF
672Ah  ff                   FE72h:000Ah    P ? DB FF
672Bh  ff                   FE72h:000Bh    P ? DB FF
672Ch  ff                   FE72h:000Ch    P ? DB FF
672Dh  ff                   FE72h:000Dh    P ? DB FF
672Eh  ff                   FE72h:000Eh    P ? DB FF
672Fh  ff                   FE72h:000Fh    P ? DB FF
6730h  ff                   FE73h:0000h    P ? DB FF
6731h  ff                   FE73h:0001h    P ? DB FF
6732h  ff                   FE73h:0002h    P ? DB FF
6733h  ff                   FE73h:0003h    P ? DB FF
6734h  ff                   FE73h:0004h    P ? DB FF
6735h  ff                   FE73h:0005h    P ? DB FF
6736h  ff                   FE73h:0006h    P ? DB FF
6737h  ff                   FE73h:0007h    P ? DB FF
6738h  ff                   FE73h:0008h    P ? DB FF
6739h  ff                   FE73h:0009h    P ? DB FF
673Ah  ff                   FE73h:000Ah    P ? DB FF
673Bh  ff                   FE73h:000Bh    P ? DB FF
673Ch  ff                   FE73h:000Ch    P ? DB FF
673Dh  ff                   FE73h:000Dh    P ? DB FF
673Eh  ff                   FE73h:000Eh    P ? DB FF
673Fh  ff                   FE73h:000Fh    P ? DB FF
6740h  ff                   FE74h:0000h    P ? DB FF
6741h  ff                   FE74h:0001h    P ? DB FF
6742h  ff                   FE74h:0002h    P ? DB FF
6743h  ff                   FE74h:0003h    P ? DB FF
6744h  ff                   FE74h:0004h    P ? DB FF
6745h  ff                   FE74h:0005h    P ? DB FF
6746h  ff                   FE74h:0006h    P ? DB FF
6747h  ff                   FE74h:0007h    P ? DB FF
6748h  ff                   FE74h:0008h    P ? DB FF
6749h  ff                   FE74h:0009h    P ? DB FF
674Ah  ff                   FE74h:000Ah    P ? DB FF
674Bh  ff                   FE74h:000Bh    P ? DB FF
674Ch  ff                   FE74h:000Ch    P ? DB FF
674Dh  ff                   FE74h:000Dh    P ? DB FF
674Eh  ff                   FE74h:000Eh    P ? DB FF
674Fh  ff                   FE74h:000Fh    P ? DB FF
6750h  ff                   FE75h:0000h    P ? DB FF
6751h  ff                   FE75h:0001h    P ? DB FF
6752h  ff                   FE75h:0002h    P ? DB FF
6753h  ff                   FE75h:0003h    P ? DB FF
6754h  ff                   FE75h:0004h    P ? DB FF
6755h  ff                   FE75h:0005h    P ? DB FF
6756h  ff                   FE75h:0006h    P ? DB FF
6757h  ff                   FE75h:0007h    P ? DB FF
6758h  ff                   FE75h:0008h    P ? DB FF
6759h  ff                   FE75h:0009h    P ? DB FF
675Ah  ff                   FE75h:000Ah    P ? DB FF
675Bh  ff                   FE75h:000Bh    P ? DB FF
675Ch  ff                   FE75h:000Ch    P ? DB FF
675Dh  ff                   FE75h:000Dh    P ? DB FF
675Eh  ff                   FE75h:000Eh    P ? DB FF
675Fh  ff                   FE75h:000Fh    P ? DB FF
6760h  ff                   FE76h:0000h    P ? DB FF
6761h  ff                   FE76h:0001h    P ? DB FF
6762h  ff                   FE76h:0002h    P ? DB FF
6763h  ff                   FE76h:0003h    P ? DB FF
6764h  ff                   FE76h:0004h    P ? DB FF
6765h  ff                   FE76h:0005h    P ? DB FF
6766h  ff                   FE76h:0006h    P ? DB FF
6767h  ff                   FE76h:0007h    P ? DB FF
6768h  ff                   FE76h:0008h    P ? DB FF
6769h  ff                   FE76h:0009h    P ? DB FF
676Ah  ff                   FE76h:000Ah    P ? DB FF
676Bh  ff                   FE76h:000Bh    P ? DB FF
676Ch  ff                   FE76h:000Ch    P ? DB FF
676Dh  ff                   FE76h:000Dh    P ? DB FF
676Eh  ff                   FE76h:000Eh    P ? DB FF
676Fh  ff                   FE76h:000Fh    P ? DB FF
6770h  ff                   FE77h:0000h    P ? DB FF
6771h  ff                   FE77h:0001h    P ? DB FF
6772h  ff                   FE77h:0002h    P ? DB FF
6773h  ff                   FE77h:0003h    P ? DB FF
6774h  ff                   FE77h:0004h    P ? DB FF
6775h  ff                   FE77h:0005h    P ? DB FF
6776h  ff                   FE77h:0006h    P ? DB FF
6777h  ff                   FE77h:0007h    P ? DB FF
6778h  ff                   FE77h:0008h    P ? DB FF
6779h  ff                   FE77h:0009h    P ? DB FF
677Ah  ff                   FE77h:000Ah    P ? DB FF
677Bh  ff                   FE77h:000Bh    P ? DB FF
677Ch  ff                   FE77h:000Ch    P ? DB FF
677Dh  ff                   FE77h:000Dh    P ? DB FF
677Eh  ff                   FE77h:000Eh    P ? DB FF
677Fh  ff                   FE77h:000Fh    P ? DB FF
6780h  ff                   FE78h:0000h    P ? DB FF
6781h  ff                   FE78h:0001h    P ? DB FF
6782h  ff                   FE78h:0002h    P ? DB FF
6783h  ff                   FE78h:0003h    P ? DB FF
6784h  ff                   FE78h:0004h    P ? DB FF
6785h  ff                   FE78h:0005h    P ? DB FF
6786h  ff                   FE78h:0006h    P ? DB FF
6787h  ff                   FE78h:0007h    P ? DB FF
6788h  ff                   FE78h:0008h    P ? DB FF
6789h  ff                   FE78h:0009h    P ? DB FF
678Ah  ff                   FE78h:000Ah    P ? DB FF
678Bh  ff                   FE78h:000Bh    P ? DB FF
678Ch  ff                   FE78h:000Ch    P ? DB FF
678Dh  ff                   FE78h:000Dh    P ? DB FF
678Eh  ff                   FE78h:000Eh    P ? DB FF
678Fh  ff                   FE78h:000Fh    P ? DB FF
6790h  ff                   FE79h:0000h    P ? DB FF
6791h  ff                   FE79h:0001h    P ? DB FF
6792h  ff                   FE79h:0002h    P ? DB FF
6793h  ff                   FE79h:0003h    P ? DB FF
6794h  ff                   FE79h:0004h    P ? DB FF
6795h  ff                   FE79h:0005h    P ? DB FF
6796h  ff                   FE79h:0006h    P ? DB FF
6797h  ff                   FE79h:0007h    P ? DB FF
6798h  ff                   FE79h:0008h    P ? DB FF
6799h  ff                   FE79h:0009h    P ? DB FF
679Ah  ff                   FE79h:000Ah    P ? DB FF
679Bh  ff                   FE79h:000Bh    P ? DB FF
679Ch  ff                   FE79h:000Ch    P ? DB FF
679Dh  ff                   FE79h:000Dh    P ? DB FF
679Eh  ff                   FE79h:000Eh    P ? DB FF
679Fh  ff                   FE79h:000Fh    P ? DB FF
67A0h  ff                   FE7Ah:0000h    P ? DB FF
67A1h  ff                   FE7Ah:0001h    P ? DB FF
67A2h  ff                   FE7Ah:0002h    P ? DB FF
67A3h  ff                   FE7Ah:0003h    P ? DB FF
67A4h  ff                   FE7Ah:0004h    P ? DB FF
67A5h  ff                   FE7Ah:0005h    P ? DB FF
67A6h  ff                   FE7Ah:0006h    P ? DB FF
67A7h  ff                   FE7Ah:0007h    P ? DB FF
67A8h  ff                   FE7Ah:0008h    P ? DB FF
67A9h  ff                   FE7Ah:0009h    P ? DB FF
67AAh  ff                   FE7Ah:000Ah    P ? DB FF
67ABh  ff                   FE7Ah:000Bh    P ? DB FF
67ACh  ff                   FE7Ah:000Ch    P ? DB FF
67ADh  ff                   FE7Ah:000Dh    P ? DB FF
67AEh  ff                   FE7Ah:000Eh    P ? DB FF
67AFh  ff                   FE7Ah:000Fh    P ? DB FF
67B0h  ff                   FE7Bh:0000h    P ? DB FF
67B1h  ff                   FE7Bh:0001h    P ? DB FF
67B2h  ff                   FE7Bh:0002h    P ? DB FF
67B3h  ff                   FE7Bh:0003h    P ? DB FF
67B4h  ff                   FE7Bh:0004h    P ? DB FF
67B5h  ff                   FE7Bh:0005h    P ? DB FF
67B6h  ff                   FE7Bh:0006h    P ? DB FF
67B7h  ff                   FE7Bh:0007h    P ? DB FF
67B8h  ff                   FE7Bh:0008h    P ? DB FF
67B9h  ff                   FE7Bh:0009h    P ? DB FF
67BAh  ff                   FE7Bh:000Ah    P ? DB FF
67BBh  ff                   FE7Bh:000Bh    P ? DB FF
67BCh  ff                   FE7Bh:000Ch    P ? DB FF
67BDh  ff                   FE7Bh:000Dh    P ? DB FF
67BEh  ff                   FE7Bh:000Eh    P ? DB FF
67BFh  ff                   FE7Bh:000Fh    P ? DB FF
67C0h  ff                   FE7Ch:0000h    P ? DB FF
67C1h  ff                   FE7Ch:0001h    P ? DB FF
67C2h  ff                   FE7Ch:0002h    P ? DB FF
67C3h  ff                   FE7Ch:0003h    P ? DB FF
67C4h  ff                   FE7Ch:0004h    P ? DB FF
67C5h  ff                   FE7Ch:0005h    P ? DB FF
67C6h  ff                   FE7Ch:0006h    P ? DB FF
67C7h  ff                   FE7Ch:0007h    P ? DB FF
67C8h  ff                   FE7Ch:0008h    P ? DB FF
67C9h  ff                   FE7Ch:0009h    P ? DB FF
67CAh  ff                   FE7Ch:000Ah    P ? DB FF
67CBh  ff                   FE7Ch:000Bh    P ? DB FF
67CCh  ff                   FE7Ch:000Ch    P ? DB FF
67CDh  ff                   FE7Ch:000Dh    P ? DB FF
67CEh  ff                   FE7Ch:000Eh    P ? DB FF
67CFh  ff                   FE7Ch:000Fh    P ? DB FF
67D0h  ff                   FE7Dh:0000h    P ? DB FF
67D1h  ff                   FE7Dh:0001h    P ? DB FF
67D2h  ff                   FE7Dh:0002h    P ? DB FF
67D3h  ff                   FE7Dh:0003h    P ? DB FF
67D4h  ff                   FE7Dh:0004h    P ? DB FF
67D5h  ff                   FE7Dh:0005h    P ? DB FF
67D6h  ff                   FE7Dh:0006h    P ? DB FF
67D7h  ff                   FE7Dh:0007h    P ? DB FF
67D8h  ff                   FE7Dh:0008h    P ? DB FF
67D9h  ff                   FE7Dh:0009h    P ? DB FF
67DAh  ff                   FE7Dh:000Ah    P ? DB FF
67DBh  ff                   FE7Dh:000Bh    P ? DB FF
67DCh  ff                   FE7Dh:000Ch    P ? DB FF
67DDh  ff                   FE7Dh:000Dh    P ? DB FF
67DEh  ff                   FE7Dh:000Eh    P ? DB FF
67DFh  ff                   FE7Dh:000Fh    P ? DB FF
67E0h  ff                   FE7Eh:0000h    P ? DB FF
67E1h  ff                   FE7Eh:0001h    P ? DB FF
67E2h  ff                   FE7Eh:0002h    P ? DB FF
67E3h  ff                   FE7Eh:0003h    P ? DB FF
67E4h  ff                   FE7Eh:0004h    P ? DB FF
67E5h  ff                   FE7Eh:0005h    P ? DB FF
67E6h  ff                   FE7Eh:0006h    P ? DB FF
67E7h  ff                   FE7Eh:0007h    P ? DB FF
67E8h  ff                   FE7Eh:0008h    P ? DB FF
67E9h  ff                   FE7Eh:0009h    P ? DB FF
67EAh  ff                   FE7Eh:000Ah    P ? DB FF
67EBh  ff                   FE7Eh:000Bh    P ? DB FF
67ECh  ff                   FE7Eh:000Ch    P ? DB FF
67EDh  ff                   FE7Eh:000Dh    P ? DB FF
67EEh  ff                   FE7Eh:000Eh    P ? DB FF
67EFh  ff                   FE7Eh:000Fh    P ? DB FF
67F0h  ff                   FE7Fh:0000h    P ? DB FF
67F1h  ff                   FE7Fh:0001h    P ? DB FF
67F2h  ff                   FE7Fh:0002h    P ? DB FF
67F3h  ff                   FE7Fh:0003h    P ? DB FF
67F4h  ff                   FE7Fh:0004h    P ? DB FF
67F5h  ff                   FE7Fh:0005h    P ? DB FF
67F6h  ff                   FE7Fh:0006h    P ? DB FF
67F7h  ff                   FE7Fh:0007h    P ? DB FF
67F8h  ff                   FE7Fh:0008h    P ? DB FF
67F9h  ff                   FE7Fh:0009h    P ? DB FF
67FAh  ff                   FE7Fh:000Ah    P ? DB FF
67FBh  ff                   FE7Fh:000Bh    P ? DB FF
67FCh  ff                   FE7Fh:000Ch    P ? DB FF
67FDh  ff                   FE7Fh:000Dh    P ? DB FF
67FEh  ff                   FE7Fh:000Eh    P ? DB FF
67FFh  ff                   FE7Fh:000Fh    P ? DB FF
6800h  ff                   FE80h:0000h    P ? DB FF
6801h  ff                   FE80h:0001h    P ? DB FF
6802h  ff                   FE80h:0002h    P ? DB FF
6803h  ff                   FE80h:0003h    P ? DB FF
6804h  ff                   FE80h:0004h    P ? DB FF
6805h  ff                   FE80h:0005h    P ? DB FF
6806h  ff                   FE80h:0006h    P ? DB FF
6807h  ff                   FE80h:0007h    P ? DB FF
6808h  ff                   FE80h:0008h    P ? DB FF
6809h  ff                   FE80h:0009h    P ? DB FF
680Ah  ff                   FE80h:000Ah    P ? DB FF
680Bh  ff                   FE80h:000Bh    P ? DB FF
680Ch  ff                   FE80h:000Ch    P ? DB FF
680Dh  ff                   FE80h:000Dh    P ? DB FF
680Eh  ff                   FE80h:000Eh    P ? DB FF
680Fh  ff                   FE80h:000Fh    P ? DB FF
6810h  ff                   FE81h:0000h    P ? DB FF
6811h  ff                   FE81h:0001h    P ? DB FF
6812h  ff                   FE81h:0002h    P ? DB FF
6813h  ff                   FE81h:0003h    P ? DB FF
6814h  ff                   FE81h:0004h    P ? DB FF
6815h  ff                   FE81h:0005h    P ? DB FF
6816h  ff                   FE81h:0006h    P ? DB FF
6817h  ff                   FE81h:0007h    P ? DB FF
6818h  ff                   FE81h:0008h    P ? DB FF
6819h  ff                   FE81h:0009h    P ? DB FF
681Ah  ff                   FE81h:000Ah    P ? DB FF
681Bh  ff                   FE81h:000Bh    P ? DB FF
681Ch  ff                   FE81h:000Ch    P ? DB FF
681Dh  ff                   FE81h:000Dh    P ? DB FF
681Eh  ff                   FE81h:000Eh    P ? DB FF
681Fh  ff                   FE81h:000Fh    P ? DB FF
6820h  ff                   FE82h:0000h    P ? DB FF
6821h  ff                   FE82h:0001h    P ? DB FF
6822h  ff                   FE82h:0002h    P ? DB FF
6823h  ff                   FE82h:0003h    P ? DB FF
6824h  ff                   FE82h:0004h    P ? DB FF
6825h  ff                   FE82h:0005h    P ? DB FF
6826h  ff                   FE82h:0006h    P ? DB FF
6827h  ff                   FE82h:0007h    P ? DB FF
6828h  ff                   FE82h:0008h    P ? DB FF
6829h  ff                   FE82h:0009h    P ? DB FF
682Ah  ff                   FE82h:000Ah    P ? DB FF
682Bh  ff                   FE82h:000Bh    P ? DB FF
682Ch  ff                   FE82h:000Ch    P ? DB FF
682Dh  ff                   FE82h:000Dh    P ? DB FF
682Eh  ff                   FE82h:000Eh    P ? DB FF
682Fh  ff                   FE82h:000Fh    P ? DB FF
6830h  ff                   FE83h:0000h    P ? DB FF
6831h  ff                   FE83h:0001h    P ? DB FF
6832h  ff                   FE83h:0002h    P ? DB FF
6833h  ff                   FE83h:0003h    P ? DB FF
6834h  ff                   FE83h:0004h    P ? DB FF
6835h  ff                   FE83h:0005h    P ? DB FF
6836h  ff                   FE83h:0006h    P ? DB FF
6837h  ff                   FE83h:0007h    P ? DB FF
6838h  ff                   FE83h:0008h    P ? DB FF
6839h  ff                   FE83h:0009h    P ? DB FF
683Ah  ff                   FE83h:000Ah    P ? DB FF
683Bh  ff                   FE83h:000Bh    P ? DB FF
683Ch  ff                   FE83h:000Ch    P ? DB FF
683Dh  ff                   FE83h:000Dh    P ? DB FF
683Eh  ff                   FE83h:000Eh    P ? DB FF
683Fh  ff                   FE83h:000Fh    P ? DB FF
6840h  ff                   FE84h:0000h    P ? DB FF
6841h  ff                   FE84h:0001h    P ? DB FF
6842h  ff                   FE84h:0002h    P ? DB FF
6843h  ff                   FE84h:0003h    P ? DB FF
6844h  ff                   FE84h:0004h    P ? DB FF
6845h  ff                   FE84h:0005h    P ? DB FF
6846h  ff                   FE84h:0006h    P ? DB FF
6847h  ff                   FE84h:0007h    P ? DB FF
6848h  ff                   FE84h:0008h    P ? DB FF
6849h  ff                   FE84h:0009h    P ? DB FF
684Ah  ff                   FE84h:000Ah    P ? DB FF
684Bh  ff                   FE84h:000Bh    P ? DB FF
684Ch  ff                   FE84h:000Ch    P ? DB FF
684Dh  ff                   FE84h:000Dh    P ? DB FF
684Eh  ff                   FE84h:000Eh    P ? DB FF
684Fh  ff                   FE84h:000Fh    P ? DB FF
6850h  ff                   FE85h:0000h    P ? DB FF
6851h  ff                   FE85h:0001h    P ? DB FF
6852h  ff                   FE85h:0002h    P ? DB FF
6853h  ff                   FE85h:0003h    P ? DB FF
6854h  ff                   FE85h:0004h    P ? DB FF
6855h  ff                   FE85h:0005h    P ? DB FF
6856h  ff                   FE85h:0006h    P ? DB FF
6857h  ff                   FE85h:0007h    P ? DB FF
6858h  ff                   FE85h:0008h    P ? DB FF
6859h  ff                   FE85h:0009h    P ? DB FF
685Ah  ff                   FE85h:000Ah    P ? DB FF
685Bh  ff                   FE85h:000Bh    P ? DB FF
685Ch  ff                   FE85h:000Ch    P ? DB FF
685Dh  ff                   FE85h:000Dh    P ? DB FF
685Eh  ff                   FE85h:000Eh    P ? DB FF
685Fh  ff                   FE85h:000Fh    P ? DB FF
6860h  ff                   FE86h:0000h    P ? DB FF
6861h  ff                   FE86h:0001h    P ? DB FF
6862h  ff                   FE86h:0002h    P ? DB FF
6863h  ff                   FE86h:0003h    P ? DB FF
6864h  ff                   FE86h:0004h    P ? DB FF
6865h  ff                   FE86h:0005h    P ? DB FF
6866h  ff                   FE86h:0006h    P ? DB FF
6867h  ff                   FE86h:0007h    P ? DB FF
6868h  ff                   FE86h:0008h    P ? DB FF
6869h  ff                   FE86h:0009h    P ? DB FF
686Ah  ff                   FE86h:000Ah    P ? DB FF
686Bh  ff                   FE86h:000Bh    P ? DB FF
686Ch  ff                   FE86h:000Ch    P ? DB FF
686Dh  ff                   FE86h:000Dh    P ? DB FF
686Eh  ff                   FE86h:000Eh    P ? DB FF
686Fh  ff                   FE86h:000Fh    P ? DB FF
6870h  ff                   FE87h:0000h    P ? DB FF
6871h  ff                   FE87h:0001h    P ? DB FF
6872h  ff                   FE87h:0002h    P ? DB FF
6873h  ff                   FE87h:0003h    P ? DB FF
6874h  ff                   FE87h:0004h    P ? DB FF
6875h  ff                   FE87h:0005h    P ? DB FF
6876h  ff                   FE87h:0006h    P ? DB FF
6877h  ff                   FE87h:0007h    P ? DB FF
6878h  ff                   FE87h:0008h    P ? DB FF
6879h  ff                   FE87h:0009h    P ? DB FF
687Ah  ff                   FE87h:000Ah    P ? DB FF
687Bh  ff                   FE87h:000Bh    P ? DB FF
687Ch  ff                   FE87h:000Ch    P ? DB FF
687Dh  ff                   FE87h:000Dh    P ? DB FF
687Eh  ff                   FE87h:000Eh    P ? DB FF
687Fh  ff                   FE87h:000Fh    P ? DB FF
6880h  ff                   FE88h:0000h    P ? DB FF
6881h  ff                   FE88h:0001h    P ? DB FF
6882h  ff                   FE88h:0002h    P ? DB FF
6883h  ff                   FE88h:0003h    P ? DB FF
6884h  ff                   FE88h:0004h    P ? DB FF
6885h  ff                   FE88h:0005h    P ? DB FF
6886h  ff                   FE88h:0006h    P ? DB FF
6887h  ff                   FE88h:0007h    P ? DB FF
6888h  ff                   FE88h:0008h    P ? DB FF
6889h  ff                   FE88h:0009h    P ? DB FF
688Ah  ff                   FE88h:000Ah    P ? DB FF
688Bh  ff                   FE88h:000Bh    P ? DB FF
688Ch  ff                   FE88h:000Ch    P ? DB FF
688Dh  ff                   FE88h:000Dh    P ? DB FF
688Eh  ff                   FE88h:000Eh    P ? DB FF
688Fh  ff                   FE88h:000Fh    P ? DB FF
6890h  ff                   FE89h:0000h    P ? DB FF
6891h  ff                   FE89h:0001h    P ? DB FF
6892h  ff                   FE89h:0002h    P ? DB FF
6893h  ff                   FE89h:0003h    P ? DB FF
6894h  ff                   FE89h:0004h    P ? DB FF
6895h  ff                   FE89h:0005h    P ? DB FF
6896h  ff                   FE89h:0006h    P ? DB FF
6897h  ff                   FE89h:0007h    P ? DB FF
6898h  ff                   FE89h:0008h    P ? DB FF
6899h  ff                   FE89h:0009h    P ? DB FF
689Ah  ff                   FE89h:000Ah    P ? DB FF
689Bh  ff                   FE89h:000Bh    P ? DB FF
689Ch  ff                   FE89h:000Ch    P ? DB FF
689Dh  ff                   FE89h:000Dh    P ? DB FF
689Eh  ff                   FE89h:000Eh    P ? DB FF
689Fh  ff                   FE89h:000Fh    P ? DB FF
68A0h  ff                   FE8Ah:0000h    P ? DB FF
68A1h  ff                   FE8Ah:0001h    P ? DB FF
68A2h  ff                   FE8Ah:0002h    P ? DB FF
68A3h  ff                   FE8Ah:0003h    P ? DB FF
68A4h  ff                   FE8Ah:0004h    P ? DB FF
68A5h  ff                   FE8Ah:0005h    P ? DB FF
68A6h  ff                   FE8Ah:0006h    P ? DB FF
68A7h  ff                   FE8Ah:0007h    P ? DB FF
68A8h  ff                   FE8Ah:0008h    P ? DB FF
68A9h  ff                   FE8Ah:0009h    P ? DB FF
68AAh  ff                   FE8Ah:000Ah    P ? DB FF
68ABh  ff                   FE8Ah:000Bh    P ? DB FF
68ACh  ff                   FE8Ah:000Ch    P ? DB FF
68ADh  ff                   FE8Ah:000Dh    P ? DB FF
68AEh  ff                   FE8Ah:000Eh    P ? DB FF
68AFh  ff                   FE8Ah:000Fh    P ? DB FF
68B0h  ff                   FE8Bh:0000h    P ? DB FF
68B1h  ff                   FE8Bh:0001h    P ? DB FF
68B2h  ff                   FE8Bh:0002h    P ? DB FF
68B3h  ff                   FE8Bh:0003h    P ? DB FF
68B4h  ff                   FE8Bh:0004h    P ? DB FF
68B5h  ff                   FE8Bh:0005h    P ? DB FF
68B6h  ff                   FE8Bh:0006h    P ? DB FF
68B7h  ff                   FE8Bh:0007h    P ? DB FF
68B8h  ff                   FE8Bh:0008h    P ? DB FF
68B9h  ff                   FE8Bh:0009h    P ? DB FF
68BAh  ff                   FE8Bh:000Ah    P ? DB FF
68BBh  ff                   FE8Bh:000Bh    P ? DB FF
68BCh  ff                   FE8Bh:000Ch    P ? DB FF
68BDh  ff                   FE8Bh:000Dh    P ? DB FF
68BEh  ff                   FE8Bh:000Eh    P ? DB FF
68BFh  ff                   FE8Bh:000Fh    P ? DB FF
68C0h  ff                   FE8Ch:0000h    P ? DB FF
68C1h  ff                   FE8Ch:0001h    P ? DB FF
68C2h  ff                   FE8Ch:0002h    P ? DB FF
68C3h  ff                   FE8Ch:0003h    P ? DB FF
68C4h  ff                   FE8Ch:0004h    P ? DB FF
68C5h  ff                   FE8Ch:0005h    P ? DB FF
68C6h  ff                   FE8Ch:0006h    P ? DB FF
68C7h  ff                   FE8Ch:0007h    P ? DB FF
68C8h  ff                   FE8Ch:0008h    P ? DB FF
68C9h  ff                   FE8Ch:0009h    P ? DB FF
68CAh  ff                   FE8Ch:000Ah    P ? DB FF
68CBh  ff                   FE8Ch:000Bh    P ? DB FF
68CCh  ff                   FE8Ch:000Ch    P ? DB FF
68CDh  ff                   FE8Ch:000Dh    P ? DB FF
68CEh  ff                   FE8Ch:000Eh    P ? DB FF
68CFh  ff                   FE8Ch:000Fh    P ? DB FF
68D0h  ff                   FE8Dh:0000h    P ? DB FF
68D1h  ff                   FE8Dh:0001h    P ? DB FF
68D2h  ff                   FE8Dh:0002h    P ? DB FF
68D3h  ff                   FE8Dh:0003h    P ? DB FF
68D4h  ff                   FE8Dh:0004h    P ? DB FF
68D5h  ff                   FE8Dh:0005h    P ? DB FF
68D6h  ff                   FE8Dh:0006h    P ? DB FF
68D7h  ff                   FE8Dh:0007h    P ? DB FF
68D8h  ff                   FE8Dh:0008h    P ? DB FF
68D9h  ff                   FE8Dh:0009h    P ? DB FF
68DAh  ff                   FE8Dh:000Ah    P ? DB FF
68DBh  ff                   FE8Dh:000Bh    P ? DB FF
68DCh  ff                   FE8Dh:000Ch    P ? DB FF
68DDh  ff                   FE8Dh:000Dh    P ? DB FF
68DEh  ff                   FE8Dh:000Eh    P ? DB FF
68DFh  ff                   FE8Dh:000Fh    P ? DB FF
68E0h  ff                   FE8Eh:0000h    P ? DB FF
68E1h  ff                   FE8Eh:0001h    P ? DB FF
68E2h  ff                   FE8Eh:0002h    P ? DB FF
68E3h  ff                   FE8Eh:0003h    P ? DB FF
68E4h  ff                   FE8Eh:0004h    P ? DB FF
68E5h  ff                   FE8Eh:0005h    P ? DB FF
68E6h  ff                   FE8Eh:0006h    P ? DB FF
68E7h  ff                   FE8Eh:0007h    P ? DB FF
68E8h  ff                   FE8Eh:0008h    P ? DB FF
68E9h  ff                   FE8Eh:0009h    P ? DB FF
68EAh  ff                   FE8Eh:000Ah    P ? DB FF
68EBh  ff                   FE8Eh:000Bh    P ? DB FF
68ECh  ff                   FE8Eh:000Ch    P ? DB FF
68EDh  ff                   FE8Eh:000Dh    P ? DB FF
68EEh  ff                   FE8Eh:000Eh    P ? DB FF
68EFh  ff                   FE8Eh:000Fh    P ? DB FF
68F0h  ff                   FE8Fh:0000h    P ? DB FF
68F1h  ff                   FE8Fh:0001h    P ? DB FF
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

; --- [DATA] 7FE0h-7FFFh  (fysisk FFFE0h-FFFFFh, 32 B)  nået R=3 P=10  MOV=26% CTRL=0% DB=26% 1B=48% sjelden=0% FF=23% top=23% dist=40% ascii=6% memMOV=0% avgL=2.1 R=54% n=23 [statistik over 7FD0h-7FFFh] ---
7FE0h  ff b8 f8 3f ef ea 04 00 51 f9 ff ff ff ff ff ff |...?....Q.......|
7FF0h  fa ea 00 00 f8 ff 01 ff 00 00 00 00 00 60 0f 00 |.............`..|

