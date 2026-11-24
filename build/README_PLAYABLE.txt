================================================================================
STARTUP SIMULATOR — v2.5.0 "CITTA' 2 GRAPHICS & PBR OVERHAUL, LUCI NOTTURNE, INTERNI ARRICCHITI & FIX PARCHEGGIO SCOOTER A TERRA"
Release Windows x86_64
================================================================================

Benvenuto in STARTUP SIMULATOR — TORINO EDITION!
Un simulatore gestionale e tecnologico 3D in prima persona ambientato tra i
quartieri di Torino, le Alpi occidentali e la Mappa 2 ampliata "Città Direzionale".

NOVITA' v2.5.0:
--------------------------------------------------------------------------------
1. FIX PARCHEGGIO SCOOTER A TERRA (ZERO GALLEGGIAMENTO A MEZZ'ARIA):
   - Risolto il bug per cui lo Scooter Nero GT rimaneva sospeso a mezz'aria
     quando veniva lasciato con [F], [E], alla pompa carburante o agli ascensori.
   - Raycast fisico sul terreno (layer 1) con compensazione geometrica esatta
     delle ruote (`y_offset = 0.0` per lo scooter) per poggiarlo sempre a filo
     asfalto/marciapiede accanto al giocatore.

2. RESTYLING GRAFICO COMPLETO MAPPA 2 ("CITTA' DIREZIONALE") & TEXTURE PBR:
   - 6 nuovi set di texture PBR procedurali 512x512 (`city_curtain_wall`,
     `city_facade_panel`, `terracotta_panel`, `city_paver`, `asphalt_city`,
     `ceramic_wall`) e shader `toon.gdshader` potenziato con riflessi Fresnel
     differenziati tra vetro e montanti metallici + finestre illuminate di notte.
   - Marciapiedi rialzati in porfido, attraversamenti pedonali dell'anello
     esterno, 16 fioriere alberate sul boulevard, semafori a sbalzo, totem
     direzionali luminosi, panchine urbane e sfondo alpino a 360° intorno
     all'imbocco della Galleria del Moncenisio.
   - Grattacieli perimetrali multi-livello con corone luminose, guglie e
     facciate curtain-wall riflettenti; auto parcheggiate complete di vernice
     metallizzata e 4 ruote 3D.

3. INTERNI & LUCI MIGLIORATI IN TUTTI I LOCALI DI CITTA' 2:
   - Palazzo Ufficio TorinoTech HQ: pensilina vetrata, reception retroilluminata,
     salottino d'attesa, boiserie a listelli e guglia sul tetto.
   - Pizzeria Metropolitana: zoccolatura in mattoni, travi a vista, scaffale
     vini/oli, scatole pizza e fumo dinamico `CPUParticles3D` dal camino del forno.
   - CM Trap Fast Food: Totem stradale luminoso da 7.2m con doppi archi dorati,
     controsoffitto a doghe con lampade pendenti e vassoi burger/bibita sui tavoli.
   - Residenza Direzionale 5° Piano Loft: parete a doghe in noce dietro il letto,
     comodini con abat-jour calde, lampada di design e angolo kitchenette.
   - TO-Oil 24h, 7/11 TO-Seven, Campetto Streetball (pallone sferico 3D, canestri
     cilindrici con retina e 4 torri faro LED) e Pocket Park (fontana con getto
     d'acqua animato).

COMANDI:
--------------------------------------------------------------------------------
- WASD / Mouse       : Movimento & visuale libera (attivi anche col Telefono!)
- Shift / Spazio     : Corsa · Salto (disabilitato sullo Scooter)
- Freccia Su [↑]     : Estrai / Riponi lo Smartphone 3D
- Frecce / Invio     : Naviga app · Conferma / Scatta Foto Live (Backspace/Dx Indietro)
- E / Click SX       : Interagisci · Pompa Benzina · Cassa 7/11 · Ascensori · Shop
- Q / 1 · 2 · 3      : [Q/1] Piccone · [2] Falce Campo Grano · [3] TO-Drone in mano
- F / G              : Parcheggia Bici/Scooter a terra · Suona campanello
- TAB / M / B / ESC  : Zaino & SP · Mappa · Arredo · Pausa

Avvia StartupSimulator.exe per giocare!


