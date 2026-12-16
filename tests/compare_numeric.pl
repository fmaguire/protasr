#!/usr/bin/perl
# Compare two files that contain numbers, allowing the last digits to differ.
#
#   perl compare_numeric.pl reference candidate
#   perl compare_numeric.pl --atol=1e-3 --rtol=1e-6 reference candidate
#
# Everything that is not a number has to match exactly: the files must have the
# same lines in the same order, with the same labels, and a number must stay a
# number. Two numbers count as equal when
#
#     |candidate - reference| <= atol + rtol * |reference|
#
# Likelihoods are sums of many floating-point operations, and a compiler is free
# to contract or reorder those, so the same source gives results that differ in
# the last digits from one platform or compiler to the next. Those differences
# are around 1e-6 and meaningless here. A real change to the models or to the
# pipeline moves a likelihood by far more than the tolerance below.
#
# This is Perl rather than awk because ProtASR already requires Perl to run at
# all, and because awk comes in several implementations that differ in their
# details, while Perl behaves the same everywhere.

use strict;
use warnings;

my $atol = 1e-4;
my $rtol = 1e-7;
my $max_report = 20;

my @files;
for my $arg (@ARGV)
	{
	if    ($arg =~ /^--atol=(.+)$/) { $atol = $1 + 0; }
	elsif ($arg =~ /^--rtol=(.+)$/) { $rtol = $1 + 0; }
	elsif ($arg =~ /^--/)           { die "unknown option: $arg\n"; }
	else                            { push(@files, $arg); }
	}
die "usage: perl compare_numeric.pl [--atol=X] [--rtol=X] reference candidate\n"
	unless (@files == 2);

my ($reference, $candidate) = @files;
my @ref = read_lines($reference);
my @cand = read_lines($candidate);

my $reported = 0;
my $status = 0;

# Split a token into its leading number and whatever follows, so that
# "-2528.868934." is -2528.868934 then ".", and "95%CI:" is 95 then "%CI:".
# Returns an empty number when the token does not start with one.
sub split_number
	{
	my ($token) = @_;
	if ($token =~ /^([-+]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][-+]?[0-9]+)?)(.*)$/)
		{
		return ($1, $2);
		}
	return ("", $token);
	}

sub read_lines
	{
	my ($path) = @_;
	open(my $fh, "<", $path) or die "cannot open $path: $!\n";
	my @lines = <$fh>;
	close($fh);
	chomp(@lines);
	return @lines;
	}

sub report
	{
	my ($message) = @_;
	if ($reported < $max_report)   { print "$message\n"; }
	elsif ($reported == $max_report) { print "  (further differences not shown)\n"; }
	$reported++;
	$status = 1;
	}

for my $i (0 .. $#cand)
	{
	if ($i > $#ref)
		{
		report("line " . ($i + 1) . ": candidate has an extra line: $cand[$i]");
		next;
		}
	next if ($cand[$i] eq $ref[$i]);

	my @a = split(/[ \t]+/, $ref[$i]);
	my @b = split(/[ \t]+/, $cand[$i]);
	if (@a != @b)
		{
		report("line " . ($i + 1) . ": different number of fields\n"
			. "  reference: $ref[$i]\n  candidate: $cand[$i]");
		next;
		}
	for my $j (0 .. $#a)
		{
		next if ($a[$j] eq $b[$j]);
		my ($na, $ta) = split_number($a[$j]);
		my ($nb, $tb) = split_number($b[$j]);
		if (($na eq "") || ($nb eq "") || ($ta ne $tb))
			{
			report("line " . ($i + 1) . " field " . ($j + 1)
				. ": \"$a[$j]\" became \"$b[$j]\"");
			next;
			}
		my $tolerance = $atol + $rtol * abs($na + 0);
		my $difference = abs(($nb + 0) - ($na + 0));
		if ($difference > $tolerance)
			{
			report("line " . ($i + 1) . " field " . ($j + 1)
				. ": $na became $nb (differs by $difference,"
				. " tolerance $tolerance)");
			}
		}
	}

if (@cand < @ref)
	{
	report("candidate stops at line " . scalar(@cand)
		. "; the reference has " . scalar(@ref) . " lines");
	}

exit($status);
