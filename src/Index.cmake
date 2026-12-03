cmake_minimum_required (VERSION 3.21 FATAL_ERROR)

include_guard ()

include (${CMAKE_CURRENT_LIST_DIR}/InitProject.cmake)

# Check for CPM
set (CPM_DOWNLOAD_VERSION 0.40.5)
file (GLOB CPM_MODULE_LOCATIONS ${CMAKE_BINARY_DIR}/cmake/CPM*.cmake)

set (CPM_NEEDS_DOWNLOAD FALSE)

if (NOT CPM_MODULE_LOCATIONS)
	set (CPM_NEEDS_DOWNLOAD TRUE)
else ()
	list (GET CPM_MODULE_LOCATIONS -1 CPM_MODULE_LOCATION)
	string (REGEX REPLACE ".*CPM_([0-9]+\\.[0-9]+\\.[0-9]+)\\.cmake" "\\1" CPM_MODULE_VERSION ${CPM_MODULE_LOCATION})

	if (CPM_MODULE_VERSION VERSION_LESS CPM_DOWNLOAD_VERSION)
		set (CPM_NEEDS_DOWNLOAD TRUE)
	endif ()
endif ()

if (CPM_NEEDS_DOWNLOAD)
	set (CPM_MODULE_LOCATION "${CMAKE_BINARY_DIR}/cmake/CPM_${CPM_DOWNLOAD_VERSION}.cmake")

	message (STATUS "Downloading CPM.cmake")
	file (DOWNLOAD https://github.com/TheLartians/CPM.cmake/releases/download/v${CPM_DOWNLOAD_VERSION}/CPM.cmake
		  ${CPM_MODULE_LOCATION}
	)
endif ()

include (${CPM_MODULE_LOCATION})

# This is a workaround unil all 3rd party libraries are updated to support newer CMake versions.
set(CMAKE_POLICY_VERSION_MINIMUM 3.5 CACHE STRING "" FORCE)

include (${CMAKE_CURRENT_LIST_DIR}/GetCommonLibraries.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/BuildDoc.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/IhtaAddTest.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/IhtaAddLibrary.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/IhtaPackagePythonWheel.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/InstallRuntimeDeps.cmake)
include (${CMAKE_CURRENT_LIST_DIR}/IhtaFindPackage.cmake)
