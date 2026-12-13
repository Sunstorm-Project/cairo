PKG_CODE="SSTcairo"
VERSION="1.18.4"
URL="https://cairographics.org/releases/cairo-${VERSION}.tar.xz"
SHA256="445ed8208a6e4823de1226a74ca319d3600e83f6369f99b14265006599c32ccb"

build_cairo() {
    banner "Building: cairo ${VERSION}"
    local staging_destination="${STAGING}/cairo"
    local source_directory="${WORK}/cairo-${VERSION}"
    rm -rf "$staging_destination" "${source_directory}"

    ensure_deps cairo

    download "${URL}" "${SOURCES}/cairo-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/cairo-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/cairo-${VERSION}.tar.xz"

    # cairo 1.18+ is meson-only. Option translation:
    #   --enable-xlib         → -Dxlib=enabled
    #   --enable-ft           → -Dfreetype=enabled
    #   --enable-fc           → -Dfontconfig=enabled
    #   --enable-png          → -Dpng=enabled
    #   --enable-gobject      → -Dglib=enabled (glib provides GObject)
    #   --disable-xcb         → -Dxcb=disabled
    #   --disable-quartz      → -Dquartz=disabled
    #   --disable-gtk-doc     → -Dgtk_doc=false
    #   --disable-gl/egl/glx/qt/win32 → not present in meson (already off)
    #
    # cairo 1.18 requires glib >= 2.14 (glib 2.56.4 pin satisfies).
    # Tests disabled because they require running target binaries.
    # -Dxlib=enabled now that libxrender is a build-time dep (Wave 13c)
    # and the Solaris 7 X server gains the Render extension via the
    # xsun-render package. Required by pangoxft → wxWidgets unicode.
    std_meson_build cairo "${source_directory}" "$staging_destination" \
        -Dxlib=enabled \
        -Dfreetype=enabled \
        -Dfontconfig=enabled \
        -Dpng=enabled \
        -Dglib=enabled \
        -Dzlib=enabled \
        -Dxcb=disabled \
        -Dquartz=disabled \
        -Ddwrite=disabled \
        -Dtests=disabled \
        -Dgtk_doc=false

    # Stage for downstream (pango, librsvg need cairo)
    cp -rP "${staging_destination}${PREFIX}/lib"/libcairo*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/cairo*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/cairo"
}
