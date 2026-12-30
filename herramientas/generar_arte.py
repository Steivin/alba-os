#!/usr/bin/env python3
"""Genera iconos, fondos y logos de Alba. Requiere rsvg-convert.
Uso: python3 herramientas/generar_arte.py"""
import json, os, subprocess
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'config', 'includes.chroot')
S = os.path.join(R, 'usr/share')

def escribe(ruta, texto):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    with open(ruta, 'w', encoding='utf-8') as f:
        f.write(texto)

# ---------------------------------------------------------------- iconos
def mezcla(a, b, t):
    A = [int(a[i:i+2], 16) for i in (1, 3, 5)]; B = [int(b[i:i+2], 16) for i in (1, 3, 5)]
    return '#%02x%02x%02x' % tuple(round(x + (y - x) * t) for x, y in zip(A, B))

def vidrio(trazo, color, tinta='#ffffff', grosor=1.7):
    """Icono de 64 px: cuerpo de color, reflejo, borde de luz y simbolo."""
    c1, c2, c3 = mezcla(color, '#ffffff', .22), color, mezcla(color, '#ffffff', .34)
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
<defs>
<linearGradient id="c" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{c1}"/><stop offset=".45" stop-color="{c2}"/><stop offset=".72" stop-color="{c2}"/><stop offset="1" stop-color="{c3}"/></linearGradient>
<radialGradient id="r" gradientUnits="userSpaceOnUse" cx="17" cy="2" r="40"><stop offset="0" stop-color="#fff" stop-opacity=".62"/><stop offset=".62" stop-color="#fff" stop-opacity=".08"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
<linearGradient id="b" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".95"/><stop offset=".45" stop-color="#fff" stop-opacity=".18"/><stop offset=".7" stop-color="#fff" stop-opacity=".12"/><stop offset="1" stop-color="#fff" stop-opacity=".65"/></linearGradient>
</defs>
<rect x="4" y="5.6" width="56" height="56" rx="15.5" fill="#081c22" fill-opacity=".10"/>
<rect x="4.4" y="4.8" width="55.200" height="55.600" rx="15.200" fill="#081c22" fill-opacity=".14"/>
<rect x="4" y="3" width="56" height="56" rx="15.200" fill="url(#c)" fill-opacity=".95"/>
<rect x="4" y="3" width="56" height="56" rx="15.200" fill="url(#r)"/>
<rect x="4.700" y="3.700" width="54.600" height="54.600" rx="14.500" fill="none" stroke="url(#b)" stroke-width="1.400"/>
<g transform="translate(16.400 15.400) scale(1.300)" fill="none" stroke-width="{grosor}" stroke-linecap="round" stroke-linejoin="round">
<path d="{trazo}" stroke="#081c22" stroke-opacity=".28" transform="translate(0 .8)"/>
<path d="{trazo}" stroke="{tinta}"/>
</g>
</svg>
'''
OSC, CAFE = '#3a2a12', '#5c1f12'
T = {
 'carpeta': 'M3 7a2 2 0 0 1 2-2h4l2 2.500h8a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z',
 'brujula': 'M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M15.500 8.500l-2 5l-5 2l2-5z',
 'terminal': 'M5 7l5 5l-5 5M13 17h6',
 'musica': 'M9 18V6l10-2v12M9 18a2.500 2.500 0 1 1-5 0a2.500 2.500 0 0 1 5 0M19 16a2.500 2.500 0 1 1-5 0a2.500 2.500 0 0 1 5 0',
 'bolsa': 'M5 9h14l-1 11H6zM8.500 9V7a3.500 3.500 0 0 1 7 0v2',
 'ajustes': 'M4 7h9M19 7h1M4 17h1M11 17h9M16 4.500v5M8 14.500v5',
 'nota': 'M6 3h9l4 4v14H6zM9 11h7M9 15h5',
 'calc': 'M7 3h10a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM8.500 7.500h7M8.500 12h.01M12 12h.01M15.500 12h.01M8.500 16h.01M12 16h.01M15.500 16h.01',
 'foto': 'M4 5h16v14H4zM4 16l5-5l4 4l3-3l4 4M15.500 9h.01',
 'cuadricula': 'M5 5h4v4H5zM15 5h4v4h-4zM5 15h4v4H5zM15 15h4v4h-4z',
 'papelera': 'M5 7h14M9 7V4h6v3M7 7l1 13h8l1-13M10.500 11v5M13.500 11v5',
 'captura': 'M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3M12 9a3 3 0 1 0 0 6a3 3 0 0 0 0-6',
 'pagina': 'M6 3h9l4 4v14H6zM9 12h7M9 16h7M9 8h3',
 'instalar': 'M12 4v10M8 10.500l4 4l4-4M5 19h14',
 'pulso': 'M3 12h4l3-7l4 14l3-7h4',
 'alba': 'M5 15a7 7 0 0 1 14 0M2.500 19h19',
}
APPS = [
 ('carpeta', '#0f7f8e', '#ffffff', ['org.kde.dolphin', 'system-file-manager']),
 ('brujula', '#2468e0', '#ffffff', ['firefox-esr', 'internet-web-browser', 'web-browser']),
 ('terminal', '#14242b', '#ffffff', ['utilities-terminal', 'org.kde.konsole']),
 ('musica', '#d63f26', '#ffffff', ['elisa', 'org.kde.elisa']),
 ('bolsa', '#f3a640', OSC, ['plasmadiscover', 'org.kde.discover']),
 ('ajustes', '#5f6e76', '#ffffff', ['systemsettings', 'preferences-system']),
 ('nota', '#f5d350', OSC, ['kwrite', 'org.kde.kwrite', 'accessories-text-editor', 'kate']),
 ('calc', '#3d4f9f', '#ffffff', ['accessories-calculator', 'org.kde.kcalc', 'kcalc']),
 ('foto', '#9a46a3', '#ffffff', ['gwenview', 'org.kde.gwenview']),
 ('captura', '#f58f70', CAFE, ['spectacle', 'org.kde.spectacle']),
 ('pagina', '#b8472f', '#ffffff', ['okular', 'org.kde.okular']),
 ('instalar', '#1f8a58', '#ffffff', ['calamares', 'install-debian']),
 ('pulso', '#1f8a58', '#ffffff', ['org.kde.plasma-systemmonitor', 'utilities-system-monitor']),
 ('cuadricula', '#8fb0b5', '#12343a', ['alba-apps']),
]
IC = f'{S}/icons/Alba'
for t, color, tinta, nombres in APPS:
    escribe(f'{IC}/scalable/apps/{nombres[0]}.svg', vidrio(T[t], color, tinta))
    for n in nombres[1:]:
        p = f'{IC}/scalable/apps/{n}.svg'
        if os.path.lexists(p): os.remove(p)
        os.symlink(nombres[0] + '.svg', p)
for n in ('user-trash', 'user-trash-full'):
    escribe(f'{IC}/scalable/places/{n}.svg', vidrio(T['papelera'], '#8fb0b5', '#12343a'))

CARP = {'folder': '', 'folder-documents': T['nota'], 'folder-download': T['instalar'], 'folder-pictures': T['foto'], 'folder-music': T['musica'],
        'folder-videos': 'M5 6h14v12H5zM10.500 9.500l4 2.500l-4 2.500z', 'folder-publicshare': 'M9 11a3 3 0 1 0 0-6a3 3 0 0 0 0 6M3.500 19a5.500 5.500 0 0 1 11 0M16 6a3 3 0 0 1 0 5M17 14a5 5 0 0 1 3.500 5',
        'folder-templates': T['cuadricula'], 'user-home': 'M4 11l8-7l8 7M6 9.500V20h12V9.500', 'user-desktop': 'M4 5h16v11H4zM9 20h6M12 16v4'}
for n, t in CARP.items():
    simbolo = f'<g transform="translate(22 27) scale(.84)" fill="none" stroke="#1d4d55" stroke-opacity=".8" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="{t}"/></g>' if t else ''
    escribe(f'{IC}/scalable/places/{n}.svg', f'''<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
