# Sinus Engine 0.1.0 (development source)

Sinus Engine is an independent branded fork of the Godot Engine source tree,
maintained by Sinus Studios. It retains Godot's MIT license and upstream
copyright notices.

## Included in this source package

- Sinus Engine branding metadata (`version.py`) and editor logo assets.
- Sinus Blueprint MVP editor plugin under `modules/sinus_blueprint/`.
- A graph resource format, node palette, graph editing, save/load, and a
  small runtime interpreter for the implemented execution nodes.
- Windows build helper scripts.

## Important scope note

This is an engineering MVP, not feature parity with Unreal Engine Blueprints.
The current graph runtime supports a linear execution chain with `Begin`,
`Print`, and `Set Variable` nodes. Branching, loops, function graphs,
debugger stepping, C++ node bindings, and full visual scripting integration
are not implemented yet.

The Blueprint editor is bundled in the engine source tree as a Godot editor
plugin. Enable it in a project through Project > Project Settings > Plugins.
This first source milestone does not yet compile the plugin into the editor
binary as a native built-in dock.

## Build on Windows

Requirements: Python 3.10+, SCons 4.4+, Visual Studio 2022 C++ build tools,
and the dependencies listed in the official Godot compiling documentation.

Open a Developer PowerShell in this folder and run:

```powershell
python -m pip install scons
.\build_windows.ps1
```

The expected output is `bin\sinus_engine.windows.editor.x86_64.exe`.
The script stops on build errors and does not pretend an executable exists
when the compiler toolchain is missing.

## Enable Sinus Blueprint

1. Build and run the editor, then create/open a project.
2. Copy `modules/sinus_blueprint` into the project's `addons/sinus_blueprint`.
3. Open Project > Project Settings > Plugins.
4. Enable **Sinus Blueprint**.
5. Open the **Sinus Blueprint** bottom panel, add nodes, connect execution
   ports, and save a graph as a `.tres` resource.

## License

Godot Engine is distributed under the MIT license. See `LICENSE.txt`,
`COPYRIGHT.txt`, `AUTHORS.md`, and the upstream license notices in this tree.
Sinus Engine modifications remain subject to the applicable upstream license.
