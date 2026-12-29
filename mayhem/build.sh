#!/usr/bin/env bash
# Builds the sanitized libFuzzer harness (+ standalone reproducer) and catimg itself with normal flags for test.sh.
set -euo pipefail
[ -n "${SOURCE_DATE_EPOCH:-}" ] || unset SOURCE_DATE_EPOCH
: "${SANITIZER_FLAGS=-fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer}"
: "${DEBUG_FLAGS:=-g -gdwarf-3}"
: "${CC:=clang}" ; : "${CXX:=clang++}" ; : "${LIB_FUZZING_ENGINE:=-fsanitize=fuzzer}"
: "${MAYHEM_JOBS:=$(nproc)}"
: "${COVERAGE_FLAGS=}"
export SANITIZER_FLAGS DEBUG_FLAGS CC CXX LIB_FUZZING_ENGINE MAYHEM_JOBS COVERAGE_FLAGS
cd "$SRC"

# lsan off (every ASan binary)
$CXX $SANITIZER_FLAGS $DEBUG_FLAGS -c mayhem/lsan_off.cc -o /tmp/lsan_off.o

# the project (sh_image.c, sh_color.c, sh_utils.c) is compiled into the harness with the sanitizers
$CC $SANITIZER_FLAGS $DEBUG_FLAGS $LIB_FUZZING_ENGINE -Isrc \
    mayhem/fuzz_image.c src/sh_color.c src/sh_utils.c /tmp/lsan_off.o -lm -o /mayhem/fuzz_image
$CC $SANITIZER_FLAGS $DEBUG_FLAGS -Isrc "$STANDALONE_FUZZ_MAIN" \
    mayhem/fuzz_image.c src/sh_color.c src/sh_utils.c /tmp/lsan_off.o -lm -o /mayhem/fuzz_image-standalone

$CC $SANITIZER_FLAGS $DEBUG_FLAGS $LIB_FUZZING_ENGINE -Isrc \
    mayhem/fuzz_file.c src/sh_color.c src/sh_utils.c /tmp/lsan_off.o -lm -o /mayhem/fuzz_file
$CC $SANITIZER_FLAGS $DEBUG_FLAGS -Isrc "$STANDALONE_FUZZ_MAIN" \
    mayhem/fuzz_file.c src/sh_color.c src/sh_utils.c /tmp/lsan_off.o -lm -o /mayhem/fuzz_file-standalone

# test build: the real CLI, normal flags
$CC -O2 -std=c99 -Wno-unused-result $COVERAGE_FLAGS -Isrc src/*.c -lm -o /mayhem/catimg-test
