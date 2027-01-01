extends Control

const GOLD := Color("#c5a36a")
const IVORY := Color("#e9e0d1")
const MUTED := Color("#b8a99a")
const DARK := Color("#171319")
const SWATCHES := ["#6f1836", "#173b32", "#24354d", "#b99a69", "#ded2bd", "#29232e", "#8b5a42", "#202020", "#d7c2a0"]

var view_mode := 0 # 0 frontal, 1 posterior, 2 perfil izquierdo, 3 perfil derecho
var selected_layer := 0
var selected_part := "FIGURÍN COMPLETO"
var body_width := 1.0
var body_height := 1.0
var shoulder_ratio := 1.0
var hip_ratio := 1.0
var waist_ratio := 1.0
var layer_visible := [true, true, false]
var layer_embroidery := [true, true, false]
var layer_materials := [0, 2, 0]
var layer_cuts := [0, 0, 0]
var layer_sleeves := [0, 0, 0] # sin manga, corta, larga, acampanada
var layer_necklines := [0, 0, 0] # redondo, cuadrado, V, barco
var layer_belts := [1, 2, 0] # ninguno, fino, ancho, ornamentado
var layer_lacing := [false, true, false]
var hood_enabled := false
var layer_colors := [Color("#6f1836"), Color("#24354d"), Color("#29232e")]
var stage: Control
var atelier_viewport: SubViewport
var mannequin_root: Node3D
var garment_outer: MeshInstance3D
var garment_inner: MeshInstance3D
var status_label: Label
var layer_info: Label
var swatch_grid: GridContainer
var material_picker: OptionButton
var catalog_era_picker: OptionButton
var catalog_item_picker: OptionButton
var sliders: Dictionary = {}

func _ready() -> void:
    _load_design()
    _build_ui()
    if is_instance_valid(material_picker):
        material_picker.select(layer_materials[selected_layer])
    _refresh()

func _build_ui() -> void:
    var root := VBoxContainer.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation", 5)
    var ui_theme := Theme.new()
    ui_theme.default_font_size = 16
    root.theme = ui_theme
    add_child(root)

    var header := PanelContainer.new()
    header.custom_minimum_size.y = 64
    _panel_style(header, Color("#17131a"))
    root.add_child(header)
    var top := HBoxContainer.new()
    top.add_theme_constant_override("separation", 8)
    header.add_child(top)
    var brand := Label.new()
    brand.text = "NOCTURNA  ·  ATELIER"
    brand.add_theme_color_override("font_color", GOLD)
    brand.add_theme_font_size_override("font_size", 23)
    top.add_child(brand)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top.add_child(spacer)
    var save := _ornate_button("GUARDAR")
    save.custom_minimum_size = Vector2(118, 46)
    save.pressed.connect(_save_design)
    top.add_child(save)

    var work := HBoxContainer.new()
    work.size_flags_vertical = Control.SIZE_EXPAND_FILL
    work.add_theme_constant_override("separation", 4)
    root.add_child(work)

    # Única barra de selección corporal: siempre a la izquierda.
    var left := PanelContainer.new()
    left.custom_minimum_size.x = 138
    left.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
    _panel_style(left, Color("#171319"))
    work.add_child(left)
    var rail_scroll := ScrollContainer.new()
    rail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    rail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    left.add_child(rail_scroll)
    var rail := VBoxContainer.new()
    rail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    rail.add_theme_constant_override("separation", 6)
    rail_scroll.add_child(rail)
    var rail_title := _section_label("PIEZAS")
    rail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    rail.add_child(rail_title)
    var parts := ["COMPLETO", "CABEZA", "TORSO", "BRAZOS", "CINTURA", "CADERA", "PIERNAS", "PIES"]
    for part in parts:
        var b := _ornate_button(part)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.custom_minimum_size = Vector2(0, 46)
        b.add_theme_font_size_override("font_size", 11)
        b.pressed.connect(_select_part.bind(part))
        rail.add_child(b)

    var center := PanelContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    _panel_style(center, Color("#241b21"))
    work.add_child(center)
    var center_col := VBoxContainer.new()
    center_col.add_theme_constant_override("separation", 2)
    center.add_child(center_col)
    var caption := Label.new()
    caption.text = "ATELIER REAL  ·  FIGURÍN  ·  VISTAS Y PROPORCIONES"
    caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    caption.add_theme_color_override("font_color", GOLD)
    caption.add_theme_font_size_override("font_size", 13)
    center_col.add_child(caption)
    stage = Control.new()
    stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
    stage.custom_minimum_size = Vector2(160, 280)
    stage.draw.connect(_draw_stage)
    center_col.add_child(stage)
    _build_3d_atelier()
    var view_row := HBoxContainer.new()
    view_row.add_theme_constant_override("separation", 4)
    center_col.add_child(view_row)
    var view_names := ["FRENTE", "ESPALDA", "PERFIL IZQ.", "PERFIL DER."]
    for i in range(4):
        var vb := _ornate_button(view_names[i])
        vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        vb.custom_minimum_size.y = 44
        vb.pressed.connect(_set_view.bind(i))
        view_row.add_child(vb)

    var lower := PanelContainer.new()
    lower.custom_minimum_size.y = 340
    _panel_style(lower, Color("#17151a"))
    root.add_child(lower)
    var controls := VBoxContainer.new()
    controls.add_theme_constant_override("separation", 5)
    lower.add_child(controls)
    var tabs := HBoxContainer.new()
    tabs.add_theme_constant_override("separation", 5)
    controls.add_child(tabs)
    var pages := TabContainer.new()
    pages.tabs_visible = false
    pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
    controls.add_child(pages)

    var model_page := VBoxContainer.new()
    model_page.name = "MANIQUÍ"
    model_page.add_theme_constant_override("separation", 4)
    pages.add_child(model_page)
    var garment_page := VBoxContainer.new()
    garment_page.name = "PRENDAS"
    garment_page.add_theme_constant_override("separation", 4)
    pages.add_child(garment_page)
    var material_page := VBoxContainer.new()
    material_page.name = "MATERIALES"
    material_page.add_theme_constant_override("separation", 4)
    pages.add_child(material_page)
    var tab_names := ["MANIQUÍ", "PRENDAS", "MATERIALES"]
    for i in range(3):
        var tb := _ornate_button(tab_names[i])
        tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        tb.custom_minimum_size.y = 44
        tb.pressed.connect(pages.set_current_tab.bind(i))
        tabs.add_child(tb)

    model_page.add_child(_section_label("PROPORCIONES DEL FIGURÍN"))
    var model_note := Label.new()
    model_note.text = "Silueta neutra de atelier · sin rasgos anatómicos sexuales"
    model_note.add_theme_color_override("font_color", MUTED)
    model_note.add_theme_font_size_override("font_size", 13)
    model_page.add_child(model_note)
    _add_measure(model_page, "ALTURA", 0.86, 1.14, body_height, "height")
    _add_measure(model_page, "ANCHO GENERAL", 0.82, 1.18, body_width, "width")
    _add_measure(model_page, "HOMBROS", 0.82, 1.18, shoulder_ratio, "shoulders")
    _add_measure(model_page, "CADERA", 0.82, 1.18, hip_ratio, "hips")
    _add_measure(model_page, "CINTURA", 0.82, 1.18, waist_ratio, "waist")
    var reset := _ornate_button("RESTABLECER PROPORCIONES")
    reset.custom_minimum_size.y = 32
    reset.pressed.connect(_reset_proportions)
    model_page.add_child(reset)

    garment_page.add_child(_section_label("BIBLIOTECA HISTÓRICA · PRENDAS Y SILUETAS"))
    catalog_era_picker = OptionButton.new()
    catalog_era_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_option_button(catalog_era_picker)
    for era in ["ANTIGÜEDAD · ANTES DE CRISTO", "ANTIGÜEDAD CLÁSICA", "EDAD MEDIA", "RENACIMIENTO", "BARROCO Y ROCOCÓ", "SIGLO XIX", "1900–1940", "1940–2000", "FUTURO · CYBERPUNK"]:
        catalog_era_picker.add_item(era)
    catalog_era_picker.item_selected.connect(_populate_catalog_items)
    garment_page.add_child(catalog_era_picker)
    catalog_item_picker = OptionButton.new()
    catalog_item_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_option_button(catalog_item_picker)
    catalog_item_picker.custom_minimum_size.y = 36
    catalog_item_picker.item_selected.connect(_apply_catalog_item)
    garment_page.add_child(catalog_item_picker)
    _populate_catalog_items(0)
    var catalog_note := Label.new()
    catalog_note.text = "Elegí una época y aplicá una base de vestuario a la capa activa."
    catalog_note.add_theme_color_override("font_color", MUTED)
    catalog_note.add_theme_font_size_override("font_size", 13)
    garment_page.add_child(catalog_note)

    garment_page.add_child(_section_label("CAPAS SUPERPUESTAS"))
    var layer_names := ["01 · PRENDA BASE", "02 · SOBRETÚNICA / CORPIÑO", "03 · MANTO EXTERIOR"]
    for i in range(3):
        var row := HBoxContainer.new()
        row.add_theme_constant_override("separation", 5)
        garment_page.add_child(row)
        var check := CheckBox.new()
        check.text = layer_names[i]
        check.button_pressed = layer_visible[i]
        check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        check.add_theme_color_override("font_color", IVORY)
        check.toggled.connect(_toggle_layer.bind(i))
        row.add_child(check)
        var cut := OptionButton.new()
        cut.add_item("CLÁSICO")
        _style_option_button(cut)
        cut.add_item("AMPLIO")
        cut.add_item("ENTALLADO")
        cut.add_item("ACAMPANADO")
        cut.selected = layer_cuts[i]
        cut.custom_minimum_size.x = 105
        cut.item_selected.connect(_set_cut.bind(i))
        row.add_child(cut)
        var stitch := CheckBox.new()
        stitch.text = "BORDADO"
        stitch.button_pressed = layer_embroidery[i]
        stitch.add_theme_color_override("font_color", MUTED)
        stitch.add_theme_font_size_override("font_size", 11)
        stitch.toggled.connect(_toggle_embroidery.bind(i))
        row.add_child(stitch)
        var edit := _ornate_button("EDITAR")
        edit.custom_minimum_size.x = 72
        edit.pressed.connect(_select_layer.bind(i))
        row.add_child(edit)
        var detail_row := HBoxContainer.new()
        detail_row.add_theme_constant_override("separation", 5)
        garment_page.add_child(detail_row)
        var sleeve_label := Label.new()
        sleeve_label.text = "MANGA"
        sleeve_label.custom_minimum_size.x = 48
        sleeve_label.add_theme_color_override("font_color", MUTED)
        sleeve_label.add_theme_font_size_override("font_size", 11)
        detail_row.add_child(sleeve_label)
        var sleeve := OptionButton.new()
        for option in ["SIN MANGA", "CORTA", "LARGA", "ACAMPANADA"]:
            sleeve.add_item(option)
        _style_option_button(sleeve)
        sleeve.selected = layer_sleeves[i]
        sleeve.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        sleeve.item_selected.connect(_set_sleeve.bind(i))
        detail_row.add_child(sleeve)
        var neck_label := Label.new()
        neck_label.text = "CUELLO"
        neck_label.add_theme_color_override("font_color", MUTED)
        neck_label.add_theme_font_size_override("font_size", 11)
        detail_row.add_child(neck_label)
        var neckline := OptionButton.new()
        for option in ["REDONDO", "CUADRADO", "EN V", "BARCO"]:
            neckline.add_item(option)
        _style_option_button(neckline)
        neckline.selected = layer_necklines[i]
        neckline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        neckline.item_selected.connect(_set_neckline.bind(i))
        detail_row.add_child(neckline)
        var belt_label := Label.new()
        belt_label.text = "CINTURÓN"
        belt_label.add_theme_color_override("font_color", MUTED)
        belt_label.add_theme_font_size_override("font_size", 11)
        detail_row.add_child(belt_label)
        var belt := OptionButton.new()
        for option in ["NINGUNO", "FINO", "ANCHO", "ORNAMENTADO"]:
            belt.add_item(option)
        _style_option_button(belt)
        belt.selected = layer_belts[i]
        belt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        belt.item_selected.connect(_set_belt.bind(i))
        detail_row.add_child(belt)
        var lacing := CheckBox.new()
        lacing.text = "LAZADA"
        lacing.button_pressed = layer_lacing[i]
        lacing.add_theme_color_override("font_color", IVORY)
        lacing.add_theme_font_size_override("font_size", 11)
        lacing.toggled.connect(_set_lacing.bind(i))
        detail_row.add_child(lacing)
        if i == 2:
            var hood := CheckBox.new()
            hood.text = "CAPUCHA"
            hood.button_pressed = hood_enabled
            hood.add_theme_color_override("font_color", IVORY)
            hood.add_theme_font_size_override("font_size", 11)
            hood.toggled.connect(_set_hood)
            detail_row.add_child(hood)
    layer_info = Label.new()
    layer_info.add_theme_color_override("font_color", GOLD)
    layer_info.add_theme_font_size_override("font_size", 13)
    garment_page.add_child(layer_info)
    var garment_note := Label.new()
    garment_note.text = "Cada prenda se controla de forma independiente."
    garment_note.add_theme_color_override("font_color", MUTED)
    garment_page.add_child(garment_note)

    material_page.add_child(_section_label("MATERIAL DE LA CAPA ACTIVA"))
    material_picker = OptionButton.new()
    material_picker.add_item("TERCIOPELO")
    _style_option_button(material_picker)
    material_picker.add_item("LINO")
    material_picker.add_item("SATÉN")
    material_picker.add_item("BROCADO")
    material_picker.item_selected.connect(_set_material)
    material_picker.custom_minimum_size.y = 34
    material_page.add_child(material_picker)
    material_page.add_child(_section_label("PALETA DE TONOS"))
    layer_info = Label.new()
    layer_info.text = "Color aplicado a la capa activa"
    layer_info.add_theme_color_override("font_color", MUTED)
    material_page.add_child(layer_info)
    swatch_grid = GridContainer.new()
    swatch_grid.columns = 9
    swatch_grid.add_theme_constant_override("h_separation", 5)
    swatch_grid.add_theme_constant_override("v_separation", 5)
    material_page.add_child(swatch_grid)
    for hex in SWATCHES:
        var swatch := Button.new()
        swatch.custom_minimum_size = Vector2(27, 32)
        swatch.tooltip_text = hex
        var style := StyleBoxFlat.new()
        style.bg_color = Color(hex)
        style.border_color = GOLD
        style.set_border_width_all(1)
        style.set_corner_radius_all(4)
        swatch.add_theme_stylebox_override("normal", style)
        swatch.pressed.connect(_set_color.bind(Color(hex)))
        swatch_grid.add_child(swatch)
    var palette_note := Label.new()
    palette_note.text = "Elegí primero la capa en PRENDAS y luego su material."
    palette_note.add_theme_color_override("font_color", MUTED)
    palette_note.add_theme_font_size_override("font_size", 13)
    material_page.add_child(palette_note)

    status_label = Label.new()
    status_label.custom_minimum_size.y = 22
    status_label.add_theme_color_override("font_color", GOLD)
    status_label.add_theme_font_size_override("font_size", 13)
    controls.add_child(status_label)


