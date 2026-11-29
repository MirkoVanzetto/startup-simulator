#!/usr/bin/env python3
"""
Generates the upgraded Studio299 Press Kit, Institutional & Sponsor Pitch Deck PDF,
and self-contained startupsimulator.html web page for Startup Simulator: Torino Edition.
"""
import os
import io
import base64
import textwrap
from PIL import Image, ImageDraw, ImageFont

REPO_DIR = "/home/antigravity/MirkoVanzetto/startup-simulator"
PRESS_DIR = os.path.join(REPO_DIR, "press_kit")
SHOTS_DIR = os.path.join(PRESS_DIR, "screenshots")
LOGO_PATH = os.path.join(PRESS_DIR, "studio299_logo.png")

# High-DPI 16:9 Widescreen Canvas (2400 x 1350)
W, H = 2400, 1350

# Color Palette (Studio299 Institutional Dark Slate)
C_BG_DARK = (8, 12, 20, 255)
C_PANEL = (15, 22, 36, 238)
C_CARD = (20, 29, 47, 245)
C_CARD_ALT = (17, 25, 42, 245)
C_WHITE = (248, 250, 252, 255)
C_TEXT = (214, 223, 235, 255)
C_MUTED = (148, 163, 184, 255)
C_AMBER = (245, 158, 11, 255)
C_CYAN = (14, 165, 233, 255)
C_EMERALD = (16, 185, 129, 255)
C_INDIGO = (129, 140, 248, 255)
C_BORDER = (51, 65, 85, 255)


def get_font(bold=False, size=32):
    candidates = (
        [
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
            "/usr/share/fonts/truetype/ubuntu/Ubuntu-B.ttf",
        ]
        if bold
        else [
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
            "/usr/share/fonts/truetype/ubuntu/Ubuntu-R.ttf",
        ]
    )
    for p in candidates:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def load_img_cover(path, target_w, target_h):
    if not os.path.exists(path):
        im = Image.new("RGB", (target_w, target_h), (20, 30, 48))
        return im
    im = Image.open(path).convert("RGB")
    src_ratio = im.width / im.height
    tgt_ratio = target_w / target_h
    if src_ratio > tgt_ratio:
        new_h = target_h
        new_w = int(new_h * src_ratio)
    else:
        new_w = target_w
        new_h = int(new_w / src_ratio)
    im = im.resize((new_w, new_h), Image.Resampling.LANCZOS)
    left = (new_w - target_w) // 2
    top = (new_h - target_h) // 2
    return im.crop((left, top, left + target_w, top + target_h))


def draw_wrapped_text(draw, text, x, y, max_w, font, fill, line_spacing=8):
    words = text.split(" ")
    lines = []
    cur = ""
    for w in words:
        test = (cur + " " + w).strip()
        bbox = draw.textbbox((0, 0), test, font=font)
        if bbox[2] - bbox[0] <= max_w or not cur:
            cur = test
        else:
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    cy = y
    for ln in lines:
        draw.text((x, cy), ln, font=font, fill=fill)
        bbox = draw.textbbox((0, 0), ln, font=font)
        cy += (bbox[3] - bbox[1]) + line_spacing
    return cy


def paste_logo(canvas, x, y, size=64):
    if not os.path.exists(LOGO_PATH):
        return
    logo = Image.open(LOGO_PATH).convert("RGBA").resize((size, size), Image.Resampling.LANCZOS)
    mask = Image.new("L", (size, size), 0)
    md = ImageDraw.Draw(mask)
    md.ellipse((0, 0, size - 1, size - 1), fill=255)
    bg_circle = Image.new("RGBA", (size, size), (255, 255, 255, 255))
    canvas.paste(bg_circle, (x, y), mask)
    canvas.paste(logo, (x, y), logo)


def make_slide_base(bg_shot_name=None, darken=0.86):
    if bg_shot_name:
        bg_path = os.path.join(SHOTS_DIR, bg_shot_name)
        bg = load_img_cover(bg_path, W, H).convert("RGBA")
        overlay = Image.new("RGBA", (W, H), (8, 12, 20, int(255 * darken)))
        canvas = Image.alpha_composite(bg, overlay)
    else:
        canvas = Image.new("RGBA", (W, H), C_BG_DARK)
    return canvas


def draw_slide_header(canvas, draw, sec_num_label, page_idx, total_pages=6):
    paste_logo(canvas, 100, 52, 58)
    f_brand = get_font(True, 24)
    f_sec = get_font(False, 21)
    draw.text((174, 54), "STUDIO299 · STARTUP SIMULATOR (TORINO EDITION)", font=f_brand, fill=C_WHITE)
    draw.text((174, 84), sec_num_label, font=f_sec, fill=C_AMBER)
    draw.line((100, 126, W - 100, 126), fill=(45, 58, 78, 255), width=2)

    # Footer
    f_foot = get_font(False, 20)
    f_page = get_font(True, 20)
    draw.line((100, H - 78, W - 100, H - 78), fill=(35, 48, 68, 255), width=2)
    draw.text(
        (100, H - 56),
        "© 2026 Studio299 (Mirko Vanzetto) — Dossier Istituzionale, Open Call Sponsor, Partnership & Bandi · studio299.it/startupsimulator",
        font=f_foot,
        fill=C_MUTED,
    )
    p_str = f"Pagina {page_idx} / {total_pages}"
    pb = draw.textbbox((0, 0), p_str, font=f_page)
    draw.text((W - 100 - (pb[2] - pb[0]), H - 56), p_str, font=f_page, fill=C_AMBER)


def paste_framed_shot(canvas, draw, shot_file, x, y, w, h, border_col):
    shot = load_img_cover(os.path.join(SHOTS_DIR, shot_file), w, h)
    canvas.paste(shot, (x, y))
    draw.rectangle((x, y, x + w, y + h), outline=border_col, width=4)


# ==============================================================================
# SLIDE 1: COVER — OPEN CALL ISTITUZIONALE & CORPORATE
# ==============================================================================
def build_slide_1():
    canvas = make_slide_base("02_citta_direzionale_night_clean.png", darken=0.74)
    draw = ImageDraw.Draw(canvas)

    # Left Hero Card
    lx, ly, lw, lh = 100, 110, 1340, 1130
    draw.rectangle((lx, ly, lx + lw, ly + lh), fill=C_PANEL, outline=C_AMBER, width=3)

    # Top Badge + Logo (auto-sized width)
    paste_logo(canvas, lx + 56, ly + 52, 68)
    badge_txt = "STUDIO299 · DOSSIER ISTITUZIONALE & OPEN CALL SPONSOR"
    f_badge = get_font(True, 21)
    bb = draw.textbbox((0, 0), badge_txt, font=f_badge)
    bw_badge = (bb[2] - bb[0]) + 48
    draw.rectangle((lx + 140, ly + 58, lx + 140 + bw_badge, ly + 114), fill=C_AMBER)
    draw.text(
        (lx + 164, ly + 73),
        badge_txt,
        font=f_badge,
        fill=(10, 14, 24, 255),
    )

    # Title
    draw.text((lx + 56, ly + 155), "STARTUP SIMULATOR", font=get_font(True, 84), fill=C_WHITE)
    draw.text((lx + 56, ly + 252), "TORINO EDITION — 100% GRATUITO (OPEN ACCESS)", font=get_font(True, 40), fill=C_AMBER)

    # Core Pitch Paragraph
    p1 = (
        "Un simulatore gestionale 3D in prima persona pensato per avvicinare giovani, studenti "
        "e aspiranti innovatori al mondo delle startup, della tecnologia e della \"voglia di fare\"."
    )
    cy = draw_wrapped_text(draw, p1, lx + 56, ly + 332, lw - 112, get_font(False, 31), C_WHITE, line_spacing=10)

    p2 = (
        "Partendo dai primi progetti tecnici con risorse limitate, il giocatore affronta sfide "
        "imprenditoriali crescenti: gestione delle risorse, trasferimento tecnologico universitario, "
        "ingresso nei grandi poli d'incubazione e sviluppo R&D (Cloud, AI, Cybersecurity, Robotica, "
        "Mobilità Autonoma, Aerospazio) fino a guidare un intero ecosistema startup nel Distretto Direzionale."
    )
    cy = draw_wrapped_text(draw, p2, lx + 56, cy + 18, lw - 112, get_font(False, 24), C_TEXT, line_spacing=9)

    p3 = (
        "OPEN CALL ATTIVA: Lo sviluppo è nella sua fase iniziale ma dispone già di una Vertical Slice 3D "
        "giocabile su PC. Il gioco sarà 100% Gratuito (Freeware / Open Access): chi ne sostiene lo sviluppo "
        "(tramite co-produzione, sponsorizzazioni formative o supporto Cloud/AI e hardware) entra nel mondo 3D."
    )
    cy = draw_wrapped_text(draw, p3, lx + 56, cy + 20, lw - 112, get_font(True, 23), C_AMBER, line_spacing=8)

    # 3 Bottom Boxes inside Left Panel
    bx_y = ly + 775
    bw = 385
    bh = 210
    boxes = [
        (
            "100% GRATUITO · OPEN ACCESS",
            "Freeware senza microtransazioni né pubblicità: pensato per diffondere cultura d'impresa e STEM tra studenti e atenei.",
            C_AMBER,
        ),
        (
            "FASE INIZIALE · BUILD 3D",
            "Vertical Slice 3D già funzionante in Godot Engine 4 con ciclo giorno/notte, 2 mappe urbane, poli R&D e sistema TO-OS.",
            C_CYAN,
        ),
        (
            "PARTNER NEL MONDO 3D",
            "Enti, Università, Tech Provider e Aziende supporter diventano edifici 3D, hub di ricerca o sfide tecnologiche nel gioco.",
            C_EMERALD,
        ),
    ]
    for i, (b_title, b_desc, b_col) in enumerate(boxes):
        bx = lx + 56 + i * (bw + 36)
        draw.rectangle((bx, bx_y, bx + bw, bx_y + bh), fill=C_CARD, outline=b_col, width=2)
        draw.text((bx + 20, bx_y + 22), b_title, font=get_font(True, 19), fill=b_col)
        draw_wrapped_text(draw, b_desc, bx + 20, bx_y + 60, bw - 40, get_font(False, 19), C_TEXT, line_spacing=6)

    # Footer inside left panel
    draw.text(
        (lx + 56, ly + 1020),
        "Ideato da Mirko Vanzetto (Studio299) — Dottore in Informatica · Magistrale Reti e Sistemi (UniTo)",
        font=get_font(True, 22),
        fill=C_WHITE,
    )
    draw.text(
        (lx + 56, ly + 1058),
        "Esperienza di didattica nelle scuole (Progetto Diderot) · Dossier per Istituzioni, Atenei e Aziende",
        font=get_font(False, 21),
        fill=C_AMBER,
    )

    # Right Column: 3 High-Res Zero-HUD Screenshots
    rx = 1485
    rw = 815
    rh = 352
    paste_framed_shot(canvas, draw, "01_citta_direzionale_day_clean.png", rx, 110, rw, rh, C_AMBER)
    paste_framed_shot(canvas, draw, "02_citta_direzionale_night_clean.png", rx, 499, rw, rh, C_CYAN)
    paste_framed_shot(canvas, draw, "03_ogr_tech_hub_clean.png", rx, 888, rw, rh, C_EMERALD)

    return canvas.convert("RGB")


