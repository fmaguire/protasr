### NexusToFasta_MA.pl
### Programmer: Miguel Arenas Busto. 2013-2014.
###
###


use strict;
use File::Copy;
use warnings;
use Cwd;

##############################################
##############################################
# Credits
#print "\n**************************************************************";
print "\n- NexusToFasta_MA.pl -";
#print "\nMiguel Arenas. 2013-2014. \n";
#print "**************************************************************\n";

##############################################
##############################################
# Define main variables
my $TotalNumberLines = 0;
my $counterLines = 0;
my $detectedLine_number_replicates = 0;

##############################################
##############################################
# Find the directory
# Directory
my $dir = getcwd;
print "> Directory detected: $dir \n";

##############################################
##############################################
# Loading input file, "something.phy": perl PhylipToFasta_MA.pl something.phy
my $file = $ARGV[0];
unless (open(FROM,$file))
	{
	print "\nERROR!. There is not a file with name: \"$file\" in this directory \n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
print "> Input file uploaded: $file \n";	


my $newfileX = $file;		
$newfileX = sprintf ("%s.fas", $file);
open (FILE_OUTPUT, ">$newfileX");
			

##############################################
##############################################
# Reading input file from user and choose a simulator
print "> Reading input file \"$file\" ... \n";
while (<FROM>) # for each line
	{
	$TotalNumberLines++;
	}
close (FROM);

my $ThisLineBegindata = 0;
my $LineStartRead = 0;

my $ThisLineIsNo = 0;
my $ThisLineIsYes = 0;
my $ActiveNo = 1;

my $NumberSeqs = 0;

open(FROM,$file);
while (<FROM>) 
	{
	$counterLines++;
	
	if ($_ =~ /^Begin data;/)
		{
		$ThisLineBegindata = $counterLines;
		$LineStartRead = $ThisLineBegindata + 4;
	#	print "\n Reading Begin data: $counterLines $LineStartRead";	
		}
		
	if ($counterLines >= $LineStartRead && $LineStartRead != 0 && $_ !~ /;/) # read
		{
	#	print "\n Reading sequence $counterLines";	
			
		my $EstimatedSequence = $_;	
		$EstimatedSequence =~ s/\n//g; # remove the end of line
		my @partsX2 = split(/\s+/, $EstimatedSequence);
		my $TaxaName = "";
		my $sequence = "";
		$TaxaName = $partsX2[0];
		$sequence = $partsX2[1];
		$TaxaName =~ s/\s//g; # remove blank site
		$sequence =~ s/\s//g; # remove blank site
		
		print FILE_OUTPUT ">$TaxaName\n";
		print FILE_OUTPUT "$sequence\n";	
		$NumberSeqs++;		
		}
	
	
	if ($_ =~ /;/ && $counterLines >= $LineStartRead && $LineStartRead > 0)
		{
	#	print "\n Reading line End: $counterLines";	
		$LineStartRead = 0;
		}
				
		
	}

close (FROM);
close (FILE_OUTPUT);

if ($NumberSeqs < 2)
	{
	print "\nERROR converting nex to fas (NexusToFasta_MA.pl), less than 2 sequences were detected!\n";
	print "\nThe alignment requires at least 2 sequences. If the .nex includes more than 2 sequences please check that such a file is in Unix/Linux format\n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}



##############################################
#print "\n\nDone!\n\n";

exit;

#### END ####




















