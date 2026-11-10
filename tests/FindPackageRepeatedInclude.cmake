# Run with cmake -DTEST_BINARY_DIR=<scratch-directory> -P <this-file>.
cmake_minimum_required (VERSION 3.21)

if (NOT DEFINED TEST_BINARY_DIR)
	message (FATAL_ERROR "Set TEST_BINARY_DIR to a scratch directory")
endif ()
set (CMAKE_BINARY_DIR "${TEST_BINARY_DIR}")
set (CMAKE_MAXIMUM_RECURSION_DEPTH 40)
set (CMAKE_DISABLE_FIND_PACKAGE_Doxygen TRUE)
file (MAKE_DIRECTORY "${TEST_BINARY_DIR}/cmake" "${TEST_BINARY_DIR}/modules")

# Stub dependency acquisition so the actual Index.cmake can be tested offline.
file (WRITE "${TEST_BINARY_DIR}/cmake/CPM_0.40.5.cmake" [=[
function(CPMAddPackage)
    cmake_parse_arguments(probe "" "NAME" "" ${ARGN})
    set(${probe_NAME}_ADDED FALSE PARENT_SCOPE)
endfunction()
]=])

get_filename_component (common_root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
function (load_common_helpers)
	include ("${common_root}/src/Index.cmake")
endfunction ()

load_common_helpers ()
load_common_helpers ()

file (WRITE "${TEST_BINARY_DIR}/modules/FindIhtaProbe.cmake" [=[
if(NOT IhtaProbe_FIND_VERSION STREQUAL "1.2" OR NOT IhtaProbe_FIND_VERSION_EXACT
   OR NOT IhtaProbe_FIND_REQUIRED OR NOT IhtaProbe_FIND_COMPONENTS STREQUAL "foo")
    message(FATAL_ERROR "find_package arguments were not forwarded")
endif()
set(IhtaProbe_FOUND TRUE)
set(probe_lookup_called TRUE)
]=])
list (PREPEND CMAKE_MODULE_PATH "${TEST_BINARY_DIR}/modules")

# Delegation still works without a subproject list, including all arguments.
find_package (IhtaProbe 1.2 EXACT REQUIRED COMPONENTS foo)
if (NOT IhtaProbe_FOUND OR NOT probe_lookup_called)
	message (FATAL_ERROR "find_package did not delegate to the built-in command")
endif ()

# A non-matching subproject must also delegate.
set (AVAILABLE_SUB_PROJECTS OtherPackage)
set (probe_lookup_called FALSE)
find_package (IhtaProbe 1.2 EXACT REQUIRED COMPONENTS foo)
if (NOT probe_lookup_called)
	message (FATAL_ERROR "An unrelated subproject suppressed package lookup")
endif ()

# Matching is case insensitive and must suppress the finder.
set (AVAILABLE_SUB_PROJECTS iHtApRoBe)
set (probe_lookup_called FALSE)
find_package (IhtaProbe REQUIRED)
if (probe_lookup_called)
	message (FATAL_ERROR "An available subproject still invoked the finder")
endif ()
message (STATUS "Repeated initialization and package lookup checks passed")
