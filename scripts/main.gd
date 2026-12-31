extends Control

const GOLD := Color("#c5a36a")
const PANEL := Color("#17141b")
const PANEL2 := Color("#24202a")
const IVORY := Color("#e9e0d1")
const MUTED := Color("#b8a99a")
const SWATCHES := ["#6f1836", "#173b32", "#24354d", "#b99a69", "#ded2bd", "#29232e"]

var gender := 0
var view_mode := 0
var selected_layer := 0
var garment_color := Color("#6f1836")
var body_width := 1.0
var body_height := 1.0
var waist_ratio := 1.0
var garment_visible := [true, true, true]
var status_text := "FIGURÍN LISTO · SELECCIONA UNA CAPA"
var stage: Control
var status_label: Label

func _ready() -> void:
    _build_ui()

func _build_ui() -> void:
    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation", 4)
    add_child(root)
    var header := PanelContainer.new()
    header.custom_minimum_size.y = 66
    _panel_style(header, Color("#17131a"))
    root.add_child(header)
    var top := HBoxContainer.new()
    top.add_theme_constant_override("separation", 8)
    header.add_child(top)
    var brand := Label.new()
    brand.text = "NOCTURNA  ·  ATELIER"
    brand.add_theme_color_override("font_color", GOLD)
    brand.add_theme_font_size_override("font_size", 21)
    top.add_child(brand)
    var stretch := Control.new()
    stretch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top.add_child(stretch)
    var client := _ornate_button("CLIENTE")
    client.custom_minimum_size.x = 125
    client.pressed.connect(func(): status_text = "ESPACIO DE CLIENTE"; _refresh())
    top.add_child(client)
    var save := _ornate_button("GUARDAR")
    save.custom_minimum_size.x = 125
    save.pressed.connect(_save_design)
    top.add_child(save)
    var work := HBoxContainer.new()
    work.size_flags_vertical = Control.SIZE_EXPAND_FILL
    work.add_theme_constant_override("separation", 5)
    root.add_child(work)
    var left_rail := _make_rail(["▲", "◉", "◇", "♧", "✧", "⌘", "✋", "▣", "▽"])
    work.add_child(left_rail)
    var center_panel := PanelContainer.new()
    center_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    _panel_style(center_panel, Color("#241b21"))
    work.add_child(center_panel)
    var center_col := VBoxContainer.new()
    center_col.add_theme_constant_override("separation", 0)
    center_panel.add_child(center_col)
    var stage_caption := Label.new()
    stage_caption.text = "ARRASTRÁ PARA GIRAR  ·  PINZÁ PARA ZOOM"
    stage_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stage_caption.add_theme_color_override("font_color", GOLD)
    stage_caption.add_theme_font_size_override("font_size", 10)
    center_col.add_child(stage_caption)
    stage = Control.new()
    stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
    stage.draw.connect(_draw_figure)
    center_col.add_child(stage)
    var right_rail := _make_rail(["▲", "♜", "▣", "▽", "♧", "✧", "♢", "♜", "▽"])
    work.add_child(right_rail)
    var lower := PanelContainer.new()
    lower.custom_minimum_size.y = 335
    _panel_style(lower, Color("#17151a"))
    root.add_child(lower)
    var controls := VBoxContainer.new()
    controls.add_theme_constant_override("separation", 5)
    lower.add_child(controls)
    var tabs := HBoxContainer.new()
    controls.add_child(tabs)
    var pages := TabContainer.new()
    pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
    pages.tabs_visible = false
    pages.add_theme_font_size_override("font_size", 11)
    controls.add_child(pages)
    var model_page := VBoxContainer.new()
    model_page.name = "MANIQUÍ"
    model_page.add_theme_constant_override("separation", 5)
    pages.add_child(model_page)
    var garment_page := VBoxContainer.new()
    garment_page.name = "PRENDAS"
    garment_page.add_theme_constant_override("separation", 5)
    pages.add_child(garment_page)
    var material_page := VBoxContainer.new()
    material_page.name = "MATERIALES"
    material_page.add_theme_constant_override("separation", 5)
    pages.add_child(material_page)
    for i in range(3):
        var tab_names := ["MANIQUÍ", "PRENDAS", "MATERIALES"]
        var tab := _ornate_button(tab_names[i])
        tab.custom_minimum_size = Vector2(105, 38)
        tab.pressed.connect(pages.set_current_tab.bind(i))
        tabs.add_child(tab)
    var heading := Label.new()
    heading.text = "MODELO Y ORIENTACIÓN"
    heading.add_theme_color_override("font_color", GOLD)
    heading.add_theme_font_size_override("font_size", 16)
    model_page.add_child(heading)
    var model_row := HBoxContainer.new()
    model_page.add_child(model_row)
    var neutral := Label.new()
    neutral.text = "MANIQUÍ NEUTRO · SIN RASGOS SEXUALES"
    neutral.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    neutral.add_theme_color_override("font_color", IVORY)
    model_row.add_child(neutral)
    var center_button := _ornate_button("✥ CENTRAR")
    center_button.custom_minimum_size.x = 145
    center_button.pressed.connect(func(): body_width = 1.0; body_height = 1.0; waist_ratio = 1.0; _refresh())
    model_row.add_child(center_button)
    var views := HBoxContainer.new()
    model_page.add_child(views)
    for i in range(3):
        var names := ["◉  FRENTE", "○  PERFIL", "□  ESPALDA"]
        var vb := _ornate_button(names[i])
        vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        vb.pressed.connect(_set_view.bind([0, 2, 1][i]))
        views.add_child(vb)
    var measure_title := Label.new()
    measure_title.text = "MEDIDAS DEL FIGURÍN"
    measure_title.add_theme_color_override("font_color", GOLD)
    measure_title.add_theme_font_size_override("font_size", 16)
    model_page.add_child(measure_title)
    var note := Label.new()
    note.text = "AJUSTÁ LAS PROPORCIONES PARA PROBAR EL CALCE."
    note.add_theme_color_override("font_color", MUTED)
    note.add_theme_font_size_override("font_size", 9)
    model_page.add_child(note)
    _add_measure(model_page, "ALTURA", 0.88, 1.12, 1.0, _on_height)
    _add_measure(model_page, "ANCHO", 0.82, 1.18, 1.0, _on_width)
    _add_measure(model_page, "CINTURA", 0.82, 1.18, 1.0, _on_waist)
    var garment_title := Label.new()
    garment_title.text = "CAPAS Y CONSTRUCCIÓN DE PRENDAS"
    garment_title.add_theme_color_override("font_color", GOLD)
    garment_page.add_child(garment_title)
    var layer_names := ["BASE · VESTIDO / TÚNICA", "SOBRETÚNICA · CORPIÑO", "CAPA · MANTO EXTERIOR"]
    for i in range(3):
        var row := HBoxContainer.new()
        garment_page.add_child(row)
        var check := CheckBox.new()
        check.text = layer_names[i]
        check.button_pressed = garment_visible[i]
        check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        check.toggled.connect(_toggle_layer.bind(i))
        check.add_theme_color_override("font_color", IVORY)
        row.add_child(check)
        var choose := _ornate_button("EDITAR")
        choose.pressed.connect(_select_layer.bind(i))
        row.add_child(choose)
    var garment_help := Label.new()
    garment_help.text = "Cada capa se puede mostrar u ocultar y recolorear por separado."
    garment_help.add_theme_color_override("font_color", MUTED)
    garment_help.add_theme_font_size_override("font_size", 10)
    garment_page.add_child(garment_help)
    var material_title := Label.new()
    material_title.text = "MATERIALES Y TONOS"
    material_title.add_theme_color_override("font_color", GOLD)
    material_page.add_child(material_title)
    var palette := GridContainer.new()
    palette.columns = 6
    palette.add_theme_constant_override("h_separation", 7)
    palette.add_theme_constant_override("v_separation", 7)
    material_page.add_child(palette)
    for hex in SWATCHES:
        var swatch := Button.new()
        swatch.custom_minimum_size = Vector2(58, 42)
        swatch.text = ""
        var swatch_style := StyleBoxFlat.new()
        swatch_style.bg_color = Color(hex)
        swatch_style.border_color = GOLD
        swatch_style.set_border_width_all(2)
        swatch_style.set_corner_radius_all(5)
        swatch.add_theme_stylebox_override("normal", swatch_style)
        swatch.pressed.connect(_set_color.bind(Color(hex)))
        palette.add_child(swatch)
    var material_help := Label.new()
    material_help.text = "Seleccioná un tono para la pieza activa: " + ["BASE", "SOBRETÚNICA", "CAPA"][selected_layer]
    material_help.add_theme_color_override("font_color", MUTED)
    material_page.add_child(material_help)

