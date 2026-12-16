### MatricesFile_FromProtEvol_to_PAML.pl, vs 2.0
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
# Loading input file with matrices from Prot_evol
my $file = $ARGV[0];
unless (open(FROM,$file))
	{
	print STDERR "Cannot open file \"$file\"\n\n";
	exit;
	}
print "\n> Matrices file uploaded: $file \n";	



##############################################
##############################################
# Reading Settings from input file



print "> Reading ... ";
my $TotalNumberLines=0;
my $firstLine = "";
while (<FROM>) # for each line
	{
	$TotalNumberLines++;
	
	if ($TotalNumberLines == 1)
		{
		$firstLine = $_;
		}
	}
close (FROM);
print "Ok!\n";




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
	
	if ($counter == 1)
		{
		;
		}
	else
		{
		print FILE_2 $_;	
		}
		
	if ($counter == $TotalNumberLines)
		{
		print FILE_2 $firstLine;	
		}

	}	
	
close (FROM);
close (FILE_2);

system ("mv Tempfile.txt $file");

#print "\nDone! \n";

exit;