# ==============================================================================
# SLIDE 2: COSA SI FA NEL GIOCO & LA MISSIONE FORMATIVA (SENZA SPOILER)
# ==============================================================================
def build_slide_2():
    canvas = make_slide_base()
    draw = ImageDraw.Draw(canvas)
    draw_slide_header(canvas, draw, "01 · LA MISSIONE CULTURALE & IL PERCORSO DEL GIOCATORE", 2, 6)

    draw.text(
        (100, 152),
        "Dai primi progetti alla costruzione di un Ecosistema Startup",
        font=get_font(True, 54),
        fill=C_WHITE,
    )
    sub = (
        "In Startup Simulator il giocatore non assiste passivamente: vive in prima persona le scelte, le difficoltà "
        "e le conquiste di chi costruisce un'impresa tecnologica partendo da zero in un tessuto urbano reale."
    )
    draw_wrapped_text(draw, sub, 100, 225, W - 200, get_font(False, 26), C_TEXT, line_spacing=8)

    # Left 3 Phase Cards
    phases = [
        (
            "FASE 1 · DALL'IDEA AL BOOTSTRAPPING: PRIMI PROGETTI & RISORSE",
            "Si parte nel proprio studio iniziale con un budget minimo. Il giocatore impara a bilanciare tempo, energia e "
            "cassa, portando a termine i primi progetti digitali e infrastrutturali per generare liquidità, acquisire "
            "strumenti di lavoro, potenziare i propri server e costruire una prima reputazione professionale.",
            C_AMBER,
        ),
        (
            "FASE 2 · POLI D'INNOVAZIONE, RICERCA & TRASFERIMENTO TECNOLOGICO",
            "Dimostrato il proprio valore sul campo, si aprono le porte dei grandi Hub d'Incubazione (ispirati alle OGR Tech) "
            "e del Campus Universitario. Qui il lavoro individuale diventa impresa: si assumono collaboratori, si investe in "
            "Ricerca & Sviluppo (Cloud, AI, Cybersecurity, Robotica, Guida Autonoma, Aerospazio) e si collabora con l'accademia.",
            C_CYAN,
        ),
        (
            "FASE 3 · SCALEUP, DISTRETTO DIREZIONALE & ECOSISTEMA D'IMPRESA",
            "Nella fase avanzata la startup si espande nel nuovo Distretto Direzionale (Città 2): il giocatore governa "
            "flussi finanziari ricorrenti, dipartimenti specializzati, logistica automatizzata, bandi enterprise e "
            "headquarter panoramici, toccando con mano cosa significa scalare un'azienda solida e sostenibile.",
            C_EMERALD,
        ),
    ]
    py = 315
    pw = 1120
    ph = 285
    for title, desc, col in phases:
        draw.rectangle((100, py, 100 + pw, py + ph), fill=C_CARD, outline=col, width=3)
        draw.text((132, py + 26), title, font=get_font(True, 22), fill=col)
        draw_wrapped_text(draw, desc, 132, py + 68, pw - 64, get_font(False, 23), C_WHITE, line_spacing=9)
        py += ph + 32

    # Right 2 Annotated Shots
    rx = 1275
    rw = 1025
    rh = 408
    paste_framed_shot(canvas, draw, "11_studio_bootstrap_clean.png", rx, 315, rw, rh, C_AMBER)
    draw.text(
        (rx + 4, 315 + rh + 12),
        "Il Punto di Partenza (Zero HUD): Studio iniziale, postazioni di sviluppo e Server Rack",
        font=get_font(True, 20),
        fill=C_AMBER,
    )

    paste_framed_shot(canvas, draw, "10_to_os_management_dashboard.png", rx, 785, rw, rh, C_CYAN)
    draw.text(
        (rx + 4, 785 + rh + 12),
        "Sistema Gestionale TO-OS: Alberi di Ricerca R&D, Cloud Cluster, Cyber e Bandi B2B",
        font=get_font(True, 20),
        fill=C_CYAN,
    )

    return canvas.convert("RGB")


# ==============================================================================
# SLIDE 3: GALLERIA 3D SENZA HUD — GIORNO & NOTTE (CITTÀ DIREZIONALE & TORINO)
# ==============================================================================
def build_slide_3():
    canvas = make_slide_base()
    draw = ImageDraw.Draw(canvas)
    draw_slide_header(canvas, draw, "02 · GALLERIA AMBIENTI 3D IN-ENGINE (CATTURE PURE SENZA HUD · GIORNO & NOTTE)", 3, 6)

    draw.text(
        (100, 152),
        "Un mondo 3D vivo e riconoscibile, di Giorno e in Notturna",
        font=get_font(True, 54),
        fill=C_WHITE,
    )
    draw.text(
        (100, 222),
        "Catture reali direttamente dal motore Godot Engine 4 senza interfaccia (Zero HUD): shader PBR, ciclo solare/notturno e luci dinamiche.",
        font=get_font(False, 25),
        fill=C_TEXT,
    )

    cards = [
        (
            "01_citta_direzionale_day_clean.png",
            "DISTRETTO DIREZIONALE (GIORNO) · HEADQUARTERS & VIALI",
            "Il nuovo quartiere direzionale con grattacieli curtain-wall riflettenti, marciapiedi in porfido, mobilità autonoma e arco alpino: lo scenario ideale per grandi Corporate, Banche e Tech Company.",
            C_AMBER,
            100,
            285,
        ),
        (
            "02_citta_direzionale_night_clean.png",
            "DISTRETTO DIREZIONALE (NOTTE) · SKYLINE & INSEGNE LUMINOSE",
            "Al calare della notte si accendono le vetrate degli uffici, le corone luminose dei grattacieli, i totem stradali e i lampioni: massima visibilità per gli edifici e le insegne dei Partner.",
            C_CYAN,
            1225,
            285,
        ),
        (
            "04_piazza_torino_day_clean.png",
            "TORINO STORICA (GIORNO) · PIAZZE, PORFIDO & ATTIVITÀ",
            "L'architettura storica torinese con fontane in pietra, alberature, cittadini in movimento e locali commerciali: il contesto dove nascono le prime collaborazioni con il tessuto economico locale.",
            C_EMERALD,
            100,
            775,
        ),
        (
            "05_piazza_torino_night_clean.png",
            "TORINO STORICA (NOTTE) · CIELO STELLATO & LAMPIONI IN GHISA",
            "L'atmosfera notturna del centro storico illuminato dai lampioni tradizionali e dalle vetrine dei negozi: un ambiente curato nei dettagli per valorizzare l'identità del territorio.",
            C_INDIGO,
            1225,
            775,
        ),
    ]

    cw = 1075
    ch = 460
    img_h = 328
    for shot, title, desc, col, cx, cy in cards:
        draw.rectangle((cx, cy, cx + cw, cy + ch), fill=C_CARD, outline=col, width=3)
        shot_im = load_img_cover(os.path.join(SHOTS_DIR, shot), cw - 6, img_h)
        canvas.paste(shot_im, (cx + 3, cy + 3))
        draw.line((cx, cy + img_h + 3, cx + cw, cy + img_h + 3), fill=col, width=2)
        draw.text((cx + 24, cy + img_h + 16), title, font=get_font(True, 23), fill=col)
        draw_wrapped_text(draw, desc, cx + 24, cy + img_h + 50, cw - 48, get_font(False, 21), C_WHITE, line_spacing=6)

    return canvas.convert("RGB")


