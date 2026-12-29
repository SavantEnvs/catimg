#!/usr/bin/env bash
# Regenerates mayhem/golden/* from the CLI built by build.sh (run by hand when output legitimately changes).
set -euo pipefail
cd "$(dirname "$0")/.."
for f in mewtwo-front.png mewtwo-back.png google.ico; do
  timeout 20 ${CATIMG:-/mayhem/catimg-test} -w 16 -r 2 test-images/$f > mayhem/golden/$f.w16.txt
done
timeout 20 ${CATIMG:-/mayhem/catimg-test} -w 16 -r 1 -t test-images/mewtwo-front.png > mayhem/golden/mewtwo-front.png.w16.r1.t.txt
timeout 20 ${CATIMG:-/mayhem/catimg-test} -w 16 -r 2 -c test-images/google.ico > mayhem/golden/google.ico.w16.c.txt
timeout 60 ${CATIMG:-/mayhem/catimg-test} -w 16 -r 2 -l 1 test-images/catchem.gif > mayhem/golden/catchem.gif.w16.txt