func _make_rail(items: Array) -> PanelContainer:
    var rail := PanelContainer.new()
    rail.custom_minimum_size.x = 70
    _panel_style(rail, Color("#171319"))
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 6)
    rail.add_child(col)
    for glyph in items:
        var b := _ornate_button(str(glyph))
        b.custom_minimum_size = Vector2(52, 54)
        b.add_theme_font_size_override("font_size", 22)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.pressed.connect(func(): status_text = "HERRAMIENTA " + str(glyph); _refresh())
        col.add_child(b)
    return rail

func _ornate_button(value: String) -> Button:
    var b := Button.new()
    b.text = value
    b.add_theme_color_override("font_color", Color("#f0dfb8"))
    b.add_theme_color_override("font_hover_color", Color("#fff0c8"))
    b.add_theme_font_size_override("font_size", 12)
    var st := StyleBoxFlat.new()
    st.bg_color = Color("#211b1b")
    st.border_color = Color("#b8995d")
    st.set_border_width_all(2)
    st.set_corner_radius_all(7)
    st.content_margin_left = 7
    st.content_margin_right = 7
    st.content_margin_top = 4
    st.content_margin_bottom = 4
    b.add_theme_stylebox_override("normal", st)
    var hover := st.duplicate()
    hover.bg_color = Color("#4a3027")
    b.add_theme_stylebox_override("hover", hover)
    return b

