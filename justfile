[private]
default:
    @just --list

# src 层：纯 CMake，产物只在 build/ 下
[group('dev')]
configure preset="debug":
    cmake --preset {{preset}}

[group('dev')]
build preset="debug": (configure preset)
    cmake --build --preset {{preset}}

[group('dev')]
test preset="debug": (build preset)
    ctest --preset {{preset}}

[group('dev')]
clean preset="debug":
    cmake --build --preset {{preset}} --target clean
    rm -rf project/addons/example/bin

# godot 层：把 build/ 的产物装进 demo 工程，再让 Godot 加载
[group('godot')]
godot_deploy preset="debug": (build preset)
    cmake --install build/{{preset}} --prefix project/addons/example

[group('godot')]
godot_import preset="debug": (godot_deploy preset)
    -godot --headless --path project --import

[group('godot')]
godot_test preset="debug": (godot_import preset)
    godot --headless --path project --script res://test_integration.gd

[group('godot')]
godot_run preset="debug": (godot_deploy preset)
    godot --path project --editor

[group('package')]
package preset="release": (godot_deploy preset)
    mkdir -p dist
    python3 -m zipfile -c dist/example.zip project/addons
