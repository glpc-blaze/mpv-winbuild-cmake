get_property(src_graphengine TARGET graphengine PROPERTY _EP_SOURCE_DIR)
set(GRAPHENGINE_LINK ${CMAKE_CURRENT_BINARY_DIR}/libzimg-prefix/src/link_graphengine.sh)
file(WRITE ${GRAPHENGINE_LINK}
"#!/bin/bash
set -e
src=\"${src_graphengine}\"
dst=\"$1/graphengine\"
rm -rf \"$dst\"
if [ ! -f \"$src/graphengine/cpuinfo.cpp\" ]; then
    if [ -d \"$src/.git\" ]; then
        git -C \"$src\" checkout -- .
    elif [ ! -e \"$src\" ]; then
        git clone --depth=1 https://github.com/sekrit-twc/graphengine.git \"$src\"
    fi
fi
test -f \"$src/graphengine/cpuinfo.cpp\"
cp -a \"$src\" \"$dst\"
")
file(CHMOD ${GRAPHENGINE_LINK}
    PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)

ExternalProject_Add(libzimg
    DEPENDS
        graphengine
    GIT_REPOSITORY https://github.com/sekrit-twc/zimg.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--filter=tree:0"
    GIT_SUBMODULES ""
    PATCH_COMMAND ${EXEC} sed -i "s/Windows.h/windows.h/g" src/zimg/common/arm/cpuinfo_arm.cpp
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND ""
    COMMAND ${GRAPHENGINE_LINK} <SOURCE_DIR>
    COMMAND ${EXEC} <SOURCE_DIR>/autogen.sh && CONF=1 <SOURCE_DIR>/configure
        --host=${TARGET_ARCH}
        --prefix=${MINGW_INSTALL_PREFIX}
        --disable-shared
    BUILD_COMMAND ${GRAPHENGINE_LINK} <SOURCE_DIR>
    COMMAND ${MAKE}
    INSTALL_COMMAND ${MAKE} install
            COMMAND bash -c "git -C ${src_graphengine} clean -dfx"
    BUILD_IN_SOURCE 1
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(libzimg)
cleanup(libzimg install)
