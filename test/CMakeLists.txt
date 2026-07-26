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
