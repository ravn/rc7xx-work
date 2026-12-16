# Reference: Copilot CLI billedinput (vision)

**Date:** 2026-12-16 · **Status:** harness-mekanismen verificeret [V] (CLI-docs v1.0.124,
`topic:providers-env#model-configuration`); om backend-endpointet faktisk behandler
billed-tokens er [uafklaret — tests efter relaunch].

## Facts

- Session-modelen (`nvidia/Qwen4-35B-A3B-MXFP8` via `COPILOT_MODEL`) har **ingen
  billedinput**: harnesset fjerner billedvedhæng før de når modellen. Testet med både
  PNG og JPEG via `view` -> "image input is unavailable for the current model".
- **Hvorfor (docs):** well-known model-ID'er (gpt-4o, o3, …) accepterer billeder som
  default; andre/BYOK-modellexer behandles som **text-only**, og billeder som værktøjer
  returnerer sendes ikke til dem.
- **Overrides:**
  - Env-var (gældende her — der findes ingen `~/.copilot/providers.json`):
    `COPILOT_PROVIDER_VISION=true copilot` (ny session; eller export i shell-profile).
  - Hvis modeldefineret i `~/.copilot/providers.json`:
    `"capabilities": { "supports": { "vision": true } }` i dens entry.
- **Ærligt forbehold:** flaget åbner kun harnessets dør. Om backend-endpointet for
  nvidia/Qwen4-35B-A3B-MXFP8 rent faktisk accepterer og forstås billed-tokens er
  uafprøvet [uafklaret]. Er endpointet text-only, fejler eller ignoreres billedet
  downstream.
- Relateret: NETVEDL-noden (2026-12-09) noterede allerede "MAME-screenshots noett
  (ingen billed-input/tesseract)" — consistent med dette.

## Praktisk konsekvens

- Handbook-scann (`tasks/rc75x-ccpm/docs/82730/page_*.png`, Partner Guide-sider) er
  **ikke læsbare visuelt** i sessioner med denne model. Verifikationsveje: MAME-kilde,
  eksisterende OCR-tekst, eller ny OCR (tesseract) hvis nødvendigt.