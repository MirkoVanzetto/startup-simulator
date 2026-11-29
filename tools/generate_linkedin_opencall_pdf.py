#!/usr/bin/env python3
"""
Generates a 7-page 4:5 Portrait LinkedIn Carousel PDF ("Open Call 2026")
modeled directly on the visual style of the EIT Higher Education Initiative
"Call for Proposals" brochure (deep royal-blue gradients, dotted particle waves,
sweeping circular double-ring photo masks, warm golden-yellow domes/orbs,
and clean institutional typography) for Startup Simulator: Torino Edition (Studio299).

Includes:
- "100% Gratuito (Freeware / Open Access)" terminology (no "Free-to-Play")
- "Contributi di sviluppo / co-produzione, sponsorizzazioni culturali/formative e supporto tecnologico" (no "Grant" on social open call)
- Dedicated "Chi c'è dietro il progetto" section highlighting Mirko Vanzetto's academic background at UniTo (Dottore in Informatica / Magistrale in Reti e Sistemi) and real school teaching experience (Progetto Diderot)
- Visible-bounding-box circular photo framing so Slide 5, 6, and 7 showcase full panoramic views inside every circular window.
"""
import os
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

REPO_DIR = "/home/antigravity/MirkoVanzetto/startup-simulator"
PRESS_DIR = os.path.join(REPO_DIR, "press_kit")
SHOTS_DIR = os.path.join(PRESS_DIR, "screenshots")
LOGO_PATH = os.path.join(PRESS_DIR, "studio299_logo.png")

# 4:5 Portrait LinkedIn Carousel Resolution (High-DPI: 1200 x 1500)
W, H = 1200, 1500

# Colors matching the reference PDF (EIT Institutional Royal Blue & Golden Yellow)
C_WHITE = (255, 255, 255, 255)
C_TEXT_LIGHT = (232, 240, 254, 255)
C_YELLOW = (250, 204, 21, 255)       # #FACC15 vibrant golden yellow
C_AMBER = (245, 158, 11, 255)        # #F59E0B warm amber
C_NAVY_DARK = (6, 32, 82, 255)       # #062052 deep institutional navy
C_NAVY_TEXT = (8, 37, 86, 255)       # #082556 dark navy text on yellow/light backgrounds


def get_font(bold=False, size=32):
    candidates = (
        [
            "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
        ]
        if bold
        else [
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
        ]
    )
    for p in candidates:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def load_img_cover(path, target_w, target_h, align_x=0.5, align_y=0.5):
    if not os.path.exists(path):
        return Image.new("RGBA", (target_w, target_h), (12, 42, 98, 255))
    im = Image.open(path).convert("RGBA")
    src_ratio = im.width / im.height
    tgt_ratio = target_w / target_h
    if src_ratio > tgt_ratio:
        new_h = target_h
        new_w = int(new_h * src_ratio)
    else:
        new_w = target_w
        new_h = int(new_w / src_ratio)
    im = im.resize((new_w, new_h), Image.Resampling.LANCZOS)
    left = int((new_w - target_w) * align_x)
    top = int((new_h - target_h) * align_y)
    return im.crop((left, top, left + target_w, top + target_h))


def make_blue_gradient_bg(w=W, h=H, c_top=(4, 34, 88), c_bot=(11, 88, 184), diag=True):
    y = np.linspace(0, 1, h)[:, None]
    x = np.linspace(0, 1, w)[None, :]
    t = np.clip(0.65 * y + 0.35 * x, 0, 1) if diag else y
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    for i in range(3):
        arr[:, :, i] = (c_top[i] * (1 - t) + c_bot[i] * t).astype(np.uint8)
    arr[:, :, 3] = 255
    return Image.fromarray(arr, "RGBA")


def make_yellow_gradient_img(w, h, c_tl=(245, 148, 22), c_br=(253, 224, 35)):
    y = np.linspace(0, 1, h)[:, None]
    x = np.linspace(0, 1, w)[None, :]
    t = np.clip(0.45 * y + 0.55 * x, 0, 1)
    arr = np.zeros((h, w, 4), dtype=np.uint8)
    for i in range(3):
        arr[:, :, i] = (c_tl[i] * (1 - t) + c_br[i] * t).astype(np.uint8)
    arr[:, :, 3] = 255
    return Image.fromarray(arr, "RGBA")


