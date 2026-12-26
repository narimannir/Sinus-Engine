extends Node
class_name SinusBlueprintRunner

signal execution_log(message: String)
signal graph_finished

var variables: Dictionary = {}
var max_steps: int = 1000

func execute(graph: SinusBlueprintGraph) -> void:
    if graph == null:
        push_error("Sinus Blueprint: graph is null.")
        return
    var begin_id := -1
    for item in graph.graph_nodes:
        if str(item.get("kind", "")) == "Begin":
            begin_id = int(item.get("id", -1))
            break
    if begin_id < 0:
        push_error("Sinus Blueprint: graph has no Begin node.")
        return

    var current_id := begin_id
    var visited := {}
    var steps := 0
    while current_id >= 0 and steps < max_steps:
        if visited.has(current_id):
            push_error("Sinus Blueprint: cycle detected. Loops are not supported in this MVP.")
            return
        visited[current_id] = true
        var data := graph.get_node_data(current_id)
        if data.is_empty():
            push_error("Sinus Blueprint: connection points to a missing node.")
            return
        var kind := str(data.get("kind", ""))
        match kind:
            "Begin":
                pass
            "Print":
                var message := str(data.get("text", ""))
                print(message)
                execution_log.emit(message)
            "Set Variable":
                var key := str(data.get("text", "variable"))
                variables[key] = data.get("value", "")
                execution_log.emit("Set %s = %s" % [key, str(variables[key])])
            _:
                push_error("Sinus Blueprint: unsupported node type '%s'." % kind)
                return
        var next_id := -1
        for edge in graph.graph_edges:
            if int(edge.get("from", -1)) == current_id and int(edge.get("from_port", 0)) == 0:
                next_id = int(edge.get("to", -1))
                break
        current_id = next_id
        steps += 1
    if steps >= max_steps:
        push_error("Sinus Blueprint: execution step limit reached.")
        return
    graph_finished.emit()
