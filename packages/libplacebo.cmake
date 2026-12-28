get_property(src_glad TARGET glad PROPERTY _EP_SOURCE_DIR)
get_property(src_fast_float TARGET fast_float PROPERTY _EP_SOURCE_DIR)
set(PLACEBO_3RDPARTY ${CMAKE_CURRENT_BINARY_DIR}/libplacebo-prefix/src/link_3rdparty.sh)
file(WRITE ${PLACEBO_3RDPARTY}
"#!/bin/bash
set -e
src_dir=\"$1\"
for pair in \"glad:${src_glad}\" \"fast_float:${src_fast_float}\"; do
    name=\"\${pair%%:*}\"
    src=\"\${pair#*:}\"
    dst=\"$src_dir/3rdparty/$name\"
    rm -rf \"$dst\"
    if [ -d \"$src/.git\" ] && [ -z \"$(ls -A \"$src\" 2>/dev/null | grep -v '^\\.git$')\" ]; then
        git -C \"$src\" checkout -- .
    fi
    cp -a \"$src\" \"$dst\"
done
")
file(CHMOD ${PLACEBO_3RDPARTY}
    PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)

ExternalProject_Add(libplacebo
    DEPENDS
        vulkan
        shaderc
        spirv-cross
        lcms2
        glad
        fast_float
        xxhash
    GIT_REPOSITORY https://github.com/haasn/libplacebo.git
    SOURCE_DIR ${SOURCE_LOCATION}
    GIT_CLONE_FLAGS "--filter=tree:0"
    GIT_SUBMODULES ""
    UPDATE_COMMAND ""
    CONFIGURE_COMMAND ""
    COMMAND ${PLACEBO_3RDPARTY} <SOURCE_DIR>
    COMMAND ${EXEC} CONF=1 meson setup <BINARY_DIR> <SOURCE_DIR>
        --prefix=${MINGW_INSTALL_PREFIX}
        --libdir=${MINGW_INSTALL_PREFIX}/lib
        --cross-file=${MESON_CROSS}
        --default-library=static
        -Dd3d11=enabled
        -Ddebug=true
        -Db_ndebug=true
        -Doptimization=2
        -Dc_args='-march=x86-64 -mtune=generic -mstackrealign'
        -Dcpp_args='-march=x86-64 -mtune=generic -mstackrealign'
        -Dvulkan-registry='${MINGW_INSTALL_PREFIX}/share/vulkan/registry/vk.xml'
        -Ddemos=false
    BUILD_COMMAND ${PLACEBO_3RDPARTY} <SOURCE_DIR>
    COMMAND ${EXEC} ninja -C <BINARY_DIR>
    INSTALL_COMMAND ${EXEC} ninja -C <BINARY_DIR> install
    LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
)

force_rebuild_git(libplacebo)
force_meson_configure(libplacebo)
cleanup(libplacebo install)
