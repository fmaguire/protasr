### NexusToNexus_localAln.pl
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
print "\n- NexusToNexus_localAln.pl -\n";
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

my $NumberSites = 0;
my $NumberSeqs = 0;

open(FROM,$file);
while (<FROM>) 
	{
	$counterLines++;
		
	if ($_ =~ /^Begin data;/)
		{
		$ThisLineBegindata = $counterLines;
		$LineStartRead = $ThisLineBegindata + 4;
		#print "\n Reading Begin data: $counterLines $LineStartRead";	
		}
		
	if ($_ =~ /^Dimensions /)
		{
		#Dimensions ntax=7 nchar=141;
		my $herethisline = $_;
		$herethisline =~ s/\n//g; # remove the end of line
		my @partsXM = split(/\s+/, $herethisline);
		my $tax = $partsXM[1];
		my $sites = $partsXM[2];
		#print "\n tax: $tax; sites: $sites";
		my $num4 = -1;
		my $num5 = -1;
		($num4, $num5) = split(/=/, $tax);
		$NumberSeqs = $num5;
		my $num6 = -1;
		my $num7 = -1;
		($num6, $num7) = split(/=/, $sites);
		$num7 =~ s/;//g; #remove word
		$NumberSites = $num7;
		#print FILE_OUTPUT "$NumberSeqs $NumberSites\n";		
		print "\nNumberSites: $NumberSites, NumberSeqs: $NumberSeqs";	
		}
	
		
	if ($counterLines >= $LineStartRead && $LineStartRead != 0 && $_ !~ /;/) # read
		{
		#print "\n Reading sequence $counterLines";	
			
		my $EstimatedSequence = $_;	
		$EstimatedSequence =~ s/\n//g; # remove the end of line
		my @partsX2 = split(/\s+/, $EstimatedSequence);
		my $TaxaName = "";
		my $sequence = "";
		$TaxaName = $partsX2[0];
		$sequence = $partsX2[1];
		$TaxaName =~ s/\s//g; # remove blank site
		$sequence =~ s/\s//g; # remove blank site
		
		my $thislength = 0;
		$thislength = length($TaxaName);
		
		#print FILE_OUTPUT "$TaxaName";
		#print FILE_OUTPUT "$sequence\n";			
		}
	
	
	if ($_ =~ /;/ && $counterLines >= $LineStartRead && $LineStartRead > 0)
		{
		#print "\n Reading line End: $counterLines";	
		$LineStartRead = 0;
		}
				
	}

close (FROM);


##############################################
# Now generate the alignment per site

# $NumberSites
# $NumberSeqs

my $site = 0;
	print "\n Working on site: ";	

for ($site = 1; $site<=$NumberSites; $site++)
	{
	print "$site ";
	
	my $newfileX = $file;		
	$newfileX = sprintf ("%s_%s.nex", $file, $site);
	open (FILE_OUTPUT, ">$newfileX");
	
	print FILE_OUTPUT "#NEXUS\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "[\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "Dataset per site, site $site\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "]\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "Begin data;\n";
	print FILE_OUTPUT "Dimensions ntax=$NumberSeqs nchar=1;\n";
	print FILE_OUTPUT "        Format datatype=protein gap=- missing=? matchchar=.;\n";
	print FILE_OUTPUT "        Matrix\n";
	
	$counterLines = 0;
	$ThisLineBegindata = 0;
 	$LineStartRead = 0;
	$ThisLineIsNo = 0;
	$ThisLineIsYes = 0;
	$ActiveNo = 1;
	
	open(FROM,$file);
	while (<FROM>) 
		{
		$counterLines++;
			
		if ($_ =~ /^Begin data;/)
			{
			$ThisLineBegindata = $counterLines;
			$LineStartRead = $ThisLineBegindata + 4;
			#print "\n Reading Begin data: $counterLines $LineStartRead";	
			}		
			
		if ($counterLines >= $LineStartRead && $LineStartRead != 0 && $_ !~ /;/) # read
			{
			#print "\n Reading sequence $counterLines";	
				
			my $EstimatedSequence = $_;	
			$EstimatedSequence =~ s/\n//g; # remove the end of line
			my @partsX2 = split(/\s+/, $EstimatedSequence);
			my $TaxaName = "";
			my $sequence = "";
			$TaxaName = $partsX2[0];
			$sequence = $partsX2[1];
			$TaxaName =~ s/\s//g; # remove blank site
			$sequence =~ s/\s//g; # remove blank site
                
			my $thislength = 0;
			$thislength = length($TaxaName);
			if ($thislength == 0)
				{
				print "\nERROR!. A taxa in the alignment seems to do not have a name: $TaxaName \n";
				print "Type CTRL+C to abort the execution \n";
				my $error = <STDIN>;
				chop($error);
				exit;	
				}
			if ($thislength == 1)
				{
				print FILE_OUTPUT "$TaxaName       ";
				}
			if ($thislength == 2)
				{
				print FILE_OUTPUT "$TaxaName      ";
				}
			if ($thislength == 3)
				{
				print FILE_OUTPUT "$TaxaName     ";
				}
			if ($thislength == 4)
				{
				print FILE_OUTPUT "$TaxaName    ";
				}
			if ($thislength == 5)
				{
				print FILE_OUTPUT "$TaxaName   ";
				}
			if ($thislength == 6)
				{
				print FILE_OUTPUT "$TaxaName  ";
				}
			if ($thislength == 7)
				{
				print FILE_OUTPUT "$TaxaName  ";
				}
			if ($thislength == 8)
				{
				print FILE_OUTPUT "$TaxaName  ";
				}
			if ($thislength > 8)
				{			
                #print "\nWarning!. A taxa in the alignment seems to be too long: $TaxaName. We recommend a taxa name with max 8 characteres \n";
                #print "Type CTRL+C to abort the execution \n";
                #my $error = <STDIN>;
                #chop($error);
                #exit;
				print FILE_OUTPUT "$TaxaName  ";
				}
			
			my @SSSSeqa3 = split('', $sequence);
			my $ThisState = $SSSSeqa3[$site - 1];
			
			print FILE_OUTPUT "$ThisState\n";
                
			}
		
		
		if ($_ =~ /;/ && $counterLines >= $LineStartRead && $LineStartRead > 0)
			{
			#print "\n Reading line End: $counterLines";	
			$LineStartRead = 0;
			}
					
		}
	close (FROM);
	
	
	open(FROM4,"OptimizedTreeFile.tre");
	my $n = 0;
	my $OptTree = "";
	while (<FROM4>) 
		{
		$n++;
		if ($n == 1)
			{
			$OptTree = $_;
			$OptTree =~ s/\n//g; # remove the end of line
			}
		}
	close (FROM4);
	
	print FILE_OUTPUT "	        ;\n";
	print FILE_OUTPUT "End;\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "BEGIN TREES;\n";
	print FILE_OUTPUT "	TREE part_1 = $OptTree\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "END;\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "BEGIN ASSUMPTIONS;\n";
	print FILE_OUTPUT "	CHARSET span_1 = 1-1;\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "END;\n";
	close (FILE_OUTPUT);
		
	} # end for


#print "\n\nDone!\n\n";

exit;

#### END ####




