# ==============================================================================
# SLIDE 4: HUB D'INCUBAZIONE (OGR), CAMPUS UNIVERSITARIO & LABORATORI R&D
# ==============================================================================
def build_slide_4():
    canvas = make_slide_base()
    draw = ImageDraw.Draw(canvas)
    draw_slide_header(canvas, draw, "03 · ECOSISTEMA DELL'INNOVAZIONE: INCUBATORI, UNIVERSITÀ & RICERCA", 4, 6)

    draw.text(
        (100, 152),
        "Dove Formazione, Ricerca e Impresa si incontrano in 3D",
        font=get_font(True, 54),
        fill=C_WHITE,
    )
    draw.text(
        (100, 222),
        "Gli ambienti del gioco sono progettati per ospitare e raccontare il ruolo reale di Incubatori, Atenei, Fondazioni e Centri R&D.",
        font=get_font(False, 25),
        fill=C_TEXT,
    )

    cards = [
        (
            "03_ogr_tech_hub_clean.png",
            "POLO D'INCUBAZIONE (ISPIRATO ALLE OGR TECH) · 4 PADIGLIONI R&D",
            "La grande navata industriale in mattoni con 4 Bay operativi dedicati a Startup Digitali, Mobilità a Guida Autonoma, Robotica di Magazzino e Aerospazio: il cuore del salto verso l'impresa strutturata.",
            C_CYAN,
            100,
            285,
        ),
        (
            "06_campus_universitario_clean.png",
            "CAMPUS UNIVERSITARIO · RICERCA, LEZIONI & TALENTI",
            "Il polo accademico visitabile con 5 aule tematiche, lezioni interattive, punti scienza e programmi di trasferimento tecnologico (Borsisti, Spin-off, Consorzi di ricerca).",
            C_AMBER,
            1225,
            285,
        ),
        (
            "07_ufficio_panoramico_clean.png",
            "HEADQUARTERS & UFFICI PANORAMICI · GUIDA DEL TEAM",
            "Gli uffici direzionali ai piani alti del nuovo distretto cittadino: grandi vetrate sullo skyline urbano e team multidisciplinari al lavoro su progetti tecnologici ad alto impatto.",
            C_EMERALD,
            100,
            775,
        ),
        (
            "08_lungopo_drone_lab_clean.png",
            "DISTRETTO LUNGO PO · LABORATORIO DRONI & MOBILITÀ SOSTENIBILE",
            "L'area fluviale dedicata alla prototipazione hardware, al collaudo di droni LiDAR autonomi e alla logistica a zero emissioni: uno spazio pensato per partner industriali e deep-tech.",
            C_INDIGO,
            1225,
            775,
        ),
    ]

    cw = 1075
    ch = 460
    img_h = 328
    for shot, title, desc, col, cx, cy in cards:
        draw.rectangle((cx, cy, cx + cw, cy + ch), fill=C_CARD, outline=col, width=3)
        shot_im = load_img_cover(os.path.join(SHOTS_DIR, shot), cw - 6, img_h)
        canvas.paste(shot_im, (cx + 3, cy + 3))
        draw.line((cx, cy + img_h + 3, cx + cw, cy + img_h + 3), fill=col, width=2)
        draw.text((cx + 24, cy + img_h + 16), title, font=get_font(True, 23), fill=col)
        draw_wrapped_text(draw, desc, cx + 24, cy + img_h + 50, cw - 48, get_font(False, 21), C_WHITE, line_spacing=6)

    return canvas.convert("RGB")


# ==============================================================================
# SLIDE 5: STATO DELLO SVILUPPO & PERCHÉ SERVE SUPPORTO ORA (TRASPARENZA)
# ==============================================================================
def build_slide_5():
    canvas = make_slide_base()
    draw = ImageDraw.Draw(canvas)
    draw_slide_header(canvas, draw, "04 · STATO ATTUALE DELLO SVILUPPO, ACCESSO 100% GRATUITO & ROADMAP", 5, 6)

    draw.text(
        (100, 152),
        "Sviluppo nella fase iniziale: una base 3D già viva che cerca alleati",
        font=get_font(True, 52),
        fill=C_WHITE,
    )
    sub = (
        "Non presentiamo un semplice concept su carta: abbiamo già costruito l'ossatura tecnica 3D del gioco. "
        "Ora siamo all'inizio della produzione completa e cerchiamo partner che vogliano crescere insieme al progetto."
    )
    draw_wrapped_text(draw, sub, 100, 224, W - 200, get_font(False, 25), C_TEXT, line_spacing=8)

    cols = [
        (
            "01 · COSA ESISTE GIÀ OGGI",
            "Vertical Slice 3D",
            [
                "Motore 3D first-person fluido su PC (Godot Engine 4) con ciclo giorno/notte e luci dinamiche.",
                "Mappa 1 (Torino Storica, Lungo Po, Hub OGR, Campus Universitario, Polo Estrattivo/Robotico).",
                "Mappa 2 (Distretto Direzionale con grattacieli, Ufficio Panoramico, Loft, Mobilità EV e servizi).",
                "Sistema operativo TO-OS con R&D, Cloud, Cybersecurity e gestione finanziaria.",
            ],
            C_AMBER,
        ),
        (
            "02 · PERCHÉ È GRATUITO",
            "100% Gratuito (Open Access)",
            [
                "Il gioco sarà 100% Gratuito (Freeware / Open Access) per massimizzare la diffusione tra giovani e studenti.",
                "Zero microtransazioni, zero paywall e zero pubblicità invasiva: uno strumento educativo puro.",
                "Utilizzabile liberamente da scuole, atenei, fondazioni e incubatori nei percorsi di orientamento.",
                "L'obiettivo è smuovere la voglia di fare e avvicinare alle materie STEM.",
            ],
            C_CYAN,
        ),
        (
            "03 · COSA SERVE ORA",
            "Supporto Produzione",
            [
                "Lo sviluppo è all'inizio: per espandere i contenuti, rifinire il comparto artistico/sonoro e completare l'opera serve supporto.",
                "Ricerchiamo Contributi di co-produzione e Sponsorizzazioni culturali/formative da Enti e Aziende.",
                "Ricerchiamo Partnership Tecnologiche (es. Crediti Cloud/AI, server, licenze, hardware di sviluppo).",
                "Co-progettazione didattica con gli attori dell'ecosistema.",
            ],
            C_EMERALD,
        ),
        (
            "04 · CHI C'È DIETRO",
            "Competenze & Didattica",
            [
                "Ideato da Mirko Vanzetto (Fondatore Studio299): Dottore in Informatica e laureando Magistrale in Reti e Sistemi Informatici a UniTo.",
                "Esperienza reale sul campo nella didattica e divulgazione tecnologica nelle scuole (tra cui il Progetto Diderot).",
                "Un progetto che unisce ingegneria del software, formazione e conoscenza diretta del territorio torinese.",
                "Build personalizzabile per Open Day, scuole ed eventi del Partner.",
            ],
            C_AMBER,
        ),
    ]

    cw = 520
    ch = 900
    cy = 325
    gap = 40
    for idx, (header_tag, title, bullets, col) in enumerate(cols):
        cx = 100 + idx * (cw + gap)
        draw.rectangle((cx, cy, cx + cw, cy + ch), fill=C_CARD, outline=col, width=3)
        draw.rectangle((cx, cy, cx + cw, cy + 72), fill=col)
        draw.text((cx + 26, cy + 22), header_tag, font=get_font(True, 22), fill=(10, 14, 24, 255))

        draw.text((cx + 28, cy + 102), title, font=get_font(True, 31), fill=C_WHITE)

        by = cy + 172
        for b in bullets:
            by = draw_wrapped_text(
                draw, "• " + b, cx + 28, by, cw - 56, get_font(False, 22), C_TEXT, line_spacing=8
            )
            by += 26

    return canvas.convert("RGB")


