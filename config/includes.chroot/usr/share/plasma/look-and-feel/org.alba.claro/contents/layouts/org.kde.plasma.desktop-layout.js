// Barra superior y dock de Alba (0.2)
function pon(panel, tipos) {
    // Usa el primer widget disponible de la lista
    for (var i = 0; i < tipos.length; i++) {
        if (knownWidgetTypes.indexOf(tipos[i]) >= 0) return panel.addWidget(tipos[i]);
    }
    return null;
}

var barra = new Panel;
barra.location = "top";
barra.height = 34;
barra.floating = false;

pon(barra, ["org.alba.menu", "org.kde.plasma.kickoff"]);
pon(barra, ["org.kde.plasma.appmenu"]);
pon(barra, ["org.kde.plasma.panelspacer"]);
var bandeja = pon(barra, ["org.kde.plasma.systemtray"]);
if (bandeja) {
    // Solo lo esencial; volumen, Bluetooth y brillo estan en Controles rapidos
    var id = bandeja.readConfig("SystrayContainmentId");
    var dentro = id ? desktopById(id) : null;
    if (dentro) {
        var visibles = ["org.kde.plasma.battery", "org.kde.plasma.networkmanagement", "org.kde.plasma.notifications"];
        dentro.currentConfigGroup = ["General"];
        dentro.writeConfig("extraItems", visibles);
        dentro.writeConfig("shownItems", visibles);
        dentro.writeConfig("knownItems", ["org.kde.plasma.battery", "org.kde.plasma.networkmanagement", "org.kde.plasma.notifications", "org.kde.plasma.volume", "org.kde.plasma.bluetooth", "org.kde.plasma.brightness", "org.kde.plasma.clipboard", "org.kde.plasma.devicenotifier", "org.kde.plasma.mediacontroller", "org.kde.plasma.keyboardlayout", "org.kde.plasma.keyboardindicator", "org.kde.plasma.cameraindicator", "org.kde.plasma.manage-inputmethod", "org.kde.plasma.vault", "org.kde.plasma.printmanager", "org.kde.kscreen"]);
    }
}
pon(barra, ["org.alba.buscar"]);
pon(barra, ["org.alba.controles"]);
var reloj = pon(barra, ["org.kde.plasma.digitalclock"]);
if (reloj) {
    reloj.currentConfigGroup = ["Appearance"];
    reloj.writeConfig("showDate", true);
    reloj.writeConfig("dateFormat", "custom");
    reloj.writeConfig("customDateFormat", "ddd d MMM");
    reloj.writeConfig("dateDisplayFormat", 1); // fecha al lado de la hora
    reloj.writeConfig("autoFontAndSize", false);
    reloj.writeConfig("fontFamily", "Instrument Sans");
    reloj.writeConfig("fontWeight", 500);
    reloj.writeConfig("fontSize", 10);
}

var dock = new Panel;
dock.location = "bottom";
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.hiding = "dodgewindows";
var apps = [
    "applications:org.kde.dolphin.desktop",
    "applications:firefox-esr.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:org.kde.elisa.desktop",
    "applications:org.kde.discover.desktop",
    "applications:systemsettings.desktop",
    "applications:org.kde.kwrite.desktop",
    "applications:org.kde.kcalc.desktop",
    "applications:org.kde.gwenview.desktop"
];
if (knownWidgetTypes.indexOf("org.alba.dock") >= 0) {
    dock.height = 118; // 78 del dock y el resto para que los iconos crezcan
    var propio = dock.addWidget("org.alba.dock");
    propio.currentConfigGroup = ["General"];
    propio.writeConfig("launchers", apps.join(","));
} else {
    dock.height = 64;
    var tareas = pon(dock, ["org.kde.plasma.icontasks"]);
    if (tareas) {
        tareas.currentConfigGroup = ["General"];
        tareas.writeConfig("launchers", apps.join(","));
    }
}

var escritorios = desktops();
for (var j = 0; j < escritorios.length; j++) {
    escritorios[j].wallpaperPlugin = "org.kde.image";
    escritorios[j].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    escritorios[j].writeConfig("Image", "file:///usr/share/wallpapers/Alba/");
    escritorios[j].writeConfig("FillMode", 2);
}
