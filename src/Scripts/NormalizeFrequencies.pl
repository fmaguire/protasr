### NormalizeFrequencies.pl, vs 2.0
### Miguel Arenas
### Centre for Molecular Biology "Severo Ochoa" - CSIC
### Madrid
### 2014
###


use strict;
#use warnings;
use File::Copy;
use File::Basename;
use Cwd;
use Config;
use FindBin;

##############################################
##############################################
##############################################
# Loading input file
my $file = $ARGV[0];
unless (open(FROM,$file))
	{
	print STDERR "Cannot open file \"$file\"\n\n";
	exit;
	}
print "\nMatrices file uploaded: $file \n";



##############################################
##############################################
# Reading freqs from input file

print "Reading frequencies ... \n";
my $TotalNumberLines=0;
my $firstLine = "";
while (<FROM>) # for each line
	{
	$TotalNumberLines++;
	
	if ($TotalNumberLines == 21)
		{
		$firstLine = $_;
		}
	}
close (FROM);


##############################################
##############################################
# Normalizing freqs
print "Normalizing frequencies ... \n";
my @partsXM = split(/\s+/, $firstLine);
my $freq1 = $partsXM[0];
my $freq2 = $partsXM[1];
my $freq3 = $partsXM[2];
my $freq4 = $partsXM[3];
my $freq5 = $partsXM[4];
my $freq6 = $partsXM[5];
my $freq7 = $partsXM[6];
my $freq8 = $partsXM[7];
my $freq9 = $partsXM[8];
my $freq10 = $partsXM[9];
my $freq11 = $partsXM[10];
my $freq12 = $partsXM[11];
my $freq13 = $partsXM[12];
my $freq14 = $partsXM[13];
my $freq15 = $partsXM[14];
my $freq16 = $partsXM[15];
my $freq17 = $partsXM[16];
my $freq18 = $partsXM[17];
my $freq19 = $partsXM[18];
my $freq20 = $partsXM[19];

my $cumfreqs = 0;
$cumfreqs = $freq1 + $freq2 + $freq3 + $freq4 + $freq5 + $freq6 + $freq7 + $freq8 + $freq9 + $freq10 + $freq11 + $freq12 + $freq13 + $freq14 + $freq15 + $freq16 + $freq17 + $freq18 + $freq19 + $freq20;

my $Nfreq1 = $freq1 / $cumfreqs;
my $Nfreq2 = $freq2 / $cumfreqs;
my $Nfreq3 = $freq3 / $cumfreqs;
my $Nfreq4 = $freq4 / $cumfreqs;
my $Nfreq5 = $freq5 / $cumfreqs;
my $Nfreq6 = $freq6 / $cumfreqs;
my $Nfreq7 = $freq7 / $cumfreqs;
my $Nfreq8 = $freq8 / $cumfreqs;
my $Nfreq9 = $freq9 / $cumfreqs;
my $Nfreq10 = $freq10 / $cumfreqs;
my $Nfreq11 = $freq11 / $cumfreqs;
my $Nfreq12 = $freq12 / $cumfreqs;
my $Nfreq13 = $freq13 / $cumfreqs;
my $Nfreq14 = $freq14 / $cumfreqs;
my $Nfreq15 = $freq15 / $cumfreqs;
my $Nfreq16 = $freq16 / $cumfreqs;
my $Nfreq17 = $freq17 / $cumfreqs;
my $Nfreq18 = $freq18 / $cumfreqs;
my $Nfreq19 = $freq19 / $cumfreqs;
my $Nfreq20 = $freq20 / $cumfreqs;

#$Nfreq1 = sprintf("%.11f", $Nfreq1);


##############################################
##############################################
# Saving freqs
print "Saving frequencies ... \n";

unless (open(FROM,$file))
	{
	print STDERR "Cannot open file \"$file\"\n\n";
	exit;
	}
	
# Tempfile.txt
my $createdFile = "Tempfile.txt";
open (FILE_2,'>',$createdFile);

my $counter = 0;	
while (<FROM>) # for each line
	{
	$counter++;
	
	if ($counter == 21)
		{
		print FILE_2 "$Nfreq1 $Nfreq2 $Nfreq3 $Nfreq4 $Nfreq5 $Nfreq6 $Nfreq7 $Nfreq8 $Nfreq9 $Nfreq10 $Nfreq11 $Nfreq12 $Nfreq13 $Nfreq14 $Nfreq15 $Nfreq16 $Nfreq17 $Nfreq18 $Nfreq19 $Nfreq20\n";
		}
	else
		{
		print FILE_2 $_;	
		}
	}	
	
close (FROM);
close (FILE_2);

system ("mv Tempfile.txt $file");

#print "Done! \n";

exit;