def draw_particle_wave(canvas, seed=42, color=(72, 148, 238), alpha_max=78, y_center=0.45):
    """Draws the subtle dotted particle wave constellation characteristic of the EIT slides."""
    rng = np.random.default_rng(seed)
    overlay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    for _ in range(850):
        px = rng.uniform(0, W)
        wave_y = H * y_center + math.sin(px / 220.0 + seed) * 190.0 + math.cos(px / 110.0) * 65.0
        py = wave_y + rng.normal(0, 115)
        if 0 <= py < H:
            r = rng.choice([2.5, 3.5, 4.5, 5.5], p=[0.4, 0.35, 0.18, 0.07])
            a = int(rng.uniform(18, alpha_max))
            d.ellipse((px - r, py - r, px + r, py + r), fill=(color[0], color[1], color[2], a))
    canvas.alpha_composite(overlay)


def paste_circular_window_shot(
    canvas,
    shot_filename,
    cx,
    cy,
    radius,
    ring_width=26,
    ring_color=(255, 255, 255, 62),
    align_x=0.5,
    align_y=0.5,
):
    """
    Frames the screenshot directly into the VISIBLE intersection of the circle with the page [0..W, 0..H]
    so the subject of the screenshot is always centered inside the visible arc (never cropping onto empty floor).
    """
    if ring_width > 0:
        ring_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        rd = ImageDraw.Draw(ring_layer)
        r_out = radius + ring_width
        rd.ellipse((cx - r_out, cy - r_out, cx + r_out, cy + r_out), fill=ring_color)
        canvas.alpha_composite(ring_layer)

    # Compute visible bounding box of the circle on the page
    vx0 = max(0, int(cx - radius))
    vy0 = max(0, int(cy - radius))
    vx1 = min(W, int(cx + radius))
    vy1 = min(H, int(cy + radius))
    vw = max(1, vx1 - vx0)
    vh = max(1, vy1 - vy0)

    shot_path = os.path.join(SHOTS_DIR, shot_filename)
    cropped_shot = load_img_cover(shot_path, vw, vh, align_x=align_x, align_y=align_y)

    full_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    full_layer.paste(cropped_shot, (vx0, vy0))

    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    md.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=255)
    canvas.paste(full_layer, (0, 0), mask)


def paste_yellow_orb(canvas, cx, cy, radius, ring_width=22):
    """Draws the decorative golden-yellow gradient circle/arc on corners."""
    if ring_width > 0:
        ring_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        rd = ImageDraw.Draw(ring_layer)
        r_out = radius + ring_width
        rd.ellipse((cx - r_out, cy - r_out, cx + r_out, cy + r_out), fill=(250, 190, 40, 105))
        canvas.alpha_composite(ring_layer)

    y_img = make_yellow_gradient_img(W, H)
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    md.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=255)
    canvas.paste(y_img, (0, 0), mask)


def paste_top_bar(canvas, dark_text=False):
    """Draws the institutional header bar on top of slides."""
    d = ImageDraw.Draw(canvas)
    col_txt = C_NAVY_TEXT if dark_text else C_WHITE
    col_sub = (30, 64, 125, 255) if dark_text else (190, 215, 250, 255)

    d.text((76, 52), "Startup Simulator · Torino Edition", font=get_font(True, 26), fill=col_txt)

    if os.path.exists(LOGO_PATH):
        sz = 54
        logo = Image.open(LOGO_PATH).convert("RGBA").resize((sz, sz), Image.Resampling.LANCZOS)
        mask = Image.new("L", (sz, sz), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, sz - 1, sz - 1), fill=255)
        bg_c = Image.new("RGBA", (sz, sz), (255, 255, 255, 255))
        lx = W - 340
        ly = 42
        canvas.paste(bg_c, (lx, ly), mask)
        canvas.paste(logo, (lx, ly), logo)
        d.line((lx + sz + 14, ly + 6, lx + sz + 14, ly + sz - 6), fill=col_txt, width=2)
        d.text((lx + sz + 26, ly + 6), "Studio299", font=get_font(True, 21), fill=col_txt)
        d.text((lx + sz + 26, ly + 30), "Open Call · Torino", font=get_font(False, 17), fill=col_sub)


