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
macro (ihta_add_test)
	set (options)
	set (oneValueArgs NAME TEST_TARGET IDE_FOLDER)
	set (multiValueArgs SOURCES COV_SOURCES)
	cmake_parse_arguments (IHTA_ADD_TEST "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

	if (NOT DEFINED IHTA_ADD_TEST_NAME AND DEFINED IHTA_ADD_TEST_TEST_TARGET)
		set (IHTA_ADD_TEST_NAME ${IHTA_ADD_TEST_TEST_TARGET}UnitTest)
	elseif (NOT DEFINED IHTA_ADD_TEST_NAME AND NOT DEFINED IHTA_ADD_TEST_TEST_TARGET)
		message (FATAL_ERROR "ihta_add_test requires the definition of either the NAME or the TEST_TARGET.")
	endif ()

	# Add required packages
	CPMAddPackage (
		NAME catch2
		GITHUB_REPOSITORY catchorg/Catch2
		VERSION 3.1.0
		OPTIONS "CATCH_INSTALL_DOCS OFF"
	)

	set_property (TARGET Catch2 Catch2WithMain PROPERTY FOLDER "external_libs")

	CPMAddPackage (
		NAME FakeIt
		GITHUB_REPOSITORY eranpeer/FakeIt
		GIT_TAG 2.3.0
		DOWNLOAD_ONLY ON
	)

	find_program (OPENCPPCOVERAGE OpenCppCoverage)

	if (OPENCPPCOVERAGE)
		CPMAddPackage (
			NAME cpp_coverage
			GITHUB_REPOSITORY ekcoh/cpp-coverage
			GIT_TAG master
			OPTIONS "CPP_COVERAGE_ENABLE_COV_COMMANDS ON"
		)
		# TODO set output types with quotes -> does not work :(

		# unset(CPP_COVERAGE_REPORT_TYPE CACHE)

		# set ( CPP_COVERAGE_REPORT_TYPE "\"Html;Badges\"" CACHE STRING "Report type passed to report tool via --reporttype argument" )
	endif ()

	# Add the test executable
	add_executable (${IHTA_ADD_TEST_NAME} ${IHTA_ADD_TEST_SOURCES})

	target_include_directories (${IHTA_ADD_TEST_NAME} PRIVATE ${FakeIt_SOURCE_DIR}/single_header/catch)

	target_link_libraries (${IHTA_ADD_TEST_NAME} PRIVATE Catch2::Catch2WithMain ${IHTA_ADD_TEST_TEST_TARGET})

	target_compile_features (${IHTA_ADD_TEST_NAME} PUBLIC cxx_std_17)

	set_property (TARGET ${IHTA_ADD_TEST_NAME} PROPERTY FOLDER "UnitTest/${IHTA_ADD_TEST_IDE_FOLDER}")

	if (OPENCPPCOVERAGE)
		if (DEFINED IHTA_ADD_TEST_TEST_TARGET)
			get_target_property (IHTA_ADD_TEST_TEST_TARGET_SOURCE_DIR ${IHTA_ADD_TEST_TEST_TARGET} SOURCE_DIR)
			list (APPEND IHTA_ADD_TEST_COV_SOURCES "${IHTA_ADD_TEST_TEST_TARGET_SOURCE_DIR}/include"
				  "${IHTA_ADD_TEST_TEST_TARGET_SOURCE_DIR}/src"
			)
		endif ()

		cpp_coverage_add_test (
			TARGET
			${IHTA_ADD_TEST_NAME}
			SOURCES
			${IHTA_ADD_TEST_COV_SOURCES}
			EXCLUDED_SOURCES
			"*out*"
			"*build*"
			REPORT_FOR_GLOBAL
		)
	else ()
		# use [namespace].[class].[testname] naming
		add_test (NAME "${IHTA_ADD_TEST_NAME}.Global.Global" COMMAND ${IHTA_ADD_TEST_NAME}) # todo fix namespace name
	endif ()
endmacro ()