func _build_3d_atelier() -> void:
    var viewport_host := SubViewportContainer.new()
    viewport_host.name = "Atelier3DViewport"
    viewport_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    viewport_host.stretch = true
    viewport_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
    stage.add_child(viewport_host)

    atelier_viewport = SubViewport.new()
    atelier_viewport.size = Vector2i(720, 1100)
    atelier_viewport.transparent_bg = false
    atelier_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    viewport_host.add_child(atelier_viewport)

    var world := Node3D.new()
    world.name = "AtelierWorld"
    atelier_viewport.add_child(world)
    var environment_node := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color("#30232a")
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("#d8c7b0")
    environment.ambient_light_energy = 0.65
    world.add_child(environment_node)
    environment_node.environment = environment

    var key_light := DirectionalLight3D.new()
    key_light.rotation_degrees = Vector3(-28.0, -24.0, 0.0)
    key_light.light_color = Color("#fff0d8")
    key_light.light_energy = 1.25
    world.add_child(key_light)
    var fill_light := DirectionalLight3D.new()
    fill_light.rotation_degrees = Vector3(-12.0, 145.0, 0.0)
    fill_light.light_color = Color("#9aa9c7")
    fill_light.light_energy = 0.55
    world.add_child(fill_light)

    mannequin_root = Node3D.new()
    mannequin_root.name = "PorcelainAtelierMannequin"
    world.add_child(mannequin_root)
    var porcelain := _atelier_material(Color("#e9e0d1"), 0.28)
    var porcelain_shadow := _atelier_material(Color("#c9bdad"), 0.34)
    var gold_material := _atelier_material(Color("#c5a36a"), 0.3, 0.72)
    var navy_material := _atelier_material(Color("#24354d"), 0.78)
    var burgundy_material := _atelier_material(Color("#6f1836"), 0.68)

    _atelier_sphere(mannequin_root, "Head", Vector3(0, 4.48, 0), Vector3(0.34, 0.43, 0.31), porcelain)
    _atelier_capsule(mannequin_root, "Neck", Vector3(0, 3.98, 0), 0.15, 0.35, porcelain_shadow)
    _atelier_capsule(mannequin_root, "TorsoBase", Vector3(0, 3.18, 0), 0.43, 1.35, porcelain)
    _atelier_sphere(mannequin_root, "LeftShoulderJoint", Vector3(-0.48, 3.62, 0), Vector3(0.17, 0.18, 0.16), porcelain)
    _atelier_sphere(mannequin_root, "RightShoulderJoint", Vector3(0.48, 3.62, 0), Vector3(0.17, 0.18, 0.16), porcelain)
    _atelier_capsule(mannequin_root, "LeftUpperArm", Vector3(-0.57, 3.30, 0), 0.115, 0.82, porcelain)
    _atelier_capsule(mannequin_root, "RightUpperArm", Vector3(0.57, 3.30, 0), 0.115, 0.82, porcelain)
    _atelier_sphere(mannequin_root, "LeftElbowJoint", Vector3(-0.62, 2.87, 0.01), Vector3(0.12, 0.13, 0.12), porcelain_shadow)
    _atelier_sphere(mannequin_root, "RightElbowJoint", Vector3(0.62, 2.87, 0.01), Vector3(0.12, 0.13, 0.12), porcelain_shadow)
    _atelier_capsule(mannequin_root, "LeftForearm", Vector3(-0.62, 2.55, 0.01), 0.095, 0.76, porcelain)
    _atelier_capsule(mannequin_root, "RightForearm", Vector3(0.62, 2.55, 0.01), 0.095, 0.76, porcelain)
    _atelier_sphere(mannequin_root, "LeftHand", Vector3(-0.62, 2.08, 0.01), Vector3(0.12, 0.19, 0.10), porcelain)
    _atelier_sphere(mannequin_root, "RightHand", Vector3(0.62, 2.08, 0.01), Vector3(0.12, 0.19, 0.10), porcelain)
    _atelier_capsule(mannequin_root, "LeftUpperLeg", Vector3(-0.19, 1.70, 0), 0.17, 1.02, porcelain)
    _atelier_capsule(mannequin_root, "RightUpperLeg", Vector3(0.19, 1.70, 0), 0.17, 1.02, porcelain)
    _atelier_sphere(mannequin_root, "LeftKneeJoint", Vector3(-0.19, 1.12, 0), Vector3(0.15, 0.16, 0.14), porcelain_shadow)
    _atelier_sphere(mannequin_root, "RightKneeJoint", Vector3(0.19, 1.12, 0), Vector3(0.15, 0.16, 0.14), porcelain_shadow)
    _atelier_capsule(mannequin_root, "LeftLowerLeg", Vector3(-0.19, 0.70, 0), 0.14, 1.05, porcelain)
    _atelier_capsule(mannequin_root, "RightLowerLeg", Vector3(0.19, 0.70, 0), 0.14, 1.05, porcelain)
    _atelier_sphere(mannequin_root, "LeftFoot", Vector3(-0.19, 0.12, 0.13), Vector3(0.16, 0.12, 0.30), porcelain_shadow)
    _atelier_sphere(mannequin_root, "RightFoot", Vector3(0.19, 0.12, 0.13), Vector3(0.16, 0.12, 0.30), porcelain_shadow)

    garment_inner = _atelier_sphere(mannequin_root, "InnerGarment", Vector3(0, 3.16, -0.015), Vector3(0.43, 0.70, 0.30), navy_material)
    var chest_trim := _atelier_box(mannequin_root, "ChestGoldTrim", Vector3(0, 3.63, -0.286), Vector3(0.64, 0.035, 0.025), gold_material)
    chest_trim.rotation.z = 0.0
    _atelier_box(mannequin_root, "BodiceCenterSeam", Vector3(0, 3.18, -0.315), Vector3(0.025, 0.78, 0.025), gold_material)
    for button_index in range(4):
        _atelier_sphere(mannequin_root, "BodiceButton" + str(button_index), Vector3(0, 3.43 - float(button_index) * 0.17, -0.34), Vector3(0.035, 0.035, 0.025), gold_material)
    var skirt_mesh := CylinderMesh.new()
    skirt_mesh.top_radius = 0.43
    skirt_mesh.bottom_radius = 0.86
    skirt_mesh.height = 2.35
    skirt_mesh.radial_segments = 48
    garment_outer = MeshInstance3D.new()
    garment_outer.name = "OuterSkirt"
    garment_outer.mesh = skirt_mesh
    garment_outer.material_override = burgundy_material
    garment_outer.position = Vector3(0, 1.52, -0.02)
    mannequin_root.add_child(garment_outer)
    for pleat_index in range(5):
        var pleat_x := -0.46 + float(pleat_index) * 0.23
        var pleat := _atelier_box(mannequin_root, "SkirtPleat" + str(pleat_index), Vector3(pleat_x, 1.48, -0.78), Vector3(0.018, 1.72, 0.018), gold_material)
        pleat.rotation.z = (float(pleat_index) - 2.0) * 0.035
    var front_panel_mesh := CylinderMesh.new()
    front_panel_mesh.top_radius = 0.34
    front_panel_mesh.bottom_radius = 0.68
    front_panel_mesh.height = 2.18
    front_panel_mesh.radial_segments = 48
    var front_panel := MeshInstance3D.new()
    front_panel.name = "FrontFabricPanel"
    front_panel.mesh = front_panel_mesh
    front_panel.material_override = navy_material
    front_panel.position = Vector3(0, 1.57, -0.105)
    mannequin_root.add_child(front_panel)
    _atelier_box(mannequin_root, "GoldWaistBand", Vector3(0, 2.34, -0.10), Vector3(0.98, 0.12, 0.10), gold_material)
    _atelier_box(mannequin_root, "FrontGoldSeam", Vector3(0, 1.58, -0.79), Vector3(0.025, 2.12, 0.025), gold_material)
    var hem_trim_mesh := TorusMesh.new()
    hem_trim_mesh.inner_radius = 0.82
    hem_trim_mesh.outer_radius = 0.87
    hem_trim_mesh.rings = 8
    hem_trim_mesh.ring_segments = 48
    var hem_trim := MeshInstance3D.new()
    hem_trim.name = "GoldHemTrim"
    hem_trim.mesh = hem_trim_mesh
    hem_trim.position = Vector3(0, 0.36, 0)
    hem_trim.material_override = gold_material
    mannequin_root.add_child(hem_trim)

    var camera := Camera3D.new()
    camera.name = "AtelierCamera"
    camera.position = Vector3(0, 2.45, 7.7)
    camera.look_at(Vector3(0, 2.35, 0), Vector3.UP)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 5.65
    world.add_child(camera)
    camera.current = true
    _update_3d_model()
    _update_3d_view()