<defs><linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7fb0b7"/><stop offset="1" stop-color="#5d959d"/></linearGradient>
<linearGradient id="f" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#cfe5e7"/><stop offset="1" stop-color="#9cc5ca"/></linearGradient></defs>
<path d="M5 17a7 7 0 0 1 7-7h12.500c2.500 0 4.200.8 5.800 2.400l3.600 3.600H52a7 7 0 0 1 7 7v27H5z" fill="url(#a)"/>
<rect x="5" y="22" width="54" height="33" rx="7" fill="url(#f)"/>
<rect x="5.700" y="22.700" width="52.600" height="31.600" rx="6.300" fill="none" stroke="#fff" stroke-opacity=".6" stroke-width="1.200"/>{simbolo}
</svg>
''')
for a, b in {'folder-home': 'user-home', 'folder-downloads': 'folder-download', 'folder-video': 'folder-videos', 'folder-image': 'folder-pictures', 'folder-sound': 'folder-music', 'inode-directory': 'folder'}.items():
    p = f'{IC}/scalable/places/{a}.svg'
    if os.path.lexists(p): os.remove(p)
    os.symlink(b + '.svg', p)

def logo(color):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24"><path d="{T["alba"]}" fill="none" stroke="{color}" stroke-width="2.200" stroke-linecap="round"/></svg>\n'
# El panel tine este icono segun el tema claro u oscuro
def simbolico(nombre, trazo, grosor):
    escribe(f'{IC}/scalable/apps/{nombre}.svg', '<svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24"><defs><style type="text/css" id="current-color-scheme">.ColorScheme-Text{color:#1b2a30;}</style></defs><path class="ColorScheme-Text" d="' + trazo + f'" fill="none" stroke="currentColor" stroke-width="{grosor}" stroke-linecap="round" stroke-linejoin="round"/></svg>\n')
simbolico('alba-lupa-symbolic', 'M11 4a7 7 0 1 0 0 14a7 7 0 0 0 0-14M16.200 16.200L21 21', 2)
simbolico('alba-controles-symbolic', 'M4 8h9M19 8h1M4 16h1M11 16h9M16 5.500v5M8 13.500v5', 2)
escribe(f'{IC}/scalable/apps/alba-symbolic.svg', '<svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24"><defs><style type="text/css" id="current-color-scheme">.ColorScheme-Text{color:#1b2a30;}</style></defs><path class="ColorScheme-Text" d="' + T['alba'] + '" fill="none" stroke="currentColor" stroke-width="2.200" stroke-linecap="round"/></svg>\n')

def indice(nombre, hereda):
    return f'''[Icon Theme]
