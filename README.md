# savu-compiler-settings

Shared C++ warning set and language standard, as CMake INTERFACE targets.
Extracted from `gpul` so several projects stop carrying divergent copies of
the same file.

## Using it

```cmake
include(FetchContent)
FetchContent_Declare(savu-compiler-settings
    GIT_REPOSITORY https://github.com/<user>/savu-compiler-settings.git
    GIT_TAG        v1.0.1
    FIND_PACKAGE_ARGS)

# See "Warnings as errors" below - this is not the line it looks like.
set(SAVU_WARNINGS_AS_ERRORS ${PROJECT_IS_TOP_LEVEL})

FetchContent_MakeAvailable(savu-compiler-settings)

target_link_libraries(my_lib PRIVATE savu::compiler_settings)
```

`FIND_PACKAGE_ARGS` makes `FetchContent_MakeAvailable` try `find_package`
first and fall back to cloning, so an installed copy is used when there is
one without the consumer having to choose.

## Targets

| Target | What it gives you |
|---|---|
| `savu::compiler_settings` | the usual bundle: warnings plus C++23 |
| `savu::warnings` | the warning set alone, for a project setting its own standard |

**Link them `PRIVATE`.** These describe how a target is built, not part of
its interface - a consumer of *your* library should not inherit your warning
flags.

## Warnings as errors

`SAVU_WARNINGS_AS_ERRORS` defaults to `OFF`, and the consuming project is
meant to decide. The reason is worth stating, because the obvious
alternative is wrong in a way that fails silently:

defaulting it to `${PROJECT_IS_TOP_LEVEL}` *inside this repository* would
evaluate against **this** project, which is never top level once it has been
fetched - so every consumer would quietly lose warnings-as-errors. Setting it
in the consumer, as in the snippet above, evaluates against the consumer,
which is the project that should be deciding.

The choice is per project, also when several in one build use these targets:
it is a property of each target, `SAVU_WARNINGS_AS_ERRORS`, initialised from
the variable of that name when the target is created. So a strict application
can depend on a lenient library, whichever of them fetches this repository
first. Two things follow:

- Set the variable before creating targets, not only before
  `FetchContent_MakeAvailable`. Targets created before this repository has
  been fetched do not get the property at all.
- Do set it, even to `OFF`. It is an ordinary CMake variable, so a project
  added with `add_subdirectory` that does not set it inherits its parent's.

(Up to v1.0.0 the first project to fetch this repository decided for all.)

The convention that follows: strict for the project's own developers, lenient
when it is somebody else's dependency. A library has no business failing a
downstream build because a newer compiler grew a warning its author never
saw.

## What is deliberately not here

No `CMAKE_BUILD_TYPE` defaults, output directories, global `CMAKE_CXX_*`
variables, or sanitizer toggles. Those are project policy rather than
compiler settings, and a shared repository that sets global state is how one
edit here quietly changes every project at once. Everything exported is
target-scoped, which makes that mistake hard to make by accident.

Sanitizers would be a reasonable *addition* later, as their own INTERFACE
target (`savu::asan` and friends) that a project opts into per target - which
is the shape the two targets above are already following.

## Editing the warning sets

They live in `cmake/SavuWarnings.cmake`, apart from the packaging plumbing,
because they are the part that actually changes. One list per compiler,
applied through `$<COMPILE_LANG_AND_ID:...>` rather than a configure-time
`if(CMAKE_CXX_COMPILER_ID ...)` chain.

One asymmetry in there is intentional and documented at the point it occurs:
GNU omits `-Wnull-dereference` (long-standing false-positive bug, Clang's is
fine).

`test/` builds a trivial program against both targets. It is there because
the failure this kind of repository actually has is "the exported targets are
broken", which reading the CMake will not reveal - only linking them does.
`ctest` further checks that strictness stays with the project that asked for
it, and that an installed copy can be found and linked.

## Versioning

Tag releases and pin them. This is the one dependency where an unpinned
change breaks every project at once.
