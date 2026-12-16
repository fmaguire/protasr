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
print "\n- NexusToTree_MA.pl -";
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
$newfileX = sprintf ("%s.tre", $file);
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
my $tree = "";

open(FROM,$file);
while (<FROM>) 
	{
	$counterLines++;
	
	if ($_ =~ /^BEGIN TREES;/)
		{
		$LineStartRead = $counterLines + 1;
	#	print "\n Reading Begin trees: $counterLines $LineStartRead";	
		}
		
	if ($counterLines == $LineStartRead && $LineStartRead > 3) # read
		{
	#	print "\n Reading tree $counterLines";	
			
		my $EstimatedSequence = $_;	
		$EstimatedSequence =~ s/\n//g; # remove the end of line
		my $No = "";
		($No, $tree) = split(/ = /, $EstimatedSequence);
		
		$tree =~ s/\s//g; # remove blank site
		$tree =~ s/\s//g; # remove blank site
		
		print FILE_OUTPUT "$tree";			
		}				
		
	}

close (FROM);
close (FILE_OUTPUT);


##############################################
#print "\n\nDone!\n\n";

exit;

#### END ####




















