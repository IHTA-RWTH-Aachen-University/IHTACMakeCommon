include_guard ()

#[=======================================================================[.rst:
..command:: ihta_add_library

	Macro to generate doxygen documentation with custom logo and style sheet.

	::

		build_doc(
			SOURCES <documentation-folder...>
			[README_MAINPAGE <readme-file-for-main-page>]
			[COLOR_STYLE <css-style-sheet>]
			[LOGO <logo-file>]
			[ADD_DEV_SECTION]
			[SIDEBAR_ONLY]
		)

	.. variable:: SIDEBAR_ONLY

		Specifies, that the `doxygen-awesome-css` sidebar ony style should be used.


#]=======================================================================]
macro (ihta_add_library)
	set (options TEST_INPLACE TEST_INTERNALS)
	set (
		oneValueArgs
		NAMESPACE
		NAME
		LIBRARY_TYPE
		INCLUDE_DIR
		INSTALL_INCLUDE_DIR
		IDE_FOLDER
		OBJECT_LIB_POSTFIX
		OUT_VAR
	)
	set (multiValueArgs SOURCES TEST_SOURCES)
	cmake_parse_arguments (IHTA_ADD_LIB "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

	if (DEFINED IHTA_ADD_LIB_LIBRARY_TYPE)
		set (IHTA_ADD_LIB_TYPES "STATIC" "SHARED")
		if (NOT (${IHTA_ADD_LIB_LIBRARY_TYPE} IN_LIST IHTA_ADD_LIB_TYPES))
			message (
				FATAL_ERROR
					"ihta_add_library only supports the following LIBRARY_TYPE's: STATIC, SHARED, INTERFACE or OBJECT"
			)
		endif ()
	else ()
		set (IHTA_ADD_LIB_TYPES STATIC)
		if (BUILD_SHARED_LIBS)
			set (IHTA_ADD_LIB_TYPES SHARED)
		endif ()
	endif ()

	if (NOT DEFINED IHTA_ADD_LIB_INCLUDE_DIR)
		set (IHTA_ADD_LIB_INCLUDE_DIR ${CMAKE_CURRENT_SOURCE_DIR}/include)
	endif ()

	if (NOT DEFINED IHTA_ADD_LIB_OBJECT_LIB_POSTFIX)
		set (IHTA_ADD_LIB_OBJECT_LIB_POSTFIX _object)
	endif ()

	if (DEFINED IHTA_ADD_LIB_NAMESPACE AND NOT DEFINED IHTA_ADD_LIB_IDE_FOLDER)
		set (IHTA_ADD_LIB_IDE_FOLDER ${IHTA_ADD_LIB_NAMESPACE})
	elseif (NOT DEFINED IHTA_ADD_LIB_NAMESPACE AND DEFINED IHTA_ADD_LIB_IDE_FOLDER)
		set (IHTA_ADD_LIB_NAMESPACE ${IHTA_ADD_LIB_IDE_FOLDER})
	elseif (NOT DEFINED IHTA_ADD_LIB_NAMESPACE AND NOT DEFINED IHTA_ADD_LIB_IDE_FOLDER)
		message (FATAL_ERROR "ihta_add_library requires to set either a NAMESPACE or an IDE_FOLDER")
	endif ()

	if (IHTA_ADD_LIB_TEST_INPLACE OR IHTA_ADD_LIB_TEST_INTERNALS)
		# todo
	else ()
		set (IHTA_ADD_LIB_TARGET ${IHTA_ADD_LIB_NAME})

		add_library (${IHTA_ADD_LIB_NAME} ${IHTA_ADD_LIB_LIBRARY_TYPE} "")
		add_library (${IHTA_ADD_LIB_NAMESPACE}::${IHTA_ADD_LIB_NAME} ALIAS ${IHTA_ADD_LIB_NAME})

		target_sources (${IHTA_ADD_LIB_NAME} PRIVATE ${IHTA_ADD_LIB_SOURCES})
	endif ()

	# Include Directory
	target_include_directories (
		${IHTA_ADD_LIB_TARGET}
		PUBLIC $<BUILD_INTERFACE:${IHTA_ADD_LIB_INCLUDE_DIR}>
			   $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/${IHTA_ADD_LIB_INSTALL_INCLUDE_DIR}>
	)

	# Required compiler features
	target_compile_features (${IHTA_ADD_LIB_TARGET} PUBLIC cxx_std_17)

	# If build out of parent project, add parent folder library to parent project folder
	if (NOT CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
		set_property (TARGET ${IHTA_ADD_LIB_TARGET} PROPERTY FOLDER ${IHTA_ADD_LIB_IDE_FOLDER})
	endif ()

	# Organize sources in folders
	GroupSourcesByFolder (${IHTA_ADD_LIB_TARGET})

	if (IHTA_ADD_LIB_OUT_VAR)
		set (${IHTA_ADD_LIB_OUT_VAR} ${IHTA_ADD_LIB_TARGET})
	endif ()
endmacro ()
