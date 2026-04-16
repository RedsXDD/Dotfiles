#!/usr/bin/sh

rmpcmng peek

LRCLIB_INSTANCE="https://lrclib.net"
if [ "${HAS_LRC}" != "false" ]; then return; fi

mkdir -p "$(dirname "${LRC_FILE}")"
rmpc remote --pid "${PID}" status --level info "Downloading lyrics for ${ARTIST} - ${TITLE} ..."
LYRICS="$(curl -X GET -sG \
        -H "Lrclib-Client: rmpc-${VERSION}" \
        --data-urlencode "artist_name=${ARTIST}" \
        --data-urlencode "track_name=${TITLE}" \
        --data-urlencode "album_name=${ALBUM}" \
        "${LRCLIB_INSTANCE}/api/get" | jq -r '.syncedLyrics')"

if [ -z "${LYRICS}" ]; then
        rmpc remote --pid "${PID}" status --level error "Failed to download lyrics for ${ARTIST} - ${TITLE}"
        exit
fi

if [ "${LYRICS}" = "null" ]; then
        rmpc remote --pid "${PID}" status --level warn "Lyrics for ${ARTIST} - ${TITLE} not found"
        exit
fi

echo "[ar:${ARTIST}]" >"${LRC_FILE}"
{
        echo "[al:${ALBUM}]"
        echo "[ti:${TITLE}]"
} >>"${LRC_FILE}"
echo "${LYRICS}" | sed -E '/^\[(ar|al|ti):/d' >>"${LRC_FILE}"

rmpc remote --pid "${PID}" indexlrc --path "${LRC_FILE}"
rmpc remote --pid "${PID}" status --level info "Downloaded lyrics for ${ARTIST} - ${TITLE}"