Name={nombre}
Comment=Iconos de vidrio de Alba
Inherits={hereda},hicolor
Directories=scalable/apps,scalable/places
FollowsColorScheme=true

[scalable/apps]
Context=Applications
Size=64
MinSize=8
MaxSize=512
Type=Scalable

[scalable/places]
Context=Places
Size=64
MinSize=8
MaxSize=512
Type=Scalable
'''
escribe(f'{IC}/index.theme', indice('Alba', 'breeze'))
osc = f'{S}/icons/Alba-Oscuro'
escribe(f'{osc}/index.theme', indice('Alba Oscuro', 'breeze-dark'))
if not os.path.lexists(f'{osc}/scalable'): os.symlink('../Alba/scalable', f'{osc}/scalable')

# ---------------------------------------------------------------- fondos
def fondo(o):
    c = dict(s1='#0c1a24', s2='#3a5563', sol='#dfe9ea', m=['#30495a', '#213a47', '#152a33', '#0b191e']) if o else dict(s1='#a9cbd6', s2='#f6d8c4', sol='#fff1e2', m=['#a5c0c4', '#719ba1', '#3f727a', '#1d4d55'])
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 900" preserveAspectRatio="xMidYMax slice">
<defs><linearGradient id="s" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{c['s1']}"/><stop offset=".72" stop-color="{c['s2']}"/></linearGradient></defs>
<rect width="1440" height="900" fill="url(#s)"/><circle cx="1130" cy="430" r="112" fill="{c['sol']}"/>
<path d="M0 560 C120 500 210 440 330 470 S520 560 640 500 S830 400 960 470 S1210 590 1440 480 V900 H0Z" fill="{c['m'][0]}"/>
<path d="M0 640 C150 590 260 560 400 610 S640 690 790 610 S1040 520 1180 590 S1360 650 1440 610 V900 H0Z" fill="{c['m'][1]}"/>
<path d="M0 700 C180 730 300 650 470 690 S780 780 950 710 S1270 660 1440 720 V900 H0Z" fill="{c['m'][2]}"/>
<path d="M0 800 C200 750 380 780 560 810 S960 840 1130 790 S1350 780 1440 800 V900 H0Z" fill="{c['m'][3]}"/></svg>'''
W = f'{S}/wallpapers/Alba'
def png(svg, salida, w, h):
    os.makedirs(os.path.dirname(salida), exist_ok=True)
    subprocess.run(['rsvg-convert', '-w', str(w), '-h', str(h), '-o', salida], input=svg.encode(), check=True)
