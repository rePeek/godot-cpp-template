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
构建产物只落在 `build/<preset>/` 下，CMake 不知道 Godot 工程的存在。要让 Godot 加载，再执行一次部署：

```sh
just godot_install          # 装 debug（cmake --install build/debug --prefix project/addons/example）
just godot_install release  # 也支持装 release
just godot_run              # 安装 + 打开编辑器
just godot_test             # 安装 + import + 跑集成测试脚本
```

`project/addons/example/` 只入库 `.gdextension`，`bin/` 被 gitignore；内容由 `cmake --install` 从 `build/` 拷入。库名里已含平台/目标/架构，所有平台共用一个 `bin/`。

`just package` 只打 **release**：它把 `build/release` 装进 `build/package/` 下的临时树（不碰 demo 工程的 debug 库），连同 `.gdextension` 压成 `dist/example.zip`；`dist/` 只放交付物，包内路径是 `addons/example/...`，可直接解到任意 Godot 工程根目录。

注意：只含 release 库的包**不能在编辑器或 debug 模板里加载**（Godot 拒绝用 release 库跑 debug 上下文），必须用 `--export-release` 导出的游戏验证；本地开发验证请用 `just godot_test`（debug 库）。
在编辑器中运行 `example.tscn`（或执行 `godot --headless --path project example.tscn --quit-after 5`），输出 `Type: 24`。

## 配置

- `CMakePresets.json` 管理 Debug / Release，分别使用 `template_debug` / `template_release`。
- 扩展和 godot-cpp 均强制使用 C++23，不启用编译器语言扩展。
- Godot API 版本、`BUILD_TESTING`、`CMAKE_EXPORT_COMPILE_COMMANDS` 都由 preset 提供（默认 API 4.3）；改版本时同步 `.gdextension` 的最低兼容版本。
- `CMakeLists.txt` 只描述怎么构建，不给这些开关默认值；不走 preset 就自己传 `-DGODOTCPP_API_VERSION=4.3`。
- 重命名库：修改 `LIBNAME` 默认值，并同步修改 `.gdextension` 中的库路径。
- 入口符号：`src/register_types.cpp` 与 `.gdextension` 的 `entry_symbol` 必须一致。
- 裁剪构建（默认开启）：`build_profile.json` 决定 godot-cpp 只生成哪些类的绑定，示例从 975 个编译单元降到 75 个，不限制运行时行为。
  `src/` 里新 `#include` 一个 Godot 类时，把类名补进 `enabled_classes`（基类和签名中出现的类型会自动补全）；漏了会在编译期报找不到头文件，不会静默出错。
  `OS` 必须保留：godot-cpp 的 `src/core/print_string.cpp` 无条件 include 它，去掉后连 godot-cpp 自己都编译不过。
  需要全量 API 时配置 `-DGODOTCPP_BUILD_PROFILE=`；换成别的 profile 要用绝对路径（godot-cpp 以自身源码目录为工作目录解析相对路径）。
- 私有配置可以写入不提交的 `CMakeUserPresets.json`。

`build/debug/compile_commands.json` 可用于 clangd / clang-tidy，例如：

```sh
clangd --compile-commands-dir=build/debug
clang-tidy -p build/debug src/example_class.cpp
```

测试分两层：

- **src 层**（`just test`）：`ctest --preset debug`，不启动 Godot。当前尚无单元测试，添加 `tests/CMakeLists.txt` 后自动纳入。
- **Godot 层**（`just godot_test`）：部署 addon 后跑 `project/test_integration.gd`，断言 `ExampleClass` 已注册、可实例化、原生方法可调用。

Sanitizer 尚未配置，可后续通过独立 preset 引入。

## CI

`.github/workflows/ci.yml` 使用 CMake + Ninja 构建 Linux、Windows、macOS 的 Debug / Release，
并上传动态库与 `.gdextension`。移动端、Web 和交叉编译需要额外的 SDK / toolchain，
目前不在 CI 验证范围内；`.gdextension` 中保留了这些平台的路径配置。

项目只维护 CMake 工作流，不再维护 SCons 构建脚本。

## 许可证

本项目采用 [MIT License](LICENSE.md)。`third_party/` 中的依赖保留各自的许可证和版权声明。
