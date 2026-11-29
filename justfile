default:
    @just --list

configure preset="debug":
    cmake --preset {{preset}}

build preset="debug": (configure preset)
    cmake --build --preset {{preset}}

test preset="debug": (build preset)
    ctest --preset {{preset}}

run:
    godot --path project --editor

clean preset="debug":
    cmake --build --preset {{preset}} --target clean
