include_guard ()

function (install_runtime_dependencies target destination component)
	install (TARGETS ${target} RUNTIME DESTINATION ${destination} COMPONENT ${component})

	if (UNIX AND NOT APPLE)
		set_property (TARGET ${PROJECT_NAME} PROPERTY INSTALL_RPATH "$ORIGIN")
	endif ()

	if (WIN32)
		set (_runtime_dependency_filters "PRE_EXCLUDE_REGEXES \"api-ms-win-crt\"
				POST_EXCLUDE_REGEXES \"Windows\" \"WINDOWS\""
		)
	elseif (UNIX AND NOT APPLE)
		set (
			_runtime_dependency_filters
			"PRE_EXCLUDE_REGEXES
				\"^linux-vdso\"
				\"^ld-linux\"
				\"^libc[.]so\"
				\"^libm[.]so\"
				\"^libpthread[.]so\"
				\"^libdl[.]so\"
				\"^librt[.]so\"
				\"^libutil[.]so\"
				\"^libresolv[.]so\"
				\"^libnss_\"
				\"^libanl[.]so\"
				POST_EXCLUDE_REGEXES \"^/(usr/)?lib(64)?/\""
		)
	endif ()

	if (WIN32 OR (UNIX AND NOT APPLE))
		# Scan the target binary to include non-imported shared libraries from the build tree.
		install (
			CODE "file (
					GET_RUNTIME_DEPENDENCIES
					EXECUTABLES
					\"$<TARGET_FILE:${target}>\"
					RESOLVED_DEPENDENCIES_VAR _r_deps
					UNRESOLVED_DEPENDENCIES_VAR _u_deps
					${_runtime_dependency_filters}
				)
				foreach (_file \${_r_deps})
					file (
						INSTALL
						DESTINATION \${CMAKE_INSTALL_PREFIX}/${destination}
						FOLLOW_SYMLINK_CHAIN FILES \"\${_file}\"
					)
				endforeach ()
				list (LENGTH _u_deps _u_length)
				if (\"\${_u_length}\" GREATER 0)
					message (WARNING \"Unresolved dependencies detected!\\n\${_u_deps}\")
				endif ()"
			COMPONENT ${component}
		)
	endif ()
endfunction ()
