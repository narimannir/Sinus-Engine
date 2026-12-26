# Sinus Blueprint MVP

This editor plugin provides a first usable visual graph prototype.

## Current functionality
- GraphEdit canvas with minimap and grid.
- Begin, Print, and Set Variable nodes.
- Editable node payloads.
- Execution-wire connections and disconnection.
- Save/load graph resources as `.tres`.
- Runtime execution of a linear chain with cycle and step-limit protection.

## Limitations
This is not Unreal Blueprint parity. There are no branches, loops, function graphs,
typed data pins, custom node API, breakpoints, stepping debugger, or native engine
registration yet. Each node currently has one execution input and output.