func _draw_figure() -> void:
    var s := stage.size
    stage.draw_rect(Rect2(Vector2.ZERO, s), Color("#38242a"))
    for row in range(5):
        var y := float(row) * s.y / 5.0
        for col in range(4):
            var x := float(col) * s.x / 4.0 + (s.x / 8.0 if row % 2 == 1 else 0.0)
            var block := Rect2(Vector2(x, y), Vector2(s.x / 4.0 - 5.0, s.y / 5.0 - 7.0))
            stage.draw_rect(block, Color("#4a3032"))
            stage.draw_rect(block, Color("#76504a"), false, 1.2)
    stage.draw_rect(Rect2(Vector2(0, s.y * 0.78), Vector2(s.x, s.y * 0.22)), Color("#211a20"))
    stage.draw_arc(Vector2(s.x * 0.5, s.y * 0.35), s.x * 0.42, PI, TAU, 64, Color("#2b2027"), 13.0)
    stage.draw_rect(Rect2(s.x * 0.16, s.y * 0.30, s.x * 0.68, s.y * 0.28), Color(0.12, 0.08, 0.10, 0.23), false, 3.0)
    for x in [s.x * 0.16, s.x * 0.70]:
        stage.draw_rect(Rect2(x, s.y * 0.12, s.x * 0.14, s.y * 0.24), Color("#4a0f20"))
        stage.draw_rect(Rect2(x, s.y * 0.12, s.x * 0.14, s.y * 0.24), GOLD, false, 2.0)
        stage.draw_line(Vector2(x - 4.0, s.y * 0.115), Vector2(x + s.x * 0.145, s.y * 0.115), Color("#c18d50"), 4.0)
        var emblem := PackedVector2Array([Vector2(x + s.x * 0.07, s.y * 0.20), Vector2(x + s.x * 0.10, s.y * 0.27), Vector2(x + s.x * 0.07, s.y * 0.255), Vector2(x + s.x * 0.04, s.y * 0.27)])
        stage.draw_colored_polygon(emblem, Color("#bd8d48"))
    for x in [s.x * 0.12, s.x * 0.88]:
        stage.draw_circle(Vector2(x, s.y * 0.39), 29.0, Color(0.95, 0.43, 0.10, 0.10))
        stage.draw_rect(Rect2(x - 4.0, s.y * 0.40, 8.0, s.y * 0.09), Color("#3a2118"))
        stage.draw_colored_polygon(PackedVector2Array([Vector2(x - 12.0, s.y * 0.40), Vector2(x, s.y * 0.365), Vector2(x + 12.0, s.y * 0.40)]), Color("#e7a83e"))
        stage.draw_colored_polygon(PackedVector2Array([Vector2(x - 6.0, s.y * 0.395), Vector2(x, s.y * 0.365), Vector2(x + 6.0, s.y * 0.395)]), Color("#fff0a5"))
    # Neutral, featureless atelier mannequin. No sex-specific anatomy.
    var cx := s.x * 0.5
    var u := minf(s.y / 780.0, s.x / 330.0)
    var top := s.y * 0.16
    var head_w := 24.0 * u
    var head_h := 34.0 * u
    var profile_view := view_mode == 2
    var shoulder_w := 66.0 * u * body_width
    var waist_w := 42.0 * u * waist_ratio
    var hip_w := 57.0 * u * body_width
    if profile_view:
        shoulder_w *= 0.48
        waist_w *= 0.52
        hip_w *= 0.50
    var shoulder_y := top + 98.0 * u
    var waist_y := top + 240.0 * u
    var hip_y := top + 315.0 * u
    var hem_y := top + 565.0 * u
    var ankle_y := top + 610.0 * u
    var head_center := Vector2(cx, top + 27.0 * u)
    _draw_oval(Rect2(head_center - Vector2(head_w, head_h), Vector2(head_w * 2.0, head_h * 2.0)), Color("#e7dfd2"), GOLD, 2.0 * u)
    var mannequin := PackedVector2Array([
        Vector2(cx - 13.0 * u, top + 57.0 * u), Vector2(cx - 14.0 * u, top + 78.0 * u),
        Vector2(cx - shoulder_w * 0.78, shoulder_y), Vector2(cx - shoulder_w, top + 150.0 * u),
        Vector2(cx - waist_w, waist_y), Vector2(cx - hip_w, hip_y),
        Vector2(cx - 22.0 * u, ankle_y), Vector2(cx - 8.0 * u, ankle_y),
        Vector2(cx - 7.0 * u, hip_y + 28.0 * u), Vector2(cx + 7.0 * u, hip_y + 28.0 * u),
        Vector2(cx + 8.0 * u, ankle_y), Vector2(cx + 22.0 * u, ankle_y),
        Vector2(cx + hip_w, hip_y), Vector2(cx + waist_w, waist_y),
        Vector2(cx + shoulder_w, top + 150.0 * u), Vector2(cx + shoulder_w * 0.78, shoulder_y),
        Vector2(cx + 14.0 * u, top + 78.0 * u), Vector2(cx + 13.0 * u, top + 57.0 * u)
    ])
    stage.draw_colored_polygon(mannequin, Color("#e7dfd2"))
    stage.draw_polyline(mannequin + PackedVector2Array([mannequin[0]]), Color("#b8a27c"), 1.5 * u, true)
    if garment_visible[2]:
        var cape := PackedVector2Array([
            Vector2(cx - shoulder_w * 0.85, shoulder_y), Vector2(cx - shoulder_w * 0.50, shoulder_y - 8.0 * u),
            Vector2(cx, shoulder_y + 13.0 * u), Vector2(cx + shoulder_w * 0.50, shoulder_y - 8.0 * u),
            Vector2(cx + shoulder_w * 0.85, shoulder_y), Vector2(cx + hip_w * 1.45, hem_y + 12.0 * u),
            Vector2(cx - hip_w * 1.45, hem_y + 12.0 * u)
        ])
        stage.draw_colored_polygon(cape, garment_color.darkened(0.48))
        stage.draw_polyline(cape + PackedVector2Array([cape[0]]), GOLD, 2.0 * u, true)
        for fold in [-1.0, -0.5, 0.5, 1.0]:
            stage.draw_line(Vector2(cx + fold * shoulder_w * 0.35, shoulder_y + 14.0 * u), Vector2(cx + fold * hip_w * 1.25, hem_y), Color("#806044"), 1.3 * u)
    for sign in [-1.0, 1.0]:
        var shoulder := Vector2(cx + sign * shoulder_w * 0.9, shoulder_y + 5.0 * u)
        var elbow := Vector2(cx + sign * (shoulder_w + 25.0 * u), top + 255.0 * u)
        var wrist := Vector2(cx + sign * (shoulder_w + 13.0 * u), top + 340.0 * u)
        stage.draw_line(shoulder, elbow, Color("#e7dfd2"), 17.0 * u, true)
        stage.draw_line(elbow, wrist, Color("#e7dfd2"), 11.0 * u, true)
        stage.draw_circle(wrist, 5.5 * u, Color("#e7dfd2"))
    if garment_visible[0]:
        var base := PackedVector2Array([
            Vector2(cx - shoulder_w * 0.82, shoulder_y + 2.0 * u),
            Vector2(cx - shoulder_w * 0.55, shoulder_y - 7.0 * u),
            Vector2(cx - 17.0 * u, top + 83.0 * u), Vector2(cx + 17.0 * u, top + 83.0 * u),
            Vector2(cx + shoulder_w * 0.55, shoulder_y - 7.0 * u),
            Vector2(cx + shoulder_w * 0.82, shoulder_y + 2.0 * u),
            Vector2(cx + waist_w, waist_y), Vector2(cx + hip_w * 1.55, hem_y),
            Vector2(cx - hip_w * 1.55, hem_y), Vector2(cx - waist_w, waist_y)
        ])
        stage.draw_colored_polygon(base, garment_color.darkened(0.25))
        stage.draw_polyline(base + PackedVector2Array([base[0]]), Color("#c6a56b"), 2.0 * u, true)
        for fold in [-1.0, -0.66, -0.33, 0.33, 0.66, 1.0]:
            stage.draw_line(Vector2(cx + fold * waist_w * 0.75, waist_y + 5.0 * u), Vector2(cx + fold * hip_w * 1.48, hem_y - 4.0 * u), garment_color.lightened(0.18), 1.6 * u)
    if garment_visible[1]:
        var tunic := PackedVector2Array([
            Vector2(cx - shoulder_w * 0.84, shoulder_y + 1.0 * u),
            Vector2(cx - shoulder_w * 0.54, shoulder_y - 8.0 * u),
            Vector2(cx - 19.0 * u, top + 83.0 * u), Vector2(cx + 19.0 * u, top + 83.0 * u),
            Vector2(cx + shoulder_w * 0.54, shoulder_y - 8.0 * u),
            Vector2(cx + shoulder_w * 0.84, shoulder_y + 1.0 * u),
            Vector2(cx + waist_w * 1.05, waist_y),
            Vector2(cx + hip_w * 1.35, hem_y - 28.0 * u),
            Vector2(cx - hip_w * 1.35, hem_y - 28.0 * u),
            Vector2(cx - waist_w * 1.05, waist_y)
        ])
        stage.draw_colored_polygon(tunic, garment_color)
        stage.draw_polyline(tunic + PackedVector2Array([tunic[0]]), Color("#d9bd85"), 2.0 * u, true)
        var collar := PackedVector2Array([Vector2(cx - 20.0 * u, top + 83.0 * u), Vector2(cx, top + 105.0 * u), Vector2(cx + 20.0 * u, top + 83.0 * u)])
        stage.draw_polyline(collar, Color("#ead9b4"), 2.0 * u, true)
        stage.draw_line(Vector2(cx - waist_w, waist_y), Vector2(cx + waist_w, waist_y), Color("#b9985d"), 6.0 * u)
        for i in range(5):
            var by := top + (130.0 + i * 22.0) * u
            stage.draw_circle(Vector2(cx, by), 2.5 * u, Color("#e8d09d"))
        for fold in [-0.7, -0.35, 0.35, 0.7]:
            stage.draw_line(Vector2(cx + fold * waist_w, waist_y + 12.0 * u), Vector2(cx + fold * hip_w * 1.25, hem_y - 30.0 * u), garment_color.lightened(0.20), 1.5 * u)
    stage.draw_line(Vector2(cx - s.x * 0.30, ankle_y + 10.0 * u), Vector2(cx + s.x * 0.30, ankle_y + 10.0 * u), Color(0.05, 0.03, 0.04, 0.65), 8.0 * u)

