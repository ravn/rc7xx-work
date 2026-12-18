# Fælles include-filer — RC759 v2.1 <-> RC750 v4.3/v6.0

Dokumentations-artfakter, der identicerer og fastholder det indhold (kode +
data) som er **byte-identisk på tværs af** RC759 v2.1 og begge RC750 boot-PROMs.

## formål

RC759- og RC750-boot-PROMs deler et betydeligt fælles indhold — et
diagnostik-/test-rammeværk (snooper, 8259/Timer/DMA/RAM-test, diskfejl-
meddelelser) + fælles kode-blokke. Disse include-filer dokumenterer det fælles
indhold i assembly-syntax, med provenans (hvilken blok ligger hvor i hver PROM).

**Standalone:** filerne inkluderes *ikke* af build-oraklerne
(`uasm/bootrom.a86`, `uasm/rc750v43.a86`, `uasm/rc750v60.a86`), som forbliver
byte-eksakte og urørte. De er et parallelt dokumentations-lag, ikke en
produktionsændring.

## filer

| fil | indhold |
|---|---|
| `shared-data.inc` | 40 delte blokke fra DATA-regionen (0x0000-0x3843): strenge + binær data |
| `shared-code.inc` | 184 delte blokke fra KODE-regionen (0x3844-0x7A2C) + reset-stub-regionen |

## metode

`tools/gen_common_includes.py` bruger `tools/rom_overlap_scan.py`'s `scan()`:
maksimale byte-identiske undertekster >=16 B med Shannon-entropi-filter (H>=3.0,
fravælser 0xFF-huller o.l.). Vi beholder kun blokke der forekommer i **begge**
RC750-sammenligninger (trevejs-fælles kerne: v2.1 == v4.3 == v6.0). Hver emitérde
blok assertes byte-identisk mod alle tre PROMs under generering.

**Position-uafhængighed:** blokkene er byte-identiske på forskellige offsets, så
de kan kun indeholde relative spring + faste immediates (I/O-porte som 0xFFC0,
hardware-konstanter) — ingen PROM-relative absolute adresser (dem ville bryde
byte-identiteten). Derfor kan de deles trygt.

## kilde-PROMs

| PROM | fil | crc32 | rolle |
|---|---|---|---|
| RC759 v1-2.1 | `roms/RC759-ROM-v1-2.1_ROA956-ROA955.rom` | `3a777d56` | den rekonstruerede (bootrom.a86) |
| RC750 v4.3 | `roms/RC750_V4.3-linear_ROD398-ROD399.rom` | `731d2f46` | RC750 partner |
| RC750 v6.0 | `roms/RC750_ROM_v6.0-ROE114-ROE115.rom` | `32d220c0` | RC750 senior |

## inventar

- **Trevejs-blokke (i alle tre):** 224 blokke, 8604 byte i alt.
- **Største fordeling:** de største blokke udgør en væsentlig del af
  bytemængden; de mange små (16-31 B) er typisk korte fælles sekvenser
  (error-koder, små strenge).

### fuldt inventar (trevejs-blokke)

