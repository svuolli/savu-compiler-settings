# The warning sets, kept apart from the plumbing in CMakeLists.txt because
# these lists are the part that actually gets edited - adding a warning should
# be a one-line diff in an obvious file.
#
# Each list is applied through a generator expression rather than a
# configure-time if(CMAKE_CXX_COMPILER_ID ...) chain, so it stays correct for
# multi-config and multi-language builds and evaluates per source file.

set(SAVU_WARNINGS_GNU
    -Wall
    -Wextra                 # reasonable and standard
    -Wshadow                # a declaration shadowing one from a parent scope
    -Wnon-virtual-dtor      # virtual functions with a non-virtual destructor
    -Wold-style-cast
    -Wcast-align            # casts with a potential performance cost
    -Wunused
    -Woverloaded-virtual    # overloading (not overriding) a virtual function
    -Wpedantic              # non-standard C++
    -Wconversion            # conversions that may lose data
    -Wsign-conversion
    -Wdouble-promotion      # float implicitly promoted to double
    -Wformat=2              # security issues around printf-style formatting
    -Wimplicit-fallthrough  # fallthrough without an explicit annotation
    -Wmisleading-indentation
    -Wduplicated-cond       # an if/else chain with duplicated conditions
    -Wduplicated-branches
    -Wlogical-op            # logical operators where bitwise were meant
    -Wuseless-cast          # a cast to the same type
    -Wsuggest-override
    # -Wnull-dereference is deliberately absent on GNU: it has a long-standing
    # false-positive bug. Clang's version of it is fine and is enabled there.
    # https://gcc.gnu.org/bugzilla/show_bug.cgi?id=105580
)

set(SAVU_WARNINGS_CLANG
    -Wall
    -Wextra
    -Wshadow
    -Wnon-virtual-dtor
    -Wold-style-cast
    -Wcast-align
    -Wunused
    -Woverloaded-virtual
    -Wpedantic
    -Wconversion
    -Wsign-conversion
    -Wnull-dereference
    -Wdouble-promotion
    -Wformat=2
    -Wimplicit-fallthrough
)

set(SAVU_WARNINGS_MSVC
    /W4                     # baseline
    /w14242 /w14254 /w14263 /w14265 /w14287 /we4289 /w14296 /w14311
    /w14545 /w14546 /w14547 /w14549 /w14555 /w14619 /w14640 /w14826
    /w14905 /w14906 /w14928
    /permissive-            # standards conformance
)

# Promoting warnings to errors is a separate flag per compiler, kept next to
# the sets it applies to. MSVC's /WX is listed for completeness but has never
# been exercised - there is no Windows machine to try it on.
set(SAVU_WARNINGS_AS_ERRORS_GNU -Werror)
set(SAVU_WARNINGS_AS_ERRORS_CLANG -Werror)
set(SAVU_WARNINGS_AS_ERRORS_MSVC /WX)
