# Bell (ASCII 7) når brugeren skal vide at jeg er færdig

**Formål**: brugeren (@ravn) sidder ikke altid foran skærmen og bliver
noticeret af terminal-bell. Derfor: `printf '\a'` som sidste handling når et
arbejdssegment er færdigt og verificeret — ellers misser han at det er klar.

## Regel

- Emiteer **én** BEL (0x07) ved "klar": `printf '\a'` via bash. Ét bell nok.
- Tidspunkt: først når verifikation er færdig (og hvor relevant: commit er
  lavet). Aldrig midt i et segment — ellers mister tegnet sin betydning.
- Ask_user-spørgsmål tæller også som "klar": han venter på at svare.
- BEL erstatter IKKE screenshot-oraklet for MAME/display — se
  `feedback_screenshot_to_verify.md`.

## Kilder

- 2026-11-30: brugeren bad eksplicit ("fakta: jeg har brug for du giver en
  ascii 7 bell når du er klar, så bliver jeg notificeret").
