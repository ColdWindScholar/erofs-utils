set(TARGET fuse_static)

set(TARGET_SRC_DIR "${LIB_DIR}/libfuse/lib")

include(check.cmake)
set(LIBFUSE_FUNC_LIST
	"copy_file_range"
	"fork"
	"fstatat"
	"openat"
	"readlinkat"
	"pipe2"
	"splice"
	"vmsplice"
	"posix_fallocate"
	"fdatasync"
	"utimensat"
	"fallocate"
)
check_fun(LIBFUSE_FUNC_LIST)
check_symbol_exists(setxattr "sys/xattr.h" HAVE_SETXATTR)
check_symbol_exists(iconv "iconv.h" HAVE_ICONV)
check_struct_has_member("struct stat" "st_atim" "sys/stat.h" HAVE_STRUCT_STAT_ST_ATIM)
check_struct_has_member("struct stat" "st_atimespec" "sys/stat.h" HAVE_STRUCT_STAT_ST_ATIMESPEC)

file(WRITE "${libfuse_headers}/libfuse_config.h" [=[
#pragma once
#define FUSE_HOTFIX_VERSION 0
#define FUSE_MAJOR_VERSION 3
#define FUSE_MINOR_VERSION 19
#define FUSE_RC_VERSION rc0
#define LIBFUSE_BUILT_WITH_VERSIONED_SYMBOLS 1
]=])
file(WRITE "${libfuse_headers}/fuse_config.h" [=[
#pragma once
#define FUSE_SERVICE_SOCKET_DIR "/run/fuse"
#define FUSE_SERVICE_SOCKET_DIR_RAW /run/fuse
#define FUSE_SERVICE_SOCKET_PERMS 0220
#define FUSE_SYNC_INIT_DEFAULT FUSE_SYNC_INIT_AUTO
#define HAVE_BACKTRACE
#define HAVE_CLOSE_RANGE
#define HAVE_COPY_FILE_RANGE
#undef HAVE_CUSTOM_IO
#define HAVE_ENVIRON_DECL
#define HAVE_FACCESSAT
#define HAVE_FALLOCATE
#define HAVE_FDATASYNC
#define HAVE_FORK
#undef HAVE_FSPACECTL
#define HAVE_FSTATAT
#define HAVE_ICONV
#define HAVE_LINUX_LIMITS_H
#define HAVE_LISTMOUNT
#define HAVE_NEW_MOUNT_API
#define HAVE_OPENAT
#define HAVE_PIPE2
#define HAVE_POSIX_FALLOCATE
#define HAVE_PTHREAD_SETNAME_NP
#define HAVE_READLINKAT
#define HAVE_SERVICEMOUNT
#define HAVE_SETXATTR
#define HAVE_SPLICE
#define HAVE_STATX
#define HAVE_STRUCT_STAT_ST_ATIM
#undef HAVE_STRUCT_STAT_ST_ATIMESPEC
#define HAVE_SYSTEMD
#define HAVE_SYSTEMD_HEADERS
#define HAVE_SYS_XATTR_H
#define HAVE_UTIMENSAT
#define HAVE_VMSPLICE
#define PACKAGE_VERSION "3.19.0-rc0"
#define SYSTEMD_SYSTEM_UNIT_DIR "/usr/lib/systemd/system"
#undef USDT_ENABLED
]=])

set(LIBFUSE_DEFAULTS_CFLAGS
	"-DFUSE_USE_VERSION=316"
	"-D_REENTRANT"
	"-DHAVE_LIBFUSE_PRIVATE_CONFIG_H"
	"-Wall"
	"-Wextra"
	"-Wno-sign-compare"
	"-Wno-incompatible-pointer-types"
	"-Wno-missing-field-initializers"
	"-Wno-unused-result"
	"-Wno-implicit-function-declaration"
	"-Wno-unused-parameter"
	"-Wno-unused-variable"
	"-DHAVE_STRUCT_FUSE_FILE_INFO_CACHE_READDIR"
	"-DHAVE_STRUCT_FUSE_FILE_INFO_KEEP_CACHE"
	CACHE INTERNAL "libfuse_defaults_cflags"
)

set(libfuse_srcs
	"${TARGET_SRC_DIR}/buffer.c"
	"${TARGET_SRC_DIR}/cuse_lowlevel.c"
	"${TARGET_SRC_DIR}/fuse.c"
	"${TARGET_SRC_DIR}/fuse_log.c"
	"${TARGET_SRC_DIR}/fuse_loop.c"
	"${TARGET_SRC_DIR}/fuse_loop_mt.c"
	"${TARGET_SRC_DIR}/fuse_lowlevel.c"
	"${TARGET_SRC_DIR}/fuse_opt.c"
	"${TARGET_SRC_DIR}/fuse_signals.c"
	"${TARGET_SRC_DIR}/helper.c"
	"${TARGET_SRC_DIR}/modules/subdir.c"
	"${TARGET_SRC_DIR}/modules/iconv.c"
	"${TARGET_SRC_DIR}/mount.c"
	"${TARGET_SRC_DIR}/mount_util.c"
	"${TARGET_SRC_DIR}/compat.c"
)

file(GLOB LIBFUSE_CONFIG_HEADER "${CMAKE_CURRENT_SOURCE_DIR}/libfuse/*.h")
file(COPY ${LIBFUSE_CONFIG_HEADER} DESTINATION ${libfuse_headers})

if (CMAKE_SYSTEM_NAME MATCHES "Linux|Darwin")
	list(APPEND LIBFUSE_DEFAULTS_CFLAGS "-DFUSERMOUNT_DIR=\"/bin\"")
elseif (CMAKE_SYSTEM_NAME MATCHES "Android")
	list(APPEND LIBFUSE_DEFAULTS_CFLAGS "-DFUSERMOUNT_DIR=\"/system/bin\"")
endif ()

add_library(${TARGET} STATIC ${libfuse_srcs})

target_include_directories(${TARGET} PRIVATE
	${libfuse_headers}
	${TARGET_SRC_DIR}
)

target_compile_options(${TARGET} PRIVATE ${LIBFUSE_DEFAULTS_CFLAGS})
