"""Play Store phone screenshots, 1080x1920."""
import os
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

D = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(D, 'raw')
OUT = os.path.join(D, 'out')
os.makedirs(OUT, exist_ok=True)
FONTS = '/home/samandar/Desktop/Loyihalarim/prohome-mobile/assets/fonts'

W, H = 1080, 1920


def font(name, size, weight):
    f = ImageFont.truetype(os.path.join(FONTS, name), size)
    f.set_variation_by_name(weight)
    return f


H1 = font('PlusJakartaSans.ttf', 76, 'ExtraBold')
SUB = font('Inter.ttf', 36, 'Medium')
PILL = font('Inter.ttf', 26, 'Bold')
CLOCK = font('Inter.ttf', 30, 'SemiBold')

TOP = (4, 46, 35)
BOTTOM = (11, 166, 120)

SHOTS = [
    ('01_home', 'BOSH SAHIFA', "Uy-joy, usta va ish —\nbitta ilovada",
     'Kvartira, hovli-uy, ijara va yangi binolar'),
    ('02_map', 'XARITA', "Har bir viloyat\nbo‘yicha e’lonlar",
     'Hududni tanlang — e’lonlar soni darhol ko‘rinadi'),
    ('06_newbuilds', 'YANGI BINOLAR', "Yangi binolar —\nreja va narx bilan",
     'Quruvchilardan to‘g‘ridan-to‘g‘ri kvartiralar'),
    ('07_room', 'XONADON', "Har bir xonadon\nhaqida to‘liq ma’lumot",
     'Maydon, qavat, narx va topshirilish sanasi'),
    ('08_filter', 'QIDIRUV', "Keraklisini\ntez toping",
     'Bitim turi, hudud, xonalar va narx bo‘yicha filtr'),
    ('09_masters', 'USTALAR', "Ishonchli ustalar\nyoningizda",
     'Santexnik, elektrik, duradgor va boshqalar'),
    ('03_catalog', 'KATALOG', "Barcha xizmatlar\nbir joyda",
     'Ko‘chmas mulk, ustalar, ish e’lonlari va blog'),
]

SHOTS_RU = [
    ('01_home', 'ГЛАВНАЯ', "Жильё, мастера, работа\nв одном приложении",
     'Квартиры, дома, аренда и новостройки'),
    ('02_map', 'КАРТА', "Объявления\nпо каждой области",
     'Выберите регион — сразу видно число объявлений'),
    ('06_newbuilds', 'НОВОСТРОЙКИ', "Новостройки —\nс планировкой и ценой",
     'Квартиры напрямую от застройщиков'),
    ('07_room', 'КВАРТИРА', "Всё о каждой\nквартире",
     'Площадь, этаж, цена и срок сдачи'),
    ('08_filter', 'ПОИСК', "Найдите нужное\nбыстро",
     'Фильтр по сделке, району, комнатам и цене'),
    ('09_masters', 'МАСТЕРА', "Надёжные мастера\nрядом с вами",
     'Сантехники, электрики, плотники и другие'),
    ('03_catalog', 'КАТАЛОГ', "Все услуги\nв одном месте",
     'Недвижимость, мастера, вакансии и блог'),
]
LANG = os.environ.get('LANG_SHOTS', 'uz')
if LANG == 'ru':
    SHOTS = SHOTS_RU
    RAW = os.path.join(D, 'raw_ru')
    OUT = os.path.join(D, 'out_ru')
    os.makedirs(OUT, exist_ok=True)
    # Plus Jakarta Sans has no Cyrillic.
    H1 = font('Inter.ttf', 72, 'ExtraBold')


def background():
    bg = Image.new('RGB', (W, H))
    px = bg.load()
    for y in range(H):
        t = y / (H - 1)
        c = tuple(int(TOP[i] + (BOTTOM[i] - TOP[i]) * t) for i in range(3))
        for x in range(W):
            px[x, y] = c
    glow = Image.new('L', (W, H), 0)
    g = ImageDraw.Draw(glow)
    g.ellipse((-300, 900, 700, 1900), fill=90)
    g.ellipse((600, -250, 1400, 550), fill=60)
    glow = glow.filter(ImageFilter.GaussianBlur(160))
    light = Image.new('RGB', (W, H), (60, 220, 160))
    return Image.composite(light, bg, glow)