# ==============================================================================
# SLIDE 6: MODALITÀ DI COLLABORAZIONE & CONTATTI DIRETTI STUDIO299
# ==============================================================================
def build_slide_6():
    canvas = make_slide_base()
    draw = ImageDraw.Draw(canvas)
    draw_slide_header(canvas, draw, "05 · PROPOSTA PER ISTITUZIONI, UNIVERSITÀ, TECH PROVIDER & AZIENDE SPONSOR", 6, 6)

    draw.text(
        (100, 152),
        "Come inseriamo il tuo Ente, Università o Azienda dentro il Gioco",
        font=get_font(True, 52),
        fill=C_WHITE,
    )
    draw.text(
        (100, 220),
        "In cambio di contributi di co-produzione, sponsorizzazioni formative o supporto tecnologico (crediti Cloud/AI, hardware), offriamo:",
        font=get_font(False, 24),
        fill=C_TEXT,
    )

    tiers = [
        (
            "1. ISTITUZIONI, FONDAZIONI, UNIVERSITÀ & INCUBATORI (Co-Produzione & Orientamento)",
            "Dedicato a Fondazioni, Atenei (UniTo, PoliTo), Incubatori (OGR, I3P, 2i3T) ed Enti pubblici: inserimento di un intero "
            "Padiglione, Campus o Hub 3D visitabile in prima persona, percorsi di ricerca e sfide intitolate all'Ente, più una "
            "versione dimostrativa personalizzata utilizzabile durante Open Day, Saloni dell'Orientamento, scuole ed eventi.",
            C_CYAN,
        ),
        (
            "2. TECH PROVIDER, CLOUD/AI & CORPORATE B2B (Crediti Tecnologici o Sponsorizzazione)",
            "Ideale per Big Tech (in cambio di crediti Cloud/AI o hardware), Software House, Banche, FinTech, Consulenza e Industria "
            "(Aerospazio, Robotica, Mobilità, Energia): la tua azienda diventa Partner Tecnologico o Committente Enterprise su TO-OS "
            "con sfide basate sui tuoi casi d'uso reali e un Grattacielo/Ufficio R&D brandizzato nel Distretto Direzionale.",
            C_AMBER,
        ),
        (
            "3. BRAND & REALTÀ DEL TERRITORIO (Edifici, Insegne Luminose 3D & Servizi)",
            "Personalizzazione di un edificio, negozio 3D, caffetteria, stazione di ricarica EV o servizio urbano nei quartieri "
            "del gioco con insegna 3D illuminata di giorno e di notte, colori ufficiali, prodotti/servizi interattivi e menzione nei crediti.",
            C_EMERALD,
        ),
    ]

    ty = 285
    tw = 1320
    th = 225
    for title, desc, col in tiers:
        draw.rectangle((100, ty, 100 + tw, ty + th), fill=C_CARD, outline=col, width=3)
        draw.text((132, ty + 24), title, font=get_font(True, 22), fill=col)
        draw_wrapped_text(draw, desc, 132, ty + 66, tw - 64, get_font(False, 22), C_WHITE, line_spacing=7)
        ty += th + 24

    # Right column visuals (Zero-HUD clean shots)
    rx = 1465
    rw = 835
    rh = 345
    paste_framed_shot(canvas, draw, "01_citta_direzionale_day_clean.png", rx, 285, rw, rh, C_AMBER)
    paste_framed_shot(canvas, draw, "07_ufficio_panoramico_clean.png", rx, 665, rw, rh, C_CYAN)

    # Bottom Contact Box
    cy = 1045
    ch = 185
    draw.rectangle((100, cy, W - 100, cy + ch), fill=C_CARD_ALT, outline=C_AMBER, width=3)
    paste_logo(canvas, 140, cy + 48, 88)
    draw.text(
        (255, cy + 32),
        "MIRKO VANZETTO — STUDIO299 (Dott. in Informatica · Magistrale Reti e Sistemi UniTo)",
        font=get_font(True, 28),
        fill=C_AMBER,
    )
    draw.text(
        (255, cy + 78),
        "Web & Demo Preview: https://studio299.it/startupsimulator   |   Email: info@studio299.it",
        font=get_font(True, 25),
        fill=C_WHITE,
    )
    draw.text(
        (255, cy + 124),
        "Esperienza di didattica nelle scuole (Progetto Diderot) · Disponibile per Demo Live e Partnership su misura.",
        font=get_font(False, 22),
        fill=C_TEXT,
    )

    return canvas.convert("RGB")


def img_to_b64_jpeg(path, max_w=1360, quality=84):
    im = Image.open(path).convert("RGB")
    if im.width > max_w:
        nh = int(im.height * (max_w / im.width))
        im = im.resize((max_w, nh), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, optimize=True)
    return "data:image/jpeg;base64," + base64.b64encode(buf.getvalue()).decode("ascii")


def img_to_b64_png(path):
    with open(path, "rb") as f:
        return "data:image/png;base64," + base64.b64encode(f.read()).decode("ascii")


