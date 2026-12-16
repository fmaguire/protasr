### GenerateGlobalMatrices.pl, vs 2.0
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
print ">>> Generating mean global matrix for PAML ..";


##############################################
##############################################
# Loading input file with matrices from Prot_evol
unless (open(FROM,"MyModel_1.dat"))
	{
	print STDERR "Cannot open MyModel_1.dat\n\n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
#print "\n> File uploaded: MyModel_1.dat";


# output file
my $createdFile = "GlobalSimpleMatrixFileFromProt_Evol.txt";
open (FILE_OUTPUT,'>',$createdFile);
print "\n> File created: GlobalSimpleMatrixFileFromProt_Evol.txt";

my $counter = 0;
while (<FROM>) # for each line
	{
	$counter++;	
	
	if ($counter < 20)
		{
		print FILE_OUTPUT $_;
		}
	}
close (FROM);

print FILE_OUTPUT "\n";


##############################################
##############################################

unless (open(FROM,"GlobalWeightedMatrixFileFromProt_Evol.txt"))
	{
	print STDERR "Cannot open GlobalWeightedMatrixFileFromProt_Evol.txt\n\n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
print "\n> File uploaded: GlobalWeightedMatrixFileFromProt_Evol.txt";	

$counter = 0;
while (<FROM>) # for each line
	{
	$counter++;	
	
	if ($counter > 20)
		{
		print FILE_OUTPUT $_;
		}
	}
close (FROM);


close (FILE_OUTPUT);

#print "\nDone! \n";



exit;

