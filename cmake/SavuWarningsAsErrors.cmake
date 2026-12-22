# Makes SAVU_WARNINGS_AS_ERRORS a property of each target, initialised from the
# variable of the same name in the scope that creates the target.
#
# savu::warnings is one target shared by everything in a build, so it cannot
# itself hold the answer: whichever project fetched it first would then decide
# for all of them, making a strict application's dependencies strict, or a
# lenient dependency's application lenient. The variable is scoped to the
# project that set it, and this is what carries it to that project's targets.
#
# In a file of its own because the installed package needs it as well.
define_property(TARGET PROPERTY SAVU_WARNINGS_AS_ERRORS
    INITIALIZE_FROM_VARIABLE SAVU_WARNINGS_AS_ERRORS
    BRIEF_DOCS "Treat the warnings of savu::warnings as errors"
    FULL_DOCS "Treat the warnings of savu::warnings as errors in this target")
