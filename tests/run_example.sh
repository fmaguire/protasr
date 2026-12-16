#!/bin/sh
# Run one of the bundled examples in a scratch directory and compare the result
# with the reference output committed under examples/. Requires that
# tests/build.sh has already been run.
#
#   sh tests/run_example.sh Rubredoxins
#   sh tests/run_example.sh            # lists the available examples
#
# The comparison covers the two files that carry the result of a run:
#   RESULTS/InferredAncestralProteins.txt  the ancestral sequences, compared
#                                          exactly: the tree and the sequences
#                                          hold no floating-point numbers
#   RESULTS/LocalResultsLikelihood.txt     the per-site and total likelihoods,
#                                          compared with a small tolerance (see
#                                          compare_numeric.pl)
# The rest of RESULTS is intermediate output from Prot_evol and codeml, some of
# which records timings and paths, so it is not compared.
set -eu

repo=$(cd "$(dirname "$0")/.." && pwd)

if [ $# -lt 1 ]; then
	echo "usage: sh tests/run_example.sh <example>"
	echo "available:"
	for d in "$repo"/examples/*_input; do
		printf '  %s\n' "$(basename "$d" _input)"
	done
	exit 2
fi

example=$1
input="$repo/examples/${example}_input"
reference="$repo/examples/${example}_output/RESULTS"

for d in "$input" "$reference"; do
	if [ ! -d "$d" ]; then
		echo "FAIL: no such directory: $d"
		exit 2
	fi
done
if [ ! -x "$repo/src/Prot_evol" ] || [ ! -x "$repo/src/codeml" ]; then
	echo "FAIL: ProtASR is not built; run tests/build.sh first"
	exit 2
fi

# ProtASR runs in a directory holding both the program and the input files, and
# it writes into that directory, so give it one of its own.
work=$(mktemp -d "${TMPDIR:-/tmp}/protasr-${example}.XXXXXX")
trap 'rm -rf "$work"' EXIT INT TERM

cp -R "$repo"/src/. "$work"/
cp "$input"/* "$work"/
chmod u+x "$work"/Prot_evol "$work"/codeml

echo "== running $example in $work"
# ProtASR prompts on STDIN when it stops with an error, so close it.
if ( cd "$work" && perl ProtASR_main.pl Settings.txt </dev/null >run.log 2>&1 ); then
	:
else
	echo "FAIL: $example exited $?"
	echo "---- last 30 lines of run.log ----"
	tail -30 "$work/run.log"
	exit 1
fi

status=0

compare_exactly() {
	if cmp -s "$work/RESULTS/$1" "$reference/$1"; then
		printf 'ok: %s RESULTS/%s matches the reference output\n' "$example" "$1"
	else
		echo "FAIL: $example RESULTS/$1 differs from the reference output"
		echo "---- first 20 differing lines ----"
		diff "$reference/$1" "$work/RESULTS/$1" | head -20 || true
		status=1
	fi
}

compare_numerically() {
	if perl "$repo/tests/compare_numeric.pl" "$reference/$1" "$work/RESULTS/$1"; then
		printf 'ok: %s RESULTS/%s matches the reference output\n' "$example" "$1"
	else
		echo "FAIL: $example RESULTS/$1 differs from the reference output"
		status=1
	fi
}

for f in InferredAncestralProteins.txt LocalResultsLikelihood.txt; do
	if [ ! -f "$work/RESULTS/$f" ]; then
		echo "FAIL: $example produced no RESULTS/$f"
		status=1
	fi
done
[ "$status" -eq 0 ] || exit 1

compare_exactly InferredAncestralProteins.txt
compare_numerically LocalResultsLikelihood.txt

exit $status