func _atelier_material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    return material

func _atelier_sphere(parent: Node3D, node_name: String, at: Vector3, scale_value: Vector3, material: Material) -> MeshInstance3D:
    var mesh := SphereMesh.new()
    mesh.radial_segments = 32
    mesh.rings = 20
    mesh.radius = 0.5
    mesh.height = 1.0
    var instance := MeshInstance3D.new()
    instance.name = node_name
    instance.mesh = mesh
    instance.position = at
    instance.scale = scale_value * 2.0
    instance.material_override = material
    parent.add_child(instance)
    return instance

func _atelier_capsule(parent: Node3D, node_name: String, at: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = maxf(height, radius * 2.0)
    mesh.radial_segments = 24
    mesh.rings = 12
    var instance := MeshInstance3D.new()
    instance.name = node_name
    instance.mesh = mesh
    instance.position = at
    instance.material_override = material
    parent.add_child(instance)
    return instance

func _atelier_box(parent: Node3D, node_name: String, at: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    var instance := MeshInstance3D.new()
    instance.name = node_name
    instance.mesh = mesh
    instance.position = at
    instance.material_override = material
    parent.add_child(instance)
    return instance

func _update_3d_view() -> void:
    if not is_instance_valid(mannequin_root):
        return
    mannequin_root.rotation.y = [0.0, PI, -PI * 0.5, PI * 0.5][view_mode]

func _update_3d_model() -> void:
    if not is_instance_valid(mannequin_root):
        return
    mannequin_root.scale = Vector3(body_width, body_height, body_width)
    var left_arm := mannequin_root.get_node_or_null("LeftUpperArm") as Node3D
    var right_arm := mannequin_root.get_node_or_null("RightUpperArm") as Node3D
    var left_shoulder := mannequin_root.get_node_or_null("LeftShoulderJoint") as Node3D
    var right_shoulder := mannequin_root.get_node_or_null("RightShoulderJoint") as Node3D
    if left_arm:
        left_arm.position.x = -0.57 * shoulder_ratio
    if right_arm:
        right_arm.position.x = 0.57 * shoulder_ratio
    if left_shoulder:
        left_shoulder.position.x = -0.48 * shoulder_ratio
    if right_shoulder:
        right_shoulder.position.x = 0.48 * shoulder_ratio
    if is_instance_valid(garment_outer):
        garment_outer.scale.x = hip_ratio
        garment_outer.visible = layer_visible[0] or layer_visible[1] or layer_visible[2]
        var outer_material := _atelier_material(layer_colors[selected_layer], 0.62 if layer_materials[selected_layer] == 0 else 0.82, 0.0)
        garment_outer.material_override = outer_material
    if is_instance_valid(garment_inner):
        garment_inner.visible = layer_visible[0]
        garment_inner.scale.x = waist_ratio
        garment_inner.material_override = _atelier_material(layer_colors[0], 0.88)
    var chest_trim := mannequin_root.get_node_or_null("ChestGoldTrim") as MeshInstance3D
    if is_instance_valid(chest_trim):
        chest_trim.visible = layer_visible[0]
    var center_seam := mannequin_root.get_node_or_null("BodiceCenterSeam") as MeshInstance3D
    if is_instance_valid(center_seam):
        center_seam.visible = layer_visible[0]
    for button_index in range(4):
        var button_node := mannequin_root.get_node_or_null("BodiceButton" + str(button_index)) as MeshInstance3D
        if is_instance_valid(button_node):
            button_node.visible = layer_visible[0]
    for pleat_index in range(5):
        var pleat_node := mannequin_root.get_node_or_null("SkirtPleat" + str(pleat_index)) as MeshInstance3D
        if is_instance_valid(pleat_node):
            pleat_node.visible = layer_visible[0] or layer_visible[1] or layer_visible[2]

func _draw_stage() -> void:
    if not is_instance_valid(stage):
        return
    if is_instance_valid(atelier_viewport):
        return
    var s := stage.size
    stage.draw_rect(Rect2(Vector2.ZERO, s), Color("#30232a"))
    # Mampostería y arco del salón del castillo.
    for row in range(9):
        for col in range(6):
            var offset := s.x * 0.07 if row % 2 == 1 else 0.0
            var r := Rect2(Vector2(col * s.x / 6.0 - offset, row * s.y / 9.0), Vector2(s.x / 6.0 - 2.0, s.y / 9.0 - 2.0))
            stage.draw_rect(r, Color("#3d2a30"))
            stage.draw_rect(r, Color("#654448"), false, 1.0)
    # Arco decorativo sin marco rectangular superpuesto sobre el figurín.
    stage.draw_arc(Vector2(s.x * 0.5, s.y * 0.34), s.x * 0.39, PI, TAU, 64, Color("#b08a55"), 3.0)
    stage.draw_rect(Rect2(0, s.y * 0.86, s.x, s.y * 0.14), Color("#21191e"))
    # Estandartes y antorchas laterales.
    for x in [s.x * 0.12, s.x * 0.76]:
        var banner := PackedVector2Array([Vector2(x, s.y * 0.13), Vector2(x + s.x * 0.12, s.y * 0.13), Vector2(x + s.x * 0.12, s.y * 0.32), Vector2(x + s.x * 0.06, s.y * 0.28), Vector2(x, s.y * 0.32)])
        stage.draw_colored_polygon(banner, Color("#5b1730"))
        stage.draw_polyline(banner + PackedVector2Array([banner[0]]), GOLD, 2.0, true)
        stage.draw_line(Vector2(x - 3, s.y * 0.12), Vector2(x + s.x * 0.13, s.y * 0.12), GOLD, 4.0)
        stage.draw_circle(Vector2(x + s.x * 0.06, s.y * 0.21), 5.0, Color("#c9a15d"))
    for x in [s.x * 0.07, s.x * 0.93]:
        stage.draw_line(Vector2(x, s.y * 0.42), Vector2(x, s.y * 0.53), Color("#6c4932"), 5.0)
        stage.draw_colored_polygon(PackedVector2Array([Vector2(x - 9, s.y * 0.43), Vector2(x, s.y * 0.38), Vector2(x + 9, s.y * 0.43)]), Color("#e5a64a"))
        stage.draw_colored_polygon(PackedVector2Array([Vector2(x - 4, s.y * 0.425), Vector2(x, s.y * 0.39), Vector2(x + 4, s.y * 0.425)]), Color("#fff0a5"))

    var cx := s.x * 0.5
    var fit := minf(s.y / 650.0, s.x / 330.0)
    var sy := body_height
    var sx := body_width
    var top := s.y * 0.10 + (s.y * 0.72 - 590.0 * fit * sy) * 0.5
    var shoulder := 55.0 * fit * sx * shoulder_ratio
    var waist := 34.0 * fit * sx * waist_ratio
    var hip := 49.0 * fit * sx * hip_ratio
    var head_w := 19.0 * fit * sx
    var head_h := 26.0 * fit * sy
    var neck_y := top + 58.0 * fit * sy
    var shoulder_y := top + 92.0 * fit * sy
    var waist_y := top + 235.0 * fit * sy
    var hip_y := top + 305.0 * fit * sy
    var hem_y := top + 525.0 * fit * sy
    var ankle_y := top + 585.0 * fit * sy
    var profile := view_mode >= 2
    if profile:
        shoulder *= 0.43
        waist *= 0.48
        hip *= 0.44
        head_w *= 0.60

    var head_center := Vector2(cx, top + 27.0 * fit * sy)
    # Cabeza de maniquí de atelier: cráneo, sienes y mandíbula modelados en porcelana.
    var head_outline := PackedVector2Array([
        head_center + Vector2(0.0, -head_h),
        head_center + Vector2(head_w * 0.62, -head_h * 0.88),
        head_center + Vector2(head_w * 0.96, -head_h * 0.48),
        head_center + Vector2(head_w, -head_h * 0.05),
        head_center + Vector2(head_w * 0.88, head_h * 0.42),
        head_center + Vector2(head_w * 0.58, head_h * 0.76),
        head_center + Vector2(head_w * 0.25, head_h * 0.96),
        head_center + Vector2(0.0, head_h),
        head_center + Vector2(-head_w * 0.25, head_h * 0.96),
        head_center + Vector2(-head_w * 0.58, head_h * 0.76),
        head_center + Vector2(-head_w * 0.88, head_h * 0.42),
        head_center + Vector2(-head_w, -head_h * 0.05),
        head_center + Vector2(-head_w * 0.96, -head_h * 0.48),
        head_center + Vector2(-head_w * 0.62, -head_h * 0.88)
    ])
    stage.draw_colored_polygon(head_outline, Color("#eee8dc"))
    stage.draw_polyline(head_outline + PackedVector2Array([head_outline[0]]), Color("#b99a68"), 1.7 * fit, true)
    # Planos laterales y luz frontal: busto esculpido, sin rasgos faciales.
    stage.draw_colored_polygon(PackedVector2Array([
        head_center + Vector2(0.0, -head_h * 0.84),
        head_center + Vector2(head_w * 0.60, -head_h * 0.72),
        head_center + Vector2(head_w * 0.82, head_h * 0.38),
        head_center + Vector2(head_w * 0.28, head_h * 0.86),
        head_center + Vector2(0.0, head_h * 0.92)
    ]), Color("#d5cabb"))
    stage.draw_line(head_center + Vector2(-head_w * 0.42, -head_h * 0.62), head_center + Vector2(-head_w * 0.58, head_h * 0.42), Color("#fffaf0"), 1.6 * fit)
    if not profile:
        for sign in [-1.0, 1.0]:
            var ear_center := head_center + Vector2(sign * head_w * 0.96, head_h * 0.04)
            stage.draw_circle(ear_center, 3.4 * fit, Color("#e5ddcf"))
            stage.draw_arc(ear_center, 3.4 * fit, 0.0, TAU, 16, Color("#b99a68"), 0.8 * fit)
    # Silueta continua, lisa y sin anatomía sexual.
    var body := PackedVector2Array([
        Vector2(cx - 12.0 * fit, neck_y), Vector2(cx - shoulder * 0.78, shoulder_y - 8.0 * fit),
        Vector2(cx - shoulder, shoulder_y + 40.0 * fit), Vector2(cx - waist, waist_y),
        Vector2(cx - hip, hip_y), Vector2(cx - 19.0 * fit, ankle_y),
        Vector2(cx - 6.0 * fit, ankle_y), Vector2(cx - 5.0 * fit, hip_y + 30.0 * fit),
        Vector2(cx + 5.0 * fit, hip_y + 30.0 * fit), Vector2(cx + 6.0 * fit, ankle_y),
        Vector2(cx + 19.0 * fit, ankle_y), Vector2(cx + hip, hip_y),
        Vector2(cx + waist, waist_y), Vector2(cx + shoulder, shoulder_y + 40.0 * fit),
        Vector2(cx + shoulder * 0.78, shoulder_y - 8.0 * fit), Vector2(cx + 12.0 * fit, neck_y)
    ])
    if view_mode == 1:
        stage.draw_colored_polygon(body, Color("#d8d0c4"))
        stage.draw_polyline(body + PackedVector2Array([body[0]]), Color("#b9a27c"), 1.5 * fit, true)
        stage.draw_line(Vector2(cx, neck_y), Vector2(cx, ankle_y - 10.0 * fit), Color("#b4a48d"), 1.2 * fit)
    elif profile:
        var shift := -1.0 if view_mode == 2 else 1.0
        var side := PackedVector2Array([
            Vector2(cx - 8.0 * fit * shift, neck_y), Vector2(cx - 18.0 * fit * shift, shoulder_y),
            Vector2(cx - 15.0 * fit * shift, waist_y), Vector2(cx - 20.0 * fit * shift, hip_y),
            Vector2(cx - 12.0 * fit * shift, ankle_y), Vector2(cx + 12.0 * fit * shift, ankle_y),
            Vector2(cx + 18.0 * fit * shift, hip_y), Vector2(cx + 14.0 * fit * shift, waist_y),
            Vector2(cx + 18.0 * fit * shift, shoulder_y), Vector2(cx + 8.0 * fit * shift, neck_y)
        ])
        stage.draw_colored_polygon(side, Color("#e8e0d4"))
        stage.draw_polyline(side + PackedVector2Array([side[0]]), Color("#b9a27c"), 1.5 * fit, true)
    else:
        stage.draw_colored_polygon(body, Color("#e8e0d4"))
        stage.draw_polyline(body + PackedVector2Array([body[0]]), Color("#b9a27c"), 1.5 * fit, true)

    if not profile:
        for sign in [-1.0, 1.0]:
            var shoulder_point := Vector2(cx + sign * shoulder * 0.88, shoulder_y + 7.0 * fit)
            var elbow := Vector2(cx + sign * (shoulder + 18.0 * fit), top + 255.0 * fit * sy)
            var wrist := Vector2(cx + sign * (shoulder + 12.0 * fit), top + 335.0 * fit * sy)
            var upper_arm := PackedVector2Array([
                shoulder_point + Vector2(-sign * 7.0 * fit, -5.0 * fit),
                shoulder_point + Vector2(sign * 7.0 * fit, -5.0 * fit),
                elbow + Vector2(sign * 6.0 * fit, -5.0 * fit),
                elbow + Vector2(sign * 5.0 * fit, 5.0 * fit),
                shoulder_point + Vector2(sign * 4.0 * fit, 9.0 * fit)
            ])
            stage.draw_colored_polygon(upper_arm, Color("#e8e0d4"))
            stage.draw_polyline(upper_arm + PackedVector2Array([upper_arm[0]]), Color("#bcb3a7"), 0.9 * fit, true)
            stage.draw_line(shoulder_point + Vector2(-sign * 2.0 * fit, 0.0), elbow + Vector2(-sign * 2.0 * fit, -2.0 * fit), Color("#fffaf0"), 1.5 * fit)
            stage.draw_circle(elbow, 6.0 * fit, Color("#e8e0d4"))
            stage.draw_arc(elbow, 6.0 * fit, 0.0, TAU, 20, Color("#bcb3a7"), 0.9 * fit)
            var forearm := PackedVector2Array([
                elbow + Vector2(-sign * 5.0 * fit, -2.0 * fit),
                elbow + Vector2(sign * 5.0 * fit, -2.0 * fit),
                wrist + Vector2(sign * 4.0 * fit, 2.0 * fit),
                wrist + Vector2(sign * 3.0 * fit, 8.0 * fit),
                wrist + Vector2(-sign * 4.0 * fit, 8.0 * fit),
                wrist + Vector2(-sign * 5.0 * fit, 2.0 * fit)
            ])
            stage.draw_colored_polygon(forearm, Color("#e8e0d4"))
            stage.draw_polyline(forearm + PackedVector2Array([forearm[0]]), Color("#bcb3a7"), 0.9 * fit, true)
            stage.draw_line(elbow + Vector2(-sign * 1.5 * fit, 1.0 * fit), wrist + Vector2(-sign * 1.0 * fit, 4.0 * fit), Color("#fffaf0"), 1.2 * fit)
            stage.draw_circle(wrist, 5.0 * fit, Color("#e8e0d4"))

    # Acabado de figurín: cuello, hombros, articulaciones, manos y luces de porcelana.
    _draw_mannequin_finish(cx, top, fit, sy, shoulder, waist, hip, neck_y, shoulder_y, waist_y, hip_y, ankle_y, profile)

    # Prendas dibujadas de dentro hacia fuera: base, sobretúnica y manto.
    if layer_visible[0] and not profile:
        var base := PackedVector2Array([
            Vector2(cx - shoulder * 0.82, shoulder_y), Vector2(cx - 16.0 * fit, neck_y + 8.0 * fit),
            Vector2(cx + 16.0 * fit, neck_y + 8.0 * fit), Vector2(cx + shoulder * 0.82, shoulder_y),
            Vector2(cx + waist * 1.10, waist_y), Vector2(cx + hip * 1.55, hem_y),
            Vector2(cx - hip * 1.55, hem_y), Vector2(cx - waist * 1.10, waist_y)
        ])
        if layer_cuts[0] == 1:
            base[4].x = cx + hip * 1.85
            base[5].x = cx + hip * 2.05
            base[6].x = cx - hip * 2.05
            base[7].x = cx - hip * 1.85
        elif layer_cuts[0] == 2:
            base[4].x = cx + waist * 0.88
            base[5].x = cx + hip * 1.25
            base[6].x = cx - hip * 1.25
            base[7].x = cx - waist * 0.88
        elif layer_cuts[0] == 3:
            base[5].x = cx + hip * 2.15
            base[6].x = cx - hip * 2.15
        stage.draw_colored_polygon(base, layer_colors[0])
        stage.draw_polyline(base + PackedVector2Array([base[0]]), GOLD, 1.8 * fit, true)
        for f in [-0.8, -0.4, 0.0, 0.4, 0.8]:
            stage.draw_line(Vector2(cx + f * waist, waist_y), Vector2(cx + f * hip * 1.4, hem_y - 3.0 * fit), layer_colors[0].lightened(0.24), 1.2 * fit)
        _draw_fabric_texture(0, cx, waist_y, hem_y, hip * 1.35, fit)
        _draw_garment_details(0, cx, shoulder, waist, neck_y, shoulder_y, waist_y, fit, false)
        _draw_belt(0, cx, waist_y, waist, fit, false)
        if layer_lacing[0]:
            _draw_lacing(cx, shoulder, waist, neck_y, waist_y, fit, false)
        if layer_embroidery[0]:
            _draw_embroidery_column(cx, waist_y + 18.0 * fit, hem_y - 18.0 * fit, 5, 7.0 * fit)
    if layer_visible[1] and not profile:
        var tunic := PackedVector2Array([
            Vector2(cx - shoulder * 0.72, shoulder_y + 3.0 * fit), Vector2(cx - 14.0 * fit, neck_y + 12.0 * fit),
            Vector2(cx + 14.0 * fit, neck_y + 12.0 * fit), Vector2(cx + shoulder * 0.72, shoulder_y + 3.0 * fit),
            Vector2(cx + waist * 1.02, waist_y), Vector2(cx + hip * 1.28, hem_y - 25.0 * fit),
            Vector2(cx - hip * 1.28, hem_y - 25.0 * fit), Vector2(cx - waist * 1.02, waist_y)
        ])
        if layer_cuts[1] == 1:
            tunic[4].x = cx + waist * 1.30
            tunic[5].x = cx + hip * 1.65
            tunic[6].x = cx - hip * 1.65
            tunic[7].x = cx - waist * 1.30
        elif layer_cuts[1] == 2:
            tunic[4].x = cx + waist * 0.82
            tunic[5].x = cx + hip * 1.12
            tunic[6].x = cx - hip * 1.12
            tunic[7].x = cx - waist * 0.82
        elif layer_cuts[1] == 3:
            tunic[5].x = cx + hip * 1.9
            tunic[6].x = cx - hip * 1.9
        stage.draw_colored_polygon(tunic, layer_colors[1])
        stage.draw_polyline(tunic + PackedVector2Array([tunic[0]]), Color("#d9bd85"), 1.8 * fit, true)
        stage.draw_line(Vector2(cx - waist, waist_y), Vector2(cx + waist, waist_y), GOLD, 4.0 * fit)
        _draw_fabric_texture(1, cx, waist_y, hem_y - 25.0 * fit, hip * 1.12, fit)
        _draw_garment_details(1, cx, shoulder * 0.88, waist, neck_y, shoulder_y, waist_y, fit, false)
        _draw_belt(1, cx, waist_y, waist, fit, false)
        if layer_lacing[1]:
            _draw_lacing(cx, shoulder, waist, neck_y, waist_y, fit, false)
        for i in range(5):
            stage.draw_circle(Vector2(cx, neck_y + (55.0 + i * 19.0) * fit), 2.0 * fit, Color("#e8d09d"))
        if layer_embroidery[1]:
            _draw_embroidery_column(cx, neck_y + 72.0 * fit, waist_y - 12.0 * fit, 4, 5.0 * fit)
            stage.draw_line(Vector2(cx - waist * 0.95, waist_y + 9.0 * fit), Vector2(cx + waist * 0.95, waist_y + 9.0 * fit), GOLD, 1.5 * fit)
    if layer_visible[2] and not profile:
        var cape := PackedVector2Array([
            Vector2(cx - shoulder * 0.85, shoulder_y), Vector2(cx - shoulder * 0.42, shoulder_y - 7.0 * fit),
            Vector2(cx, shoulder_y + 15.0 * fit), Vector2(cx + shoulder * 0.42, shoulder_y - 7.0 * fit),
            Vector2(cx + shoulder * 0.85, shoulder_y), Vector2(cx + hip * 1.62, hem_y + 8.0 * fit),
            Vector2(cx - hip * 1.62, hem_y + 8.0 * fit)
        ])
        if layer_cuts[2] == 1:
            cape[5].x = cx + hip * 2.0
            cape[6].x = cx - hip * 2.0
        elif layer_cuts[2] == 2:
            cape[5].x = cx + hip * 1.25
            cape[6].x = cx - hip * 1.25
        elif layer_cuts[2] == 3:
            cape[5].x = cx + hip * 2.25
            cape[6].x = cx - hip * 2.25
        stage.draw_colored_polygon(cape, layer_colors[2])
        stage.draw_polyline(cape + PackedVector2Array([cape[0]]), GOLD, 2.0 * fit, true)
        _draw_fabric_texture(2, cx, shoulder_y + 15.0 * fit, hem_y, hip * 1.48, fit)
        _draw_garment_details(2, cx, shoulder * 0.92, waist, neck_y, shoulder_y, waist_y, fit, false)
        _draw_belt(2, cx, waist_y, waist, fit, false)
        if layer_lacing[2]:
            _draw_lacing(cx, shoulder, waist, neck_y, waist_y, fit, false)
        if hood_enabled:
            _draw_hood(cx, shoulder, neck_y, shoulder_y, fit, false)
        for f in [-0.7, -0.35, 0.35, 0.7]:
            stage.draw_line(Vector2(cx + f * shoulder, shoulder_y + 12.0 * fit), Vector2(cx + f * hip * 1.4, hem_y), layer_colors[2].lightened(0.22), 1.2 * fit)
        if layer_embroidery[2]:
            _draw_hem_motif(cx, hem_y - 7.0 * fit, hip * 1.48, 11, 5.0 * fit)

    if profile:
        var direction := -1.0 if view_mode == 2 else 1.0
        var edge := cx + direction * 17.0 * fit
        if layer_visible[0]:
            var side_base := PackedVector2Array([
                Vector2(edge - direction * 13.0 * fit, neck_y + 12.0 * fit),
                Vector2(edge + direction * 13.0 * fit, neck_y + 12.0 * fit),
                Vector2(edge + direction * 20.0 * fit, waist_y),
                Vector2(edge + direction * 25.0 * fit, hem_y),
                Vector2(edge - direction * 25.0 * fit, hem_y),
                Vector2(edge - direction * 18.0 * fit, waist_y)
            ])
            stage.draw_colored_polygon(side_base, layer_colors[0])
            stage.draw_polyline(side_base + PackedVector2Array([side_base[0]]), GOLD, 1.7 * fit, true)
            _draw_fabric_texture(0, edge, waist_y, hem_y, 22.0 * fit, fit)
            _draw_garment_details(0, edge, 18.0 * fit, 18.0 * fit, neck_y, shoulder_y, waist_y, fit, true)
            _draw_belt(0, edge, waist_y, 18.0 * fit, fit, true)
            if layer_embroidery[0]:
                _draw_embroidery_column(edge, waist_y + 18.0 * fit, hem_y - 18.0 * fit, 4, 4.0 * fit)
        if layer_visible[1]:
            var side_tunic := PackedVector2Array([
                Vector2(edge - direction * 11.0 * fit, neck_y + 17.0 * fit),
                Vector2(edge + direction * 11.0 * fit, neck_y + 17.0 * fit),
                Vector2(edge + direction * 17.0 * fit, waist_y),
                Vector2(edge + direction * 20.0 * fit, hem_y - 24.0 * fit),
                Vector2(edge - direction * 20.0 * fit, hem_y - 24.0 * fit),
                Vector2(edge - direction * 15.0 * fit, waist_y)
            ])
            stage.draw_colored_polygon(side_tunic, layer_colors[1])
            stage.draw_polyline(side_tunic + PackedVector2Array([side_tunic[0]]), Color("#d9bd85"), 1.7 * fit, true)
            _draw_fabric_texture(1, edge, waist_y, hem_y - 24.0 * fit, 18.0 * fit, fit)
            _draw_garment_details(1, edge, 16.0 * fit, 16.0 * fit, neck_y, shoulder_y, waist_y, fit, true)
            _draw_belt(1, edge, waist_y, 16.0 * fit, fit, true)
            if layer_embroidery[1]:
                _draw_embroidery_column(edge, neck_y + 72.0 * fit, waist_y - 12.0 * fit, 3, 3.5 * fit)
        if layer_visible[2]:
            var side_cape := PackedVector2Array([
                Vector2(edge - direction * 15.0 * fit, shoulder_y),
                Vector2(edge + direction * 15.0 * fit, shoulder_y),
                Vector2(edge + direction * 34.0 * fit, hem_y + 8.0 * fit),
                Vector2(edge - direction * 34.0 * fit, hem_y + 8.0 * fit)
            ])
            stage.draw_colored_polygon(side_cape, layer_colors[2])
            stage.draw_polyline(side_cape + PackedVector2Array([side_cape[0]]), GOLD, 1.8 * fit, true)
            _draw_fabric_texture(2, edge, shoulder_y + 15.0 * fit, hem_y, 30.0 * fit, fit)
            _draw_garment_details(2, edge, 20.0 * fit, 20.0 * fit, neck_y, shoulder_y, waist_y, fit, true)
            _draw_belt(2, edge, waist_y, 20.0 * fit, fit, true)
            if hood_enabled:
                _draw_hood(edge, 20.0 * fit, neck_y, shoulder_y, fit, true)
            if layer_embroidery[2]:
                _draw_hem_motif(edge, hem_y - 7.0 * fit, 25.0 * fit, 5, 3.5 * fit)
    # Resaltado visual de la pieza corporal seleccionada en la barra izquierda.
    var focus_color := Color("#f0c879")
    match selected_part:
        "CABEZA":
            stage.draw_arc(Vector2(cx, top + 27.0 * fit * sy), 29.0 * fit, 0.0, TAU, 48, focus_color, 3.0 * fit)
        "TORSO":
            stage.draw_rect(Rect2(cx - shoulder * 0.82, shoulder_y - 4.0 * fit, shoulder * 1.64, waist_y - shoulder_y + 8.0 * fit), focus_color, false, 3.0 * fit)
        "BRAZOS":
            for sign in [-1.0, 1.0]:
                stage.draw_line(Vector2(cx + sign * shoulder * 0.9, shoulder_y), Vector2(cx + sign * (shoulder + 18.0 * fit), top + 335.0 * fit * sy), focus_color, 4.0 * fit)
        "CINTURA":
            stage.draw_rect(Rect2(cx - waist * 1.2, waist_y - 10.0 * fit, waist * 2.4, 24.0 * fit), focus_color, false, 3.0 * fit)
        "CADERA":
            stage.draw_rect(Rect2(cx - hip * 1.3, hip_y - 12.0 * fit, hip * 2.6, 45.0 * fit), focus_color, false, 3.0 * fit)
        "PIERNAS":
            stage.draw_line(Vector2(cx - 12.0 * fit, hip_y + 20.0 * fit), Vector2(cx - 12.0 * fit, ankle_y), focus_color, 3.0 * fit)
            stage.draw_line(Vector2(cx + 12.0 * fit, hip_y + 20.0 * fit), Vector2(cx + 12.0 * fit, ankle_y), focus_color, 3.0 * fit)
        "PIES":
            stage.draw_rect(Rect2(cx - 25.0 * fit, ankle_y - 2.0 * fit, 50.0 * fit, 22.0 * fit), focus_color, false, 3.0 * fit)
    # Pies de porcelana: empeine, talón y dedos definidos, visibles bajo el bajo de la prenda.
    if not profile:
        for sign in [-1.0, 1.0]:
            var foot_x: float = cx + sign * 12.0 * fit
            var foot := PackedVector2Array([
                Vector2(foot_x - 8.0 * fit, ankle_y - 2.0 * fit),
                Vector2(foot_x + 7.0 * fit, ankle_y - 2.0 * fit),
                Vector2(foot_x + 8.0 * fit, ankle_y + 15.0 * fit),
                Vector2(foot_x + 16.0 * fit, ankle_y + 22.0 * fit),
                Vector2(foot_x + 14.0 * fit, ankle_y + 28.0 * fit),
                Vector2(foot_x - 12.0 * fit, ankle_y + 28.0 * fit),
                Vector2(foot_x - 16.0 * fit, ankle_y + 23.0 * fit),
                Vector2(foot_x - 8.0 * fit, ankle_y + 14.0 * fit)
            ])
            stage.draw_colored_polygon(foot, Color("#eee8dc"))
            stage.draw_polyline(foot + PackedVector2Array([foot[0]]), Color("#b99a68"), 1.1 * fit, true)
            stage.draw_line(Vector2(foot_x - 3.0 * fit, ankle_y + 2.0 * fit), Vector2(foot_x - 4.0 * fit, ankle_y + 21.0 * fit), Color("#fffaf0"), 1.1 * fit)
            stage.draw_arc(Vector2(foot_x + 1.0 * fit, ankle_y + 23.0 * fit), 8.0 * fit, 0.1, PI - 0.1, 16, Color("#c8bcae"), 0.8 * fit)
    else:
        var foot_direction := -1.0 if view_mode == 2 else 1.0
        var foot_side := PackedVector2Array([
            Vector2(cx - 8.0 * fit, ankle_y - 3.0 * fit),
            Vector2(cx + 8.0 * fit, ankle_y - 3.0 * fit),
            Vector2(cx + 11.0 * fit, ankle_y + 14.0 * fit),
            Vector2(cx + foot_direction * 22.0 * fit, ankle_y + 23.0 * fit),
            Vector2(cx + foot_direction * 20.0 * fit, ankle_y + 28.0 * fit),
            Vector2(cx - 8.0 * fit, ankle_y + 27.0 * fit)
        ])
        stage.draw_colored_polygon(foot_side, Color("#eee8dc"))
        stage.draw_polyline(foot_side + PackedVector2Array([foot_side[0]]), Color("#b99a68"), 1.1 * fit, true)
    stage.draw_line(Vector2(cx - s.x * 0.28, ankle_y + 12.0 * fit), Vector2(cx + s.x * 0.28, ankle_y + 12.0 * fit), Color(0.05, 0.03, 0.04, 0.7), 5.0 * fit)

func _draw_mannequin_finish(cx: float, top: float, scale: float, sy: float, shoulder: float, waist: float, hip: float, neck_y: float, shoulder_y: float, waist_y: float, hip_y: float, ankle_y: float, profile: bool) -> void:
    var porcelain := Color("#eee8dc")
    var shade := Color("#bcb3a7")
    var highlight := Color("#fffaf0")
    var joint_radius := 7.0 * scale
    var neck_width := 10.0 * scale
    # Cuello con transición suave hacia hombros.
    var neck := PackedVector2Array([
        Vector2(cx - neck_width, neck_y - 8.0 * scale),
        Vector2(cx + neck_width, neck_y - 8.0 * scale),
        Vector2(cx + 13.0 * scale, shoulder_y - 3.0 * scale),
        Vector2(cx + shoulder * 0.34, shoulder_y + 3.0 * scale),
        Vector2(cx - shoulder * 0.34, shoulder_y + 3.0 * scale),
        Vector2(cx - 13.0 * scale, shoulder_y - 3.0 * scale)
    ])
    stage.draw_colored_polygon(neck, porcelain)
    stage.draw_polyline(neck + PackedVector2Array([neck[0]]), shade, 1.0 * scale, true)
    stage.draw_line(Vector2(cx - neck_width * 0.55, neck_y), Vector2(cx - neck_width * 0.45, shoulder_y - 4.0 * scale), highlight, 1.4 * scale)
    if not profile:
        # Clavículas y planos de hombros: líneas sutiles, sin rasgos sexuales.
        stage.draw_arc(Vector2(cx - shoulder * 0.34, shoulder_y + 2.0 * scale), shoulder * 0.32, PI * 1.08, PI * 1.92, 24, shade, 1.1 * scale)
        stage.draw_arc(Vector2(cx + shoulder * 0.34, shoulder_y + 2.0 * scale), shoulder * 0.32, PI * 1.08, PI * 1.92, 24, shade, 1.1 * scale)
        stage.draw_line(Vector2(cx, shoulder_y + 8.0 * scale), Vector2(cx, waist_y - 12.0 * scale), Color("#d1c8bb"), 1.0 * scale)
        # Planos escultóricos del torso y abdomen, discretos para un maniquí de sastrería.
        stage.draw_arc(Vector2(cx - shoulder * 0.25, shoulder_y + 34.0 * scale), shoulder * 0.20, PI * 1.08, PI * 1.92, 20, Color("#c9c0b4"), 1.0 * scale)
        stage.draw_arc(Vector2(cx + shoulder * 0.25, shoulder_y + 34.0 * scale), shoulder * 0.20, PI * 1.08, PI * 1.92, 20, Color("#c9c0b4"), 1.0 * scale)
        stage.draw_line(Vector2(cx - waist * 0.72, waist_y - 28.0 * scale), Vector2(cx - waist * 0.48, waist_y + 4.0 * scale), shade, 1.0 * scale)
        stage.draw_line(Vector2(cx + waist * 0.72, waist_y - 28.0 * scale), Vector2(cx + waist * 0.48, waist_y + 4.0 * scale), shade, 1.0 * scale)
        stage.draw_arc(Vector2(cx, waist_y - 6.0 * scale), waist * 0.46, 0.12, PI - 0.12, 24, highlight, 1.0 * scale)
        stage.draw_arc(Vector2(cx, hip_y - 4.0 * scale), hip * 0.72, PI * 1.05, PI * 1.95, 24, Color("#c9c0b4"), 1.0 * scale)
        # Contorno de piernas y articulaciones visibles debajo de las prendas.
        var knee_y := lerpf(hip_y, ankle_y, 0.52)
        for sign in [-1.0, 1.0]:
            var leg_x: float = cx + sign * 12.0 * scale
            stage.draw_arc(Vector2(leg_x, knee_y), 7.0 * scale, 0.0, TAU, 24, shade, 1.0 * scale)
            stage.draw_line(Vector2(leg_x - 3.0 * scale, knee_y + 8.0 * scale), Vector2(leg_x - 2.0 * scale, ankle_y - 5.0 * scale), highlight, 1.2 * scale)
            stage.draw_line(Vector2(leg_x + 4.0 * scale, knee_y + 8.0 * scale), Vector2(leg_x + 3.0 * scale, ankle_y - 5.0 * scale), shade, 1.0 * scale)
    else:
        var side_x := cx + (10.0 if view_mode == 3 else -10.0) * scale
        stage.draw_line(Vector2(side_x, shoulder_y + 12.0 * scale), Vector2(side_x, waist_y - 10.0 * scale), shade, 1.2 * scale)
        stage.draw_arc(Vector2(side_x, hip_y + 8.0 * scale), 9.0 * scale, 0.0, TAU, 24, shade, 1.0 * scale)
    # Brazos con hombro, codo, muñeca y manos de forma definida.
    if not profile:
        for sign in [-1.0, 1.0]:
            var shoulder_point := Vector2(cx + sign * shoulder * 0.88, shoulder_y + 7.0 * scale)
            var elbow := Vector2(cx + sign * (shoulder + 18.0 * scale), top + 255.0 * scale * sy)
            var wrist := Vector2(cx + sign * (shoulder + 12.0 * scale), top + 335.0 * scale * sy)
            stage.draw_circle(shoulder_point, 10.0 * scale, porcelain)
            stage.draw_arc(shoulder_point, 10.0 * scale, 0.0, TAU, 24, shade, 1.0 * scale)
            stage.draw_circle(elbow, joint_radius, porcelain)
            stage.draw_arc(elbow, joint_radius, 0.0, TAU, 24, shade, 1.0 * scale)
            stage.draw_circle(wrist, 5.0 * scale, porcelain)
            var palm := PackedVector2Array([
                wrist + Vector2(-5.0 * scale, -2.0 * scale),
                wrist + Vector2(5.0 * scale, -2.0 * scale),
                wrist + Vector2(6.0 * scale, 12.0 * scale),
                wrist + Vector2(3.0 * scale, 19.0 * scale),
                wrist + Vector2(-4.0 * scale, 18.0 * scale),
                wrist + Vector2(-6.0 * scale, 10.0 * scale)
            ])
            stage.draw_colored_polygon(palm, porcelain)
            stage.draw_polyline(palm + PackedVector2Array([palm[0]]), shade, 1.0 * scale, true)
            for finger in range(4):
                var fx := wrist.x + (-4.0 + float(finger) * 2.6) * scale
                var finger_length := (10.0 if finger == 1 or finger == 2 else 7.0) * scale
                stage.draw_line(Vector2(fx, wrist.y + 13.0 * scale), Vector2(fx + sign * 0.8 * scale, wrist.y + 13.0 * scale + finger_length), shade, 0.8 * scale)
            stage.draw_line(wrist + Vector2(-3.0 * scale, 2.0 * scale), wrist + Vector2(3.0 * scale, 2.0 * scale), highlight, 1.0 * scale)
            # Pulgar separado y nudillos para evitar el aspecto de bloque.
            stage.draw_line(wrist + Vector2(sign * 4.0 * scale, 5.0 * scale), wrist + Vector2(sign * 10.0 * scale, 10.0 * scale), shade, 1.0 * scale)
            stage.draw_arc(wrist + Vector2(0.0, 13.0 * scale), 3.0 * scale, 0.0, PI, 12, highlight, 0.7 * scale)

func _draw_belt(layer_index: int, center_x: float, y: float, half_width: float, scale: float, profile: bool) -> void:
    var style: int = layer_belts[layer_index]
    if style == 0:
        return
    var width: float = [0.0, 5.0, 11.0, 8.0][style] * scale
    var span: float = half_width * ([0.0, 1.08, 1.22, 1.15][style])
    var leather := Color("#513323") if style != 3 else Color("#38252b")
    if profile:
        var band := Rect2(center_x - 3.0 * scale, y - width * 0.5, 9.0 * scale, width)
        stage.draw_rect(band, leather)
        stage.draw_rect(band, GOLD, false, 1.0 * scale)
        stage.draw_rect(Rect2(center_x, y - 2.5 * scale, 4.0 * scale, 5.0 * scale), GOLD)
    else:
        var band := Rect2(center_x - span, y - width * 0.5, span * 2.0, width)
        stage.draw_rect(band, leather)
        stage.draw_rect(band, GOLD, false, 1.0 * scale)
        var buckle := Rect2(center_x - 5.0 * scale, y - 5.0 * scale, 10.0 * scale, 10.0 * scale)
        stage.draw_rect(buckle, GOLD, false, 2.0 * scale)
        stage.draw_circle(Vector2(center_x, y), 1.8 * scale, Color("#f5dfad"))
        if style == 3:
            for sign in [-1.0, 1.0]:
                for i in range(3):
                    stage.draw_circle(Vector2(center_x + sign * (12.0 + i * 7.0) * scale, y), 1.5 * scale, Color("#e5c17d"))

func _draw_lacing(center_x: float, shoulder: float, waist: float, neck_y: float, waist_y: float, scale: float, profile: bool) -> void:
    # Corsetería medieval: refuerzos, ojales metálicos y cordón cruzado.
    if profile:
        var edge_x := center_x + 7.0 * scale
        stage.draw_line(Vector2(edge_x, neck_y + 28.0 * scale), Vector2(edge_x, waist_y - 8.0 * scale), Color("#3b2020"), 2.0 * scale)
        return
    var top_y := neck_y + 30.0 * scale
    var bottom_y := waist_y - 9.0 * scale
    var half := minf(waist * 0.48, shoulder * 0.34)
    var left_x := center_x - half
    var right_x := center_x + half
    stage.draw_line(Vector2(left_x, top_y), Vector2(left_x, bottom_y), Color("#d8b978"), 2.0 * scale)
    stage.draw_line(Vector2(right_x, top_y), Vector2(right_x, bottom_y), Color("#d8b978"), 2.0 * scale)
    for i in range(6):
        var y := lerpf(top_y + 3.0 * scale, bottom_y - 3.0 * scale, float(i) / 5.0)
        stage.draw_circle(Vector2(left_x, y), 2.1 * scale, Color("#21171a"))
        stage.draw_circle(Vector2(right_x, y), 2.1 * scale, Color("#21171a"))
        stage.draw_circle(Vector2(left_x, y), 1.0 * scale, GOLD)
        stage.draw_circle(Vector2(right_x, y), 1.0 * scale, GOLD)
        if i < 5:
            var next_y := lerpf(top_y + 3.0 * scale, bottom_y - 3.0 * scale, float(i + 1) / 5.0)
            var from_x := left_x if i % 2 == 0 else right_x
            var to_x := right_x if i % 2 == 0 else left_x
            stage.draw_line(Vector2(from_x, y), Vector2(to_x, next_y), Color("#ead6ad"), 2.0 * scale)
    stage.draw_line(Vector2(center_x, top_y - 5.0 * scale), Vector2(center_x, bottom_y + 5.0 * scale), Color("#5a3030"), 1.0 * scale)

func _draw_hood(center_x: float, shoulder: float, neck_y: float, shoulder_y: float, scale: float, profile: bool) -> void:
    var hood_color := Color("#34202a")
    if profile:
        var hood := PackedVector2Array([
            Vector2(center_x - 13.0 * scale, neck_y + 5.0 * scale),
            Vector2(center_x + 14.0 * scale, neck_y - 17.0 * scale),
            Vector2(center_x + 28.0 * scale, shoulder_y + 8.0 * scale),
            Vector2(center_x + 8.0 * scale, shoulder_y + 15.0 * scale)
        ])
        stage.draw_colored_polygon(hood, hood_color)
        stage.draw_polyline(hood + PackedVector2Array([hood[0]]), GOLD, 1.5 * scale, true)
    else:
        var hood := PackedVector2Array([
            Vector2(center_x - 18.0 * scale, neck_y + 8.0 * scale),
            Vector2(center_x - 24.0 * scale, neck_y - 17.0 * scale),
            Vector2(center_x, neck_y - 35.0 * scale),
            Vector2(center_x + 24.0 * scale, neck_y - 17.0 * scale),
            Vector2(center_x + 18.0 * scale, neck_y + 8.0 * scale)
        ])
        stage.draw_colored_polygon(hood, hood_color)
        stage.draw_polyline(hood + PackedVector2Array([hood[0]]), GOLD, 1.5 * scale, true)
        stage.draw_arc(Vector2(center_x, neck_y - 2.0 * scale), 15.0 * scale, PI, TAU, 24, Color("#c9ad84"), 1.5 * scale)

func _draw_garment_details(layer_index: int, center_x: float, shoulder: float, waist: float, neck_y: float, shoulder_y: float, waist_y: float, scale: float, profile: bool) -> void:
    var color: Color = layer_colors[layer_index].lightened(0.30)
    var dark: Color = layer_colors[layer_index].darkened(0.28)
    var sleeve: int = layer_sleeves[layer_index]
    if sleeve > 0:
        var length_factor: float = [0.0, 0.34, 1.0, 0.92][sleeve]
        var flare := 1.0 if sleeve != 3 else 1.65
        if profile:
            var arm_start := Vector2(center_x, shoulder_y + 4.0 * scale)
            var arm_end := Vector2(center_x + 24.0 * scale, shoulder_y + 115.0 * scale * length_factor)
            var arm_points := PackedVector2Array([arm_start + Vector2(-5.0 * scale, 0), arm_start + Vector2(7.0 * scale, 0), arm_end + Vector2(8.0 * scale * flare, 0), arm_end + Vector2(-7.0 * scale * flare, 0)])
            stage.draw_colored_polygon(arm_points, layer_colors[layer_index])
            stage.draw_polyline(arm_points + PackedVector2Array([arm_points[0]]), color, 1.2 * scale, true)
        else:
            for sign in [-1.0, 1.0]:
                var start := Vector2(center_x + sign * shoulder * 0.78, shoulder_y + 5.0 * scale)
                var finish := Vector2(center_x + sign * (shoulder + 18.0 * scale * flare), shoulder_y + 115.0 * scale * length_factor)
                var points := PackedVector2Array([start, start + Vector2(sign * 12.0 * scale, 12.0 * scale), finish + Vector2(sign * 6.0 * scale * flare, 0), finish + Vector2(-sign * 7.0 * scale * flare, 0), start - Vector2(sign * 4.0 * scale, 2.0 * scale)])
                stage.draw_colored_polygon(points, layer_colors[layer_index])
                stage.draw_polyline(points + PackedVector2Array([points[0]]), color, 1.2 * scale, true)
                if sleeve == 3:
                    stage.draw_line(finish + Vector2(-sign * 7.0 * scale, 0), finish + Vector2(sign * 7.0 * scale, 0), GOLD, 1.4 * scale)
    var neckline: int = layer_necklines[layer_index]
    var left := center_x - (shoulder * 0.25 if neckline == 3 else 13.0 * scale)
    var right := center_x + (shoulder * 0.25 if neckline == 3 else 13.0 * scale)
    var y := neck_y + (12.0 if layer_index == 1 else 8.0) * scale
    match neckline:
        0:
            stage.draw_arc(Vector2(center_x, y - 3.0 * scale), 12.0 * scale, 0.0, PI, 24, color, 2.0 * scale)
        1:
            stage.draw_line(Vector2(left, y), Vector2(left, y + 10.0 * scale), color, 2.0 * scale)
            stage.draw_line(Vector2(left, y + 10.0 * scale), Vector2(right, y + 10.0 * scale), color, 2.0 * scale)
            stage.draw_line(Vector2(right, y + 10.0 * scale), Vector2(right, y), color, 2.0 * scale)
        2:
            stage.draw_line(Vector2(left, y), Vector2(center_x, y + 13.0 * scale), color, 2.0 * scale)
            stage.draw_line(Vector2(center_x, y + 13.0 * scale), Vector2(right, y), color, 2.0 * scale)
        3:
            stage.draw_arc(Vector2(center_x, y + 5.0 * scale), shoulder * 0.25, PI + 0.25, TAU - 0.25, 24, color, 2.0 * scale)

func _draw_fabric_texture(layer_index: int, center_x: float, start_y: float, end_y: float, half_width: float, scale: float) -> void:
    if end_y <= start_y or half_width <= 0.0:
        return
    var tint: Color = layer_colors[layer_index].lightened(0.18)
    var shadow: Color = layer_colors[layer_index].darkened(0.16)
    match layer_materials[layer_index]:
        0: # Terciopelo: reflejos largos y suaves.
            for i in range(7):
                var x := center_x - half_width * 0.82 + float(i) * half_width * 0.27
                stage.draw_line(Vector2(x, start_y), Vector2(x, end_y), tint if i % 2 == 0 else shadow, 1.6 * scale)
        1: # Lino: trama horizontal discreta.
            for i in range(12):
                var y := lerpf(start_y, end_y, float(i + 1) / 13.0)
                stage.draw_line(Vector2(center_x - half_width * 0.82, y), Vector2(center_x + half_width * 0.82, y), shadow, 0.8 * scale)
        2: # Satén: una banda de luz lateral.
            stage.draw_line(Vector2(center_x + half_width * 0.32, start_y), Vector2(center_x + half_width * 0.48, end_y), tint, 3.0 * scale)
            stage.draw_line(Vector2(center_x + half_width * 0.40, start_y), Vector2(center_x + half_width * 0.56, end_y), Color(tint, 0.45), 1.2 * scale)
        3: # Brocado: pequeños rombos repetidos.
            for i in range(6):
                var y := lerpf(start_y + 8.0 * scale, end_y - 8.0 * scale, float(i) / 5.0)
                var x := center_x + (half_width * 0.38 if i % 2 == 0 else -half_width * 0.38)
                var diamond := PackedVector2Array([Vector2(x, y - 4.0 * scale), Vector2(x + 3.0 * scale, y), Vector2(x, y + 4.0 * scale), Vector2(x - 3.0 * scale, y), Vector2(x, y - 4.0 * scale)])
                stage.draw_polyline(diamond, Color("#d8b978"), 1.0 * scale, true)

func _draw_embroidery_column(center_x: float, start_y: float, end_y: float, count: int, radius: float) -> void:
    if end_y <= start_y or count <= 0:
        return
    for i in range(count):
        var y := lerpf(start_y, end_y, float(i) / float(maxi(count - 1, 1)))
        var diamond := PackedVector2Array([
            Vector2(center_x, y - radius),
            Vector2(center_x + radius * 0.58, y),
            Vector2(center_x, y + radius),
            Vector2(center_x - radius * 0.58, y),
            Vector2(center_x, y - radius)
        ])
        stage.draw_polyline(diamond, Color("#e4c58a"), maxf(1.0, radius * 0.22), true)
        stage.draw_circle(Vector2(center_x, y), maxf(1.0, radius * 0.12), Color("#f0dfb8"))

func _draw_hem_motif(center_x: float, y: float, half_width: float, count: int, radius: float) -> void:
    for i in range(count):
        var x := lerpf(center_x - half_width, center_x + half_width, float(i) / float(maxi(count - 1, 1)))
        var motif := PackedVector2Array([
            Vector2(x, y - radius),
            Vector2(x + radius * 0.65, y),
            Vector2(x, y + radius),
            Vector2(x - radius * 0.65, y),
            Vector2(x, y - radius)
        ])
        stage.draw_polyline(motif, Color("#d8b978"), maxf(1.0, radius * 0.20), true)

func _draw_oval(rect: Rect2, fill: Color, outline: Color, width: float) -> void:
    var pts := PackedVector2Array()
    for i in range(49):
        var a := TAU * float(i % 48) / 48.0
        pts.append(rect.get_center() + Vector2(cos(a) * rect.size.x * 0.5, sin(a) * rect.size.y * 0.5))
    stage.draw_colored_polygon(pts, fill)
    stage.draw_polyline(pts, outline, width, true)

func _section_label(value: String) -> Label:
    var l := Label.new()
    l.text = value
    l.add_theme_color_override("font_color", GOLD)
    l.add_theme_font_size_override("font_size", 12)
    return l

func _ornate_button(value: String) -> Button:
    var b := Button.new()
    b.text = value
    b.add_theme_color_override("font_color", Color("#f0dfb8"))
    b.add_theme_color_override("font_hover_color", Color("#fff0c8"))
    b.add_theme_font_size_override("font_size", 14)
    var st := StyleBoxFlat.new()
    st.bg_color = Color("#171319")
    st.border_color = Color("#c7a66b")
    st.set_border_width_all(2)
    st.set_corner_radius_all(7)
    st.content_margin_left = 9
    st.content_margin_right = 9
    st.content_margin_top = 7
    st.content_margin_bottom = 7
    b.add_theme_stylebox_override("normal", st)
    var hover := st.duplicate()
    hover.bg_color = Color("#493027")
    hover.border_color = Color("#f0d49a")
    b.add_theme_stylebox_override("hover", hover)
    var pressed := st.duplicate()
    pressed.bg_color = Color("#6b3d2d")
    pressed.border_color = Color("#ffe0a0")
    b.add_theme_stylebox_override("pressed", pressed)
    var focus := st.duplicate()
    focus.border_color = Color("#fff0c8")
    focus.set_border_width_all(3)
    b.add_theme_stylebox_override("focus", focus)
    b.add_theme_stylebox_override("disabled", st)
    b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 42.0)
    return b

func _style_option_button(b: OptionButton) -> void:
    b.add_theme_color_override("font_color", Color("#f0dfb8"))
    b.add_theme_color_override("font_hover_color", Color("#fff0c8"))
    b.add_theme_color_override("font_pressed_color", Color("#fff4d5"))
    b.add_theme_font_size_override("font_size", 15)
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#171319")
    normal.border_color = Color("#b8995d")
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(6)
    normal.content_margin_left = 10
    normal.content_margin_right = 10
    normal.content_margin_top = 6
    normal.content_margin_bottom = 6
    b.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate()
    hover.bg_color = Color("#493027")
    hover.border_color = Color("#f0d49a")
    b.add_theme_stylebox_override("hover", hover)
    var pressed := normal.duplicate()
    pressed.bg_color = Color("#6b3d2d")
    b.add_theme_stylebox_override("pressed", pressed)
    var focus := normal.duplicate()
    focus.border_color = Color("#fff0c8")
    focus.set_border_width_all(3)
    b.add_theme_stylebox_override("focus", focus)
    b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 42.0)

