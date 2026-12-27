set(flag
"CFLAGS='-UHAVE_READLINE' LIBREADLINE=''
CC=${TARGET_ARCH}-gcc
AR=${TARGET_ARCH}-ar
RANLIB=${TARGET_ARCH}-ranlib
OUT=<BINARY_DIR>
prefix=${MINGW_INSTALL_PREFIX}
host=mingw")

ExternalProject_Add(mujs
    GIT_REPOSITORY https://github.com/ArtifexSoftware/mujs.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--filter=tree:0"
    PATCH_COMMAND ${EXEC} git am --3way ${CMAKE_CURRENT_SOURCE_DIR}/mujs-*.patch
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND ""
    BUILD_COMMAND ${MAKE} -C <SOURCE_DIR> ${flag}
    INSTALL_COMMAND ${MAKE} -C <SOURCE_DIR> ${flag} install
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

ExternalProject_Add_Step(mujs delete-dir
    DEPENDEES install
    COMMAND ${CMAKE_COMMAND} -E rm -rf <SOURCE_DIR>/build
    COMMENT "Delete build dir"
)

ExternalProject_Get_Property(mujs SOURCE_DIR)
if(EXISTS "${SOURCE_DIR}/.git")
    execute_process(
        COMMAND git -C "${SOURCE_DIR}" remote get-url origin
        OUTPUT_VARIABLE _mujs_origin
        OUTPUT_STRIP_TRAILING_WHITESPACE
        ERROR_QUIET
    )
    if(_mujs_origin MATCHES "codeberg\\.org" OR _mujs_origin MATCHES "github\\.com/ccxvii/mujs")
        execute_process(
            COMMAND git -C "${SOURCE_DIR}" remote set-url origin "https://github.com/ArtifexSoftware/mujs.git"
        )
    endif()
endif()

force_rebuild_git(mujs)
cleanup(mujs delete-dir)
