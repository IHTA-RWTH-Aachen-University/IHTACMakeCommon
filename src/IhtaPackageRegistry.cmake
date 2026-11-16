include_guard (GLOBAL)

include ("${CMAKE_CURRENT_LIST_DIR}/IhtaGetPackage.cmake")

# Source revisions are maintained here. Registration does not fetch packages.
# Keep consumer-specific options and target setup at their existing call sites.
ihta_register_package (
	NAME eigen
	GIT_REPOSITORY https://gitlab.com/libeigen/eigen
	GIT_TAG 3.4.0
)

ihta_register_package (
	NAME gRPC
	VERSION 1.49.0
	GITHUB_REPOSITORY grpc/grpc
)

ihta_register_package (
	NAME catch2
	GITHUB_REPOSITORY catchorg/Catch2
	VERSION 3.1.0
)

ihta_register_package (
	NAME Format.cmake
	VERSION 1.7.2
	GITHUB_REPOSITORY TheLartians/Format.cmake
)