func _panel_style(panel: PanelContainer, color: Color) -> void:
    var st := StyleBoxFlat.new()
    st.bg_color = color
    st.border_color = Color("#5b4350")
    st.set_border_width_all(1)
    st.set_corner_radius_all(6)
    st.content_margin_left = 5
    st.content_margin_right = 5
    st.content_margin_top = 5
    st.content_margin_bottom = 5
    panel.add_theme_stylebox_override("panel", st)

func _add_measure(parent: VBoxContainer, caption: String, low: float, high: float, initial: float, key: String) -> void:
    var row := HBoxContainer.new()
    row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.custom_minimum_size.y = 34
    row.add_theme_constant_override("separation", 8)
    parent.add_child(row)
    var label := Label.new()
    label.text = caption
    label.custom_minimum_size.x = 126
    label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    label.add_theme_color_override("font_color", IVORY)
    label.add_theme_font_size_override("font_size", 14)
    row.add_child(label)
    var value_label := Label.new()
    value_label.text = "%.2f" % initial
    value_label.custom_minimum_size.x = 48
    value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    value_label.add_theme_color_override("font_color", GOLD)
    value_label.add_theme_font_size_override("font_size", 14)
    row.add_child(value_label)
    var slider := HSlider.new()
    slider.min_value = low
    slider.max_value = high
    slider.step = 0.01
    slider.value = initial
    slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    slider.custom_minimum_size = Vector2(220, 36)
    slider.size_flags_stretch_ratio = 1.0
    slider.focus_mode = Control.FOCUS_ALL
    slider.value_changed.connect(_on_measure.bind(key, value_label))
    row.add_child(slider)
    sliders[key] = slider