func _draw_oval(rect: Rect2, fill: Color, outline: Color, width: float) -> void:
    var center := rect.get_center()
    var radii := rect.size * 0.5
    stage.draw_set_transform(center, 0.0, Vector2.ONE)
    stage.draw_colored_polygon(_ellipse_points(radii, 48), fill)
    stage.draw_polyline(_ellipse_points(radii, 48, true), outline, width, true)
    stage.draw_set_transform(Vector2.ZERO)

func _ellipse_points(radii: Vector2, count: int, close := false) -> PackedVector2Array:
    var pts := PackedVector2Array()
    for i in range(count + (1 if close else 0)):
        var a := TAU * float(i % count) / float(count)
        pts.append(Vector2(cos(a) * radii.x, sin(a) * radii.y))
    return pts

func _section_label(value: String) -> Label:
    var l := Label.new()
    l.text = value
    l.add_theme_color_override("font_color", GOLD)
    l.add_theme_font_size_override("font_size", 10)
    return l

func _button(value: String) -> Button:
    var b := Button.new()
    b.text = value
    b.custom_minimum_size.y = 34
    b.add_theme_color_override("font_color", IVORY)
    b.add_theme_color_override("font_hover_color", GOLD)
    b.add_theme_font_size_override("font_size", 10)
    var st := StyleBoxFlat.new()
    st.bg_color = PANEL2
    st.border_color = Color("#72566a")
    st.set_border_width_all(1)
    st.set_corner_radius_all(5)
    st.content_margin_left = 5
    st.content_margin_right = 5
    b.add_theme_stylebox_override("normal", st)
    var hover := st.duplicate()
    hover.bg_color = Color("#382a37")
    b.add_theme_stylebox_override("hover", hover)
    return b