def generate_html():
    logo_b64 = img_to_b64_png(LOGO_PATH)
    s_city_day = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "01_citta_direzionale_day_clean.png"))
    s_city_night = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "02_citta_direzionale_night_clean.png"))
    s_ogr = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "03_ogr_tech_hub_clean.png"))
    s_piazza_day = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "04_piazza_torino_day_clean.png"))
    s_piazza_night = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "05_piazza_torino_night_clean.png"))
    s_campus = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "06_campus_universitario_clean.png"))
    s_office = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "07_ufficio_panoramico_clean.png"))
    s_drone = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "08_lungopo_drone_lab_clean.png"))
    s_studio = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "11_studio_bootstrap_clean.png"))
    s_toos = img_to_b64_jpeg(os.path.join(SHOTS_DIR, "10_to_os_management_dashboard.png"))

    html = f"""<!DOCTYPE html>
<html lang="it">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Startup Simulator: Torino Edition — Serious Game &amp; Simulatore 3D Gratuito | Studio299 · Mirko Vanzetto</title>
  <meta name="description" content="Startup Simulator: Torino Edition di Studio299 (Mirko Vanzetto). Simulatore gestionale 3D gratuito in prima persona ambientato a Torino per avvicinare i giovani al mondo startup. Open Call attiva per Enti, Università, Fondazioni e Aziende Tech Partner." />
  <meta name="keywords" content="Startup Simulator, Startup Simulator Torino Edition, Studio299, Mirko Vanzetto, simulatore startup 3D, serious game imprenditorialità, OGR Torino videogioco, ecosistema innovazione Torino, Godot Engine 4, Open Call Sponsor" />
  <meta name="author" content="Mirko Vanzetto - Studio299" />
  <meta name="creator" content="Mirko Vanzetto" />
  <meta name="publisher" content="Studio299" />
  <meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1, max-video-preview:-1" />
  <link rel="canonical" href="https://studio299.it/startupsimulator" />
  <link rel="icon" type="image/x-icon" href="logo.ico" />

  <!-- Open Graph / Social -->
  <meta property="og:site_name" content="Studio299" />
  <meta property="og:locale" content="it_IT" />
  <meta property="og:type" content="website" />
  <meta property="og:title" content="Startup Simulator: Torino Edition — Simulatore 3D &amp; Open Call Partner | Studio299" />
  <meta property="og:description" content="Un mondo 3D gratuito ambientato a Torino per avvicinare giovani e studenti alla cultura startup. Scopri il progetto di Studio299 e la Open Call per Istituzioni, Università e Aziende Tech." />
  <meta property="og:url" content="https://studio299.it/startupsimulator" />
  <meta property="og:image" content="https://studio299.it/screenshots/01_citta_direzionale_day_clean.png" />

  <!-- Twitter Card -->
  <meta name="twitter:card" content="summary_large_image" />
  <meta name="twitter:title" content="Startup Simulator: Torino Edition — Studio299 (Mirko Vanzetto)" />
  <meta name="twitter:description" content="Dai primi progetti tecnici alla costruzione di un intero ecosistema startup in 3D a Torino. Open Call per Sponsor, Fondazioni, Università e Cloud/Tech Partner." />

  <!-- Structured Data Google Search -->
  <script type="application/ld+json">
  {{
    "@context": "https://schema.org",
    "@graph": [
      {{
        "@type": "VideoGame",
        "name": "Startup Simulator: Torino Edition",
        "alternateName": "Startup Simulator Studio299",
        "url": "https://studio299.it/startupsimulator",
        "description": "Simulatore gestionale e serious game 3D gratuito in prima persona ambientato a Torino. Partendo dai primi progetti tecnici, il giocatore affronta sfide di sviluppo, ricerca universitaria e incubazione fino a creare un ecosistema startup completo.",
        "genre": ["Simulation", "Management", "Serious Game", "First-person 3D"],
        "gamePlatform": ["PC", "Windows", "Linux"],
        "operatingSystem": "Windows, Linux",
        "applicationCategory": "Game",
        "inLanguage": "it-IT",
        "isAccessibleForFree": true,
        "author": {{
          "@type": "Person",
          "@id": "https://studio299.it/#mirko-vanzetto",
          "name": "Mirko Vanzetto",
          "jobTitle": "Founder & Game Developer"
        }},
        "publisher": {{
          "@type": "Organization",
          "@id": "https://studio299.it/#organization",
          "name": "Studio299",
          "url": "https://studio299.it/",
          "founder": {{
            "@id": "https://studio299.it/#mirko-vanzetto"
          }}
        }}
      }}
    ]
  }}
  </script>
  <script src="https://cdn.tailwindcss.com"></script>
  <style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Space+Grotesk:wght@500;600;700&display=swap');
    :root {{
      --s299-bg: #080c14;
      --s299-surface: #0f1623;
      --s299-card: #131c2e;
      --s299-border: rgba(148, 163, 184, 0.18);
      --s299-amber: #f59e0b;
      --s299-cyan: #0ea5e9;
      --s299-emerald: #10b981;
    }}
    body {{
      font-family: 'Plus Jakarta Sans', system-ui, -apple-system, sans-serif;
      background-color: var(--s299-bg);
      color: #f1f5f9;
      scroll-behavior: smooth;
    }}
    h1, h2, h3, .font-display {{
      font-family: 'Space Grotesk', system-ui, sans-serif;
      letter-spacing: -0.02em;
    }}
    .hero-backdrop {{
      background-image: linear-gradient(180deg, rgba(8,12,20,0.62) 0%, rgba(8,12,20,0.90) 74%, #080c14 100%), url('{s_city_night}');
      background-size: cover;
      background-position: center 38%;
    }}
    .glass-panel {{
      background: rgba(19, 28, 46, 0.84);
      backdrop-filter: blur(14px);
      border: 1px solid var(--s299-border);
    }}
    .shot-card {{
      transition: transform 0.28s cubic-bezier(0.16, 1, 0.3, 1), box-shadow 0.28s ease;
    }}
    .shot-card:hover {{
      transform: translateY(-4px);
      box-shadow: 0 20px 40px -15px rgba(2, 6, 23, 0.88);
    }}
    .tab-btn.active {{
      background-color: #f59e0b;
      color: #080c14;
      font-weight: 700;
    }}
  </style>
</head>
<body class="antialiased selection:bg-amber-500 selection:text-slate-950">

  <!-- Top Navbar Studio299 -->
  <header class="sticky top-0 z-50 border-b border-slate-800/80 bg-slate-950/88 backdrop-blur-md">
    <div class="max-w-7xl mx-auto px-6 h-16 flex items-center justify-between">
      <div class="flex items-center gap-3">
        <img src="{logo_b64}" alt="Studio299 Logo" class="w-10 h-10 rounded-full bg-white p-0.5 border border-amber-400/60 shadow-md object-contain shrink-0" />
        <div>
          <span class="font-display font-bold text-base tracking-tight text-white">STUDIO299</span>
          <span class="hidden sm:inline-block text-xs text-slate-400 ml-2 border-l border-slate-700 pl-2">Interactive Tech &amp; Serious Games · Torino</span>
        </div>
      </div>
      <nav class="hidden md:flex items-center gap-6 text-sm text-slate-300 font-medium">
        <a href="index.html" class="text-slate-400 hover:text-white transition">← Home Studio299</a>
        <a href="#missione" class="hover:text-amber-400 transition">La Missione &amp; Il Gioco</a>
        <a href="#gallery" class="hover:text-amber-400 transition">Galleria 3D (Senza HUD)</a>
        <a href="#percorso" class="hover:text-amber-400 transition">Percorso &amp; Stato Sviluppo</a>
        <a href="#opencall" class="hover:text-amber-400 transition">Open Call Sponsor &amp; Enti</a>
      </nav>
      <div class="flex items-center gap-3">
        <a href="#contatti" class="px-4 py-2 rounded-lg bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs sm:text-sm transition">
          Partecipa alla Open Call
        </a>
      </div>
    </div>
  </header>

  <!-- Hero Section -->
  <section class="hero-backdrop relative pt-20 pb-24 md:pt-28 md:pb-32 border-b border-slate-800/80">
    <div class="max-w-7xl mx-auto px-6">
      <div class="max-w-3xl">
        <div class="inline-flex flex-wrap items-center gap-2.5 px-3.5 py-1.5 rounded-full bg-slate-900/90 border border-amber-500/40 text-amber-400 text-xs font-semibold uppercase tracking-wider mb-6">
          <img src="{logo_b64}" alt="Studio299" class="w-5 h-5 rounded-full bg-white object-contain" />
          <span>Studio299 · Open Call Partner &amp; Sponsor</span>
          <span class="text-slate-600">•</span>
          <span>Gioco 3D Gratuito sulla Cultura Startup</span>
        </div>
        <h1 class="text-4xl sm:text-5xl lg:text-6xl font-bold text-white leading-[1.08] mb-6">
          STARTUP SIMULATOR<br />
          <span class="text-amber-400">Avvicinare al mondo startup e smuovere la voglia di fare.</span>
        </h1>
        <p class="text-lg sm:text-xl text-slate-200 leading-relaxed mb-6 max-w-2xl">
          Un simulatore gestionale 3D in prima persona ambientato a Torino — pensato per essere distribuito <strong>100% Gratuito (Freeware / Open Access, senza microtransazioni né pubblicità)</strong> a studenti, giovani talenti e appassionati. Partendo dai primi progetti tecnici con risorse minime, affronti sfide reali di sviluppo, ricerca universitaria e incubazione fino a costruire un intero ecosistema startup.
        </p>
        <div class="p-4 rounded-xl bg-amber-500/10 border border-amber-500/30 text-sm text-amber-200 mb-8 max-w-2xl leading-relaxed">
          <strong class="text-amber-400 uppercase tracking-wide text-xs block mb-1">Stato Attuale &amp; Open Call di Supporto:</strong>
          Lo sviluppo è nella sua <strong>fase iniziale (demo 3D giocabile su PC)</strong>. Per sostenere i tempi di produzione e mantenere il gioco gratuito, <strong>inseriamo direttamente dentro il mondo 3D del gioco</strong> le Istituzioni, le Università, le Fondazioni e le Aziende Tech che collaborano tramite contributi di co-produzione, sponsorizzazioni formative o supporto tecnologico (crediti Cloud/AI, hardware).
        </div>
        <div class="flex flex-wrap items-center gap-4">
          <a href="#opencall" class="px-6 py-3.5 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm transition shadow-lg shadow-amber-500/20">
            Scopri Come Entrare nel Gioco (Enti &amp; Aziende)
          </a>
          <a href="#gallery" class="px-6 py-3.5 rounded-xl bg-slate-900/90 hover:bg-slate-800 text-white border border-slate-700 font-semibold text-sm transition">
            Guarda gli Screenshot In-Engine (Senza HUD)
          </a>
        </div>
      </div>

      <!-- Key Metrics Bar -->
      <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mt-14">
        <div class="glass-panel rounded-xl p-5">
          <div class="text-2xl sm:text-3xl font-display font-bold text-amber-400">100% Gratuito</div>
          <div class="text-xs sm:text-sm text-slate-400 mt-1">Freeware / Open Access per studenti, scuole, atenei e aspiranti founder</div>
        </div>
        <div class="glass-panel rounded-xl p-5">
          <div class="text-2xl sm:text-3xl font-display font-bold text-white">Giorno &amp; Notte</div>
          <div class="text-xs sm:text-sm text-slate-400 mt-1">Torino storica, Poli R&amp;D, Campus e Distretto Direzionale in 3D</div>
        </div>
        <div class="glass-panel rounded-xl p-5">
          <div class="text-2xl sm:text-3xl font-display font-bold text-sky-400">TO-OS &amp; R&amp;D</div>
          <div class="text-xs sm:text-sm text-slate-400 mt-1">Simulazione di Cloud, AI, Cybersecurity, Robotica, Mobilità e Finanza</div>
        </div>
        <div class="glass-panel rounded-xl p-5">
          <div class="text-2xl sm:text-3xl font-display font-bold text-emerald-400">In-Game Partner</div>
          <div class="text-xs sm:text-sm text-slate-400 mt-1">Edifici 3D, Hub di ricerca e sfide tecnologiche dedicate ai Partner</div>
        </div>
      </div>
    </div>
  </section>

  <!-- Mission & What You Do in the Game (Zero Micro-Spoilers) -->
  <section id="missione" class="py-20 border-b border-slate-800/70">
    <div class="max-w-7xl mx-auto px-6">
      <div class="grid lg:grid-cols-12 gap-12 items-center">
        <div class="lg:col-span-5">
          <div class="text-xs font-bold uppercase tracking-widest text-amber-400 mb-3">La Missione Culturale &amp; Formativa</div>
          <h2 class="text-3xl sm:text-4xl font-bold text-white leading-tight mb-5">
            Dai primi progetti tecnici alla creazione di un vero Ecosistema Startup
          </h2>
          <p class="text-slate-300 text-base leading-relaxed mb-4">
            Come si fa a trasmettere la cultura d'impresa e l'iniziativa personale ai più giovani? <strong>Startup Simulator</strong> sostituisce la teoria astratta con un'esperienza diretta in prima persona.
          </p>
          <p class="text-slate-300 text-base leading-relaxed mb-6">
            Il giocatore parte da zero nel proprio studio iniziale e deve prendere decisioni concrete: <strong>accettare e sviluppare i primi progetti tecnologici</strong> per generare cassa, investire in infrastrutture, collaborare con il <strong>mondo della ricerca universitaria</strong>, accedere ai grandi <strong>poli d'incubazione</strong> e sbloccare verticali industriali ad alto impatto (Cloud, AI, Cybersecurity, Robotica, Mobilità Autonoma, Aerospazio) fino a dirigere il proprio headquarter nel <strong>Distretto Direzionale</strong>.
          </p>
          <div class="space-y-3.5 border-t border-slate-800 pt-5 text-sm text-slate-300">
            <div class="flex items-start gap-3">
              <span class="w-6 h-6 rounded-md bg-amber-500/20 border border-amber-500/40 text-amber-400 flex items-center justify-center font-bold text-xs shrink-0 mt-0.5">1</span>
              <span><strong>Bootstrapping &amp; Primi Progetti</strong>: Gestione di budget iniziale, tempo ed energia; sviluppo software, configurazione di reti, sicurezza informatica e primi server rack.</span>
            </div>
            <div class="flex items-start gap-3">
              <span class="w-6 h-6 rounded-md bg-sky-500/20 border border-sky-500/40 text-sky-400 flex items-center justify-center font-bold text-xs shrink-0 mt-0.5">2</span>
              <span><strong>Incubazione &amp; Trasferimento Tecnologico</strong>: Ingresso nei padiglioni d'innovazione (ispirati alle OGR Tech) e sinergia con il Campus Universitario per sviluppare brevetti, team e ricerca applicata.</span>
            </div>
            <div class="flex items-start gap-3">
              <span class="w-6 h-6 rounded-md bg-emerald-500/20 border border-emerald-500/40 text-emerald-400 flex items-center justify-center font-bold text-xs shrink-0 mt-0.5">3</span>
              <span><strong>Scaleup &amp; Distretto Direzionale</strong>: Espansione nel nuovo quartiere di grattacieli, gestione di flussi finanziari ricorrenti, logistica automatizzata e grandi commesse enterprise.</span>
            </div>
          </div>
        </div>

        <div class="lg:col-span-7 grid sm:grid-cols-2 gap-5">
          <div class="shot-card rounded-2xl overflow-hidden border border-slate-800 bg-slate-900">
            <img src="{s_city_day}" alt="Distretto Direzionale e Grattacieli di Giorno senza HUD" class="w-full h-52 object-cover" />
            <div class="p-4">
              <div class="text-xs font-semibold text-amber-400 uppercase">Distretto Direzionale · Giorno</div>
              <div class="font-display font-bold text-white text-base mt-0.5">Headquarters, Viali &amp; Mobilità Autonoma</div>
              <p class="text-xs text-slate-400 mt-1">Il quartiere direzionale con torri in vetro e acciaio, sedi corporate, veicoli a guida autonoma e vista sull'arco alpino.</p>
            </div>
          </div>
          <div class="shot-card rounded-2xl overflow-hidden border border-slate-800 bg-slate-900">
            <img src="{s_city_night}" alt="Skyline Notturno Distretto Direzionale senza HUD" class="w-full h-52 object-cover" />
            <div class="p-4">
              <div class="text-xs font-semibold text-sky-400 uppercase">Illuminazione Dinamica · Notte</div>
              <div class="font-display font-bold text-white text-base mt-0.5">Skyline Notturno &amp; Vetrate Illuminate</div>
              <p class="text-xs text-slate-400 mt-1">Al calare del sole si accendono le facciate curtain-wall dei grattacieli, i totem luminosi e le insegne dei partner.</p>
            </div>
          </div>
          <div class="shot-card rounded-2xl overflow-hidden border border-slate-800 bg-slate-900">
            <img src="{s_ogr}" alt="Navata Polo Incubazione OGR Tech Hub senza HUD" class="w-full h-52 object-cover" />
            <div class="p-4">
              <div class="text-xs font-semibold text-emerald-400 uppercase">Incubazione &amp; Deep-Tech</div>
              <div class="font-display font-bold text-white text-base mt-0.5">Hub d'Innovazione &amp; Padiglioni R&amp;D</div>
              <p class="text-xs text-slate-400 mt-1">La grande navata industriale ispirata alle OGR Tech con i padiglioni dedicati a Guida Autonoma, Robotica e Aerospazio.</p>
            </div>
          </div>
          <div class="shot-card rounded-2xl overflow-hidden border border-slate-800 bg-slate-900">
            <img src="{s_campus}" alt="Campus Universitario e Ricerca senza HUD" class="w-full h-52 object-cover" />
            <div class="p-4">
              <div class="text-xs font-semibold text-indigo-400 uppercase">Accademia &amp; Talenti</div>
              <div class="font-display font-bold text-white text-base mt-0.5">Campus Universitario &amp; Ricerca</div>
              <p class="text-xs text-slate-400 mt-1">Aule universitarie, trasferimento tecnologico, programmi borsisti e connessione tra studio accademico e impresa.</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>

  <!-- Interactive Clean Gallery (Zero HUD + TO-OS) -->
  <section id="gallery" class="py-20 bg-slate-950/60 border-b border-slate-800/70">
    <div class="max-w-7xl mx-auto px-6">
      <div class="flex flex-col md:flex-row md:items-end justify-between mb-10 gap-6">
        <div>
          <div class="text-xs font-bold uppercase tracking-widest text-sky-400 mb-2">Catture Reali In-Engine (Godot 4 · Zero AI Slop)</div>
          <h2 class="text-3xl sm:text-4xl font-bold text-white">Esplora gli Ambienti 3D di Giorno e di Notte</h2>
        </div>
        <div class="flex flex-wrap gap-2" id="gallery-tabs">
          <button onclick="selectShot(0)" class="tab-btn active px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Distretto Direzionale (Giorno)</button>
          <button onclick="selectShot(1)" class="tab-btn px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Skyline Direzionale (Notte)</button>
          <button onclick="selectShot(2)" class="tab-btn px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Hub Incubazione (OGR)</button>
          <button onclick="selectShot(3)" class="tab-btn px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Campus Universitario</button>
          <button onclick="selectShot(4)" class="tab-btn px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Torino Storica (Giorno)</button>
          <button onclick="selectShot(5)" class="tab-btn px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Torino Storica (Notte)</button>
          <button onclick="selectShot(6)" class="tab-btn px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Ufficio Panoramico</button>
          <button onclick="selectShot(7)" class="tab-btn px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Lab Droni &amp; Lungo Po</button>
          <button onclick="selectShot(8)" class="tab-btn px-3.5 py-2 rounded-lg text-xs font-semibold bg-slate-800 text-slate-200 transition">Sistema Gestionale TO-OS</button>
        </div>
      </div>

      <div class="grid lg:grid-cols-12 gap-8 items-center glass-panel rounded-2xl p-5 sm:p-7">
        <div class="lg:col-span-8">
          <img id="main-shot-img" src="{s_city_day}" alt="Screenshot In-Game Startup Simulator" class="w-full rounded-xl border border-slate-700/80 shadow-2xl object-cover aspect-video" />
        </div>
        <div class="lg:col-span-4 space-y-4">
          <div id="main-shot-badge" class="inline-block px-3 py-1 rounded-md bg-amber-500/20 text-amber-300 text-xs font-bold uppercase tracking-wider">Cattura In-Engine Senza HUD · Giorno</div>
          <h3 id="main-shot-title" class="text-2xl font-bold text-white">Distretto Direzionale &amp; Headquarters</h3>
          <p id="main-shot-desc" class="text-slate-300 text-sm leading-relaxed">
            Il grande viale direzionale della città con grattacieli curtain-wall in vetro e acciaio, marciapiedi in porfido, mobilità elettrica/autonoma e l'arco alpino sullo sfondo.
          </p>
          <div class="pt-4 border-t border-slate-800">
            <div class="text-xs font-semibold text-slate-400 uppercase mb-2">Opportunità di Inserimento Partner &amp; Sponsor:</div>
            <p id="main-shot-sponsor" class="text-xs text-amber-300 leading-relaxed">
              Personalizzazione di interi grattacieli direzionali, sedi bancarie/corporate, stazioni di ricarica EV e insegne luminose per i Partner che sostengono lo sviluppo.
            </p>
          </div>
        </div>
      </div>
    </div>
  </section>

  <!-- Development Status & Why Support Now -->
  <section id="percorso" class="py-20 border-b border-slate-800/70">
    <div class="max-w-7xl mx-auto px-6">
      <div class="max-w-3xl mb-14">
        <div class="text-xs font-bold uppercase tracking-widest text-emerald-400 mb-2">Trasparenza sullo Stato dei Lavori</div>
        <h2 class="text-3xl sm:text-4xl font-bold text-white mb-4">
          All'inizio del percorso di sviluppo, con una base 3D già solida e dimostrabile
        </h2>
        <p class="text-slate-300 text-base leading-relaxed">
          Non stiamo chiedendo supporto per un'idea astratta su carta: abbiamo già sviluppato una <strong>Vertical Slice 3D giocabile su PC</strong>. Ora siamo all'inizio della produzione completa e cerchiamo partner istituzionali e tecnologici per portare il gioco a compimento e distribuirlo gratuitamente.
        </p>
      </div>

      <div class="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
        <div class="glass-panel rounded-2xl p-6 flex flex-col justify-between border-t-4 border-t-amber-500">
          <div>
            <div class="flex items-center justify-between text-xs font-bold uppercase tracking-wider text-amber-400 mb-3">
              <span>01 · Già Realizzato</span>
              <span class="px-2 py-0.5 rounded bg-amber-500/20">Vertical Slice</span>
            </div>
            <h3 class="text-xl font-bold text-white mb-2">Fondamenta 3D &amp; Motore di Gioco</h3>
            <p class="text-xs text-slate-300 leading-relaxed mb-4">
              Mondo 3D esplorabile in prima persona (Godot Engine 4) con ciclo giorno/notte dinamico, quartieri storici, Hub d'Incubazione, Campus Universitario, Distretto Direzionale e sistema operativo gestionale <strong>TO-OS</strong>.
            </p>
          </div>
          <div class="border-t border-slate-800 pt-4 mt-2 text-xs text-slate-400">
            <strong class="text-slate-200 block mb-1">Stato:</strong>
            Build PC (Windows / Linux) pronta per dimostrazioni live.
          </div>
        </div>

        <div class="glass-panel rounded-2xl p-6 flex flex-col justify-between border-t-4 border-t-sky-500">
          <div>
            <div class="flex items-center justify-between text-xs font-bold uppercase tracking-wider text-sky-400 mb-3">
              <span>02 · Accesso Aperto</span>
              <span class="px-2 py-0.5 rounded bg-sky-500/20">Open Access</span>
            </div>
            <h3 class="text-xl font-bold text-white mb-2">100% Gratuito (Freeware)</h3>
            <p class="text-xs text-slate-300 leading-relaxed mb-4">
              Zero microtransazioni, zero paywall e zero pubblicità: vogliamo che chiunque — dallo studente delle superiori all'universitario — possa scaricarlo gratis e scoprire cosa significa costruire un'impresa.
            </p>
          </div>
          <div class="border-t border-slate-800 pt-4 mt-2 text-xs text-slate-400">
            <strong class="text-slate-200 block mb-1">Impatto:</strong>
            Orientamento STEM, educazione finanziaria e cultura imprenditoriale.
          </div>
        </div>

        <div class="glass-panel rounded-2xl p-6 flex flex-col justify-between border-t-4 border-t-emerald-500">
          <div>
            <div class="flex items-center justify-between text-xs font-bold uppercase tracking-wider text-emerald-400 mb-3">
              <span>03 · Cosa Cerchiamo Ora</span>
              <span class="px-2 py-0.5 rounded bg-emerald-500/20">Open Call</span>
            </div>
            <h3 class="text-xl font-bold text-white mb-2">Co-Produzione, Sponsor &amp; Crediti Tech</h3>
            <p class="text-xs text-slate-300 leading-relaxed mb-4">
              Essendo nella fase iniziale di sviluppo, cerchiamo supporto concreto per finanziare ed espandere la produzione: <strong>contributi di co-produzione, sponsorizzazioni formative/culturali o supporto tecnologico (crediti Cloud/AI, server, hardware)</strong>.
            </p>
          </div>
          <div class="border-t border-slate-800 pt-4 mt-2 text-xs text-slate-400">
            <strong class="text-slate-200 block mb-1">Flessibilità:</strong>
            Collaborazioni sia tramite budget di sponsorizzazione sia tramite forniture/crediti.
          </div>
        </div>

        <div class="glass-panel rounded-2xl p-6 flex flex-col justify-between border-t-4 border-t-amber-300">
          <div>
            <div class="flex items-center justify-between text-xs font-bold uppercase tracking-wider text-amber-300 mb-3">
              <span>04 · Chi c'è dietro</span>
              <span class="px-2 py-0.5 rounded bg-amber-300/20">UniTo &amp; Didattica</span>
            </div>
            <h3 class="text-xl font-bold text-white mb-2">Competenze Informatiche &amp; Scuole</h3>
            <p class="text-xs text-slate-300 leading-relaxed mb-4">
              Ideato da <strong>Mirko Vanzetto (Studio299)</strong>, Dottore in Informatica e laureando Magistrale in <em>Reti e Sistemi Informatici</em> all'<strong>Università di Torino (UniTo)</strong>, con esperienza diretta di didattica nelle scuole (tra cui il <em>Progetto Diderot</em>).
            </p>
          </div>
          <div class="border-t border-slate-800 pt-4 mt-2 text-xs text-slate-400">
            <strong class="text-slate-200 block mb-1">Valore:</strong>
            Rigore tecnico, esperienza educativa reale ed eventi/Open Day.
          </div>
        </div>
      </div>
    </div>
  </section>

  <!-- Open Call Tiers for Institutions, Tech Providers & Brands -->
  <section id="opencall" class="py-20 bg-slate-950/70 border-b border-slate-800/70">
    <div class="max-w-7xl mx-auto px-6">
      <div class="max-w-3xl mb-14">
        <div class="text-xs font-bold uppercase tracking-widest text-amber-400 mb-2">Open Call per Istituzioni, Università, Cloud Provider &amp; Aziende</div>
        <h2 class="text-3xl sm:text-4xl font-bold text-white mb-4">
          Come integriamo il tuo Ente o la tua Azienda in Startup Simulator
        </h2>
        <p class="text-slate-300 text-base leading-relaxed">
          A differenza di una sponsorizzazione passiva, in <strong>Startup Simulator</strong> ogni partner diventa parte integrante del percorso di crescita del giocatore.
        </p>
      </div>

      <div class="grid md:grid-cols-3 gap-7">
        <!-- Category 1: Institutions, Foundations, Universities, Incubators -->
        <div class="glass-panel rounded-2xl p-7 flex flex-col justify-between border-2 border-sky-500/60">
          <div>
            <div class="text-xs font-bold uppercase tracking-wider text-sky-400 mb-2">01 · Istituzioni, Fondazioni &amp; Atenei</div>
            <h3 class="text-2xl font-bold text-white mb-3">Poli d'Innovazione, Università &amp; Fondazioni</h3>
            <p class="text-sm text-slate-300 leading-relaxed mb-5">
              Pensato per <strong>Incubatori, Poli Tecnologici, Fondazioni Bancarie/Culturali, Università ed Enti del territorio</strong> che vogliono promuovere la cultura d'impresa e l'orientamento STEM.
            </p>
            <ul class="space-y-2.5 text-xs text-slate-300 mb-6">
              <li>• <strong>Campus, Hub o Padiglione 3D</strong> visitabile in prima persona nel gioco</li>
              <li>• Percorsi di Ricerca R&amp;D, borse di studio o bandi virtuali intitolati all'Ente</li>
              <li>• <strong>Build dimostrativa personalizzata</strong> per Open Day, fiere, scuole ed eventi</li>
              <li>• Riconoscimento come <em>Institutional / Cultural Partner</em> in apertura</li>
            </ul>
          </div>
          <a href="#contatti" class="block text-center py-3 rounded-xl bg-sky-500 hover:bg-sky-400 text-slate-950 font-bold text-xs uppercase tracking-wider transition">
            Proponi Co-Produzione / Partnership Istituzionale
          </a>
        </div>

        <!-- Category 2: Tech Providers, Cloud/AI, Corporate B2B -->
        <div class="glass-panel rounded-2xl p-7 flex flex-col justify-between border-2 border-amber-500/75 relative">
          <div>
            <div class="text-xs font-bold uppercase tracking-wider text-amber-400 mb-2">02 · Big Tech, Cloud &amp; Corporate B2B</div>
            <h3 class="text-2xl font-bold text-white mb-3">Tech Partner &amp; Committenti su TO-OS</h3>
            <p class="text-sm text-slate-300 leading-relaxed mb-5">
              In cambio di <strong>crediti Cloud/AI, fornitura hardware o sponsorizzazione B2B</strong>, la tua azienda diventa un partner tecnologico o un cliente enterprise ufficiale all'interno del simulatore.
            </p>
            <ul class="space-y-2.5 text-xs text-slate-300 mb-6">
              <li>• <strong>Sfida Tecnologica o Appalto Enterprise</strong> su TO-OS ispirato ai tuoi casi d'uso reali (Cloud, AI, Cyber, FinTech, Robotica, Aerospazio, Energia)</li>
              <li>• <strong>Edificio o Ufficio Direzionale 3D</strong> nel nuovo quartiere dei grattacieli</li>
              <li>• Hardware, Server Rack o infrastrutture Cloud in-game con il tuo brand</li>
              <li>• Alto impatto di <strong>Employer Branding</strong> su giovani sviluppatori e ingegneri</li>
            </ul>
          </div>
          <a href="#contatti" class="block text-center py-3 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-xs uppercase tracking-wider transition">
            Diventa Tech / Corporate Partner
          </a>
        </div>

        <!-- Category 3: Territory Brands, Retail, Mobility & Utilities -->
        <div class="glass-panel rounded-2xl p-7 flex flex-col justify-between">
          <div>
            <div class="text-xs font-bold uppercase tracking-wider text-emerald-400 mb-2">03 · Brand, Mobilità &amp; Territorio</div>
            <h3 class="text-2xl font-bold text-white mb-3">Edifici, Servizi &amp; Insegne 3D in Città</h3>
            <p class="text-sm text-slate-300 leading-relaxed mb-5">
              Un edificio, locale, punto di ricarica elettrica o servizio urbano nei quartieri di gioco prende il <strong>nome, l'insegna luminosa 3D (diurna e notturna) e l'identità visiva</strong> del tuo marchio.
            </p>
            <ul class="space-y-2.5 text-xs text-slate-300 mb-6">
              <li>• Facciata e insegna 3D permanente nei quartieri di Torino o nel Distretto Direzionale</li>
              <li>• Prodotti, servizi di mobilità EV o forniture interagibili dal giocatore</li>
              <li>• Presenza ufficiale sul sito Studio299 e nei crediti del gioco</li>
            </ul>
          </div>
          <a href="#contatti" class="block text-center py-3 rounded-xl bg-slate-800 hover:bg-slate-700 text-white font-semibold text-xs uppercase tracking-wider transition">
            Richiedi Inserimento Brand 3D
          </a>
        </div>
      </div>
    </div>
  </section>

  <!-- Contact / Call to Action Studio299 -->
  <section id="contatti" class="py-20">
    <div class="max-w-5xl mx-auto px-6">
      <div class="glass-panel rounded-3xl p-8 sm:p-12 border border-amber-500/30">
        <div class="grid md:grid-cols-12 gap-8 items-center">
          <div class="md:col-span-7">
            <div class="text-xs font-bold uppercase tracking-widest text-amber-400 mb-2">Chi c'è dietro &amp; Contatti Diretti</div>
            <h2 class="text-3xl font-bold text-white mb-3">Costruiamo insieme l'ecosistema di Startup Simulator</h2>
            <p class="text-slate-300 text-sm leading-relaxed mb-6">
              Il progetto è ideato e sviluppato da <strong>Mirko Vanzetto (Fondatore Studio299)</strong>, Dottore in Informatica e laureando Magistrale in <em>Reti e Sistemi Informatici</em> presso l'<strong>Università degli Studi di Torino (UniTo)</strong>, con esperienza diretta di didattica e divulgazione tecnologica nelle scuole (tra cui il <em>Progetto Diderot</em>). Siamo aperti a dialogare con <strong>Istituzioni, Fondazioni, Università, Incubatori, Cloud/Tech Provider e Aziende</strong> per definire inserimenti su misura nel gioco.
            </p>
            <div class="space-y-2 text-sm text-slate-200">
              <div><strong>Autore &amp; Sviluppatore:</strong> Mirko Vanzetto — Studio299 (Torino)</div>
              <div><strong>Email Diretta:</strong> <a href="mailto:info@studio299.it" class="text-amber-400 hover:underline">info@studio299.it</a></div>
              <div><strong>Stato Progetto:</strong> Demo Iniziale (Vertical Slice 3D) Giocabile su PC · 100% Gratuito (Open Access)</div>
            </div>
          </div>
          <div class="md:col-span-5 bg-slate-950/90 rounded-2xl p-6 border border-slate-800">
            <div class="text-sm font-bold text-white mb-3">Richiedi il Dossier PDF o una Demo Live</div>
            <p class="text-xs text-slate-400 mb-4">
              Scrivici per ricevere il Paper/Dossier Istituzionale in PDF, provare la build 3D o fissare una breve call conoscitiva di 15 minuti.
            </p>
            <a href="mailto:info@studio299.it?subject=Open%20Call%20Partnership%20-%20Startup%20Simulator%20(Studio299)" class="block w-full text-center py-3.5 rounded-xl bg-amber-500 hover:bg-amber-400 text-slate-950 font-bold text-sm transition mb-3">
              Scrivici a info@studio299.it
            </a>
            <div class="text-center text-xs text-slate-400">
              Risposta diretta da Mirko Vanzetto (Studio299).
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>

  <footer class="py-8 border-t border-slate-900 text-center text-xs text-slate-500">
    <div class="max-w-7xl mx-auto px-6 flex flex-col sm:flex-row items-center justify-between gap-4">
      <div class="flex items-center gap-2.5">
        <img src="{logo_b64}" alt="Studio299 Logo" class="w-7 h-7 rounded-full bg-white p-0.5 object-contain" />
        <span>© 2026 <strong>Studio299</strong> (Mirko Vanzetto). Tutti i diritti riservati.</span>
      </div>
      <div>Startup Simulator: Torino Edition · Sviluppato in Godot Engine 4</div>
    </div>
  </footer>

  <script>
    const SHOTS = [
      {{
        img: "{s_city_day}",
        badge: "Cattura In-Engine Senza HUD · Giorno",
        title: "Distretto Direzionale & Headquarters",
        desc: "Il grande viale direzionale della città con grattacieli curtain-wall in vetro e acciaio, marciapiedi in porfido, mobilità elettrica/autonoma e l'arco alpino sullo sfondo.",
        sponsor: "Personalizzazione di interi grattacieli direzionali, sedi bancarie/corporate, stazioni di ricarica EV e insegne luminose per i Partner che sostengono lo sviluppo."
      }},
      {{
        img: "{s_city_night}",
        badge: "Cattura In-Engine Senza HUD · Notte (22:30)",
        title: "Skyline Direzionale in Notturna",
        desc: "Al calare della notte lo shader PBR accende dinamicamente le finestre degli uffici, le corone luminose sui tetti dei grattacieli, i totem stradali e i lampioni.",
        sponsor: "Massima visibilità notturna per loghi, insegne 3D sui tetti dei grattacieli e flagship store illuminati lungo il boulevard principale."
      }},
      {{
        img: "{s_ogr}",
        badge: "Polo d'Innovazione & Deep-Tech · Senza HUD",
        title: "Hub d'Incubazione (Ispirato alle OGR Tech)",
        desc: "La grande navata industriale in mattoni e capriate metalliche dove la startup compie il salto di scala, sbloccando 4 padiglioni dedicati a Digitale, Guida Autonoma, Robotica e Aerospazio.",
        sponsor: "Spazio d'elezione per Incubatori, Acceleratori, Fondazioni, Venture Capital e Grandi Partner Industriali (Automotive, Robotica, Aerospace, Cloud)."
      }},
      {{
        img: "{s_campus}",
        badge: "Ricerca & Formazione · Senza HUD",
        title: "Campus Universitario & Trasferimento Tecnologico",
        desc: "Il polo universitario con 5 aule didattiche, studenti, lezioni su tecnologie emergenti e programmi di collaborazione tra accademia e impresa (Borsisti, Spin-off, Ricerca).",
        sponsor: "Ideale per Università, Scuole di Alta Formazione, Enti di Orientamento e programmi di Employer Branding universitario."
      }},
      {{
        img: "{s_piazza_day}",
        badge: "Mappa 1 · Torino Storica (Giorno · Senza HUD)",
        title: "Ecosistema Urbano di Torino (Giorno)",
        desc: "La piazza storica in porfido con la fontana monumentale, gli alberi, i cittadini e le attività commerciali: il tessuto urbano vivo in cui il giocatore muove i primi passi.",
        sponsor: "Inserimento di brand territoriali, banche, caffetterie storiche, telco e negozi hardware con insegne e prodotti dedicati."
      }},
      {{
        img: "{s_piazza_night}",
        badge: "Mappa 1 · Torino Storica (Notte · Senza HUD)",
        title: "Torino Storica in Notturna",
        desc: "Dopo il tramonto si accendono i lampioni storici in ghisa e le vetrine calde dei locali sul selciato, accompagnando le notti di sviluppo del fondatore.",
        sponsor: "Valorizzazione architettonica e culturale del territorio torinese e delle realtà commerciali cittadine."
      }},
      {{
        img: "{s_office}",
        badge: "Interni Direzionali · Senza HUD",
        title: "Ufficio Direzionale Panoramico & Team",
        desc: "L'open-space ai piani alti del grattacielo con vetrate a tutta altezza sullo skyline cittadino e il team multidisciplinare al lavoro alle postazioni dual-monitor.",
        sponsor: "Integrazione per produttori hardware (PC, monitor, periferiche), arredo ufficio e software enterprise B2B."
      }},
      {{
        img: "{s_drone}",
        badge: "R&D & Mobilità · Senza HUD",
        title: "Lungofiume Po & Laboratorio Droni",
        desc: "Il distretto fluviale lungo il Po ospita l'incubatore, il molo in legno e la piazzola di collaudo per i droni autonomi LiDAR sviluppati dal giocatore.",
        sponsor: "Pensato per centri di ricerca aerospaziale/avionica, logistica sostenibile, smart city e multiutility."
      }},
      {{
        img: "{s_toos}",
        badge: "Profondità Simulativa · Sistema Operativo TO-OS",
        title: "Dashboard Gestionale TO-OS & Albero R&D",
        desc: "Dal computer aziendale il giocatore governa 6 rami di Ricerca & Sviluppo, cluster Server/Cloud, difese di Cybersecurity, assunzioni HR, bilancio e bandi Enterprise.",
        sponsor: "Inserimento diretto di Cloud Provider, Telco, Software House e Corporate come partner tecnologici o committenti ufficiali su TO-OS."
      }}
    ];

    function selectShot(idx) {{
      const s = SHOTS[idx];
      document.getElementById('main-shot-img').src = s.img;
      document.getElementById('main-shot-badge').textContent = s.badge;
      document.getElementById('main-shot-title').textContent = s.title;
      document.getElementById('main-shot-desc').textContent = s.desc;
      document.getElementById('main-shot-sponsor').textContent = s.sponsor;
      const btns = document.querySelectorAll('#gallery-tabs .tab-btn');
      btns.forEach((b, i) => {{
        if (i === idx) b.classList.add('active');
        else b.classList.remove('active');
      }});
    }}
  </script>
</body>
</html>
"""
    out_html_1 = os.path.join(PRESS_DIR, "startupsimulator.html")
    out_html_2 = "/home/antigravity/startupsimulator.html"
    with open(out_html_1, "w", encoding="utf-8") as f:
        f.write(html)
    with open(out_html_2, "w", encoding="utf-8") as f:
        f.write(html)
    print(f"✔ Generated {out_html_1} ({len(html)} bytes)")


def main():
    os.makedirs(PRESS_DIR, exist_ok=True)
    slides = [
        build_slide_1(),
        build_slide_2(),
        build_slide_3(),
        build_slide_4(),
        build_slide_5(),
        build_slide_6(),
    ]
    pdf_path_1 = os.path.join(PRESS_DIR, "Startup_Simulator_Studio299_Pitch_Deck_Logo.pdf")
    pdf_path_2 = "/home/antigravity/Startup_Simulator_Studio299_Pitch_Deck_Logo.pdf"
    slides[0].save(
        pdf_path_1,
        "PDF",
        resolution=150.0,
        save_all=True,
        append_images=slides[1:],
    )
    slides[0].save(
        pdf_path_2,
        "PDF",
        resolution=150.0,
        save_all=True,
        append_images=slides[1:],
    )
    print(f"✔ Generated 6-slide PDF Pitch Deck: {pdf_path_1}")
    generate_html()


if __name__ == "__main__":
    main()