def draw_wrapped(draw, text, x, y, max_w, font, fill, line_spacing=10):
    words = text.split(" ")
    lines = []
    cur = ""
    for w in words:
        test = (cur + " " + w).strip()
        bb = draw.textbbox((0, 0), test, font=font)
        if bb[2] - bb[0] <= max_w or not cur:
            cur = test
        else:
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    cy = y
    for ln in lines:
        draw.text((x, cy), ln, font=font, fill=fill)
        bb = draw.textbbox((0, 0), ln, font=font)
        cy += (bb[3] - bb[1]) + line_spacing
    return cy


def draw_rich_paragraph(draw, segments, x, y, max_w, size=27, line_spacing=11, default_color=C_WHITE):
    f_reg = get_font(False, size)
    f_bld = get_font(True, size)
    tokens = []
    for txt, is_b, col in segments:
        c = col if col is not None else default_color
        for w in txt.split(" "):
            if w:
                tokens.append((w, f_bld if is_b else f_reg, c))

    lines = []
    cur_line = []
    cur_w = 0
    space_w = draw.textbbox((0, 0), " ", font=f_reg)[2]

    for word, font, col in tokens:
        wb = draw.textbbox((0, 0), word, font=font)
        ww = wb[2] - wb[0]
        if cur_line and (cur_w + space_w + ww > max_w):
            lines.append(cur_line)
            cur_line = [(word, font, col, ww)]
            cur_w = ww
        else:
            if cur_line:
                cur_w += space_w + ww
            else:
                cur_w = ww
            cur_line.append((word, font, col, ww))
    if cur_line:
        lines.append(cur_line)

    cy = y
    line_h = draw.textbbox((0, 0), "Ag", font=f_bld)[3]
    for ln in lines:
        cx = x
        for word, font, col, ww in ln:
            draw.text((cx, cy), word, font=font, fill=col)
            cx += ww + space_w
        cy += line_h + line_spacing
    return cy


def draw_bullet_item(draw, segments, x, y, max_w, bullet_col=C_WHITE, text_col=C_WHITE, size=26, line_spacing=10):
    sq_y = y + 10
    draw.rectangle((x, sq_y, x + 9, sq_y + 9), fill=bullet_col)
    return draw_rich_paragraph(draw, segments, x + 26, y, max_w - 26, size=size, line_spacing=line_spacing, default_color=text_col)


# ==============================================================================
# PAGE 1: COVER — "Open Call Partner & Istituzioni 2026"
# ==============================================================================
def build_page_1():
    bg = load_img_cover(os.path.join(SHOTS_DIR, "01_citta_direzionale_day_clean.png"), W, H, align_x=0.5, align_y=0.35)

    y = np.linspace(0, 1, H)[:, None]
    x = np.linspace(0, 1, W)[None, :]
    bottom_fade = np.clip((y - 0.25) / 0.75, 0.0, 1.0) ** 1.15
    left_fade = np.clip(1.0 - 0.65 * x, 0.25, 1.0)
    top_bar_fade = np.clip((0.14 - y) / 0.14, 0.0, 1.0) * 0.55
    alpha_map = np.clip(0.95 * bottom_fade * left_fade + 0.55 * (y ** 1.8) + top_bar_fade, 0.10, 0.96)
    grad = np.zeros((H, W, 4), dtype=np.uint8)
    grad[:, :, 0] = 4
    grad[:, :, 1] = 28
    grad[:, :, 2] = 74
    grad[:, :, 3] = (alpha_map * 255).astype(np.uint8)
    canvas = Image.alpha_composite(bg, Image.fromarray(grad, "RGBA"))

    paste_top_bar(canvas, dark_text=False)
    d = ImageDraw.Draw(canvas)

    f_pre = get_font(True, 44)
    y_pre = 690
    w1 = "Un progetto "
    w2 = "aperto"
    w3 = " per ispirare"
    d.text((96, y_pre), w1, font=f_pre, fill=C_WHITE)
    x2 = 96 + d.textbbox((0, 0), w1, font=f_pre)[2]
    d.text((x2, y_pre), w2, font=f_pre, fill=C_YELLOW)
    x3 = x2 + d.textbbox((0, 0), w2, font=f_pre)[2]
    d.text((x3, y_pre), w3, font=f_pre, fill=C_WHITE)

    d.text((96, y_pre + 58), "i giovani a creare impresa:", font=f_pre, fill=C_WHITE)

    f_huge = get_font(True, 124)
    d.text((92, 835), "Open Call", font=f_huge, fill=C_WHITE)
    d.text((92, 975), "Partner", font=f_huge, fill=C_WHITE)
    d.text((92, 1115), "2026", font=f_huge, fill=C_YELLOW)

    d.text(
        (96, 1295),
        "Ricerca di Istituzioni, Università, Fondazioni e Aziende · Progetto 100% Gratuito (Open Access).",
        font=get_font(False, 23),
        fill=C_TEXT_LIGHT,
    )
    return canvas.convert("RGB")


