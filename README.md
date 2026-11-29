# godot-cpp template

Godot GDExtension 示例项目，使用 **C++23 + CMake + Ninja**。godot-cpp 位于 `third_party/godot-cpp/`，通过 Git submodule 管理，无需修改上游源码。

## 开发与构建

需要 CMake 3.25+、Ninja、Python 3，以及支持 C++23 的 Clang / GCC / MSVC。
Windows 请在 MSVC Developer Shell 中运行。

```sh
git submodule update --init --recursive
# 可选：进入 Nix 开发环境
nix develop

cmake --preset debug
cmake --build --preset debug
# 或 just build

godot --path project --editor
```

Release 使用 `cmake --preset release` 和 `cmake --build --preset release`。
可以通过 `--parallel 4` 控制并行度，或通过 `--target EXTENSION-NAME` 按目标构建。
动态库直接输出到 `project/bin/<platform>/`，与 `project/bin/example.gdextension` 对应。
在编辑器中运行 `example.tscn`（或执行 `godot --headless --path project example.tscn --quit-after 5`），输出 `Type: 24`。

## 配置

- `CMakePresets.json` 管理 Debug / Release，分别使用 `template_debug` / `template_release`。
- 扩展和 godot-cpp 均强制使用 C++23，不启用编译器语言扩展。
- 默认 Godot API 为 4.3；可传入 `-DGODOTCPP_API_VERSION=4.4` 等版本，同时同步 `.gdextension` 的最低兼容版本。
- 重命名库：修改 `LIBNAME` 默认值，并同步修改 `.gdextension` 中的库路径。
- 入口符号：`src/register_types.cpp` 与 `.gdextension` 的 `entry_symbol` 必须一致。
- 可选裁剪构建：配置时传入 `-DGODOTCPP_BUILD_PROFILE="$PWD/build_profile.json"`；按实际使用的类调整 profile。
- 私有配置可以写入不提交的 `CMakeUserPresets.json`。

`build/debug/compile_commands.json` 可用于 clangd / clang-tidy，例如：

```sh
clangd --compile-commands-dir=build/debug
clang-tidy -p build/debug src/example_class.cpp
```

CTest 已启用；添加 `tests/CMakeLists.txt` 后会自动纳入。当前尚无单元测试，
`ctest --preset debug` 只是测试入口，不代表已有测试覆盖。
Sanitizer 尚未配置，可后续通过独立 preset 引入。

## CI

`.github/workflows/ci.yml` 使用 CMake + Ninja 构建 Linux、Windows、macOS 的 Debug / Release，
并上传动态库与 `.gdextension`。移动端、Web 和交叉编译需要额外的 SDK / toolchain，
目前不在 CI 验证范围内；`.gdextension` 中保留了这些平台的路径配置。

项目只维护 CMake 工作流，不再维护 SCons 构建脚本。

## 许可证

本项目采用 [MIT License](LICENSE.md)。`third_party/` 中的依赖保留各自的许可证和版权声明。
