include_guard ()

function (install_runtime_dependencies target destination component)
	if (WIN32)
		install (TARGETS ${target} RUNTIME_DEPENDENCY_SET ${target}_runtime_dependencies
				 RUNTIME DESTINATION ${destination} COMPONENT ${component}
		)

		install (
			RUNTIME_DEPENDENCY_SET
			${target}_runtime_dependencies
			POST_EXCLUDE_REGEXES
			Windows
			WINDOWS
			PRE_EXCLUDE_REGEXES
			api-ms-win-crt
			RUNTIME
			DESTINATION
			${destination}
			COMPONENT
			${component}
		)
	elseif (UNIX AND NOT APPLE)
		set_property (TARGET ${PROJECT_NAME} PROPERTY INSTALL_RPATH "$ORIGIN")

		install (TARGETS ${target} RUNTIME DESTINATION ${destination} COMPONENT ${component})

		# Runtime dependency sets omit non-imported shared libraries from the build tree.
		install (
			CODE "file (
					GET_RUNTIME_DEPENDENCIES
					EXECUTABLES
					\"$<TARGET_FILE:${target}>\"
					RESOLVED_DEPENDENCIES_VAR _r_deps
					UNRESOLVED_DEPENDENCIES_VAR _u_deps
					PRE_EXCLUDE_REGEXES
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
					POST_EXCLUDE_REGEXES \"^/(usr/)?lib(64)?/\"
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
	else ()
		install (TARGETS ${target} RUNTIME DESTINATION ${destination} COMPONENT ${component})
	endif ()
endfunction ()
