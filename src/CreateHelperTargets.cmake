include_guard ()

CPMAddPackage (
	NAME project_options
	GITHUB_REPOSITORY aminya/project_options
	VERSION 0.26.3
	DOWNLOAD_ONLY YES
)

include ("${project_options_SOURCE_DIR}/src/Utilities.cmake")
include ("${project_options_SOURCE_DIR}/src/SystemLink.cmake")
include ("${project_options_SOURCE_DIR}/src/CompilerWarnings.cmake")
include ("${project_options_SOURCE_DIR}/src/StaticAnalyzers.cmake")
include ("${project_options_SOURCE_DIR}/src/Sanitizers.cmake")

#[=======================================================================[.rst:
..command:: create_helper_targets

	Creates three helper targets:

	* `warning_flags` which enables many useful warnings.
	* `warning_error_flags` which enables many useful warnings and enables warnings as errors.
	* `option_flags` which enables sanitizers.

	These targets can then be linked to library or executable targets.

	::

		create_helper_targets()
		target_link_libraries(LibTarget PRIVATE warning_error_flags)

#]=======================================================================]
macro (create_helper_targets)
	if (NOT TARGET IHTA::warning_flags)
		add_library (warning_flags INTERFACE)
		add_library (IHTA::warning_flags ALIAS warning_flags)

		add_library (warning_error_flags INTERFACE)
		add_library (IHTA::warning_error_flags ALIAS warning_error_flags)

		add_library (option_flags INTERFACE)
		add_library (IHTA::option_flags ALIAS option_flags)

		set_project_warnings (warning_flags FALSE "" "" "" "")
		set_project_warnings (warning_error_flags TRUE "" "" "" "")

		# TODO: Adapt this list depending on the compiler and/or via macro parameter-
		enable_sanitizers (
			option_flags
			TRUE # SANITIZER_ADDRESS
			FALSE # SANITIZER_LEAK
			TRUE # SANITIZER_UNDEFINED_BEHAVIOR
			FALSE # SANITIZER_THREAD
			FALSE # SANITIZER_MEMORY
		)
	endif ()
endmacro ()