func _panel_style(p: PanelContainer, color: Color) -> void:
    var st := StyleBoxFlat.new()
    st.bg_color = color
    st.border_color = Color("#5b4350")
    st.set_border_width_all(1)
    st.set_corner_radius_all(7)
    st.content_margin_left = 7
    st.content_margin_right = 7
    st.content_margin_top = 7
    st.content_margin_bottom = 7
    p.add_theme_stylebox_override("panel", st)

func _add_measure(parent: VBoxContainer, caption: String, low: float, high: float, initial: float, callback: Callable) -> HSlider:
    var row := HBoxContainer.new()
    parent.add_child(row)
    var label := Label.new()
    label.text = caption
    label.custom_minimum_size.x = 125
    label.add_theme_color_override("font_color", IVORY)
    label.add_theme_font_size_override("font_size", 9)
    row.add_child(label)
    var slider := HSlider.new()
    slider.min_value = low
    slider.max_value = high
    slider.step = 0.01
    slider.value = initial
    slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    slider.value_changed.connect(callback)
    row.add_child(slider)
    return slider

func _set_gender(value: int) -> void:
    gender = value
    status_text = "FIGURÍN FEMENINO" if gender == 0 else "FIGURÍN MASCULINO"
    _refresh()

func _set_view(value: int) -> void:
    view_mode = value
    status_text = ["VISTA FRONTAL", "VISTA POSTERIOR", "PERFIL IZQUIERDO", "PERFIL DERECHO"][value]
    _refresh()

func _select_layer(value: int) -> void:
    selected_layer = value
    status_label.text = ["BASE", "TÚNICA", "CAPA"][value]

func _toggle_layer(enabled: bool, index: int) -> void:
    garment_visible[index] = enabled
    _refresh()

func _set_color(value: Color) -> void:
    garment_color = value
    _refresh()

func _on_width(value: float) -> void:
    body_width = value
    _refresh()

func _on_height(value: float) -> void:
    body_height = value
    _refresh()

func _on_waist(value: float) -> void:
    waist_ratio = value
    _refresh()

func _refresh() -> void:
    if is_instance_valid(stage):
        stage.queue_redraw()
    if is_instance_valid(status_label):
        status_label.text = status_text

func _save_design() -> void:
    var data := {"version":"2D-0.1", "gender":gender, "view":view_mode, "body_width":body_width, "body_height":body_height, "waist":waist_ratio, "garment_color":garment_color.to_html(), "layers":garment_visible}
    var f := FileAccess.open("user://nocturna_design_2d.json", FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(data, "\t"))
        status_text = "DISEÑO GUARDADO EN EL DISPOSITIVO"
    else:
        status_text = "ERROR AL GUARDAR EL DISEÑO"
    _refresh()

