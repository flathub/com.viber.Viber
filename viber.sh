#!/bin/sh
export QTWEBENGINE_DISABLE_SANDBOX=1
export TMPDIR="${XDG_CACHE_HOME}"
export FONTCONFIG_FILE=/app/etc/fonts/viber-fonts.conf



# the runtime's nvidia-vaapi-driver aborts in vaSyncSurface: decode video with CUDA, or in software if it's unavailable.
# FFmpeg opens the first render node, so hybrid laptops with another GPU there keep VA-API
render_driver=$(readlink -f /sys/class/drm/renderD128/device/driver 2>/dev/null)
if [ "${render_driver##*/}" = nvidia ] && [ -z "${QT_FFMPEG_DECODING_HW_DEVICE_TYPES+x}" ] && [ -z "${LIBVA_DRIVER_NAME:-}" ]; then
    export QT_FFMPEG_DECODING_HW_DEVICE_TYPES=cuda
fi
# a stale WAYLAND_DISPLAY makes Qt abort, use X11 then
if [ -n "${WAYLAND_DISPLAY:-}" ] && [ -z "${QT_QPA_PLATFORM:-}" ]; then
    case "$WAYLAND_DISPLAY" in /*) wl="$WAYLAND_DISPLAY" ;; *) wl="${XDG_RUNTIME_DIR}/${WAYLAND_DISPLAY}" ;; esac
    [ -S "$wl" ] || export QT_QPA_PLATFORM=xcb
fi


exec /app/extra/viber/Viber "$@"
