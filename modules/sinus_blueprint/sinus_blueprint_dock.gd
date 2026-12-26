@tool
extends VBoxContainer

const GraphResource = preload("res://addons/sinus_blueprint/sinus_blueprint_graph.gd")
const RunnerScript = preload("res://addons/sinus_blueprint/sinus_blueprint_runner.gd")

var graph: Resource
var graph_edit: GraphEdit
var status_label: Label
var id_to_ui: Dictionary = {}
var current_path := ""

func _ready() -> void:
    graph = GraphResource.new()
    _build_ui()

func _build_ui() -> void:
    var toolbar := HBoxContainer.new()
    add_child(toolbar)
    _add_button(toolbar, "Begin", "Begin")
    _add_button(toolbar, "Print", "Print")
    _add_button(toolbar, "Set Variable", "Set Variable")
    var save_button := Button.new()
    save_button.text = "Save"
    save_button.pressed.connect(_save_graph)
    toolbar.add_child(save_button)
    var load_button := Button.new()
    load_button.text = "Load"
    load_button.pressed.connect(_load_graph)
    toolbar.add_child(load_button)
    var run_button := Button.new()
    run_button.text = "Run"
    run_button.pressed.connect(_run_graph)
    toolbar.add_child(run_button)

    graph_edit = GraphEdit.new()
    graph_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
    graph_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    graph_edit.minimap_enabled = true
    graph_edit.show_grid = true
    graph_edit.grid_pattern = GraphEdit.GRID_PATTERN_DOTS
    graph_edit.connection_request.connect(_on_connection_request)
    graph_edit.disconnection_request.connect(_on_disconnection_request)
    add_child(graph_edit)

    status_label = Label.new()
    status_label.text = "Create nodes, connect output to input, then Save or Run."
    add_child(status_label)
    _rebuild_graph()

func _add_button(parent: HBoxContainer, label: String, kind: String) -> void:
    var button := Button.new()
    button.text = "+ " + label
    button.pressed.connect(_add_node.bind(kind))
    parent.add_child(button)

func _add_node(kind: String) -> void:
    var pos := graph_edit.scroll_offset + Vector2(100 + graph.graph_nodes.size() * 35, 100 + graph.graph_nodes.size() * 25)
    graph.add_graph_node(kind, pos)
    _rebuild_graph()

func _rebuild_graph() -> void:
    for child in graph_edit.get_children():
        if child is GraphNode:
            graph_edit.remove_child(child)
            child.queue_free()
    id_to_ui.clear()
    for data in graph.graph_nodes:
        var id := int(data.id)
        var node := GraphNode.new()
        node.name = "BP_%d" % id
        node.title = str(data.kind)
        node.position_offset = data.position
        var edit := LineEdit.new()
        edit.text = str(data.get("text", ""))
        edit.placeholder_text = "Node value"
        edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        edit.text_changed.connect(_on_node_text_changed.bind(id))
        node.add_child(edit)
        if str(data.kind) == "Set Variable":
            var value_edit := LineEdit.new()
            value_edit.text = str(data.get("value", ""))
            value_edit.placeholder_text = "Value"
            value_edit.text_changed.connect(_on_node_value_changed.bind(id))
            node.add_child(value_edit)
        node.set_slot(0, true, 0, Color("#8be9fd"), true, 0, Color("#a78bfa"))
        graph_edit.add_child(node)
        id_to_ui[id] = node.name
    for edge in graph.graph_edges:
        var from_name: String = id_to_ui.get(int(edge.from), "")
        var to_name: String = id_to_ui.get(int(edge.to), "")
        if from_name != "" and to_name != "":
            graph_edit.connect_node(from_name, int(edge.get("from_port", 0)), to_name, int(edge.get("to_port", 0)))

func _on_node_text_changed(value: String, id: int) -> void:
    var data: Dictionary = graph.get_node_data(id)
    if not data.is_empty():
        data.text = value

func _on_node_value_changed(value: String, id: int) -> void:
    var data: Dictionary = graph.get_node_data(id)
    if not data.is_empty():
        data.value = value

func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
    var from_id := _id_from_name(String(from_node))
    var to_id := _id_from_name(String(to_node))
    if from_id < 0 or to_id < 0 or from_id == to_id:
        return
    if graph.add_graph_edge(from_id, from_port, to_id, to_port):
        graph_edit.connect_node(from_node, from_port, to_node, to_port)

func _on_disconnection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
    graph.remove_graph_edge(_id_from_name(String(from_node)), from_port, _id_from_name(String(to_node)), to_port)
    graph_edit.disconnect_node(from_node, from_port, to_node, to_port)

func _id_from_name(node_name: String) -> int:
    if not node_name.begins_with("BP_"):
        return -1
    return int(node_name.trim_prefix("BP_"))

func _save_graph() -> void:
    var dialog := FileDialog.new()
    dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
    dialog.access = FileDialog.ACCESS_RESOURCES
    dialog.add_filter("*.tres ; Sinus Blueprint Graph")
    dialog.file_selected.connect(func(path: String):
        var result := ResourceSaver.save(graph, path)
        status_label.text = "Saved: " + path if result == OK else "Save failed: " + error_string(result)
        current_path = path
        dialog.queue_free()
    )
    dialog.canceled.connect(dialog.queue_free)
    add_child(dialog)
    dialog.popup_centered_ratio(0.7)

func _load_graph() -> void:
    var dialog := FileDialog.new()
    dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    dialog.access = FileDialog.ACCESS_RESOURCES
    dialog.add_filter("*.tres ; Sinus Blueprint Graph")
    dialog.file_selected.connect(func(path: String):
        var loaded = ResourceLoader.load(path)
        if loaded is GraphResource:
            graph = loaded
            current_path = path
            _rebuild_graph()
            status_label.text = "Loaded: " + path
        else:
            status_label.text = "Not a valid Sinus Blueprint graph."
        dialog.queue_free()
    )
    dialog.canceled.connect(dialog.queue_free)
    add_child(dialog)
    dialog.popup_centered_ratio(0.7)

func _run_graph() -> void:
    var runner = RunnerScript.new()
    runner.execution_log.connect(func(message: String): status_label.text = "Run: " + message)
    add_child(runner)
    runner.execute(graph)
    runner.queue_free()
    status_label.text = "Execution finished. Check Output for Print nodes."

func _notification(what: int) -> void:
    if what == NOTIFICATION_PREDELETE:
        pass
