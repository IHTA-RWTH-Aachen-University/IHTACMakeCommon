cmake_minimum_required (VERSION 3.20 FATAL_ERROR)

include_guard ()

include (${CMAKE_CURRENT_LIST_DIR}/InitProject.cmake)

# Check for CPM
file (GLOB CPM_MODULE_LOCATIONS ${CMAKE_BINARY_DIR}/cmake/CPM*.cmake)

if (NOT CPM_MODULE_LOCATIONS)
	set (CPM_DOWNLOAD_VERSION 0.37.0)
	set (CPM_MODULE_LOCATION "${CMAKE_BINARY_DIR}/cmake/CPM_${CPM_DOWNLOAD_VERSION}.cmake")

	message (STATUS "Downloading CPM.cmake")
	file (DOWNLOAD https://github.com/TheLartians/CPM.cmake/releases/download/v${CPM_DOWNLOAD_VERSION}/CPM.cmake
		  ${CPM_MODULE_LOCATION}
	)
else ()
	list (GET CPM_MODULE_LOCATIONS -1 CPM_MODULE_LOCATION)
endif ()

include (${CPM_MODULE_LOCATION})

include (${CMAKE_CURRENT_LIST_DIR}/GetCommonLibraries.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/BuildDoc.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/IhtaAddTest.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/IhtaAddLibrary.cmake)

macro (find_package)

	if (AVAILABLE_SUB_PROJECTS)
		string (TOLOWER "${ARGV0}" _pkg_low)
		string (TOLOWER "${AVAILABLE_SUB_PROJECTS}" _sub_low)

		if (${_pkg_low} STREQUAL ${_sub_low})
			message (WARNING "Package ${ARGV0} available as a sub project; skip find_package")
		else ()
			_find_package (${ARGV})
		endif ()
	else ()
		_find_package (${ARGV})
	endif ()

	# if (NOT "${ARGV0}" IN_LIST AVAILABLE_SUB_PROJECTS)
	# 	message (FATAL_ERROR "Package ${ARGV0} not found as a Target; using find_package")
	# 	# _find_package (${ARGV})
	# else ()
	# 	message (FATAL_ERROR "Package ${ARGV0} found as a Target; skip find_package")
	# endif ()
endmacro ()

CPMAddPackage (
	NAME project_options
	GITHUB_REPOSITORY aminya/project_options
	VERSION 0.36.4
	DOWNLOAD_ONLY YES
)

include (${project_options_SOURCE_DIR}/src/VCEnvironment.cmake)

if ("${CMAKE_TOOLCHAIN_FILE}" STREQUAL "")
	msvc_toolchain ()
else ()
	message (STATUS "project_options: skipping msvc_toolchain as CMAKE_TOOLCHAIN_FILE is set")
endif ()
