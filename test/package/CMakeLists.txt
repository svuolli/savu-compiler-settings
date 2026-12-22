# A project that uses an installed copy, configured by the savu_package_use
# test. Strict, so that the property has to work from the package too.
cmake_minimum_required(VERSION 3.24 FATAL_ERROR)
project(savu_package_test LANGUAGES CXX)

set(SAVU_WARNINGS_AS_ERRORS ON)
find_package(savu-compiler-settings REQUIRED CONFIG)

add_executable(savu_package_test ../main.cpp)
target_link_libraries(savu_package_test PRIVATE savu::compiler_settings)

add_library(savu_package_warnings_test OBJECT ../main.cpp)
target_compile_features(savu_package_warnings_test PRIVATE cxx_std_20)
target_link_libraries(savu_package_warnings_test PRIVATE savu::warnings)

get_target_property(strict savu_package_test SAVU_WARNINGS_AS_ERRORS)
if(NOT strict)
    message(FATAL_ERROR "The package did not define SAVU_WARNINGS_AS_ERRORS")
endif()
