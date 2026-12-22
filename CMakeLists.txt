cmake_minimum_required(VERSION 3.24 FATAL_ERROR)

# LANGUAGES NONE: this project compiles nothing of its own, and skipping the
# compiler checks keeps it near-free for the projects that fetch it. The test
# subdirectory enables CXX for itself.
project(savu-compiler-settings VERSION 1.0.1 LANGUAGES NONE)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_LIST_DIR}/cmake")
include(SavuWarnings)

# Defaults OFF, deliberately, and the consuming project decides.
#
# The obvious thing - defaulting to ${PROJECT_IS_TOP_LEVEL} - is wrong here in
# a way that is easy to miss: once this lives in its own repository, that
# variable describes *this* project, which is never top level when it has been
# fetched. Every consumer would silently get warnings-as-errors switched off.
# So a project that wants it sets it before FetchContent_MakeAvailable, and
# before creating any targets:
#
#     set(SAVU_WARNINGS_AS_ERRORS ${PROJECT_IS_TOP_LEVEL})
#
# which reads oddly until you notice that PROJECT_IS_TOP_LEVEL there refers to
# the consumer, which is exactly what should be deciding.
#
# This option is only the fallback for a project that sets nothing. Each
# target carries its own project's choice - see SavuWarningsAsErrors.cmake.
include(SavuWarningsAsErrors)
option(SAVU_WARNINGS_AS_ERRORS "Treat warnings as errors" OFF)

option(SAVU_BUILD_TESTS
    "Build the consumer smoke test"
    ${PROJECT_IS_TOP_LEVEL})

# savu::warnings - the warning set alone, for a project that manages its own
# language standard.
add_library(savu_warnings INTERFACE)
add_library(savu::warnings ALIAS savu_warnings)

target_compile_options(savu_warnings INTERFACE
    "$<$<COMPILE_LANG_AND_ID:CXX,GNU>:${SAVU_WARNINGS_GNU}>"
    "$<$<COMPILE_LANG_AND_ID:CXX,Clang,AppleClang>:${SAVU_WARNINGS_CLANG}>"
    "$<$<COMPILE_LANG_AND_ID:CXX,MSVC>:${SAVU_WARNINGS_MSVC}>")

# Read from the target being compiled, not decided here: this target is shared
# by every project in the build, and they need not agree.
set(_savu_as_errors "$<BOOL:$<TARGET_PROPERTY:SAVU_WARNINGS_AS_ERRORS>>")
target_compile_options(savu_warnings INTERFACE
    "$<$<AND:${_savu_as_errors},$<COMPILE_LANG_AND_ID:CXX,GNU>>:${SAVU_WARNINGS_AS_ERRORS_GNU}>"
    "$<$<AND:${_savu_as_errors},$<COMPILE_LANG_AND_ID:CXX,Clang,AppleClang>>:${SAVU_WARNINGS_AS_ERRORS_CLANG}>"
    "$<$<AND:${_savu_as_errors},$<COMPILE_LANG_AND_ID:CXX,MSVC>>:${SAVU_WARNINGS_AS_ERRORS_MSVC}>")

# savu::compiler_settings - the usual bundle: warnings plus the language
# standard. Link it PRIVATE; these are how a target is built, not part of its
# interface, and a consumer of *your* library should not inherit them.
add_library(savu_compiler_settings INTERFACE)
add_library(savu::compiler_settings ALIAS savu_compiler_settings)
target_link_libraries(savu_compiler_settings INTERFACE savu::warnings)
target_compile_features(savu_compiler_settings INTERFACE cxx_std_23)

# Deliberately absent: CMAKE_BUILD_TYPE defaults, output directories, global
# CMAKE_CXX_* variables, sanitizer toggles. Those are project policy rather
# than compiler settings, and a shared repository that sets global state is
# how one edit here quietly changes four projects at once. Everything above is
# target-scoped, which makes that mistake hard to commit by accident.

if(SAVU_BUILD_TESTS)
    enable_testing()
    add_subdirectory(test)
endif()

# --- install / export -------------------------------------------------------
# So find_package(savu-compiler-settings) works for anything that would rather
# not fetch. Consumers using FetchContent's FIND_PACKAGE_ARGS get this path
# automatically when an installed copy is present.

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

# Without these the package would offer savu::savu_warnings and
# savu::savu_compiler_settings: the namespace is put in front of the target's
# own name, and the aliases above are not exported.
set_target_properties(savu_warnings PROPERTIES EXPORT_NAME warnings)
set_target_properties(savu_compiler_settings PROPERTIES
    EXPORT_NAME compiler_settings)

install(TARGETS savu_warnings savu_compiler_settings
    EXPORT savu-compiler-settings-targets)

install(EXPORT savu-compiler-settings-targets
    FILE savu-compiler-settings-targets.cmake
    NAMESPACE savu::
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/savu-compiler-settings")

configure_package_config_file(
    "${CMAKE_CURRENT_LIST_DIR}/cmake/savu-compiler-settings-config.cmake.in"
    "${CMAKE_CURRENT_BINARY_DIR}/savu-compiler-settings-config.cmake"
    INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/savu-compiler-settings")

write_basic_package_version_file(
    "${CMAKE_CURRENT_BINARY_DIR}/savu-compiler-settings-config-version.cmake"
    COMPATIBILITY SameMajorVersion
    # The package carries no compiled artefacts, so it is architecture
    # independent - without this, a 64-bit build refuses a package written by
    # any other word size.
    ARCH_INDEPENDENT)

install(FILES
    "${CMAKE_CURRENT_BINARY_DIR}/savu-compiler-settings-config.cmake"
    "${CMAKE_CURRENT_BINARY_DIR}/savu-compiler-settings-config-version.cmake"
    "${CMAKE_CURRENT_LIST_DIR}/cmake/SavuWarningsAsErrors.cmake"
    DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/savu-compiler-settings")