# ==============================================================================
# PAGE 2: "Il Progetto Startup Simulator Torino Edition"
# ==============================================================================
def build_page_2():
    canvas = make_blue_gradient_bg(W, H, c_top=(4, 38, 98), c_bot=(9, 82, 178))
    draw_particle_wave(canvas, seed=12, y_center=0.38)
    paste_yellow_orb(canvas, cx=W + 390, cy=280, radius=510, ring_width=28)

    paste_top_bar(canvas, dark_text=False)
    d = ImageDraw.Draw(canvas)

    d.text((96, 165), "Il progetto", font=get_font(False, 86), fill=C_WHITE)
    d.text((96, 270), "Startup", font=get_font(True, 88), fill=C_YELLOW)
    d.text((96, 372), "Simulator", font=get_font(True, 88), fill=C_YELLOW)
    d.text((96, 474), "Torino Edition", font=get_font(True, 88), fill=C_YELLOW)

    col_w = 470
    lx = 96
    rx = 626
    ty = 640

    cy_l = draw_rich_paragraph(
        d,
        [
            ("Startup Simulator: Torino Edition", True, C_WHITE),
            (
                "è un videogioco gestionale 3D in prima persona ideato da Studio299 con una missione precisa: avvicinare studenti, universitari e giovani talenti al mondo delle startup e smuovere la voglia di fare.",
                False,
                C_TEXT_LIGHT,
            ),
        ],
        lx,
        ty,
        col_w,
        size=27,
        line_spacing=12,
    )

    draw_rich_paragraph(
        d,
        [
            (
                "Il gioco sarà 100% Gratuito (Freeware / Open Access, senza microtransazioni o pubblicità). Partendo dai primi progetti tecnici con risorse minime, il giocatore affronta sfide reali di sviluppo, ricerca universitaria e incubazione fino a creare un ecosistema d'impresa.",
                False,
                C_TEXT_LIGHT,
            ),
        ],
        lx,
        cy_l + 36,
        col_w,
        size=27,
        line_spacing=12,
    )

    cy_r = draw_rich_paragraph(
        d,
        [
            ("Stato attuale:", True, C_YELLOW),
            (
                "Il progetto si trova oggi in una demo iniziale (Vertical Slice 3D già giocabile su PC). Abbiamo costruito le fondamenta del mondo di gioco, ma sviluppare un'opera completa e d'impatto richiede tempo e risorse.",
                False,
                C_TEXT_LIGHT,
            ),
        ],
        rx,
        ty,
        col_w,
        size=27,
        line_spacing=12,
    )

    draw_rich_paragraph(
        d,
        [
            ("L'obiettivo:", True, C_WHITE),
            (
                "Co-produrre lo sviluppo insieme a Istituzioni, Università, Fondazioni e Aziende che vogliono ispirare i giovani, inserendo la propria realtà direttamente dentro il mondo 3D del gioco.",
                False,
                C_TEXT_LIGHT,
            ),
        ],
        rx,
        cy_r + 36,
        col_w,
        size=27,
        line_spacing=12,
    )

    return canvas.convert("RGB")


