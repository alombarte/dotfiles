#!/bin/bash
VIDEO=$1
re='^(.*).mp4$'

if ! [[ $VIDEO =~ $re ]] ; then
   echo "Pass an .mp4 file as an argument" >&2; exit 1
fi

AUDIO=$(echo $VIDEO | sed 's/.mp4$/.mp3/g')
ffmpeg -i "$VIDEO" -vn \
       -acodec libmp3lame -ac 2 -ab 160k -ar 48000 \
        "$AUDIO"