func _catalog_for_era(era: int) -> Array:
    var catalogs := [
        ["Kalasiris egipcio", "Shenti egipcio", "Manto de lino", "Túnica mesopotámica", "Vestido de cuentas", "Tocado nemes", "Manto ceremonial"],
        ["Quitón griego", "Peplo dórico", "Himation", "Chitón jónico", "Toga romana", "Estola romana", "Paludamentum", "Túnica militar"],
        ["Túnica altomedieval", " saya medieval", "bliaut", "Garnacha", "Cota de armas", " sobrevesta", "Manto con capucha", "Vestido gótico"],
        ["Vestido renacentista", "Gonela", "Brial", "Doublet", "Hose / calzas", "Vestido Tudor", "Capa española", "Gorguera"],
        ["Vestido barroco", "Justaucorps", "Chaleco brocado", "Robe à la française", "Robe à l'anglaise", "Casaca militar", "Manto rococó"],
        ["Vestido imperio", "Frac", "Redingote", "Vestido victoriano", "Crinolina", "Polonesa", "Traje sastre", "Abrigo largo"],
        ["Vestido eduardiano", " traje años 1920", "Vestido años 1930", "Uniforme art déco", "Traje de aviador", "Vestido años 1940"],
        ["New Look años 1950", "Vestido mod años 1960", "Traje disco años 1970", "Punk años 1970", "Power suit años 1980", "Grunge años 1990", "Vestuario gótico"],
        ["Mono técnico cyberpunk", "Chaqueta neón", "Armadura urbana", "Abrigo techno", "Corsé futurista", "Traje espacial", "Capa holográfica", "Streetwear postapocalíptico"]
    ]
    return catalogs[clampi(era, 0, catalogs.size() - 1)]

