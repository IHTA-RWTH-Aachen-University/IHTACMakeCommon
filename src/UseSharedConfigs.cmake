include_guard ()

#[=======================================================================[.rst:
..command:: use_shared_configs

	Macro for using shared configuration files shipped with this library.
	Currently
	- `.clang-tidy`
	- `.clang-format`
	- `.cmake-format`
	are supported.

	This should be called after `project` so that `PROJECT_SOURCE_DIR` is set.

	::

		use_shared_configs(TRUE TRUE FALSE)

	.. variable:: SHARE_CLANG_FORMAT

		Use the shipped `.clang-format` config.

	.. variable:: SHARE_CMAKE_FORMAT

		Use the shipped `.cmake-format` config.

	.. variable:: SHARE_CLANG_TIDY

		Use the shipped `.clang-tidy` config.

#]=======================================================================]
macro (use_shared_configs SHARED_CLANG_FORMAT SHARED_CMAKE_FORMAT SHARED_CLANG_TIDY)
	set_ihta_common_base_dir ()

	if (${SHARED_CLANG_TIDY})
		file (COPY_FILE ${IHTA_CMAKE_COMMON_BASE_DIR}/resources/.clang-tidy ${PROJECT_SOURCE_DIR}/.clang-tidy
			  ONLY_IF_DIFFERENT
		)
	endif ()
	if (${SHARED_CLANG_TIDY})
		file (COPY_FILE ${IHTA_CMAKE_COMMON_BASE_DIR}/resources/.clang-format ${PROJECT_SOURCE_DIR}/.clang-format
			  ONLY_IF_DIFFERENT
		)
	endif ()
	if (${SHARED_CLANG_TIDY})
		file (COPY_FILE ${IHTA_CMAKE_COMMON_BASE_DIR}/../.cmake-format ${PROJECT_SOURCE_DIR}/.cmake-format
			  ONLY_IF_DIFFERENT
		)
	endif ()
endmacro ()
