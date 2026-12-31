extends SceneTree

func _initialize() -> void:
    call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
    var packed := load("res://scenes/Main.tscn") as PackedScene
    if packed == null:
        push_error("NOCTURNA SMOKE TEST: no se pudo cargar scenes/Main.tscn")
        quit(1)
        return

    var instance := packed.instantiate()
    if instance == null:
        push_error("NOCTURNA SMOKE TEST: no se pudo instanciar la escena principal")
        quit(1)
        return

    root.add_child(instance)
    await process_frame
    await process_frame

    if not is_instance_valid(instance):
        push_error("NOCTURNA SMOKE TEST: la escena principal se liberó durante el arranque")
        quit(1)
        return

    var stage := instance.get("stage") as Control
    var status := instance.get("status_label") as Label
    if stage == null or status == null:
        push_error("NOCTURNA SMOKE TEST: _ready() no construyó el escenario o la barra de estado")
        quit(1)
        return

    if stage.size.x <= 0.0 or stage.size.y <= 0.0:
        push_error("NOCTURNA SMOKE TEST: el escenario tiene tamaño cero")
        quit(1)
        return

    if instance.get_child_count() == 0:
        push_error("NOCTURNA SMOKE TEST: no se creó la interfaz")
        quit(1)
        return

    print("NOCTURNA SMOKE TEST OK: escena cargada, interfaz construida y escenario con tamaño ", stage.size)
    quit(0)
