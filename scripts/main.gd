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
    var bg := ColorRect.new()
    bg.color = Color("#100d13")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    bg.z_index = -10
    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation", 7)
    add_child(root)
    var header := PanelContainer.new()
    header.custom_minimum_size.y = 70
    _panel_style(header, PANEL)
    root.add_child(header)
    var hr := HBoxContainer.new()
    header.add_child(hr)
    var brand := VBoxContainer.new()
    hr.add_child(brand)
    var title := Label.new()
    title.text = "NOCTURNA ATELIER"
    title.add_theme_color_override("font_color", GOLD)
    title.add_theme_font_size_override("font_size", 23)
    brand.add_child(title)
    var sub := Label.new()
    sub.text = "ESTUDIO DE DISEÑO · MODA HISTÓRICA Y FANTASÍA"
    sub.add_theme_color_override("font_color", MUTED)
    sub.add_theme_font_size_override("font_size", 9)
    brand.add_child(sub)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    hr.add_child(spacer)
    var save := _button("GUARDAR")
    save.pressed.connect(_save_design)
    hr.add_child(save)
    var workspace := HBoxContainer.new()
    workspace.size_flags_vertical = Control.SIZE_EXPAND_FILL
    workspace.add_theme_constant_override("separation", 7)
    root.add_child(workspace)
    var left := PanelContainer.new()
    left.custom_minimum_size.x = 108
    _panel_style(left, PANEL)
    workspace.add_child(left)
    var left_col := VBoxContainer.new()
    left_col.add_theme_constant_override("separation", 6)
    left.add_child(left_col)
    left_col.add_child(_section_label("FIGURÍN"))
    var fem := _button("FEMENINO")
    fem.pressed.connect(func(): _set_gender(0))
    left_col.add_child(fem)
    var masc := _button("MASCULINO")
    masc.pressed.connect(func(): _set_gender(1))
    left_col.add_child(masc)
    left_col.add_child(HSeparator.new())
    left_col.add_child(_section_label("VISTAS"))
    var view_names := ["FRENTE", "ESPALDA", "PERFIL I", "PERFIL D"]
    for i in range(4):
        var b := _button(view_names[i])
        b.pressed.connect(_set_view.bind(i))
        left_col.add_child(b)
    var fill := Control.new()
    fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
    left_col.add_child(fill)
    left_col.add_child(_section_label("CAPAS"))
    var layer_names := ["BASE", "TÚNICA", "CAPA"]
    for i in range(3):
        var lb := _button(layer_names[i])
        lb.pressed.connect(_select_layer.bind(i))
        left_col.add_child(lb)
    var center := PanelContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    _panel_style(center, Color("#211b25"))
    workspace.add_child(center)
    var stage_col := VBoxContainer.new()
    center.add_child(stage_col)
    var stage_title := _section_label("ÁREA DE DISEÑO · FIGURÍN 2D")
    stage_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    stage_col.add_child(stage_title)
    stage = Control.new()
    stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
    stage.draw.connect(_draw_figure)
    stage_col.add_child(stage)
    var hint := Label.new()
    hint.text = "FIGURÍN DE MODA · SUPERFICIE NEUTRA · SIN DETALLE ANATÓMICO"
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size", 9)
    hint.add_theme_color_override("font_color", MUTED)
    stage_col.add_child(hint)
    var right := PanelContainer.new()
    right.custom_minimum_size.x = 145
    _panel_style(right, PANEL)
    workspace.add_child(right)
    var right_col := VBoxContainer.new()
    right_col.add_theme_constant_override("separation", 7)
    right.add_child(right_col)
    right_col.add_child(_section_label("PIEZA ACTIVA"))
    status_label = Label.new()
    status_label.text = "BASE"
    status_label.add_theme_color_override("font_color", GOLD)
    right_col.add_child(status_label)
    right_col.add_child(HSeparator.new())
    right_col.add_child(_section_label("PALETA"))
    for hex in SWATCHES:
        var sw := Button.new()
        sw.custom_minimum_size = Vector2(0, 34)
        sw.text = ""
        var st := StyleBoxFlat.new()
        st.bg_color = Color(hex)
        st.border_color = GOLD
        st.set_border_width_all(1)
        st.set_corner_radius_all(5)
        sw.add_theme_stylebox_override("normal", st)
        sw.pressed.connect(_set_color.bind(Color(hex)))
        right_col.add_child(sw)
    right_col.add_child(HSeparator.new())
    right_col.add_child(_section_label("VISIBILIDAD"))
    var check_names := ["Base", "Túnica", "Capa"]
    for i in range(3):
        var cb := CheckBox.new()
        cb.text = check_names[i]
        cb.button_pressed = garment_visible[i]
        cb.toggled.connect(_toggle_layer.bind(i))
        cb.add_theme_color_override("font_color", IVORY)
        right_col.add_child(cb)
    var measures := PanelContainer.new()
    _panel_style(measures, PANEL)
    root.add_child(measures)
    var mc := VBoxContainer.new()
    measures.add_child(mc)
    mc.add_child(_section_label("PROPORCIONES DEL FIGURÍN"))
    _add_measure(mc, "ANCHO GENERAL", 0.75, 1.3, 1.0, _on_width)
    _add_measure(mc, "ALTURA", 0.85, 1.15, 1.0, _on_height)
    _add_measure(mc, "CINTURA", 0.75, 1.25, 1.0, _on_waist)
    var footer := Label.new()
    footer.text = "NOCTURNA  ·  CREATE BEYOND TIME"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_color_override("font_color", GOLD)
    footer.add_theme_font_size_override("font_size", 10)
    root.add_child(footer)

