include_guard ()

#[=======================================================================[.rst:
..command:: ihta_package_python_wheel

	Macro to create a Python wheel package from a target.

	::

		ihta_package_python_wheel(
			TARGET_NAME <target-name>
			[PACKAGE_NAME <package-name>]
			[VERSION <package-version>]
			[OUTPUT_VAR <output-variable-name>]
		)

	.. variable:: TARGET_NAME

		Name of the target to package.

	.. variable:: PACKAGE_NAME

		Name of the package. If not given, the target name will be used.

	.. variable:: VERSION

		Version of the package. If not given, the version will be set to `0.0.0`.

	.. variable:: OUTPUT_VAR

		Name of the variable to store the output directory of the wheel package.

	Linux wheels are repaired with auditwheel and placed in ``dist/manylinux``.
	Linked non-system runtime libraries are copied beside the executable and use
	``$ORIGIN`` for lookup. Build in the desired manylinux environment to produce
	a compatible wheel.

#]=======================================================================]
function (ihta_package_python_wheel)
	set (options)
	set (oneValueArgs TARGET_NAME PACKAGE_NAME VERSION OUTPUT_VAR)
	set (multiValueArgs)
	cmake_parse_arguments (PACK_WHL "${options}" "${oneValueArgs}" "${multiValueArgs}" ${ARGN})

	if (NOT PACK_WHL_PACKAGE_NAME)
		set (PACK_WHL_PACKAGE_NAME ${PACK_WHL_TARGET_NAME})
	endif ()

	if (NOT PACK_WHL_VERSION)
		message (WARNING "No version specified for Python wheel package. Defaulting to 0.0.0")
		set (PACK_WHL_VERSION "0.0.0")
	endif ()

	find_package (Python3 REQUIRED COMPONENTS Interpreter)

	set (PACKAGE_WHL_BASE_DIR ${CMAKE_BINARY_DIR}/ihta_pack_whl)
	set (PACKAGE_WORKING_DIR ${PACKAGE_WHL_BASE_DIR}/${PACK_WHL_PACKAGE_NAME})
	set (PACKAGE_INIT_DIR ${PACKAGE_WORKING_DIR}/src/${PACK_WHL_PACKAGE_NAME})
	set (DIST_DIR ${PACKAGE_WORKING_DIR}/dist)
	set (PACKAGE_OUTPUT_DIR ${DIST_DIR})
	set (PACKAGE_AUDITWHEEL_COMMAND)
	set (PACKAGE_RUNTIME_DEPENDENCY_COMMAND)
	set (PACKAGE_PURE_PYTHON True)

	if (WIN32)
		set (
			PACKAGE_RUNTIME_DEPENDENCY_COMMAND
			COMMAND ${CMAKE_COMMAND} -E copy -t "${PACKAGE_INIT_DIR}" $<TARGET_RUNTIME_DLLS:${PACK_WHL_TARGET_NAME}>
		)
	elseif (CMAKE_SYSTEM_NAME STREQUAL "Linux")
		set (PACKAGE_PURE_PYTHON False)
		set (PACKAGE_OUTPUT_DIR ${DIST_DIR}/manylinux)
		find_program (PATCHELF_EXECUTABLE patchelf REQUIRED)
		set (
			PACKAGE_RUNTIME_DEPENDENCY_SCRIPT_CONTENT
			"if(NOT EXISTS \"\${EXECUTABLE}\")
	message(FATAL_ERROR \"Executable not found: \${EXECUTABLE}\")
endif()

file(MAKE_DIRECTORY \"\${DESTINATION}\")
file(GET_RUNTIME_DEPENDENCIES
	EXECUTABLES \"\${EXECUTABLE}\"
	RESOLVED_DEPENDENCIES_VAR resolved_dependencies
	UNRESOLVED_DEPENDENCIES_VAR unresolved_dependencies
	POST_EXCLUDE_REGEXES
		\"^/lib(/|$)\"
		\"^/lib64(/|$)\"
		\"^/usr/lib(/|$)\"
		\"^/usr/lib64(/|$)\"
)

if(unresolved_dependencies)
	message(FATAL_ERROR \"Unresolved runtime dependencies: \${unresolved_dependencies}\")
endif()

set(packaged_files \"\${PACKAGED_EXECUTABLE}\")
foreach(dependency IN LISTS resolved_dependencies)
	file(INSTALL
		DESTINATION \"\${DESTINATION}\"
		TYPE SHARED_LIBRARY
		FOLLOW_SYMLINK_CHAIN
		FILES \"\${dependency}\"
	)
	file(REAL_PATH \"\${dependency}\" real_dependency)
	get_filename_component(dependency_filename \"\${real_dependency}\" NAME)
	list(APPEND packaged_files \"\${DESTINATION}/\${dependency_filename}\")
endforeach()
list(REMOVE_DUPLICATES packaged_files)

foreach(packaged_file IN LISTS packaged_files)
	if(NOT EXISTS \"\${packaged_file}\")
		message(FATAL_ERROR \"Packaged runtime file not found: \${packaged_file}\")
	endif()
	execute_process(
		COMMAND \"\${PATCHELF_EXECUTABLE}\" --set-rpath \"$ORIGIN\" \"\${packaged_file}\"
		RESULT_VARIABLE patchelf_result
	)
	if(NOT patchelf_result EQUAL 0)
		message(FATAL_ERROR \"Failed to set packaged runtime path on \${packaged_file}\")
	endif()
endforeach()
"
		)
		file (
			GENERATE
			OUTPUT ${PACKAGE_WORKING_DIR}/package_runtime_dependencies.cmake
			CONTENT "${PACKAGE_RUNTIME_DEPENDENCY_SCRIPT_CONTENT}"
		)
		set (
			PACKAGE_RUNTIME_DEPENDENCY_COMMAND
			COMMAND ${CMAKE_COMMAND}
				"-DEXECUTABLE=$<TARGET_FILE:${PACK_WHL_TARGET_NAME}>"
				"-DPACKAGED_EXECUTABLE=${PACKAGE_INIT_DIR}/$<TARGET_FILE_NAME:${PACK_WHL_TARGET_NAME}>"
				"-DDESTINATION=${PACKAGE_INIT_DIR}"
				"-DPATCHELF_EXECUTABLE=${PATCHELF_EXECUTABLE}"
				-P ${PACKAGE_WORKING_DIR}/package_runtime_dependencies.cmake
		)
		set (
			AUDITWHEEL_SCRIPT_CONTENT
			"from pathlib import Path
import subprocess
import sys

dist_dir = Path(sys.argv[1])
wheels = list(dist_dir.glob(\"*.whl\"))
if len(wheels) != 1:
	raise RuntimeError(f\"Expected exactly one wheel in {dist_dir}, found {len(wheels)}\")
subprocess.run(
	[sys.executable, \"-m\", \"auditwheel\", \"repair\", \"--wheel-dir\", str(dist_dir / \"manylinux\"), str(wheels[0])],
	check=True,
)
"
		)
		file (
			GENERATE
			OUTPUT ${PACKAGE_WORKING_DIR}/repair_wheel.py
			CONTENT "${AUDITWHEEL_SCRIPT_CONTENT}"
		)
		set (
			PACKAGE_AUDITWHEEL_COMMAND
			COMMAND ${Python3_EXECUTABLE} ${PACKAGE_WORKING_DIR}/repair_wheel.py ${DIST_DIR}
		)
	endif ()

	set (
		BUILDER_PLUGIN_CONTENT
		[[
from hatchling.builders.hooks.plugin.interface import BuildHookInterface

from typing import Any
import sysconfig

class CustomBuildHook(BuildHookInterface):
	def initialize(self, version: str, build_data: dict[str, Any]) -> None:
		build_data["pure_python"] = True
		build_data["infer_tag"] = False

		platform_tag = sysconfig.get_platform()
		platform_tag = platform_tag.replace("-", "_").replace(".", "_")

		build_data["tag"] = f"py3-none-{platform_tag}"
	]]
	)
	string (
		REPLACE
		"build_data[\"pure_python\"] = True"
		"build_data[\"pure_python\"] = ${PACKAGE_PURE_PYTHON}"
		BUILDER_PLUGIN_CONTENT
		"${BUILDER_PLUGIN_CONTENT}"
	)

	set (
		PYPROJECT_CONTENT
		"
[build-system]
requires = [\"hatchling\"]
build-backend = \"hatchling.build\"

[project]
name = \"${PACK_WHL_PACKAGE_NAME}\"
description = \"Package containing the ${PACK_WHL_TARGET_NAME} executable\"
requires-python = \">=3.9\"
version = \"${PACK_WHL_VERSION}\"

[project.scripts]
${PACK_WHL_TARGET_NAME} = \"${PACK_WHL_PACKAGE_NAME}:${PACK_WHL_TARGET_NAME}\"

[tool.hatch.build.targets.wheel.hooks.custom]
path = \"builder_plugin.py\"
	"
	)

	file (
		GENERATE
		OUTPUT ${PACKAGE_WORKING_DIR}/src/${PACK_WHL_PACKAGE_NAME}/__init__.py
		CONTENT "from pathlib import Path
import subprocess
import sys

EXECUTABLE_PATH = Path(__file__).parent / \"$<TARGET_FILE_NAME:${PACK_WHL_TARGET_NAME}>\"
__version__ = \"${PACK_WHL_VERSION}\"

def ${PACK_WHL_TARGET_NAME}():
	if not EXECUTABLE_PATH.exists():
		raise FileNotFoundError(f\"Executable not found: {EXECUTABLE_PATH}\")
	raise SystemExit(subprocess.call([str(EXECUTABLE_PATH)] + sys.argv[1:], close_fds=False))
"
	)
	file (
		GENERATE
		OUTPUT ${PACKAGE_WORKING_DIR}/builder_plugin.py
		CONTENT "${BUILDER_PLUGIN_CONTENT}"
	)
	file (
		GENERATE
		OUTPUT ${PACKAGE_WORKING_DIR}/pyproject.toml
		CONTENT "${PYPROJECT_CONTENT}"
	)

	set (PACKAGE_BUILD_TOOLS wheel build)
	if (CMAKE_SYSTEM_NAME STREQUAL "Linux")
		list (APPEND PACKAGE_BUILD_TOOLS auditwheel)
	endif ()

	# Define packaging target
	add_custom_target (
		package_wheel_${PACK_WHL_TARGET_NAME} ALL
		# Ensure package directory exists
		COMMAND ${CMAKE_COMMAND} -E make_directory "${PACKAGE_WORKING_DIR}"
		COMMAND ${CMAKE_COMMAND} -E make_directory "${PACKAGE_OUTPUT_DIR}"
		COMMAND ${CMAKE_COMMAND} -E make_directory "${PACKAGE_INIT_DIR}"
		# Copy executable to package directory
		COMMAND ${CMAKE_COMMAND} -E copy "$<TARGET_FILE:${PACK_WHL_TARGET_NAME}>"
				"${PACKAGE_INIT_DIR}/$<TARGET_FILE_NAME:${PACK_WHL_TARGET_NAME}>"
		# Stage linked runtime dependencies and apply a wheel-relative Linux RPATH.
		${PACKAGE_RUNTIME_DEPENDENCY_COMMAND}
		# Ensure wheel is installed
		COMMAND ${Python3_EXECUTABLE} -m pip install --upgrade ${PACKAGE_BUILD_TOOLS}
		# Build the wheel using pyproject.toml
		COMMAND ${Python3_EXECUTABLE} -m build --wheel
		# Bundle Linux shared-library dependencies and assign the manylinux tag
		${PACKAGE_AUDITWHEEL_COMMAND}
		WORKING_DIRECTORY "${PACKAGE_WORKING_DIR}"
		COMMENT "Generating Python wheel for ${PACK_WHL_TARGET_NAME} ..."
		COMMAND_EXPAND_LISTS
	)
	# make this target depend on the build target
	add_dependencies (package_wheel_${PACK_WHL_TARGET_NAME} ${PACK_WHL_TARGET_NAME})

	# put the target in an IDE folder
	set_property (TARGET package_wheel_${PACK_WHL_TARGET_NAME} PROPERTY FOLDER "package_wheel")

	if (PACK_WHL_OUTPUT_VAR)
		set (
			${PACK_WHL_OUTPUT_VAR}
			${PACKAGE_OUTPUT_DIR}
			PARENT_SCOPE
		)
	endif ()

endfunction ()
