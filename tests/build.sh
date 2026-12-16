#!/bin/sh
# Build ProtASR and check that the two executables it needs were produced for
# this machine. Run from anywhere; paths are resolved from this script.
#
#   sh tests/build.sh
set -eu

repo=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo/src"

echo "== make all"
make all

status=0
for prog in Prot_evol codeml; do
	if [ ! -x "./$prog" ]; then
		echo "FAIL: src/$prog was not built, or is not executable"
		status=1
		continue
	fi
	# Check the binary runs on this machine. Both programs exit non-zero when
	# given no usable input, which is fine; exit status 126 is the one that
	# matters, because the shell reports it when the kernel refuses the file.
	# That is what a committed binary for another platform looks like: make
	# leaves a target alone when it is newer than its sources, so such a file
	# survives the build and then fails confusingly at run time.
	# Run it in a directory of its own: codeml writes scratch files (rst, rst1,
	# rub) wherever it starts, even when it gives up. Stdin is closed because
	# it asks for a file name when it cannot read the control file, which
	# would otherwise wait for input and hang.
	probe=$(mktemp -d "${TMPDIR:-/tmp}/protasr-probe.XXXXXX")
	rc=0
	( cd "$probe" && "$repo/src/$prog" -file /dev/null ) </dev/null >/dev/null 2>&1 || rc=$?
	rm -rf "$probe"
	if [ "$rc" -eq 126 ]; then
		echo "FAIL: src/$prog cannot be executed on this machine"
		echo "      ($(file -b "$prog" 2>/dev/null || echo 'unknown file type'))"
		status=1
		continue
	fi
	printf 'ok: src/%s builds and runs (%s)\n' "$prog" \
		"$(file -b "$prog" 2>/dev/null | cut -d, -f1 || echo executable)"
done

exit $status
