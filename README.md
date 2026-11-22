# 🎮 STARTUP SIMULATOR

[![Engine: Godot 4.3](https://img.shields.io/badge/Engine-Godot_4.3-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Platform: Windows Desktop](https://img.shields.io/badge/Platform-Windows_x86__64-0078d7?logo=windows&logoColor=white)](https://github.com/MirkoVanzetto/startup-simulator/tree/main/build)
[![Version: v2.1.0 Pizzeria d'Asporto, Campo Grano, Staff Esterno & Anti-Flicker](https://img.shields.io/badge/Version-v2.1.0_Pizzeria_Asporto_%26_Grain_Logistics-success)](https://github.com/MirkoVanzetto/startup-simulator/blob/main/ROADMAP.md)

**Startup Simulator** è un simulatore gestionale in prima persona in 3D ambientato in una versione contemporanea e stilizzata di **Torino, Italia**.  
Interpreti un neo-laureato in Informatica con 110 e Lode che parte dal proprio garage con **120 €** fino a costruire una vera impresa tecnologica industriale e commerciale tra i borghi cittadini, la **Miniera Alpina**, **Poste Torino Nord**, il **Campus Universitario Einaudi**, la **Pizzeria d'Asporto Oltre-Po** e il **Campo Grano OGR**.

---

## ⬇️ DOWNLOAD PLAYABLE DEMO (WINDOWS .EXE — v2.1.0)

Puoi scaricare l'eseguibile giocabile aggiornato direttamente da GitHub ai seguenti link:

- 📦 **[Scarica Archivio Completo ZIP (Consigliato - Windows x86_64)](https://github.com/MirkoVanzetto/startup-simulator/raw/main/build/StartupSimulator_Windows_x86_64.zip)**  
  *(Include `StartupSimulator.exe`, `StartupSimulator.pck` e `README_PLAYABLE.txt`)*

- ⚡ **[Scarica direttamente StartupSimulator.exe](https://github.com/MirkoVanzetto/startup-simulator/raw/main/build/StartupSimulator.exe)**  
  *(Richiede anche il file di risorse [StartupSimulator.pck](https://github.com/MirkoVanzetto/startup-simulator/raw/main/build/StartupSimulator.pck) nella stessa cartella)*

- 📁 **[Sfoglia la cartella build/ su GitHub](https://github.com/MirkoVanzetto/startup-simulator/tree/main/build)**

---

## 📸 SCREENSHOT & ANTEPRIMA GRAFICA 3D

| Luci Notturne Anti-Flicker | Pizzeria d'Asporto €20k & Fama 0–200 | Campo Grano, Falce `[2]` & Drone `[3]` | Esame Campus Stealth & Ricambi NPC | Smartphone: Pizzeria & Staff Esterno |
| :---: | :---: | :---: | :---: | :---: |
| Chunk 16m (`<=7` luci/chunk), ~100m fade caldo e fari Cava bilanciati | Investi €20.000 tra Campus e Mole, recluta Mario (€45/h), rider scooter & cartelli | 100 grano/24h dietro Mercato OGR: mieti con Falce `[2]` e automatizza con Drone `[3]` | Copiatori con smartphone stealth da fermare con `[E]`, progetti a tempo 3–6h e 6 ricambi dagli NPC | Nuove app `🍕 PIZZERIA & FARM` e `🧑‍🍳 STAFF EST.` con gestione scioperi & allert mancanze |

---

## ⌨️ COMANDI DI GIOCO

| Tasto | Azione |
| :--- | :--- |
| **W, A, S, D** | Movimento in prima persona (sempre attivo anche con Telefono in mano!) / Pedala in Bici Tech |
| **Mouse** | Controllo libero visuale (senza cursore bloccato quando usi il Telefono!) |
| **Freccia Su [↑]** | Estrai / Riponi lo **Smartphone 3D** |
| **Frecce [↑ ↓ ← →] · Invio · Backspace / Dx** | Naviga nelle app del Telefono, Conferma/Scatta (`Invio` / Click Sx), Torna indietro (`Backspace` / Click Dx) |
| **E / Click Sinistro** | Interazione · Bere ai 6 **Toret** riposizionati · Piccone / Falce · Sorveglianza Esami anti-copia |
| **Q / 1 · 2 · 3** | `[Q]/[1]` Piccone Miniera · `[2]` Falce Campo Grano · `[3]` TO-Drone MK1 Portatile in mano |
| **F / G** | Scendi e parcheggia la **Bici Tech 3D** · `[G]` campanello |
| **Spazio / Shift** | Salto / Corsa |
| **TAB** | Zaino, Materiali, Sacco Grano, Ricambi NPC, **Punti Scienza (`🧪 SP`)** & Mobilità Urbana |
| **CAPS LOCK / M** | Mappa Interattiva di Torino (**24 POI** incl. Campo Grano OGR & Pizzeria d'Asporto) |
| **B** | Modalità Arredo libero in Studio |
| **ESC** | Menu di Pausa / Chiudi TO-OS |

---

## 🚀 NOVITÀ v2.1.0 — ANTI-FLICKER NOTTURNO, PIZZERIA D'ASPORTO €20K, CAMPO GRANO & STAFF ESTERNO

1. **Illuminazione Notturna Anti-Flicker (`<= 7` luci/chunk), Toret Riposizionati & NPC nei Borghi Esterni:**
   - Chunking architettonico ridotto a **16m** con raggi luci interni ed esterni calibrati e `distance_fade` progressivo intorno ai **95–123m**: zero sfarfallio da limite GL Compatibility (**max 7 luci su tutti i 315 chunk** verificati matematicamente).
   - **4 Toret periferici riposizionati** su piazzole libere e accessibili (Parco Valentino, Miniera Alpina, Borgo Valdocco, Mercato OGR).
   - **Max 2 pedoni nel borgo iniziale**, distretti esterni ripopolati con **14 pedoni**, oltre a clienti d'asporto con **cartone pizza 3D** e **rider in scooter**.
2. **Esami Campus Stealth & Ricambi / Lavori a Tempo (3–6h):**
   - Niente alert spoiler né banner rossi in Aula: i copioni abbassano lo sguardo su un piccolo smartphone luminoso sui banchi, da confiscare con `[E]`.
   - **6 ricambi speciali** da raccogliere presso Elena, Davide, Bellini, Viale, Ferrero e Chiara + **7 progetti a tempo da 3 a 6 ore in-game** (`proj_harvester`, `proj_drone_wheat`, Sito, App, Spot Radio/Social, Drone Heavy, Robot Turbo) che avanzano anche durante il sonno.
   - Obiettivi numerati, più leggibili e completabili fino al grado finale `torino_master`.
3. **Sblocco Pizzeria Da Mario + Nuova Pizzeria d'Asporto Oltre-Po (€ 20.000) & Fama (0–200):**
   - La vecchia Pizzeria di Via Po resta chiusa finché non completi il sito web di Mario.
   - Acquista la nuova **Pizzeria d'Asporto** tra Campus Einaudi e Mole per **€ 20.000**, assumi **Chef Lorenzo (€160/g -> €24/h)** oppure **recluta Mario Esposito (€400/g -> €45/h)** che si sposta fisicamente lasciando un sostituto in Via Po.
   - **Fama 0–200** (`100` = 1.0x, `200` = 2.0x): **4 cartelloni nei borghi** (+5 fama cad., scadono dopo 3 giorni), **Sito Web** (+20 fissi), **App Asporto + Rider Scooter** (+30 fissi) e **Spot Radio/Social** (+30 fissi). Se finisce la farina o il pizzaiolo è in sciopero (>2gg senza stipendio), la Fama cala!
4. **Campo Grano OGR, Falce `[2]`, Automazione con Drone in Mano `[3]`, App Staff Esterno & Allert:**
   - Campo di grano dietro l'arco nord del Mercato OGR (**100 grano/24h**, stoccaggio max **500** in pizzeria, consumo **80/giorno**).
   - Raccogli a mano con la **Falce `[2]`**, poi costruisci la **Trebbiatrice (4h)** e impugna il **TO-Drone MK1 `[3]`** davanti al campo per sbloccare la rotta automatica **Campo -> Trebbiatrice -> Drone -> Pizzeria**.
   - Nuove app smartphone **`🍕 PIZZERIA & FARM`** e **`🧑‍🍳 STAFF EST.`** (separata dai dipendenti tech di studio) con saldo arretrati scioperi e notifiche/allerte operative in tempo reale su HUD e Telefono.

---

## 🛠️ ARCHITETTURA TECNICA & TEST

- **Test Automatizzati Verificati (`STRICT_MODE=1` — Tutti gli 11 runner `0 FAIL`):**
  - `scenes/v1_5_post_ogr_runner.tscn` (`228 PASS · 0 FAIL` — include **Suite 12 v2.1.0**: Audit matematico chunk-light `<= 7`, NPC distretti esterni, 6 Toret, esame stealth, Pizzeria Da Mario lock, Asporto €20k/Mario swap, Fama 0–200/cartelli 3g, Grano 100/24h, Falce `[2]`, Drone `[3]` gating, progetti 3–6h/ricambi NPC, scioperi/allerte Staff Esterno, PhoneUI, Inventory, Save/Load)
  - `scenes/v1_4_overhaul_runner.tscn` (`190 PASS · 0 FAIL`), `scenes/v1_2_overhaul_runner.tscn` (`167 PASS · 0 FAIL`), `scenes/v1_1_gameplay_runner.tscn` (`192 PASS · 0 FAIL`), `scenes/v1_expansion_runner.tscn` (`131 PASS · 0 FAIL`), `scenes/adversarial_runner.tscn` (`131 PASS · 0 FAIL`), `scenes/adversarial_workflows_runner.tscn` (`102 PASS · 0 FAIL`), `scenes/needs_runner.tscn` (`105 PASS · 0 FAIL`), `scenes/test_runner.tscn` (`106 PASS · 0 FAIL`), `scenes/probe_runner.tscn` (`62 PASS · 0 FAIL`), `scenes/test_godot_materials_headless.tscn` (`EXIT 0`).