func _draw_figure() -> void:
    var s := stage.size
    var cx := s.x * 0.5
    var scale_fit := minf((s.y - 48.0) / 620.0, (s.x - 70.0) / 310.0)
    var u := maxf(0.55, scale_fit) * body_height
    var top := maxf(18.0, (s.y - 590.0 * u) * 0.12)
    var shoulder := top + 112.0 * u
    var bust := top + 174.0 * u
    var waist := top + 250.0 * u
    var hip := top + 320.0 * u
    var knee := top + 470.0 * u
    var ankle := top + 590.0 * u
    var profile := view_mode >= 2
    var side := -1.0 if view_mode == 2 else 1.0
    var shoulder_w := (66.0 if gender == 0 else 78.0) * body_width * u
    var waist_w := (37.0 if gender == 0 else 52.0) * waist_ratio * u
    var hip_w := (62.0 if gender == 0 else 58.0) * body_width * u
    if profile:
        shoulder_w *= 0.43
        waist_w *= 0.48
        hip_w *= 0.48
    var head_w := (25.0 if not profile else 21.0) * u
    var head_h := 39.0 * u
    var head_center := Vector2(cx + (side * 4.0 * u if profile else 0.0), top + 28.0 * u)
    _draw_oval(Rect2(head_center - Vector2(head_w, head_h), Vector2(head_w * 2.0, head_h * 2.0)), Color("#eee7dc"), GOLD, 2.0 * u)
    # Neck and continuous neutral croquis silhouette.
    var neck_l := Vector2(cx - 14.0 * u, top + 62.0 * u)
    var neck_r := Vector2(cx + 14.0 * u, top + 62.0 * u)
    var body := PackedVector2Array([
        Vector2(cx - 17.0 * u, top + 58.0 * u),
        Vector2(cx - 16.0 * u, top + 87.0 * u),
        Vector2(cx - shoulder_w * 0.72, shoulder),
        Vector2(cx - shoulder_w, bust),
        Vector2(cx - waist_w * 1.08, waist),
        Vector2(cx - hip_w, hip),
        Vector2(cx - hip_w * 0.80, top + 390.0 * u),
        Vector2(cx - 27.0 * u, ankle),
        Vector2(cx - 8.0 * u, ankle),
        Vector2(cx - 7.0 * u, hip + 30.0 * u),
        Vector2(cx + 7.0 * u, hip + 30.0 * u),
        Vector2(cx + 8.0 * u, ankle),
        Vector2(cx + 27.0 * u, ankle),
        Vector2(cx + hip_w * 0.80, top + 390.0 * u),
        Vector2(cx + hip_w, hip),
        Vector2(cx + waist_w * 1.08, waist),
        Vector2(cx + shoulder_w, bust),
        Vector2(cx + shoulder_w * 0.72, shoulder),
        Vector2(cx + 16.0 * u, top + 87.0 * u),
        Vector2(cx + 17.0 * u, top + 58.0 * u)
    ])
    stage.draw_colored_polygon(body, Color("#e9e0d1"))
    stage.draw_polyline(body + PackedVector2Array([body[0]]), Color("#bca477"), 1.5 * u, true)
    # Arms are softly tapered, with articulated elbow and wrist.
    for sign in [-1.0, 1.0]:
        var shoulder_pt := Vector2(cx + sign * shoulder_w * 0.91, shoulder + 5.0 * u)
        var elbow := Vector2(cx + sign * (shoulder_w + 16.0 * u), top + 225.0 * u)
        var wrist := Vector2(cx + sign * (shoulder_w + 7.0 * u), top + 302.0 * u)
        if profile:
            shoulder_pt.x = cx + sign * 13.0 * u
            elbow.x = cx + sign * 25.0 * u
            wrist.x = cx + sign * 19.0 * u
        stage.draw_line(shoulder_pt, elbow, Color("#e9e0d1"), 18.0 * u, true)
        stage.draw_line(elbow, wrist, Color("#e9e0d1"), 12.0 * u, true)
        stage.draw_line(shoulder_pt, elbow, Color("#bca477"), 1.1 * u, true)
        stage.draw_line(elbow, wrist, Color("#bca477"), 1.1 * u, true)
        stage.draw_circle(wrist, 6.0 * u, Color("#e9e0d1"))
    # Base garment: tailored fitted bodice and long skirt, with a shaped waist.
    if garment_visible[0]:
        var base := PackedVector2Array([
            Vector2(cx - shoulder_w * 0.83, shoulder + 3.0 * u),
            Vector2(cx - shoulder_w * 0.52, shoulder - 7.0 * u),
            Vector2(cx - 18.0 * u, top + 91.0 * u),
            Vector2(cx + 18.0 * u, top + 91.0 * u),
            Vector2(cx + shoulder_w * 0.52, shoulder - 7.0 * u),
            Vector2(cx + shoulder_w * 0.83, shoulder + 3.0 * u),
            Vector2(cx + waist_w * 1.02, waist),
            Vector2(cx + hip_w * 1.03, top + 555.0 * u),
            Vector2(cx - hip_w * 1.03, top + 555.0 * u),
            Vector2(cx - waist_w * 1.02, waist)
        ])
        stage.draw_colored_polygon(base, garment_color.darkened(0.26))
        stage.draw_polyline(base + PackedVector2Array([base[0]]), GOLD, 2.0 * u, true)
        stage.draw_line(Vector2(cx, top + 102.0 * u), Vector2(cx, waist - 4.0 * u), GOLD, 1.3 * u)
        stage.draw_line(Vector2(cx - waist_w * 0.94, waist), Vector2(cx + waist_w * 0.94, waist), Color("#e3c58e"), 4.0 * u)
        for fold in [-0.72, -0.36, 0.36, 0.72]:
            stage.draw_line(Vector2(cx + fold * waist_w, waist + 7.0 * u), Vector2(cx + fold * hip_w, top + 548.0 * u), garment_color.lightened(0.20), 1.3 * u)
    # Tunic adds a distinct neckline, sleeves and panelled skirt.
    if garment_visible[1]:
        var tunic := PackedVector2Array([
            Vector2(cx - shoulder_w * 0.78, shoulder + 1.0 * u),
            Vector2(cx - shoulder_w * 0.48, shoulder - 8.0 * u),
            Vector2(cx - 19.0 * u, top + 91.0 * u),
            Vector2(cx + 19.0 * u, top + 91.0 * u),
            Vector2(cx + shoulder_w * 0.48, shoulder - 8.0 * u),
            Vector2(cx + shoulder_w * 0.78, shoulder + 1.0 * u),
            Vector2(cx + waist_w * 1.15, waist + 5.0 * u),
            Vector2(cx + hip_w * 1.18, top + 520.0 * u),
            Vector2(cx - hip_w * 1.18, top + 520.0 * u),
            Vector2(cx - waist_w * 1.15, waist + 5.0 * u)
        ])
        stage.draw_colored_polygon(tunic, garment_color)
        stage.draw_polyline(tunic + PackedVector2Array([tunic[0]]), Color("#e0c58e"), 2.0 * u, true)
        # Decorative neckline and vertical tailoring seams.
        var collar := PackedVector2Array([Vector2(cx - 20.0 * u, top + 91.0 * u), Vector2(cx, top + 111.0 * u), Vector2(cx + 20.0 * u, top + 91.0 * u)])
        stage.draw_polyline(collar, Color("#ead5a7"), 2.0 * u, true)
        stage.draw_line(Vector2(cx - waist_w * 0.84, waist + 8.0 * u), Vector2(cx + waist_w * 0.84, waist + 8.0 * u), Color("#d6b778"), 4.0 * u)
        for fold in [-0.68, -0.34, 0.34, 0.68]:
            stage.draw_line(Vector2(cx + fold * waist_w, waist + 14.0 * u), Vector2(cx + fold * hip_w * 1.12, top + 510.0 * u), garment_color.lightened(0.16), 1.5 * u)
        for y in range(0, 5):
            stage.draw_circle(Vector2(cx, top + (135.0 + y * 21.0) * u), 2.0 * u, Color("#e7cf9e"))
    # Cape sits behind the shoulders and falls in two curved panels.
    if garment_visible[2]:
        var cape_color := garment_color.darkened(0.48)
        var cape := PackedVector2Array([
            Vector2(cx - shoulder_w * 0.82, shoulder + 2.0 * u),
            Vector2(cx - shoulder_w * 0.46, shoulder - 10.0 * u),
            Vector2(cx, shoulder + 14.0 * u),
            Vector2(cx + shoulder_w * 0.46, shoulder - 10.0 * u),
            Vector2(cx + shoulder_w * 0.82, shoulder + 2.0 * u),
            Vector2(cx + hip_w * 1.35, top + 580.0 * u),
            Vector2(cx - hip_w * 1.35, top + 580.0 * u)
        ])
        # Cape is drawn as an outer silhouette with a visible inner border.
        stage.draw_colored_polygon(cape, cape_color)
        stage.draw_polyline(cape + PackedVector2Array([cape[0]]), GOLD, 2.2 * u, true)
        stage.draw_line(Vector2(cx, shoulder + 15.0 * u), Vector2(cx, top + 575.0 * u), Color("#b9955e"), 1.2 * u)
        for sign in [-1.0, 1.0]:
            stage.draw_line(Vector2(cx + sign * 20.0 * u, shoulder + 22.0 * u), Vector2(cx + sign * hip_w * 1.08, top + 555.0 * u), Color("#8c6a48"), 1.0 * u)
    # Subtle atelier construction guides.
    for y in [shoulder, waist, hip]:
        stage.draw_line(Vector2(cx - 145.0 * u, y), Vector2(cx + 145.0 * u, y), Color(0.77, 0.64, 0.42, 0.14), 1.0)
    stage.draw_line(Vector2(cx, top - 8.0 * u), Vector2(cx, top + 600.0 * u), Color(0.77, 0.64, 0.42, 0.10), 1.0)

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

