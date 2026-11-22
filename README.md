# 🎮 STARTUP SIMULATOR

[![Engine: Godot 4.3](https://img.shields.io/badge/Engine-Godot_4.3-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Platform: Windows Desktop](https://img.shields.io/badge/Platform-Windows_x86__64-0078d7?logo=windows&logoColor=white)](https://github.com/MirkoVanzetto/startup-simulator/tree/main/build)
[![Version: v2.0.0 Campus Einaudi, Fotocamera & Luci Notturne](https://img.shields.io/badge/Version-v2.0.0_Campus_Einaudi_%26_Night_Lights-success)](https://github.com/MirkoVanzetto/startup-simulator/blob/main/ROADMAP.md)

**Startup Simulator** è un simulatore gestionale in prima persona in 3D ambientato in una versione contemporanea e stilizzata di **Torino, Italia**.  
Interpreti un neo-laureato in Informatica con 110 e Lode che parte dal proprio garage con **120 €** fino a costruire una vera impresa tecnologica industriale tra distretti cittadini, **Miniera Alpina**, **Poste Torino Nord** e **Campus Universitario Einaudi**.

---

## ⬇️ DOWNLOAD PLAYABLE DEMO (WINDOWS .EXE — v2.0.0)

Puoi scaricare l'eseguibile giocabile aggiornato direttamente da GitHub ai seguenti link:

- 📦 **[Scarica Archivio Completo ZIP (Consigliato - Windows x86_64)](https://github.com/MirkoVanzetto/startup-simulator/raw/main/build/StartupSimulator_Windows_x86_64.zip)**  
  *(Include `StartupSimulator.exe`, `StartupSimulator.pck` e `README_PLAYABLE.txt`)*

- ⚡ **[Scarica direttamente StartupSimulator.exe](https://github.com/MirkoVanzetto/startup-simulator/raw/main/build/StartupSimulator.exe)**  
  *(Richiede anche il file di risorse [StartupSimulator.pck](https://github.com/MirkoVanzetto/startup-simulator/raw/main/build/StartupSimulator.pck) nella stessa cartella)*

- 📁 **[Sfoglia la cartella build/ su GitHub](https://github.com/MirkoVanzetto/startup-simulator/tree/main/build)**

---

## 📸 SCREENSHOT & ANTEPRIMA GRAFICA 3D

| Luci Notturne & Fari Miniera | Smartphone Senza Cursore & Foto Live | Campus Universitario Einaudi (5 Aule) | Terza Missione, Esami & Punti Scienza | Strada Alpina & Galleria Zona 2 |
| :---: | :---: | :---: | :---: | :---: |
| Chunking spaziale 32m, finestre calde emissive e 6 torri faro in Miniera | `[↑]` con `WASD+Mouse` sempre attivi, Frecce UI e mirino Live 3D | Padiglione vetro/acciaio Oltre-Po con 5 Aule evidenziate e 30 studenti | Lezioni con ologrammi (`TO-Drone` / `Furgone EV`), esami anti-copia & Networking | Svicolamento stradale con guardrail & tunnel illuminato verso Zona 2 |

---

## ⌨️ COMANDI DI GIOCO

| Tasto | Azione |
| :--- | :--- |
| **W, A, S, D** | Movimento in prima persona (sempre attivo anche con Telefono in mano!) / Pedala in Bici Tech |
| **Mouse** | Controllo libero visuale (senza cursore bloccato quando usi il Telefono!) |
| **Freccia Su [↑]** | Estrai / Riponi lo **Smartphone 3D** |
| **Frecce [↑ ↓ ← →] · Invio · Backspace / Dx** | Naviga nelle app del Telefono, Conferma/Scatta (`Invio` / Click Sx), Torna indietro (`Backspace` / Click Dx) |
| **E / Click Sinistro** | Interazione tattile · Bere ai 6 **Toret** · Piccone · Sorveglianza Esami anti-copia |
| **Q / 1** | Impugna / Riponi il Piccone da Miniera |
| **F / G** | Scendi e parcheggia la **Bici Tech 3D** · `[G]` campanello |
| **Spazio / Shift** | Salto / Corsa |
| **TAB** | Zaino, Materiali Tecnologici, **Punti Scienza (`🧪 SP`)** & Mobilità Urbana |
| **CAPS LOCK / M** | Mappa Interattiva di Torino (**22 POI** incl. Campus Einaudi & Galleria Zona 2) |
| **B** | Modalità Arredo libero in Studio |
| **ESC** | Menu di Pausa / Chiudi TO-OS |

---

## 🚀 NOVITÀ v2.0.0 — LUCI NOTTURNE, TELEFONO SENZA CURSORE & FOTOCAMERA, CAMPUS EINAUDI & GALLERIA

1. **Ambientazione Notturna & Fari Industriali in Cava (`gl_compatibility` Chunked Lighting):**
   - Architettura suddivisa in **chunk spaziali da ~32m** così ogni distretto riceve fino a 8 luci locali nitide senza tagli, abbinate a **finestre calde emissive** e cielo/nebbia notturna curati.
   - **Miniera Alpina** dotata di **6 torri faro industriali** con `SpotLight3D` + `OmniLight3D` ad alta potenza per lavorare comodamente anche di notte.
2. **Smartphone Senza Cursore, UI Semplificata & Fotocamera Live con Auto-Missioni (`[↑]`):**
   - Nessun cursore bloccante: ti muovi e ti guardi intorno con `WASD + Mouse`, navighi le app con `[↑↓←→]`, confermi/scatti con `Invio` (o Click Sx) e torni indietro con `Backspace` (o Click Dx).
   - Interfaccia completamente riprogettata per la leggibilità ad alto contrasto + nuova app **`📷 FOTO LIVE`** con mirino 3D reale che **acquisisce automaticamente le missioni** al momento dello scatto premiando in **€**, **★ Rep**, **🔬 RC** e **🧪 SP**.
3. **Campus Universitario Einaudi (Oltre-Po tra Ponte del Po e Mole) — Terza Missione, 5 Aule, Esami & Punti Scienza (`🧪 SP`):**
   - Nuovo distretto universitario visitabile (e collegato dalla **6ª fermata GTT `Campus Einaudi`**) con **5 Aule** piene di **30 studenti seduti**, cattedre, tabelloni e la Referente **Prof.ssa Giulia Marchetti**.
   - Tieni **lezioni in Aula evidenziata** esponendo le tue invenzioni in ologramma 3D (`TO-Drone MK1`, `Furgone EV`, `Rete RFID`, `Robot Scavatore`), torna dopo **+2 giorni** per gestire l'**Esame di 40s catturando chi copia** con `[E]`, e sblocca il **Networking Universitario** (*Programma Borsisti*, *Spin-Off & Laboratori*, *Consorzio PNRR*).
   - I **Punti Scienza (`🧪 SP`)** e i collegamenti accademici sono ora richiesti per sbloccare i **Tier Aziendali 3 e 4**!
4. **Strada Alpina & Galleria verso Zona 2:**
   - Nuova strada automobilistica con guardrail, lampioni, segnaletica e **Galleria Alpina illuminata** a nord di Viale Est come futuro collegamento verso la Zona 2.

---

## 🛠️ ARCHITETTURA TECNICA & TEST

- **Test Automatizzati Verificati (`STRICT_MODE=1` — Tutte le 9 suite `0 FAIL`):**
  - `scenes/v1_5_post_ogr_runner.tscn` (`187 PASS · 0 FAIL` — include **Suite 11 v2.0.0**: Chunking & Fari Notturni, Campus 5 Aule, Lezioni/Esami/Anti-Copia, Networking, Tier 3/4, Telefono Live Camera, GTT `bus_campus`, Galleria Montagna e Save/Load)
  - `scenes/v1_4_overhaul_runner.tscn` (`190 PASS · 0 FAIL`), `scenes/v1_2_overhaul_runner.tscn` (`167 PASS · 0 FAIL`), `scenes/v1_1_gameplay_runner.tscn` (`188 PASS · 0 FAIL`), `scenes/v1_expansion_runner.tscn` (`131 PASS · 0 FAIL`), `scenes/needs_runner.tscn` (`105 PASS · 0 FAIL`), `scenes/test_runner.tscn` (`106 PASS · 0 FAIL`), `scenes/probe_runner.tscn` (`62 PASS · 0 FAIL`), `scenes/test_godot_materials_headless.tscn` (`PASS`).
