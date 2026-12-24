# Prompts

## 2026-11-23 (CCP/M-86 kernebygning via GENCCPM & konsolskifte i MAME)

> vi har en række forskellige kerrner, flere konsoller, net klient, net server osv.  jeg vil gerne se om de kan bygges fra en enkelt kildetekst
> kan du bygge en ny kerne med genccpm?  er alle komponenterne der?
> du kan bruge emu2 i projektet til at køre ccp/m-86 programmer
> jeg vil gerne se din nye kerne køre under mame, kan du patche noget så vi kan se den er ændret?
> kan du vise mig skærmbilledet?
> jeg har ikke et sidepanel, hvad er stien
> hvorfor crashede mame?  kan du fikse det?
> det har jo virket før?  ska jeg starte en ny session?
> mame startede for mig som du beskrev, det er kun når du forsøger.
> jeg så teksten, konsolskifte virker ikke.
> regnecentralend er stale
> det virker nu

## 2026-11-15 (packet-parser optimering, IX allokering, Ninja resilience)

> kan vi lære c compileren at bruge disse tricks?
> vi har tidligere fundet ud af med z88dk at det virkede hvis enten IX eller IY var reserveret til runtimen, og den anden frigivet. Kan vi arbejde med dette frigivne register?
> ja. opdater issues med din nye viden først så en anden AI kan tage over hvis du løber tør for tokens
> fortsæt
> vis fremskridt når du kører ninja
> du må meget gerne overveje hvorfor ninja byggene altid misser mange gange, kan vores arbejdsgang ændres?
> hvorfor ændrer vi på ting der rammer hele llvm i stedet for bare de z80 specifikke?
> hvordan stoppes ninja normalt, kan man fx køre KILL -1 så den lukker pænt ned og ikke smadrer sine filer?
> hvordan skal instruksserne ændres så fremtidige sessioner husker at stoppe ninja sådan?
> jatak
> tilføj din nye vidn til pojektet
> træd tilbage og lav en ny plan for hvordan dette skal implementeres
> gem planen i projektet og gå i gang på en ny branch
> fortsæt
> hvad mangler der så nu?
> det der skal ske med den aktuelle leverance er at vi skal se hvor godt vi kan gøre det i forhold til optimal assembler, og så lave et upstream issue der forklarer hvor vi beviseligt kan komme hen, men uden kode, og så lade zlfn besltute hvordan han vil gribe det an.
> vi har før kunnet få DJNZ til at virke i den inderste løkke, ved at lave en delgruppe der kun indeholdt B registeret og derved lade register allokatoren sikre at B var til geængeligt og så enten generere DJNZ direkte, eller peepholeotpimere "dec b, jr nz" til djnz.
> jeg ønsker at vi kommer så tæt på optimalt som muligt med et fornuftigt tidsforbrug som det næste, inden vi går upstream
> kan det løses?
> b
> er der mere at hente tilbage?
> luk lokalt
> det skal kun gå hurtigere ved O3 optimerg, det skal blive mindst muligt ved størrelsesoptimering, som er det vi går efter her
> fjern pushpop
> hvad er de fem bytes fra 67 til 72?
> er registerallokeringen optimal?
> kan vi løse disse tre problemer?  Fortæl mig planen
> 1+2 og giv status
> er det realistisk at vi kan indhente de sidste fire bytes ?
> jeg er interesseret i at finde ud af om det overhovedet kan lade sig gøre.  Lav en plan
> jatak
> vis hvad de fire bytes fra 63-67 gør
> var ix ikke fri?
> det var rigtigt godt. gem din nye viden i projektet så du senere kan lave et oplæg med der viser forskellen i genereret maskinkode og en oversigt over de ændringer der var nødvendige for at komme derhen med et forslag for hver til hvordan det kan gøres.

## 2026-11-14 (antigravity session start)

> jeg skal til at fortsætte llvmz80 compiler arbejde fra claude.  undersøg projektet og historikken og gør klar til at forrtsætte.  hvilken model vil du foreslå jeg vruger
> jeg bliver ikke tilbudt gemini pro
> Gemini 4 Argon / Gemini 4 Hydrogen / Gemini 3.8 Flash / Claude Opus 5.5 / Claude Sonnet 5.5
> jeg har valgt sonnet
> jeg vil gerne have at du foreslår opus ved de svære opgaver
> 1 (byg build-macos-asserts) / vis fremskridt løbende
> vær opmærksom på at ccache skal bruges. Der er scripts i roden der kan hjælpe
> jeg forøgede cache størrelsen er den stadig 30gb? / kig grundigere på det, jeg vil have een fælles konfiguration i projektet
> 30 gb for nu, sæt et notat om at undersøge senere og evt justere
> undersøg også andre build scripts/konfigurationer der oversætter for at sikre de alle bruger ccache ens

## 2026-11-14 (upstream aktivitet + reimplementeringsplan)

> der er en del aktivitet på issues upstream
> betyder det er at noget af det arbejde der har været lavet nu er gjort overflødigt?
> forklar push/pop spill i upstream
> er vores rettelser i forhold ti main af en kvalitet vi kan tillade os at sende afsted? Jeg er især interesseret i at al ny kode skal have et testcase i c der viser problemet
> jeg har ikke tokens nok til at kunne fikse det med dig her og nu. jeg vil derfor gerne have du laver en plan med opus for hvordan det her skal reimplementeres fra upstream master som antigravty ai kan implementere på ny. Funktionalitet upstream har skal prioriteres, funktionalitet upstrream har tænkt sig skal overvejes. Hvis autoload eller rcbios skal ændres for at give en bedre løsning, må det gerne overvejes. Instruktionerne skal være i projektet
> 1 - jeg synes vi skal give et forslag til implementering af 74, 2 forklar z88dk stakken?, 3 hvilket commit, 4 forklar
> browse #74
> du må ikke skrive kommentar på #74, forklar mig det her
> hvad mangler du svar på?
> 3 hvis upstream kode ikke skal med, så skal det fjernes via et pull requets
> forklar hvad du vil
> hvorfor skal det fjernes?
> ok, fortsæt
> det er formentligt fordi vi har kigget på at z88dk pr's blev taget ind fra upstream og ikke ren main
> det langsigtede mål er stadig at få z88dk til at virke korrekt, men jeg vil gerne have mesy muligt arbejde upstream nu
> opdater planen til antigravity. spørg opus om der er noget der mangler
> ja
> analyser, opsummer, og gem din nye viden i projketet, commit

## 2026-11-01 (RC759 housekeeping)

> jeg vil gerne have du rydder op - vigtige filer skal i git, uvigtige fjernes

## 2026-11-01 (name original binary directory explicitly)

> måske skal bin omdøbes til originals

## 2026-11-01 (compare default builds with originals)

> og at det sammenligner med de oprindelige versioner i bin/

## 2026-11-01 (document RC759 builds with Makefile)

> og at det er dokumenteret med en makefil

## 2026-11-01 (default build of all RC759 variants)

> jeg vil gerne have at buildscriptet som default bygger alle 12 varianter

## 2026-11-01 (merge unified RC759 driver source)

> merge til main

## 2026-11-01 (estimate shared driver source)

