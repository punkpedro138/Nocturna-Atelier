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
    var top := 18.0
    var h := minf(s.y - 36.0, 570.0) * body_height
    var unit := h / 520.0
    var w := 92.0 * body_width * unit
    if view_mode >= 2:
        w *= 0.52
    var head := Rect2(cx - 26.0 * unit, top, 52.0 * unit, 66.0 * unit)
    _draw_oval(head, IVORY, GOLD, 2.0)
    var neck_y := top + 61.0 * unit
    var shoulder_y := top + 93.0 * unit
    var waist_y := top + 245.0 * unit
    var hip_y := top + 305.0 * unit
    var leg_end := top + 510.0 * unit
    var shoulder_w := w * (0.82 if gender == 0 else 1.0)
    var waist_w := w * (0.48 if gender == 0 else 0.66) * waist_ratio
    var hip_w := w * (0.88 if gender == 0 else 0.78)
    if view_mode >= 2:
        shoulder_w *= 0.55
        waist_w *= 0.6
        hip_w *= 0.62
    var body_points := PackedVector2Array([Vector2(cx - shoulder_w, shoulder_y), Vector2(cx - shoulder_w * 0.72, shoulder_y - 7 * unit), Vector2(cx - 25 * unit, neck_y), Vector2(cx + 25 * unit, neck_y), Vector2(cx + shoulder_w * 0.72, shoulder_y - 7 * unit), Vector2(cx + shoulder_w, shoulder_y), Vector2(cx + waist_w, waist_y), Vector2(cx + hip_w, hip_y), Vector2(cx - hip_w, hip_y), Vector2(cx - waist_w, waist_y)])
    stage.draw_colored_polygon(body_points, IVORY)
    stage.draw_polyline(body_points + PackedVector2Array([body_points[0]]), GOLD, 2.0, true)
    for side in [-1.0, 1.0]:
        var arm_start := Vector2(cx + side * shoulder_w * 0.9, shoulder_y + 8 * unit)
        var arm_end := Vector2(cx + side * (shoulder_w + 23 * unit), top + 265 * unit)
        stage.draw_line(arm_start, arm_end, IVORY, 19.0 * unit, true)
        stage.draw_line(arm_start, arm_end, GOLD, 1.5, true)
        stage.draw_circle(arm_end, 9.0 * unit, IVORY)
        stage.draw_arc(arm_end, 9.0 * unit, 0, TAU, 32, GOLD, 1.2, true)
    for side in [-1.0, 1.0]:
        var hip := Vector2(cx + side * hip_w * 0.43, hip_y - 2 * unit)
        var knee := Vector2(cx + side * hip_w * 0.48, top + 410 * unit)
        var ankle := Vector2(cx + side * hip_w * 0.53, leg_end)
        stage.draw_line(hip, knee, IVORY, 29.0 * unit, true)
        stage.draw_line(knee, ankle, IVORY, 23.0 * unit, true)
        stage.draw_line(hip, knee, GOLD, 1.4, true)
        stage.draw_line(knee, ankle, GOLD, 1.4, true)
    if garment_visible[0]:
        var base_poly := PackedVector2Array([Vector2(cx - shoulder_w * 0.92, shoulder_y + 2 * unit), Vector2(cx + shoulder_w * 0.92, shoulder_y + 2 * unit), Vector2(cx + waist_w * 1.05, waist_y), Vector2(cx - waist_w * 1.05, waist_y)])
        stage.draw_colored_polygon(base_poly, garment_color.darkened(0.12))
        stage.draw_polyline(base_poly + PackedVector2Array([base_poly[0]]), GOLD, 2.0, true)
    if garment_visible[1]:
        var tunic := PackedVector2Array([Vector2(cx - shoulder_w * 0.8, shoulder_y + 5 * unit), Vector2(cx + shoulder_w * 0.8, shoulder_y + 5 * unit), Vector2(cx + hip_w * 0.78, hip_y + 20 * unit), Vector2(cx - hip_w * 0.78, hip_y + 20 * unit)])
        stage.draw_colored_polygon(tunic, garment_color)
        stage.draw_polyline(tunic + PackedVector2Array([tunic[0]]), GOLD, 2.0, true)
        stage.draw_line(Vector2(cx, shoulder_y + 8 * unit), Vector2(cx, hip_y + 17 * unit), GOLD, 2.0)
    if garment_visible[2]:
        var cape := PackedVector2Array([Vector2(cx - shoulder_w * 0.95, shoulder_y), Vector2(cx + shoulder_w * 0.95, shoulder_y), Vector2(cx + hip_w * 1.08, top + 475 * unit), Vector2(cx - hip_w * 1.08, top + 475 * unit)])
        stage.draw_colored_polygon(cape, garment_color.darkened(0.42))
        stage.draw_polyline(cape + PackedVector2Array([cape[0]]), GOLD, 2.0, true)
    for y in [shoulder_y, waist_y, hip_y]:
        stage.draw_line(Vector2(cx - 135 * unit, y), Vector2(cx + 135 * unit, y), Color(0.77, 0.64, 0.42, 0.20), 1.0)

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

