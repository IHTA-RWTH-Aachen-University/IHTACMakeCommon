include_guard ()

#[=======================================================================[.rst:
..command:: init_project

	Sets common settings for a project. These include:

	* all debug builds will have the postfix `-d`
	* the default install directory will be `${CMAKE_CURRENT_BINARY_DIR}/dist`
	* all output directories will include the current configuration
	* IDE folders will be turned on for visual studio

	This should be called after the `project` command.

	::

		init_project()

#]=======================================================================]
macro (init_project)
	if (CMAKE_CXX_COMPILER_ID STREQUAL "")
		message (AUTHOR_WARNING "`init_project` should be called after the `project` command for best results.")
	endif ()

	# ]= Taken from aminya/project_options/blob/main/src/Common.cmake ===]

	# Set a default build type if none was specified
	if (NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
		message (STATUS "Setting build type to 'RelWithDebInfo' as none was specified.")
		set (
			CMAKE_BUILD_TYPE
			RelWithDebInfo
			CACHE STRING "Choose the type of build." FORCE
		)
		# Set the possible values of build type for cmake-gui, ccmake
		set_property (CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS "Debug" "Release" "MinSizeRel" "RelWithDebInfo")
	endif ()

	get_property (BUILDING_MULTI_CONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
	if (BUILDING_MULTI_CONFIG)
		if (NOT CMAKE_BUILD_TYPE)
			# Make sure that all supported configuration types have their associated conan packages available. You can
			# reduce this list to only the configuration types you use, but only if one is not forced-set on the command
			# line for VS
			message (TRACE "Setting up multi-config build types")
			set (
				CMAKE_CONFIGURATION_TYPES
				Debug Release RelWithDebInfo MinSizeRel
				CACHE STRING "Enabled build types" FORCE
			)
		else ()
			message (TRACE "User chose a specific build type, so we are using that")
			set (
				CMAKE_CONFIGURATION_TYPES
				${CMAKE_BUILD_TYPE}
				CACHE STRING "Enabled build types" FORCE
			)
		endif ()
	endif ()

	# Generate and possibly symlink compile_commands.json to make it easier to work with clang based tools
	if (CMAKE_GENERATOR MATCHES ".*Makefile*." OR CMAKE_GENERATOR MATCHES ".*Ninja*")
		# Enable generate compile_commands.json
		set (CMAKE_EXPORT_COMPILE_COMMANDS ON)
	endif ()

	# Enhance error reporting and compiler messages
	if (CMAKE_CXX_COMPILER_ID MATCHES ".*Clang")
		if (WIN32)
			# On Windows cuda nvcc uses cl and not clang
			add_compile_options (
				$<$<COMPILE_LANGUAGE:C>:-fcolor-diagnostics> $<$<COMPILE_LANGUAGE:CXX>:-fcolor-diagnostics>
			)
		else ()
			add_compile_options (-fcolor-diagnostics)
		endif ()
	elseif (CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
		if (WIN32)
			# On Windows cuda nvcc uses cl and not gcc
			add_compile_options (
				$<$<COMPILE_LANGUAGE:C>:-fdiagnostics-color=always>
				$<$<COMPILE_LANGUAGE:CXX>:-fdiagnostics-color=always>
			)
		else ()
			add_compile_options (-fdiagnostics-color=always)
		endif ()
	elseif (CMAKE_CXX_COMPILER_ID STREQUAL "MSVC" AND MSVC_VERSION GREATER 1900)
		add_compile_options (/diagnostics:column)
	else ()
		message (STATUS "No colored compiler diagnostic set for '${CMAKE_CXX_COMPILER_ID}' compiler.")
	endif ()

	# ]= Taken from aminya/project_options/blob/main/src/Common.cmake ===]

	set (CMAKE_DEBUG_POSTFIX "-d")

	# Set the install root folder if not specified by the user
	if (CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
		set (
			CMAKE_INSTALL_PREFIX
			${CMAKE_CURRENT_BINARY_DIR}/dist
			CACHE PATH "Install root directory" FORCE
		)
		set (CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT OFF)
	endif (CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)

	if (NOT DEFINED CMAKE_RUNTIME_OUTPUT_DIRECTORY AND WIN32)
		set (CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/$<CONFIG>/bin)
		set (CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/$<CONFIG>/lib)
		set (CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/$<CONFIG>/lib)
	endif ()

	if (CMAKE_GENERATOR MATCHES "Visual Studio")
		set_property (GLOBAL PROPERTY USE_FOLDERS ON)
	endif ()

	enable_testing ()
endmacro ()