func _populate_catalog_items(era: int) -> void:
    if not is_instance_valid(catalog_item_picker):
        return
    catalog_item_picker.clear()
    for item in _catalog_for_era(era):
        catalog_item_picker.add_item(item)
    if catalog_item_picker.item_count > 0:
        catalog_item_picker.select(0)
        _apply_catalog_item(0)

func _apply_catalog_item(item_index: int) -> void:
    if not is_instance_valid(catalog_era_picker) or not is_instance_valid(catalog_item_picker):
        return
    var era := catalog_era_picker.selected
    var items := _catalog_for_era(era)
    if item_index < 0 or item_index >= items.size():
        return
    # Preset de construcción inicial: las opciones avanzadas siguen editables por capa.
    selected_layer = clampi(selected_layer, 0, 2)
    var cut := 0
    var sleeve := 0
    var neckline := 0
    var belt := 0
    var material := 1
    var embroidery := false
    var lacing := false
    var hood := false
    match era:
        0:
            cut = [0, 1, 0, 1, 2, 0, 1][item_index % 7]
            sleeve = [0, 0, 1, 2, 0, 0, 2][item_index % 7]
            neckline = [0, 1, 0, 2, 1, 0, 3][item_index % 7]
            material = 1
        1:
            cut = [0, 1, 0, 2, 1, 0, 1, 2][item_index % 8]
            sleeve = [0, 0, 0, 1, 0, 1, 2, 2][item_index % 8]
            neckline = [0, 1, 3, 0, 0, 1, 2, 0][item_index % 8]
            material = 1
        2:
            cut = [0, 1, 2, 1, 0, 1, 3, 2][item_index % 8]
            sleeve = [2, 2, 3, 2, 1, 2, 2, 3][item_index % 8]
            neckline = [0, 1, 2, 0, 0, 1, 0, 3][item_index % 8]
            belt = [1, 2, 1, 3, 2, 1, 0, 2][item_index % 8]
            material = 0
        3:
            cut = [2, 1, 0, 2, 0, 2, 1, 0][item_index % 8]
            sleeve = [3, 2, 2, 1, 0, 3, 2, 0][item_index % 8]
            neckline = [1, 0, 2, 0, 0, 1, 3, 1][item_index % 8]
            belt = 2
            material = 3
            embroidery = true
        4:
            cut = [2, 0, 0, 2, 2, 0, 1][item_index % 7]
            sleeve = [3, 2, 1, 3, 2, 2, 3][item_index % 7]
            neckline = [1, 0, 1, 3, 0, 1, 3][item_index % 7]
            belt = 3
            material = 3
            embroidery = true
        5:
            cut = [2, 0, 1, 2, 3, 2, 0, 1][item_index % 8]
            sleeve = [1, 2, 2, 3, 0, 3, 2, 2][item_index % 8]
            neckline = [1, 0, 3, 0, 1, 1, 2, 0][item_index % 8]
            belt = 1
            material = 2
        6, 7:
            cut = [2, 0, 2, 1, 0, 2, 3][item_index % 7]
            sleeve = [1, 2, 3, 1, 2, 0, 2][item_index % 7]
            neckline = [1, 0, 3, 2, 0, 1, 0][item_index % 7]
            belt = 1
            material = 2
        8:
            cut = [2, 0, 1, 2, 2, 0, 3, 1][item_index % 8]
            sleeve = [1, 2, 2, 3, 0, 2, 3, 1][item_index % 8]
            neckline = [2, 1, 0, 2, 1, 0, 3, 1][item_index % 8]
            belt = 3
            material = 2
            embroidery = true
            lacing = true
            hood = item_index == 0 or item_index == 1 or item_index == 3
    layer_cuts[selected_layer] = cut
    layer_sleeves[selected_layer] = sleeve
    layer_necklines[selected_layer] = neckline
    layer_belts[selected_layer] = belt
    layer_materials[selected_layer] = material
    layer_embroidery[selected_layer] = embroidery
    layer_lacing[selected_layer] = lacing
    if selected_layer == 2:
        hood_enabled = hood
    layer_visible[selected_layer] = true
    if is_instance_valid(material_picker):
        material_picker.select(material)
    _refresh()
    _set_status("MODELO BASE APLICADO: " + items[item_index])

