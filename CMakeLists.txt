cmake_minimum_required(VERSION 3.25)

project(godot-cpp-template VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(LIBNAME "EXTENSION-NAME" CACHE STRING "GDExtension library name (also update project/addons/example/example.gdextension)")

add_subdirectory(third_party/godot-cpp SYSTEM)
set_target_properties(godot-cpp PROPERTIES
    CXX_STANDARD 23
    CXX_STANDARD_REQUIRED ON
    CXX_EXTENSIONS OFF
)

list(APPEND CMAKE_MODULE_PATH "${godot-cpp_SOURCE_DIR}/cmake")
include(GodotCPPModule)
get_target_property(GODOTCPP_PLATFORM godot-cpp GODOTCPP_PLATFORM)
get_target_property(GODOTCPP_ARCH godot-cpp GODOTCPP_ARCH)
# Preserve the existing .gdextension naming, independently of upstream suffix changes.
set(GODOTCPP_SUFFIX ".${GODOTCPP_PLATFORM}.${GODOTCPP_TARGET}")
if(NOT CMAKE_SYSTEM_NAME STREQUAL "Darwin")
    string(APPEND GODOTCPP_SUFFIX ".${GODOTCPP_ARCH}")
endif()
if(GODOTCPP_PRECISION STREQUAL "double")
    string(APPEND GODOTCPP_SUFFIX ".double")
endif()
if(CMAKE_SYSTEM_NAME STREQUAL "Emscripten" AND NOT GODOTCPP_THREADS)
    string(APPEND GODOTCPP_SUFFIX ".nothreads")
endif()

add_library(${LIBNAME} SHARED
    src/register_types.cpp
    src/register_types.h
    src/example_class.cpp
    src/example_class.h
)
target_link_libraries(${LIBNAME} PRIVATE godot::cpp)
target_include_directories(${LIBNAME} PRIVATE "${PROJECT_SOURCE_DIR}/src")

file(GLOB_RECURSE DOC_XML LIST_DIRECTORIES NO CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/doc_classes/*.xml")
if(DOC_XML AND GODOTCPP_TARGET MATCHES "^(editor|template_debug)$")
    target_doc_sources(${LIBNAME} "${DOC_XML}")
endif()

# The library name embeds platform/target/arch/precision, so every platform can
# share one bin/ directory inside the addon that consumes it.
set_target_properties(${LIBNAME} PROPERTIES
    OUTPUT_NAME "${LIBNAME}${GODOTCPP_SUFFIX}"
    ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib"
)

# Deploy into a Godot addon: cmake --install <build-dir> --prefix <addon-dir>
install(TARGETS ${LIBNAME}
    LIBRARY DESTINATION bin
    RUNTIME DESTINATION bin
)

include(CTest)
if(BUILD_TESTING AND EXISTS "${PROJECT_SOURCE_DIR}/tests/CMakeLists.txt")
    add_subdirectory(tests)
endif()
