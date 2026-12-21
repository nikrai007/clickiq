"""GTK settings window for the Linux client. Rust validates and saves on Apply."""

import json
import os

import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, GLib  # noqa: E402  (require_version must run first)

catalog = json.loads(os.environ["CLICKIQ_UI_CATALOG"])
prefs = json.loads(os.environ["CLICKIQ_UI_CURRENT"])
dialog = Gtk.Dialog(title="ClickIQ · Personalization")
dialog.add_buttons("_Cancel", Gtk.ResponseType.CANCEL, "_Apply", Gtk.ResponseType.OK)
box = dialog.get_content_area()
box.set_border_width(18)
box.set_spacing(14)
tabs = Gtk.Notebook()
box.add(tabs)
preview = Gtk.Label()
preview.set_size_request(360, 68)
box.add(preview)
controls = {}


def update(*_):
    for key, control in controls.items():
        prefs[key] = control.get_active_id()
    theme = catalog["themes"][prefs["theme"]]
    font = catalog["fonts"][prefs["font"]]
    families = {f.get_name() for f in preview.get_pango_context().list_families()}
    family = font if font in families else "Sans"
    dark = Gtk.Settings.get_default().get_property("gtk-application-prefer-dark-theme")
    fg, bg = (theme[2], theme[6]) if dark else (theme[1], theme[5])
    preview.set_markup(
        f'<span font_family="{GLib.markup_escape_text(family)}" size="large" '
        f'foreground="#{fg}" background="#{bg}">  ClickIQ · {theme[0]}  </span>'
    )
    preview.set_tooltip_text(family if font in families else "Using the system font")


def page(title, fields):
    grid = Gtk.Grid(column_spacing=20, row_spacing=14, margin=20)
    tabs.append_page(grid, Gtk.Label(label=title))
    for row, (key, group) in enumerate(fields):
        combo = Gtk.ComboBoxText()
        for code, item in catalog[group].items():
            combo.append(code, item if isinstance(item, str) else item[0])
        combo.set_active_id(prefs[key])
        controls[key] = combo
        combo.connect("changed", update)
        field(grid, row, key.capitalize(), combo)
    return grid


def field(grid, row, name, widget):
    label = Gtk.Label(label="_" + name, use_underline=True, xalign=0)
    label.set_mnemonic_widget(widget)
    widget.set_hexpand(True)
    grid.attach(label, 0, row, 1, 1)
    grid.attach(widget, 1, row, 1, 1)


pointer = page("Customize Pointer", [("finish", "finishes"), ("palette", "palettes")])
size = Gtk.SpinButton.new_with_range(*catalog["sizeRange"], 1)
size.set_value(prefs["size"])
field(pointer, 2, "Size", size)
rgb = Gtk.Entry(text=prefs["customRGB"], max_length=6)
field(pointer, 3, "Custom RGB", rgb)
rgb.connect("changed", lambda _: controls["palette"].set_active_id("custom"))
page("Customize Theme", [("theme", "themes"), ("font", "fonts")])
update()
dialog.show_all()
while dialog.run() == Gtk.ResponseType.OK:
    value = rgb.get_text()
    if len(value) == 6 and all(c in "0123456789ABCDEFabcdef" for c in value):
        prefs.update(customRGB=value.upper(), size=size.get_value_as_int())
        print(json.dumps(prefs))
        break
    tabs.set_current_page(0)
    rgb.grab_focus()
    preview.set_text("Enter six hex digits, for example 202124.")
dialog.destroy()
