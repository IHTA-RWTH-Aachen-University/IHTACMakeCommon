cmake_minimum_required (VERSION 3.20 FATAL_ERROR)

include_guard ()

#[=======================================================================[.rst:
..command:: set_ihta_common_base_dir

	Set the base dir for the library to reference bundled files.

	::

		set_ihta_common_base_dir()

#]=======================================================================]
macro (set_ihta_common_base_dir)
	get_directory_property (LISTFILE_STACK LISTFILE_STACK)
	list (POP_BACK LISTFILE_STACK _LIST_FILE)
	cmake_path (GET _LIST_FILE PARENT_PATH IHTA_CMAKE_COMMON_BASE_DIR)
endmacro ()

include (${CMAKE_CURRENT_LIST_DIR}/InitProject.cmake)

# Check for CPM
file (GLOB CPM_MODULE_LOCATIONS ${CMAKE_BINARY_DIR}/cmake/CPM*.cmake)

list (GET CPM_MODULE_LOCATIONS -1 CPM_MODULE_LOCATION)

if (NOT (EXISTS ${CPM_MODULE_LOCATION}))
	set (CPM_DOWNLOAD_VERSION 0.37.0)
	set (CPM_MODULE_LOCATION "${CMAKE_BINARY_DIR}/cmake/CPM_${CPM_DOWNLOAD_VERSION}.cmake")

	if (NOT (EXISTS ${CPM_MODULE_LOCATION}))
		message (STATUS "Downloading CPM.cmake")
		file (DOWNLOAD https://github.com/TheLartians/CPM.cmake/releases/download/v${CPM_DOWNLOAD_VERSION}/CPM.cmake
			  ${CPM_MODULE_LOCATION}
		)
	endif (NOT (EXISTS ${CPM_MODULE_LOCATION}))
endif ()

include (${CPM_MODULE_LOCATION})

include (${CMAKE_CURRENT_LIST_DIR}/GetCommonLibraries.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/CreateHelperTargets.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/BuildDoc.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/StaticAnalysis.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/IhtaAddTest.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/IhtaAddLibrary.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/UseSharedConfigs.cmake)
