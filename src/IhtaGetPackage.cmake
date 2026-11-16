# These commands can be included from several projects and function scopes.
# Define them only once for the entire CMake configuration.
include_guard (GLOBAL)

# Register CPM arguments without fetching the package. Global properties keep the
# catalog visible across directory and FetchContent/CPM function scopes.
# Example: ihta_register_package (NAME eigen GIT_REPOSITORY <url> GIT_TAG 3.4.0)
function (ihta_register_package)
	cmake_parse_arguments (PARSE_ARGV 0 _package "" "NAME" "")
	if (NOT _package_NAME OR _package_KEYWORDS_MISSING_VALUES)
		message (FATAL_ERROR "ihta_register_package requires NAME <package> and CPM source arguments")
	endif ()
	# Read the same arguments again looking for a supported source.
	cmake_parse_arguments (PARSE_ARGV 0 _source "" "GITHUB_REPOSITORY;GITLAB_REPOSITORY;BITBUCKET_REPOSITORY;GIT_REPOSITORY;SOURCE_DIR;URL" "")
	if (NOT _source_GITHUB_REPOSITORY AND NOT _source_GITLAB_REPOSITORY AND NOT _source_BITBUCKET_REPOSITORY
		AND NOT _source_GIT_REPOSITORY AND NOT _source_SOURCE_DIR AND NOT _source_URL)
		message (FATAL_ERROR "Package ${_package_NAME} requires a repository, URL or SOURCE_DIR")
	endif ()
	# lowercase lookup key
	string (TOLOWER "${_package_NAME}" _key)
	get_property (_registered GLOBAL PROPERTY "IHTA_PACKAGE_${_key}" SET)
	if (_registered)
		# Repeating an identical registration is harmless. Different declarations
		# for the same name are an error instead of silently choosing a version
		get_property (_previous GLOBAL PROPERTY "IHTA_PACKAGE_${_key}")
		if (NOT "${_previous}" STREQUAL "${ARGV}")
			message (FATAL_ERROR "Conflicting registration for package ${_package_NAME}")
		endif ()
		return ()
	endif ()
	# ARGV contains every original argument, including NAME, source and version.
	# Store the recipe separately from the list of known names. Neither property
	# means that a dependency has been downloaded or added to the build yet.
	set_property (GLOBAL PROPERTY "IHTA_PACKAGE_${_key}" "${ARGV}")
	set_property (GLOBAL APPEND PROPERTY IHTA_KNOWN_PACKAGES "${_package_NAME}")
endfunction ()

# Resolve in a function to keep scratch variables out of the consumer's scope.
# _output is the name of the variable that receives the resolved CPM arguments.
function (_ihta_resolve_package _output)
	# ARGC includes _output, so at least two arguments are required here.
	if (ARGC LESS 2)
		message (FATAL_ERROR "IHTAGetPackage requires a registered name or CPM arguments")
	endif ()
	# ARGN contains the arguments after _output. Its first item is either a
	# registered package name or the beginning of a normal CPM request.
	list (GET ARGN 0 _name)
	string (TOLOWER "${_name}" _key)
	get_property (_registered GLOBAL PROPERTY "IHTA_PACKAGE_${_key}" SET)
	if (_registered)
		# The catalog already supplies NAME; remove the positional name so only
		# consumer settings remain, e.g. OPTIONS "BUILD_TESTING OFF".
		list (REMOVE_AT ARGN 0)
		# Consumers choose build settings; source and version belong to the catalog.
		# Check each keyword before parsing: OPTIONS consumes multiple values and
		# could otherwise absorb an attempted GIT_TAG or VERSION override.
		foreach (_argument IN LISTS ARGN)
			if (_argument MATCHES "^(NAME|VERSION|GIT_TAG|GITHUB_REPOSITORY|GITLAB_REPOSITORY|BITBUCKET_REPOSITORY|GIT_REPOSITORY|SOURCE_DIR|URL|URL_HASH|URL_MD5)$")
				message (FATAL_ERROR "Source/version override ${_argument} for ${_name} belongs in IhtaPackageRegistry.cmake")
			endif ()
		endforeach ()
		# Allow the listed single-value settings and multi-value OPTIONS/PATCHES.
		# Unknown arguments or keywords without values indicate a malformed request.
		cmake_parse_arguments (_request "" "DOWNLOAD_ONLY;EXCLUDE_FROM_ALL;SYSTEM;SOURCE_SUBDIR" "OPTIONS;PATCHES" ${ARGN})
		if (_request_UNPARSED_ARGUMENTS OR _request_KEYWORDS_MISSING_VALUES)
			message (FATAL_ERROR "Invalid settings for registered package ${_name}; keep sources and versions in IhtaPackageRegistry.cmake")
		endif ()
		# Combine the central source/version declaration with consumer settings.
		get_property (_arguments GLOBAL PROPERTY "IHTA_PACKAGE_${_key}")
		list (APPEND _arguments ${ARGN})
	else ()
		# An unknown bare name has no source information. A single CPM shorthand
		# such as "gh:owner/repo#v1.0" contains ':' or '/' and can be forwarded.
		if (ARGC EQUAL 2 AND NOT _name MATCHES "[:/]")
			message (FATAL_ERROR "Unknown package '${_name}'; register it or supply full CPM arguments")
		endif ()
		# Forward unregistered requests to CPM, including its full keyword form:
		# IHTAGetPackage (NAME other GITHUB_REPOSITORY owner/other VERSION 1.0)
		set (_arguments ${ARGN})
	endif ()
	# Functions have their own variable scope. Return the argument list to the
	# calling macro by setting the variable whose name was passed as _output.
	set (${_output} "${_arguments}" PARENT_SCOPE)
endfunction ()

# A macro lets CPM's <name>_SOURCE_DIR, <name>_BINARY_DIR and <name>_ADDED
# outputs reach the consumer, just as with a direct CPMAddPackage call.
macro (IHTAGetPackage)
	# Resolve first, then let CPM perform acquisition and handle repeated requests.
	_ihta_resolve_package (_ihta_package_arguments ${ARGV})
	CPMAddPackage (${_ihta_package_arguments})
	# Only remove our temporary argument list; keep CPM's outputs for the caller.
	unset (_ihta_package_arguments)
endmacro ()

