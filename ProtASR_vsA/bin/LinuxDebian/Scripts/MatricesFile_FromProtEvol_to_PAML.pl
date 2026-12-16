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
print "\n- MatricesFile_FromProtEvol_to_PAML.pl -";
#print "\nMiguel Arenas";
#print "\nCentre for Molecular Biology \"Severo Ochoa\" - CSIC";
#print "\nMadrid";
#print "\n2014";

print "\n\n> Adapting matrices file generated with Prot_Evol";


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
print "> Reading matrix per site ... \n";
my $TotalNumberLines=0;
my $counterLines=0;
my $numberSites=0;
while (<FROM>) # for each line
	{
	$TotalNumberLines++;
	
	if ($_ =~ /^SITE/)
		{
		$numberSites++;
		print "$numberSites ";
		}

	}
close (FROM);
print "\nDetected $numberSites matrices ... \n";

print "> Adapting matrix per site ... \n";
my $WorkingSite=0;
open(FROM, $file);
while (<FROM>) 
	{
	$counterLines++;
	
	if ($counterLines == 0)
		{
		# do nothing	
		}
	else
		{	
		# Detect site
		if ($_ =~ /^SITE/)
			{
			my $ThisLine = $_;
			$ThisLine =~ s/^SITE//g; #remove word SITE
			$ThisLine =~ s/\n//g; # remove the end of line
	
			my $string1 = "";
			my $string2 = "";
			my $string3 = "";
			my @seq1 = split(/\s+/, $ThisLine);
			$string1 = @seq1[0];
			$string2 = @seq1[1]; # site position
			$string3 = @seq1[2]; # native state
			#print "\n\nThisLine: $ThisLine";
			#print "\nstring1: $string1";
			#print "\nstring2: $string2";
			#print "\nstring3: $string3";
			
			my $WorkingSite = $string2;
			if ($WorkingSite > 1)
				{
				print FILE_2 "\n";
				print FILE_2 "// this is the end of the file. The rest are notes\n";
				print FILE_2 " A   R   N   D   C   Q   E   G   H   I   L   K   M   F   P   S   T   W   Y   V \n";
				print FILE_2 "\n";
				print FILE_2 "Matrix generated under the structurally constrained -Mean field- substitution model\n";
				close (FILE_2);	
				}
			
			# MyModel_number.dat
			my $createdFile = "";
			$createdFile = sprintf ("MyModel_%s.dat", $WorkingSite);
			open (FILE_2,'>',$createdFile);
            print "$WorkingSite ";	# $createdFile
			}
		else
			{
			my $ThisLine = $_;
			# $ThisLine =~ s/\n//g; # remove the end of line
			# $ThisLine =~ s/^A //g; #remove word
			print FILE_2 $_;						
			}

		}
	
	

	} # end of lines FROM

close (FILE_2);
close (FROM);
#print "\nDone! \n";



exit;

