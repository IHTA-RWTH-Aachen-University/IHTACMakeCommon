#The helper file can be loaded multiple times 
#because CPM and FetchContent use different function scopes.
#A normal include_guard() won't necessarily prevent this. Unlike variables, CMake command definitions remain active after their defining scope ends.
#If we redefine find_package() twice, its fallback _find_package() will point to the previous wrapper instead of the original CMake command. This causes infinite recursion 
#Install the wrapper only once.
include_guard (GLOBAL)

macro (find_package)
	if (AVAILABLE_SUB_PROJECTS)
		string (TOLOWER "${ARGV0}" _pkg_low)
		set (_found_in_sub_projects OFF)

		foreach (_sub_project ${AVAILABLE_SUB_PROJECTS})
			string (TOLOWER "${_sub_project}" _sub_low)
			if (${_pkg_low} STREQUAL ${_sub_low})
				set (_found_in_sub_projects ON)
				break ()
			endif ()
		endforeach ()

		if (_found_in_sub_projects)
			message (WARNING "Package ${ARGV0} available as a sub project; skip find_package")
		else ()
			_find_package (${ARGV})
		endif ()
	else ()
		_find_package (${ARGV})
	endif ()
endmacro ()
