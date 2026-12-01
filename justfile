addon := "project/addons/example"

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
    rm -rf {{addon}}/bin

# godot 层：把 build/<preset> 装进 demo 工程，preset 可选 debug / release
[group('godot')]
godot_install preset="debug": (build preset)
    cmake --install build/{{preset}} --prefix {{addon}}

[group('godot')]
godot_import preset="debug": (godot_install preset)
    -godot --headless --path project --import

[group('godot')]
godot_test preset="debug": (godot_import preset)
    godot --headless --path project --script res://test_integration.gd

[group('godot')]
godot_run preset="debug": (godot_install preset)
    godot --path project --editor

# 发布包只含 release：装到 dist/ 的临时树，不带上 demo 工程里的 debug 库
[group('package')]
package preset="release": (build preset)
    rm -rf dist/addons
    cmake --install build/{{preset}} --prefix dist/addons/example
    cp {{addon}}/example.gdextension dist/addons/example/
    cd dist && cmake -E tar cf example.zip --format=zip addons
    rm -rf dist/addons