func _select_part(part: String) -> void:
    selected_part = part
    _set_status("PIEZA SELECCIONADA: " + part)

func _set_view(value: int) -> void:
    view_mode = clampi(value, 0, 3)
    _update_3d_view()
    _refresh()
    _set_status(["VISTA FRONTAL", "VISTA POSTERIOR", "PERFIL IZQUIERDO", "PERFIL DERECHO"][view_mode])

func _select_layer(index: int) -> void:
    selected_layer = index
    if is_instance_valid(material_picker):
        material_picker.select(layer_materials[selected_layer])
    _refresh()
    _set_status("CAPA ACTIVA: " + ["PRENDA BASE", "SOBRETÚNICA", "MANTO EXTERIOR"][index])

func _toggle_layer(enabled: bool, index: int) -> void:
    layer_visible[index] = enabled
    _refresh()

func _toggle_embroidery(enabled: bool, index: int) -> void:
    layer_embroidery[index] = enabled
    _refresh()

func _set_cut(index: int, layer_index: int) -> void:
    layer_cuts[layer_index] = index
    if is_instance_valid(stage):
        stage.queue_redraw()
    _set_status("CORTE ACTUALIZADO EN CAPA " + str(layer_index + 1))

func _set_sleeve(index: int, layer_index: int) -> void:
    layer_sleeves[layer_index] = index
    _refresh()
    _set_status("MANGA ACTUALIZADA EN CAPA " + str(layer_index + 1))

