#!/usr/bin/env bash
# Opens every fixture in a media directory with rvls. Each fixture fails on a
# stock OpenRV build because its codec is disabled or blocked, so a build with
# the codecs enabled has to report real dimensions and no ERROR line for all of
# them. rvls goes through the same mio_ffmpeg plugin as rv/rvio but needs no GL
# context, which keeps the check identical on macOS, Linux containers and Windows.
#
# usage: smoke-test-codecs.sh <path to rvls> <media directory>
set -euo pipefail

rvls=$1
media=$2
status=0

for clip in "$media"/*; do
  name=$(basename "$clip")
  out=$("$rvls" -l "$clip" 2>&1 || true)
  if grep -q '^ERROR' <<<"$out" || ! grep -Eq '^ +[1-9][0-9]* x [1-9][0-9]* ' <<<"$out"; then
    echo "FAIL $name"
    echo "$out"
    status=1
  else
    echo "ok   $name"
  fi
done

exit $status