for o, d in ((0, 'images'), (1, 'images_dark')):
    for w, h in ((1366, 768), (1600, 900), (1920, 1080), (1920, 1200), (2560, 1440), (3840, 2160)):
        s = fondo(o)
        # recorta el lienzo a la proporcion pedida, sin deformar las montanas
        alto = 1440 * h / w
        s = s.replace('viewBox="0 0 1440 900"', f'viewBox="0 {900 - alto:g} 1440 {alto:g}"') if alto <= 900 else s
        png(s, f'{W}/contents/{d}/{w}x{h}.png', w, h)
escribe(f'{W}/metadata.json', json.dumps({'KPlugin': {'Id': 'Alba', 'Name': 'Alba', 'License': 'CC0-1.0', 'Authors': [{'Name': 'Alba'}]}}, indent=2) + '\n')
png(fondo(0).replace('cx="1130" cy="430" r="112"', 'cx="720" cy="430" r="150"').replace('viewBox="0 0 1440 900"', 'viewBox="0 90 1440 810"'), f'{S}/sddm/themes/alba/fondo.png', 1920, 1080)
png(logo('#ffffff'), f'{S}/plymouth/themes/alba/logo.png', 120, 120)
png('<svg xmlns="http://www.w3.org/2000/svg" width="160" height="4"><rect width="160" height="4" rx="2" fill="#fff"/></svg>', f'{S}/plymouth/themes/alba/barra.png', 160, 4)
escribe(f'{S}/sddm/themes/alba/logo.svg', logo('#ffffff'))
print('Arte generado')

# ---------------------------------------------------------------- panel y dock
def panel(r, opacidad, brillo):
    """Marco de 9 piezas con esquinas redondas; sigue el color del tema."""
    o, m, f = 40, 12, 40 + r + 12  # origen, largo de los lados, inicio de la cara opuesta
    fig = lambda d, a=opacidad: f'<path class="ColorScheme-Background" d="{d}" fill="currentColor" fill-opacity="{a}"/>'
    luz = lambda d, a: f'<path d="{d}" fill="#fff" fill-opacity="{a}"/>'
    k = r - 1.2
    esq = {
        'topleft': (0, f'M0 {r}A{r} {r} 0 0 1 {r} 0V{r}Z', f'M0 {r}A{r} {r} 0 0 1 {r} 0V1.2A{k} {k} 0 0 0 1.2 {r}Z', o, o),
        'topright': (90, None, None, f, o), 'bottomright': (180, None, None, f, f), 'bottomleft': (270, None, None, o, f)}
    piezas, base, aro = [], esq['topleft'][1], esq['topleft'][2]
    for n, (g, _, _, x, y) in esq.items():
        t = f'translate({x} {y}) rotate({g} {r/2:g} {r/2:g})'
        piezas.append(f'<g id="{n}"><g transform="{t}">{fig(base)}{luz(aro, brillo if g < 180 else brillo * .4)}</g></g>')
        piezas.append(f'<g id="mask-{n}"><g transform="translate(200 0) {t}">{fig(base, 1)}</g></g>')
    lados = {'top': (o + r, o, m, r, (o + r, o, m, 1.2), 1), 'bottom': (o + r, f, m, r, (o + r, f + r - 1.2, m, 1.2), .4),
             'left': (o, o + r, r, m, (o, o + r, 1.2, m), .7), 'right': (f, o + r, r, m, (f + r - 1.2, o + r, 1.2, m), .7), 'center': (o + r, o + r, m, m, None, 0)}
    rec = lambda x, y, w, h: f'M{x:g} {y:g}h{w:g}v{h:g}h{-w:g}z'
    for n, (x, y, w, h, l, a) in lados.items():
        piezas.append(f'<g id="{n}">{fig(rec(x, y, w, h))}{luz(rec(*l), brillo * a) if l else ""}</g>')
        piezas.append(f'<g id="mask-{n}">{fig(rec(x + 200, y, w, h), 1)}</g>')
    for pre, v in (('', 4), ('thick-', 7)):
        for i, n in enumerate(('top', 'bottom', 'left', 'right')):
            piezas.append(f'<rect id="{pre}hint-{n}-margin" x="{i * 20}" y="{0 if pre else 12}" width="{v}" height="{v}" fill="#f0f"/>')
    piezas.append(f'<g id="thick-center">{fig(rec(120, 0, 8, 8))}</g>')
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="420" height="200" viewBox="0 0 420 200"><defs><style type="text/css" id="current-color-scheme">'
            '.ColorScheme-Background{color:#eef3f3;}</style></defs>' + '\n'.join(piezas) + '</svg>\n')