func _set_neckline(index: int, layer_index: int) -> void:
    layer_necklines[layer_index] = index
    _refresh()
    _set_status("CUELLO ACTUALIZADO EN CAPA " + str(layer_index + 1))

func _set_belt(index: int, layer_index: int) -> void:
    layer_belts[layer_index] = index
    _refresh()
    _set_status("CINTURÓN ACTUALIZADO EN CAPA " + str(layer_index + 1))

func _set_lacing(enabled: bool, layer_index: int) -> void:
    layer_lacing[layer_index] = enabled
    _refresh()
    _set_status("LAZADA " + ("ACTIVADA" if enabled else "DESACTIVADA") + " EN CAPA " + str(layer_index + 1))

func _set_hood(enabled: bool) -> void:
    hood_enabled = enabled
    _refresh()
    _set_status("CAPUCHA " + ("ACTIVADA" if enabled else "DESACTIVADA"))

func _set_color(color: Color) -> void:
    layer_colors[selected_layer] = color
    _refresh()
    _set_status("TONO APLICADO A CAPA " + str(selected_layer + 1))

func _set_material(index: int) -> void:
    layer_materials[selected_layer] = index
    if is_instance_valid(stage):
        stage.queue_redraw()
    _set_status("TEXTIL: " + ["TERCIOPELO", "LINO", "SATÉN", "BROCADO"][index])

func _on_measure(value: float, key: String, value_label: Label = null) -> void:
    if is_instance_valid(value_label):
        value_label.text = "%.2f" % value
    match key:
        "height": body_height = value
        "width": body_width = value
        "shoulders": shoulder_ratio = value
        "hips": hip_ratio = value
        "waist": waist_ratio = value
    if is_instance_valid(stage):
        stage.queue_redraw()

func _reset_proportions() -> void:
    body_width = 1.0
    body_height = 1.0
    shoulder_ratio = 1.0
    hip_ratio = 1.0
    waist_ratio = 1.0
    for key in sliders:
        sliders[key].value = 1.0
    _refresh()
    _set_status("PROPORCIONES RESTABLECIDAS")

func _refresh() -> void:
    if is_instance_valid(stage):
        stage.queue_redraw()
    _update_3d_model()
    if is_instance_valid(status_label):
        status_label.text = "● " + selected_part + "    ·    " + ["FRENTE", "ESPALDA", "PERFIL IZQ.", "PERFIL DER."][view_mode] + "    ·    CAPA " + str(selected_layer + 1)

func _set_status(message: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = "● " + message

func _load_design() -> void:
    if not FileAccess.file_exists("user://nocturna_design_2d.json"):
        return
    var file := FileAccess.open("user://nocturna_design_2d.json", FileAccess.READ)
    if file == null:
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    var data: Dictionary = parsed
    view_mode = clampi(int(data.get("view", 0)), 0, 3)
    selected_part = str(data.get("selected_part", "FIGURÍN COMPLETO"))
    selected_layer = clampi(int(data.get("selected_layer", 0)), 0, 2)
    body_width = clampf(float(data.get("body_width", 1.0)), 0.82, 1.18)
    body_height = clampf(float(data.get("body_height", 1.0)), 0.86, 1.14)
    shoulder_ratio = clampf(float(data.get("shoulders", 1.0)), 0.82, 1.18)
    hip_ratio = clampf(float(data.get("hips", 1.0)), 0.82, 1.18)
    waist_ratio = clampf(float(data.get("waist", 1.0)), 0.82, 1.18)
    var colors = data.get("layer_colors", [])
    if colors is Array and colors.size() >= 3:
        for i in range(3):
            layer_colors[i] = Color.from_string(str(colors[i]), layer_colors[i])
    var visible = data.get("layers_visible", [])
    if visible is Array and visible.size() >= 3:
        for i in range(3):
            layer_visible[i] = bool(visible[i])
    var embroidery = data.get("layers_embroidery", [])
    if embroidery is Array and embroidery.size() >= 3:
        for i in range(3):
            layer_embroidery[i] = bool(embroidery[i])
    var materials = data.get("layers_materials", [])
    if materials is Array and materials.size() >= 3:
        for i in range(3):
            layer_materials[i] = clampi(int(materials[i]), 0, 3)
    var cuts = data.get("layers_cuts", [])
    if cuts is Array and cuts.size() >= 3:
        for i in range(3):
            layer_cuts[i] = clampi(int(cuts[i]), 0, 3)
    var sleeves = data.get("layers_sleeves", [])
    if sleeves is Array and sleeves.size() >= 3:
        for i in range(3):
            layer_sleeves[i] = clampi(int(sleeves[i]), 0, 3)
    var necklines = data.get("layers_necklines", [])
    if necklines is Array and necklines.size() >= 3:
        for i in range(3):
            layer_necklines[i] = clampi(int(necklines[i]), 0, 3)
    var belts = data.get("layers_belts", [])
    if belts is Array and belts.size() >= 3:
        for i in range(3):
            layer_belts[i] = clampi(int(belts[i]), 0, 3)
    var lacing = data.get("layers_lacing", [])
    if lacing is Array and lacing.size() >= 3:
        for i in range(3):
            layer_lacing[i] = bool(lacing[i])
    hood_enabled = bool(data.get("hood_enabled", false))

func _save_design() -> void:
    var data := {
        "version": "2D-0.2",
        "view": view_mode,
        "selected_part": selected_part,
        "selected_layer": selected_layer,
        "body_width": body_width,
        "body_height": body_height,
        "shoulders": shoulder_ratio,
        "hips": hip_ratio,
        "waist": waist_ratio,
        "layer_colors": [layer_colors[0].to_html(), layer_colors[1].to_html(), layer_colors[2].to_html()],
        "layers_visible": layer_visible,
        "layers_embroidery": layer_embroidery,
        "layers_materials": layer_materials,
        "layers_cuts": layer_cuts,
        "layers_sleeves": layer_sleeves,
        "layers_necklines": layer_necklines,
        "layers_belts": layer_belts,
        "layers_lacing": layer_lacing,
        "hood_enabled": hood_enabled
    }
    var file := FileAccess.open("user://nocturna_design_2d.json", FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data, "\t"))
        _set_status("DISEÑO GUARDADO EN EL DISPOSITIVO")
    else:
        _set_status("ERROR AL GUARDAR EL DISEÑO")
