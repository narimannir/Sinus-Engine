@tool
extends Resource
class_name SinusBlueprintGraph

@export var graph_nodes: Array[Dictionary] = []
@export var graph_edges: Array[Dictionary] = []
@export var next_node_id: int = 1

func add_graph_node(kind: String, position: Vector2) -> int:
    var node_id := next_node_id
    next_node_id += 1
    graph_nodes.append({
        "id": node_id,
        "kind": kind,
        "position": position,
        "text": _default_text(kind),
        "value": ""
    })
    return node_id

func add_graph_edge(from_id: int, from_port: int, to_id: int, to_port: int) -> bool:
    for edge in graph_edges:
        if int(edge.get("from", -1)) == from_id and int(edge.get("from_port", -1)) == from_port:
            return false
    graph_edges.append({"from": from_id, "from_port": from_port, "to": to_id, "to_port": to_port})
    return true

func remove_graph_edge(from_id: int, from_port: int, to_id: int, to_port: int) -> void:
    for i in range(graph_edges.size() - 1, -1, -1):
        var e: Dictionary = graph_edges[i]
        if int(e.from) == from_id and int(e.from_port) == from_port and int(e.to) == to_id and int(e.to_port) == to_port:
            graph_edges.remove_at(i)

func get_node_data(node_id: int) -> Dictionary:
    for item in graph_nodes:
        if int(item.get("id", -1)) == node_id:
            return item
    return {}

func _default_text(kind: String) -> String:
    match kind:
        "Begin": return "On Start"
        "Print": return "Hello from Sinus Blueprint"
        "Set Variable": return "score"
        _: return kind