P = f'{S}/plasma/desktoptheme/alba'
for d, a in (('widgets', .6), ('translucent/widgets', .6), ('solid/widgets', .6), ('opaque/widgets', 1)):
    escribe(f'{P}/{d}/panel-background.svg', panel(16, a, .5))
escribe(f'{P}/metadata.json', json.dumps({'KPlugin': {'Id': 'alba', 'Name': 'Alba', 'Description': 'Panel y dock de Alba', 'License': 'GPL-3.0-or-later', 'Version': '0.1', 'Authors': [{'Name': 'Alba'}]}, 'X-Plasma-API': '5.0'}, indent=2) + '\n')
escribe(f'{P}/plasmarc', '[ContrastEffect]\nenabled=true\ncontrast=0.3\nintensity=1.05\nsaturation=1.6\n\n[AdaptiveTransparency]\nenabled=true\n\n[Settings]\nFallbackTheme=default\n')

def tareas():
    # Marcos redondeados y discretos para las apps abiertas
    r, m, piezas = 10, 10, []
    for j, (n, clase, a) in enumerate((('normal', 'Text', .07), ('hover', 'Text', .13), ('focus', 'Highlight', .30), ('minimized', 'Text', .04), ('attention', 'Highlight', .55), ('progress', 'Highlight', .4))):
        x, y = 20 + j * 60, 20
        q = lambda d: f'<path class="ColorScheme-{clase}" d="{d}" fill="currentColor" fill-opacity="{a}"/>'
        X, Y = x + r + m, y + r + m
        for k, d in {'topleft': f'M{x} {y+r}A{r} {r} 0 0 1 {x+r} {y}V{y+r}Z', 'topright': f'M{X} {y}A{r} {r} 0 0 1 {X+r} {y+r}H{X}Z', 'bottomright': f'M{X+r} {Y}A{r} {r} 0 0 1 {X} {Y+r}V{Y}Z', 'bottomleft': f'M{x+r} {Y+r}A{r} {r} 0 0 1 {x} {Y}H{x+r}Z',
                     'top': f'M{x+r} {y}h{m}v{r}h-{m}z', 'bottom': f'M{x+r} {Y}h{m}v{r}h-{m}z', 'left': f'M{x} {y+r}h{r}v{m}h-{r}z', 'right': f'M{X} {y+r}h{r}v{m}h-{r}z', 'center': f'M{x+r} {y+r}h{m}v{m}h-{m}z'}.items():
            piezas.append(f'<g id="{n}-{k}">{q(d)}</g>')
        for i, k in enumerate(('top', 'bottom', 'left', 'right')):
            piezas.append(f'<rect id="{n}-hint-{k}-margin" x="{x + i * 8}" y="70" width="4" height="4" fill="#f0f"/>')
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="400" height="100" viewBox="0 0 400 100"><defs><style type="text/css" id="current-color-scheme">.ColorScheme-Text{color:#1b2a30;}.ColorScheme-Highlight{color:#1f6f78;}</style></defs>' + ''.join(piezas) + '</svg>\n')
escribe(f'{P}/widgets/tasks.svg', tareas())
print('Panel generado')

# ---------------------------------------------------------------- marcos de ventana
def ventana(cab, borde, sombra):
    """Marco Aurorae: cabecera lisa, esquinas redondas y sombra suave."""
    P_, r = 36, 13
    c, m = P_ + r, 20
    X = c + m                        # donde empiezan las esquinas opuestas
    T_ = X + c                       # tamano total
    par = [(0, sombra), (.25, sombra * .55), (.5, sombra * .24), (.75, sombra * .07), (1, 0)]
    lin = ''.join(f'<stop offset="{o}" stop-color="#081c22" stop-opacity="{a:.3f}"/>' for o, a in par)
    k = r / c
    rad = f'<stop offset="0" stop-color="#081c22" stop-opacity="{sombra}"/>' + ''.join(f'<stop offset="{k + (1 - k) * o:.4f}" stop-color="#081c22" stop-opacity="{a:.3f}"/>' for o, a in par)
    def g(i, x1, y1, x2, y2): return f'<linearGradient id="{i}" gradientUnits="userSpaceOnUse" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{lin}</linearGradient>'
    def q(i, cx, cy): return f'<radialGradient id="{i}" gradientUnits="userSpaceOnUse" cx="{cx}" cy="{cy}" r="{c}">{rad}</radialGradient>'
    defs = g('st', 0, P_, 0, 0) + g('sb', 0, T_ - P_, 0, T_) + g('sl', P_, 0, 0, 0) + g('sr', T_ - P_, 0, T_, 0) + q('tl', c, c) + q('tr', X, c) + q('bl', c, X) + q('br', X, X)
    R1 = lambda x, y, w, h, f: f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{f}"/>'
    f, d = T_ - P_, P_
    B = f'fill="{borde[0]}" fill-opacity="{borde[1]}"'
    pz = {
     'topleft': R1(0, 0, c, c, 'url(#tl)') + f'<path d="M{d} {c}A{r} {r} 0 0 1 {c} {d}V{c}Z" fill="{cab}"/><path d="M{d-1} {c}A{r+1} {r+1} 0 0 1 {c} {d-1}V{d}A{r} {r} 0 0 0 {d} {c}Z" {B}/>',
     'topright': R1(X, 0, c, c, 'url(#tr)') + f'<path d="M{X} {d}A{r} {r} 0 0 1 {f} {c}H{X}Z" fill="{cab}"/><path d="M{X} {d-1}A{r+1} {r+1} 0 0 1 {f+1} {c}H{f}A{r} {r} 0 0 0 {X} {d}Z" {B}/>',
     'bottomleft': R1(0, X, c, c, 'url(#bl)') + f'<path d="M{d} {X}H{c}V{f}H{d}Z" fill="{cab}"/><path d="M{d-1} {X}H{d}V{f}H{c}V{f+1}H{d-1}Z" {B}/>',
     'bottomright': R1(X, X, c, c, 'url(#br)') + f'<path d="M{X} {X}H{f}V{f}H{X}Z" fill="{cab}"/><path d="M{f} {X}h1V{f+1}H{X}v-1H{f}Z" {B}/>',
     'top': R1(c, 0, m, P_, 'url(#st)') + R1(c, d, m, r, cab) + f'<rect x="{c}" y="{d-1}" width="{m}" height="1" {B}/>',
     'bottom': R1(c, f, m, P_, 'url(#sb)') + R1(c, X, m, r, cab) + f'<rect x="{c}" y="{f}" width="{m}" height="1" {B}/>',
     'left': R1(0, c, P_, m, 'url(#sl)') + R1(d, c, r, m, cab) + f'<rect x="{d-1}" y="{c}" width="1" height="{m}" {B}/>',
     'right': R1(f, c, P_, m, 'url(#sr)') + R1(X, c, r, m, cab) + f'<rect x="{f}" y="{c}" width="1" height="{m}" {B}/>',
     'center': R1(c, c, m, m, cab)}
    todo = ''.join(f'<g id="decoration-{n}">{v}</g>' for n, v in pz.items())
    todo += f'<rect id="decoration-maximized-center" x="{T_+20}" y="0" width="20" height="20" fill="{cab}"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{T_+60}" height="{T_}" viewBox="0 0 {T_+60} {T_}"><defs>{defs}</defs>{todo}</svg>\n'

def boton(color, signo, tinta, inactivo):
    """Circulo de 14 px; el signo aparece al pasar el cursor."""
    def e(i, x, relleno, con, a=1):
        s_ = f'<path d="{signo}" transform="translate({x+4} 4)" fill="none" stroke="{tinta}" stroke-width="1.600" stroke-linecap="round"/>' if con else ''
        return f'<g id="{i}-center"><rect x="{x}" y="0" width="20" height="20" fill="#000" fill-opacity="0"/><circle cx="{x+10}" cy="10" r="7" fill="{relleno}" fill-opacity="{a}"/>{s_}</g>'
    p = [e('active', 0, color, 0), e('hover', 30, color, 1), e('pressed', 60, mezcla(color, '#000000', .2), 1), e('inactive', 90, inactivo, 0), e('hover-inactive', 120, color, 1), e('deactivated', 150, inactivo, 0, .5)]
    return '<svg xmlns="http://www.w3.org/2000/svg" width="180" height="20" viewBox="0 0 180 20">' + ''.join(p) + '</svg>\n'

CERRAR, MIN, MAX, REST = 'M3.200 3.200l5.600 5.600M8.800 3.200l-5.600 5.600', 'M2.600 6h6.800', 'M6 2.600v6.800M2.600 6h6.800', 'M3.500 3.500l5 5M8.500 5.200v3.300h-3.300'
for nombre, cab, borde, sombra, tx, tin, ina in (('AlbaClaro', '#f4f8f8', ('#081c22', .13), .34, '27,42,48', '82,99,106', '#c9d5d7'), ('AlbaOscuro', '#152024', ('#ffffff', .13), .6, '234,241,242', '163,181,186', '#3a4a50')):
    A = f'{S}/aurorae/themes/{nombre}'
    escribe(f'{A}/decoration.svg', ventana(cab, borde, sombra))
    osc_ = nombre == 'AlbaOscuro'
    for n, col, sig, ti in (('close', '#3f97a2' if osc_ else '#1f6f78', CERRAR, '#ffffff'), ('minimize', '#5f959d' if osc_ else '#8fb9bf', MIN, '#10262b'), ('maximize', '#7fb0b7' if osc_ else '#b4d2d5', MAX, '#10262b'), ('restore', '#7fb0b7' if osc_ else '#b4d2d5', REST, '#10262b')):
        escribe(f'{A}/{n}.svg', boton(col, sig, ti, ina))
    escribe(f'{A}/{nombre}rc', f'[General]\nActiveTextColor={tx},255\nInactiveTextColor={tin},255\nTitleAlignment=Center\nTitleVerticalAlignment=Center\nAnimation=120\nShadow=true\nHaloActive=false\nUseTextShadow=false\n\n[Layout]\nBorderLeft=0\nBorderRight=0\nBorderBottom=0\nButtonWidth=20\nButtonHeight=20\nButtonSpacing=4\nButtonMarginTop=2\nExplicitButtonSpacer=8\nPaddingTop=36\nPaddingBottom=36\nPaddingLeft=36\nPaddingRight=36\nTitleBorderLeft=8\nTitleBorderRight=8\nTitleEdgeTop=6\nTitleEdgeBottom=4\nTitleEdgeLeft=12\nTitleEdgeRight=88\nTitleEdgeTopMaximized=5\nTitleEdgeBottomMaximized=3\nTitleEdgeLeftMaximized=12\nTitleEdgeRightMaximized=88\nTitleHeight=24\n')
    escribe(f'{A}/metadata.json', json.dumps({'KPlugin': {'Id': nombre, 'Name': nombre.replace('Alba', 'Alba '), 'License': 'GPL-3.0-or-later', 'Version': '0.2', 'Authors': [{'Name': 'Alba'}]}}, indent=2) + '\n')
    escribe(f'{A}/metadata.desktop', f'[Desktop Entry]\nName={nombre}\nX-KDE-PluginInfo-Name={nombre}\nX-KDE-PluginInfo-Version=0.2\nX-KDE-PluginInfo-License=GPL-3.0-or-later\n')
print('Ventanas generadas')
