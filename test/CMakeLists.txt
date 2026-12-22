# A consumer smoke test, built only when this repository is top level.
#
# It exists because the failure this kind of project actually has is "the
# exported targets are broken", which no amount of reading the CMake reveals -
# only something that links them does.
enable_language(CXX)

add_executable(savu_compiler_settings_test main.cpp)
target_link_libraries(savu_compiler_settings_test PRIVATE savu::compiler_settings)

# Proves savu::warnings is usable on its own, without the language standard
# coming along - the reason it is a separate target.
add_executable(savu_warnings_test main.cpp)
target_compile_features(savu_warnings_test PRIVATE cxx_std_20)
target_link_libraries(savu_warnings_test PRIVATE savu::warnings)

# Two projects in one build that disagree about warnings-as-errors, compiling
# the same source, which has a warning in it: only the strict one may fail.
# Neither is part of the normal build; the tests below build them.
function(add_warning_target name as_errors)
    set(SAVU_WARNINGS_AS_ERRORS ${as_errors})
    add_library(${name} OBJECT EXCLUDE_FROM_ALL warning.cpp)
    target_link_libraries(${name} PRIVATE savu::warnings)
    add_test(NAME ${name}
        COMMAND "${CMAKE_COMMAND}" --build "${CMAKE_BINARY_DIR}"
            --config $<CONFIG> --target ${name})
    # They share a build tree, which not every generator can build in parallel.
    set_tests_properties(${name} PROPERTIES RESOURCE_LOCK build_tree)
endfunction()

add_warning_target(savu_lenient_test OFF)
add_warning_target(savu_strict_test ON)
set_tests_properties(savu_strict_test PROPERTIES WILL_FAIL ON)

# The installed package, which nothing above touches: they all use the targets
# of this build, whose names need not be the exported ones.
set(package_prefix "${CMAKE_CURRENT_BINARY_DIR}/package_prefix")
add_test(NAME savu_package_install
    COMMAND "${CMAKE_COMMAND}" --install "${CMAKE_BINARY_DIR}"
        --config $<CONFIG> --prefix "${package_prefix}")
set_tests_properties(savu_package_install PROPERTIES
    FIXTURES_SETUP savu_package)

add_test(NAME savu_package_use
    COMMAND "${CMAKE_CTEST_COMMAND}" --build-and-test
        "${CMAKE_CURRENT_SOURCE_DIR}/package"
        "${CMAKE_CURRENT_BINARY_DIR}/package"
        --build-generator "${CMAKE_GENERATOR}"
        --build-options
            "-DCMAKE_PREFIX_PATH=${package_prefix}"
            "-DCMAKE_CXX_COMPILER=${CMAKE_CXX_COMPILER}"
            "-DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}")
set_tests_properties(savu_package_use PROPERTIES
    FIXTURES_REQUIRED savu_package)