def screen(name):
    im = Image.open(os.path.join(RAW, name + '.png')).convert('RGB')
    sw, sh = im.size  # 1080x2400
    status = 140
    nav = 66
    body = im.crop((0, status, sw, sh - nav))
    # Clean status bar (the app does not draw behind it).
    top_color = body.getpixel((sw // 2, 6))
    bar = Image.new('RGB', (sw, status), top_color)
    d = ImageDraw.Draw(bar)
    d.text((70, status // 2), '9:41', font=CLOCK, fill=(20, 20, 20), anchor='lm')
    x = sw - 70
    d.rounded_rectangle((x - 50, 55, x, 83), 6, outline=(20, 20, 20), width=3)
    d.rectangle((x - 46, 59, x - 4, 79), fill=(20, 20, 20))
    d.rectangle((x + 2, 63, x + 6, 75), fill=(20, 20, 20))
    for i in range(4):
        h = 8 + i * 6
        d.rectangle((x - 110 + i * 11, 83 - h, x - 103 + i * 11, 83), fill=(20, 20, 20))
    out = Image.new('RGB', (sw, sh - nav))
    out.paste(bar, (0, 0))
    out.paste(body, (0, status))
    return out


def phone(scr, width):
    bezel = 22
    r_out = 92
    sw = width - 2 * bezel
    sh = int(scr.height * sw / scr.width)
    scr = scr.resize((sw, sh), Image.LANCZOS)
    ph = Image.new('RGBA', (width, sh + 2 * bezel), (0, 0, 0, 0))
    d = ImageDraw.Draw(ph)
    d.rounded_rectangle((0, 0, width - 1, sh + 2 * bezel - 1), r_out, fill=(17, 20, 19, 255))
    d.rounded_rectangle((3, 3, width - 4, sh + 2 * bezel - 4), r_out - 3,
                        outline=(70, 78, 75, 255), width=2)
    mask = Image.new('L', (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, sw - 1, sh - 1), r_out - bezel, fill=255)
    ph.paste(scr, (bezel, bezel), mask)
    cx = width // 2
    d.ellipse((cx - 15, bezel + 22, cx + 15, bezel + 52), fill=(10, 10, 10, 255))
    return ph


def compose(name, label, title, sub):
    img = background().convert('RGBA')
    d = ImageDraw.Draw(img)
    # pill
    pw = int(d.textlength(label, font=PILL)) + 56
    px0 = (W - pw) // 2
    ov = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ImageDraw.Draw(ov).rounded_rectangle((px0, 92, px0 + pw, 92 + 54), 27,
                                         fill=(255, 255, 255, 34),
                                         outline=(255, 255, 255, 110), width=2)
    img = Image.alpha_composite(img, ov)
    d = ImageDraw.Draw(img)
    d.text((W // 2, 92 + 28), label, font=PILL, fill=(255, 255, 255), anchor='mm')
    # headline
    d.multiline_text((W // 2, 180), title, font=H1, fill=(255, 255, 255),
                     anchor='ma', align='center', spacing=10)
    lines = title.count('\n') + 1
    ty = 180 + lines * 92 + 22
    d.text((W // 2, ty), sub, font=SUB, fill=(214, 245, 232), anchor='ma')
    # phone with shadow, bleeding off the bottom
    ph = phone(screen(name), 800)
    top = ty + 96
    shadow = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        ((W - 800) // 2 + 10, top + 40, (W + 800) // 2 - 10, top + ph.height + 40), 92,
        fill=(0, 30, 20, 150))
    shadow = shadow.filter(ImageFilter.GaussianBlur(40))
    img = Image.alpha_composite(img, shadow)
    img.alpha_composite(ph, ((W - 800) // 2, top))
    path = os.path.join(OUT, f'{SHOTS.index((name, label, title, sub)) + 1:02d}_{name[3:]}.png')
    img.convert('RGB').save(path, optimize=True)
    return path


if __name__ == '__main__':
    only = sys.argv[1:]
    for s in SHOTS:
        if not only or s[0] in only:
            print(compose(*s))
