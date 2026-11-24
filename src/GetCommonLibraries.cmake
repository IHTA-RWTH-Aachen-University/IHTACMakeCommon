include_guard ()

CPMAddPackage (
	NAME GrpSrcByDir
	GITHUB_REPOSITORY TheLartians/GroupSourcesByFolder.cmake
	VERSION 1.0
	PATCHES "${CMAKE_CURRENT_LIST_DIR}/resources/patches/source_group_rel_path.patch"
)

CPMAddPackage (
	NAME PkgProj
	VERSION 1.10.0
	GITHUB_REPOSITORY TheLartians/PackageProject.cmake
	PATCHES "${CMAKE_CURRENT_LIST_DIR}/resources/patches/change_install_dir.patch"
)