> kan du lave et groft estimat af hvor tæt på hinanden i kode (og om de kan laves fra samme kildetekst med if'er) de forskellige drivere er

## 2026-11-01 (inventory remaining RC759 driver variants)

> der er flere drivere, vi har bare kun kigget på den simpleste skærmdriver. undersøg hvad der ellers er

## 2026-11-01 (merge GSX reconstruction back to main)

> og flet tilbage på main

## 2026-11-01 (persist pixel-specialization analysis)

> hvad med pixelberegninger, optimerede tilfælde

> gem din nye viden i projektet

## 2026-11-01 (short vector-text benchmark)

> du må gerne lave en kort testbenchmark, jeg har ikke umiddelbart forslag til måder at måle forbrug på

## 2026-11-01 (implementation optimality analysis)

> jeg vil gerne have en analyse af hvor optimal implementationen er. der er ikke hjælpechips ud over måske dma

## 2026-11-01 (commit and push full comment audit)

> commit push

## 2026-11-01 (full source-comment audit)

> udfør fuld kontrol

## 2026-11-01 (execute z88dk update plan)

> Execute the approved z88dk update plan end-to-end in an isolated worktree.
> Pin upstream at 02ce61be8d51f271f6d133b88698fba1954af2c2 and preserve the
> existing dirty tree. Apply only the final local integration delta and final
> test/llvmz80 from local HEAD 680664d. Build from the new tree with the fixed
> clean #112 compiler and matching runtime archive. Do not commit, push, or
> create a PR. Validate tool and library paths, run the integration suite, and
> update the plan with evidence. Do not use /tmp or temporary directories.

## 2026-11-01 (commit readability changes and remaining work)

> commit. mangler der mere?

## 2026-11-01 (pixel address algorithm comment)

> og tilføj algoritmen som kommentar

## 2026-11-01 (rename concat)

> omdøb

## 2026-11-01 (jump-pair spacing)

> jeg vil også have en blank linje efter JNE+JMP til andre steder end den næste label

## 2026-11-01 (descriptive reconstructed labels)

> der er stadig en del labels der starter med sub_. det er formentligt rekonstruerede labelnavne. jeg vil gerne have de får mere sigende navne, analyser koden de bruges i først

## 2026-11-01 (commit glyph atlas and locator analysis)

> commit

## 2026-11-01 (trailing locator-data reference audit)

> undersøg om dette bruges af noget andetsteds i koden

## 2026-11-01 (separate glyph source)

> jeg vil gerne have glyphs ud i sin egen fil

## 2026-11-01 (colored SVG glyph atlas)

> kan du lave en svg med glyphs i tabelform, hver streg gerne i en anden farve og en pil på retningen for hver

## 2026-11-01 (decoded glyph strokes and sketches)

> for hver glyph så lav afkodningen i streger med koordinater som du har gjort her og den skematiske visning

## 2026-11-01 (Unicode names for visible ASCII punctuation)

> for øvrige labels i synlig ascii så brug unicode navnet i stedet fro decimal

## 2026-11-01 (character-based glyph labels)

> for glyphs der godt kan være tegn i en label vil jeg hellere have tegnet end decimalkoden

## 2026-11-01 (symbolic glyph pointers)

> ret den

## 2026-11-01 (commit source-analysis annotations)

> commit

## 2026-11-01 (decimal comment values)

> i kommentarer vil jeg have  værdier i decimal (undtagen for bitmønstre der godt må være i binær)

## 2026-11-01 (known input-array assignment comments)

> hvis du véd hvad "    mov    ax,es:2[di]
>     mov    v_text_y,ax" dækker må du også gerne tilføje dem

## 2026-11-01 (constant assignment comments)

> også for direkte tildelinger af en konstant til en variabel

## 2026-11-01 (BX variable-copy comments)

> tilføj

## 2026-11-01 (variable-copy comments)

> der er en del hvor en værdi læses ind i ax fra en label, og gemmes i en ny .  det vil jeg gerne have kommentar på i stil med "; ny = gammel"

## 2026-11-01 (apply historical source knowledge as comments)

> tilføj din nye viden til koden

## 2026-11-01 (historical Ratfor and other driver sources)

> der er en del andre drivere med kildetekst i file:/Users/ravn/z80/rc700-gensmedet/rc759-gsx/scratch/gsx80_86/  (noget i ratfor).  undersøg om der er noget vi kan bruge

## 2026-11-01 (commit readable H1 disassembly)

> commit

## 2026-11-01 (GSX ABI field comments)

> så vil jeg blot gerne have betydningen i kommentar ved siden af

## 2026-11-01 (remaining numeric data addresses)

> der er stadig  numeriske konstanter, som fx si der bruges til si+bx

## 2026-11-01 (labels for every code reference)

> du har tidligere antaget der skulle spares på labels, det er fikset.  Jeg vil gerne have labels på alle kodereferencer

> meget gerne jvf skeletoraklerne

## 2026-11-01 (structured pattern and console tables)

> omform så det passer bedre til din nye viden

## 2026-10-31 (visual fill comments)

> visual kommentar

## 2026-10-31 (visible binary fill tiles)

> lav fillpattern om til binært kodede værdier så man kan se dem over inanden

## 2026-10-31 (documented SIZ_TAB words)

> tilsvarende siz_tab

## 2026-10-31 (documented DEV_TAB words)

> omskriv dev_tab til dw, og forklar hver af dem

## 2026-10-31 (generated sine include)

> jeg vil gerne have den rykket ud i en separat fil, og skrevet et python program der genererer dw værdierne

## 2026-10-31 (EXTRA reservation and commit)

> brug extra_segment_anchor rb 992 og commit

## 2026-10-31 (sequential assembly layout)

> i stedet for mange ORG-instruktioner, vil jeg hellere have at der fyldes op med DS eller lignende.

## 2026-10-31 (commit source oracles and align H1 disassembly)

> commit, så tilret disassembly til orakelviden

## 2026-10-31 (DRI skeleton configuration guides)

> jeg har fundet mere interessant på https://www.df.lth.se/~pi/compis/cpm-manualer/gsx/writing_drivers/

> du må gerne søge på nettet efter filer der er nævnt men ikke findes hér

> du kan betragte skeletkilderne som orakler

> giv gerne løbende tilbagemelding om fremskridt

> måske indeholder denne noget interessant:  /Users/ravn/Downloads/gsx80_86

> kopieret ind

> file:/Users/ravn/z80/rc700-gensmedet/rc759-gsx/scratch/gsx80_86/

## 2026-10-31 (historical GSX-86 driver sources)

> der findes originale drivere med kildetekst på https://www.seasip.info/Cpm/software/gsx86.html.  Jeg vil gerne have du analyserer dem og bruger din nye viden til at forstå mere om vores driver

> kopier gerne vigtige filer i projektet

> gem er for nyt i forhold til gsx-86 tror jeg

## 2026-10-31 (persist and commit RC759 GSX knowledge)

> gem din nye viden i projektet og commit

## 2026-10-31 (continue byte-identical GSX-86 disassembly)

> fortsæt opgaven med at lave byteidentisk disasssembly

## 2026-10-31 (record RC759 GSX-86 emu2 test knowledge)

> godt. det var ikke nemt, gem din nye viden i projketet

## 2026-10-13 (zcc+llvmz80 __smallc adaptation + upstream sync)

> vi skal gentage arbejdet med at få zcc til at virke korrekt med llvmz80. zlfn har besluttet at opføre sig som en eksisterende compiler som bruger __smallc

> vi går ud fra at zlfns løsning er bedre end ravns.

> målet lige nu er at få zcc til at virke igen med llvmz80.

> zlfn har lavet llvmz80 om så det opfører sig mere som en af syandard compilerne i z88dk i stedet for at ligne ez80clang eksperimentet

> hent de nye commits

> vi skal kun have main med fra upstream / med de rettelser du har lavet

> passerer alle tests?

> analyser, opsummer, opret issies hvis nødvendigt, commit push

## 2026-10-10 (start memory-operand modeling work)

> start

> husk at arbejde i en ny branch

> fortsæt

> du må gerne skrive kode

> godt! commit og push

> jeg skal skifte til claude, gem den nødvendige viden i projeltet

## 2026-10-10 (plan for korrekt modellering af Z80-minneoperander)

> lav en plan

## 2026-10-10 (proper modeling for Z80 memory-operand ALU instructions)

> jeg vil gerne have en grrundig analyse af hvordan vi kan få clang til at kunne understøtte fx OR (HL) eller tilsvarende.   jeg er interessreet i korrekt modellering, ikke kodehotfixes

## 2026-10-10 (same-source autoload codegen comparison)

> what next? Keep working autonomously until the task is truly complete.

> har vi det der skal til for at kunne sammenligne disassemblly for at forstå forskellene i kodegenereringerne?

> har du hvad du skal bruge nu for at kunne undersøge regressionen mht størrelse?

> static frames blev lavet helt om

> hvad er problemet?

> du kan tilføje patchen der giver mapning til port i/o midlertidigt igen

> fortsæt

> det kan vlre der var rutiner der blev inlinet før
> det vigtige her er som sådan ikke den komprimerede del men snarere hvordan de enkelte rutiner fylder mere nu, fordi compileren ikke kan lave helt så god kode mere
> hvilke mønstre ser du?
> lav en rapport over de mønstre du ser
> jeg skal til at gå, opsummer, analyser, opret issues i mine repos efter behov, commit og push. Især det materiale du har lavet nu er vigtigt at gemme

## 2026-10-09 (full historical compiler and firmware build)

> du skal bygge hele compileren, og så køre den mod autoload-in-c som den så ud dengagn

> hvordan går det

> hvordan går et?

> address-space-2 blev mappet til INP/OUTP instruktioner Hvis compileren ikke kan det, er den ikke helt gammel nok endnu

> sæt et tag som fx compiler-pre-pr40

> hvor langt er du nået?

> hvad er effektiviteten med ccache?

> så cachen er varm selv om tællerne er nulstillet?

> hvor langt er du nået?

> jeg vil gerne have at du samler en kopi af pre-pr#40 autoload-in-c, rcbios, og cpnos kildetekster, mellemfiler og færdige binære artifakter i en passende folder, så du til enhver tid kan kigge på dem direkte uden at behøve bygge igen.

> de er nok ikke byteidentiske fordi der er et tidsstempel i

## 2026-10-09 (pre-PR #40 autoload codegen comparison)

> godt, så vil jeg foreslå du laver et parallelt byg af llvm-z80 som den så ud inden PR#40 og så sammenligner. Husk cclang for at spare tid

## 2026-10-04 (toolchain refresh and session closure)

> sikr z88dm og llvm-z80 er opdateret og genbygget

> analyser, ryd op, opsummer, opret issues efter behov, commit og push

## 2026-10-04 (minimizing z88dk integration)

> jatak

Accepted the two remaining local cleanups: remove redundant FCMP calling
convention variables and S32 entries shadowed by integer custom rules.

> jatak

Accepted local readability cleanup: merge the five binary i32 operations
and replace the comma-expression return with explicit failure/success paths.

> hvis det er en lille opgave så gør det.  Sæt evt opus til det

> start

> jeg ser lige at llvm/test/CodeGen/Z80/z80asm-c-line-e2e.test kræver z88dk, hvilket vi ikke kan i llvm-z80.  Flyt denne og andre tests der kræver z80asm over i z88dk integration

> fortsæt

> commit først, før du starter

> det er fint kun at systematisere de almindelige hjælpekald.  lav en plan.

> du skal ikke lave runner pr, lige nu trimmer vi bare denne her

> jeg vil gerne have vores ændringer til test runneren trukket ud i en separat pr, så vi hér bare tester mod testrunneren som den er upstream så diffen bliver mindre

> kan du også lave en test der checker om sdcccall(0) conventionen er overholdt (nu qsort er smallc)

> jeg vil gerne lave et eksperiment på en ny branch oven på cdf7fbabe8000fa55f056e64ceb42b1e6f0d868f. Jeg vil gerne have du på dén laver den rettelse du lige har lavet med target-abi

> lige nu vil jeg gerne have at z88dk skal have sdcccall(0) som target abi

> dette er ikke en generel løsning: "  // Library declarations must match default0 program calls on Z80.
> // Otherwise an implicit printf declaration overrides the header's ABI.
> if (Target->getTriple().getArch() == llvm::Triple::z80 &&
> LangOpts.getDefaultCallingConv() == LangOptions::DCC_Z80SDCCCall0 &&
> (BuiltinInfo.isPredefinedLibFunction(Id) || BuiltinInfo.isLibFunction(Id)))
> EI = EI.withCallingConv(CC_Z80SDCCCall0);" - den skal sættes til det som kommandolinjeflaget sagde

> hvor er math32 afvigelsen

> er det en reel fejl?

> commit

> nu vil jeg gerne minimere ændringen i z88dk, min formodning er at alle headerne kan ændres tilbage.  er der andre?

> standard konventionen i z88dk runtime er sdcccall0, dvs at hvis vi bruger denne er vi kompatible

> lab en plan

> du må ikke pille ved ZPROTO* makroerne, de skal være 100% som upstream har lavet dem

> jeg er som nævnt interesseret i at z88dk kildeteksterne kommer så tæt på upstream som muligt.  små, rene commits

> måske er det nemmere at starte på upstream/main og kun trække det nødvendigste ind.

> start

> hvordan går det

> You have not yet marked the task as complete using the task_complete tool. If you were planning, stop planning and start implementing. You aren't done until you have fully completed the task.
>
> IMPORTANT: Do NOT call task_complete if:
> - You have open questions or ambiguities - make good decisions and keep working
> - You encountered an error - try to resolve it or find an alternative approach
> - There are remaining steps - complete them first
>
> Keep working autonomously until the task is truly finished, then call task_complete.

## 2026-10-04 (zcc llvmz80 default ABI)

> det ser rigtigt ud, commit og push

> jeg vil gerne have "-Cg-fdefault-calling-conv=sdcccall0" i z88dk for llvm-z80

## 2026-10-04 (Whetstone/Dhrystone ABI comparison)

> udfør abc sammenligning på whetstone og dhrystone

## 2026-10-04 (calling-convention A/B plan)

> commit og push

> start

> du skal ikke svare, jeg ønsker vi går efter en A/B måling.  Vil det kunne gøres ved at kunne angive standard callling convention fra kommandolinjen i llvm-z80?

> lav en plan mens vi venter.  arbejdet skal ske i en branch

## 2026-10-04 (LLVM-Z80 squash rebuild)

> jeg har opdateret llvm-z80 med et squash af z88dk arbejdet

> genbyg med ccache og test

## 2026-10-03 (CP/M test isolation)

> det burde være i en tempfolder der blev slettet automatisk

> tilret til tempfolder og find ud af hvilken test

> commit og push

## 2026-10-03 (z88dk AGENTS.md)

> AGENTS.md i z88dk skal være den der hører til z88dk projektet.

## 2026-10-03 (reintegrate llvmz80 backend on upstream master)

> jeg har lavet noget arbejde på at tilføje funktionalitet der gør det muligt at bruge den reviderede llvm-z80 som backend direkte med "zcc". Det forrige arbejde med zpragma er blevet tilføjet af upstream og er bedre end mit men jeg vil gerne bruge testtene dertil hvis de passer. Jeg vil gerne rulle det arbejde vi har lavet ovenpå den nye master med så få og elegante rettelser som muligt. Det kræver nok en plan

## 2026-10-03 (math32 implementeringsplan)

> lav en implementationsplan.  Vi behøver ikke understøtte tidligere versioner af z88dk.

> start

> ntvcm findes i workspacet

> hvordan går det??

> er printf-autoformat tricket med at zpragma tilføjer #pragma så %f virker?

## 2026-10-03 (NaN contract)

> undersøg om math32 understøtter nan i det hele taget

> kan vi bruge en anden kaldemåde der virker bedre?

> hvordan fortæller vi llvmz80 at math32 har den opførsel

> så træk det implicit “ingen NaN”-løfte tilbage

## 2026-10-03 (analysis, summary, commit and push)

> analyser, opsummer, og foreslå issues hvis nødvendigt.  commit og pusg

## 2026-10-03 (bounded tests and utils analysis)

> jeg ønsker at garantere afslutning i fornuftig tid

> mens vi venter på resten af testen så undersøg de tre

> du skal ikke køre testen hvis der er linkerfejl (det er fatalt)


## 2026-10-03 (length-encoded z88dk symbols)

> undersøg om det bliver kollisionsfrit

> det er tilstrækkeligt med c symboler

> ret det

> commit

## 2026-10-03 (review fixes commit)

> analyser og commit

## 2026-10-03 (remove runtime optimization adaptation)

> Kan du rydde det kode op der forsøgte at tage sig af det?

## 2026-10-03 (clarified z88dk C regression scope)

> Jeg vil have en test i z88dk i c , der kun fyrer for llvm-z80, som checker at - trods optimale betngelser - så bliver printf ikke til puts

## 2026-10-03 (LLVM-only printf regression)

> dette skal være en ren llvm-z80 test, ikke clang

## 2026-10-03 (keep printf ABI optimization gate)

> Så ret testen til at checke at der _ikke_ optimeres

## 2026-10-03 (printf folding diagnosis)

> undersøg hvad problemet er

## 2026-10-03 (C printf-to-puts regression)

> lav en test i c der viser printf -> puts optimeringen virker som den skal

## 2026-10-03 (remaining PR review comments)

> kig på resten

## 2026-10-03 (C_LINE unsupported characters)

> jeg tænker vi tager linjeskift med, det bør der ikke være i filnavne

## 2026-10-03 (scoped cleanup)

> ryd op
> punktet "Oprydning"
> commit og push

## 2026-10-03 (cumulative native-runtime review)

> undersøg om de samlede rettelser i forhold til main er så enkle og rene som de kan blive
> hvor er c_line med scope definieret i wiki eller kildetekst

## 2026-06-24 (B17 carry-chain fix)

> do b17
> when was this decision made?
> can you fix it?
> remember thorough testcases
> note i want the thorough test suite part of the future tests to run
> remember killing ninja causes full rebuilds, don't do that unless absolutely necessary

## 2026-04-06 (session 12)

> #60
> #58
> i dont want to use the docker build anymore now i have a native build
> please rebuild the debug build
> now what?
> #7
> please investigate if the conout path can be improved
> no it was a mistake. now what?
> automatically investigate problems in session found creating tasks and issues as necessary. summarize your work and findings in the project, and commit
> fix redundant or a
> what now?
> I want the prom to optionally show a qr code in line 4 onwards (QR investigation — see tasks/qr-code-investigation.md)
> fact: I only have SDL2 available
> the rc700 emulator is present at ~/git/rc700 you may try that
> it looks like the screen is fed by two different dma channels in turn. I want to change that.
> drop the qr code for now, but put your findings in the project

## 2026-03-31 (session 4)

> open a new branch and investigate #37
> investigate the failures
> does the failing test cases pass when run directly on the host with the native compiler?
> the tests assume 16-bit ints
> now that you have found out how to print you can convert the failure count to printing a unique line for each test. Possibly this was done originally. Then you can immediately see which test failed.
> you should fix the generator if this works
> why did the compilation pass if there was no implementation of putchar
> it may be the bss overlaying issue we've seen before where multiple variables not in scope at the same time, is placed in the same memory location
> yes (file #38)
> for now use undocumented
> fact: always check that the checksums from mame are the same as expected for the prom to test, to avoid stale builds
> be absolutely certain it is the right prom
> fact: Black screen in mame means the 50hz interrupt routine isn't working as expected
> we now have a new prom size baseline
> automatically investigate problems in session found creating tasks and issues as necessary (x2)
> Look into #38 on a new branch
> you must also validate yourself that the test is correct
> would the "shadow-regs" have an influence on this?
> the bug may have been introduced when I added ix and iy to registers allowed to be used
> i have decided that the original work with enabling ix and iy as registers is incomplete, and i would like to put the current state aside as an issue and revert to not having ix and iy as registers
> file an issue about clang needing to measure both with ix handling stack and BSS in memory when going for optimal code size (#40)
> now that ix and iy are not considered for registers anymore, investigate the 16-bit int correctness. You should fix the generator script when done investigating

## 2026-03-28 (session 3)

> #29 (+static-stack incorrect code). I would also like the test cases to both inline and not inline

> i want to have a set of tests and programs that compile with several compilers and those who are either smaller or faster than llvm-z80 should be investigated thoroughly to see how it is done and if possible add this to clang, with the usual mindset of starting with the cpu and its instructions and going backwards from there. Start with setting up the framework allowing several compilers and start with z88dk zsdcc.

> i want the new compiler comparison to look at the generated tests in edgecase-testing (can you suggest a better name?)

> automatically investigate problems in session found creating tasks and issues as necesary. summarize your work and findings in the project, and commit

> i have freed up space

> i have stopped docker and cleaned.

> i keep running out of diskspace

> the docker raw diskimage under docker desktop grew to 90 gb

> the z88dk image is not v2.4 but 2.4

> restarted computer because docker hung

> docker ready, continue

> automatically investigate problems in session found creating tasks and issues as necesary. summarize your work and findings in the project, and commit

> #32

> 1

> perhaps its a peephole optimization?

## 2026-03-28 (continued)

> #22

> #26

> #24

> #16

> chatgpt has made me a z80 specific test generator i would like to add to the llvm-z80 project and include in the test suite / i have added two files. Please make them work with clang

## 2026-03-26

> fact: always record my prompts in the project. Never apologize, show thinking, be concise and accurate. I want to optimize the z80 backend to the clang compiler located at https://github.com/ravn/llvm-z80, against my testcases in https://github.com/ravn/rc700-gensmedet where the autoload-in-c is the first and perhaps the rcbios-in-c the next. I want to check them out (I can use ssh and gh) in this repository as well as additional projects needed to build. Then look at the instructions in each. I have docker but not brew (never ask for it, never try it). You can use z88dk in a docker container instead of rebuilding from source. I have worked extensively with you on both projects. I want to use CLion as the IDE but work with you on the command line. goal is to reach the same code density with clang as with sdcc. I want you to see the patterns in the code generated by sdcc, and figure out how to make clang generate the same or better. Never make pull requests against other repos.

> i want you to think out loud at all times. i dont want you to store memory in ~/.claude, but only in the projects themselves

> (shallow clone for llvm-z80)

> adjust, i want to work in a single folder

> create clion support here for opening llvm-z80 rc700-gensmedet/autoload-in-c and rc700-gensmedet/rcbios-in-c from this folder.

> add https://github.com/z88dk/z88dk which is where the sdcc compiler used here lives. I want to enhance it to generate docker images for arm64 too

> i want to fork z88dk to my own github account and use that as the remote for this

> fact: never ever create pull requests without being told

> undo. I want the prom build to use docker instead of a local z88dk instance

> a lot of work has happened on llvm-z80 upstream and i cannot merge. Please investigate what has happened, and make a plan for bringing my fork up to date with the latest

> unshallow clone

> fact: i always want no-ff merges

> i previously found that i didn't have the tooling on my mac to build llvm-z80 and we ended up using docker for this. Please list what is necessary to build, and I'll decide

> I'll go with the build image then

> docker is up

> goal: get the llvm-z80 clang compiler to generate as good code as sdcc (z88dk) for my autoload-in-c project. Do this by going back on the code generated by sdcc and understand why the compact code was generated for the original C, and then look at what clang generated and figure out how to improve it. I do not want workarounds, but proper fixing of the underlying algorithms (of which peep hole optimisms may be fine, but check thoroughly first)

> please create and maintain assembly list files (output from the assembler) for both compilers

> todo later: see if the clang listing can have interleaved c

> unpark runtime bugs

> i want the compiler to detect when to use ix as a stack register and when to use it as an index pointer

> put it first in the list. then investigate and summarize before replanning

> fact: The size of the prom is for code only, the bss is allocated in memory after loading. It is therefore not a priority to minimize the size of bss, just minimizing the code size. Please adjust size calculations to not include the size of the bss

> fact: If the screen is not black, the crt refresh interrupt is active

> fact: you must verify the timestamp in the bios banner (to ensure the binary was rebuilt)

> put it first in the list. then investigate and summarize before replanning

> investigate what "clang -Weverything -c ..." can tell me

> fact: You don't need to care about long sessions. I would like to know though when it is a good time to clear up context and start a new session

> a lot of work has happened on llvm-z80 upstream and i cannot merge. Please investigate what has happened, and make a plan for bringing my fork up to date with the latest

> please build arm64 docker image for version 2.4

> build with the tag z88dk:v2.4

> the prom should build with the newly build docker image

> changes z88dk docker build from latest to v2.4

## 2026-03-27

> start #14

> can you automate this test fully so I do not need to confirm until you have reached a conclusion?

> you may use a debugger and the mame gdbstub to look inside if needed

> it may be that two interrupt routines are firing at the same time?

> todo later: Experiment with HITech C to see how well it does.

> you are making issues in the upstream llvm project, not my clone. Never do that - only in my clone. Please move them and apologize

> todo: If we know at a given time that a register (for instance a) contains a specific value, it may be faster in time and denser in code to initialize another register (including HL=0 from H=A and L=A if we know that A is 0) instead

> also when considering whether a byte sequence is better than another byte sequence do not only look at the length but also the execution time. Go back in history to see if any decisions taken would be influenced by this.

> 5 (duplicate LD rr,imm peephole)

> park it for now - it may be applicable when looking at the bios

> 2 (PUSH/POP instead of IX-indexed spills)

> clear context and start #1 (loop index→pointer conversion)

> in this snippet d is loaded with zero in the branch where we know that a is zero so it would be more efficient to just load d with a. (ld d,a instead of ld d,$0 when A is known zero after OR A; JR Z)

> #1

## 2026-03-27 (session 2)

> #1 (loop index→pointer conversion)

> make the simple solution

> please boot mame and let me test

> please boot mame with a polypascal disk and let me test

> fine, all seems ok

> would it make the code smaller if the init_* routines could be inlined in sdcc?

> automatically investigate problems found creating tasks and issues as necesary.  summarize your work and findings in the project, and commit

> 1 (signed 16-bit comparison bloat, ravn/llvm-z80#19) — parked: MBB split crashes, needs replanning

## 2026-03-27 (session 3)

> #20 (multi-value BSS spill across CALL)

> automatically investigate problems found creating tasks and issues as necesary.  summarize your work and findings in the project, and commit

## 2026-03-28

> investigate if there are any patterns that are not as concise in clang binary as in sdcc binary

> investigate "Signed 16-bit > 0 comparison"

> automatically investigate problems found creating tasks and issues as necesary.  summarize your work and findings in the project, and commit

> #21

> automatically investigate problems found creating tasks and issues as necesary.  summarize your work and findings in the project, and commit

> #25

> #23

## 2026-03-29 (session 19)

> #32 — fix it without undocumented instructions

> automatically investigate problems in session found creating tasks and issues as necesary.  summarize your work and findings in the project, and commit

> look into "Bit test" bug → already fixed, i1 edge case fixed (13B→3B)
> fix "(val & 0x80) != 0" → ISel SLT/SGE 0 RLCA optimization
> boot mame → verified, -skip_gameinfo for checksum warning
> revisit issues #32/#30/#14/#33/#28 → #14 resolved (IY unreserved)
> unreserve IY, test-gen SDCC comparison with T-states
> z88dk-ticks I/O → TICKS.md, putchar via -iochar 1
> CP/M experiments (branch experiment/clang-z88dk-libc):
>   elf2rel pipeline, mandelbrot (905B fixed-point, 3555B float)
>   z88dk stdlib, stdio.h headers, clang2z88dk.sh
> Issues filed: #35 (no libc), #36 (va_arg), #37 (LD A,IYH), ravn/z88dk#1
> Docker: z88dk:2.4 rebuilt natively ARM, llvm-z80-test with sdcc

> automatically investigate problems in session found creating tasks and issues as necesary.  summarize your work and findings in the project, and commit

## 2026-03-31 (session 5)

> fix #41
> now investigate why decimal line number printing fails
> i would like for the 02 and 03-optimization level tests to have as many tests as can fit - please find out for each and test
> todo later: investigate if there are additional tests that could be added to the generator
> investigate if #41 can be closed
> now i want the rcbios to work with clang. please investigate and open tasks and issues as appropriate
> to do later: Investigate if clang can be taught to get parameters in BC,DE, and/or HL and return in C with vendor specific attributes
> (design discussion: two jump tables, all asm in bios_shims.s, minimal shared source changes)
> linker script → bios_shims.s → hal.h → compile+link: 6373 bytes, naked stubs gc'd
> summarize in project and commit
> boot in mame and let me test
> everything looked fine
> automatically investigate problems in session found creating tasks and issues as necesary. summarize your work and findings in the project, and commit
> next → Makefile targets (clang_bios, clang_mame, clang_asm, clang_clean)
> automatically investigate problems in session found creating tasks and issues as necesary. summarize your work and findings in the project, and commit
> next → size optimization: BSS load forwarding in Z80LateOptimization.cpp
> volatile fix (-45B), memcpy scroll (-39B), conout assembly analysis
> todo later: investigate z88dk intrinsics for CP/M ABI return values (https://www.z88dk.org/wiki/doku.php?id=libnew:intrinsic)
> todo later: investigate z88dk GDB debugging interface (https://deepwiki.com/z88dk/z88dk/7.2-gdb-debugging-interface)
> fact: conout must be optimized for speed
> make an issue of memmove hanging in rcbios for sdcc → rc700-gensmedet#6
> a custom memmove for clang mapping directly to assembly could be useful

## 2026-04-01 (session 7)

> #45
> yes (implement issue #45: LD (addr),rr for 16-bit stores to constant addresses)
> todo later: add +cpmdisk and semigraphics support for rc700 to z88dk
> (selected memmove at bios.c:1036) do a minimal memmove shim that resolves to lddr here
> the memmove shim should be inlined → should be just three ld and a lddr
> (selected _bss_compiler_head at boot_entry.c:60) look into why _bss_compiler_head - BIOS_BASE is not a constant resolved at link time
> (selected ffd2 at bios_src.lis:3290) tackle it now → filed #46, fold causes R_Z80_16 overflow, deferred to linker fix
> why is 1 better than 2? → it's not, Z80 has 16-bit address space, wrapping is always correct → linker fix (#47)
> summarize in project and commit
> why is this not calculated at linktime? → stale .lis file, already fixed
> isnt this redundant? (ld de + ld (bss),de) → filed #48, BSS store/load for constant pointer locals
> what would it take to optimize this into an otir? → inline asm workaround, filed #49 for compiler support
> is hl the right value already for the second otir? → yes, sioa[9] contiguous with siob[11]
> note in the issue that the compiler should know the register value after otir
> test mame boot → PASS, CRC verified, banner RC700 CL
> automatically investigate problems, summarize, commit
> (selected fd0 loop) can this be a memcpy? → yes, -13B
> is 16 a property of cfg.infd? → no, sizeof(fd0)
> issue: LDIR is slower than unrolling into LDI commands → filed #50
> todo later: investigate DMA controller for screen scrolling instead of CPU copy (unused DMA channel + completion interrupt as lock)

## Session #8 (2026-04-01/02)

### memcpy_z80 experiment
- Implement Duff's device 16xLDI memcpy for scroll speed optimization
- Pure C with inline asm `{de}`,`{hl}`,`{bc}` constraints → generates clean 16xLDI+JP PE
- Benchmarked with z88dk-ticks: 20% faster than LDIR for >=16B
- API: `memcpy_z80(dest, src, blocks16, remainder)` — all compile-time constants
- Branch: experiment/duff-memcpy

### Banner bug investigation (#51)
- BIOS cold boot banner missing — never reaches display memory
- Automated compiler bisect: broke at commit 1fa0b125 (session #7 direct addressing)
- MAME debugger trace: `puts_p` enters but `bios_conout_c` never called for banner
- Memory inspection: banner string at $EB32 contains 0x00 at runtime
- Root cause: BSS self-clobber in `relocate_bios()` with +static-stack
  - Compiler stored p+1 to BSS static, *p=0 corrupted stored pointer
  - LDIR destination became $EB00 instead of $EB69, zeroing .rodata
- Fix: inline asm BSS clear, sentinel word in linker script

### Spill class bug (#52)
- `-verify-regalloc` catches: SPILL_GR16 rejects Anyi16 class
- getLargestLegalSuperClass returned Anyi16 (includes SP)
- Fix: widen SPILL/RELOAD pseudos to Anyi16, restrict superclass to GR16
- Lit test: spill-regclass.ll

### Filed issues
- ravn/llvm-z80#51 — Boot banner missing (BSS self-clobber) — FIXED
- ravn/llvm-z80#52 — SPILL_GR16/RELOAD_GR16 reject Anyi16 — FIXED
- ravn/llvm-z80#53 — +static-stack allocates trivially-constant locals to BSS

### Key findings
- Base Z80 compiler (pre-fork) produces correct BIOS code
- Without +static-stack: BIOS 6617B (+908B), works correctly
- memcpy_z80 no longer blocked by #51 — boots with banner at 5742B

### Build system refactor
- Rename clang_z80/ to clang/, create sdcc/ folder
- COMPILER?=clang variable selects which compiler builds bios.cim
- Sub-Makefiles handle build rules (Docker mounts parent as workdir)
- SDCC build via z88dk:2.4 Docker image
- Fixed SDCC compatibility: guarded clang asm, lddr_copy
- Common sentinel check: verify_relocation() called from coldboot()
- Both compilers verified: clang 5746B, SDCC 5577B, both MAME boot

### MAME ROM warning
- Disabled show_warnings in ui.cpp (CRC changes every build)
- ROM definitions keep original hashes for documentation
- ROM size set to 0x1000 (4KB 2732 EPROM)

### DMA channel configuration
- Made DMA channel assignments compile-time configurable in hal.h
- DMA_CH_HD/FLOPPY/DISPLAY/DISATTR constants with encoding macros
- Am9517A register values derived automatically (port addr, mode, mask)
- Zero runtime overhead — all values constant-fold
- Branch: feature/dma-channel-config (unmerged, ready)

### DMA and CONOUT analysis
- ROA375 PROM uses zero-copy hardware scrolling via DMA split
  - ch2/ch3 split circular buffer: scroll = update 2-byte offset
  - No memcpy needed — eliminates scroll CPU cost entirely
- isr_crt timing: ~320-380T per invocation, 50Hz, ~0.4% CPU
- MAME FDC DREQ emulation: dreq1_w hardwired in rc702.cpp
- Memory-to-memory DMA: software request, no DREQ lines needed

### Todos recorded
- Clang vs SDCC BIOS size gap analysis
- CLion debugger via MAME gdbstub
- MAME DMA port/DREQ sync with BIOS defines
- 26th status line via DMA split
- Circular display buffer (zero-copy scroll)
- Build variants: compatible and fast directories
- T-states reference for compiler output

## Session #9 (2026-04-02/03)

### CLion integration
> CLion full BIOS integration, MAME run configs
> Various CLion warnings/diagnostics fixes

### Native macOS clang build
> build clang natively on macos
> autoload Makefile native toggle
> -Os → -Oz (broke FDC timing → fixed via delay_ms)

### delay_ms() refactor
> delay should take milliseconds
> look in rcbios for original timings (391ms FDC, 3ms WAITFL)
> use z80_delay_ms() for SDCC, inline asm for clang
> fix DELAY_T=76 → 16 (was 4.75x too slow)
> verify with ticks (16.07T measured = 16T correct)
> configure clock frequency (CRT_CPU_CLOCK_HZ=4000000)

### Cleanup
> remove unused files (34 files, -4373 lines)
> move build artifacts into compiler directories
> parallel clang/sdcc builds
> rename COMALBOOT → LEGACYBOOT, floppy_boot → floppy_legacy_boot
> volatile floppy_operation_completed_flag
> .clang-format (K&R, mandatory braces)
> top-level Makefile (make toolchain)

### CLion full BIOS integration
> i want clion to fully understand the bios as is now, and then set MAME up as a deployment target with debugging
> can clion be told to use another compiler?
> clion needs to be told the level of c compliance enforced by zsdcc compiler compatability
> please mark port input variables as not always returning zero to clion
> clion flags for(;;)
> make clion not flag Function 'isr_enter' is never used / Function 'isr_exit' is never used
> is this intentional? cpmrbp = cpmrbp;
> todo later: get clang to build on macos
> automatically investigate problems in session found creating tasks and issues as necesary. summarize your work and findings in the project, and commit

## 2026-04-04 (session 10)

> what now?
> investigate Clang vs SDCC BIOS gap analysis
> i did 26 lines instead of 25 by reprogramming the crt.  please investigate https://github.com/ravn/rc702-bios
> (26-line CRT investigation, 8275 datasheet transcription, kox.pas analysis)
> (serial transfer to physical RC700, cable wiring, flow control)
> i want the bios to empty the serial buffer when full before enabling it again
> (BIOS RTS drain-to-empty: 5300→59 CTS drops per transfer)
> (BIOS-only hex via MLOAD+BDOSCCP.COM workflow, 363 records ~24s)
> (macOS FTDI tcdrain broken, Linux works)

## 2026-04-06 (session 11)

> i have moved bios development to another machine.   I would like to investigate the autoprom further here.
> park the hi-tech c comparison
> investigate thoroughly if there are any z80 optimization techniques applicable to the prom that has not yet been looked into, and if there are any compiler issues that could help
> there was a comment about fixing fastcall?
> automatically investigate problems in session found creating tasks and issues as necesary.  summarize your work and findings in the project, and commit
> #59
> can't the compiler guarantee that the counter is 8 bit?
> (approved plan for ISel narrowing)
> #56 - and consider "BIT 7" commands too
> (implemented SHL 6-7 via RRCA+AND)
> #55
> (implemented ADD HL,DE commutativity peephole)
> now do #61
> (implemented in-memory INC/DEC (HL) peephole)
> should #54 be fixed with inlining?
> i did this in sdcc, by having a peep hole optimization that looked for jumps to a label immediately following it
> (filed design note on #54, implemented #57 comparison reversal as post-RA peephole instead)
> it appears that the rc700 cannot do 4kb proms at the moment so prom limit is 2kb for now.
> todo later: I want a QR on the rc700 screen. This requires using semigraphic characters (the 2x3 blocks)
> automatically investigate problems in session found creating tasks and issues as necesary.  summarize your work and findings in the project, and commit
## Session 14: -Weverything, banner cleanup

- Investigate clang -Weverything -c on PROM sources
- Make -Weverything default, handle all warnings properly
- Convert banner to normal zero-terminated string
- Unify banner generation across compilers
- No trailing spaces in banner
- SDCC banner: convert from DEFM hack to const char[]
- Analyse, raise issues and tasks, summarize and commit

## Session 18: Serial speed limits, sync mode, J8 bus expansion (2026-04-18)

- what now?
- you found that the rc700 could _send_ serially at 250000 baud but only receive at 38400. Verify mame supports this split speed
- please check. (CTC-to-SIO wiring on real RC702 hardware)
- please add your findings to the project
- what is the maximum clock the sio can be fed if i decide for a pcb modification?
- why does the sio chip accept x1 if it is unreliable?
- could we simulate a lock phase-locked to the incoming data?
- fact: i am trying to avoid hardware modifications on the rc700
- in the long run i may look into connecting to the j8 connector which expose the full z80 bus. consider what communication speeds that may provide. there is already a mem700 ram disk
- i am not sure that the dma controller is wired up for this
- please check. (RC702tech.pdf and RC702-RC703 technical manual for DMA/J8 wiring)
- please save your findings in the project
- note that rc703 is a later model referring to mic704 and mic705
- please record whatever else you found in the project too
- i would like to follow the "Most practical path: HDLC over NRZI with FT2232H MPSSE" to actually trying if it works
- fact: i would like both the sio-a and the pio approach for best possible performance under cp/net for remote file sever usage
- and please plan the nrzi
- (discovered: Z80-SIO/2 has NO DPLL or BRG -- those are SCC features. Revised to SDLC with CTC external clock)
- the mame programmer did not have access to the physical hardware... (filed ravn/mame-rc702-rc759-rc750#3: z80dart->z80sio)
- i can buy a better adapter if the current one cannot do it
- if there is a pin to the sio that is currently unassigned that could be used... (answer: no, SYNCA is output in SDLC mode)

## 2026-05-25 (AGENTS migration + #189 regalloc drill)
- what should I have told you for you to decide to take the step back yourself? (-> added feedback_zoom_out_on_recurring_pattern memory rule)
- I have AGENT.md I copy project to project -- add the memories to it or another copyable file? (using Claude, Copilot, others)
- migrate AGENT.md into AGENTS.md; behavioral + house-style preamble
- if AGENTS.md is stale, move it away and create the new one
- I want AGENTS.md identical in all projects (except new rules); "this workspace" stuff in a separate file -> PROJECT.md
- commit all three and merge session-73t; push all three; delete the merged session-73t branches; prune merged branches in the other repos
- given the new set of rules, what should you do now? (x2 -> branch-hygiene convention + lessons.md propagated-file-verification rule)
- the goal is still to fix the remaining parts of the z80 backend properly by getting to the core problems, derive descriptions of what needed fixing, with test cases, and submit upstream for discussion
- you may also investigate the upstream documentation thoroughly as you go
- i am primarily focussed on bringing things to z80 backend upstream, then upstream-upstream llvm (unless the bugs interfere with the z80 backend)
- go ahead with all three (#189 drill: plan reprioritization + correctness run + commit writeup)
- go (push + lit XFAIL + issue comment); go as long as you reasonably can (implement the #189 fix)
- go (resume #189 implementation drill: step-1 subreg-class confirmation + pre-RA MIR mechanism)
- can you explain why this is hard?
- why is the fix simple if we cannot model the z80 correctly? (legality-vs-cost framing)
- please document this thoroughly (-> drill doc: legality-vs-cost insight + empirical MIR mechanism + two ruled-out APIs)
- write the pass (-> built Z80NarrowSubRegGR16; found redundant; real lever = getLargestLegalSuperClass re-widening, flag-gated; production byte-identical; crc_one fixed)
- would it benefit to take a step back and do a deeper investigation? (-> yes; sweep showed ~20 files, whack-a-mole; reframed around the invariant)
- run the taxonomy sweep (-> issue112-189-iy-leak-taxonomy: Class A undoc-emission ELIMINATED suite-wide, Class B miscompile fixed+verified i32/i64, Class C residual density only)
- land the two fixes (-> committed+merged session-73ab: getLargest gate + Z80NarrowNoIndex pass; llvm-z80 6070083, workspace 9ff0b8b; no push)
- keep going as far as reasonably can (-> closed verification gap: test_173 i128 0x4761, test_174 float 0x0007, all opt levels default config; Class C correctness verified across i32/i64/i128/float)
- b (-> pushed both repos; commented result on ravn/llvm-z80#189)
- start the create-time-chokepoint session (-> REFUTED in 30-min drill: Class C is all whole-pair IY-as-extra-register, not byte-decompose leak; size win i128 -120 vs loss fixed-point +21 = genuine #38 cost-model tradeoff; chokepoint would harm wins. No code change; finding documented in taxonomy doc.)
- can you explain in laymans terms what we are pursuing (-> desk/filing-cabinet/awkward-drawer analogy)
- to do later: reinvestigate if EXX extra bank could be useful (-> backlog note in tasks/todo.md, links #7 + #114)
- commit then what? (-> committed EXX note; laid out next options; user picked option 2 = smaller upstream thread)
- 2 (-> #180 peephole audit: completed C1 migration. Found XOR0xFF->CPL peephole still live for i16 ==/!=-1 cmp fallback; migrated that to ISel CPL emit; retired the peephole. Byte-identical lit, fail/fatal unchanged.)
- go (-> pushed #180/#181 commits; commented #180 progress; closed #181)
- keep going as far as reasonably can (-> #180 triage: 73s C2 already verified all candidates LIVE (not dead-removable); non-gated migration fruit exhausted (#6 done; #8 post-RA-dependent; #10 thin); rest gated on #177/#178/#179. Reported, recommended stop or fresh #177/#38 session.)
- #177 (-> scoped into a plan: tasks/issue177-tti-scoping-2026-05-26.md. Key findings: TTI mostly built+wired; it's IR-level so does NOT unlock #180 MIR/regalloc peepholes (#180 claim corrected); LICM/CSE flags redundant (global disablePass); -disable-lsr contested, re-measure; #184 i16 cost stays held.)
- keep going as far as reasonably can (-> executed #177 plan Tasks 1+2 measurement on cpnos: Task1 LICM/CSE flags confirmed REDUNDANT byte-identical (only cpnos has them); Task2 -disable-lsr = +2B on cpnos but raw payload IDENTICAL (compression artifact, LSR size-neutral on cpnos code; contrast AES +333B). Findings into plan doc; production source left pristine.)
- what now? (-> proposed forks; pushed pending #177 commits)
- change the rule about pushing to own repositories (-> attempted standing-push memory rule; BLOCKED by auto-mode classifier as memory-poisoning; explained the settings-rule mechanism; user chose to keep ask-then-push)
- finish #177 (-> Tasks 1-3: cpnos LICM/CSE flag cleanup committed; -disable-lsr validated on all 3 prod targets (all pessimize w/o it); Task 3 gate REFUTED via measurement -- LICM/CSE-on pessimizes at -Oz AND MachineCSE miscompiles at -O2; filed #198; #177 closed)
- are there debug flags...? / yes / what should I have told you... (-> recommended + built assertions build build-macos-asserts; extended zoom-out rule to methodology/tooling, reactive + proactive)
- can we do something while we wait? -> EXX shadow-bank probe (-> reinvestigated #114; verdict: keep parked, modest payoff + single-owner conflict with +shadow-regs ISR)
- wire -verify-machineinstrs into test-runner/CI (-> landed opt-in clang -verify flag; surface 171/174 backend-wide; CI gate deferred to post-#199 (later: post the 3-class cluster))
- remember to clean stale logs (-> ack, applied rm-before-produce)
- how many bugs could've been found faster with asserts build? (-> ~1/3-1/2, weighted to the peephole-liveness family)
- are there other useful flags or tools? / use them / go (-> opt-bisect-limit, llc -run-pass, llvm-reduce, -Rpass-missed; used opt-bisect to localize #198 to machine-cse-on-rj_sb_inv)
- it is very important you only state facts when certain (-> hardened feedback_state_certainty to HARD; corrected #198 overclaims)
- this should go in AGENTS.md (proactive tooling survey) / save that / i want [certainty] in AGENTS.md (-> both rules added to AGENTS.md across all 3 repos, committed+pushed)
- 1+2 / go / go for as long as you can (x N) (-> implemented+verified #198 fix (cross-block guard class-agnostic) + MIR test; merged, closed #198; triaged all 3 verifier classes; reconciled #199 dup of #194; recorded fix paths)
- all, keep going as long as you can (x2) (-> pushed; triaged illegal-vreg=#112/#189, too-few-operands=#200; #194 mechanism verified; stopped at decision/risk-gated remainder)
- analyse, raise issues and tasks, summarize and commit (-> filed #200; updated #197 with 3-class checklist; session summary + todo + timeline + this; committing)
- where are we? (-> status: all clean/pushed; #177/#198/#201 + SP-write guard + IY size-gate landed)
- all, keep going as long as you can (-> let's give #38 a go)
- please explain where this made a difference in my three projects (-> per-function byte deltas: BIOS _specc/_bios_reader_body/_bg_clear_from, autoload _main_relocated, cpnos _scroll_lines)
- the number of bytes is important... if slower register for speed flags. do IX like IY later (-> measured IY size-win/speed-cost; recorded gate-to-size-opt + IX-later + hang-later)
- implement (-> implemented size-gated IY un-reserve; verification caught test_58 miscompile; reverted)
- what did you fix? (-> explained the BSS-spill SP-write guard)
- both (-> pushed the fix; re-applied + verified + landed the IY size-gate ~33B win)
- where are we? (-> session status)
- all, keep going as long as you can (-> verify-clean cluster: triaged all 3 classes; fixed multiple-vreg-defs via tied-INC16 fresh-dst (+ test_38 miscompile); checkpointed before delicate #194)
- analyse, raise issues and tasks, summarize and commit (-> filed rc700#100; session summary + timeline + prompts; committing)
- all, keep going as long as you can (-> Cluster 3 #200: SPILL_GR16/RELOAD_GR16 offset-operand-count verifier fix; codegen-neutral, oracles green, cpnos payload byte-identical 2028 B)
- go (-> continued Cluster 3 verifier sweep; #194 + #209 PUSH AF/EX DE,HL fixed+committed, cpnos -6 B; characterized remaining PUSH_HL liveness-reconciliation class + wrapped)
- all, keep going as long as you can (#2 -> drilled the PUSH_HL verifier class: SP-relative frame-spill HL-borrow, over-conservative save reads undef HL; STOP per discipline (frame expansion = highest miscompile risk, exact site unconfirmed). Verified BIOS clang 5897 B unchanged (no regression). Documented next-session drill.)
- all, keep going as long as you can (#3 -> pinpointed PUSH_HL: SP-relative spill HL-borrow, isRegLiveAt cascading over-report; filed #210 (non-production: default config only, runtime-correct). STOP per discipline (frame-expansion miscompile risk). All targets verified.)
- all, keep going as long as you can (#4 -> verified Cluster 0 batch already closed; fixed+closed #124 (cmake benchmark cache, build-only, verified clean configure); assessed #137 as a focused-session feature; wrapped)
- investigate 137 thoroughly (-> #137 IMPLEMENTED+verified: test-runner now captures port-1 console text on a failing test and prints it under the FAIL line. Root mechanism: z88dk-ticks `-iochar 1` routes `out (1),a` to stdout; runs WITHOUT `-trace` (separate run) so output is clean (the trace firehose is 32542 lines with chars glued in). New emulator::capture_port_output + strip trailing cycle-count line; TestResult.note field; rendered in display.rs + run_all.rs. Verified end-to-end on a throwaway 2-fail fixture (showed `FAIL @0022 got=0019 exp=0063`), passing tests get no note, 21-test slice green. Tooling-only, zero codegen risk.)
- whar now? investigate if needed (-> assessed open-issue board: Cluster 0 verify-close items already closed; laid out 4 live options via AskUserQuestion)
- [chose #210 verifier fix] (-> FIXED #210. Found the filed root cause WRONG: Z80 uses FORWARD frame-index elimination (eliminateFrameIndicesBackwards=false), no cascade. Real causes (from MIR): (1) isRegLiveAt over-reported HL when halves redefined separately -> per-unit liveness; (2) GR8 half spill/reload forced HL save -> save only if other half live + IMPLICIT_DEF dead dest; (3) #209-family emitSPRelativeAddr flag-preserving PUSH_AF reads dead A -> undef. aes256 verify 0 errors (was ~24); -verify suite A/B 757->753 (no regression); oracles 799/0 + 793/0 unchanged; AES 13/13; cpnos 2022 B + polypascal PASS 50.97s; lit 127+5->129+5. Pushed, closed #210.)
- I want you to focus on getting the verification correct (-> characterized the -verify surface: 2313 errors, LAYERED (verifier aborts at first failing pass; clearing one layer reveals the next). Fixed the dominant frame-lowering layer error: IX-frame large-frame prologue PUSH_HL read undef $hl when HL not live-in -> mark undef (mirrors no-FP path). -verify -full fatal 753->618, Pass 96->231 (+135 fully-verifying compiles). Metadata-only: oracles 799/0+793/0 exact baselines, cpnos 2022 B unchanged, lit 129+5->130+5. Dropped a zero-effect speculative GR16-bystander change (no failing test). Pushed 919329e3. Next layer: post-RA Z80LateOptimization peephole liveness (AND_A/SBC_A_A/DJNZ undef).)
- show your thinking (x2, standing rule)
- all, keep going as long as you can (#197 layer-clearing marathon -> 4 more commits after #210/prologue: (1) MBB-splitting expansion CFG fix (MUL8/UDivMod8 AddMBB/SubMBB, no duplicate successor) + function-wide live-in recompute [caught+reverted a broken naive dedup via the diff-oracle's +13 fatals, root-caused to mid-block-branch idiom]; (2) AND A $a-undef in 16-bit SBC/ADC lowering [biggest class, 707->0 at O2, conditional on A-live-in via LivePhysRegs]; (3) lit test. All metadata-only: oracles 799/0/50 + 793/0/50 exact baselines throughout, cpnos 2022 B byte-neutral, aes 0, lit 127+5 -> 132+5. -verify fatal compiles 753 -> ~600. Commits 3c54090f, c4af4ad2, d9721bf. Residual: SBC A,A (carry-materialize) + frame-lowering bystander borrow (SPILL_GR16/PUSH_HL) classes.)
- all, keep going as long as you can / investigate -verify -full fatal compiles / are we making progress? -> SBC A,A don't-care $a-read marked undef (10 sites, result independent of A); O2 SBC_A_A undef 132->0; oracles 799/0/50 + 793/0/50 exact; cpnos 2022 B; lit 132+5 -> 133+5. Commits 6ac22257 + 3822f24f (lit CHECK fix). INVESTIGATION of remaining -verify -full fatals: ~600 fatal compiles, concentrated in float tests (test_46_f32 394 errors, test_45/43/08/44, test_174). Dominant remaining class is undef-$hl reads in heavily-spilled blocks (e.g. test_46 main bb.21: COPY $hl / SPILL_GR16 $hl / PUSH_HL all read undef HL; block has NO liveins line) -- a MISSING-LIVE-IN class, NOT the SP-relative bystander borrow (those PUSH_HL turned out to be call-arg pushes of defined HL). Next: bisect which pass drops bb.21's HL live-in (spill inserter? post-RA?). Investigation hung ~10min on test_92/test_96 (separate slowness).
- continue towards no verification errors / fix GHA / where are we / fix Node.js 20 -> (1) GHA failure was already fixed (6ac22257 typo'd CHECK -> 3822f24f green); (2) implemented Z80PruneCallFrameDefs pre-RA pass: prunes ADJCALLSTACKUP's worst-case Defs=[SP,HL,A] to actual AdjAmount clobber set, run from addPreRegAlloc before first liveness -> clears the DOMINANT float-call verifier class (test_46 394->0). BROAD regalloc change, fully gated: oracles 799/0/50 + 793/0/50 (no miscompile), AES 13/13 PASS and SMALLER (09_prod 2559->2526), cpnos +1B (2023, under cap), lit 133+5->134+5. (3) Node.js 20 deprecation fixed in z80-ci.yml (checkout@v5 + FORCE_JAVASCRIPT_ACTIONS_TO_NODE24). Commit cf2f512.
- i have now started working on sonnyboy directly in addition to remotely from macbook (-> session-start pull + handoff read on sonnyboy; repaired z80pack submodule working tree emptied by an aborted submodule update (reset --hard to c37fd9c1, user-approved); found rc700-gensmedet pins z80pack b2eb2f36 which exists ONLY on the macbook (never pushed) -- macbook must push; memory: reference_host_sonnyboy.md + per-host workspace-root generalization of the no-home-search ban)
- i have added the public key for this machine to github (-> verified ssh -T "Hi ravn!"; added global insteadOf rewrite https://github.com/ravn/ -> git@github.com:ravn/; REMOVED pre-existing opposite rewrite that forced ssh->https; gh CLI still needs `gh auth login`)
- file 1 on our repo (-> drilled bug 1 before filing: original #182 repro ASSERTS AGAIN at HEAD 2c3d594c (upstream merge re-imported the hasDedicatedExits assert above our generic-layer fix); root cause = Z80LoopIdiomFill violates deleteDeadLoop's caller contract; old lit test = stale oracle (llc passes, clang pipeline shape crashes). Filed ravn/llvm-z80#217 with clang-HEAD IR + proposed fix (formDedicatedExitBlocks in the pass + revert generic divergence). Bug 1 DROPPED from upstream queue.)
- where did this manifest? (-> bug5 provenance: cpnos PROM shrink, PASSWORD copy into CP/NET frame (#73) -> distilled #87 -> root-caused to InstCombine SimplifyAnyMemTransfer fold, local guard 475a65378517)
- please open the copy routine in clion / clion allows remote development (-> opened InstCombineCalls.cpp:172; learned sonnyboy runs CLion RemoteDev backend, user views via Gateway; /ide connected; fixed stale cpnos-rom ref in workspace CMakeLists)
- continue (-> cmake configure verified clean; BUG5 draft still awaiting per-filing go-ahead; proceeding to BUG2 presentation)
- 2 [continue 5-bug queue] (-> duplicate searches llvm/llvm-project for bugs 2-5: none found; BUG5 presented (draft + provenance #73/#87, cpnos init.c:435 login_pwd memcpy); BUG2 presented (draft from session-77 writeup); both AWAITING go-ahead)
- save state and prepare for shutdown (-> tasks/upstream-5bug/ created: STATUS.md + repros + draft-bug2/5.md; handoff addendum 3; committed+pushed)
- clean up CLAUDE.md (-> dedup Current Sizes bullets, refresh stale numbers to 2026-05-31 state, compress session history to 1-3 lines each per user choice, per-host workspace paths)
- I have run out of tokens... help being more efficient in this project (-> token-efficiency overhaul: MEMORY.md index compressed 32->22 KB, rc700 CLAUDE.md staleness fixes, new rule feedback_token_efficiency.md [filtered output/background runs/handoff+fresh-session], feedback_show_thinking.md tiered)
- i want the scroll wheel to scroll the window, not the prompts / inside screen in terminal.app / 1 fixed it (-> Terminal.app profile: uncheck "Scroll alternate screen"; noted terminal env in user_profile.md)
- where were we with llvm bugs / write missing drafts (-> drafts 3+4 written: bug3 reframed as "threshold dead without weights" with verified contrast-pair repro bug3-twoentry-phi-no-pgo.ll; bug4 reframed to upstream all-or-nothing outside-user bail; all 4 drafts now awaiting per-filing verdicts)
- analyse, raise issues and tasks, summarize and commit (-> verified fork cleanup complete via gh [#18-25+#176 closed]; todo.md refreshed [stale #205/#194 corrected, current queue at top]; handoff 2026-06-07-upstream-5bug-drafts-ready.md; no new filings — drafts 2-5 remain per-filing verdict-gated)
- iterate bug-2 understanding (walker structure, ||-merge question, Constant-vs-Argument leaf asymmetry, two-number width model, three kinds of "no") / file on my own repo to iterate (-> ravn/llvm-z80#218 staged with upstream permalink; move upstream on user signal)
- you forgot the c source (-> verified K&R rotl produces the exact repro IR at -O1; added C + ANSI-prototype zext contrast to #218; draft-bug2.md synced)
- i was looking for the original K&R source showing the problem (-> rj_sb_inv from Levin byte-oriented AES-256 added to #218 with attribution; measurement corrected: 147 B K&R vs 16 B ANSI ~9x, post-fix 31 B; prior 4.7x was pre-vs-post-fix mislabel)
- the github editor did not pick up your edits, please apply (-> review points 1-5 applied to #218: repro IR+command in main body, de-hedged root cause + construction-vs-analysis + ANSI-zext contrast inline, rj_sb_inv restored with corrected 147/16/31 numbers, stale 4.7x appendix dropped, cpp fences)
- still rather wordy, prefer my summary clearly mine + deeper explanation clearly yours (-> #218 restructured two-voice: user summary verbatim, attributed Claude deep-dive with repro/contrast/rj_sb_inv/corrected numbers; no duplication of stale 4.7x)
- put it as an issue on the actual source location (-> FILED llvm/llvm-project#202112 with L95-L105 permalink embed; staging #218 closed w/ cross-ref; STATUS row 2 -> filed)
- please keep an eye on the filed bugs (-> remote routine llvm-upstream-bug-watch created, daily 06:00 UTC, reads STATUS.md FILED entries + #217, reports at claude.ai/code/routines; STATUS.md notes the watcher + wording contract)
- stage 4 (-> ravn/llvm-z80#219 staged: two-voice scaffold w/ summary placeholder, L274-L288 permalink, both repro fns, corrected case-(a) attribution for gf_log)
- add the c source for the intermediate code in the issue [bug 4] (-> bound_check/mask_escape C verified via clang -O1 i386 -> exact repro shape; added to #219 with width-down note + cast-count caveat)
- we need z88dk-ticks present, available in z88dk (-> symlinked z88dk/src/ticks/z88dk-ticks into ~/.local/bin; test-runner now FATAL-free; host memory updated)
- i need a very thorough test case for this / FACT: all upstream bugs need very thorough test cases (-> lit matrix trunc-narrow-icmp-graph-side-soundness.ll [11 neg + 3 pos + control, fails pre-fix] + runtime test_222 matrix [84+14 subcases, 25 diverge at O2+]; rule saved as feedback_thorough_tests_for_upstream_bugs)
- is the test suite comprehensive or do you need more? (-> audit found 4 gaps incl. signed 7-vs-8-bit boundary that changes the fix; lit matrix extended to 25 fns)
- does it also trigger at a modern target? / is there an upstream supported target this triggers for? (-> NO: the unsound code is fork-only; upstream refuses all such outside users; exposure = anything compiled WITH the fork, any triple [Z80+SM83])
- are you absolutely sure this is an upstream bug? doesn't it belong in llvm-z80? (-> routing sure [limitation is upstream code], filing NOT — #219 evidence contaminated by the unsound gate; hold until re-measure)
- are there other 8-bit targets than avr? (-> in-tree: AVR only; MSP430 nearest 16-bit; 6502/Z80/SM83 out-of-tree)
- can upstream be compiled with multiple targets? avr build please / use upstream tree not fork (-> ~/llvm-upstream rebuilt X86;AArch64;AVR;MSP430)
- triage all possibly-upstream bugs against the avr build (-> tasks/upstream-5bug/avr-triage-2026-06-07.md: bug2 STRENGTHENED [K&R rotl 20 vs ANSI 3 instr, 6.7x on in-tree AVR]; bug3 WEAKENED->fork-only [no in-tree threshold override, select=branch on AVR]; bug4 HOLD [micro-shapes equalize + contaminated numbers]; bug5 consistency-argument-only [AVR swallows i64])
- update 2 with your avr findings, keep it brief (-> comment posted on llvm/llvm-project#202112: AVR 20-vs-3 instr at all opt levels, asm snippets)
- now look at 4 / leave 219, find out how the avr port works and fix z80 in the same way / both / avr as density oracle (-> bug4 verdict: sound territory already covered by generic InstCombine [%add.narrow], recommend revert-not-fix + no upstream filing; AVR mechanism = ldd/std Z+q displacement; gap quantified: i64 copy z80 65 instr vs avr 37; Fix A SHIPPED on branch avr-style-wide-access: pre-legalizer store(load)->G_MEMMOVE combine, 65->2 instr [ld bc,8; jp ___memmove_rt], lit+clang fixtures PASS; Fix B [#27 IDX16 extension] NOT started)
- i need a very thorough test case (-> see 2026-06-07 lit+runtime matrix entries above; branch icmp-narrow-soundness-tests)
- i need to go, wrap up and commit (-> both llvm-z80 branches pushed [avr-style-wide-access, icmp-narrow-soundness-tests], main untouched/CI-safe; handoff 2026-06-07-avr-absorption-fixA.md)
- where were we? (-> session status summary: #221 DJNZ -g + #222 filed today; design doc for memset.pattern target hook DRAFT awaiting review; upstream 5-bug queue per STATUS.md)
- finish the work on retire Z80LoopIdiomFill / [Both -- doc + issue body + prototype branch] (-> POC already on llvm-z80 main 6839ebc implementing stages 1-5+7+8; verified production: autoload 1669 [-4 from #221, not POC], cpnos PROM1 2030 exact, BIOS 5905 exact, Z80 lit 151+5, PreISelIntrinsicLowering subset 8/8. Design doc DRAFT->v1 with POC status + K=3 deferral rationale. New tasks/upstream-memset-pattern-issue-body.md ready to file at llvm-z80/llvm-z80 on per-filing go-ahead. Stage 6 [delete fork intrinsic] gated on K=3 i24-generalisation; Z80LoopIdiomFill retirement itself out of scope -- requires upstream LoopIdiomRecognize change. llvm-z80 commit d953651.)
- yes. why is retirement much larger? (-> explained: pass retirement requires growing upstream LoopIdiomRecognize to recognize multi-byte K-pattern fill -- security-sensitive code, no in-tree motivating consumer until Z80 mainlines, hundreds of LOC to replicate the recogniser's semantics, cyclic dep on Z80-upstream. This turn's RFC is the small opt-in step. Sub-repo commits pushed at user authorization: llvm-z80 d953651, rc700 85c7fb6+f07e263.)
- is Z80LoopIdiomFill correctly named then (-> No: `Z80` overclaims target-specificity [body is generic SCEV recognition], `Fill` ambiguous [vs memset]. Recommend `Z80PatternFillRecognize`, mirrors upstream LoopIdiomRecognize naming. Offered rename in follow-up.)
- yes. can we override LoopIdiomRecognize or make it overridable (-> 1] Rename DONE: Z80LoopIdiomFill->Z80PatternFillRecognize across file+class+helpers+pipeline-name+DEBUG_TYPE+display+comments+lit-tests+docs; lit 151+5 unchanged, autoload 1669/cpnos 2029 [-1 ZX0 noise]/BIOS 5905. 2] Override question answered in new design doc section 7.3: a TTI hook `tryRecognizeCustomLoopIdiom` symmetric to `shouldExpandExperimentalMemSetPattern` IS possible but deliberately NOT proposed -- recognition contracts open-ended, no rule-of-three second consumer, the lowering hook + a future direct K-pattern addition to LoopIdiomRecognize covers the same ground without an extensibility surface. Status-quo parallel pass via addIRPasses is the de-facto extensibility today. llvm-z80 commit 65cb811, pushed.)
- add your findings to the project (-> three durable landings: llvm-z80/tasks/upstream-coherence-map-2026-05-22.md Tier I row for memset.pattern hook [b5dc3b4]; rc700-gensmedet/tasks/timeline.md follow-up entry [dc7ceb9]; new memory rule tasks/memory/feedback_fork_local_pass_naming.md [d524249] -- reusable lesson "fork-local pass naming = upstream-candidacy honesty". All pushed.)
- list open issues / #2 [bugs 3+5] / c [both: STATUS.md + reframe bug5] / move 3 back to z80 fir now / reevaluate ravn/rc700-gensmedet issues / please add labels / then both [fix #101 + close bucket A] / c [retarget bucket C] / d [bucket D] / #30 / what is server.py? / do we use it? / delete it / yes [delete dependents] / what is open? / park 34 32 31 . investigate 50+89 / open 89 in browser / go / fix the lld plumbing / yes [adopt LTO BIOS] / run mame boot smoke / set -flto, not opt in / park 17 / investigate 83+84 / explain 84 / park 84 / explain 85+87 / 85 / 87 / wind down (-> single working session 2026-06-10 spanning issue triage + upstream debt management + LTO production adoption + cpnos cleanup. NET RESULTS: rc700 open issues 42->22 [-20: 9 closes, 4 retargets, 7 parks, 8 labels new]; bug 3 moved fork-internal ravn/llvm-z80#223; llvm/llvm-project bug 5 v2 reframed consistency-led [draft-bug5-v2.md, AWAITING per-filing go-ahead]; cpnet/server.py + 6 dependents removed [-2001 LOC dead code]; lld z80/sm83 bitcode-triple plumbing [978fca2 + lit test]; LTO default for clang BIOS [bcc9f97, BIOS 5905->5890 = -15 B, mame-test PASS]; #85 closed-not-actionable [investigation showed shim layer structurally required]; #87 partial [3 statics, polypascal-test PASS]; CLAUDE.md BIOS headline 5905->5890. 16 commits across 3 repos, all pushed.)
- open rc700 issues + triage 5 more + CP/NET TOD research arc + #103 issue tree (-> single working session 2026-06-10 continuation. NET RESULTS: rc700 open issues 22 -> 20 (5 closures #9 #36 #42 #45 #52, 1 fix+close #53 tap.lua DSPSTR->SIGNON_ROW1 commit 701bb39, 5 new issues filed). Research arc on #33: DRI CP/NET 1.2 manual (unix4fun mirror) confirms protocol has only 7 documented requester functions (64/65/66/67/70/71/106), no TOD path; cpnet-z80 server.asm fnctab routes BDOS 104/105 to neterr spec-faithfully; cross-checked all 3 CP/M 3 BIOSes (cpmsim/picosim/imsaisim) DO seed from host RTC at BIOS TIME, but both MP/M XIOSes read only GETSEC for minute-edge with 4 other sub-field constants absent — unfinished copy-from-skeleton, not architectural. Compupro NETDATE claim retracted as confabulation (no source). Path 1 (Function 66/67 + non-reserved FMT 128-255) chosen as DRI-blessed extension mechanism. Counter-design evolution within #103: 32-bit (2.72yr wrap, recent epoch workaround) -> 64-bit (kills wrap) -> 48-bit (fits BCDEHL, atomic register-packed read, 178k yr headroom, Unix epoch). Existing 32-bit BIOS CLOCK vendor extension at 0xDA56 widened in place via 4-way A-dispatch (A=0/1 legacy 32 DE+HL, A=2/3 new 48 BCDEHL); storage 6 bytes at 0xFFFA-0xFFFF. Issue tree: #103 MP/M XIOS SCB seed scoped to bnkxios-net-2.mac only / #104 rcbios CLOCK widen / #105 cpnos parity / #106 TODSRV.COM master service / #107 snios_get_tod slave seeding. rc700 commit 91d8a14 (timeline + prompts).)

## 2026-06-14 — INIR PIO-B Step 2+4 implementation

> we are currently trying to get inir pio b working

After laying out three paths forward in chat (hand-rolled asm / INI+CKS-fold / ring-shrink-TPA-grow / skip-2nd-drain), user picked **1+3**: hand-rolled asm `transport_pio_recv_block` AND bundle ring-shrink + TPA-grow layout migration in same commit.

> compare bytes received by mame with bytes sent by mpm
> do you need to inspect what mpm is doing?
> can you ask mame what the cpu is doing? It may be stuck on the INIR instruction, and you can inspect the registers to see if they are as expected
> save all your findings and go back to the working configuration. I still want the autoload dma

(-> Wire-level byte trace via cpnet_bridge logerror to /tmp/cpnos_dir_bridge.log showed slave received correct bytes through EOT of 41-byte response, then silent. Confirmed mpm-side inspection not needed (slave-side hang). Then ran cpnos-polypascal-test-trace target which produces /tmp/z80_trace.txt with full instruction trace; debugger inspection pinpointed PC=0xF301 dead-loop at _resident_handoff (netboot returned 0), 17 isr_pio_par fires with 2 going to drop path (12 % ring overflow). Root cause: ring-shrink (256->16) and INIR are coupled -- INIR drains data direct to msg, bypasses ring; without INIR data flows through ring and 41-byte bursts overflow 16 B. In MAME no working configuration exists for the bundle. PARKED Steps 2+4 + layout migration; shipped only Steps 0+1 (autoinit DMA strip 9592c2d + Step 1 scaffold 50cc0bf). Working tree reset to HEAD; polypascal-test PASS 53.61 s confirms autoload DMA + Step 0/1 baseline green. Session writeup committed as d724796.)

---
2026-06-23 (session restart after crash)
> machine crashed. where were we?
> continue

---
2026-06-23 (continued)
> 236+237
> continue
> continue. stopping not relevant anymore

---
2026-06-25 (dcc corpus investigation)
> for those tests where dcc is faster than clang investigate why?
> for ">2B " execution probably hung. look at pc
> investigate "The one actionable compiler gap (for llvm-z80): loop strength reduction — arrays indexed by a loop variable should be transformed to pointer-increment form. " thoroughly
> fix "     tr: Illegal byte sequence"
> 3 is because dcc does not support a specific conversion? investigate 1+2
> what do you need me to answer?
> document your findings fully

> [autoload SEM702 font] jeg tænker det er fint den bliver en del af payload, bare pas på det ikke ramler mod barrierer
> er define_sextants optimal maskinkode?
> du burde kunne se kildetekst for maskinkoden
> ser ud til hl er gemt i iy via stakken, kunne det ikke bare være blevet dér?
> kunne hl ikke bare være gemt på stakken med push-pop uden at mellemlande i iy?
> jatak, især at sp er ukrænkelig (det vil jeg gerne følge op på senere)
> analyse, raise issues and tasks, summarize and commit.

> [QR/font] hvis vi omkoder roa327 på denne måde hvordan komprimerer xz0 så?
> det er kun roa327 (direkte erstatning). Jeg vil gerne have den fulde font - eftersom der kun er defineret 11 linjer (check) kan vi måske komprimere yderligere?
> passer github.com/ravn/rc700 i qr?
> bemærk det skal med i den komprimerede payload, det giver måske mere plads
> nej, jeg vil gerne se om vi kan redde nogen bytes et sted så der er plads til v2
> [URL valg] det faktiske (github.com/ravn/rc700-gensmedet) — men bemærk: vi kan ikke læse fra charprom i det rigtige system (SEM702 = direkte 1:1 ROA327-erstatning, selvforsynende)
> hvorfor "12c: ld e,a / 12d: ld a,e"?
> fiks byggeprocessen
> ved test start uden diskette, så skulle qr koden blive vist med fejlbesked
> der kan også være kode at hente andre steder i autoload
> er denne "sw >>= 1" noget som clang eventuelt kunne have fundet selv?
> noter i "LSR is harmful" at vi har en usecase på at det kan gavne
> tilføj også ved siden af b21
> please add a failing test for this scenario
> [aspect] a  (fix layout to true aspect)
> vis screenshot  (×2)
> jeg vil gerne have qr koden nederst til højre
> merge
> videoaspektet er forkert - skærmshots ser widescreen ud, monitoren er 4:3
> er opsætningen forkert med antal linjer pr tegn?
> crt sender et 50 hz ntsc signal
> bruger vi midpoint par lige nu?
> ja (fix MAME layout to true RC752 230:165)
> RC700 familie: rc701/702/703; RC701 andre porte + ingen semigrafik; PROM-navne
> analyser pdf i linket (RC702 Testprogrammer RCSL 42-i-1495)
> ja (udvid memory-note med RC701→RC702-forskelle + ref [8])
> undersøg RC703_Div_BIOS_typer-disken (Bits:30003297) for ny viden
> ja (bevar system-spor + README + memory-note)
> undersøg BDS C 1.50-disken (Bits:30005324) for ny viden
> rc702e kan dække flere varianter — se om binært identiske (→ identisk, samme kilde)
> undersøg Bits:30003294 (RC703_8051ASM) — muligvis noget interessant (→ ny RC703 rel 1.1)
> analyse, raise issues and tasks, summarize and commit.
> merge
> hvad er verify_seek?
> commit
> rekonstruér rc703-rel11
> hvad har ændret sig før og efter 1.1
> debug information kan være rester fra uinitialiseret link
> kunne ram-residue stamme fra et af programmerne på disken?
> dokumenter i projektet
> undersøg Bits:30003296 for ny information
> det er nok, tilføj grundig dokumentation
> er der ny viden i den rob358.mac du fandt?
> analyse, raise issues and tasks, summarize and commit.
> claude løb tør for tokens, kan du fortsætte?
> dcc er opdateret upstream
> opdater vores klon af dcc
> genevaluer zsdcc+clang+dcc sammenligning
> åben i browser
> undersøg hvorfor dcc er hurtigere end clang
> vi fandt ud af at autoboot eller lignende med lua sløvede for meget
> you need to send a cpnet packet
> is there a valid function codee ofr exactly this purpose?  A failing login would be fine
> er du sikker på det er pio i begge ender?
> er du sikker på det er pio i begge ender både mame og bridge?
> ja
> læg det til side som en kendt fejl for nu og tilføj al relevant informatino til projektet
> check rcbios virker med clang
> this worked earlier today :-/
> has the fdc code altered in mame
> trailing d is debug version
> det virkede før vi begyndte at kigge på sdcc bygget af rcbios
> rebuild everything including disk images and try again
> hvad bruger autoload som bios?
> det kan være en gammel mame med mine fdc rettelser der er blevet overskrevet
> go back to an earlier build of rcbios from yerstersay and verify it
> gem i projektet og forbered på genstart

## 2026-07-05

nyt mål: clang skal kunne bygge fulde CP/M programmer med et runtimebibliotek i produktionskvalitet. Undersøg z88dk ez80clang-understøttelse med z88dk runtime og lav en plan.

## 2026-07-06 (ez80clang code-quality oracle)

> vis sweep
> Vis sweep i browser
> analyser, opsummer, lav issues og opgaver, commit
> åben 120 i browser
> hvem har skrevet rt_helpers.c?
> jeg vil gerne have ez80clang tilføjet som et oracle før vi kigger på 120
> hvorfor er 32-bit hjælperne ikke integret?
> hvad KAN ez80clang faktisk nu hvor der kun er adl 24-bit
> burde vi have bygget ez80clang specifikt for z88dk?
> jeg ønsker kun ez80clang som sammenligningsorakel på kodekvalitet
> slå de fejlende ez80clang kørsler fra og lav et issue på at fikse dem
> open sweep in browser
> write docs and commit
> nu samle sammen og sørge for at alt er committet

## Session 2026-07-06 (Opus): rcbios -flto boot-hang — root cause, fix, robustness
- "der var et problem med at rcbios ikke bootede i mame. undersøg om stadig er tilfældet, indsamle info til opus"
- "det kan være at det seneste optimeringsarbejde har fjernet vigtig kode uden vi har opdaget det"
- "can we trigger if the sp is set to a region we do not want it to be in?"
- "mit gæt er at der er kode der er blevet optimeret væk ... at vi skal hinte at en given metode er vigtig"
- "fortsæt analysen" / "det har du vist fundet ud af før?"
- "undersøg grundigt hvordan dette problem kan løses og lav en plan"
- "jeg vil gerne have færrest mulige overraskelser hvis man slår compilerflag til. senere: kigge på om der kan spares mere hukommelse ved at udnytte lto bedre"
- OUTCOME: root cause = -flto mis-placed .boot_data (confi/conv) + .bios_jt (CP/M jump
  table) via failed per-file linker matchers -> relocate_bios copied garbage into CFG ->
  bad CTC -> FDC hang. FIX: section attrs. ROBUSTNESS: link-time ASSERTs (fire on
  regression), .cflags fingerprint (flag toggle forces rebuild, kills stale-.o false PASS).
  Both compilers boot A>. clang 5906 B. -flto kept (user choice) + guarded.
  PARKED: exploit LTO for more size savings.

## Session 2026-07-09/10 — sieve gap: Z80SinkColdLoopIV + Z80PinLoopPointer (#256/#250/#251)
- "hvor var vi?" / "mål igen, ntvcm kør fuld hastighed" / "byg fra kilde" / "begge" / "husk du har kildetekst til compileren"
- "dokumenter det grundigt i projektet, samt på 250"
- "opsummer i projektet, analyser og opret issues og noter efter behov, commit"
- "aktiver memory systemet for alle repos" -> "memory kræver betaling ... det vil jeg ikke nu" (use tasks/memory/ instead; no store_memory)
- "gem i projektet og gør klar til /clear"
- OUTCOME: Authored two opt-in default-OFF backend passes. Z80SinkColdLoopIV
  (-z80-sink-cold-loop-iv, M3): sinks cold-only LSR IVs back into the taken
  branch -> sieve -2.3% clean, E/TTT/TM +/-0%, all correct; red-green lit test;
  full Z80 suite 183 PASS + 5 XFAIL; production byte-identical. Z80PinLoopPointer
  (-z80-pin-loop-pointer + HLReg class, M5): kill loop optimal in isolation but
  net-regresses sieve +1.4M T-states (scan-loop regalloc cascade) -> stays
  opt-in. Filed #256 (M3 cold-IV hoist), commented #250 (M5 pin data) + #251
  (HLReg cross-ref). Default-on RESERVED for user. Writeup:
  llvm-z80/tasks/session-2026-07-09-sink-cold-loop-iv.md. Memory:
  tasks/memory/reference_sieve_gap_passes.md.

## 2026-07-11 — Dhrystone three-way (sdcccall 1 lane) + issues
Prompts: add sdcccall(1) lane to Dhrystone suite; investigate how sdcccall1 is
used; minimal zcc+sdcccall1 example; add three-part test to compiler suite +
table in readme.md; no hardcoded abs paths in committed files; "dokumenter,
analyser og lav issues og commit"; push; wrap up.

Delivered:
- z88dk (branch rc700-gensmedet-1, PUSHED 38673f713a): dhrystone21 `sdcccall1/`
  lane (Makefile generates a PATH shim from `$(shell command -v z88dk-zsdcc)`,
  no hardcoded path), `compare.sh` three-way harness (bash-3.2 safe), `readme.md`
  three-way table; plus prior `c8e69aed1a` (intrinsic_label wire + Dhrystone lane).
- Three-way @4MHz/20000 runs, all 20/20 self-validated: llvmz80 -O2 8461 cyc/run
  (0.2691 DMIPS); sdcc --sdcccall 1 11044 (0.2061); sdcc --sdcccall 0 12158
  (0.1872). Register convention closes only ~1/3 of the gap; llvmz80 lead is
  inlining + fewer IX frames, NOT the calling convention.
- Issues filed (own forks): ravn/z88dk#24 (zcc drops --sdcccall, never reaches
  zsdcc), ravn/z88dk#25 (dhry.h forces %f converter under -DPRINTF though %f is
  TIMEFUNC-only -> float link failure on llvmz80), ravn/llvm-z80#257 (three-way
  tracking + codegen candidates, perf marked as hypotheses).
- Writeup: llvm-z80/tasks/session-2026-07-11-dhrystone-sdcccall-three-way.md
  (PUSHED 6c0af4cec12c on main).
- Deferred SQL todo `llvm-x86-16bit-cpm86`: whether LLVM X86 "16bit-mode (i8086)"
  yields genuine 8086 output (for CP/M-86) or only 386-real-mode. Do-not-start.

## 2026-07-23 (newlib llvmz80 Phase A + B)
- hvor var vi? [summarized: newlib -clib=sdcc_ix/iy support for clang-z80; Phase A+B pending]
- ja (proceed with Phase A + B)
- gem i din hukommelse at timeout ikke findes på macos [already covered by reference_macos_timeout.md; noted I broke my own rule]
- husk clang gør dobbelt job for både ez80clang og llvmz80 [new memory reference_clang_double_duty_ez80_llvmz80.md: both define __clang__, gate llvmz80 branches on __LLVMZ80]
[Phase A DONE: variant=sdcc_iy, matrix green (classic 22P/1S/2X, sdcc_iy 15P/9S/1X). Correction: sdcc_iy CLIB links the sdcc_ix worker archive (only --reserve-regs-iy differs). Phase B __preserves_regs audit = GO for exercised surface: clang's only callee-saved GPR is IX; audited 44 IX-touching linked modules of a printf/malloc/atoi build — no public entry leaks IX (_printf push/pop ix; _fflush_fastcall ex(sp),ix; internal helpers hold FILE*/FDSTRUCT* in IX only within newlib chains). New memory reference_newlib_sdcc_iy_uses_ix_archive.md.]

## 2026-07-23 (continued — Phase C)
- ja, gå videre med Phase C [DONE: compiler.h __LLVMZ80 mapping (proto+common) + cpm.cfg newlib_ix/newlib_iy CLIB lines (-compiler=llvmz80, no ucpp -D__SDCC choke). Closes #7 (attr) + qsort __smallc ABI (validated: mul-free comparator sorts 1 2 3 4 5 7 8 9). Matrix classic 22P; newlib_iy 18P/6S/0F (was sdcc_iy 15P/9S). Harness: run_matrix default classic+newlib_iy; variant-aware skips; fixed runtime_strerror.sh rt->rt.com bug. z88dk commit 3ad4856ee4.]
- forklar "runtime_long FEJLER (integer-helper-gap, ikke i skip-listen)" [explained: clang emits gcc-style __divsi3/__modsi3 for 32-bit long div/mod; newlib lacks them; passed on sdcc_iy only because __SDCC ucpp routes long math to newlib-present symbols; wasn't yet registered as a skip so showed as hard FAIL until classified. New memory reference_newlib_integer_helper_gap.md; corrects plan "bridge disappears entirely" claim.]

## 2026-07-23 (continued — integer-helper provisioning + z88dk newlib signed-mod bug)
- jatak [proceed with integer-helper fix, approach B recommended]
- lav en plan først [presented phased plan: reuse thin bridges over newlib-bundled l_* cores + llvmz80_imath.lib + CLIB wiring]
- jatak, husk grundige tests [built llvmz80_imath.lib (__divhi3/__divsi3/__udivqi3/__mulsi3); thorough tests across widths/signs/opt-levels caught: (1) missing __udivqi3 at -Oz, (2) missing __mulsi3 (long*long fails on classic too), (3) SIGNED 8/16-bit mod WRONG on newlib (+5 vs -5)]
- er det en fejl i z88dk? test med dets egne compilere? [YES — stock sccz80+newlib and sdcc give +5; sccz80+classic gives -5. Genuine z88dk newlib bug, not clang]
- forbered en bugrapport på mit eget repo [investigated: root cause = stale prebuilt newlib libs (2026-03-26) predate upstream fix af5630797c (suborb 2026-06-28)]
- lad os antage z88dk newlib-fejl, paritet med z88dk godt nok, tilføj fejlende men ignorerede testcases [DONE: xfail_signed_mod.{c,sh} (PASS classic -5, XFAIL newlib +5, FAIL if diverges from both) + BUG_newlib_signed_mod.md. imath.lib provides all clang integer helpers; qsort/intdiv/long PASS. Matrix: classic 23P/1S/2X, newlib_iy+ix 21P/3S/2X, 0 FAIL. z88dk commit 7aedcf407a.]

## 2026-07-23/24 (upstream merge into ravn/z88dk + native lib rebuild + signed-mod FIXED)
- er det en fejl i z88dk? test med dets egne compilere [YES: stock sccz80/sdcc reproduce +5 on newlib; sccz80 classic correct -5]
- forbered en bugrapport på mit eget repo [investigated: stale prebuilt newlib libs predate upstream fix af5630797c (suborb 2026-06-28)]
- lad os antage z88dk newlib-fejl... tilføj fejlende men ignorerede testcases [xfail_signed_mod.{c,sh} + BUG_newlib_signed_mod.md]
- betyder det at hvis jeg genbygger libs så er alt i orden [proxy-verified: fresh classic (same source) fully correct -> rebuild should fix]
- jeg vil gerne hente z88dk upstream ind i ravn/z88dk og genbygge [merge: 213 upstream commits, 3 conflicts resolved (.gitignore/newlib-z80.lst/stdlib.h took upstream's redesigned qsort), all ravn work preserved, safety tag]
- hvorfor kræver z88dk-zsdcc docker? [it doesn't — native arm64 binary; CLAUDE.md note stale. Corrected.]
- ja, følg med [native rebuild: fixed ravn strtol.asm non-IX bug; make clean+TARGETS=cpm/z80+install; newlib cpm rebuild -> SIGNED-MOD FIXED (newlib -2/-5/-4 correct for llvmz80 AND sccz80). newlib_iy all green 22 PASS. 2 classic regressions surfaced (qsort ABI, strerror link)]
- b [commit progress: strtol fix + BUG RESOLVED + FOLLOWUP doc. z88dk commits cff2e601b1, 1045678be2]
- lav separat issue på regressionerne [ravn/z88dk #33 created (qsort comparator ABI); commented on existing #32 (strerror, pre-existing). Follow-up doc references both.]
- fortsæt newlib arbejdet [fixed the 2 deferred classic clang regressions: #33 qsort (stdlib.h __LLVMZ80 reversed-arg alias __qsort_llvmz80->_qsort via __asm label + __smallc comparator type) and #32 strerror (added __strerror_table.asm to llvmz80.lst -> z80_crt0.lib; z80nm proved the old "buildcrt glob" comment was wrong, module was never in the lib). Bonus: bsearch gap closed upstream -> retired xfail_bsearch to runtime_bsearch (PASS classic+newlib). Rebuilt z80_crt0.lib + newlib cpm libs. Classic 24 PASS/0 FAIL, newlib_iy 23 PASS/0 FAIL. Commit 9e13c271c2. Closed #33 + #32.]
- analysér, opsummér og lav issues og commit [analysed remaining newlib_iy skips; root-caused 2 genuine gaps (compiler-independent) and filed ravn/z88dk #34 (disk FILE* — CP/M newlib target has no file-open driver, asm_target_open_p1/p2 undefined; sccz80/sdcc/clang all fail) + #35 (newlib variadic %f drops clang IEEE-754 double, no __LLVMZ80_IEEE_PRINTF route for newlib stdio, Phase D). Cited both in run_all.sh skip reasons. classic printf_ieee skip + xfail_tmpfile judged NON-gaps. z88dk commit 7ddbff6964; memory reference_newlib_remaining_gaps_file_printf added.]
- #35 [WIRED newlib IEEE-754 %f printf. 3 gotchas solved: (1) split __mulsi3 into own TU in llvmz80-intrt so softfloat archive shares it on-demand with newlib imath (no ___mulsi3 dup); (2) per-clib shim -- classic npf_printf.o bakes _sgoioblk via stdout/putchar macros, so built a newlib-headers copy llvmz80_printf_newlib.lib linked before the archive; (3) the __LLVMZ80_IEEE_PRINTF block was silently inside #ifdef __ZXNEXT in _DEVELOPMENT stdio.h -> moved outside. classic 25/0, newlib_iy 24/0 (printf_ieee skip->PASS). z88dk cbbcc50031.]
- forklar #34 / undersøg grundigt + lav plan + tjek eksisterende issues [Investigated newlib fopen: asm_vopen delegates to asm_target_open_p1/p2 hooks that NO z80 target implements (tree-wide dormant abstraction since "Oct 2014" header; git -S = 0 impls). Not CP/M/clang-specific (rc2014/yaz180 diskio = raw block drivers). It's the newlib "last mile" aralbrec acknowledged in upstream z88dk/z88dk#1426 (closed FatFs-wrapper alt); no open upstream issue. No dup on ravn/z88dk. Decision: UNSUPPORTED for now.]
- ja, opdater #34 grundigt + marker uunderstøttet [Posted thorough architecture+provenance comment on ravn/z88dk #34; retitled [unsupported-for-now], labels wontfix+enhancement. Use classic clib for CP/M files. Memory reference_newlib_remaining_gaps_file_printf updated; run_all.sh skip reason reframed. Staged for possible upstream filing after maintainer confirms direction.]
- åben upstream z88dk issue om #34 (status + AI-assisted impl-tilbud), plads til min indledning [User wrote intro (llvmz80/newlib file-support gap, sdcccall1 vs classic bridges, offer AI-assisted CP/M impl). Filed z88dk/z88dk#3022 with intro + technical context (asm_target_open unimplemented tree-wide) + 2 questions. Cross-linked on ravn/z88dk #34. First upstream z88dk filing.]
- tilbage til z88dk rc700-platform: hvad kan den nu? + tilføj oversigt + clock-eksempel? [Surveyed z88dk +cpm -subtype=rc700: IMD floppy output, classic clib (disk FILE* works), 80x25 console + loadfont, gencon6 semigraphics (plotpixel/pointxy/respixel/xorpixel), RS232 SIO-A to 38400, clock() 50Hz, games lib. Added libsrc/target/rc700/README.md (z88dk convention). Standard clock demo = examples/graphics/clock.c (graphics.h+clock()); VERIFIED builds for rc700 -> clock.com+clock.imd. Commit 382a5ce71b.]
- rcbios 32-bit clock: opløsning ikke nok til epoch, kun forskelle / cpnos-server-tid-demo / rc700 demo skærm-RAM direkte? [Verified: rcbios RTC rtc0/rtc2 (0xFFFC/0xFFFE) = 50Hz (20ms) boot-relative tick counter, wraps ~2.72yr -> diffs only, not epoch; wall-clock comes from CP/NET server under CP/NOS (demo exists). Saved memory reference_rcbios_rtc_counter_diffs_only. rc700 gfx/console are MEMORY-MAPPED at 0xF800: gencon6 plotpixel does vpeek/plotc read-modify-write of block-graphics chars in VRAM directly (via pixel6.inc + textpixl table), NOT BDOS char output.]
- har vi issue på alle rc700 floppy-formater? lav lokalt issue [No existing issue anywhere. Root-caused: appmake rc700_spec (cpm2.c:1854) is uniform 9x512 MFM = only tracks 1-35; can't express RC702 mixed-density Track 0 (FM 128 side0 + MFM 256 side1) since disc_spec has single sector_size/encoding; and no 8" format at all -> emitted .imd not bootable RC702 disk. Filed LOCAL ravn/z88dk #36 (enhancement), cross-linked in rc700 README caveats. Not upstream per user.]
- kommentarer på #3022 / gencheck "newlib=sdcccall(1)" / sikr korrekt z88dk-arkitektur-opfattelse [suborb+feilipu responded on #3022: classic is the way forward, newlib deprecated/compat-only, newlib file support NOT wanted (#34 stays), neither lib is sdcccall(1) (register passing = __z88dk_fastcall), sdcccall(0)+callee/fastcall beats per-call swapping. RE-CHECKED the sdcccall(1) claim empirically: user was substantially RIGHT (commit 8fec011 verified) -- newlib ships _callee/_fastcall variants clang calls directly (0 ex-de-hl adapters) vs classic's libsrc/l/llvmz80 adapters; only the LABEL "sdcccall(1)" was imprecise (mechanism = __z88dk_callee/fastcall), compatible with suborb -- no real contradiction. llvmz80 newlib support for today's surface COMPLETE (24 PASS/0 FAIL). Saved reference_z88dk_direction_classic_not_newlib; corrected my earlier "premise wrong" overstatement.]
- verificér qsort-fix + persistér benchmark (1+2) [Verified: CP/M newlib __CLIB_OPT_SORT 1->2 (shellsort->quicksort, template config_clib.m4:470 not the generated .inc) cut isolated qsort 125.3M->93.2M (-26%) for +194B, output-verified r=2457819; reverted to shellsort default (z88dk decision, not shipped). Persisted: tasks/benchmarks/llvmz80-clib-speed-2026-07-26.md + bench_lib.c + memory reference_llvmz80_clib_speed_benchmark. Verdict: no single clib winner (classic qsort faster, newlib sprintf faster, string tie, newlib ~half size).]
- lad math (libm + math.h) være kendte fejl [Verified 2-layer gap: <math.h> won't compile under llvmz80 (_FLOAT16_T block typedefs _Float16 reserved keyword, z80-unsupported; guard fix known but NOT applied) + libm not callable even guarded (_sqrt_fastcall native float format, __fixsfsi absent). Filed local ravn/z88dk #37 [unsupported-for-now] wontfix+enhancement; README + memory updated. clang doubles use softfloat+mathf64 not newlib math. Left as known gap like #34.]
- MAME rc700 skærmfarver forkerte, jbox bedre (screenshot) + også kanten + se clock køre længe fuld hastighed [Sampled jbox ref (PIL): bg #4F2509 (79,37,9) dark brown, fg #C49B47 (196,155,71) soft amber -- MAME's 0xC06000/0xFFB400 was too bright/saturated. Fixed rc702_palette() (rc702.cpp) + layout border (rc702.lay), rebuilt (SUBTARGET=regnecentralen), re-snapshot clock verifies match. ravn/mame-rc702-rc759-rc750 commit ffca0712; rc700-gensmedet doc 31c7ec5; memory reference_rc702_mame_palette_jbox. Launched clock full-speed (-nothrottle) in background for watching.]
- vi har modtaget feedback på vores mame pr [PR #15805 mamedev/mame: maintainer pmackinlay vil merge as-is, bad kun om rebase (screen_device-konflikt). Rebasede 3 rc702-commits på upstream/master (var 115 bagud); konflikten var netop den nævnte ændring: upstream har fjernet SCREEN_TYPE_RASTER-arg fra SCREEN()-makroen -> ny idiom `SCREEN(config, m_screen);` (raster default). Byggede driveren lokalt (OSD=sdl SOURCES=rc702.cpp) OK, force-pushede med lease. CI står action_required (venter maintainer-godkendelse for ekstern bidragyder).]
- 2 [Valgte CI-overvågning; afklaret uden polling at alle 4 kørsler er action_required = kræver maintainer-approval, intet at polle.]
- kør ppas test i cpnos [make cpnos-polypascal-test: fejlede først på manglende z88dk-zx0 (byggede den i z88dk/src/zx0), derefter på 'Unknown slot option cpnet_bridge' -- regnecentralend-binæren (31 jul) er bygget fra den rene PR-branch og mangler cpnet_bridge (kun på master). Afbrudt af bruger.]
- kør polypascal primes test i ren cp/m mame, ikke cpnos [Omdirigeret til rcbios-vejen (cpnet/polypascal_pio_test.sh); afbrudt af bruger igen.]
- kør rcbios i mame [make mame-maxi: byggede clang BIOS 5918 B, patchede A:-disk, startede regnecentralend rc702 -window; kørte 79 s @ 96%, exit 0. ROM-advarsler roa375.ic66/prom1.ic65 WRONG LENGTH (binær=ren-PR-branch ROM_START vs nyere roms/). Bruger: alt i orden.]
- to do later: Printer support i mame så output fanges når SIO-B ikke driver debug-I/O [Tilføjet backlog-post i tasks/todo.md.]
- mangler vi noget? [Løse ender: mame-repo tilbage på upstream-rc702-clean; prompts.md opdateret; workspace commit-push afventer bruger-ok pga. submodul-pointer-bumps.]

## 2026-08-06 (assume MAME PR merges — post-merge plan)
- vi antager vores mame pr går igennem [User unavailable; worked autonomously. Verified PR #15805 (mamedev/mame) is OPEN + all CI GREEN (rebase cleared action_required), waiting on maintainer merge. It already carries 560-col fix + jbox palette + pio_port slot at src/mame/regnecentralen/pio_port/. Mapped fork-only residue: (A) local-only clang ROM hashes+warning-screen (never upstream), (B) generic upstream candidates z80pio check_interrupts #13 + set_mode + luaengine_mem mame#10, (C) rc702 follow-ups sem702 + 4KB PROM jumper, (D) cpnet_bridge host-socket device stays fork-only (biggest local dep, powers cpnos-polypascal-test). Flagged path divergence: fork moved pio_port to src/devices/bus/rc702/ + added cpnet_bridge there vs PR's driver-local path -> reconcile on post-merge rebase. Wrote tasks/mame-post-pr-merge-plan-2026-08-06.md.]

## 2026-08-07
- gør claude.md mere koncis [Omskrev CLAUDE.md 381->~150 linjer. Beholdt alle HARD-regler + konkrete durable fakta (størrelser, SW1-bits, build-kmd, C-std-ruter, 16-bit-int-fælde); kollapsede session-log/FIXED-bug-writeups/density-tabel til pointers mod tasks/-filerne.]
- vi skal kigge på rc700 platform support i z88dk [Undersøgte +cpm -subtype=rc700. Bruger valgte fokus: llvmz80-ruten. MILEPÆL: byggede+installerede rc700.lib nativt (var ikke bygget i dette checkout -> "file not found: rc700.lib"); `zcc +cpm -subtype=rc700 -compiler=llvmz80` bygger nu på niveau med SDCC (samme-størrelse 7192 B .com + .imd for stdio-hello, med eksplicit -Cz+cpmdisk -f rc700-8dd --container=imd). IKKE byte-identisk: adskiller sig i præcis 1 byte i _main -- return 0 i DE (clang, ld de=11) vs HL (sdcc/classic, ld hl=21), den dokumenterede HL/DE-return-ABI-forskel; alt andet ens fordi llvmz80 genbruger den klassiske clib via bridges. Konsol = direkte video-RAM 0xF800 via generic_console (ikke BDOS) -> ntvcm kan ikke verificere output, kræver MAME rc702. A/B-fejl i løkke var cwd-artefakt (zcc skriver mellemfiler i cwd).]
- jeg vil gerne forstå hvordan z88dk mapper grafik til rc700 (semigrafik vha tegn) [Forklarede gencon 2x3-sekstant-modellen: 160x75 pixels over 80x25 celler, 64 glyffer i chargen, read-modify-write pr. pixel via textpixl-tabellen (baglæns tegn->mønster-opslag), lagdeling graphics.h -> pixel6.inc -> generic_console vpeek/printc -> video-RAM 0xF800. rc700-specifikt = kun textpixl6.asm + generic_console.asm; resten delt gencon-kode.]
- har du en liste over snesevis af tekst-only maskiner [Trak listen fra textpixl*-tabeller: ~36 targets i gencon-familien; rc700's præcise textpixl6 (2x3) deles med 15 peers (ace,alphatp2,alphatro,aquarius,bondwell,gal,nascom,pc6001,phc25,spc1000,super80,trs80,vg5k,vio,vti). Korrigerede "text-only": nogle (c128,gb,lynx,zx,zx80,aquarius) har rigtig bitmap; textpixl = "kan tegn-semigrafik", ikke "er tegn-only".]
- skriv rc700 grafik-eksempel + 3 forslag (bruger: alle tre gode) [Skrev tre eksempler i z88dk/examples/rc700/ (ny mappe, adresserer README-caveat): sine.c (sin/cos+akser, heltals-LUT), mandelbrot.c (Q6.10 fixed-point, tungt heltals-backend-workout), ball.c (animeret, circle/uncircle + clock()-timing). Alle rent heltal -> bygger under BÅDE sccz80 OG -compiler=llvmz80. Verificeret: 6/6 builds OK for rc700 (.com+.imd). + examples/rc700/README.md. Runtime kræver MAME rc702 (video-RAM-konsol, ikke BDOS).]
- kør sine i mame og tag et snapshot [Leveret (sccz80): sine+cos+akser+ticks renderer korrekt i MAME rc702, snap i scratch/sine-demo/snap/sinescc.png. Undervejs 3 fund: (1) z88dk-.imd afvises af RC702-BIOS på B: ("Bdos Err Bad Sector") -- track 0 skal være mixed-density FM26x128/MFM26x256, z88dk skriver uniform MFM15x512 (=#36; appmake disc_spec er uniform, ingen per-track densitet). Workaround: cpmcp sine.com ind i kopi af ægte boot-disk (korrekt track 0) -> B:SINE loader. (2) llvmz80-build renderede blank/kun 1 primitiv; sccz80 renderede alt -> llvmz80 MISCOMPILERER <graphics.h>-kald (__smallc __z88dk_callee-konvention). (3) getchar() efter tegning pager grafik ud (_GFX_PAGE_VRAM); brug getk() (ikke-blokerende). Rettede sine.c+mandelbrot.c til getk().]
- vi skal have zcc til at generere 8" format direkte (B: er #36 ikke blocker) + cpmtools skal kende formaterne [Redirect. Diagnose: track 0 mixed-density ER påkrævet også for B: data-disk (BIOS format-detektion). To spor: (A) z88dk appmake: tilføj track-0-densitets-override til disc_spec + disc_write_imd (i dag uniform); (B) cpmtools diskdefs for rc700-*. PLUS nyt spor (C) llvmz80 __z88dk_callee graphics-miscompile. Afventer bruger-prioritering.]
- kig på #2 (manglende diagnostik) / saml / opret begge issues [Bug-analyst-pass på graphics-miscompilen. Root cause #2: clang/lib/AST/Type.cpp AttributedType::isCallingConv() udelader Z80/SDCC-CC-kinds -> getCallingConvAttributedType() null -> konflikt-guard i SemaType.cpp:~8385 fyrer aldrig err_attributes_are_not_compatible -> to CC-attributter kollapser lydløst til den sidste. Root cause #1: ingen clang-z80-CC udtrykker __smallc __z88dk_callee (venstre->højre push + callee-clean); bevist af plot_callee.asm pop-rækkefølge + g_both==g_callee. FILED (bruger go-ahead): ravn/llvm-z80 #281 (diagnostik/korrekthed) + #282 (manglende konvention), krydslinket. Repro: tasks/upstream-5bug/z80_smallc_callee_combine.c. Ingen fixes foreslået (file-bugs-not-fixes).]
- fix 281 - ukendte kombinationer skal give fejl [FIXET på ravn/llvm-z80 branch fix-281-conflicting-cc-diagnostic (ikke pushet). clang/lib/AST/Type.cpp: AttributedType::isCallingConv() manglede de 5 Z80/SDCC-CC-kinds (SDCCCall, Z80AllReg, Z80FastCall, Z80Callee, Z80SmallC) -> getCallingConvAttributedType() null -> konflikt-guard i SemaType.cpp fyrede aldrig. Tilføjede dem -> modstridende CC-kombinationer giver nu err_attributes_are_not_compatible (som alle andre mål). Tilføjede også Z80/SDCC-navne i getNameForCallConv() (ellers tom besked i release). Ny test clang/test/Sema/z80-conflicting-callconv.c (PASS). Alle 11 z80-clang-tests grønne; x86-mekanisme intakt. KONSEKVENS: __smallc __z88dk_callee (graphics.h) er nu HÅRD FEJL under llvmz80 indtil #282 løses.]
- undersøg #282 grundigt og lav en plan / komposition-mekanisme / tilføj til issue og start [Undersøgte: konventionerne er ortogonale akser (order/cleanup/reg-placering/preserves_regs). Nøgle-constraint: ABI-akser (order/cleanup) SKAL i funktions-typen (indirekte kald via funktionspegere, fx qsort-komparator) -> må være CallingConv, ikke ren decl-attr som preserves_regs. Plan: aksekodet CC + clang-komposition-lag; #281=samme-akse-konflikt-fejl, #282=forskellig-akse-komposition. Plan-doc: llvm-z80/tasks/plan-2026-08-07-composable-z88dk-conventions.md. Postede design til #282. STARTEDE Fase 0-2 (backend): ny Z80_SmallCCallee=133 (L2R+callee), isSmallCArgOrder()-helper + isCalleeCleanup + classifyArg + getRegsForCC afkoder akser; byte-identisk for eksisterende CC'er; ny lit-test z80-smallc-callee.ll beviser kompositionen (kaldsted: L2R push + ingen caller-clean; callee: EX-trick). Branch fix-282-smallc-callee-composition (off main, uafhængig af #281). Fuld Z80-backend-lit 0 fail. STOP-punkt før Fase 3 (clang-komposition, den svære/usikre del).]
- go (fortsæt til Fase 3: clang-komposition-lag for #282) [Flettede først #281-grenen ind i fix-282 (--no-ff): kompositionen genbruger #281's konflikt-diagnostik-sti, så Fase 3 bygger oven på den. Implementerede clang-komposition-laget: ny frontend-CC CC_Z80SmallCCallee (Specifiers.h); composeZ80CallingConvs() i SemaType.cpp komponerer smallc+callee->cc133 ved konflikt-punktet (ellers uændret fejl for ægte samme-akse-konflikter, ordens-uafhængigt); CGCall getCallingConventionForDecl håndterer begge decl-attrs->cc133 + toLLVMCallingConv-mapping; getNameForCallConv/ItaniumMangle/MicrosoftMangle/TypePrinter/Z80.cpp checkCallingConvention udvidet. Nøgle-indsigt: handleCallConvAttr returnerer tidligt for hasDeclarator -> type-niveau-komposition (handleFunctionTypeAttr) er det rette hook. Opdaterede #281-Sema-test (smallc+callee er nu OK/komponerer, ægte konflikter forbliver fejl) + ny CodeGen-test z80-smallc-callee.c (verificerer cc133 på def+kaldsted+funktionspeger). Byggede clang, kørte tests.]

## Session 2026-08-07 (graphics HL-return + clock() 32-bit return + benchmark)
- claude was looking at whether __STDC_ABI_ONLY is still needed for rc700 graphics / now that the calling has been fixed
- er problemet løst? Virker demoen nu?
- lav gerne en lille makefil så du kan huske det til senere
- rc700-jbox virker ikke med mame, det gør rc700.8dd / det ligner en skaleringsfejl
- det dukker op igen og igen at return-værdi-register-bug kræver en ombyg de og hl bro fordi clang ikke overholder konventionen. Opret issue på det.
- med den nye mekanisme til at styre konventioner kan vi rette til med hvor returværdien forventes / i stedet for at tilføje en ny attribut, kan vi bare berige med en af dem vi har
- cirklene for sdcc80 og llvmz80 er ikke helt ens. Er det afrundingsfejl? (svar: nej, forskellig circle-worker fra callee-routing; minimal fastcall-fix → byte-identisk)
- optimér tegneproceduren mest muligt; commit for now og undersøg hvordan andre platforme tegner hurtigere
- lav en benchmark: sæt alle pixels en efter en og slet dem igen; kør nok til nogen sekunders køretid; brug clock() til at tælle frames
- skærmen er sort når mame kører (ikke usynlig) — flag der skjuler skærm (-video none headless); vis hvad du laver / ikke fuldskærm
- clock() burde være bundet til bios-ISR's 32-bit tæller for rc700 (verificeret: den ER; bug var kun return-swap)
- the rc700 bios has a vendor extension bios call for reading the clock
- jeg skal til at gå. Gem al relevant information i projektet og gør klar til nedlukning.

Outcomes: graphics.h HL-return fix (commit b284cd5b14) + time.h clock() 32-bit fix
(aa9d9d8103) on z88dk branch fix/llvmz80-graphics-hl-return; issue ravn/z88dk#51
filed; benchmark in rc700-gensmedet/scratch/sine-demo (BENCHMARK.md, baseline
llvmz80 50.30s vs sccz80 57.22s). Draw-optimization (#1 arithmetic reverse-decode
in shared pixel6.inc) documented + baselined, DEFERRED (genuine fork, awaits go-ahead).

## 2026-08-16 (session cont.)
- "1+2" — retire scratch/open-watcom-v2 + rebase watcom-imul-widening-wip, resume ccpm86 #9.
- "er du nødt til at træde tilbage og undersøge mere?" — yes: verify hypothesis with data + runtime oracle.
- "hvorfor er dette svært?" (x2) — answered with the measured layered-failure map (OP_EXT_MUL is unfinished i86 scaffolding).
- "færdiggør undersøgelsen ... og præsenter resultatet" — done; presented the 3-layer map + A-vs-B revision.
- "analysér, opsummér og opdater issues, commit" — updated ccpm86 #9 (layered-failure analysis) + rc7xx-work #11 (scratch retired, ready to close).

## 2026-08-21 (ZIP.CMD on CP/M-86 / MAME rc759)
- "claude har lavet en del arbejde. Vi er nået til M7 i at få zip.cmd til at virke" / "emu2 må gerne køre" / "bare boot" / "zip kunne ikke forstå a:*.*" / "kørte men løb tør for hukommelse" / `"zip a a:*.*" on b: gives out of memroy` / `"zip file file.txt" gives out of memory` / "mame til interaktivt skal køre throttled ellers er det umulig tat skrive" — continued M7 ZIP.CMD bring-up.
- Result: Info-ZIP large-model works under emu2 after wildcard, DMA-segment, startup near/far, and farheap/FAR_DATA fixes, but real MAME CCP/M-86 fails before `main` with `Concurrent Fejl: For lidt lager / Kommando = ZIP`. Added a MAME-suitable small-model STORE-only `ZIP.CMD` (`build-minizip-cpm86.sh`, 63520 B) that writes standard ZIP files with CRC32 and CP/M wildcard support. Verified under emu2 and MAME rc759; user confirmed "den virker". Updated `B_zip.mfi`; rc759 MAME launcher now stays throttled.
- Follow-up prompt: "analyser, opsummer, opret issues og commit" — analyze diffs, summarize outcome, file follow-up issues, and commit relevant changes.

## 2026-08-24 (CCP/M versus emu2 ZIP divergence)

> jeg og claude var i gang med at fejlfinde på hvorfor ccp/m giver fejl i zip når emu2 ikke gør. ccp/m er oraklet.

> du skla ikke gå i gang med noget før vi har lagt en plan

> lokal version

## 2026-08-25 (nedluk: opret manglende ZIP-issue + forward-plan)

- "copilot var ved at runde af på tidligere arbejde og løb tør for tokens. Den var nået til at lave github issues" [Krydstjekkede committet arbejde mod eksisterende issues på tværs af ravn/{infozip-cpm86-builds,emu2-cpm86,open-watcom-v2-ccpm86}. Alt kode committet; issue-dækning næsten komplet. Ét hul: deflate-divergensen manglede tracking-issue.]
- Godkendte "opret tracking-issue nu" + eksplicit go-ahead [Oprettede ravn/infozip-cpm86-builds#5 som ÅBENT investigations-issue (root cause ikke fundet: large-model deflate afviger CCP/M vs emu2, s=350/actual=349, STORE-only OK begge steder). Per feedback_explain_before_filing: forklarede + viste tekst + ventede på go-ahead.]
- "en plan for det videre arbejde, målet er stadig at zip.cmd virker i mame" [Skrev fasedelt plan: infozip-cpm86-builds/PLAN_zip_deflate_mame_2026-08-25.md — Fase 1 diagnosticér divergens (zlib-state instrumentering + stream-diff emu2 vs MAME) → beslutningspunkt (compiler-miscompile / far-pointer-layout / zlib-buffer-state) → Fase 2 ret rod → Fase 3 hukommelses-headroom (parallel) → Fase 4 verifikations/regressions-gate #3. Fallback: small-model STORE-only ZIP.CMD virker allerede.]
- "gem plan i projekt" / "commit og gør klar til nedluk" [Gemt + linket fra tasks/todo.md + HANDOFF_farheap_bdos128.md. Committet begge repos.]

## 2026-08-25 (cont.) — full-deflate ZIP.CMD WORKS on real 384K MAME

Long diagnostic + fix session. User drove with hypotheses (CR/LF, timestamps,
80186 emulation, changed 8086->186 semantics, compiler runtime, M_ALLOC docs,
512K RAM). Key user prompts: "kan det være ... CR+LF" / "det kan muligvis være
at 80186 emuleringen i mame ikke er korrekt" / "er der forskel på ... -0 vs -1"
/ "hvis det hjælper kan du sætte rc759 til 512 KB ram" / "er 333A dokumenteret i
programmers guide?" / "gælder det også ved 512 KB" / "ændrer opstartsbesked sig"
/ "lad os minimere zip mest muligt" / "hvorfor laver vi altid kun nye arkiver?"
/ "opfører emu2 sig på samme måde med samme hukommelsestryk?" / "jatak" (cleanup
+ hardening + commit).

Outcome: divergence was NOT CPU/80186/emu2 — it was memory pressure. RC759 XIOS
2.3 reports a FIXED 384K/293K TPA regardless of physical RAM (RAM-probe proved
0x70000 became RAM at 512K yet banner stayed 384K). M_ALLOC matches doc §6.2.6
(grant <= MAX; the "333A" was an OCR misread). Fixed by (1) -DCPM86_CREATE_ONLY
footprint cut (186->163K) + WSIZE=0x800 -> deflate tables fit ~190K TPA
(build-zip-cpm86-mame.sh); (2) farheap.c clean-OOM on fn-128 FFFF instead of
carving overlapping memory. Verified: valid POEM.ZIP on real MAME, byte-identical
to emu2 -m 190, 3 oracles green. Commits: infozip 68ed3ee, open-watcom ddaabd8.
Writeup: infozip-cpm86-builds/ZIP_DEFLATE_MAME_SOLVED_2026-08-25.md.

## 2026-08-27/28 — Watcom CP/M-86 Docker + emu2 P_LOAD session

1. mangler vi noget funktionalitet i watcom, eller er vi færdige?
2. kig på om #19 er løst med docker image
3. jeg vil have at det watcom image der laves indeholder den complette compiler.
4. du burde kunne bygge modellerne her, bare du ikke overskriver de binære med macosversioner
5. ja [file owcc -mm issue + alle modeller til Docker]
6. lav et issue på at jeg gerne vil have en testcase for hver hukommelsesmodel der sikrer at alting er med og i orden. Måske kan stdcbench bruges til noget af det?
7. mangler vi mere watcom funktionalitet?
8. 1+2+3 [emu2 P_LOAD merge + UnZip compact + #38/#40]
9. a [fix FARPTR test]
10. hvor er vi? [status]
11. a [fix FARPTR med begdata+STACK+zm]
12. opsummer, analyser og opret issues, commit og forbered på clear

## 2026-09-01 — Open Watcom Docker multi-arch

1. vi fandt ud af at LARGE ikke fandtes i open watcom docker. Undersøg og lav en plan.
2. du kan afteste dockerimage for arm64 på denne maskine. Målet er at github actions bygger en komplet openwatcom for både arm64 og amd64
3. "komplet" som i "alle modeller understøtter cpm86"
4. der behøver ikke være et nyt trin. Jeg vil gerne have at standard watcom docker imaget understøtter alle de platforme det gør i dag, PLUS cpm86
5. docker desktop kører lokalt. Byg dér
6. [diverse fremskridtsspørgsmål undervejs]
7. du kan godt bygge amd64 imaget her, jeg har rosetta
8. forklar hvorfor multi-arch kræver registry
9. fint, hvor store er de images du har bygget?
10. analyser, opsummer og tilføj issues, og commit+merge
11. gør klar til clear

## 2026-09-06

12. jeg vil gerne have det i en grundig plan i projektet
13. der var også en z88dk_etellerandet konvention jeg ikke kan se i plan-llvm-z80-upstream-pr-series-2026-09-06.md
14. du skal forklare z80_allreg / the z88dk all-register convention; z80_fastcall; z80_callee
15. der er også brug for en forklaring på hvor returværdierne placeres
16. jeg vil gerne have den komplette tabel der også viser hvilke der allerede er i llvm-z80 upstream og hvilke der er nye
17. tilføj begrundelsen med memmove til planen
18. lav først et issue til dette hos mig beregntet til pr1
19. check at #292 stadig er korrekt
20. start arbejdet på at lave et pr til #296
21. husk jeg har z88dk kildeteksten i projektet også, så du kan validere
22. kan du eventuelt gøre det sådan at der er flere forskellige byggetræer så vi kan have flere compilerversioner aktive af gangen? Det er meget dyrt at oversætte forfra

## 2026-09-07

1. nyt emne - jeg har fået https://github.com/ravn/open-watcom-v2-ccpm86/issues/46#issuecomment-5562670218 ind
2. du må meget gerne lave links ned til filerne på linjeniveau i svaret
3. commit og svar
4. kør også testen under mame
5. hvad er problemet?
6. kør færdig og lav en fejlrapport
7. lav et issue med alt relevant materiale
8. commit og push

## 2026-09-12

1. claude var ved at fejlfinde zcc med llvm-z80 men løb tør for tokens. Kan du gøre arbejdet færdigt?

## 2026-09-16

1. Claude har arbejdet videre, og løb tør for tokens da den nåede til "[...]" (CP (HL) load-fusion analyse)
2. ok
3. ja
4. jeg opgiver at nå 2048 byte målet for nu.  analyser, opsummer og lav issues, og commit
5. **NO DISKETTE NOR LINEPROG** er en fejl
6. ok så det var en del af testen. godt :)  fortsæt
7. gem al relevant viden i projektet og gør klar til handover til claude
## 2026-09-17

1. vi er ved at gøre klar til at upstream kan få vores zcc integrationsarbejde.   Claude har lige lukket 318 og 331.
2. 1
3. åben 296 i browser
4. jeg synes ikke 296 dækker opgaven.   Det jeg vil er at få llvm-z80 support - inklusiv de rettelser vi har lavet - upstream.   Jeg er derfor interesseret i at disse er så knivskarpe på det faktiske problem samlet som muligt inden jeg begynder at ulejlige andre.  Det kan godt være at de samlede rettelser vi har lavet indtil nu, kan forsimples yderligere nu det står klart hvad der er blevet rettet på.  Jeg vil gerne have din vurdering af hvad vi taler om her
5. det er kun llvm-z80 upstream jeg skal have på plads nu, z88dk upstream kommer senere
6. vær opmærksom på at vi allerede har fået nogen callingconventions skubbet upstream
7. min forståelse er at +static-stack er helt forældet og erstattet af -ffreestanding logik, er det korrekt?  Jeg vil også gerne vide præcis hvad der er nødvendigt for at kunne understøtte float32 i zcc.
8. jeg vil gerne fikse +static-stack så det ikke findes mere.
9. understøtter upstream static-frame?
10. fjern static-stack fuldstændigt
11. hvad laver du?
12. er mulsi3_fast en følgevirkning af z88dk ?
13. jeg vil gerne have at det er styret af et flag om der bruges det normale float/double format, eller det z88dk optimerede 32-bit
14. hvordan går det?
15. bare for at være sikker - er der nogen af skip'erne der er vigtige?
16. hvad nu?
17. 1+2
18. push,  og fortsæt
19. opret pr i mit repo.  isoler derefter 2
20. ja tak
21. 1 2 3

## 2026-09-20

1. ja tak
2. fakta: jeg vil gerne have c tests også når det giver mening for at fange regessioner
3. jeg er bange for jeg har for mange regler og fakta til du kan huske dem allesammen.  er det rigtigt?
4. er der brug for at rydde op?
5. ja
6. du må godt glemme alt om z88dk newlib
7. hvor kom de edge-testfiler fra?
8. det var fordi der var nogen fejl der først viste sig ved meget store mængder kode.  Kan de reproduceres?
9. jeg  mener bestemt at alle disse tests blev lavet af et program og derfor kan genskabes.  er det rigtigt?   Hvis ja, så lav et nyt issue på at teste igen med forklaring
10. kan du ikke lave midlertidige filer i projektet så jeg ikke bliver spurgt hver gang om du må?
11. du kan godt fjerne alle de midlertidige testfiler der kan regenereres som du fandt ud af før
12. git log -S tager meget lang tid, nøjes med et år tilbage
13. analyser, opsummer og opret issues efter behov, commit og push
14. kig på Oprydning i XFAIL-inventar (ravn/llvm-z80#338) og Static-frame kompatibilitet (#336, #337)
15. lav et issue for hver kategori med fulde detaljer
16. jeg vil gerne have du fjerner --z80-static-frames fra mine tests og programmer

## 2026-09-27

1. vi nåede til at have skubbet zpragma arbejdet upstream. Målet er stadig at få zcc med llvmz80 i mål med færrest mulige små, rene rettelser.
2. lav et issue for trin 1 i ravn/z88dk og et tilhørende minimalt pr.
3. does the pr have test coverage?
4. åben testcase i clionn
5. er det korrekt forstået at du har merget arbejdet på #78 til main?
6. nej, det er fint. Jeg skal bare forstå det, og jeg så ikke hvsi du sagde det
7. godt, du lavede en plan tidligere og vi er nu færdige med trin 1
8. jeg vil gerne have at du - ovenpå pr#78 - bygger trin 2 fra bunden så enkelt og simpelt som muligt, ikke bare slæbe commits over. Kun den funktionalitet der er nødvendig. Lav en plan først
9. du bruger sed igen, check din hukommelse.
10. jeg vil gerne have du fastslår du ikke bruger sed til at se udsnit af filer med, men noget andet der betyder du ikke behøver spørge om lov hver gang. det er ikke første gang jeg beder om det
11. vi skal slet ikke bruge zproto til noget tænker jeg
12. du må ikke ændre sys/proto.h sådan.   du skal lave en elif i stedet for hvis nødvendigt
13. vi har ikke mandat til at ændre sådan i sys/proto.h hvad betyder __LIB__ ?
14. hvis __SDCC og __LLVMZ80 ekspanderer til samme ZPROTO definition må de godt slås sammen i proto.h
15. jheg tror du har glemt nogen kommaer i ZPROTO5 fx
16. kan du kigge i historikken for at se om du kan finde beslutningsgrundlaget for at port i/o er adressespace 2?
17. kan du finde dokumentationen på jacobly0/llvm-project eZ80 backend af dette?
18. godt.  hvor nåede vi til?
19. trin 3 skal lige afvente noget llvmz80 arbejde.   https://github.com/llvm-z80/llvm-z80/issues/39#issuecomment-5856127302 melder at the fork owner har besluttet navnet på target triple og hvad det skal gøre.  undersøg
20. vi skal kode z80-unknown-none-z88dk i et pr
21. hvorfor er du i gang med at implementere triple::sdcc?
22. jatak
23. hvordan går det?
24. kan du se om the fork owner bruger ccache?
25. hvordan skal jeg sætte ccache op her, jeg er træt af fulde rebuilds og mine forsøg forsvinder igen (formentligt på en branch et sted)
26. ccache burde være lokalt i projektet, se efter.  Er din hukommelse ved at være fuld?
27. hvordan hæver man cache grænsen en gang for alle?
28. jeg vil gerne have cache grænsen på 10 gb
29. jeg vil gerne have at du , efter hvert byg, giver statistik på effektivteten af ccache
30. push og lav et lokalt pr i mit eget repo
31. du nævnte [the fork owner] - det er der en udtrykkelig regel på du ikke må.  Hvorfor har du glemt det?
32. står der i AGENTS.md at den skal læse CLAUDE.md?
33. kan du ikke forklare mig hvad jeg skal instruere dig om for at du husker at læse AGENTS.md grundigt?
34. gør det tak
35. jeg vil gerne have du laver en branch der samler upstream funktionalitet  #68+#69+#70 som beskrevet i https://github.com/llvm-z80/llvm-z80/issues/39#issuecomment-5856127302 og så laver dette PR ud fra den.
36. analyser, opsummer, opret issues som relevant, commit og push
37. ja
38. vis planen igen
39. er arbejdet ikke gjort for trin 3 nu?
40. har du tokens nok til at løfte trin 4?  Opgaven må være beskedent.
41. hvorfor er mdouble=32 ikke med i --target=z80-unknown-none-z88dk ?
42. ja
43. ret og byg
44. kan du sætte en kortere timeout på det der fejler
45. lav det til en xfail

## 2026-09-28

1. antigravity and copilot has done quite a lot of work
2. trin 3
3. er der allerede en pr?
4. jatak
5. vi kan ikke fikse firmware da linkningen er radikalt anderledes for zcc end clang selv

## 2026-10-03

1. jeg var ved at kigge på at få llvm-z80 til at fungere med z88dk runtime uden broer, og løb tør for tokens. undersøg hvor vi er
2. det må gerne være en eksisterende adapter i z88dk, men vi må ikke skrive nye bridges/wrappere for at få det til at virke
3. jeg vil gerne have to scripts i ~/z80 der kører henholdsvis llvm-z80 test suiten for sig selv, og z88dk suiten med zcc mod llvm-z80, uden tilretninger.
4. for nu: testen følge en politik om, at NaN ikke understøttes på denne runtime?
5. kig på z88dk fails
6. hvad finder du ud af?
7. qsort laver en callback til en rutine der skal have den rigtige calling convention
8. qsort testcasen skal også checke dette
9. forklar planen
10. start
11. hvordan går det?
12. hvordan går det?
13. hvordan går det?
14. forklar hvad du har gjort
15. analyser, opsummer og commit

## 2026-10-03 (canonical AGENTS sync)

> start med at få canonical AGENTS.md på plads

## 2026-10-03 (local z88dk wiki)

> vi har en lokal kopi af z88dk wikien

## 2026-10-03 (math32 2.4 -> 2.5)

> bemærk at der er sket et løft af math32 fra z88dk 2.4 til 2.5.  Mange tidliger ebeslutninger i dette projekt blev truffet inden.

## 2026-10-03 (printf-autoformat revalidation)

> genverificer printf-autoformat

## 2026-10-03 (math32 build dependencies)

> er der mere vi mangler?

## 2026-10-03 (commit and CI)

> commit og push.  se ci lykkes

## 2026-10-03 (math32 test location)

> jeg vil hellere have at de nye tests i z88dk test/clang lander i test/llvmz80. Hvordan bliver de kaldt?

> hvordan går det?

## 2026-10-03 (z88dk branch comparison)

> what is then the difference from the branch we did the work on?

## 2026-10-03 (commit integrated changes)

> lav et samlet commit af ændringerne

## 2026-10-03 (tighten source comments)

> opstram kommentarer i kildetekst meget, fx
> /* z80_outp_callee.asm pops "af = data" (topmost slot) then "hl = port" (deeper)
>  * and reads a full 2-byte slot per argument.  Under z80_smallc (ravn/llvm-z80
>  * #279) __smallc pushes args LEFT-TO-RIGHT, so a NATURAL (port, data)
>  * declaration already puts port deepest and data topmost -- matching the
>  * worker, so NO parameter reversal is needed (that was only required before
>  * #279, when __smallc meant sdcccall(0) = right-to-left).
>  *
>  * One mismatch remains: clang still narrows a uint8_t arg to a 1-byte push
>  * (`ld a,x; push af; inc sp`) under z80_smallc, so `data` must be WIDENED to
>  * uint16_t to emit a full 2-byte slot matching the worker's `pop bc`.
>  * Verified with `clang --target=z80 -S`: uint16_t data -> `ld hl,x; push hl`. */

## 2026-10-03 (z88dk upstream merge feasibility)

> undersøg om vi kan no-ff merge origin/master med upstream/master

## 2026-10-03 (AGENTS.md origin)

> vi må IKKE lægge vores egen AGENTS.md oven i deres. Hvornår er den introduceret?

## 2026-10-03 (restore z88dk project AGENTS)

> vi skal erstatte z88dk/AGENTS.md med den der hører til projektet selv.  Vores hører til i ~/z80/AGENTS.md

## 2026-10-03 (adopt upstream zpragma)

> upstream besluttede at lave deres egen version af zpragma --auto-format.  Det vil sige at vi godt kan fjerne vores arbejde på zpragma og skifte til upstreams version

## 2026-10-03 (commit, push, and reset master tracking)

> commit og push.  Skift derefter master over til ravn-main, og genopret master som upstream/master

## 2026-10-04

1. skift z88dk til reintegrate-llvmz80-on-upstream-20261003
2. byg z88dk igen
3. byg z88dk igen, husk at ccache skal være aktiv.
4. git repos have new commits
5. merge, commit og push
6. jeg er lige nu interesseret i llvm-z80 og z88dk
7. dette er et projekt jg har arbejdet på et stykke tid, senest med copilot for at få z88dk og llvm-z80 til at arbejde sammen.   Jeg har lige rykket herover for at sikre det kan bygge på linux.  Der gik kludder i noget arbejde, men det skulle være på plads nu.  Genbyg z88dk og llvm-z80 med ccache
8. kør det fulde testsæt
9. hvorfor er llvm-z80 ikke nyeste der ikke længere understøtter add_option_to_compiler("-fdefault-calling-conv=sdcccall0");
10. så du har rettet det?
11. det burde bare have været nyeste z88dk branch.  er du på reintegrate-llvmz80-on-upstream-20261003?
12. opdateret på github
13. kør det fulde testsæt
14. z88dk-ticks er i projektet
15. der burde være et byggescript du bare kan køre
16. det ser bare ud som om du har forsøgt igen og igen, i stedet for bare at køre den rigtige komamndoe.  Hvorfor?
17. hvordan skulle dine instrukser have været for at du havde gjort det rigtigt?
18. jatak
19. A.DAT og WP.DAT var rester fra en emulatorkørsel, det er rykket i en underfolder
20. synes du der manglr noget?
21. ja
22. 3 ryd op
23. jeg har pushet fra mac til github
24. var vi ikke på den branch i forvejen?
25. der er flere git repositories med hver sin branch i spil her
26. er der sket en fejl med origin/native-runtime-summary-20261003=
27. ok, så hvis det kun er på rod z80, er det fint at merge -no-ff
28. ja
29. z88dk bør pege på minimal-llvmz80-20261004 — DROPPED 2026-10-26: both candidate branches obsolete; PR #90 branch (llvmz80-classic-clib-integration) is the direction the work went.

## 2026-10-20 (SW1 bit names, FDC timeout, screen startup, no Homebrew)

1. jeg vil gerne have alle bitværdierne i sw1 har et navn
2. hvorforgemmes sw1 variabel? hvad fylder is_mini = (read_sw1() >> 7) & 1;?
3. jeg er meget tilfreds med dit arbejde med at krympe maskinkoden
4. rul ud.
5. virker cpnet ?
6. hvordan går det
7. hvorfor er der ikke timeout på? du skal lægge tmp filer i workspacet, sort skærm er skidt
8. jatak
9. /tmp/autoload_fdc_mame.log ligger ikke i workspace, FDC-timeout logikken - du kan evt kigge på autoload-in-asm hvordan det var oprindeligt
10. analyser, opsummer, opret issues efter behov, commit
11. jeg har  ikke homebrew
12. hvorfor må du ikke køre gh?
13. egen fork tak
14. behold
15. hvad mangler?
16. undersøg f p
17. hvad er du nået frm til?
18. fakta: DU må _IKKE_ tagge andre end mig i issues og commits i mine egne repos. Dirk blev tagget i det issue du lige har lavet uden jeg havde bedt om det
19. det skal løftes så højt op så at det ikke kan overses af nogen AI's
20. jatak
21. lav analyse igen
22. analyser og opsummer og opet issues efter behov, commit push
23. jeg er tilfreds, den var ikke nem at regne ud!

## 2026-10-21 (PR #90 close-out: zcc.c ixiy probe, header_abi expansion, pragma cleanup)

1. [antigravity hand-off: fix PR #90 — zcc.c conditional ixiy, header_abi tests for strcpy/qsort/..., verify ez80-clang, run z88dk tests]
2. for nu rul det ufærdige tilbage og lav en plan
3. 1 a,2 lokalt (og lav notits om det i pr), 3 forklar
4. ja
5. hvorfor tilføjede du `strstr(config_filename, "cpm")`?
6. bekræft at ez80-clang stadig virker
7. jeg mener der er en ez80-clang binær i projektet
8. har du kørt alle z88dk's tests mod llvmz80
9. ca
10. clib bør vel være ixiy?
11. pr'et er ikke fokuseret på cpm integration så +test skal også virke
12. vi skal i øjeblikket kun understøtte Z80 processoren i llvmz80. zlfn vil gerne også SM83 men ikke nu.
13. hvorfor er der ikke et testixiy_clib build?
14. er der et test-byg allerede vi KAN bruge?
15. c, hold det simpelt
16. forklar hvordan pr#90 ser ud nu
17. åben pr#90 i en browser
18. hvorfor skulle vi tvinges til ixiy?
19. med den accepterede rettelse i printf parsningen burde "#pragma printf = \"%d\"" ikke være nødvendig
20. hvorfor tester header_abi ikke længere qsort?
21. opsummer hvad du nåede frem til
22. der burde være en makeregel for at flytte til bin, er der ikke det (så du bare kalder forkert?)
23. hvorfor gjorde du det?
24. hvorfor hoppede du til udførslen? Hvilken regel burde styrkes?
25. jatak
26. understøtter zcc et versionstag der kan hjælpe dig med at sikre at det er den rigtige binære der testes
27. var der andet jeg skulle forholde mig til?
28. 1 commit, 2 mål hurtigt eksperimentielt i en branch, 3 lav et issue der samler disse, 4 slet dem vi er færdige med, 5 jatak, 6. jatak

## 2026-10-26/27 (ccache rebuild scripts for MAME, llvm-z80, z88dk, Open Watcom)

1. i want a script for rebuilding mame using ccache and other otpimizations in the root folder
2. jeg er kun interesseret i regnecentralen and regnecentralend binaries for now
3. run it and show the ccache stats
4. stop script
5. i want the build script to show progress
6. yes (rerun with progress)
7. i cannot see the progress lines
8. is it running in parallel?
9. increase the ccache to 50 gb
10. show full ccache stats / can you see what the other projects are
11. while we wait, also create compilation scripts for llvmz80 and z88dk
12. remember to optimize the builds as much as you can, and show progress
13. yes, run them after MAME finishes
14. show stats / show progress (repeated)
15. yes, please (commit); yes (push); Merge --no-ff then push
16. please create a script to run build open-watcom too / run it
17. jatak (fix guard + trim, commit)
18. rebuild all four / try cleaning and rebuilding
19. why is the cache not helping? / yes please (second OW clean run)
20. stop for now
21. pull first, then commit / note that macbook has added work / run submodule update
22. no, commit and push
23. save your knowledge in the project, i need to reboot
## 2026-11-01 — RC759 GSX unified-source experiment

User: “lav et forsøg i en ny branch” — unified RC759 GSX assembly source
with conditional assembly for the twelve original SYS variants. Preserve
unrelated work and do not commit or push. Execute and verify the experiment
against the immutable original images.
User follow-up (2026-11-01): “jeg vil gerne have at konstanter der
afspejler størrelsen på en datastruktur også beregnes af assembleren
og ikke hårdkodes”. Audit the shared RC759 source; derive structure
sizes/counts from labels while preserving all twelve original images.

## 2026-11-01 — RC759 completion and emu2 upstream validation

User requested merge, default builds of all twelve, a documented Makefile,
comparison against originals, rename of bin to originals, commit/push,
file cleanup and branch cleanup. User authorized deletion of
cpnos-rc700-console, fdc-variant and feature/iobyte.

Subsequent prompts: "status?", "hvad er der ellers af urørte ændringer?",
"du undersøgte emu2 fordi rasm86 fejlede. kan du huske hvad du nåede frem til?",
"såå vi kan godt synkronisere med upstream emu2?", "hvad er forskellen?",
"hvordan fandt du ud af vi var nødt til at bevare S1?",
"kan du undersøge i CP/M dokumentationen hvad S1-bitten betyder?",
"prøv igen at bygge h1 med emu2 upstream",
"er der andre ændringer for emu2 eller kan vi revertere til upstream?",
"jatak", "hvad er asm86 testen?", "commit og push".

Final request: "er der noget der mangler af det aktuelle arbejde?
Analyser, opsummer, opret issues efter behov, commit og push".

## 2026-11-01/02 — sonnyboy fresh checkout: update, build z88dk + llvm-z80 (#112), ccache, builtins

"jeg vil gerne have du undersøger projektet og sørger for alt er opdateret. Dernæst vil jeg gerne have bygget z88dk og llvmz80 (mod upstream pr#112)", "husk ccache til compilering",
"sæt ccache til 50 gb", "tilføj de fornødne pakker til setup-ubuntu.sh", "ret make til altid at bruge ccache", "kør tests", "byg det hele husk ccache",
"hvorfor mangler 112 builtins, er der noget arbejde der mangler?", "fjern link", "byg toolchain så ccache bliver populeret men byg ikke firmware nu",
"undersøg [ccache-hitrate]", "lad os bruge c for nu, hvis så problemet kommer igen, så må du gerne minde mig om det (gem den viden i projektet)",
"sæt min git identitet til …", "undersøg de seks der fejlede", "hvad er det rigtige sted at lægge builtins?", "hvad er AS_IO-lowering?",
"hvordan er den rigtige måde at bruge llvmz80's intrinsics?", "undersøg hvor svært det er", "hvad er den rigtige vinkling…?", "lav et issue med den viden du har nu" (→ ravn/llvm-z80#421), "gh logget ind",
"gem din viden i projektet, analyser og commit og push".

## 2026-11-02 (cont.) — intrinsics/static frames, Opus analysis, S1–S4, firmware

"jeg mener vi fandt ud af at hvis intrinsics lowered til builtins og ikke inline asm så kan nonreentrant godt finde ud af det", "jeg husker nok forkert. jeg ønsker en løsning på at bruge maskinkodeinstruktioner med static frames…",
"måske skal du bede opus om en analyse?", "bed opus lave en plan", "1 - ikke specificeret, 2 tre forskellige, 3 hvad vil du foreslå?, 4 venter vi med, 5 - forklar fordele og ulemper, 6 - ikke forstået",
"6 - lav den lokalt og hvis det virker så rykker vi det op, 5 - undersøg og vend tilbage, 3 - målet er at få z88dk til at virke korrekt. Der er ikke andre der bruger det her arbejde førend jeg frigiver det", "fortsæt" (×3),
"jeg har brug for \"ld i,a\" så den skal virke", "ja, men vær målrettet. jeg skal snart gå", "er der noget inline asm tilbage i autoload?", "byg rcbios", "gem status og ny viden i projektet, commit og push".

## 2026-11-01 — Plan for renewed z88dk integration

User: "jeg vil arbejde på noget andet. llvmz80 upstream har truffet
nogen designbeslutninger der betyder at jeg skal gentage tilpasningen
til z88dk. Jeg vil gerne have du undersøger upstream og giver en vurdering".

Follow-up: "det lyder fornuftigt. Analyser grundigt og lav en plan".
Plan: `tasks/plan-z88dk-upstream-integration-2026-11-01.md`.

## 2026-11-01 — Execute approved z88dk update

User: execute `tasks/plan-z88dk-update-2026-11-01.md` end-to-end in an
isolated worktree pinned to upstream `02ce61be8d51f271f6d133b88698fba1954af2c2`,
preserving the dirty tree at local HEAD `680664d`. Apply only the final
`compiler.h`, `stdlib.h`, and zcc runtime-supplement integration plus final
`test/llvmz80` changes. Build new-tree tools and required classic CP/M
libraries, use the fixed clean #112 compiler/archive, verify paths do not
resolve to the old z88dk tree, run the full integration suite and plan checks,
update the plan with evidence, and do not commit, push, or open a PR.

Follow-up: use `/Users/ravn/z80/scratch/tmp` for temporary test/build
directories; set `PATH` and `ZCCCFG` to the new worktree; diagnose the
copy-output error from logs and fix the build invocation rather than changing
unrelated source. Use `apply_patch` for manual edits and continue until
validated or blocked by concrete evidence.

Follow-up: provide concise progress milestones to the parent while continuing
autonomously.

## 2026-11-03 — Null target streamer and missing cpnos tests

> gem din nye viden i projektet, commit og push
> kør de manglende test

## 2026-11-03 — Persist findings, analyze issues, commit and push

> gem din nye viden i projektet, analyser og opret issues, commit push

## 2026-11-15 — Codegen optimization plan for reimpl

> nyt mål: implemnter alle fire i reimpl. Bed opus lave en plan
> gem planen i projektet

Plan: `tasks/plan-reimpl-codegen-optimizations-2026-11-15.md`.
Implements 4 backend codegen optimizations on `reimpl` to bridge the gap
between compiler output (118 B / 4 B .bss) and hand-crafted Z80 assembly (63 B / 0 B .bss):
1. Invert `cp (hl)` with loop-invariant in `A`. (Commit `98c81d228e54`)
2. In-place bit/byte memory ops via `SET/RES (HL)` (`SET8_IND`/`RES8_IND`). (Commit `a57eb8390efa`)
3. Loop induction variable in `B` and `DJNZ` emission. (Commit `3fe973feb7e9`)
4. Fold global variable increment to `ld hl, _var; inc (hl)`. (Pre-existing on `reimpl` `104c1f9d2e77`)

> du skal være meget omhyggelig nu vi ikke har opus til at hjælpe.
> ja tak, forsæt selv uden at spørge så meget du kan

Alle 4 optimeringer er implementeret, fuldt verificeret med TDD-tests (faldende test først, commit, grøn test), 182/182 CodeGen/Z80 lit-tests og samtlige 4.658 tests i `check-z80` består uden regressioner. Code size på `packet-parser.c` er reduceret markant fra 118 bytes text + 4 bytes bss til 101 bytes text + 1 byte bss.

> opret issues for alle fire
> 1

Oprettet 4 issues på `ravn/llvm-z80` til sporing af de resterende 38 bytes mod optimal Z80 assembly:
- [#431](https://github.com/ravn/llvm-z80/issues/431): `[Z80] Hoist loop-invariant comparison operand into A across pointer loops`
- [#432](https://github.com/ravn/llvm-z80/issues/432): `[Z80] Keep pointer argument in index register (IX/IY) for in-place memory operations in loops`
- [#433](https://github.com/ravn/llvm-z80/issues/433): `[Z80] Avoid spilling 8-bit loop match/accumulator counter to static frame (.bss)`
- [#434](https://github.com/ravn/llvm-z80/issues/434): `[Z80] Coalesce consecutive stack argument loads into sequential SP post-increments`

> træd tilbage og undersøg nærmere
> du kan ikke bruge de historiske fund i 1 til noget. At det ikke lykkedes dengagn, betyer ikke det er umuligt.
> hvad betyder restrict?
> betyder det at vores optimerede assembler kode antager noget, som C compileren ikke har lov til uden yderligere hints?
> kan vi lære c compileren at bruge disse tricks?
> vi har tidligere fundet ud af med z88dk at det virkede hvis enten IX eller IY var reserveret til runtimen, og den anden frigivet. Kan vi arbejde med dette frigivne register?
> ja. opdater issues med din nye viden først så en anden AI kan tage over hvis du løber tør for tokens

Opdateret alle 4 GitHub issues med den nye viden:
- #432 er nøglen: Frigivelse af `IX` når `!hasFP(MF)` + tilføjelse af 16-bit PUSH/POP kopier i `copyPhysReg`.
- #431 er låst op af #432: `A` overskrives ikke af memory stores, så `delim` kan holdes i `A` i hele løkken.
- #433 er låst op af #432 og #431: Registerpresset fjernes helt, så `matches` forbliver i et 8-bit register (`C` eller `E`) med 0 bytes `.bss`.
- #434 er uafhængigt: Sekventiel stak-loading i prologen sparer ~14-20 bytes.
Dokumenteret lokalt i `tasks/draft-issues-packet-parser-codegen.md`.

> b (Option B: implementér loop-rotation og BReg lokalt først)

Gennemført implementering af loop-rotation og DJNZ:
1. `rotate-inverted-loop.ll` faldende TDD lit test oprettet (`bfbf58289206`).
2. `rotateInvertedLoops` implementeret i `Z80BranchCleanup.cpp` (`8c81ef3cf986`): inverterer bagvendte loops og fjerner 2-byte preheader hop.
3. `def BReg : Z80Reg8Class<(add B)>;` tilføjet i `Z80RegisterInfo.td`.
4. `Z80SplitDjnzCounters` implementeret og indsat før Greedy RA (`6bd28225977b`).
5. Inderste løkke i `_parse_packet_c` emitterer nu hardware `DJNZ` (16 bytes kerne, 0 B `.bss`).
6. Alle tests verificeret: 189/189 lit tests (100% PASS), 92/92 e2e tests (100% PASS).

## 2026-11-22 (RC759 CCP/M-86 4-konsol skift & MAME tastatur-mapping)

> hverken ctrl-fn-højrepil eller fn-højrepil gør noget
> hvilke taster skulle skifte direkte til en bestemt konsol
> er der ikke en fn-kombination der giver keypad 0..3?
> dette er en macbook air 2025
> jeg vil gerne have ctrl-f1..ctr-f4 i standard mapning
> vi har 100% kontrol over rc759 og rc750 mame targets
> jatak, jeg vil gerne have ctrl-alt-1 giver konsol 0, og ctrl-alt-4 giver konsol 3
> jeg havde slået tastaturnagivation til i macos, det er nu slået fra
> ctrl-option-1 giver konsol1 , ikke konsol 0
> ctrl-f1..f4 virker ikke.
> det virekr som forventet med konsoller.
> gem din nye viden i projektet

Undersøgt og implementeret fuld understøttelse af 4-konsol skift under Concurrent CP/M-86 3.1 i MAME for RC759 Piccoline:
1. Kortlagt konsolskiftets arkitektur: XIOS CONIN oversætter tastaturmatricens Keypad 0..3 (pos 97, 93, 94, 95) under Ctrl til koderne 0xF5..0xF8, som returneres som `AH = 0xFF` (`ct$switch`) og `AL = 0..3`. Digital Researchs `PIN.RSP` fanger `ct$switch`, opdaterer CCB og kalder XIOS routine 7 (`IO_SWITCH`).
2. Identificeret faldgruber på moderne MacBook Air uden numerisk tastatur: macOS globale genveje optager `Ctrl + F1..F4` (tastaturnavigation, fokus til menulinje, dock, vinduer), og øverste række taster er som udgangspunkt medietaster.
3. Udvidet MAME HLE-tastaturdriveren `rc759_kbd.cpp` med understøttelse af `Ctrl + Option + 1..4` $\rightarrow$ konsol 0..3 (samt `Ctrl + Option + 0` $\rightarrow$ konsol 0).
4. Rettet 1-off i scancode-offset (tast `'1'` har scancode 2, ikke 1). Verificeret live under MAME af brugeren.
5. Dokumenteret i `tasks/memory/reference_rc759_ccpm86_4console_and_keyboard.md` og opdateret `tasks/lessons.md`.

> jeg lukkede, Ctrl + Option + 1..4 virker
> gem din nye viden i projektet, commit
> er der noet der ikke er committet?
> jeg fik vinduesjustering til at virke ved at køre vmenu.cmd.   Her kan man sætte op at vise udsnit af andre skærme oveni hinanden.  Det fik jeg til at virke.  Er der nogen officiel måde i CCP/M at vide på at man kører i et vindue, og dimenseionerne af det?
> kan et program få at vide når vinduets størrelse ændrer sig?
> lav et issue på at lave et polypascal program der aflæser skærmens størrelse dynamisk

Oprettet issue [#22](https://github.com/ravn/rc7xx-work/issues/22) på `ravn/rc7xx-work`: "RC759: PolyPascal-program til dynamisk aflæsning af vinduesstørrelse under CCP/M-86" med arkitektur og teknisk fremgangsmåde for direkte aflæsning af `vs_rows` og `vs_cols` fra XIOS `SYSDAT`.

> tilføj den fornødne viden til issue

Opdateret issue [#22](https://github.com/ravn/rc7xx-work/issues/22#issuecomment-7087179921) med en udtømmende teknisk specifikation:
- Verificerede BDOS funktionskald (BDOS 154 `S_SYSDAT` for SYSDAT-segment, BDOS 156 `P_PID` for `p_uda` ved `+0x10` og `p_cns` ved `+0x20`).
- XIOS funktion 16 (`ww_pointer`) kaldekonventioner via `SYSDAT:0x0C03`.
- Nøjagtig feltoversigt for Virtual Console Structure (`vs_`) inkl. `vs_rows` (+16), `vs_cols` (+18), `vs_left` (+2), `vs_top` (+3).
- Komplet fungerende PolyPascal-86 kodeeksempel med inline assembler, systemopslag og polling-løkke.






## 2026-11-26 (RC759 CCP/M-86 — mangelanalyse og ccpm.sys-byg med serienummer)

> dette er et stort og gammelt projekt. JEg arbejder lige nu på at reverse engineere kildeteksten til CCP/M-86 operativysstem på rc759 piccoline. N UNdersøg først om der mangler mere, og hvis ikke så undersøg om du kan bygge ccpm.sys ud fra kildetekster (byg evt serienummer ind)

Mangelanalyse + ccpm.sys-byg verificado. Fund: (1) RE-dækningen er komplet — ccpm.sys (77.568 B), XIOS1.CON og XIOS4.CON alle 100% byte-identiske ved frisk Docker-byg (genverificeret denne session). (2) GABE: ccpm.sys-oraklet lå kun i gitignorede scratch/tmp — nu versioneret i dist/ + SHA256SUMS, rebuild_and_verify.sh peger på dist/ med fallback. (3) GABE: pre-commit hooken dækkede kun XIOS-filer — nu også ccpm.asm/mod0-4/rsp_*/license.inc (lærdom fra 2026-11-24/25-bruddet). (4) Serienummer: fundet i DRI-kilde (INIT.SUP `serial db '654321'` placeholder, GENCCPM patcher pr. licensager — GENC1.C copynote); RC759 har licens 1034-0261, serienummer 007041 i alle 5 modulers copyright-strenge; ingen runtime-validering. Implementeret license.inc med LICENSE_NO/SERIAL-makroer i mod0-4; default-byg byte-identisk, -DSERIAL-override ændrer præcis de 5 serial-felter. Restierende kendte arbejdsopgaver (ikke blokerende): mod4_xios.asm er stadig den gamle monolit (TODO i ccpm.asm), ~1200 rå hex-data-restere i moduler/RSP'er, RSP pin/vout mangler standalone-orakler.

## 2026-11-26 (RC759 — RSP-byg fra annoteret kilde, DRI-toolchain, instruktionsforbedringer)

> xios skal bygges fra vores fuldt annoterede kildetekst
> nasm kan ikke finde ud af at bygge rsp eller cmd filer.
> forklar gerne din tankegang undervejs
> vi kan godt bruge rasm86 til at oversætte DRI-modulerne med hvis det gør ting nemmere
> du skal nok bruge rasm86, asm86 kan ikke lave rsp filer
> du burde have viden om de origianle dri filer i din hukommelse?
> hvorfor læste du ikk ehukommelsen ved start? Mangler du instruktioner?
> det kan sagtens være at de instruktioner der har været til andre ai'ere, ikke er helt perfekte til dig
> kan du forbedre instruktionerne så de passer bedre til dig?

Resultat: (1) 5/5 standalone .RSP-mastere bygger byte-identiske mod SW1400-orakler (dist/genccpm-kit ekstraheret fra disk2.img); build_and_verify_rsp.sh + pre-commit-gate låser det. (2) DRI-værktøjskorte og -kilder lokaliseret (scratch/ccpm31-src D1-D12 inkl. GENCCPM C-kilde og RSP-kilder; emu2 headless ASM86 bygger CLOCK.A86 0 fejl; DR C RASM86 durker ikke paa `offset uda/10h`). (3) Instruktioner forbedret til Copilot CLI: memory-reglen laeftet til ⛔ TOP-PRIORITY-format (dokumenteret effektivt for de to andre ⛔-regler) + ny `session-start-memory`-skill der goer MEMORY.md-read til en harness-fraengt foerste handling paa genoptagne sessioner. (4) I gang: ccpm-from-annotated (mod4 region-vis).

## 2026-11-30 (Memory-komprimering, BEL-notifikation, projektgennemgang)

> krymp memory.md så du kan læse den, den er vigtig
> fakta: jeg har brug for du giver en ascii 7 bell når du er klar, så bliver jeg notificeret
> undersåg projektet, se hvor vi er nået til og vurder hvad der skal ske nu

Resultat: (1) MEMORY.md 25.3 -> 20.1 KB via 5 satellitter, tabsfrist (haandhaevet med script: kun sletted'e linjer der findes verbatim i satellit + link-paritet mod baseline). (2) `feedback_bell_when_ready.md` — e'et BEL (0x07) som sidste handling ved faerdigmelding. (3) Gennemgang maalet, ikke genfortalt: CCP/M-86 100% kilde-byg + green CI er fronten; compiler-spor parkeret (park/2026-11-22 = 8c496ca6d6f4, pushet); autoload 2019 B, cpnos PROM1 2025/2048 (23 B fri, trend nedad 2014->2022->2025); CLAUDE.md's test-runner-sti er dod (z80-test/ er lag 2, 79 pass / 10 fail / 59 unsupported); 10 rode e2e FileCheck-tests og doed check-z80-CI paa park-HEAD. 4 nye memory-noder + rettet reference_z80_tool_paths.md.

## 2026-11-30 (RC759/RC750 PROM-varianter fra rc700.dk)

> dokumenter det du har fundet til senere, vi skal kigge på rc579 bootprom
> der er allerede lavet bootprom arbejde søøg i historik og branches
> det jeg vil er ikke ccpm arbejdet men bootprom/firmware. vi har kigget på den version der er i mame, og reverse enginneret den. Jeg er interesseret i at lave det tilsvarende for de prommer der er på https://rc700.dk/software.php
> bemærk at intetsigende kode godt kan være datablokke
> de forskellige prommer minder formentligt om hinanden

Resultat: (1) To durable vaerktoejer: `tasks/rc759-bootprom/tools/compare_roms.py` (identitet, diff-matrix, strenge, sdiff, NY region-genfinding) og `disassemble_rom.py` (generisk 8086-dekodning med naabarskabsstyret data/code-klassifikator + `--selftest`-orakel). (2) Klassifikatoren bestaar oraklet mod den haendtverificerede v2.1: data 95.3%, kode 90.7%, FF-hul 99.8%, reset-stub 100.0% (2.4% farlige tilfaelde pr. vej er bevidst overladt til mennesket); genereret reset-stub er linje-for-linje identisk med `rc759_bootloader_v2.1.asm`. (3) Alle 5 PROM'e disassembleret deterministisk til `variants/*.asm` + `*.map.txt`. (4) Saegtskab maalt: 1-5.1 vs 2-5.1 = 5 byte; v2.1's ikon-defs og NTSC-font er byte-identiske i 5.1/4.0-familien men forskudt -3 byte, mens KODE 0/66 chunk genfindes (data arvet, kode omskrevet); RC750 v6.0 deler POST-beskeder og snooper-tekster byte-identisk. (5) Layout-rettelse: kode slutter 7A2Ch — 7A2Dh-7F7Fh er 1363 byte ikke-braendt EPROM. (6) `rod398-test` er 16 KB og matcher ingen RC750-hypotese -> register-paastand nedgraderet til [G]. (7) ASM86-loeb af tilpasset genopettelseskilde: 204 fejl (fejlklassefordeling maalt). Ny: `reference_rom_variants.md` + 2 memory-noder.
> mit bud er at dette er et skriftsnit: ; --- [DATA] 10B0h-15EFh ... (IDE-selektion af .inc-udsnit)
> mit bud er at dette er pascalstrenge: 21D0h 00 15 20 50 72 6F 6D ... "Prom checksum error" (IDE-selektion)
> tilføj din nye viden til projektet, commit

Resultat af de to hypoteser (begge BEKRÆFET, og begge mere præcise end udgangspunktet):
(1) "Skriftsnit" — ja, men posttabeller [kodebyte][scanlinjer], ikke raster, og 60 Hz-delen er
stride **15** (14 scanlinjer) med **egen raekkefoelge** (2Ah->2Dh->2Bh->2Ch, 5Fh udeladt); ved at
gaa tabellen via kodebyteene blev den fuldte (123 poster, styrtegn 01h-1Fh forrest). Rendering
afslørede **dansk nationaltegnspaesat (ISO 646-DK)**: 5Bh=Æ 5Ch=Ø 5Dh=Å 7Bh=æ 7Ch=ø 7Dh=aa — de
gamle .inc-kommentater paastod "Standard ASCII" og labellede 5Bh/7Bh som `\`. (2) "Pascal-strenge"
— ja for `diag_error_code_table` @2683h (`DB kode, DW ptr` -> **laengdebyte**, 32/32 gyldige,
slutter 26E6h); den anden tabel @264Bh er derimod 14 x `(DW ptr, DW len)` med ptr paa FOERSTE
tegn. `":Memory test :"` @21FBh peges der ingensteds fra.
Konsekvenser: `tools/data_shapes.py` (strings/font-detektor, vaendring via kodebyte +
udeladelsesrapport) og `tools/verify_font_incs.py` (uafhaengig byte-orakel for .inc-filerne) er
nye durable vaerktoejer; `disassemble_bootrom.py` er rettet (korrekt stride, 60 Hz-tabellen var
klippet halvt vaek, DK-etiketter, cwd-uafhaengige stier); .inc-filerne er regenereret og begraenset
byte for byte mod ROM (alle tre segmenter IDENTISK, 0 byte udenfor) uden at roere den haandverificerede
asm (0 diff-linjer). Regions-graenser i `compare_roms.py`/`disassemble_rom.py` er maalt og rettet
(PAL 01DDh-0B8Ch stride 11, NTSC 0B8Dh-2161h stride 15/29); derefter er 50 Hz-regionen 10/10 chunk
identisk i familien, og 60 Hz-regionen afviger med kun **9 byte af 5589** ved -3 B forskydning —
hele afvigelsen er post 6 / kode 07h, tom glyf i v2.1 men hul kasse i 1-5.1/2-4.0/2-5.1.

## 2026-11-30 (fortsat): hvilke filer, hvad var nyt, og proveniens

> "hvilke assembler filer skal jeg kigge på for at se hvad du har lavet?"
> "var rc759_bootloader_v2.1.asm ikke allerede lavet?"
> "var der nogen af bootprommerne på rc700.dk der modsvarer den disassemblerede bootprom?"

Svar (verificeret): (1) fire artifikater — `rc759_bootloader_v2.1.asm` (asm-kilde,
fontene er %include linje 449-456), de to `font_*.inc` (hvor byte-rettelserne sidder),
og `variants/*.asm` (heks-listinger med klassifikator, IKKE kilde). (2) Brugeren havde
ret: ASM-filen er fra **2026-11-22** (`dce6691` + 6 commits samme dag), begge .inc'er
også; dagens eneste aendring der er 2 kommentarlinjer (`749bbaa`). (3) **Ja, præcis een**:
rc700.dk's `RC759_ROM_v1-2.1_ROA956-ROA955.rom` er **byte-identisk** (SHA1 a8592d61…,
crc 3a777d56) med `mame/roms/rc759/rc759-1-2.1.rom`, dvs. det billede ASM'er'en er
dissekret fra. De oevrige RC759-billeder er ligeledes byte-identiske med MAME-kopierne
(902dc5ce / f50afe5d / 23c4473c); alle seks PROM'e er indbyrdes forskellige.
Konsekvens: nyt underkommando `compare_roms.py provenans` (MAME-kopi mod download,
byte for byte; `KUN ÉN KOPY (ej provenstjek)` når filnavnene er ens, sa paastanden
aldrig bliver cirkulaer — negativ kontrol: oedlagt fil -> "AFVIGER 1 byte", manglende
download -> "DOWNLOAD MANGLER", exit 1). RC750 v6.0 SHA1 maalt og indsat i registeret.

## 2026-11-30 (fortsat): ROM'erne i projektet

> "gem de hentede prommer i projektet"

De fem rc700.dk-downloadene er commitet i `tasks/rc759-bootprom/roms/` med rc700.dk's
egne filnavn (5 x 32 KB = 160 KB) — MAME-traenet er gitignored og kan slettes uden at
corpus'et forsvinder. Nyt: `compare_roms.py hent` (downloader manglende filer, skriver
kun naar crc32+sha1 stemmer, via `.part` + `os.replace`) og `manifest --skriv`
(generator for `roms/MANIFEST.md`). `locate()` faelder tilbage til arkivet, sa alle
underkommandoer virker paa en frisk clone (verificeret med RC7XX_ROOT-falsk rod);
`provenans` skiller nu paa MAME-kopi og arkiv-kopi og checker SHA1 mod registeret i
BEGGE tilfaelde (foer blev SHA1 kun tjekt naar der var to kopier). Systemisk rettelse:
en haandskrevet checksum-tabel i MANIFEST drev med det samme (`ROB614-613` mod
virkelighedens `ROB614-ROB613`) — tabellen er derfor genereret, ikke skrevet.
Negativ-kontroller: flippet byte i arkivet -> `AFVIGER 1 byte` + `AFVIGER <sha>` +
FEJL (1); afvist download (forkert indhold / halveret laengde / rodet halvdel) ->
AFVIST, ingen fil paa disk; rigtig download fra rc700.dk -> HENTET (verificeret).

## 2026-11-30 (fortsat): hvem ligner den dissekerede PROM mest?

> "godt, hvilke af de øvrige bootprommer minder mest om den vi allerede har disassembleret?"

Svar: **de tre RC759-soeskende (1-5.1, 2-4.0, 2-5.1) er noejagtigt lige naere**;
`rc750-6.0` er entydigt fjernest. Raa byte-diff duer ikke som maal — den udpeger 2-4.0
med 19 byte mod de andres 30166, men det er stoej, for de arvede data-regioner ligger
forskudt -3/-4 B, saa fast offset taeller identisk indhold som forskelligt. Nyt maal:
`compare_roms.py overlap` (andel af v2.1's 64-byte vinduer der genfindes uanset offset,
ensartede blokke fratrukket): DATA 163/225 = 72,4% for alle tre, KODE 17/263 = 6,5%;
rc750 7,1% / 3,8%. Vaerktojet udskriver sin egen positive kontrol (TJEK-50Hz = 38/38 =
100% for familien, 0% for rc750/rod398). Bivinding: '0/66 chunk'-paastanden praeciseret
— faelles kode findes ved 64 B (17 vinduer ~1 KB), kun intet ved 256 B. Praktisk
konklusion: spørgsmålet er galt stillet, familien er ét arbejde (5 byte imellem), men
v2.1's ASM overfoerer ikke paa den.

> "er rc759_bootloader_v2.1.asm byteidentisk med prommen?"

Svar: **nej — og det kan en tekstfil ikke** — men den er **byte-eksakt for alt hvad
den udtrykker**: nyt vaerktoj `tools/verify_asm_coverage.py` rekonstruerer PROM-billedet
fra ASM'alene (byte-annotationer, offset-annotationer, loebende data, `ALIGN`, de to
font-.inc, samt EQU- og etiket-adresser til symbolske DW-indgange) og sammenligner med
den CRC-tjekkede ROM. **32739/32768 byte = 99,91% daekket, 0 byte-afvigelser.** Eneste
hul: 29 byte @12C3h-12DFh, den ubenyttede 60 Hz-post som genereren springer over efter
aftale. Negative kontroller (muterede kopier): aendret hex-literal -> 1 afvigelse
@3D05h; flippet byte i instruktions-annotation -> 1 afvigelse @3846h; slettet linje ->
daækning -2 B uden falsk alarm. Faldgruber fundet undervejs: `0B000h` skal laeses som
hex foer `0b`-binaert (ellers meldes 2 byte som hul), og to haandskrevne DW-linjer ved
7F80h/7F84h bryder genererens konvention og anfoerer ABSOLUT ROM-offset.

## 2026-11-30 (fortsat): assembleren er ASM86 under emu2

> "det er asm86 under emu2 du skal bruge"

> "det er meget vigtigt at linjeskift er CR+LF under CP/M ellers opfattes det bare som en lang linje"

> "fortsæt"

> "det ser ud som om det tool der skal oprette filer har en lidt anden parametre end du tror, kan du ændre din opførsel?"

> "det kan være du skal sætte punktum foran.  Læs eventuelt ASM86 manualen (sig til hvis du har brug for hjælp med at finde den)"

> "skift til dansk"

> 'Viewing file view file "view_range": Expected array, received string' (tool-fejl i
> visning af asm86_port.py — formatfejl i mine view_range-argumenter)

## 2026-11-30 (fortsat): sproget er dansk

> "fakta:  Altid tale dansk"

Optegnet fordi svarene var gledet over i nynorsk (ikkje/difor/køyr/kjelde) mens
asm86-arbejdet stod på. Regel: tasks/memory/feedback_tal_altid_dansk.md.

## 2026-11-30 (fortsat): ASM86-manualen oplyst

> "asm86 dokumentation findes i http://bitsavers.informatik.uni-stuttgart.de/pdf/digitalResearch/cpm-86/CPM-86_Programmers_Guide_Jun81.pdf"

Hentet (5,7 MB, 131 sider) til den kanoniske manual-mappe
`cpm86-crossdev/docs/manuals/` — først søgt efter filnavn i hele workspacen, jf.
regeln om at søge før download. Tekst ekstraheret med PyMuPDF til `.txt`
(samme konvention som `DRI_C_Programming_86`). Manualen bekræfter de målte
E-koder (tabel H-1) og forklarer flere målte opførelser: instruks-sætninger
skal ligge i CSEG (ASM86 har ikke `SEGMENT`/`ASSUME`/`ENDS`), `DB`/`DW` kender
ikke `?` (uerklæret lagring er `RB`/`RW`/`RS` med antal), directive-navnet må
IKKE have kolon (derfor E5+E0 på `lbl: DB ...` på én linje), `!` er
linjeafslutter, `.`-operatoren er den dokumenterede måde at skrive absolutte
adresser på (`MOV BX, ES:.4000H`), og `DD` er det dokumenterede far-pointer-
direktiv (offset først, segment øverst).

---

## 2026-11-30 (sen aften): ASM86-manualens indhold skalre i projektet

**Prompts:** `gem din nye viden i projektet'`

Manual-digesten (baggrundsagent) blev krydstjekket mod `CPM-86_Programmers_Guide_Jun81.txt`
med egne grep — intet citat er ført videre uden at staven er fundet i tekst-laget.
Nye regulatorske regler lagret i `tasks/memory/reference_asm86_emu2_dialect.md`
under «Yderligere manualregler», «Rettelsesbilaget overstyrer §2–§5», «OCR-fælder»
og «Krydstjek af manual mod proberne»: decimal som standard + krav om ledende
`0`/ciffer i hex-tal, de tre CSEG-forme (bart/relokabelt, numerisk/absolut, `$`),
at vor port slet ikke skriver segmentdirektiver (kun `ORG <flad>`), `DW label` =
offset mod `DD label` = offset+segment, `END` uden operand, `JMPS/JMPF/CALLF/RETF`
som mnemonika (ingen `FAR PTR`/`NEAR PTR`), `?` kun som OCR-støj, tabel H-1
0–24, og at DR's rettelsesbilag (sider 124–126, feb 1982) overstyrer §2–§5:
forward-reference i `EQU` er fejl, `!` ignoreres i kommentar, `IF` må nestedes 5,
nye mnemonika `JC JNC CMPSB..STOSW`, præfiks tilladt i streng-kildeoperand,
relationale operatorer giver `0FFFFh`, `INCLUDE`'s standardfiltype er `.AS6`
(modsigelse til §3.5). Ny ledende mulighed: manualens eneste trykte numeriske
forskydning står FORAN klammerne (`1[bx+si]`, assembleret med 0 fejl) — en mulig
vej udenom `DB`-faldet for de fire `[SI]+label`-instruktioner; endnu ikke probet.
Quickreference på 978 linjer ligger nu i `cpm86-crossdev/docs/manuals/ASM86_Quick_Reference.md`.

## 2026-11-30 (nat): 80186-spørgsmålet, capstone-oraklet og de otte hop

> "der sidder en 80186 i rc759 og rc750"

Svar på opfølgningen om `DB 02Eh, 0F7h, ...`: målt på ASM86 (probet p20) er
`2E F7 BC 7F 03` = `IDIV CS:WORD PTR 037Fh[SI]`, altså **almindelig 8086**
(F7 /7 = IDIV), ikke en 80186-instruktion. Intel 80186 HRM side 29 nævner de
eneste ægte 80186-tilføjelser i PROM: `PUSHA`/`POPA` (ASM86: ERROR NO 1).
HRM har ingen byte-opcode-tabel (175 sider, 0 forekomster af F6/F7 som opcode),
så målingen på ASM86 er oraklet.

> "der har tidligere været fundet en god disassembler i python. måske prøv den?"

Fundet var capstone 5.0.7 (allerede installeret) og
`rc700-gensmedet/rc759-gsx/disasm/disasm.py` (303 linjer). Den sidstnævnte er
**ikke anvendelig her**: den parser CP/M-86 `.CMD`/`.SYS` med 128-byte header
og 8 gruppedeskriptorer (GSX-driver), ikke et råt 32 KB PROM-billede. dens
*motor* er capstone `CS_MODE_16` — præcis den jeg brugte direkte som uafhængig
dekoder, og den falsificerede min egen `[SI]`-tese om `FF 2E` (16-bit:
mod=00/rm=110 er disp16 direkte adresse).

> "fortsæt"

Ført ud: de otte tidligere `DB`-hop er nu rigtige instruktioner
(`CALL CS:WORD PTR 2935h[BX]`, `JMPF ES:DWORD PTR .4B79h`, ...), alle målte
byte-eksakte; ASM86 0 fejl; `.H86` mod PROM 32768/32768; sætningsorakel 0/0/0;
dækning byte-eksakt. Bifang: sætningsoraklet afslørede at 21 DATA-labeler blev
ankret af en drivende tæller (i stedet for dekodningens blokhoved) — rettet i
`blokkadresse()`. Detaljer i `reference_asm86_emu2_dialect.md`.

## 2026-11-30 (aften): "hvorfor var dette svært" + "tilføj din nye indsigt til projektet"

> **Prompt:** "hvorfor var dette svært. hvordan skulle ejg have instrueret dig"
> **Prompt:** "tilføj din nye indsigt til projektet"

Fire grunde til at det var svært (alle fra denne opgave): (1) kvalitetsmaalet
"forbedre assembleren" havde ingen maalfunktion, og jeg valgte selv en darlig proxy
(antal DB-saetninger) — DB er den korrekte laesning for data; (2) to adskilte
fejlrum hvor det ene skjulte det andet: kan ASM86 skrive formen vs. er de opslaaede
vaerdier (labeler/EQU) korrekte — et DB-fald gor det sidste fuldstaendigt usynligt,
derfor kom label-fejlen (2374h mod 262Dh) som et chok; (3) ASM86 har ingen brugbar
syntaksdokumentation, saa ethvert formspoergsmaal loeses empirisk med prober — det
havde vaeret billigere at maale dialekten faerdig i én omgang foer enkoder-aendring;
(4) min egen status i memory var falsk ("kun eet DB-fald tilbage"; det var 11), og
capstone gik ind som "sandhed" i én omgang men burde altid vaere modtilbud.

Optegnet som `tasks/memory/feedback_two_error_spaces_and_measured_proxies.md` med
 indekslinje i `MEMORY.md`, og de tre regler der vejer tungest er flyttet ind i
`CLAUDE.md` under "Reverse-engineering toolchains (ASM86 / emu2 / PROM-orakler)".

## 2026-12-09 (rc75x-ccpm / CPADDNET segment)
- "der er sket en del arbejde i dette projekt. undersøg og giv en status"
- "lad os kigge på rc75x-ccpm" / "de hænger nok" / "programmet er interaktivt men kan tage input fra fil" / "den hængrt" / "fortsæt" (x4) / "hvordan går det?"
- "hvis det går langsomt så træd tilbage og lav en plan"
- "Jeg skal til at gå. Stop for nu, og gem din viden i projektet så du eller en anden ai kan fortsætte"

Status da segmentet stoppede: CPADDNET-byte-exact-arbejdet er midt i en
trace-dyk-phase. Beslutningsfunktionen for sletningen af BDOS-jumptabellen er
lokaliseret i cpu-tracet (flat 0x1428-0x1572, bd6-loggen); det næste eksperiment
(erstatning af bd7 med korrekt base-input + indholdsfingerprint-rw-log) er
klargjort men ikke kørt. Al viden + næste eksperimentrække ligger i
`tasks/memory/reference_cpaddnet_merge_trace_state_2026_12_09.md`.
emu2 har en bunke uforpligtede trace-ændringer (dokumenteret i noden) — commit
venter på ordre.

- "chatgpt har fundet ud af at PICCOLINE Brugervejledning feb 1985 indeholder instruktioner. chatgpt fandt ogsa dr net manualen - tekstudgave paa archive.computerhistory.org 102762473 - find evt original pdf/tiff ogsa. gem dr net manualen i projektet"

- "ved du nok nu til at kunne genbygge korrekt?"
- "hvis du kører i løkke så træd et skridt tilbage og genovervej planen"
- "forklar 'den ene sentinel-beregning mangler'"
- "giv status"
- "har du brug for en bedre model for at kunne det her?"
- "fakta: ingen gaet. Opdager du du gaar i loekke, saa traed tilbage og bed om vejledning"
- "gem al ny viden i projektet inklusiv den nye plan"
- "der er sket en del arbejde i dette projekt. undersøg og giv en status"
- "lad os kigge på rc75x-ccpm" / "de hænger nok"
- "start mame, så prøver jeg"
- "jeg nåede det ikke"

## 2026-12-15 (rc75x-ccpm / XIOS-multiversion-undersøgelse)

- "en anden ai var ved at konsolidere de forskelige ccp/m-86 versioner til piccolinen. Undersøg hvor langt vi var nået da den løb tør for tokens"
- "2+2" / "jeg har godkendt shellcommands" (session-styring)
- "er der flere xios versioner vi mangler?" (dækningsaudit -> plan §2.3, PROGRESS #19, memory-node)
- "vi er ligeglade med versioner der ikke findes diskettebilleder der indeholder" (afgrænsning: matrice = v1.0/v2.2/v2.3/v3.1; v3.0/v4.0/v5.0 uden for scope)
- "du har undersøgt bitarkivet direkte og rc700.dk om vi har andre versioner end dem vi har set?" (live-gennemgang: RC759=192/192 komplet; RC750/Partner 131 ukcachet; 18 diske nedhentet+scannet; XIOS 1.0/2.1/2.2/3.2/3.3/4.1/6.0.1+386; CR Diplomat 16 fundet; v4.0-notes-Rettelse; rc700.dk=r3.2-kilden -> plan §2.4, PROGRESS #20, memory-node)
- "der er også et rc750 keyword der modsvarer partner - piccolinens business model" (bekræftede RC750-relevans; RC750-siden gennemgået — SW1500-linien fundet der)
- "hvorfor har du opdaget cr16=" (opdagelsesspor: CR/CR16-keyword-grenen + banner-bevis; besvaret)
- "jeg tror CR/CR16 er rovsing maskiner, dem er jeg ikke interesseret i" (scope-beslutning: CR16/Rovsing UDE af scope; markeret i plan §2.4 + memory-node)
- "jeg vil gerne undersøge om partner xios ligner piccoline xios nok til at det giver mening med en enkelt samlet kildetekst" (5 Partner-XIOS.CON + r3.3 CCPM.SYS udtrukket og shas-festet; 16B-matrix korrigeret for fyld-bloktefed; probe/IVT-skel + meddeleelseskatalog + feature-evolution verificeret på binærniveau; 0x593d-modstrid flagget; verdict: JA, én fælles kilde berettiget -> plan §3 ny undersektion, PROGRESS #21, memory-noder opdateret; v2.2-oraklet flyttet scratch -> dist/sw1400-v2.2/)
- "v3.3.1 er formentligt en bugfix, hvis ikke i xios, så i nogen brugerprogrammer. Måske netværktøjerne?" (r3.3 vs r3.3.1 fuldt verificeret diff: XIOS byte-identisk; net-værktøjer kun serial-restamp 008287->009900; eneste reelle ændring = WDVEDL.CMD backup-module Version 3.3->3.5 +1152 B med ny "Sikkerhedskopi fejlbehæftet"-advarsel; CP/M-86 diskformat kalibreret mod orakler med ny partner_dir_extract.py; indledningsvis forkert diff-liste var parser-artefakt og skrev never til projektfiler -> PROGRESS #22, memory-node opdateret)
- "er wdvedl et program til at sikkerhedskopiere harddisken og lignende?" (ja: WDVEDL = Winchesterdiskvedligeholdelse med sikkerhedskopiering til/fra båndstation; strenge + int28h-fn53/56-probe verificeret -> PROGRESS #22/#23)
- "at serienummeret har ændret sig skyldes formentligt at disketterne stammer fra forskellige licenstagere" (hypotese noteret; PROGRESS #22: ingen licenstager-navne på diskene, DRI-masterserial pr. presning lige så plausibel -> ubekræftet)
- "'VEDL' er med meget stor sandsynlighed 'VEDLIGEHOLD'" (bekræftet med strenge fra begge bags: System Vedligeholdelse/Diskettevedligeholdelse/Menuvedligeholdelse -> PROGRESS #22)
- "hvordan taler wdvedl med en båndstation?" (dybgående RE: ingen port-I/O i WDVEDL; int E0h-køer MXcass (maskingård) + Tmp?; int28h fn56 = versions-gatel capability-probe (kun når XIOS >= 3.0); fn56 i genbygningen = scroll-mode-NVRAM -> bånd-mekanismen FORBLEVER UAFKLARDET; Partner dispatch + reject-set-kortlagt -> PROGRESS #23)
- "stop for nu og gem din nye viden i projektet og så tilbage til xios piccoline/partner fælles" (WDVEDL-bånd-undersøgelse sat på pause; viden gemt; tilbage til fælles XIOS-kilde)

## 2026-12-16 (rc75x-ccpm / Partner-hardware-RE + 6845->82730-korrektion)

- "mod4_xios.asm er den oprindelige db-styrede disassemblering, den er langt ældre end piccoline xios" (proveniens-note; mod4_xios.asm genfundet i scratch/tmp/mod4_xios.asm — byte-disassembly af CCPM.SYS' XIOS-modul -> PROGRESS #24)
- "den er ikke ældre som i en gammel xios verison, men den stammer fra før alt det arbejde der er lavet med at gøre xios læselig. Stop og gør status" (præcisering: mod4_xios.asm = for-læsbarheds-arbejdet, ikke en ældre XIOS-version; status leveret)
- "ret noterne" (noter rettet: proveniens for mod4_xios.asm)
- "jeg tænker at den ældste xios version til partneren du ahr fundet er nok den enkleste, prøv at se om du kan få den ind i den fælles xioskildetekst" (Partner v1.0-analyse: delt v1.0-rammeværk verificeret; men dominerende omkostning = hardware-driver-RE, version-uafhængig -> scope-fork (a/b/c) til @ravn; PROGRESS #25, plan §3)
- "jeg vil gerne have en plan for fuld hardware-re. Du kan bruge mame til at forstå hardwareforskellene" (go-ahead for (a): plan-partner-hardware-re-2026-12-16.md leveret — WP0-WP7, MAME rc750 som dynamisk orakel; undervejs 6845->82730-korrektion verificeret mod Partner Guide §4.1; PROGRESS #26)
- "rc750 fontene har flere pixels end rc759 fontene" (bekræftet: 9×14 DK914 vs 7×10 DK710; font loades af boot-ROM, XIOS har ingen font-data; crtdata.asm forudsiger allerede begge geometrier -> hardware-RE-plan + memory-node reference_partner_display_82730.md)
- "det behøver ikke være 1.0 først, det var bare mit gæt på det der var nemmest. Hvad tænker du?" (§0 revisiteret: v1.0-first fastholdes, men begrundingen ændret — ikke "ældste=nemmest" (hardware-RE er version-uafhængig, rækkefølge påvirker kun logik-laget) men (1) skelet-match IF NOT HAS_CCPM31, (2) eneste boot-verificerede MAME-pairing SW1500_2.0.imd, (3) ingen ulåst K-tabel-blokering; r3.3 = produktions-destination; nyt WP0-diagnostik: booter r3.3-IMD'erne i MAME? Beslutningen reversibel — WP1-WP7 identiske uanset rækkefølge)
- "er der behov for at checke at en given versoin faktisk booter i mame?" (ja, men skouperet: én gang pr. ubekræftet disk, ikke pr. build — byte-identitet på en boot-verificeret disk subsumerer boot; forbehold: MAME rc750 emulerer ikke SCSI/LAN, så boot-fejl kan være MAME-hul; WP0-r3.3-diagnostikafgørelsen uændret)
- "start" (WP0-eksekvering påbegyndt; §8-varerne alleredea udført + Piccoline-gate genvalideret 7/7; blocker fundet: INGEN eksisterende MAME-binær indeholder rc750-maskinen — dec 10-/nov 23-builds havde SOURCES-filter kun rc759.cpp; genopbyg med rc750.cpp i SOURCES iværksat; wrapper scripts/rc750_re.sh + probes scratch/rc750_sys_type_probe.lua + scratch/rc750_boot_diag.lua skrevet -> PROGRESS #27)

## 2026-12-17 (billedinput-test + RC750-bootprom-status + uasm-port af bootprom)

- "prøv igen med at kigge på en billedfil" / "2+2" / "vælg en, jeg skal bare se om det virker" / "prøv igen" / "prøv billede igen" (billedinput-test af non-vision-model; konklusion gemt i reference_copilot_image_input.md)
- "fortsæt fra hvor vi nåede til" (genoptagelse efter compaction; memory-scan + status)
- "hvor er vi nu?" (status: RC750-bootprom-RE, WP1-webpack)
- "det lyder som CMD-headeren i de 128 bytes" (brugerens hypotese inddraget i diskussions-sporet)
- "fortsæt" / "fortsæt til det bliver svært. Vær omhyggelig og grundig" (dybdegang RC750-bootprom)
- "gem din nye viden i projektet" / "jeg skal kunne fortsætte med en anden ai. gem al relevant viden i projektet og commit. Har vi udståender?" (viden gemt + committed: c4f9b84 WP1viden, 6569ef8 WP2 rodkaek DB-fald; memory-noder opdateret)
- "undersøg hvor vi nåede til :)" / "hvor meget mangler?" / "er vi færdige med bootprom?" / "alle rc750 boot proms?" (status-throughgang: v2.1 færdig på v2.1-niveau; v4.3/v6.0 mangler WP3+)
- "ok, det er 4.3 og 6.0 vi skal nå til at have samme niveau som rc759" (målet dokumenteret i reference_rc750_bootprom_re.md)
- "hvorfor asm86, er bootprom ikke migreret ti uasm?" (begrundelse: ASM86 er oprindelses-oraklet; uasm = uafhængig encoder -> probe-fundet)
- "jeg vil gerne lave et forsæg om at migrere bootprom til uasm i en ny branch" (go-ahead: gren bootprom-uasm; port_from_asm86.py R1-R10 + build_and_verify.py; VERDICT: BYTE-EKSAK MATCH 32768 B CRC32 3a777d56 -> se tasks/rc759-bootprom/uasm/README.md + reference_bootprom_uasm_port.md)

## 2026-12-18 (WP3: ASM86-dialektport af v4.3 + label-diagnose)

- "jatak" / "hvor er vi nu?" (genoptagelse efter compaction; memory-scan; status: WP1/WP2 klar, WP3 næste)
- "jatak, fortsæt til det bliver SWTERT" (go-ahead: WP3 ASM86-dialektport af v4.3, dybdegang)
- WP3-udførsel [V]: emu2+ASM86 1.1-kæden verificeret (rygeprøve 0 fejl, build-map scratch/tmp/bp-a86); 11 konstruktions-prober + 5 spring-form-prober målt (PUSHA/POPA -> ENO 1; **LOCK MOV accepteret** -- reglen "LOCK MOV->DB" fra v2.1 var uasm-specifikt og gælder IKKE i ASM86; INT/REP MOVSW/STOSB OK; rå-hex-spring -> ENO 7; labels baglæns+fremad OK); `asm86_port.py` processor v4.3-listingen (10077 linjer flat output). Montering = 647 fejl. **Hårdtværsproblem diagnosticeret:** ASM86 1.1 kræver symbolike labels for alle direkte grenmål (rå hex/EQU -> ENO 7); v4.3 har kun 6 labels -> 1629/1647 fejl. Fix-sti (auto-label alle grenmål) + probetabel gemt i `reference_rc750_asm86_dialekt.md` ( ny node + MEMORY-index + WP3-status i reference_rc750_bootprom_re.md). Fix ikke implementeret -- bevidst "det bliver SWTERT"-checkpoint; approach-valg (disassembler vs post-pass labelizer) åbent.

## 2026-12-18 (source-level mapping v4.3<->v6.0)

- "jeg vil stadig gerne analyse om rc759 og rc750 bootprommer har overlap af kode/data der kan ligge i et fælles includefil" / "lige nu er vi ikke interesserede i at ændre oraklerne..." / "jeg forstår ikke hvad 'som standalone dokumentation...' betyder" / "jeg vil gerne have ændrede orakler med includefiler..." / "vi har ikke opdelt rc750 filerne i moduler som med rc759. Vil det give mening? ... gerne ændre kildeteksterne bare slutresultatet er byteidentisk" / "jeg tænker at fontdata nok let kan deles" / "jeg er ret sikker på at de nyere rc759 bootproms der understøtter partner skærm har to sæt fontdata" / "løs glyf 7 med en if-else-endif" / "har vi samlet 4.3 og 6.0?" / "kodeforskydninger kan skjule ens blokke, pga forskellige adresser. Derfor mapningen tilbage til assembler"
- Udfald [V]: §12.13 + `tools/map_v43_v60.py` — 93,1 % kilde-delt (streng 61,7 % + relink 31,4 %); store blokke = samme lininterval i begge filer; første reale region L4598 @0x3A5C; v6.0's +564 linjer fra L5026 (470-liners block @0x5F12); data-diff i beskedbåndet 0xFF8-0x1608. Fangst: [xxxxh] i kode-moduler = segment-offsets, ikke flat.

## 2026-12-18 (RC750-merge: fælles basismoduler, byte-identisk)

- "også gerne bootrom filerne" / "er der ikke rc750 font i rc759?" / "er rc750 bootprom font blot nok til at kunne køre opstartsrutinerne inden CCP/M startes?" / "det kan sagtens være en smutter at der er to strenge med tegn uden glyf. begynd den sidste mergeer"
- Udfald [V]: §12.14 + `tools/gen_rc750_base.py` — 4 fælles basismoduler
  med IF RC750_V60/ELSE/ENDIF-regioner + 8 tynde INCLUDE-drivere + 2 mains
  med flag. Kode-delt 8461/9092 linjer (93 %), 633 afvigelseslinjer, 471
  regioner. Tre label-beskyttelser: _V60-kollisionsomødninger (4 labels),
  alias-omskrivninger (~500), og def-rebind post-pass mod SequenceMachers
  falsk-ven-parring af bare defs (2 steder) — roden til de sidste 5
  v6.0-mismatch-byte. Orakler: v4.3 731d2f46 + v6.0 32d220c0 begge
  BYTE-EKSAKTE; RC759 3a777d56 uændret. map_v43_v60.py include-bevidst.
  Memory: ny node reference_merge_false_friend_def_pairing.md + index-entry;
  project_rc750_partner_boot_bringup.md var ikke indexeret — glip rettet.

## 2026-12-19 (RC750 kanonisk uasm-kilde, label-audit & RAMSEG)

- "hvor er vi nået til - qwen4 har lavet bootprom arbejde" / "forklar 2.1 redigerbarhed" / "jeg vil ikke vedligeholde asm86-stien..." / "1" (Model A: forfremmelse af `rc750_*_base.a86` til kanonisk kilde, direkte INCLUDEs, 8 wrappers slettet, `gen_rc750_base.py` + gamle ASM86-kilder arkiveret i `archive/`, `map_v43_v60.py` + README/docs/memory opdateret)
- "3" / "1" (målte ~60 % instruktions-overlap RC759<->RC750; overførte 47 verificerede labels + 8 RC750-rutiner = 55 navngivne labels i `rc750_code_base.a86`)
- "er der nogen du er i tvil om?" / CLion-inspektion / "ret den" / "ikke med equ men passende placering" / "er der andre vi kan gøre det med..." (rettede `selftest_run_test_step` + `selftest_main_loop`; oprettede `rc750_ram_vars.a86` med `RAMSEG SEGMENT AT 0000h` og 8 typede DS=0-variabler; verificerede `print_error_detail_field` @`0x086D`; alle 3 PROMs byte-eksakte)
- "gem din nye viden i projektet, commit og fortsæt" (viden gemt, Milestone 1 committet, næste batch påbegyndt)
- "højfrekvens" / "jatak" / "commit og giv status..." / "jatak" / "næste" / "commit, og lav en ny plan" (14+7 rutiner, 2 LAN RAM-variabler, kollaps af 394 IF-regioner, ASCII-formatering af data_base, ny 4-trins plan)
- "fortsæt" / "check kvaliteten først" / "jatak" (Trin 1: udredte 0FF8h-datahale, 29 data-labels, 27 kollapsede data-IF-blokke)
- "jatak" / "commit og fortsæt" (Trin 2: LANWORK/DISKWORK i rc750_ram_vars.a86 + 103 refs; Trin 3 Batch 1: 14 rutiner + dma_ctrl_port, 87,6 % CALL-dækning)
- "har du brug for at genlæse manualen..." / "jatak" / "jatak. Lav et issue på at dokumentere rc-net protokollen. fortsæt" / "jatak" (verificerede §3.2 NVRAM + §10.4.3 RCLLC mod Partner Guide, oprettede `ravn/rc7xx-work#26`, Trin 3 Batch 2+3 -> 124 navngivne labels / 91,7 % CALL-dækning, Trin 4 dokumentation + commit)
- "tag de sidste" / "commit" / "hvor mange l-labels er der nu?" / "jeg vil gerne have at alle blokke der afsluttes entydigt med RET/RETN har en ekstra blank linje" / "er der noget tilbage hvor du er i tvivl om det er kode eller datea?" / "jatak" / "ved du hvad V24 DOWNLINE LOADER gør?" / "ok, tilføj denne viden til projektet" (færdiggjorde 100,0 % navngiven direkte CALL-dækning / 175 rutiner, indsatte 284 blanke linjer efter RET/RETN, rettede data-som-kode i V24/data, afkodede V24 Downline Loader og dokumenterede den i §12.15, memory og prompts)
- "jeg vil gerne have fjernet alle ; [F2881: 83 F9 00] kommentarene..." / "understøtter uasm lokale labels?" / "undersøg hvor du kan bruge proc near" / "du behøver ikke give korte genbrugelige navne inde i proc near, men skift" / "her er ax vist en streng..." / "jeg vil gerne have kortlagt variable..." / "navngive strengene" / "er der fler ramseg?" / "analyser dem..." / "jatak" / "mangler der mere?" / "inden du fortsætter er følgende altid et tegn..." / "er der andre det giver mening at lave som makroer?" / "jatak" / "og resten" / "commit" (fjernede 8.761 `[Fxxxx: ...]`-kommentarer + tilføjede kolonne-45 pseudokode, konverterede 162 rutiner til `PROC NEAR`/`ENDP` med 644 lokale `Lxxxx:` og 20 globale `Lxxxx::`, kortlagde 33 typede `RAMSEG` `DB ?`/`DW ?`-variable / 135 refs, navngav 43 strenge / 66 `OFFSET str_*`, tilføjede 9 makroer `PUTC`/`PUTS`/`GOTOXY`/`OUTB`/`OUTW`/`LOAD_DS_RAM`/`LOAD_DS_PROM`/`DELAY_BUSY`/`WAIT_TICKS` / 331 kald, verificeret byte-eksakt `731d2f46` / `32d220c0`)
- "dette ligner noget der slår op i en tabel..." / "jatak" / "er der flere af den slags" / "jatak" / "dette kan måske forklares ved at koden er større..." / "jatak" / "modsvarer interrupt tabellen rigtige labels?" / "ja, men kan det ikke laves som 4-byte pointers og så bare skrive navnet?" / "kan vi få en linker på uasm?" / "jatak" / "commit" (navngav 14 `str_test_*`, 8 `str_medium_*`, 15 `selftest_XX_*`, 20 `isr_*`, 4 boot-medium-, 12 V24 BDOS- og 7 cfg_menu-handlere; opdelte `PROMSEG` i 4 segmenter `DATASEG`/`CODESEG`/`RESETSEG`/`VECSEG`; skiftede `build_and_verify_rc750.py` til `uasm -omf` + Open Watcom `wlink` med native `DD <isr>`, `JMP FAR PTR` og automatisk `0FFh`-padding; nedbragte `IF RC750_V60`-blokke til `26`/`8`/`0`/`0`; verificeret byte-eksakt `731d2f46` / `32d220c0`)

## 2026-12-20 (Open Watcom CP/M-86 portkvalitet)

- "lav en samlet plan" — konsolideret kvalitetsplan i `tasks/todo.md`:
  først verificér en baseline for `bld/clib/cpm86/`-aux-libben (den eksisterende
  all-models gate bygger legacy `contrib/.../port`), derefter fail-før-fix
  regressionstests for de fem statiske review-fund, audit af cgsupp-linkdækning
  (#50), og til sidst modelmatrice, runtime-oracle og dokumentation. Medium
  stdin #23 holdes som et separat legacy-spor; ingen kodeændringer eller PR.
- "fase 1" — verificerede gren/base, modelmakefiles og builder-installstien;
  kanonisk `builder rel` baseline fejlede ved CP/M-86 compact-model `pia.obj`.
  Ingen runtime-tests pga. ufuldstændig aux-lib-modelmatrix; detaljer og
  før/efter-hashes i `scratch/tmp/ow-cpm86-phase1-env/baseline.txt`.
- "undersøg" — sporede `!inject pia.obj d16` til en manglende build-afhængighed
  mellem cpm86-aux-lib og cgsupp: objektet findes i alle fem cgsupp-modeller,
  men cpm86-leafen kan ikke slå det op eller stage det. `builder rel` (mc) og
  direkte `wmake -n` (ms) fejler; korrekt integrationsmekanisme er endnu ikke
  valgt, og ingen kodeændring blev lavet.
- "løs det" — ændrede `cpm86/objects.mif` til at injicere de model-specifikke
  cgsupp-objektstier; alle fem cpm86-leaf builds lykkes, og arkivlisterne har
  `__PIA/__PIS/__PTC/__PTS`. `builder rel` passerer cpm86 og stopper senere på
  et separat Linux POSIX `dirent64.d_reclen`-buildproblem; installerede libs og
  runtime-baseline er derfor endnu ikke fornyet.
- "fortsæt" — `builder -i` returnerer fortsat exit 1 pga. andre platformmål,
  men kører ACOPY; installerede cpm86-biblioteker matcher nu alle fem friske
  målhashes. `owcc -bcpm86`-runtime-proben kører i s/m/c/l/h; O_TRUNC uden
  O_CREAT opretter fejlagtigt en manglende fil i alle fem modeller, mens
  eksisterende-fil- og O_CREAT-kontrollerne passerer.
- "fortsæt" — dokumenterede og målte `sbrk`, `hfree`/`__FreeSeg` og
  handle-I/O i alle fem modeller. Negativ `sbrk` har ingen fastslået CP/M-86
  shrink-kontrakt; hfree/FreeSeg mister M_ALLOC-frigivelser, og direkte
  O_TEXT read/write mangler CRLF-konvertering, mens O_BINARY og stdio-kontroller
  passerer. Ingen produktionskode ændret endnu.
- "fortsæt" — auditerede helperdækningen gennem `owcc -bcpm86` i s/m/c/l/h:
  signed/unsigned 32-bit multiply/divide og `ldiv` passerer; WLINK-maps viser
  `i4m`, `i4d` og `ldiv086` fra hver models DOS CRTL. 32-bit variabelskift
  kompileres inline uden `sard/shld/shrd`-symbolreferencer. Ingen nye
  cpm86-objekter blev injiceret. Genkørte derefter hfree/FreeSeg, O_TEXT og
  O_TRUNC-proberne i friske mapper og oprettede `contrib/ravn/cpm86-auxlib-tests/`;
  alle 20 model/test-celler fejler på uændret kode. En først grøn O_TRUNC-celle
  skyldtes inverteret runner-forventning (`missing_ok=1` ved korrekt open-fejl);
  rettet efter kontrol af API-kontrakten og filens sideeffekt.
- "commit" — implementerede og commitet som `open-watcom-v2` `3dd64ab777`:
  M_FREE-baseret `hfree`, O_TRUNC-fejl for manglende
  filer og O_TEXT-konvertering kun i offentlige handle-`read`/`write` (q-I/O
  forbliver rå for stdio). LRBC afgrænser tekstfilens sidste record; tilføjede
  kald-/recordgrænsetests. Hele matricen passerer 20/20 i s/m/c/l/h.
- "genoptag cp'/m-86 arbejfet" — genoptog CP/M-86-kvalitetsplanens PCH/DWARF-
  fixture. Minimal 16-bit fixture kompilerer med exit 0 via både `owcc` og
  direkte `wcc`, men `-fh=pch.pch` opretter ingen PCH, også med
  `-fi=pch.h`. Ingen tracked produktionskode ændret; næste debug-tilgang
  afventer efter to forsøg uden målbar bevægelse i PCH-størrelse.
- "kør" — byggede WLINK på ny og verificerede en frisk CP/M-86 DWARF-stack:
  alle 34 CU/aranges-enheder har `addr_size=2`; analyzeren finder `inner` og
  `main` med korrekte argumenter/lokaler; konverteret ELF viser `inner` og
  locals i LLDB. Artefakter ligger i
  `scratch/tmp/cpm86-dwarf-stack-2026-12-20/`. `rel/armo64/wlink` er fortsat
  gammel; PCH-fixture er fortsat et separat, uløst spor.
- "skal der mere debuginformation til?" — nej for den afprøvede stack:
  rettede LLDB's terminal-unwind ved at udelade FDE'en for yderste kendte
  frame. Backtrace viser nu `inner` -> `main`, og LLDB kan læse `a`, `b`,
  `sum`, `magic`, `x` og `y`; `make -C emu2-cpm86 check` passerer, men
  ASM86-testen blev sprunget over pga. forkert `root`-sti fra Makefile.
- "asm86 burde være tilgængelig i projektet" / "kør den" — staged
  `cpm86-crossdev/share/cpm/asm86.cmd` findes; den tidligere skip skyldtes
  `root=emu2-cpm86` fra Makefile. Kørte no-truncate-testen med korrekt root
  under PTY: PASS, inputfilen forblev 240 bytes.
- "jeg er interesseret i at få dwarf hen et sted hvor det kan bruges til at
  analysere et program med. Gerne live i debugger men også gerne ved at emu2
  kan lave et coredump ved afslutning som en debugger kan forstå" — afgrænsede
  to spor i `tasks/todo.md`: færdiggør den allerede afprøvede DWARF-core ->
  LLDB/CLion-arbejdsgang først, derefter prototype live debugging via emulator-
  debug-transport med CP/M-86 segmentkortlægning.
- "jeg vil også gerne have at dwarfinformationen er af en kvalitet at man kan
  analysere hukommelse og stak som de oprindelige strukturer" — opgraderede
  acceptkriterierne: bevar typegrafer, aggregate-layouts, arrays og nær/far
  pointere i både core-analyzer og LLDB-konverter; test lokale og globale
  objekter med uafhængigt layout-orakel før post-mortem/live-sporene afsluttes.
- "fortsæt" — verificerede en ægte emu2-core i LLDB, rettede aktiv-frame- og
  DGROUP/DS-kortlægning, og dokumenterede begrænsningen for ikke-DGROUP data.
- "vil du give et forsøg" — rettede near-return-unwind og kontrollerede både
  `inspect -> main` og far-call-kontrollen `inner -> main` i LLDB.
- "jeg kunne godt tænke mig man kunne sende et signal til emu2 så den dumper
  det den kørers \"coredump\"." — `SIGUSR1` bestiller et separat
  `EMU2_COREDUMP`-snapshot uden at stoppe gæsten; verificeret med CP/M-86,
  gentagne signaler og en gæst, der venter på tastaturinput.
- "læg en notits om linux konventionen i /dev og behold den nuværende
  opførsel.tilføj de dwarf ting du fandt før" — dokumenterede Linux'
  navnekonvention, bevarede bogstavelige stier, tilføjede faktiske CPU-flags
  og signalgrund samt syntetisk `AT_ENTRY` for LLDBs automatiske mapping.
- "der skal også være et flag til emu2 om at dumpe core når programmet
  afsluttetr" — tilføjede `-C <fil>` med forrang over `EMU2_COREDUMP`, testede
  normal exit og signal-snapshot samt kørsel -> konvertering -> LLDB.
- "gem din nye viden i projektet herunde hvordan vi kan finde den igen" —
  opdaterede den eksisterende CLion/LLDB-hukommelsesnote og dens indeks.
- "asm86 findes i projektet" — fandt `cpm86-crossdev/share/cpm/asm86.cmd`;
  prøvede no-truncate-fixturen og en gyldig ASM86-kontrol via PTY-harnessen.
- "ret det" — rettede ASM86-testens søgning og PTY-kørsel; `make check`
  kører nu testen i stedet for at springe den over.
- "jeg vil gerne nå til at alt relevant arbejde er merget til main og pushet" —
  mergede og pushede emu2, Open Watcom og Info-ZIP til deres respektive
  standardgrene; verificerede emu2, fem Watcom-modeller og Info-ZIP-udtræk.
- "hvis du ikke kan slette den så noter i projektet den kan slettes og fortsæt" —
  slettede den allerede mergede lokale `docs/finish-cpm86-merges`-gren.
- "gem din nye viden i projektet og gør klar til handover" — opdaterede
  memory, testlektier og handover for CP/M-86-arbejdet.