# ==============================================================================
# PAGE 3: "Open Call Collaborazioni 2026" (Golden Dome Top + 3D Panorama Bottom)
# ==============================================================================
def build_page_3():
    canvas = Image.new("RGBA", (W, H), (15, 25, 45, 255))
    bot_shot = load_img_cover(os.path.join(SHOTS_DIR, "04_piazza_torino_day_clean.png"), W, 860, align_x=0.5, align_y=0.42)
    canvas.paste(bot_shot, (0, 640))

    paste_yellow_orb(canvas, cx=W // 2, cy=-210, radius=1140, ring_width=32)

    paste_top_bar(canvas, dark_text=True)
    d = ImageDraw.Draw(canvas)

    d.text((96, 140), "Open Call", font=get_font(False, 82), fill=C_NAVY_DARK)
    d.text((96, 236), "Collaborazioni 2026", font=get_font(True, 80), fill=C_NAVY_DARK)

    lx = 96
    rx = 590
    ty = 372
    draw_rich_paragraph(
        d,
        [
            (
                "La Open Call 2026 invita Istituzioni, Università, Fondazioni, Incubatori e Aziende Tech a co-produrre e sostenere lo sviluppo di Startup Simulator.",
                False,
                C_NAVY_TEXT,
            ),
        ],
        lx,
        ty,
        445,
        size=27,
        line_spacing=12,
    )

    d.text((rx, ty), "Dettagli della Call:", font=get_font(True, 28), fill=C_NAVY_DARK)
    by = ty + 46
    by = draw_bullet_item(
        d,
        [
            ("Fase attuale:", True, C_NAVY_DARK),
            ("Demo 3D iniziale attiva; sviluppo in corso dell'ecosistema completo", False, C_NAVY_TEXT),
        ],
        rx + 12,
        by,
        515,
        bullet_col=C_NAVY_DARK,
        text_col=C_NAVY_TEXT,
        size=24,
    )
    by += 12
    by = draw_bullet_item(
        d,
        [
            ("Cosa cerchiamo:", True, C_NAVY_DARK),
            (
                "Contributi di sviluppo/co-produzione, sponsorizzazioni culturali e formative o supporto tecnologico (crediti Cloud/AI, hardware)",
                False,
                C_NAVY_TEXT,
            ),
        ],
        rx + 12,
        by,
        515,
        bullet_col=C_NAVY_DARK,
        text_col=C_NAVY_TEXT,
        size=24,
    )
    by += 12
    by = draw_bullet_item(
        d,
        [
            ("Cosa offriamo:", True, C_NAVY_DARK),
            (
                "Presenza 3D nativa nel gioco (Poli di ricerca, Campus, Grattacieli, Sfide B2B e build per eventi/scuole)",
                False,
                C_NAVY_TEXT,
            ),
        ],
        rx + 12,
        by,
        515,
        bullet_col=C_NAVY_DARK,
        text_col=C_NAVY_TEXT,
        size=24,
    )

    return canvas.convert("RGB")


# ==============================================================================
# PAGE 4: "Obiettivi della Call" (Top Image + Left Yellow Arc + Bottom Blue)
# ==============================================================================
def build_page_4():
    canvas = make_blue_gradient_bg(W, H, c_top=(5, 45, 112), c_bot=(10, 92, 188))
    draw_particle_wave(canvas, seed=77, y_center=0.72)

    top_shot = load_img_cover(os.path.join(SHOTS_DIR, "03_ogr_tech_hub_clean.png"), W, 740, align_x=0.5, align_y=0.45)
    canvas.paste(top_shot, (0, 0))

    y_arc = make_yellow_gradient_img(W, 740)
    mask_l = Image.new("L", (W, 740), 0)
    ImageDraw.Draw(mask_l).ellipse((-520, -140, 165, 680), fill=255)
    ring_l = Image.new("RGBA", (W, 740), (0, 0, 0, 0))
    ImageDraw.Draw(ring_l).ellipse((-520, -140, 192, 705), fill=(250, 204, 21, 115))
    canvas.alpha_composite(ring_l, (0, 0))
    canvas.paste(y_arc, (0, 0), mask_l)

    paste_yellow_orb(canvas, cx=W - 55, cy=H + 65, radius=240, ring_width=18)

    d = ImageDraw.Draw(canvas)
    d.text((96, 785), "Obiettivi della Call", font=get_font(True, 82), fill=C_WHITE)

    lx = 96
    rx = 630
    col_w = 475
    ty = 912

    cy_l = draw_rich_paragraph(
        d,
        [
            ("Ispirare i giovani:", True, C_YELLOW),
            (
                "Stimolare lo spirito d'iniziativa, il problem-solving e le competenze STEM tra studenti e aspiranti founder attraverso un'esperienza pratica e 100% gratuita (Open Access).",
                False,
                C_WHITE,
            ),
        ],
        lx,
        ty,
        col_w,
        size=26,
        line_spacing=11,
    )

    draw_rich_paragraph(
        d,
        [
            ("Cultura d'impresa reale:", True, C_YELLOW),
            (
                "Mostrare il percorso completo: dai primi progetti tecnologici alla gestione di un team, dalla ricerca R&D fino alla sostenibilità economica.",
                False,
                C_WHITE,
            ),
        ],
        lx,
        cy_l + 28,
        col_w,
        size=26,
        line_spacing=11,
    )

    draw_rich_paragraph(
        d,
        [
            ("Integrazione dell'ecosistema:", True, C_YELLOW),
            (
                "Creare un ponte interattivo tra Università, Incubatori, Fondazioni, Enti pubblici e Aziende tecnologiche, permettendo ai giocatori di scoprire e interagire con le realtà che sostengono l'innovazione sul territorio.",
                False,
                C_WHITE,
            ),
        ],
        rx,
        ty,
        col_w,
        size=26,
        line_spacing=11,
    )

    return canvas.convert("RGB")


# ==============================================================================
# PAGE 5: "Chi Può Partecipare & Come Entri nel Gioco"
# ==============================================================================
def build_page_5():
    canvas = make_blue_gradient_bg(W, H, c_top=(4, 30, 78), c_bot=(9, 76, 165))
    draw_particle_wave(canvas, seed=105, y_center=0.82)

    # Large vertical circular window on the right showing the Panoramic Executive Office centered in the window
    paste_circular_window_shot(
        canvas,
        "07_ufficio_panoramico_clean.png",
        cx=1395,
        cy=560,
        radius=760,
        ring_width=34,
        ring_color=(255, 255, 255, 58),
        align_x=0.52,
        align_y=0.5,
    )

    paste_yellow_orb(canvas, cx=-70, cy=H + 40, radius=190, ring_width=16)

    d = ImageDraw.Draw(canvas)
    lx = 88
    col_w = 450

    cy = 88
    cy = draw_rich_paragraph(
        d,
        [
            ("Realtà a cui ci rivolgiamo:", True, C_YELLOW),
            (
                "Università ed Enti di formazione, Fondazioni culturali e bancarie, Incubatori e Poli Tecnologici, Enti pubblici e Camere di Commercio, Big Tech e Cloud Provider, Corporate B2B e PMI innovatrici.",
                False,
                C_WHITE,
            ),
        ],
        lx,
        cy,
        col_w,
        size=25,
        line_spacing=11,
    )

    cy += 34
    cy = draw_rich_paragraph(
        d,
        [
            ("Perché collaborare ora:", True, C_YELLOW),
            (
                "Essendo il gioco in fase di demo iniziale, i partner che entrano oggi sostengono concretamente i tempi di sviluppo e co-progettano la propria presenza 3D fin dalle basi.",
                False,
                C_WHITE,
            ),
        ],
        lx,
        cy,
        col_w,
        size=25,
        line_spacing=11,
    )

    cy += 34
    d.text((lx, cy), "Cosa offriamo nel gioco:", font=get_font(True, 26), fill=C_YELLOW)
    cy += 42

    cy = draw_bullet_item(
        d,
        [
            ("Per Istituzioni, Fondazioni e Atenei:", True, C_WHITE),
            (
                "Campus, Hub o Padiglioni R&D 3D visitabili nel gioco + versione dedicata per Open Day, scuole ed eventi",
                False,
                C_TEXT_LIGHT,
            ),
        ],
        lx + 8,
        cy,
        445,
        bullet_col=C_YELLOW,
        text_col=C_TEXT_LIGHT,
        size=24,
    )
    cy += 18
    draw_bullet_item(
        d,
        [
            ("Per Aziende Tech & Corporate:", True, C_WHITE),
            (
                "Inserimento come Tech Partner o Committente su TO-OS (sfide su Cloud, AI, Cyber, Robotica, FinTech, Aerospazio) e Grattacielo 3D nel Distretto Direzionale",
                False,
                C_TEXT_LIGHT,
            ),
        ],
        lx + 8,
        cy,
        455,
        bullet_col=C_YELLOW,
        text_col=C_TEXT_LIGHT,
        size=24,
    )

    return canvas.convert("RGB")


# ==============================================================================
# PAGE 6: "Impatto Formativo, Accesso 100% Gratuito & Open Day"
# ==============================================================================
def build_page_6():
    canvas = Image.new("RGBA", (W, H), (240, 244, 253, 255))
    draw_particle_wave(canvas, seed=210, color=(255, 255, 255), alpha_max=180, y_center=0.76)

    paste_circular_window_shot(
        canvas,
        "05_piazza_torino_night_clean.png",
        cx=540,
        cy=140,
        radius=910,
        ring_width=32,
        ring_color=(200, 214, 238, 175),
        align_x=0.5,
        align_y=0.45,
    )

    d = ImageDraw.Draw(canvas)
    lx = 96
    rx = 635
    col_w = 475
    ty = 1105

    draw_rich_paragraph(
        d,
        [
            (
                "Il gioco sarà 100% Gratuito (Freeware / Open Access) per tutti gli studenti e i giocatori.",
                True,
                C_NAVY_DARK,
            ),
            (
                "I contributi di co-produzione e le sponsorizzazioni formative permettono di sostenere i tempi di sviluppo mantenendo l'esperienza priva di microtransazioni, pubblicità o barriere economiche.",
                False,
                C_NAVY_TEXT,
            ),
        ],
        lx,
        ty,
        col_w,
        size=25,
        line_spacing=11,
    )

    draw_rich_paragraph(
        d,
        [
            (
                "Oltre alla presenza permanente nel mondo 3D, realizziamo per Enti, Fondazioni e Università partner build personalizzate da utilizzare dal vivo durante Saloni dell'Orientamento, Open Day, laboratori scolastici e progetti didattici.",
                False,
                C_NAVY_TEXT,
            ),
        ],
        rx,
        ty,
        col_w,
        size=25,
        line_spacing=11,
    )

    return canvas.convert("RGB")


# ==============================================================================
# PAGE 7: "Timeline, Chi c'è dietro & Come Collaborare"
# ==============================================================================
def build_page_7():
    canvas = make_blue_gradient_bg(W, H, c_top=(4, 34, 88), c_bot=(9, 78, 168))
    draw_particle_wave(canvas, seed=303, y_center=0.52)

    # Top-right golden orb
    paste_yellow_orb(canvas, cx=W - 45, cy=95, radius=165, ring_width=16)

    # Bottom-right circular window: full panoramic view of the Night Directional District Skyline & Illuminated Towers!
    paste_circular_window_shot(
        canvas,
        "02_citta_direzionale_night_clean.png",
        cx=1145,
        cy=1315,
        radius=545,
        ring_width=28,
        ring_color=(255, 255, 255, 62),
        align_x=0.46,
        align_y=0.38,
    )

    d = ImageDraw.Draw(canvas)

    # Giant Title
    d.text((96, 85), "Timeline e", font=get_font(True, 86), fill=C_WHITE)
    d.text((96, 182), "prossimi passi", font=get_font(True, 86), fill=C_WHITE)

    # Horizontal White Timeline Arrow
    ay = 325
    d.line((96, ay, W - 115, ay), fill=C_WHITE, width=5)
    d.polygon([(W - 115, ay - 14), (W - 88, ay), (W - 115, ay + 14)], fill=C_WHITE)

    t_cols = [
        (
            96,
            "Oggi · Demo Iniziale",
            "Vertical Slice 3D giocabile su PC e apertura della Open Call per Enti e Aziende",
        ),
        (
            455,
            "Fase 2 · Co-Design",
            "Ingresso dei Partner, creazione degli spazi 3D dedicati e sviluppo dei nuovi moduli",
        ),
        (
            815,
            "Fase 3 · Release",
            "Rilascio 100% gratuito (Open Access) e attivazione in scuole, atenei ed eventi",
        ),
    ]
    for tx, t_head, t_body in t_cols:
        d.text((tx, 355), t_head, font=get_font(True, 26), fill=C_YELLOW)
        draw_wrapped(d, t_body, tx, 398, 320, get_font(False, 23), C_WHITE, line_spacing=8)

    # --- NEW SECTION: "Chi c'è dietro il progetto (Autore & Credibilità)" ---
    cy_who = 565
    d.text((96, cy_who), "Chi c'è dietro il progetto:", font=get_font(True, 27), fill=C_YELLOW)
    cy_who = draw_rich_paragraph(
        d,
        [
            ("Mirko Vanzetto (Fondatore Studio299):", True, C_WHITE),
            (
                "Dottore in Informatica e laureando Magistrale in Reti e Sistemi Informatici presso l'Università degli Studi di Torino (UniTo), con esperienza diretta di didattica e divulgazione tecnologica nelle scuole (tra cui il Progetto Diderot).",
                False,
                C_TEXT_LIGHT,
            ),
        ],
        96,
        cy_who + 40,
        595,
        size=23,
        line_spacing=9,
    )

    # "Come avviare una collaborazione:" section on bottom-left
    hy = cy_who + 32
    d.text((96, hy), "Come avviare una collaborazione:", font=get_font(True, 27), fill=C_YELLOW)

    steps = [
        "Scrivici su LinkedIn o via email per richiedere una demo live della build 3D iniziale",
        "Definiamo la formula (Contributo di co-produzione, Sponsorizzazione formativa o Supporto Cloud/Hardware)",
        "Progettiamo lo spazio 3D o il modulo didattico dedicato al tuo Ente o Azienda",
        "Contatti diretti: Mirko Vanzetto · info@studio299.it · studio299.it/startupsimulator",
    ]
    by = hy + 44
    for s in steps:
        by = draw_bullet_item(
            d,
            [(s, False, C_WHITE)],
            104,
            by,
            465,
            bullet_col=C_YELLOW,
            text_col=C_WHITE,
            size=22,
            line_spacing=8,
        )
        by += 15

    # Studio299 badge at bottom-left
    if os.path.exists(LOGO_PATH):
        sz = 54
        logo = Image.open(LOGO_PATH).convert("RGBA").resize((sz, sz), Image.Resampling.LANCZOS)
        mask = Image.new("L", (sz, sz), 0)
        ImageDraw.Draw(mask).ellipse((0, 0, sz - 1, sz - 1), fill=255)
        bg_c = Image.new("RGBA", (sz, sz), (255, 255, 255, 255))
        canvas.paste(bg_c, (96, 1392), mask)
        canvas.paste(logo, (96, 1392), logo)
        d.text((164, 1395), "STUDIO299 · Mirko Vanzetto (Torino)", font=get_font(True, 21), fill=C_YELLOW)
        d.text((164, 1421), "info@studio299.it · studio299.it/startupsimulator", font=get_font(False, 19), fill=C_WHITE)

    return canvas.convert("RGB")


def main():
    os.makedirs(PRESS_DIR, exist_ok=True)
    pages = [
        build_page_1(),
        build_page_2(),
        build_page_3(),
        build_page_4(),
        build_page_5(),
        build_page_6(),
        build_page_7(),
    ]
    out_pdf_1 = os.path.join(PRESS_DIR, "Startup_Simulator_Open_Call_2026_LinkedIn.pdf")
    out_pdf_2 = "/home/antigravity/Startup_Simulator_Open_Call_2026_LinkedIn.pdf"
    pages[0].save(
        out_pdf_1,
        "PDF",
        resolution=150.0,
        save_all=True,
        append_images=pages[1:],
    )
    pages[0].save(
        out_pdf_2,
        "PDF",
        resolution=150.0,
        save_all=True,
        append_images=pages[1:],
    )
    print(f"✔ Generated 7-page 4:5 Portrait LinkedIn Open Call PDF: {out_pdf_1}")


if __name__ == "__main__":
    main()