| # | v2.1 | v4.3 | v6.0 | længde | region | type | indhold |
|---:|---|---|---|---:|---|---|---|
| 1 | 0x006A | 0x004B | 0x004B | 46 | DATA | data | 83 3 y ] G G 0 |
| 2 | 0x216F | 0x042C | 0x042C | 77 | DATA | data | X3, 0 1 2 3 4 5 6 |
| 3 | 0x21D0 | 0x048D | 0x048D | 120 | DATA | streng |  Prom checksum error  RAM memory error  :Memory test : illeg |
| 4 | 0x220A | 0x0A1C | 0x0A1C | 17 | DATA | streng | illegal interrupt |
| 5 | 0x22B8 | 0x0595 | 0x0595 | 193 | DATA | streng | >> Snooper >> End of snooper <O> : output to port <I> : inpu |
| 6 | 0x23A4 | 0x0677 | 0x0677 | 18 | DATA | streng | , PC, Selftest, V. |
| 7 | 0x23B9 | 0x068C | 0x068C | 393 | DATA | streng |  ***  error  END , addr.: , exp.: , rec.: , lev.: , reg.:, s |
| 8 | 0x2555 | 0x0813 | 0x0813 | 39 | DATA | streng | SELECT FROM MENU : RAM size, NET, D |
| 9 | 0x258C | 0x0848 | 0x0848 | 37 | DATA | streng |  controller  KB  YES     KB  NO      |
| 10 | 0x26E7 | 0x095E | 0x095E | 121 | DATA | streng | RAM refresh test : not refreshed iAPX186 Timer test : counti |
| 11 | 0x2764 | 0x09DB | 0x09DB | 168 | DATA | streng | 8259 interrupt test :iAPX186 interrupt test : interrupt time |
| 12 | 0x2768 | 0x09F7 | 0x09F7 | 17 | DATA | streng |  interrupt test : |
| 13 | 0x2780 | 0x09DF | 0x09DF | 17 | DATA | streng |  interrupt test : |
| 14 | 0x27A5 | 0x04C7 | 0x04C7 | 17 | DATA | streng | illegal interrupt |
| 15 | 0x280C | 0x0B03 | 0x0B03 | 233 | DATA | data | LAN 82586 :No Network Controller Self Diagnostic error Trans |
| 16 | 0x28F5 | 0x0A83 | 0x0A83 | 68 | DATA | streng | PPI 8255 : port, bit error Non volatile memory : Incorrect c |
| 17 | 0x293F | 0x0AC7 | 0x0AC7 | 60 | DATA | data | Centronic Interface : control signals data signals   ` |
| 18 | 0x29A2 | 0x0CBC | 0x0CBC | 42 | DATA | streng | Display test :type <1> : to freeze picture |
| 19 | 0x29D3 | 0x0AC7 | 0x0AC7 | 60 | DATA | data | Centronic Interface : control signals data signals   ` |
| 20 | 0x2A0F | 0x0CE6 | 0x0CE6 | 110 | DATA | data | Flexible disk : Data lost  CRC error  Record not found  Seek |
| 21 | 0x2E94 | 0x0FCA | 0x0FCA | 17 | DATA | streng | CONFIGURATION OF  |
| 22 | 0x319A | 0x0DEE | 0x0DEE | 58 | DATA | streng | NON EXISTING MEDIUMINSERT DISKETTEDISKETTE NOT FORMATTED |
| 23 | 0x31D4 | 0x0ED7 | 0x0ED7 | 35 | DATA | streng |   LOADMEDIUM: SELECT LOADMEDIUM:  |
| 24 | 0x32A2 | 0x0FBC | 0x0FBC | 47 | DATA | streng |           K: CONFIGURATION OF NET PARAMETERS |
| 25 | 0x32D2 | 0x0FC8 | 0x0FC8 | 19 | DATA | streng | : CONFIGURATION OF  |
| 26 | 0x32F9 | 0x0FC8 | 0x0FC8 | 19 | DATA | streng | : CONFIGURATION OF  |
| 27 | 0x3316 | 0x0FDE | 0x0FDE | 27 | DATA | data |  PARAMETERS SELECT:  |
| 28 | 0x3383 | 0x105D | 0x1063 | 44 | DATA | streng |     error: 42    NDOS error (multisector)   |
| 29 | 0x33AD | 0x108D | 0x1093 | 33 | DATA | streng |    error: 42    openfile error   |
| 30 | 0x33CC | 0x10BC | 0x10C2 | 33 | DATA | streng |    error: 42    readfile error   |
| 31 | 0x33EB | 0x10EB | 0x10F1 | 33 | DATA | streng |    error: 42    closefile error  |
| 32 | 0x340B | 0x111B | 0x1121 | 41 | DATA | streng |   error: 41    transmission error        |
| 33 | 0x3457 | 0x1174 | 0x117A | 46 | DATA | streng |        error: 44    no connection to server   |
| 34 | 0x3483 | 0x11A7 | 0x11AD | 44 | DATA | streng |    error: 45    no NDOS-answer from server  |
| 35 | 0x34AE | 0x11D7 | 0x11DD | 36 | DATA | streng |   error: 42    NDOS error (bufsize) |
| 36 | 0x34D2 | 0x1207 | 0x120D | 57 | DATA | streng | error: 46    Ethernet controller initialization error |
| 37 | 0x3520 | 0x1284 | 0x1330 | 32 | DATA | data | A PASSWORD CCPM     |
| 38 | 0x36F3 | 0x13A3 | 0x146F | 55 | DATA | streng | > Machine identification                       KBN:  |
| 39 | 0x37DF | 0x1453 | 0x155B | 74 | DATA | streng | Configuration of Net Parameters: Y N  CCPM Select:   Type ne |
| 40 | 0x382B | 0x14A0 | 0x15A8 | 17 | DATA | streng |  press <RETURN> |
| 41 | 0x3878 | 0x1557 | 0x1657 | 40 | KODE | kode | V \ Z V |
| 42 | 0x38E3 | 0x1609 | 0x1709 | 25 | KODE | kode | X |
| 43 | 0x3919 | 0x1683 | 0x1783 | 47 | KODE | kode | CC u & = |
| 44 | 0x3985 | 0x16F8 | 0x17F8 | 17 | KODE | kode | t |
| 45 | 0x3997 | 0x170A | 0x180A | 17 | KODE | kode | s 0 7 |
| 46 | 0x3A06 | 0x178B | 0x188B | 91 | KODE | kode |   & < t C& C @ - |
| 47 | 0x3A08 | 0x1DDE | 0x1EDE | 17 | KODE | kode |   & < t C& |
| 48 | 0x3A64 | 0x17E9 | 0x18E9 | 42 | KODE | kode |  & G + /r& 0s! > F DA |
| 49 | 0x3A91 | 0x1816 | 0x1916 | 84 | KODE | kode |  & G ] _^YX U. 7 > F |
| 50 | 0x3AE8 | 0x186E | 0x196E | 59 | KODE | kode | 7 0> V 0u P r @ - |
| 51 | 0x3B35 | 0x18BB | 0x19BB | 22 | KODE | kode | } |
| 52 | 0x3B63 | 0x18D0 | 0x19D0 | 18 | KODE | kode | ar   & G |
| 53 | 0x3B7D | 0x18EA | 0x19EA | 50 | KODE | kode | ] Z[X PSQ t s 0 7 |
| 54 | 0x3B8A | 0x16F8 | 0x17F8 | 17 | KODE | kode | t |
| 55 | 0x3B9C | 0x170A | 0x180A | 16 | KODE | kode | s 0 7 |
| 56 | 0x3BB0 | 0x191D | 0x1A1D | 38 | KODE | kode | u Y[X ' d SRV + . |
| 57 | 0x3BDF | 0x194C | 0x1A4C | 28 | KODE | kode | FF u ^Z[ PSQ . |
| 58 | 0x3C12 | 0x1975 | 0x1A75 | 48 | KODE | kode | . . >2 t 2 3 < u |
| 59 | 0x3C47 | 0x19AA | 0x1AAA | 33 | KODE | kode | < u / < u / <7u / |
| 60 | 0x3CA1 | 0x1A27 | 0x1B27 | 28 | KODE | kode | C& 3 -  u < t g 2 |
| 61 | 0x3CD8 | 0x1A72 | 0x1B72 | 32 | KODE | kode | X PRP X X ' |
| 62 | 0x3D11 | 0x1AE8 | 0x1BE8 | 66 | KODE | kode | @ H + K3 & KK; s = |
| 63 | 0x3D68 | 0x1B3F | 0x1C3F | 40 | KODE | kode |   & < t & G @ .- |
| 64 | 0x3D6D | 0x7F9D | 0x7F9D | 19 | KODE | kode | & < t & G @ |
| 65 | 0x3D91 | 0x1B68 | 0x1C68 | 110 | KODE | kode | s s s U t ; u. s |
| 66 | 0x3E19 | 0x1BF0 | 0x1CF0 | 22 | KODE | kode | . '   . |
| 67 | 0x3E40 | 0x1C17 | 0x1D17 | 19 | KODE | kode | . ! . |
| 68 | 0x3E42 | 0x1FEA | 0x20EA | 17 | KODE | kode | . ! . |
| 69 | 0x3E63 | 0x1C3A | 0x1D3A | 20 | KODE | kode | . # . |
| 70 | 0x3E66 | 0x200F | 0x210F | 17 | KODE | kode | . # . |
| 71 | 0x3E87 | 0x1C5E | 0x1D5E | 20 | KODE | kode | . % . |
| 72 | 0x3E8A | 0x2034 | 0x2134 | 17 | KODE | kode | . % . |
| 73 | 0x3F76 | 0x1CED | 0x1DED | 55 | KODE | kode | 0 3 @ 3 3 P P & |
| 74 | 0x3FFF | 0x1D9D | 0x1E9D | 38 | KODE | kode | t#. X & & U & G & |
| 75 | 0x4034 | 0x1DD8 | 0x1ED8 | 48 | KODE | kode | @   & < t C& @ K |
| 76 | 0x403A | 0x178D | 0x188D | 17 | KODE | kode |   & < t C& |
| 77 | 0x408E | 0x1E7B | 0x1F7B | 27 | KODE | kode | 2 & FGG . >  t |
| 78 | 0x40CB | 0x1EA1 | 0x1FA1 | 251 | KODE | kode | O ; t ; t% ; t> = |
| 79 | 0x40E9 | 0x1EDD | 0x1FDD | 16 | KODE | kode | = u = t |
| 80 | 0x4107 | 0x1EBF | 0x1FBF | 16 | KODE | kode | = u = t |
| 81 | 0x4125 | 0x1EBF | 0x1FBF | 16 | KODE | kode | = u = t |
| 82 | 0x41C8 | 0x1F9E | 0x209E | 20 | KODE | kode | FF PRV . |
| 83 | 0x41F3 | 0x1FC9 | 0x20C9 | 22 | KODE | kode | C Y. ' . |
| 84 | 0x4212 | 0x1FE8 | 0x20E8 | 19 | KODE | kode | Y. ! . |
| 85 | 0x4214 | 0x1C19 | 0x1D19 | 17 | KODE | kode | . ! . |
| 86 | 0x4234 | 0x200A | 0x210A | 22 | KODE | kode | C Y. # . |
| 87 | 0x4239 | 0x1C3D | 0x1D3D | 17 | KODE | kode | . # . |
| 88 | 0x4259 | 0x202F | 0x212F | 22 | KODE | kode | C Y. % . |
| 89 | 0x425E | 0x1C61 | 0x1D61 | 17 | KODE | kode | . % . |
| 90 | 0x427F | 0x2055 | 0x2155 | 22 | KODE | kode | C P. X   . |
| 91 | 0x42AF | 0x2106 | 0x2206 | 32 | KODE | kode |   & < t C& @ K & |
| 92 | 0x42B1 | 0x1DDE | 0x1EDE | 17 | KODE | kode |   & < t C& |
| 93 | 0x42D0 | 0x2127 | 0x2227 | 25 | KODE | kode | u 5 @ 5 %   0 |
| 94 | 0x42EA | 0x2141 | 0x2241 | 19 | KODE | kode | 9 ^Z[X   P |
| 95 | 0x4325 | 0x2199 | 0x2299 | 84 | KODE | kode | QR t s     , t s |
| 96 | 0x438D | 0x220E | 0x230E | 149 | KODE | kode |   _^YX W . 3 @ _ W |
| 97 | 0x443D | 0x22CF | 0x23CF | 26 | KODE | kode |   & < t & G @ |
| 98 | 0x4442 | 0x7F9D | 0x7F9D | 21 | KODE | kode | & < t & G @ |
| 99 | 0x4496 | 0x2311 | 0x2411 | 50 | KODE | kode | G G G G  G$ T G G |
| 100 | 0x44CB | 0x234C | 0x244C | 21 | KODE | kode | & < t & G @ |
| 101 | 0x4539 | 0x23CE | 0x24CE | 16 | KODE | kode |   - @u |
| 102 | 0x4591 | 0x241B | 0x251B | 31 | KODE | kode | 0123456789ABCDEFSQRV |
| 103 | 0x45B6 | 0x2440 | 0x2540 | 19 | KODE | kode | <Xu Z |
| 104 | 0x4600 | 0x248B | 0x258B | 16 | KODE | kode | ^ZY[ PSQRVWU |
| 105 | 0x46FB | 0x2590 | 0x2690 | 57 | KODE | kode | X< s < s . . > F E |
| 106 | 0x46FC | 0x25AB | 0x26AB | 24 | KODE | kode | < s < s . . > F E |
| 107 | 0x4716 | 0x2591 | 0x2691 | 24 | KODE | kode | < s < s . . > F E |
| 108 | 0x473E | 0x25D3 | 0x26D3 | 25 | KODE | kode | t g t <,u |
| 109 | 0x4780 | 0x2612 | 0x2712 | 18 | KODE | kode | . d> F |
| 110 | 0x47F1 | 0x2689 | 0x2789 | 20 | KODE | kode | <0r <:s P . & |
| 111 | 0x4807 | 0x269F | 0x279F | 20 | KODE | kode | Xr ,0 s ? |
| 112 | 0x484A | 0x26E8 | 0x27E8 | 24 | KODE | kode | - <Yu <Nu " - |
| 113 | 0x48C0 | 0x2764 | 0x2864 | 34 | KODE | kode | [= r - 0 Y[X SQUV |
| 114 | 0x48E4 | 0x2788 | 0x2888 | 28 | KODE | kode | &: t C& / & N E |
| 115 | 0x491F | 0x27C9 | 0x28C9 | 16 | KODE | kode | + & |
| 116 | 0x4941 | 0x27EB | 0x28EB | 24 | KODE | kode | & < u ^Y[] PSQ >2 u |
| 117 | 0x49B3 | 0x285C | 0x295C | 16 | KODE | kode | 2 Y[X PQSRUV |
| 118 | 0x49E1 | 0x288A | 0x298A | 18 | KODE | kode | + & & O I |
| 119 | 0x4B3D | 0x29ED | 0x2AED | 19 | KODE | kode | T G |
| 120 | 0x4B90 | 0x2A48 | 0x2B48 | 18 | KODE | kode | Y[X PQR   < u |
| 121 | 0x4BB9 | 0x2A71 | 0x2B71 | 23 | KODE | kode | P& & G [ 0 |
| 122 | 0x4C02 | 0x2ABA | 0x2BBA | 36 | KODE | kode | ? 5 >5 X s 2 < u |
| 123 | 0x4C27 | 0x2ADF | 0x2BDF | 62 | KODE | kode | - @u >0 u -   ZYX PSQ |
| 124 | 0x4C7E | 0x2B36 | 0x2C36 | 28 | KODE | kode | P P 3 _YX - P - |
| 125 | 0x4CDB | 0x2B99 | 0x2C99 | 23 | KODE | kode | @u - t |
| 126 | 0x4CF6 | 0x2BB4 | 0x2CB4 | 17 | KODE | kode | + & & O |
| 127 | 0x4D1F | 0x2BF5 | 0x2CF5 | 19 | KODE | kode | - @t < P |
| 128 | 0x4D33 | 0x2C09 | 0x2D09 | 258 | KODE | kode | - u d Q ; u @ Y |
| 129 | 0x4DD0 | 0x2CD9 | 0x2DD9 | 20 | KODE | kode | ` b ' f |
| 130 | 0x4E03 | 0x2CA6 | 0x2DA6 | 20 | KODE | kode | ` b ' f |
| 131 | 0x4E16 | 0x1607 | 0x1707 | 27 | KODE | kode | X |
| 132 | 0x4E36 | 0x2D0C | 0x2E0C | 164 | KODE | kode | PSQR % $ % % D % ZY[X |
| 133 | 0x4E4C | 0x2D6B | 0x2E6B | 18 | KODE | kode | % |
| 134 | 0x4E4E | 0x2D3A | 0x2E3A | 16 | KODE | kode | % |
| 135 | 0x4E5F | 0x2D81 | 0x2E81 | 30 | KODE | kode | % |
| 136 | 0x4E64 | 0x2D24 | 0x2E24 | 16 | KODE | kode | % |
| 137 | 0x4E95 | 0x2D22 | 0x2E22 | 18 | KODE | kode | % |
| 138 | 0x4E97 | 0x2D3A | 0x2E3A | 16 | KODE | kode | % |
| 139 | 0x4EAB | 0x2D35 | 0x2E35 | 30 | KODE | kode | % |
| 140 | 0x4EB0 | 0x2D24 | 0x2E24 | 16 | KODE | kode | % |
| 141 | 0x4EEE | 0x2DC4 | 0x2EC4 | 55 | KODE | kode | = u = t - u   ! |
| 142 | 0x4F26 | 0x2DFC | 0x2EFC | 21 | KODE | kode | < t   D |
| 143 | 0x4F52 | 0x2E28 | 0x2F28 | 84 | KODE | kode | - u 9 = u   =$ t |
| 144 | 0x4FA8 | 0x2E7E | 0x2F7E | 30 | KODE | kode | L ( P |
| 145 | 0x4FD0 | 0x2EA6 | 0x2FA6 | 54 | KODE | kode | - u 9 = u   = t |
| 146 | 0x500E | 0x2EE4 | 0x2FE4 | 16 | KODE | kode | < t   % |
| 147 | 0x5026 | 0x3025 | 0x3125 | 62 | KODE | kode | ` xd d >xd t p G t |
| 148 | 0x5066 | 0x3065 | 0x3165 | 72 | KODE | kode | a X xd >xd t   ' G |
| 149 | 0x50BE | 0x30C0 | 0x31C0 | 67 | KODE | kode | 0 G G . P G X G |
| 150 | 0x5102 | 0x3104 | 0x3204 | 20 | KODE | kode | . . d |
| 151 | 0x5128 | 0x312A | 0x322A | 21 | KODE | kode | P $ |
| 152 | 0x514D | 0x314F | 0x324F | 16 | KODE | kode | < u d |
| 153 | 0x515F | 0x3161 | 0x3261 | 22 | KODE | kode | d G |
| 154 | 0x5161 | 0x3216 | 0x3316 | 17 | KODE | kode | d G |
| 155 | 0x5176 | 0x3178 | 0x3278 | 38 | KODE | kode | < u d G G d G |
| 156 | 0x519D | 0x319F | 0x329F | 25 | KODE | kode | < u d  u d |
| 157 | 0x51B7 | 0x31B9 | 0x32B9 | 16 | KODE | kode | < u d |
| 158 | 0x51C9 | 0x31CB | 0x32CB | 35 | KODE | kode | r u d G R d G |
| 159 | 0x5212 | 0x3214 | 0x3314 | 22 | KODE | kode | d G |
| 160 | 0x5214 | 0x3163 | 0x3263 | 17 | KODE | kode | d G |
| 161 | 0x5229 | 0x322B | 0x332B | 35 | KODE | kode | < t) d  t[ Ld  td $ |
| 162 | 0x524E | 0x3250 | 0x3350 | 27 | KODE | kode | < t   & d G |
| 163 | 0x526B | 0x326D | 0x336D | 78 | KODE | kode | >  u   X - u   $ |
| 164 | 0x52F9 | 0x2F31 | 0x3031 | 33 | KODE | kode | X 0 - u   # % |
| 165 | 0x531D | 0x2F72 | 0x3072 | 37 | KODE | kode | t - u   % - u ` |
| 166 | 0x5351 | 0x2FA6 | 0x30A6 | 120 | KODE | kode | C $`&: uAC P 5 : uB u |
| 167 | 0x548E | 0x35A6 | 0x36A6 | 22 | KODE | kode | >3 1t - P% - |
| 168 | 0x550A | 0x35FE | 0x36FE | 27 | KODE | kode |   CC, Q |
| 169 | 0x552F | 0x3629 | 0x3729 | 45 | KODE | kode | @ 2   Q Q 0 & G |
| 170 | 0x5562 | 0x365C | 0x375C | 22 | KODE | kode | @ 0 3 |
| 171 | 0x55AF | 0x36A6 | 0x37A6 | 25 | KODE | kode | CC X - |
| 172 | 0x5639 | 0x2FC2 | 0x30C2 | 25 | KODE | kode | u s 5 : u |
| 173 | 0x56BD | 0x36E3 | 0x37E3 | 19 | KODE | kode | G F ^ZY[X SQR |
| 174 | 0x56F8 | 0x371E | 0x381E | 26 | KODE | kode | & k |
| 175 | 0x5785 | 0x375F | 0x385F | 17 | KODE | kode | H > : tBQP |
| 176 | 0x57DC | 0x37B6 | 0x38B6 | 38 | KODE | kode | & C& C& C H > : t |
| 177 | 0x582E | 0x3805 | 0x3905 | 16 | KODE | kode | > u   |
| 178 | 0x583F | 0x3816 | 0x3916 | 25 | KODE | kode | t t   t   t |
| 179 | 0x59E8 | 0x2A71 | 0x2B71 | 18 | KODE | kode | P& & G [ |
| 180 | 0x5F5B | 0x39C3 | 0x3AC3 | 17 | KODE | kode |  |
| 181 | 0x60FD | 0x3AB8 | 0x3BB8 | 18 | KODE | kode | . & >] t 0 |
| 182 | 0x6148 | 0x3B01 | 0x3C01 | 16 | KODE | kode | .s . |
| 183 | 0x618E | 0x3B5F | 0x3C5F | 18 | KODE | kode | u . & 5 ; |
| 184 | 0x637F | 0x3E2D | 0x3F2D | 17 | KODE | kode | E f E E |
| 185 | 0x6509 | 0x3F91 | 0x4096 | 66 | KODE | kode | Y 8 0 & 0 $ 2 & |
| 186 | 0x6527 | 0x40BC | 0x41C1 | 20 | KODE | kode | $ 2 |
| 187 | 0x65B1 | 0x4043 | 0x4148 | 21 | KODE | kode |  |
| 188 | 0x6625 | 0x40B7 | 0x41BC | 33 | KODE | kode | $ 2 E M |
| 189 | 0x662A | 0x3FAF | 0x40B4 | 20 | KODE | kode | $ 2 |
| 190 | 0x6696 | 0x4246 | 0x4376 | 18 | KODE | kode |   " a |
| 191 | 0x6708 | 0x4128 | 0x4258 | 18 | KODE | kode |   " a |
| 192 | 0x69C9 | 0x459F | 0x46DB | 23 | KODE | kode | . & >5 } ` |
| 193 | 0x6A13 | 0x45F3 | 0x472F | 17 | KODE | kode | . & 5 a |
| 194 | 0x7127 | 0x54BC | 0x562A | 27 | KODE | kode | F ^& c < t t D |
| 195 | 0x71D7 | 0x5643 | 0x57BF | 47 | KODE | kode | & u & m P 3 & 6z |
| 196 | 0x7263 | 0x56B3 | 0x5870 | 17 | KODE | kode | : Zu RQ |
| 197 | 0x727B | 0x56CB | 0x5888 | 35 | KODE | kode | Q YZ t QP XYr RQ |
| 198 | 0x72AE | 0x56FE | 0x58BB | 17 | KODE | kode | M YZ t P |
| 199 | 0x72C0 | 0x5710 | 0x58CD | 20 | KODE | kode | Xu t QR |
| 200 | 0x72D5 | 0x5725 | 0x58E2 | 17 | KODE | kode | t |
| 201 | 0x72E7 | 0x5737 | 0x58F4 | 36 | KODE | kode | P XZY QR |
| 202 | 0x731E | 0x576E | 0x592B | 22 | KODE | kode | 3 ZY |
| 203 | 0x7349 | 0x5AC8 | 0x5C85 | 17 | KODE | kode | & j & m |
| 204 | 0x7369 | 0x5AE8 | 0x5CA5 | 36 | KODE | kode | @& o   & s & k t |
| 205 | 0x738E | 0x5B0D | 0x5CCA | 26 | KODE | kode | & y & z 3 & 6k & |
| 206 | 0x73E0 | 0x5B94 | 0x5D51 | 19 | KODE | kode | Y $ |
| 207 | 0x73E2 | 0x3FAF | 0x40B4 | 16 | KODE | kode | $ |
| 208 | 0x73F8 | 0x5BAC | 0x5D69 | 39 | KODE | kode | RQP X 2 $ YZ |
| 209 | 0x7426 | 0x5BDA | 0x5D97 | 25 | KODE | kode | " |
| 210 | 0x746D | 0x5C21 | 0x5DDE | 19 | KODE | kode | YCF 3 & >] u |
| 211 | 0x753E | 0x5CD7 | 0x5E94 | 21 | KODE | kode | u < u ^X ^X PQ 0 |
| 212 | 0x7614 | 0x5DAC | 0x63BE | 19 | KODE | kode |   u t X X |
| 213 | 0x770B | 0x5E9E | 0x64B0 | 16 | KODE | kode | & = t9 W |
| 214 | 0x7770 | 0x5EF9 | 0x650B | 16 | KODE | kode | &8E;t <& = u |
| 215 | 0x77F0 | 0x5F84 | 0x6596 | 16 | KODE | kode | 2 2 X u |
| 216 | 0x7873 | 0x5FCF | 0x65E1 | 18 | KODE | kode | d& 2 X u |
| 217 | 0x789C | 0x6019 | 0x662B | 22 | KODE | kode | d& 2 X u |
| 218 | 0x78CC | 0x6049 | 0x665B | 16 | KODE | kode | d& 2 V &"E |
| 219 | 0x792E | 0x60AB | 0x66D5 | 17 | KODE | kode | d& 2   < u |
| 220 | 0x7947 | 0x60C4 | 0x66EE | 21 | KODE | kode | X u _ V 2 < t ` |
| 221 | 0x795E | 0x60DB | 0x6705 | 16 | KODE | kode | aF ^X u _ V / |
| 222 | 0x798E | 0x610B | 0x6735 | 28 | KODE | kode | d _ u ^_  F & };Nt |
| 223 | 0x7F95 | 0x7F9D | 0x7F9D | 32 | RES | kode | & < t & G @ X E |
| 224 | 0x7FB5 | 0x7FC2 | 0x7FC2 | 38 | RES | kode | 8 : ? |


## verifikation

Generatoren verificer'er byte-identitet mod alle tre PROMs under kørsel (asserts). For håndverifikation:

```bash
python3 tools/gen_common_includes.py   # regenerér + verificér (asserts)
```

Hver `shared_data_XXXX:` / `shared_code_XXXX:`-label i .inc-filerne svarer til
v2.1-offset 0xXXXX; provenans-kommentaren over hver blok angiver de matchende
v4.3/v6.0-offsets.

## regenerering

```bash
python3 tools/gen_common_includes.py
```

Skriver `shared-data.inc`, `shared-code.inc` og dette README. Filernes
indholdsord er deterministiske (kørt kørsel -> identisk output).
