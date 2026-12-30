#!/usr/bin/env python3
"""Genera los esquemas de color y los valores por defecto de KDE."""
import os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'config', 'includes.chroot')
rgb = lambda h: ','.join(str(int(h[i:i+2], 16)) for i in (1, 3, 5))
def esquema(nombre, tinta, suave, ventana, lateral, boton, cabecera, acento, enlace):
    def g(n, bg, alt, fg=tinta, sua=suave):
        return f'''[Colors:{n}]
BackgroundAlternate={rgb(alt)}
BackgroundNormal={rgb(bg)}
DecorationFocus={rgb(acento)}
DecorationHover={rgb(acento)}
ForegroundActive={rgb(enlace)}
ForegroundInactive={rgb(sua)}
ForegroundLink={rgb(enlace)}
ForegroundNegative=200,60,50
ForegroundNeutral=190,115,20
ForegroundNormal={rgb(fg)}
ForegroundPositive=40,140,85
ForegroundVisited={rgb(enlace)}

'''
    return (g('View', ventana, lateral) + g('Window', lateral, ventana) + g('Button', boton, lateral) + g('Tooltip', ventana, lateral)
            + g('Complementary', '#172327', '#111b1e', '#eaf1f2', '#a3b5ba') + g('Header', cabecera, lateral) + g('Header][Inactive', lateral, cabecera)
            + g('Selection', '#1f6f78', '#17565d', '#ffffff', '#d6e6e8') + f'''[ColorEffects:Disabled]
Color={rgb(suave)}
ColorAmount=0
ColorEffect=0
ContrastAmount=0.65
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=2

[ColorEffects:Inactive]
ChangeSelectionColor=true
Color={rgb(suave)}
ColorAmount=0.025
ColorEffect=2
ContrastAmount=0.1
ContrastEffect=2
Enable=false
IntensityAmount=0
IntensityEffect=0

[General]
ColorScheme={nombre}
Name={'Alba claro' if nombre == 'AlbaClaro' else 'Alba oscuro'}
shadeSortColumn=true

[KDE]
contrast=4

[WM]
activeBackground={rgb(cabecera)}
activeBlend={rgb(tinta)}
activeForeground={rgb(tinta)}
inactiveBackground={rgb(lateral)}
inactiveBlend={rgb(suave)}
inactiveForeground={rgb(suave)}
''')
D = f'{R}/usr/share/color-schemes'
os.makedirs(D, exist_ok=True)
os.makedirs(f'{R}/etc/xdg', exist_ok=True)
claro = esquema('AlbaClaro', '#1b2a30', '#52636a', '#fbfcfc', '#eef3f3', '#f7fafa', '#f4f8f8', '#1f6f78', '#1f6f78')
oscuro = esquema('AlbaOscuro', '#eaf1f2', '#a3b5ba', '#172327', '#111b1e', '#223136', '#152024', '#3f97a2', '#7cc3cc')
open(f'{D}/AlbaClaro.colors', 'w').write(claro)
open(f'{D}/AlbaOscuro.colors', 'w').write(oscuro)

# Temas globales (claro y oscuro) y valores del sistema
F = 'Instrument Sans,{},-1,5,{},0,0,0,0,0,0,0,0,0,0,1'
def defaults(sch, ico, cursor):
    return f'''[kdeglobals][KDE]
widgetStyle=Breeze

[kdeglobals][General]
ColorScheme={sch}

[kdeglobals][Icons]
Theme={ico}

[plasmarc][Theme]
name=alba

[kcminputrc][Mouse]
cursorTheme={cursor}

[kwinrc][org.kde.kdecoration2]
library=org.kde.kwin.aurorae
theme=__aurorae__svg__{sch}
ButtonsOnLeft=XIA
ButtonsOnRight=

[KSplash]
Theme=org.alba.claro

[Wallpaper]
Image=Alba
'''
import json
for ident, nombre, sch, ico, cur in (('org.alba.claro', 'Alba', 'AlbaClaro', 'Alba', 'breeze_cursors'), ('org.alba.oscuro', 'Alba Oscuro', 'AlbaOscuro', 'Alba-Oscuro', 'Breeze_Light')):
    b = f'{R}/usr/share/plasma/look-and-feel/{ident}'
    os.makedirs(f'{b}/contents', exist_ok=True)
    open(f'{b}/contents/defaults', 'w').write(defaults(sch, ico, cur))
    open(f'{b}/metadata.json', 'w').write(json.dumps({'KPackageStructure': 'Plasma/LookAndFeel', 'KPlugin': {'Id': ident, 'Name': nombre, 'Description': 'Escritorio Alba', 'Category': '', 'License': 'GPL-3.0-or-later', 'Version': '0.1', 'Website': '', 'Authors': [{'Name': 'Alba'}]}, 'X-Plasma-APIVersion': '2'}, indent=2) + '\n')
glob = claro.replace('[General]\nColorScheme=AlbaClaro\nName=Alba claro\nshadeSortColumn=true\n', f'''[General]
ColorScheme=AlbaClaro
font={F.format(10, 400)}
menuFont={F.format(10, 500)}
toolBarFont={F.format(10, 400)}
smallestReadableFont={F.format(9, 400)}
TerminalApplication=konsole
''').replace('[KDE]\ncontrast=4\n', '''[KDE]
contrast=4
LookAndFeelPackage=org.alba.claro
AnimationDurationFactor=0.7
SingleClick=false
widgetStyle=Breeze

[Icons]
Theme=Alba
''').replace('[WM]\n', f'[WM]\nactiveFont={F.format(10, 600)}\n')
open(f'{R}/etc/xdg/kdeglobals', 'w').write(glob)
print('Colores generados')
