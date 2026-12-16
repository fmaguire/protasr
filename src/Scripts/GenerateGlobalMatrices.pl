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
print "\n>>> Generating global matrices files for maximum likelihood computations ..";


##############################################
##############################################
# Loading input file with matrices from Prot_evol
my $file = $ARGV[0];
unless (open(FROM_targetAln,$file))
	{
	print STDERR "Cannot open target alignment file \"$file\"\n\n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
print "\n> Alignment file uploaded: $file \n";	

my $TotalNumberLines_target = 0;
my $numberOfTrees = 0;
my $numberOfPartitions = 0;
my $NextLineGoSequences = 0;
my $NextLineGoSequences_counter = 0;
my $NoThisLine = 0;
my @SSSSeqa7 = ();
my @SSSSeq7 = ();
my @intervalsLeft = ();
my @intervalsRight = ();
my $samplesize = 0;
my $aa_number = 0;

while (<FROM_targetAln>) # for each line
	{
	$TotalNumberLines_target++;	
	if ($TotalNumberLines_target == 1)
		{
		if ($_ =~ /^#NEXUS/) 
			{
			# Ok
			}
		else
			{
			print "\nERROR!. First line of $file should be \"#NEXUS\" \n";
			print "Type CTRL+C to abort the execution \n";
			my $error = <STDIN>;
			chop($error);
			exit;	
			}
		}
	else
		{
		if ($_ =~ /^Dimensions /) 
			{
			my $num1 = -1;
			my $num2 = -1;
			my $num3 = -1;	
			my @seq1 = split(/\s+/, $_);
			#($num3, $num4) = split(/ /, $_);	
			$num1 = @seq1[0];
			$num2 = @seq1[1];
			$num3 = @seq1[2];
			
			my $num4 = -1;
			my $num5 = -1;
			($num4, $num5) = split(/=/, $num2);	
			$num5 =~ s/\n//g; # remove the end of line
			$samplesize = $num5;
			
			my $num6 = -1;
			my $num7 = -1;
			($num6, $num7) = split(/=/, $num3);	
			$num7 =~ s/\n//g; # remove the end of line
			$num7 =~ s/;//g; #remove character ;
			$aa_number = $num7;	
			}
		
		if ($samplesize > 0 && $aa_number > 0)
			{
			if ($_ =~ /Matrix/) 
				{
				$NextLineGoSequences++;
				$NoThisLine = $TotalNumberLines_target;	
				}	
			if ($NextLineGoSequences == 1 && $NextLineGoSequences_counter < $samplesize && $TotalNumberLines_target > $NoThisLine)
				{
				$NextLineGoSequences_counter++;
				
				my @seq7 = split(/\s+/, $_);
				my $sseq7 = @seq7[1];
				$sseq7 =~ s/\n//g; # remove the end of line
				my @SSSSeqa7 = split('', $sseq7);
				#print "\nsseq7 = \n$sseq7\n\n";
				$SSSSeq7[0] = 'X';
				my $cc = 0;
				for ($cc = 0; $cc<=$aa_number; $cc++)
					{
					$SSSSeq7[$cc+1] = $SSSSeqa7[$cc];
				#	print "$SSSSeq7[$cc]";
					if ($cc == $aa_number) # remove
						{	
				#		print "\n0: $SSSSeq7[0]\n";	
				#		print "1: $SSSSeq7[1]\n";
				#		print "2: $SSSSeq7[2]\n";	
				#		print "$aa_number: $SSSSeq7[$aa_number]\n";
						}
					}
				#print "\n";
				}			
				
			}		
		
		if ($_ =~ /TREE part_/) 
			{
			$numberOfTrees++;	
			}
			
		if ($_ =~ /CHARSET span_/)
			{
			$numberOfPartitions++;
			
			my $noA = "";
			my $noB = "";
			($noA, $noB) = split(/=/, $_);
			$noB =~ s/\n//g; # remove the end of line
			$noB =~ s/^ //g; #remove
			$noB =~ s/^	//g; #remove
			$noB =~ s/;//g; #remove character ;
			
			my $noA1 = "";
			my $noB1 = "";
			($noA1, $noB1) = split(/-/, $noB);
			
			$intervalsLeft[$numberOfPartitions] = $noA1;
			$intervalsRight[$numberOfPartitions] = $noB1;
			print "Partition $numberOfPartitions: $intervalsLeft[$numberOfPartitions] to $intervalsRight[$numberOfPartitions]\n";
			}
						
		}	# end else
	}
close (FROM_targetAln);




##############################################
##############################################
# Generate the global matrices
my $numberGlobal=1;
for ($numberGlobal = 1; $numberGlobal <= $numberOfPartitions; $numberGlobal++) # for each global file
	{
	print "Working on partition $numberGlobal \n";
	my $LeftSide = $intervalsLeft[$numberGlobal];
	my $RightSide = $intervalsRight[$numberGlobal];
	
	my $file3 = sprintf ("MyModelGlobal_%s.dat", $numberGlobal);
	open (FILE_OUTPUT, ">$file3");
	print "> Generating global file $file3 \n";
	
	# For this global file
	my @Global_Line1 = ();
	$Global_Line1[0] = 0;
	my @Global_Line2 = ();
	$Global_Line2[0] = 0;
	$Global_Line2[1] = 0;
	my @Global_Line3 = ();
	$Global_Line3[0] = 0;
	$Global_Line3[1] = 0;
	$Global_Line3[2] = 0;
	my @Global_Line4 = ();
	$Global_Line4[0] = 0;
	$Global_Line4[1] = 0;
	$Global_Line4[2] = 0;
	$Global_Line4[3] = 0;
	my @Global_Line5 = ();
	$Global_Line5[0] = 0;
	$Global_Line5[1] = 0;
	$Global_Line5[2] = 0;
	$Global_Line5[3] = 0;
	$Global_Line5[4] = 0;
	my @Global_Line6 = ();
	$Global_Line6[0] = 0;
	$Global_Line6[1] = 0;
	$Global_Line6[2] = 0;
	$Global_Line6[3] = 0;
	$Global_Line6[4] = 0;
	$Global_Line6[5] = 0;
	my @Global_Line7 = ();
	$Global_Line7[0] = 0;
	$Global_Line7[1] = 0;
	$Global_Line7[2] = 0;
	$Global_Line7[3] = 0;
	$Global_Line7[4] = 0;
	$Global_Line7[5] = 0;
	$Global_Line7[6] = 0;
	my @Global_Line8 = ();
	$Global_Line8[0] = 0;
	$Global_Line8[1] = 0;
	$Global_Line8[2] = 0;
	$Global_Line8[3] = 0;
	$Global_Line8[4] = 0;
	$Global_Line8[5] = 0;
	$Global_Line8[6] = 0;
	$Global_Line8[7] = 0;
	my @Global_Line9 = ();
	$Global_Line9[0] = 0;
	$Global_Line9[1] = 0;
	$Global_Line9[2] = 0;
	$Global_Line9[3] = 0;
	$Global_Line9[4] = 0;
	$Global_Line9[5] = 0;
	$Global_Line9[6] = 0;
	$Global_Line9[7] = 0;
	$Global_Line9[8] = 0;
	my @Global_Line10 = ();
	$Global_Line10[0] = 0;
	$Global_Line10[1] = 0;
	$Global_Line10[2] = 0;
	$Global_Line10[3] = 0;
	$Global_Line10[4] = 0;
	$Global_Line10[5] = 0;
	$Global_Line10[6] = 0;
	$Global_Line10[7] = 0;
	$Global_Line10[8] = 0;
	$Global_Line10[9] = 0;
	my @Global_Line11 = ();
	$Global_Line11[0] = 0;
	$Global_Line11[1] = 0;
	$Global_Line11[2] = 0;
	$Global_Line11[3] = 0;
	$Global_Line11[4] = 0;
	$Global_Line11[5] = 0;
	$Global_Line11[6] = 0;
	$Global_Line11[7] = 0;
	$Global_Line11[8] = 0;
	$Global_Line11[9] = 0;
	$Global_Line11[10] = 0;
	my @Global_Line12 = ();
	$Global_Line12[0] = 0;
	$Global_Line12[1] = 0;
	$Global_Line12[2] = 0;
	$Global_Line12[3] = 0;
	$Global_Line12[4] = 0;
	$Global_Line12[5] = 0;
	$Global_Line12[6] = 0;
	$Global_Line12[7] = 0;
	$Global_Line12[8] = 0;
	$Global_Line12[9] = 0;
	$Global_Line12[10] = 0;
	$Global_Line12[11] = 0;
	my @Global_Line13 = ();
	$Global_Line13[0] = 0;
	$Global_Line13[1] = 0;
	$Global_Line13[2] = 0;
	$Global_Line13[3] = 0;
	$Global_Line13[4] = 0;
	$Global_Line13[5] = 0;
	$Global_Line13[6] = 0;
	$Global_Line13[7] = 0;
	$Global_Line13[8] = 0;
	$Global_Line13[9] = 0;
	$Global_Line13[10] = 0;
	$Global_Line13[11] = 0;
	$Global_Line13[12] = 0;
	my @Global_Line14 = ();
	$Global_Line14[0] = 0;
	$Global_Line14[1] = 0;
	$Global_Line14[2] = 0;
	$Global_Line14[3] = 0;
	$Global_Line14[4] = 0;
	$Global_Line14[5] = 0;
	$Global_Line14[6] = 0;
	$Global_Line14[7] = 0;
	$Global_Line14[8] = 0;
	$Global_Line14[9] = 0;
	$Global_Line14[10] = 0;
	$Global_Line14[11] = 0;
	$Global_Line14[12] = 0;
	$Global_Line14[13] = 0;
	my @Global_Line15 = ();
	$Global_Line15[0] = 0;
	$Global_Line15[1] = 0;
	$Global_Line15[2] = 0;
	$Global_Line15[3] = 0;
	$Global_Line15[4] = 0;
	$Global_Line15[5] = 0;
	$Global_Line15[6] = 0;
	$Global_Line15[7] = 0;
	$Global_Line15[8] = 0;
	$Global_Line15[9] = 0;
	$Global_Line15[10] = 0;
	$Global_Line15[11] = 0;
	$Global_Line15[12] = 0;
	$Global_Line15[13] = 0;
	$Global_Line15[14] = 0;
	my @Global_Line16 = ();
	$Global_Line16[0] = 0;
	$Global_Line16[1] = 0;
	$Global_Line16[2] = 0;
	$Global_Line16[3] = 0;
	$Global_Line16[4] = 0;
	$Global_Line16[5] = 0;
	$Global_Line16[6] = 0;
	$Global_Line16[7] = 0;
	$Global_Line16[8] = 0;
	$Global_Line16[9] = 0;
	$Global_Line16[10] = 0;
	$Global_Line16[11] = 0;
	$Global_Line16[12] = 0;
	$Global_Line16[13] = 0;
	$Global_Line16[14] = 0;
	$Global_Line16[15] = 0;
	my @Global_Line17 = ();
	$Global_Line17[0] = 0;
	$Global_Line17[1] = 0;
	$Global_Line17[2] = 0;
	$Global_Line17[3] = 0;
	$Global_Line17[4] = 0;
	$Global_Line17[5] = 0;
	$Global_Line17[6] = 0;
	$Global_Line17[7] = 0;
	$Global_Line17[8] = 0;
	$Global_Line17[9] = 0;
	$Global_Line17[10] = 0;
	$Global_Line17[11] = 0;
	$Global_Line17[12] = 0;
	$Global_Line17[13] = 0;
	$Global_Line17[14] = 0;
	$Global_Line17[15] = 0;
	$Global_Line17[16] = 0;
	my @Global_Line18 = ();
	$Global_Line18[0] = 0;
	$Global_Line18[1] = 0;
	$Global_Line18[2] = 0;
	$Global_Line18[3] = 0;
	$Global_Line18[4] = 0;
	$Global_Line18[5] = 0;
	$Global_Line18[6] = 0;
	$Global_Line18[7] = 0;
	$Global_Line18[8] = 0;
	$Global_Line18[9] = 0;
	$Global_Line18[10] = 0;
	$Global_Line18[11] = 0;
	$Global_Line18[12] = 0;
	$Global_Line18[13] = 0;
	$Global_Line18[14] = 0;
	$Global_Line18[15] = 0;
	$Global_Line18[16] = 0;
	$Global_Line18[17] = 0;
	my @Global_Line19 = ();
	$Global_Line19[0] = 0;
	$Global_Line19[1] = 0;
	$Global_Line19[2] = 0;
	$Global_Line19[3] = 0;
	$Global_Line19[4] = 0;
	$Global_Line19[5] = 0;
	$Global_Line19[6] = 0;
	$Global_Line19[7] = 0;
	$Global_Line19[8] = 0;
	$Global_Line19[9] = 0;
	$Global_Line19[10] = 0;
	$Global_Line19[11] = 0;
	$Global_Line19[12] = 0;
	$Global_Line19[13] = 0;
	$Global_Line19[14] = 0;
	$Global_Line19[15] = 0;
	$Global_Line19[16] = 0;
	$Global_Line19[17] = 0;
	$Global_Line19[18] = 0;
	my @Global_LineFreqs = ();
	$Global_LineFreqs[0] = 0;
	$Global_LineFreqs[1] = 0;
	$Global_LineFreqs[2] = 0;
	$Global_LineFreqs[3] = 0;
	$Global_LineFreqs[4] = 0;
	$Global_LineFreqs[5] = 0;
	$Global_LineFreqs[6] = 0;
	$Global_LineFreqs[7] = 0;
	$Global_LineFreqs[8] = 0;
	$Global_LineFreqs[9] = 0;
	$Global_LineFreqs[10] = 0;
	$Global_LineFreqs[11] = 0;
	$Global_LineFreqs[12] = 0;
	$Global_LineFreqs[13] = 0;
	$Global_LineFreqs[14] = 0;
	$Global_LineFreqs[15] = 0;
	$Global_LineFreqs[16] = 0;
	$Global_LineFreqs[17] = 0;
	$Global_LineFreqs[18] = 0;
	$Global_LineFreqs[19] = 0;
	#
	my $LocalFileNumber=0;
	my $LocalNumberOfFiles=0;

	for ($LocalFileNumber = $LeftSide; $LocalFileNumber<=$RightSide; $LocalFileNumber++) # reading each local file
		{
		$LocalNumberOfFiles++;
		my $file2 = sprintf ("MyModel_%s.dat", $LocalFileNumber);
		print "Working on $file2\n";
		
		my $TotalNumberLines=0;
		unless (open(FROM,$file2))
			{
			print STDERR "\nCannot open matrix file \"$file2\"\n\n";
			print "Type CTRL+C to abort the execution \n";
			my $error = <STDIN>;
			chop($error);
			exit;
			}
		
		#
		my @Local_Line1 = ();
		my @Local_Line2 = ();
		my @Local_Line3 = ();
		my @Local_Line4 = ();
		my @Local_Line5 = ();
		my @Local_Line6 = ();
		my @Local_Line7 = ();
		my @Local_Line8 = ();
		my @Local_Line9 = ();
		my @Local_Line10 = ();
		my @Local_Line11 = ();
		my @Local_Line12 = ();
		my @Local_Line13 = ();
		my @Local_Line14 = ();
		my @Local_Line15 = ();
		my @Local_Line16 = ();
		my @Local_Line17 = ();
		my @Local_Line18 = ();
		my @Local_Line19 = ();
		my @Local_LineFreqs = ();

		while (<FROM>) # for each line
			{
			$TotalNumberLines++;
	
			if ($TotalNumberLines == 1)
				{
				@Local_Line1 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 2)
				{
				@Local_Line2 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 3)
				{
				@Local_Line3 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 4)
				{
				@Local_Line4 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 5)
				{
				@Local_Line5 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 6)
				{
				@Local_Line6 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 7)
				{
				@Local_Line7 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 8)
				{
				@Local_Line8 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 9)
				{
				@Local_Line9 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 10)
				{
				@Local_Line10 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 11)
				{
				@Local_Line11 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 12)
				{
				@Local_Line12 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 13)
				{
				@Local_Line13 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 14)
				{
				@Local_Line14 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 15)
				{
				@Local_Line15 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 16)
				{
				@Local_Line16 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 17)
				{
				@Local_Line17 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 18)
				{
				@Local_Line18 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 19)
				{
				@Local_Line19 = split(/\s+/,$_);				
				}
			if ($TotalNumberLines == 21)
				{
				@Local_LineFreqs = split(/\s+/,$_);				
				}
			
			# incorporate the info into the global matrix
			# A   R   N   D   C   Q   E   G   H   I   L   K   M   F   P   S   T   W   Y   V
			# 0   1   2   3   4   5   6   7   8   9  10  11  12  13  14  15  16  17  18  19
			if ($TotalNumberLines == 22)
				{
				#print "Local_Line3[0]: $Local_Line3[0]; Local_Line3[1]: $Local_Line3[1]; Local_Line3[2]: $Local_Line3[2]\n\n";
				$Global_Line1[0] = $Global_Line1[0] + ($Local_Line1[0] * $Local_LineFreqs[0] * $Local_LineFreqs[1]);
				$Global_Line2[0] = $Global_Line2[0] + ($Local_Line2[0] * $Local_LineFreqs[0] * $Local_LineFreqs[2]);
				$Global_Line3[0] = $Global_Line3[0] + ($Local_Line3[0] * $Local_LineFreqs[0] * $Local_LineFreqs[3]);
				$Global_Line4[0] = $Global_Line4[0] + ($Local_Line4[0] * $Local_LineFreqs[0] * $Local_LineFreqs[4]);
				$Global_Line5[0] = $Global_Line5[0] + ($Local_Line5[0] * $Local_LineFreqs[0] * $Local_LineFreqs[5]);
				$Global_Line6[0] = $Global_Line6[0] + ($Local_Line6[0] * $Local_LineFreqs[0] * $Local_LineFreqs[6]);
				$Global_Line7[0] = $Global_Line7[0] + ($Local_Line7[0] * $Local_LineFreqs[0] * $Local_LineFreqs[7]);
				$Global_Line8[0] = $Global_Line8[0] + ($Local_Line8[0] * $Local_LineFreqs[0] * $Local_LineFreqs[8]);
				$Global_Line9[0] = $Global_Line9[0] + ($Local_Line9[0] * $Local_LineFreqs[0] * $Local_LineFreqs[9]);
				$Global_Line10[0] = $Global_Line10[0] + ($Local_Line10[0] * $Local_LineFreqs[0] * $Local_LineFreqs[10]);
				$Global_Line11[0] = $Global_Line11[0] + ($Local_Line11[0] * $Local_LineFreqs[0] * $Local_LineFreqs[11]);
				$Global_Line12[0] = $Global_Line12[0] + ($Local_Line12[0] * $Local_LineFreqs[0] * $Local_LineFreqs[12]);
				$Global_Line13[0] = $Global_Line13[0] + ($Local_Line13[0] * $Local_LineFreqs[0] * $Local_LineFreqs[13]);
				$Global_Line14[0] = $Global_Line14[0] + ($Local_Line14[0] * $Local_LineFreqs[0] * $Local_LineFreqs[14]);
				$Global_Line15[0] = $Global_Line15[0] + ($Local_Line15[0] * $Local_LineFreqs[0] * $Local_LineFreqs[15]);
				$Global_Line16[0] = $Global_Line16[0] + ($Local_Line16[0] * $Local_LineFreqs[0] * $Local_LineFreqs[16]);
				$Global_Line17[0] = $Global_Line17[0] + ($Local_Line17[0] * $Local_LineFreqs[0] * $Local_LineFreqs[17]);
				$Global_Line18[0] = $Global_Line18[0] + ($Local_Line18[0] * $Local_LineFreqs[0] * $Local_LineFreqs[18]);
				$Global_Line19[0] = $Global_Line19[0] + ($Local_Line19[0] * $Local_LineFreqs[0] * $Local_LineFreqs[19]);
				
				$Global_Line2[1] = $Global_Line2[1] + ($Local_Line2[1] * $Local_LineFreqs[1] * $Local_LineFreqs[2]);
				$Global_Line3[1] = $Global_Line3[1] + ($Local_Line3[1] * $Local_LineFreqs[1] * $Local_LineFreqs[3]);
				$Global_Line4[1] = $Global_Line4[1] + ($Local_Line4[1] * $Local_LineFreqs[1] * $Local_LineFreqs[4]);
				$Global_Line5[1] = $Global_Line5[1] + ($Local_Line5[1] * $Local_LineFreqs[1] * $Local_LineFreqs[5]);
				$Global_Line6[1] = $Global_Line6[1] + ($Local_Line6[1] * $Local_LineFreqs[1] * $Local_LineFreqs[6]);
				$Global_Line7[1] = $Global_Line7[1] + ($Local_Line7[1] * $Local_LineFreqs[1] * $Local_LineFreqs[7]);
				$Global_Line8[1] = $Global_Line8[1] + ($Local_Line8[1] * $Local_LineFreqs[1] * $Local_LineFreqs[8]);
				$Global_Line9[1] = $Global_Line9[1] + ($Local_Line9[1] * $Local_LineFreqs[1] * $Local_LineFreqs[9]);
				$Global_Line10[1] = $Global_Line10[1] + ($Local_Line10[1] * $Local_LineFreqs[1] * $Local_LineFreqs[10]);
				$Global_Line11[1] = $Global_Line11[1] + ($Local_Line11[1] * $Local_LineFreqs[1] * $Local_LineFreqs[11]);
				$Global_Line12[1] = $Global_Line12[1] + ($Local_Line12[1] * $Local_LineFreqs[1] * $Local_LineFreqs[12]);
				$Global_Line13[1] = $Global_Line13[1] + ($Local_Line13[1] * $Local_LineFreqs[1] * $Local_LineFreqs[13]);
				$Global_Line14[1] = $Global_Line14[1] + ($Local_Line14[1] * $Local_LineFreqs[1] * $Local_LineFreqs[14]);
				$Global_Line15[1] = $Global_Line15[1] + ($Local_Line15[1] * $Local_LineFreqs[1] * $Local_LineFreqs[15]);
				$Global_Line16[1] = $Global_Line16[1] + ($Local_Line16[1] * $Local_LineFreqs[1] * $Local_LineFreqs[16]);
				$Global_Line17[1] = $Global_Line17[1] + ($Local_Line17[1] * $Local_LineFreqs[1] * $Local_LineFreqs[17]);
				$Global_Line18[1] = $Global_Line18[1] + ($Local_Line18[1] * $Local_LineFreqs[1] * $Local_LineFreqs[18]);
				$Global_Line19[1] = $Global_Line19[1] + ($Local_Line19[1] * $Local_LineFreqs[1] * $Local_LineFreqs[19]);
				
				$Global_Line3[2] = $Global_Line3[2] + ($Local_Line3[2] * $Local_LineFreqs[2] * $Local_LineFreqs[3]);
				$Global_Line4[2] = $Global_Line4[2] + ($Local_Line4[2] * $Local_LineFreqs[2] * $Local_LineFreqs[4]);
				$Global_Line5[2] = $Global_Line5[2] + ($Local_Line5[2] * $Local_LineFreqs[2] * $Local_LineFreqs[5]);
				$Global_Line6[2] = $Global_Line6[2] + ($Local_Line6[2] * $Local_LineFreqs[2] * $Local_LineFreqs[6]);
				$Global_Line7[2] = $Global_Line7[2] + ($Local_Line7[2] * $Local_LineFreqs[2] * $Local_LineFreqs[7]);
				$Global_Line8[2] = $Global_Line8[2] + ($Local_Line8[2] * $Local_LineFreqs[2] * $Local_LineFreqs[8]);
				$Global_Line9[2] = $Global_Line9[2] + ($Local_Line9[2] * $Local_LineFreqs[2] * $Local_LineFreqs[9]);
				$Global_Line10[2] = $Global_Line10[2] + ($Local_Line10[2] * $Local_LineFreqs[2] * $Local_LineFreqs[10]);
				$Global_Line11[2] = $Global_Line11[2] + ($Local_Line11[2] * $Local_LineFreqs[2] * $Local_LineFreqs[11]);
				$Global_Line12[2] = $Global_Line12[2] + ($Local_Line12[2] * $Local_LineFreqs[2] * $Local_LineFreqs[12]);
				$Global_Line13[2] = $Global_Line13[2] + ($Local_Line13[2] * $Local_LineFreqs[2] * $Local_LineFreqs[13]);
				$Global_Line14[2] = $Global_Line14[2] + ($Local_Line14[2] * $Local_LineFreqs[2] * $Local_LineFreqs[14]);
				$Global_Line15[2] = $Global_Line15[2] + ($Local_Line15[2] * $Local_LineFreqs[2] * $Local_LineFreqs[15]);
				$Global_Line16[2] = $Global_Line16[2] + ($Local_Line16[2] * $Local_LineFreqs[2] * $Local_LineFreqs[16]);
				$Global_Line17[2] = $Global_Line17[2] + ($Local_Line17[2] * $Local_LineFreqs[2] * $Local_LineFreqs[17]);
				$Global_Line18[2] = $Global_Line18[2] + ($Local_Line18[2] * $Local_LineFreqs[2] * $Local_LineFreqs[18]);
				$Global_Line19[2] = $Global_Line19[2] + ($Local_Line19[2] * $Local_LineFreqs[2] * $Local_LineFreqs[19]);
				
				$Global_Line4[3] = $Global_Line4[3] + ($Local_Line4[3] * $Local_LineFreqs[3] * $Local_LineFreqs[4]);
				$Global_Line5[3] = $Global_Line5[3] + ($Local_Line5[3] * $Local_LineFreqs[3] * $Local_LineFreqs[5]);
				$Global_Line6[3] = $Global_Line6[3] + ($Local_Line6[3] * $Local_LineFreqs[3] * $Local_LineFreqs[6]);
				$Global_Line7[3] = $Global_Line7[3] + ($Local_Line7[3] * $Local_LineFreqs[3] * $Local_LineFreqs[7]);
				$Global_Line8[3] = $Global_Line8[3] + ($Local_Line8[3] * $Local_LineFreqs[3] * $Local_LineFreqs[8]);
				$Global_Line9[3] = $Global_Line9[3] + ($Local_Line9[3] * $Local_LineFreqs[3] * $Local_LineFreqs[9]);
				$Global_Line10[3] = $Global_Line10[3] + ($Local_Line10[3] * $Local_LineFreqs[3] * $Local_LineFreqs[10]);
				$Global_Line11[3] = $Global_Line11[3] + ($Local_Line11[3] * $Local_LineFreqs[3] * $Local_LineFreqs[11]);
				$Global_Line12[3] = $Global_Line12[3] + ($Local_Line12[3] * $Local_LineFreqs[3] * $Local_LineFreqs[12]);
				$Global_Line13[3] = $Global_Line13[3] + ($Local_Line13[3] * $Local_LineFreqs[3] * $Local_LineFreqs[13]);
				$Global_Line14[3] = $Global_Line14[3] + ($Local_Line14[3] * $Local_LineFreqs[3] * $Local_LineFreqs[14]);
				$Global_Line15[3] = $Global_Line15[3] + ($Local_Line15[3] * $Local_LineFreqs[3] * $Local_LineFreqs[15]);
				$Global_Line16[3] = $Global_Line16[3] + ($Local_Line16[3] * $Local_LineFreqs[3] * $Local_LineFreqs[16]);
				$Global_Line17[3] = $Global_Line17[3] + ($Local_Line17[3] * $Local_LineFreqs[3] * $Local_LineFreqs[17]);
				$Global_Line18[3] = $Global_Line18[3] + ($Local_Line18[3] * $Local_LineFreqs[3] * $Local_LineFreqs[18]);
				$Global_Line19[3] = $Global_Line19[3] + ($Local_Line19[3] * $Local_LineFreqs[3] * $Local_LineFreqs[19]);
				
				$Global_Line5[4] = $Global_Line5[4] + ($Local_Line5[4] * $Local_LineFreqs[4] * $Local_LineFreqs[5]);
				$Global_Line6[4] = $Global_Line6[4] + ($Local_Line6[4] * $Local_LineFreqs[4] * $Local_LineFreqs[6]);
				$Global_Line7[4] = $Global_Line7[4] + ($Local_Line7[4] * $Local_LineFreqs[4] * $Local_LineFreqs[7]);
				$Global_Line8[4] = $Global_Line8[4] + ($Local_Line8[4] * $Local_LineFreqs[4] * $Local_LineFreqs[8]);
				$Global_Line9[4] = $Global_Line9[4] + ($Local_Line9[4] * $Local_LineFreqs[4] * $Local_LineFreqs[9]);
				$Global_Line10[4] = $Global_Line10[4] + ($Local_Line10[4] * $Local_LineFreqs[4] * $Local_LineFreqs[10]);
				$Global_Line11[4] = $Global_Line11[4] + ($Local_Line11[4] * $Local_LineFreqs[4] * $Local_LineFreqs[11]);
				$Global_Line12[4] = $Global_Line12[4] + ($Local_Line12[4] * $Local_LineFreqs[4] * $Local_LineFreqs[12]);
				$Global_Line13[4] = $Global_Line13[4] + ($Local_Line13[4] * $Local_LineFreqs[4] * $Local_LineFreqs[13]);
				$Global_Line14[4] = $Global_Line14[4] + ($Local_Line14[4] * $Local_LineFreqs[4] * $Local_LineFreqs[14]);
				$Global_Line15[4] = $Global_Line15[4] + ($Local_Line15[4] * $Local_LineFreqs[4] * $Local_LineFreqs[15]);
				$Global_Line16[4] = $Global_Line16[4] + ($Local_Line16[4] * $Local_LineFreqs[4] * $Local_LineFreqs[16]);
				$Global_Line17[4] = $Global_Line17[4] + ($Local_Line17[4] * $Local_LineFreqs[4] * $Local_LineFreqs[17]);
				$Global_Line18[4] = $Global_Line18[4] + ($Local_Line18[4] * $Local_LineFreqs[4] * $Local_LineFreqs[18]);
				$Global_Line19[4] = $Global_Line19[4] + ($Local_Line19[4] * $Local_LineFreqs[4] * $Local_LineFreqs[19]);
				
				$Global_Line6[5] = $Global_Line6[5] + ($Local_Line6[5] * $Local_LineFreqs[5] * $Local_LineFreqs[6]);
				$Global_Line7[5] = $Global_Line7[5] + ($Local_Line7[5] * $Local_LineFreqs[5] * $Local_LineFreqs[7]);
				$Global_Line8[5] = $Global_Line8[5] + ($Local_Line8[5] * $Local_LineFreqs[5] * $Local_LineFreqs[8]);
				$Global_Line9[5] = $Global_Line9[5] + ($Local_Line9[5] * $Local_LineFreqs[5] * $Local_LineFreqs[9]);
				$Global_Line10[5] = $Global_Line10[5] + ($Local_Line10[5] * $Local_LineFreqs[5] * $Local_LineFreqs[10]);
				$Global_Line11[5] = $Global_Line11[5] + ($Local_Line11[5] * $Local_LineFreqs[5] * $Local_LineFreqs[11]);
				$Global_Line12[5] = $Global_Line12[5] + ($Local_Line12[5] * $Local_LineFreqs[5] * $Local_LineFreqs[12]);
				$Global_Line13[5] = $Global_Line13[5] + ($Local_Line13[5] * $Local_LineFreqs[5] * $Local_LineFreqs[13]);
				$Global_Line14[5] = $Global_Line14[5] + ($Local_Line14[5] * $Local_LineFreqs[5] * $Local_LineFreqs[14]);
				$Global_Line15[5] = $Global_Line15[5] + ($Local_Line15[5] * $Local_LineFreqs[5] * $Local_LineFreqs[15]);
				$Global_Line16[5] = $Global_Line16[5] + ($Local_Line16[5] * $Local_LineFreqs[5] * $Local_LineFreqs[16]);
				$Global_Line17[5] = $Global_Line17[5] + ($Local_Line17[5] * $Local_LineFreqs[5] * $Local_LineFreqs[17]);
				$Global_Line18[5] = $Global_Line18[5] + ($Local_Line18[5] * $Local_LineFreqs[5] * $Local_LineFreqs[18]);
				$Global_Line19[5] = $Global_Line19[5] + ($Local_Line19[5] * $Local_LineFreqs[5] * $Local_LineFreqs[19]);
				
				$Global_Line7[6] = $Global_Line7[6] + ($Local_Line7[6] * $Local_LineFreqs[6] * $Local_LineFreqs[7]);
				$Global_Line8[6] = $Global_Line8[6] + ($Local_Line8[6] * $Local_LineFreqs[6] * $Local_LineFreqs[8]);
				$Global_Line9[6] = $Global_Line9[6] + ($Local_Line9[6] * $Local_LineFreqs[6] * $Local_LineFreqs[9]);
				$Global_Line10[6] = $Global_Line10[6] + ($Local_Line10[6] * $Local_LineFreqs[6] * $Local_LineFreqs[10]);
				$Global_Line11[6] = $Global_Line11[6] + ($Local_Line11[6] * $Local_LineFreqs[6] * $Local_LineFreqs[11]);
				$Global_Line12[6] = $Global_Line12[6] + ($Local_Line12[6] * $Local_LineFreqs[6] * $Local_LineFreqs[12]);
				$Global_Line13[6] = $Global_Line13[6] + ($Local_Line13[6] * $Local_LineFreqs[6] * $Local_LineFreqs[13]);
				$Global_Line14[6] = $Global_Line14[6] + ($Local_Line14[6] * $Local_LineFreqs[6] * $Local_LineFreqs[14]);
				$Global_Line15[6] = $Global_Line15[6] + ($Local_Line15[6] * $Local_LineFreqs[6] * $Local_LineFreqs[15]);
				$Global_Line16[6] = $Global_Line16[6] + ($Local_Line16[6] * $Local_LineFreqs[6] * $Local_LineFreqs[16]);
				$Global_Line17[6] = $Global_Line17[6] + ($Local_Line17[6] * $Local_LineFreqs[6] * $Local_LineFreqs[17]);
				$Global_Line18[6] = $Global_Line18[6] + ($Local_Line18[6] * $Local_LineFreqs[6] * $Local_LineFreqs[18]);
				$Global_Line19[6] = $Global_Line19[6] + ($Local_Line19[6] * $Local_LineFreqs[6] * $Local_LineFreqs[19]);
				
				$Global_Line8[7] = $Global_Line8[7] + ($Local_Line8[7] * $Local_LineFreqs[7] * $Local_LineFreqs[8]);
				$Global_Line9[7] = $Global_Line9[7] + ($Local_Line9[7] * $Local_LineFreqs[7] * $Local_LineFreqs[9]);
				$Global_Line10[7] = $Global_Line10[7] + ($Local_Line10[7] * $Local_LineFreqs[7] * $Local_LineFreqs[10]);
				$Global_Line11[7] = $Global_Line11[7] + ($Local_Line11[7] * $Local_LineFreqs[7] * $Local_LineFreqs[11]);
				$Global_Line12[7] = $Global_Line12[7] + ($Local_Line12[7] * $Local_LineFreqs[7] * $Local_LineFreqs[12]);
				$Global_Line13[7] = $Global_Line13[7] + ($Local_Line13[7] * $Local_LineFreqs[7] * $Local_LineFreqs[13]);
				$Global_Line14[7] = $Global_Line14[7] + ($Local_Line14[7] * $Local_LineFreqs[7] * $Local_LineFreqs[14]);
				$Global_Line15[7] = $Global_Line15[7] + ($Local_Line15[7] * $Local_LineFreqs[7] * $Local_LineFreqs[15]);
				$Global_Line16[7] = $Global_Line16[7] + ($Local_Line16[7] * $Local_LineFreqs[7] * $Local_LineFreqs[16]);
				$Global_Line17[7] = $Global_Line17[7] + ($Local_Line17[7] * $Local_LineFreqs[7] * $Local_LineFreqs[17]);
				$Global_Line18[7] = $Global_Line18[7] + ($Local_Line18[7] * $Local_LineFreqs[7] * $Local_LineFreqs[18]);
				$Global_Line19[7] = $Global_Line19[7] + ($Local_Line19[7] * $Local_LineFreqs[7] * $Local_LineFreqs[19]);
				
				$Global_Line9[8] = $Global_Line9[8] + ($Local_Line9[8] * $Local_LineFreqs[8] * $Local_LineFreqs[9]);
				$Global_Line10[8] = $Global_Line10[8] + ($Local_Line10[8] * $Local_LineFreqs[8] * $Local_LineFreqs[10]);
				$Global_Line11[8] = $Global_Line11[8] + ($Local_Line11[8] * $Local_LineFreqs[8] * $Local_LineFreqs[11]);
				$Global_Line12[8] = $Global_Line12[8] + ($Local_Line12[8] * $Local_LineFreqs[8] * $Local_LineFreqs[12]);
				$Global_Line13[8] = $Global_Line13[8] + ($Local_Line13[8] * $Local_LineFreqs[8] * $Local_LineFreqs[13]);
				$Global_Line14[8] = $Global_Line14[8] + ($Local_Line14[8] * $Local_LineFreqs[8] * $Local_LineFreqs[14]);
				$Global_Line15[8] = $Global_Line15[8] + ($Local_Line15[8] * $Local_LineFreqs[8] * $Local_LineFreqs[15]);
				$Global_Line16[8] = $Global_Line16[8] + ($Local_Line16[8] * $Local_LineFreqs[8] * $Local_LineFreqs[16]);
				$Global_Line17[8] = $Global_Line17[8] + ($Local_Line17[8] * $Local_LineFreqs[8] * $Local_LineFreqs[17]);
				$Global_Line18[8] = $Global_Line18[8] + ($Local_Line18[8] * $Local_LineFreqs[8] * $Local_LineFreqs[18]);
				$Global_Line19[8] = $Global_Line19[8] + ($Local_Line19[8] * $Local_LineFreqs[8] * $Local_LineFreqs[19]);
				
				$Global_Line10[9] = $Global_Line10[9] + ($Local_Line10[9] * $Local_LineFreqs[9] * $Local_LineFreqs[10]);
				$Global_Line11[9] = $Global_Line11[9] + ($Local_Line11[9] * $Local_LineFreqs[9] * $Local_LineFreqs[11]);
				$Global_Line12[9] = $Global_Line12[9] + ($Local_Line12[9] * $Local_LineFreqs[9] * $Local_LineFreqs[12]);
				$Global_Line13[9] = $Global_Line13[9] + ($Local_Line13[9] * $Local_LineFreqs[9] * $Local_LineFreqs[13]);
				$Global_Line14[9] = $Global_Line14[9] + ($Local_Line14[9] * $Local_LineFreqs[9] * $Local_LineFreqs[14]);
				$Global_Line15[9] = $Global_Line15[9] + ($Local_Line15[9] * $Local_LineFreqs[9] * $Local_LineFreqs[15]);
				$Global_Line16[9] = $Global_Line16[9] + ($Local_Line16[9] * $Local_LineFreqs[9] * $Local_LineFreqs[16]);
				$Global_Line17[9] = $Global_Line17[9] + ($Local_Line17[9] * $Local_LineFreqs[9] * $Local_LineFreqs[17]);
				$Global_Line18[9] = $Global_Line18[9] + ($Local_Line18[9] * $Local_LineFreqs[9] * $Local_LineFreqs[18]);
				$Global_Line19[9] = $Global_Line19[9] + ($Local_Line19[9] * $Local_LineFreqs[9] * $Local_LineFreqs[19]);
				
				$Global_Line11[10] = $Global_Line11[10] + ($Local_Line11[10] * $Local_LineFreqs[10] * $Local_LineFreqs[11]);
				$Global_Line12[10] = $Global_Line12[10] + ($Local_Line12[10] * $Local_LineFreqs[10] * $Local_LineFreqs[12]);
				$Global_Line13[10] = $Global_Line13[10] + ($Local_Line13[10] * $Local_LineFreqs[10] * $Local_LineFreqs[13]);
				$Global_Line14[10] = $Global_Line14[10] + ($Local_Line14[10] * $Local_LineFreqs[10] * $Local_LineFreqs[14]);
				$Global_Line15[10] = $Global_Line15[10] + ($Local_Line15[10] * $Local_LineFreqs[10] * $Local_LineFreqs[15]);
				$Global_Line16[10] = $Global_Line16[10] + ($Local_Line16[10] * $Local_LineFreqs[10] * $Local_LineFreqs[16]);
				$Global_Line17[10] = $Global_Line17[10] + ($Local_Line17[10] * $Local_LineFreqs[10] * $Local_LineFreqs[17]);
				$Global_Line18[10] = $Global_Line18[10] + ($Local_Line18[10] * $Local_LineFreqs[10] * $Local_LineFreqs[18]);
				$Global_Line19[10] = $Global_Line19[10] + ($Local_Line19[10] * $Local_LineFreqs[10] * $Local_LineFreqs[19]);
				
				$Global_Line12[11] = $Global_Line12[11] + ($Local_Line12[11] * $Local_LineFreqs[11] * $Local_LineFreqs[12]);
				$Global_Line13[11] = $Global_Line13[11] + ($Local_Line13[11] * $Local_LineFreqs[11] * $Local_LineFreqs[13]);
				$Global_Line14[11] = $Global_Line14[11] + ($Local_Line14[11] * $Local_LineFreqs[11] * $Local_LineFreqs[14]);
				$Global_Line15[11] = $Global_Line15[11] + ($Local_Line15[11] * $Local_LineFreqs[11] * $Local_LineFreqs[15]);
				$Global_Line16[11] = $Global_Line16[11] + ($Local_Line16[11] * $Local_LineFreqs[11] * $Local_LineFreqs[16]);
				$Global_Line17[11] = $Global_Line17[11] + ($Local_Line17[11] * $Local_LineFreqs[11] * $Local_LineFreqs[17]);
				$Global_Line18[11] = $Global_Line18[11] + ($Local_Line18[11] * $Local_LineFreqs[11] * $Local_LineFreqs[18]);
				$Global_Line19[11] = $Global_Line19[11] + ($Local_Line19[11] * $Local_LineFreqs[11] * $Local_LineFreqs[19]);
				
				$Global_Line13[12] = $Global_Line13[12] + ($Local_Line13[12] * $Local_LineFreqs[12] * $Local_LineFreqs[13]);
				$Global_Line14[12] = $Global_Line14[12] + ($Local_Line14[12] * $Local_LineFreqs[12] * $Local_LineFreqs[14]);
				$Global_Line15[12] = $Global_Line15[12] + ($Local_Line15[12] * $Local_LineFreqs[12] * $Local_LineFreqs[15]);
				$Global_Line16[12] = $Global_Line16[12] + ($Local_Line16[12] * $Local_LineFreqs[12] * $Local_LineFreqs[16]);
				$Global_Line17[12] = $Global_Line17[12] + ($Local_Line17[12] * $Local_LineFreqs[12] * $Local_LineFreqs[17]);
				$Global_Line18[12] = $Global_Line18[12] + ($Local_Line18[12] * $Local_LineFreqs[12] * $Local_LineFreqs[18]);
				$Global_Line19[12] = $Global_Line19[12] + ($Local_Line19[12] * $Local_LineFreqs[12] * $Local_LineFreqs[19]);
				
				$Global_Line14[13] = $Global_Line14[13] + ($Local_Line14[13] * $Local_LineFreqs[13] * $Local_LineFreqs[14]);
				$Global_Line15[13] = $Global_Line15[13] + ($Local_Line15[13] * $Local_LineFreqs[13] * $Local_LineFreqs[15]);
				$Global_Line16[13] = $Global_Line16[13] + ($Local_Line16[13] * $Local_LineFreqs[13] * $Local_LineFreqs[16]);
				$Global_Line17[13] = $Global_Line17[13] + ($Local_Line17[13] * $Local_LineFreqs[13] * $Local_LineFreqs[17]);
				$Global_Line18[13] = $Global_Line18[13] + ($Local_Line18[13] * $Local_LineFreqs[13] * $Local_LineFreqs[18]);
				$Global_Line19[13] = $Global_Line19[13] + ($Local_Line19[13] * $Local_LineFreqs[13] * $Local_LineFreqs[19]);
				
				$Global_Line15[14] = $Global_Line15[14] + ($Local_Line15[14] * $Local_LineFreqs[14] * $Local_LineFreqs[15]);
				$Global_Line16[14] = $Global_Line16[14] + ($Local_Line16[14] * $Local_LineFreqs[14] * $Local_LineFreqs[16]);
				$Global_Line17[14] = $Global_Line17[14] + ($Local_Line17[14] * $Local_LineFreqs[14] * $Local_LineFreqs[17]);
				$Global_Line18[14] = $Global_Line18[14] + ($Local_Line18[14] * $Local_LineFreqs[14] * $Local_LineFreqs[18]);
				$Global_Line19[14] = $Global_Line19[14] + ($Local_Line19[14] * $Local_LineFreqs[14] * $Local_LineFreqs[19]);
				
				$Global_Line16[15] = $Global_Line16[15] + ($Local_Line16[15] * $Local_LineFreqs[15] * $Local_LineFreqs[16]);
				$Global_Line17[15] = $Global_Line17[15] + ($Local_Line17[15] * $Local_LineFreqs[15] * $Local_LineFreqs[17]);
				$Global_Line18[15] = $Global_Line18[15] + ($Local_Line18[15] * $Local_LineFreqs[15] * $Local_LineFreqs[18]);
				$Global_Line19[15] = $Global_Line19[15] + ($Local_Line19[15] * $Local_LineFreqs[15] * $Local_LineFreqs[19]);
				
				$Global_Line17[16] = $Global_Line17[16] + ($Local_Line17[16] * $Local_LineFreqs[16] * $Local_LineFreqs[17]);
				$Global_Line18[16] = $Global_Line18[16] + ($Local_Line18[16] * $Local_LineFreqs[16] * $Local_LineFreqs[18]);
				$Global_Line19[16] = $Global_Line19[16] + ($Local_Line19[16] * $Local_LineFreqs[16] * $Local_LineFreqs[19]);
				
				$Global_Line18[17] = $Global_Line18[17] + ($Local_Line18[17] * $Local_LineFreqs[17] * $Local_LineFreqs[18]);
				$Global_Line19[17] = $Global_Line19[17] + ($Local_Line19[17] * $Local_LineFreqs[17] * $Local_LineFreqs[19]);
				
				$Global_Line19[18] = $Global_Line19[18] + ($Local_Line19[18] * $Local_LineFreqs[18] * $Local_LineFreqs[19]);
				
				$Global_LineFreqs[0] = $Global_LineFreqs[0] + $Local_LineFreqs[0];
				$Global_LineFreqs[1] = $Global_LineFreqs[1] + $Local_LineFreqs[1];
				$Global_LineFreqs[2] = $Global_LineFreqs[2] + $Local_LineFreqs[2];
				$Global_LineFreqs[3] = $Global_LineFreqs[3] + $Local_LineFreqs[3];
				$Global_LineFreqs[4] = $Global_LineFreqs[4] + $Local_LineFreqs[4];
				$Global_LineFreqs[5] = $Global_LineFreqs[5] + $Local_LineFreqs[5];
				$Global_LineFreqs[6] = $Global_LineFreqs[6] + $Local_LineFreqs[6];
				$Global_LineFreqs[7] = $Global_LineFreqs[7] + $Local_LineFreqs[7];
				$Global_LineFreqs[8] = $Global_LineFreqs[8] + $Local_LineFreqs[8];
				$Global_LineFreqs[9] = $Global_LineFreqs[9] + $Local_LineFreqs[9];
				$Global_LineFreqs[10] = $Global_LineFreqs[10] + $Local_LineFreqs[10];
				$Global_LineFreqs[11] = $Global_LineFreqs[11] + $Local_LineFreqs[11];
				$Global_LineFreqs[12] = $Global_LineFreqs[12] + $Local_LineFreqs[12];
				$Global_LineFreqs[13] = $Global_LineFreqs[13] + $Local_LineFreqs[13];
				$Global_LineFreqs[14] = $Global_LineFreqs[14] + $Local_LineFreqs[14];
				$Global_LineFreqs[15] = $Global_LineFreqs[15] + $Local_LineFreqs[15];
				$Global_LineFreqs[16] = $Global_LineFreqs[16] + $Local_LineFreqs[16];
				$Global_LineFreqs[17] = $Global_LineFreqs[17] + $Local_LineFreqs[17];
				$Global_LineFreqs[18] = $Global_LineFreqs[18] + $Local_LineFreqs[18];
				$Global_LineFreqs[19] = $Global_LineFreqs[19] + $Local_LineFreqs[19];
				}
				
			} # end for each line of this local file
		
		
		$TotalNumberLines=0;
		close (FROM);
		
		} # end for local files
	
	$Global_Line1[0] = $Global_Line1[0] / $LocalNumberOfFiles; 
	$Global_Line2[0] = $Global_Line2[0] / $LocalNumberOfFiles;
	$Global_Line3[0] = $Global_Line3[0] / $LocalNumberOfFiles;
	$Global_Line4[0] = $Global_Line4[0] / $LocalNumberOfFiles; 
	$Global_Line5[0] = $Global_Line5[0] / $LocalNumberOfFiles; 
	$Global_Line6[0] = $Global_Line6[0] / $LocalNumberOfFiles; 
	$Global_Line7[0] = $Global_Line7[0] / $LocalNumberOfFiles; 
	$Global_Line8[0] = $Global_Line8[0] / $LocalNumberOfFiles; 
	$Global_Line9[0] = $Global_Line9[0] / $LocalNumberOfFiles; 
	$Global_Line10[0] = $Global_Line10[0] / $LocalNumberOfFiles; 
	$Global_Line11[0] = $Global_Line11[0] / $LocalNumberOfFiles; 
	$Global_Line12[0] = $Global_Line12[0] / $LocalNumberOfFiles; 
	$Global_Line13[0] = $Global_Line13[0] / $LocalNumberOfFiles; 
	$Global_Line14[0] = $Global_Line14[0] / $LocalNumberOfFiles; 
	$Global_Line15[0] = $Global_Line15[0] / $LocalNumberOfFiles; 
	$Global_Line16[0] = $Global_Line16[0] / $LocalNumberOfFiles; 
	$Global_Line17[0] = $Global_Line17[0] / $LocalNumberOfFiles; 
	$Global_Line18[0] = $Global_Line18[0] / $LocalNumberOfFiles; 
	$Global_Line19[0] = $Global_Line19[0] / $LocalNumberOfFiles; 
	
	$Global_Line2[1] = $Global_Line2[1] / $LocalNumberOfFiles; 
	$Global_Line3[1] = $Global_Line3[1] / $LocalNumberOfFiles; 
	$Global_Line4[1] = $Global_Line4[1] / $LocalNumberOfFiles; 
	$Global_Line5[1] = $Global_Line5[1] / $LocalNumberOfFiles; 
	$Global_Line6[1] = $Global_Line6[1] / $LocalNumberOfFiles; 
	$Global_Line7[1] = $Global_Line7[1] / $LocalNumberOfFiles; 
	$Global_Line8[1] = $Global_Line8[1] / $LocalNumberOfFiles; 
	$Global_Line9[1] = $Global_Line9[1] / $LocalNumberOfFiles; 
	$Global_Line10[1] = $Global_Line10[1] / $LocalNumberOfFiles; 
	$Global_Line11[1] = $Global_Line11[1] / $LocalNumberOfFiles;
	$Global_Line12[1] = $Global_Line12[1] / $LocalNumberOfFiles;  
	$Global_Line13[1] = $Global_Line13[1] / $LocalNumberOfFiles; 
	$Global_Line14[1] = $Global_Line14[1] / $LocalNumberOfFiles; 
	$Global_Line15[1] = $Global_Line15[1] / $LocalNumberOfFiles; 
	$Global_Line16[1] = $Global_Line16[1] / $LocalNumberOfFiles; 
	$Global_Line17[1] = $Global_Line17[1] / $LocalNumberOfFiles; 
	$Global_Line18[1] = $Global_Line18[1] / $LocalNumberOfFiles; 
	$Global_Line19[1] = $Global_Line19[1] / $LocalNumberOfFiles; 
	
	$Global_Line3[2] = $Global_Line3[2] / $LocalNumberOfFiles; 
	$Global_Line4[2] = $Global_Line4[2] / $LocalNumberOfFiles; 
	$Global_Line5[2] = $Global_Line5[2] / $LocalNumberOfFiles; 
	$Global_Line6[2] = $Global_Line6[2] / $LocalNumberOfFiles; 
	$Global_Line7[2] = $Global_Line7[2] / $LocalNumberOfFiles; 
	$Global_Line8[2] = $Global_Line8[2] / $LocalNumberOfFiles; 
	$Global_Line9[2] = $Global_Line9[2] / $LocalNumberOfFiles; 
	$Global_Line10[2] = $Global_Line10[2] / $LocalNumberOfFiles; 
	$Global_Line11[2] = $Global_Line11[2] / $LocalNumberOfFiles; 
	$Global_Line12[2] = $Global_Line12[2] / $LocalNumberOfFiles; 
	$Global_Line13[2] = $Global_Line13[2] / $LocalNumberOfFiles; 
	$Global_Line14[2] = $Global_Line14[2] / $LocalNumberOfFiles; 
	$Global_Line15[2] = $Global_Line15[2] / $LocalNumberOfFiles; 
	$Global_Line16[2] = $Global_Line16[2] / $LocalNumberOfFiles; 
	$Global_Line17[2] = $Global_Line17[2] / $LocalNumberOfFiles; 
	$Global_Line18[2] = $Global_Line18[2] / $LocalNumberOfFiles; 
	$Global_Line19[2] = $Global_Line19[2] / $LocalNumberOfFiles;
	
	$Global_Line4[3] = $Global_Line4[3] / $LocalNumberOfFiles;  
	$Global_Line5[3] = $Global_Line5[3] / $LocalNumberOfFiles; 
	$Global_Line6[3] = $Global_Line6[3] / $LocalNumberOfFiles; 
	$Global_Line7[3] = $Global_Line7[3] / $LocalNumberOfFiles;  
	$Global_Line8[3] = $Global_Line8[3] / $LocalNumberOfFiles;
	$Global_Line9[3] = $Global_Line9[3] / $LocalNumberOfFiles;
	$Global_Line10[3] = $Global_Line10[3] / $LocalNumberOfFiles; 
	$Global_Line11[3] = $Global_Line11[3] / $LocalNumberOfFiles; 
	$Global_Line12[3] = $Global_Line12[3] / $LocalNumberOfFiles;  
	$Global_Line13[3] = $Global_Line13[3] / $LocalNumberOfFiles;  
	$Global_Line14[3] = $Global_Line14[3] / $LocalNumberOfFiles;  
	$Global_Line15[3] = $Global_Line15[3] / $LocalNumberOfFiles;  
	$Global_Line16[3] = $Global_Line16[3] / $LocalNumberOfFiles; 
	$Global_Line17[3] = $Global_Line17[3] / $LocalNumberOfFiles;  
	$Global_Line18[3] = $Global_Line18[3] / $LocalNumberOfFiles; 
	$Global_Line19[3] = $Global_Line19[3] / $LocalNumberOfFiles; 
	
	$Global_Line5[4] = $Global_Line5[4] / $LocalNumberOfFiles; 
	$Global_Line6[4] = $Global_Line6[4] / $LocalNumberOfFiles;  
	$Global_Line7[4] = $Global_Line7[4] / $LocalNumberOfFiles; 
	$Global_Line8[4] = $Global_Line8[4] / $LocalNumberOfFiles;  
	$Global_Line9[4] = $Global_Line9[4] / $LocalNumberOfFiles; 
	$Global_Line10[4] = $Global_Line10[4] / $LocalNumberOfFiles; 
	$Global_Line11[4] = $Global_Line11[4] / $LocalNumberOfFiles; 
	$Global_Line12[4] = $Global_Line12[4] / $LocalNumberOfFiles; 
	$Global_Line13[4] = $Global_Line13[4] / $LocalNumberOfFiles;  
	$Global_Line14[4] = $Global_Line14[4] / $LocalNumberOfFiles; 
	$Global_Line15[4] = $Global_Line15[4] / $LocalNumberOfFiles;  
	$Global_Line16[4] = $Global_Line16[4] / $LocalNumberOfFiles; 
	$Global_Line17[4] = $Global_Line17[4] / $LocalNumberOfFiles;  
	$Global_Line18[4] = $Global_Line18[4] / $LocalNumberOfFiles;  
	$Global_Line19[4] = $Global_Line19[4] / $LocalNumberOfFiles; 
	
	$Global_Line6[5] = $Global_Line6[5] / $LocalNumberOfFiles; 
	$Global_Line7[5] = $Global_Line7[5] / $LocalNumberOfFiles; 
	$Global_Line8[5] = $Global_Line8[5] / $LocalNumberOfFiles; 
	$Global_Line9[5] = $Global_Line9[5] / $LocalNumberOfFiles; 
	$Global_Line10[5] = $Global_Line10[5] / $LocalNumberOfFiles; 
	$Global_Line11[5] = $Global_Line11[5] / $LocalNumberOfFiles; 
	$Global_Line12[5] = $Global_Line12[5] / $LocalNumberOfFiles; 
	$Global_Line13[5] = $Global_Line13[5] / $LocalNumberOfFiles; 
	$Global_Line14[5] = $Global_Line14[5] / $LocalNumberOfFiles; 
	$Global_Line15[5] = $Global_Line15[5] / $LocalNumberOfFiles; 
	$Global_Line16[5] = $Global_Line16[5] / $LocalNumberOfFiles; 
	$Global_Line17[5] = $Global_Line17[5] / $LocalNumberOfFiles; 
	$Global_Line18[5] = $Global_Line18[5] / $LocalNumberOfFiles; 
	$Global_Line19[5] = $Global_Line19[5] / $LocalNumberOfFiles; 
	
	$Global_Line7[6] = $Global_Line7[6] / $LocalNumberOfFiles;  
	$Global_Line8[6] = $Global_Line8[6] / $LocalNumberOfFiles;  
	$Global_Line9[6] = $Global_Line9[6] / $LocalNumberOfFiles;  
	$Global_Line10[6] = $Global_Line10[6] / $LocalNumberOfFiles;  
	$Global_Line11[6] = $Global_Line11[6] / $LocalNumberOfFiles;  
	$Global_Line12[6] = $Global_Line12[6] / $LocalNumberOfFiles;  
	$Global_Line13[6] = $Global_Line13[6] / $LocalNumberOfFiles; 
	$Global_Line14[6] = $Global_Line14[6] / $LocalNumberOfFiles; 
	$Global_Line15[6] = $Global_Line15[6] / $LocalNumberOfFiles;  
	$Global_Line16[6] = $Global_Line16[6] / $LocalNumberOfFiles;  
	$Global_Line17[6] = $Global_Line17[6] / $LocalNumberOfFiles;  
	$Global_Line18[6] = $Global_Line18[6] / $LocalNumberOfFiles;  
	$Global_Line19[6] = $Global_Line19[6] / $LocalNumberOfFiles; 
	
	$Global_Line8[7] = $Global_Line8[7] / $LocalNumberOfFiles; 
	$Global_Line9[7] = $Global_Line9[7] / $LocalNumberOfFiles; 
	$Global_Line10[7] = $Global_Line10[7] / $LocalNumberOfFiles; 
	$Global_Line11[7] = $Global_Line11[7] / $LocalNumberOfFiles; 
	$Global_Line12[7] = $Global_Line12[7] / $LocalNumberOfFiles; 
	$Global_Line13[7] = $Global_Line13[7] / $LocalNumberOfFiles; 
	$Global_Line14[7] = $Global_Line14[7] / $LocalNumberOfFiles; 
	$Global_Line15[7] = $Global_Line15[7] / $LocalNumberOfFiles; 
	$Global_Line16[7] = $Global_Line16[7] / $LocalNumberOfFiles; 
	$Global_Line17[7] = $Global_Line17[7] / $LocalNumberOfFiles; 
	$Global_Line18[7] = $Global_Line18[7] / $LocalNumberOfFiles; 
	$Global_Line19[7] = $Global_Line19[7] / $LocalNumberOfFiles; 
	
	$Global_Line9[8] = $Global_Line9[8] / $LocalNumberOfFiles; 
	$Global_Line10[8] = $Global_Line10[8] / $LocalNumberOfFiles; 
	$Global_Line11[8] = $Global_Line11[8] / $LocalNumberOfFiles; 
	$Global_Line12[8] = $Global_Line12[8] / $LocalNumberOfFiles; 
	$Global_Line13[8] = $Global_Line13[8] / $LocalNumberOfFiles; 
	$Global_Line14[8] = $Global_Line14[8] / $LocalNumberOfFiles; 
	$Global_Line15[8] = $Global_Line15[8] / $LocalNumberOfFiles; 
	$Global_Line16[8] = $Global_Line16[8] / $LocalNumberOfFiles; 
	$Global_Line17[8] = $Global_Line17[8] / $LocalNumberOfFiles; 
	$Global_Line18[8] = $Global_Line18[8] / $LocalNumberOfFiles;  
	$Global_Line19[8] = $Global_Line19[8] / $LocalNumberOfFiles; 
	
	$Global_Line10[9] = $Global_Line10[9] / $LocalNumberOfFiles; 
	$Global_Line11[9] = $Global_Line11[9] / $LocalNumberOfFiles; 
	$Global_Line12[9] = $Global_Line12[9] / $LocalNumberOfFiles; 
	$Global_Line13[9] = $Global_Line13[9] / $LocalNumberOfFiles; 
	$Global_Line14[9] = $Global_Line14[9] / $LocalNumberOfFiles; 
	$Global_Line15[9] = $Global_Line15[9] / $LocalNumberOfFiles; 
	$Global_Line16[9] = $Global_Line16[9] / $LocalNumberOfFiles; 
	$Global_Line17[9] = $Global_Line17[9] / $LocalNumberOfFiles; 
	$Global_Line18[9] = $Global_Line18[9] / $LocalNumberOfFiles; 
	$Global_Line19[9] = $Global_Line19[9] / $LocalNumberOfFiles; 
	
	$Global_Line11[10] = $Global_Line11[10] / $LocalNumberOfFiles;  
	$Global_Line12[10] = $Global_Line12[10] / $LocalNumberOfFiles;  
	$Global_Line13[10] = $Global_Line13[10] / $LocalNumberOfFiles;  
	$Global_Line14[10] = $Global_Line14[10] / $LocalNumberOfFiles;  
	$Global_Line15[10] = $Global_Line15[10] / $LocalNumberOfFiles;  
	$Global_Line16[10] = $Global_Line16[10] / $LocalNumberOfFiles;  
	$Global_Line17[10] = $Global_Line17[10] / $LocalNumberOfFiles;  
	$Global_Line18[10] = $Global_Line18[10] / $LocalNumberOfFiles; 
	$Global_Line19[10] = $Global_Line19[10] / $LocalNumberOfFiles; 
	
	$Global_Line12[11] = $Global_Line12[11] / $LocalNumberOfFiles; 
	$Global_Line13[11] = $Global_Line13[11] / $LocalNumberOfFiles; 
	$Global_Line14[11] = $Global_Line14[11] / $LocalNumberOfFiles; 
	$Global_Line15[11] = $Global_Line15[11] / $LocalNumberOfFiles; 
	$Global_Line16[11] = $Global_Line16[11] / $LocalNumberOfFiles; 
	$Global_Line17[11] = $Global_Line17[11] / $LocalNumberOfFiles;
	$Global_Line18[11] = $Global_Line18[11] / $LocalNumberOfFiles; 
	$Global_Line19[11] = $Global_Line19[11] / $LocalNumberOfFiles; 
	
	$Global_Line13[12] = $Global_Line13[12] / $LocalNumberOfFiles; 
	$Global_Line14[12] = $Global_Line14[12] / $LocalNumberOfFiles; 
	$Global_Line15[12] = $Global_Line15[12] / $LocalNumberOfFiles; 
	$Global_Line16[12] = $Global_Line16[12] / $LocalNumberOfFiles; 
	$Global_Line17[12] = $Global_Line17[12] / $LocalNumberOfFiles; 
	$Global_Line18[12] = $Global_Line18[12] / $LocalNumberOfFiles; 
	$Global_Line19[12] = $Global_Line19[12] / $LocalNumberOfFiles; 
	
	$Global_Line14[13] = $Global_Line14[13] / $LocalNumberOfFiles; 
	$Global_Line15[13] = $Global_Line15[13] / $LocalNumberOfFiles; 
	$Global_Line16[13] = $Global_Line16[13] / $LocalNumberOfFiles; 
	$Global_Line17[13] = $Global_Line17[13] / $LocalNumberOfFiles; 
	$Global_Line18[13] = $Global_Line18[13] / $LocalNumberOfFiles; 
	$Global_Line19[13] = $Global_Line19[13] / $LocalNumberOfFiles; 
	
	$Global_Line15[14] = $Global_Line15[14] / $LocalNumberOfFiles; 
	$Global_Line16[14] = $Global_Line16[14] / $LocalNumberOfFiles; 
	$Global_Line17[14] = $Global_Line17[14] / $LocalNumberOfFiles; 
	$Global_Line18[14] = $Global_Line18[14] / $LocalNumberOfFiles; 
	$Global_Line19[14] = $Global_Line19[14] / $LocalNumberOfFiles; 
	
	$Global_Line16[15] = $Global_Line16[15] / $LocalNumberOfFiles; 
	$Global_Line17[15] = $Global_Line17[15] / $LocalNumberOfFiles; 
	$Global_Line18[15] = $Global_Line18[15] / $LocalNumberOfFiles; 
	$Global_Line19[15] = $Global_Line19[15] / $LocalNumberOfFiles; 
	
	$Global_Line17[16] = $Global_Line17[16] / $LocalNumberOfFiles;  
	$Global_Line18[16] = $Global_Line18[16] / $LocalNumberOfFiles;  
	$Global_Line19[16] = $Global_Line19[16] / $LocalNumberOfFiles; 
	
	$Global_Line18[17] = $Global_Line18[17] / $LocalNumberOfFiles; 
	$Global_Line19[17] = $Global_Line19[17] / $LocalNumberOfFiles; 
	
	$Global_Line19[18] = $Global_Line19[18] / $LocalNumberOfFiles; 

	
	$Global_LineFreqs[0] = $Global_LineFreqs[0] / $LocalNumberOfFiles;
	$Global_LineFreqs[1] = $Global_LineFreqs[1] / $LocalNumberOfFiles;
	$Global_LineFreqs[2] = $Global_LineFreqs[2] / $LocalNumberOfFiles;
	$Global_LineFreqs[3] = $Global_LineFreqs[3] / $LocalNumberOfFiles;
	$Global_LineFreqs[4] = $Global_LineFreqs[4] / $LocalNumberOfFiles;
	$Global_LineFreqs[5] = $Global_LineFreqs[5] / $LocalNumberOfFiles;
	$Global_LineFreqs[6] = $Global_LineFreqs[6] / $LocalNumberOfFiles;
	$Global_LineFreqs[7] = $Global_LineFreqs[7] / $LocalNumberOfFiles;
	$Global_LineFreqs[8] = $Global_LineFreqs[8] / $LocalNumberOfFiles;
	$Global_LineFreqs[9] = $Global_LineFreqs[9] / $LocalNumberOfFiles;
	$Global_LineFreqs[10] = $Global_LineFreqs[10] / $LocalNumberOfFiles;
	$Global_LineFreqs[11] = $Global_LineFreqs[11] / $LocalNumberOfFiles;
	$Global_LineFreqs[12] = $Global_LineFreqs[12] / $LocalNumberOfFiles;
	$Global_LineFreqs[13] = $Global_LineFreqs[13] / $LocalNumberOfFiles;
	$Global_LineFreqs[14] = $Global_LineFreqs[14] / $LocalNumberOfFiles;
	$Global_LineFreqs[15] = $Global_LineFreqs[15] / $LocalNumberOfFiles;
	$Global_LineFreqs[16] = $Global_LineFreqs[16] / $LocalNumberOfFiles;
	$Global_LineFreqs[17] = $Global_LineFreqs[17] / $LocalNumberOfFiles;
	$Global_LineFreqs[18] = $Global_LineFreqs[18] / $LocalNumberOfFiles;
	$Global_LineFreqs[19] = $Global_LineFreqs[19] / $LocalNumberOfFiles;
	
	
	$Global_Line1[0] = $Global_Line1[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[1]); 
	$Global_Line2[0] = $Global_Line2[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[2]);
	$Global_Line3[0] = $Global_Line3[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[3]);
	$Global_Line4[0] = $Global_Line4[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[4]); 
	$Global_Line5[0] = $Global_Line5[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[5]); 
	$Global_Line6[0] = $Global_Line6[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[6]); 
	$Global_Line7[0] = $Global_Line7[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[7]); 
	$Global_Line8[0] = $Global_Line8[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[8]); 
	$Global_Line9[0] = $Global_Line9[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[9]); 
	$Global_Line10[0] = $Global_Line10[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[10]); 
	$Global_Line11[0] = $Global_Line11[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[11]); 
	$Global_Line12[0] = $Global_Line12[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[12]); 
	$Global_Line13[0] = $Global_Line13[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[13]); 
	$Global_Line14[0] = $Global_Line14[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[14]); 
	$Global_Line15[0] = $Global_Line15[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[15]); 
	$Global_Line16[0] = $Global_Line16[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[16]); 
	$Global_Line17[0] = $Global_Line17[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[17]); 
	$Global_Line18[0] = $Global_Line18[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[18]); 
	$Global_Line19[0] = $Global_Line19[0] / ($Global_LineFreqs[0] * $Global_LineFreqs[19]); 
	
	$Global_Line2[1] = $Global_Line2[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[2]);
	$Global_Line3[1] = $Global_Line3[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[3]);
	$Global_Line4[1] = $Global_Line4[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[4]); 
	$Global_Line5[1] = $Global_Line5[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[5]); 
	$Global_Line6[1] = $Global_Line6[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[6]); 
	$Global_Line7[1] = $Global_Line7[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[7]); 
	$Global_Line8[1] = $Global_Line8[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[8]); 
	$Global_Line9[1] = $Global_Line9[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[9]); 
	$Global_Line10[1] = $Global_Line10[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[10]); 
	$Global_Line11[1] = $Global_Line11[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[11]); 
	$Global_Line12[1] = $Global_Line12[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[12]); 
	$Global_Line13[1] = $Global_Line13[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[13]); 
	$Global_Line14[1] = $Global_Line14[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[14]); 
	$Global_Line15[1] = $Global_Line15[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[15]); 
	$Global_Line16[1] = $Global_Line16[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[16]); 
	$Global_Line17[1] = $Global_Line17[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[17]); 
	$Global_Line18[1] = $Global_Line18[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[18]); 
	$Global_Line19[1] = $Global_Line19[1] / ($Global_LineFreqs[1] * $Global_LineFreqs[19]);
	
	$Global_Line3[2] = $Global_Line3[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[3]);
	$Global_Line4[2] = $Global_Line4[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[4]); 
	$Global_Line5[2] = $Global_Line5[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[5]); 
	$Global_Line6[2] = $Global_Line6[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[6]); 
	$Global_Line7[2] = $Global_Line7[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[7]); 
	$Global_Line8[2] = $Global_Line8[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[8]); 
	$Global_Line9[2] = $Global_Line9[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[9]); 
	$Global_Line10[2] = $Global_Line10[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[10]); 
	$Global_Line11[2] = $Global_Line11[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[11]); 
	$Global_Line12[2] = $Global_Line12[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[12]); 
	$Global_Line13[2] = $Global_Line13[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[13]); 
	$Global_Line14[2] = $Global_Line14[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[14]); 
	$Global_Line15[2] = $Global_Line15[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[15]); 
	$Global_Line16[2] = $Global_Line16[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[16]); 
	$Global_Line17[2] = $Global_Line17[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[17]); 
	$Global_Line18[2] = $Global_Line18[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[18]); 
	$Global_Line19[2] = $Global_Line19[2] / ($Global_LineFreqs[2] * $Global_LineFreqs[19]);
	
	$Global_Line4[3] = $Global_Line4[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[4]); 
	$Global_Line5[3] = $Global_Line5[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[5]); 
	$Global_Line6[3] = $Global_Line6[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[6]); 
	$Global_Line7[3] = $Global_Line7[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[7]); 
	$Global_Line8[3] = $Global_Line8[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[8]); 
	$Global_Line9[3] = $Global_Line9[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[9]); 
	$Global_Line10[3] = $Global_Line10[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[10]); 
	$Global_Line11[3] = $Global_Line11[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[11]); 
	$Global_Line12[3] = $Global_Line12[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[12]); 
	$Global_Line13[3] = $Global_Line13[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[13]); 
	$Global_Line14[3] = $Global_Line14[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[14]); 
	$Global_Line15[3] = $Global_Line15[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[15]); 
	$Global_Line16[3] = $Global_Line16[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[16]); 
	$Global_Line17[3] = $Global_Line17[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[17]); 
	$Global_Line18[3] = $Global_Line18[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[18]); 
	$Global_Line19[3] = $Global_Line19[3] / ($Global_LineFreqs[3] * $Global_LineFreqs[19]);
	
	$Global_Line5[4] = $Global_Line5[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[5]); 
	$Global_Line6[4] = $Global_Line6[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[6]); 
	$Global_Line7[4] = $Global_Line7[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[7]); 
	$Global_Line8[4] = $Global_Line8[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[8]); 
	$Global_Line9[4] = $Global_Line9[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[9]); 
	$Global_Line10[4] = $Global_Line10[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[10]); 
	$Global_Line11[4] = $Global_Line11[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[11]); 
	$Global_Line12[4] = $Global_Line12[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[12]); 
	$Global_Line13[4] = $Global_Line13[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[13]); 
	$Global_Line14[4] = $Global_Line14[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[14]); 
	$Global_Line15[4] = $Global_Line15[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[15]); 
	$Global_Line16[4] = $Global_Line16[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[16]); 
	$Global_Line17[4] = $Global_Line17[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[17]); 
	$Global_Line18[4] = $Global_Line18[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[18]); 
	$Global_Line19[4] = $Global_Line19[4] / ($Global_LineFreqs[4] * $Global_LineFreqs[19]);
	
	$Global_Line6[5] = $Global_Line6[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[6]); 
	$Global_Line7[5] = $Global_Line7[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[7]); 
	$Global_Line8[5] = $Global_Line8[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[8]); 
	$Global_Line9[5] = $Global_Line9[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[9]); 
	$Global_Line10[5] = $Global_Line10[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[10]); 
	$Global_Line11[5] = $Global_Line11[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[11]); 
	$Global_Line12[5] = $Global_Line12[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[12]); 
	$Global_Line13[5] = $Global_Line13[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[13]); 
	$Global_Line14[5] = $Global_Line14[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[14]); 
	$Global_Line15[5] = $Global_Line15[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[15]); 
	$Global_Line16[5] = $Global_Line16[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[16]); 
	$Global_Line17[5] = $Global_Line17[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[17]); 
	$Global_Line18[5] = $Global_Line18[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[18]); 
	$Global_Line19[5] = $Global_Line19[5] / ($Global_LineFreqs[5] * $Global_LineFreqs[19]);
	
	$Global_Line7[6] = $Global_Line7[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[7]); 
	$Global_Line8[6] = $Global_Line8[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[8]); 
	$Global_Line9[6] = $Global_Line9[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[9]); 
	$Global_Line10[6] = $Global_Line10[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[10]); 
	$Global_Line11[6] = $Global_Line11[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[11]); 
	$Global_Line12[6] = $Global_Line12[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[12]); 
	$Global_Line13[6] = $Global_Line13[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[13]); 
	$Global_Line14[6] = $Global_Line14[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[14]); 
	$Global_Line15[6] = $Global_Line15[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[15]); 
	$Global_Line16[6] = $Global_Line16[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[16]); 
	$Global_Line17[6] = $Global_Line17[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[17]); 
	$Global_Line18[6] = $Global_Line18[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[18]); 
	$Global_Line19[6] = $Global_Line19[6] / ($Global_LineFreqs[6] * $Global_LineFreqs[19]);
	
	$Global_Line8[7] = $Global_Line8[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[8]); 
	$Global_Line9[7] = $Global_Line9[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[9]); 
	$Global_Line10[7] = $Global_Line10[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[10]); 
	$Global_Line11[7] = $Global_Line11[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[11]); 
	$Global_Line12[7] = $Global_Line12[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[12]); 
	$Global_Line13[7] = $Global_Line13[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[13]); 
	$Global_Line14[7] = $Global_Line14[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[14]); 
	$Global_Line15[7] = $Global_Line15[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[15]); 
	$Global_Line16[7] = $Global_Line16[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[16]); 
	$Global_Line17[7] = $Global_Line17[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[17]); 
	$Global_Line18[7] = $Global_Line18[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[18]); 
	$Global_Line19[7] = $Global_Line19[7] / ($Global_LineFreqs[7] * $Global_LineFreqs[19]);
	
	$Global_Line9[8] = $Global_Line9[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[9]); 
	$Global_Line10[8] = $Global_Line10[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[10]); 
	$Global_Line11[8] = $Global_Line11[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[11]); 
	$Global_Line12[8] = $Global_Line12[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[12]); 
	$Global_Line13[8] = $Global_Line13[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[13]); 
	$Global_Line14[8] = $Global_Line14[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[14]); 
	$Global_Line15[8] = $Global_Line15[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[15]); 
	$Global_Line16[8] = $Global_Line16[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[16]); 
	$Global_Line17[8] = $Global_Line17[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[17]); 
	$Global_Line18[8] = $Global_Line18[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[18]); 
	$Global_Line19[8] = $Global_Line19[8] / ($Global_LineFreqs[8] * $Global_LineFreqs[19]);
	
	$Global_Line10[9] = $Global_Line10[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[10]); 
	$Global_Line11[9] = $Global_Line11[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[11]); 
	$Global_Line12[9] = $Global_Line12[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[12]); 
	$Global_Line13[9] = $Global_Line13[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[13]); 
	$Global_Line14[9] = $Global_Line14[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[14]); 
	$Global_Line15[9] = $Global_Line15[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[15]); 
	$Global_Line16[9] = $Global_Line16[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[16]); 
	$Global_Line17[9] = $Global_Line17[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[17]); 
	$Global_Line18[9] = $Global_Line18[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[18]); 
	$Global_Line19[9] = $Global_Line19[9] / ($Global_LineFreqs[9] * $Global_LineFreqs[19]);
	
	$Global_Line11[10] = $Global_Line11[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[11]); 
	$Global_Line12[10] = $Global_Line12[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[12]); 
	$Global_Line13[10] = $Global_Line13[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[13]); 
	$Global_Line14[10] = $Global_Line14[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[14]); 
	$Global_Line15[10] = $Global_Line15[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[15]); 
	$Global_Line16[10] = $Global_Line16[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[16]); 
	$Global_Line17[10] = $Global_Line17[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[17]); 
	$Global_Line18[10] = $Global_Line18[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[18]); 
	$Global_Line19[10] = $Global_Line19[10] / ($Global_LineFreqs[10] * $Global_LineFreqs[19]);
	
	$Global_Line12[11] = $Global_Line12[11] / ($Global_LineFreqs[11] * $Global_LineFreqs[12]); 
	$Global_Line13[11] = $Global_Line13[11] / ($Global_LineFreqs[11] * $Global_LineFreqs[13]); 
	$Global_Line14[11] = $Global_Line14[11] / ($Global_LineFreqs[11] * $Global_LineFreqs[14]); 
	$Global_Line15[11] = $Global_Line15[11] / ($Global_LineFreqs[11] * $Global_LineFreqs[15]); 
	$Global_Line16[11] = $Global_Line16[11] / ($Global_LineFreqs[11] * $Global_LineFreqs[16]); 
	$Global_Line17[11] = $Global_Line17[11] / ($Global_LineFreqs[11] * $Global_LineFreqs[17]); 
	$Global_Line18[11] = $Global_Line18[11] / ($Global_LineFreqs[11] * $Global_LineFreqs[18]); 
	$Global_Line19[11] = $Global_Line19[11] / ($Global_LineFreqs[11] * $Global_LineFreqs[19]);
	
	$Global_Line13[12] = $Global_Line13[12] / ($Global_LineFreqs[12] * $Global_LineFreqs[13]); 
	$Global_Line14[12] = $Global_Line14[12] / ($Global_LineFreqs[12] * $Global_LineFreqs[14]); 
	$Global_Line15[12] = $Global_Line15[12] / ($Global_LineFreqs[12] * $Global_LineFreqs[15]); 
	$Global_Line16[12] = $Global_Line16[12] / ($Global_LineFreqs[12] * $Global_LineFreqs[16]); 
	$Global_Line17[12] = $Global_Line17[12] / ($Global_LineFreqs[12] * $Global_LineFreqs[17]); 
	$Global_Line18[12] = $Global_Line18[12] / ($Global_LineFreqs[12] * $Global_LineFreqs[18]); 
	$Global_Line19[12] = $Global_Line19[12] / ($Global_LineFreqs[12] * $Global_LineFreqs[19]);
	
	$Global_Line14[13] = $Global_Line14[13] / ($Global_LineFreqs[13] * $Global_LineFreqs[14]); 
	$Global_Line15[13] = $Global_Line15[13] / ($Global_LineFreqs[13] * $Global_LineFreqs[15]); 
	$Global_Line16[13] = $Global_Line16[13] / ($Global_LineFreqs[13] * $Global_LineFreqs[16]); 
	$Global_Line17[13] = $Global_Line17[13] / ($Global_LineFreqs[13] * $Global_LineFreqs[17]); 
	$Global_Line18[13] = $Global_Line18[13] / ($Global_LineFreqs[13] * $Global_LineFreqs[18]); 
	$Global_Line19[13] = $Global_Line19[13] / ($Global_LineFreqs[13] * $Global_LineFreqs[19]);
	
	$Global_Line15[14] = $Global_Line15[14] / ($Global_LineFreqs[14] * $Global_LineFreqs[15]); 
	$Global_Line16[14] = $Global_Line16[14] / ($Global_LineFreqs[14] * $Global_LineFreqs[16]); 
	$Global_Line17[14] = $Global_Line17[14] / ($Global_LineFreqs[14] * $Global_LineFreqs[17]); 
	$Global_Line18[14] = $Global_Line18[14] / ($Global_LineFreqs[14] * $Global_LineFreqs[18]); 
	$Global_Line19[14] = $Global_Line19[14] / ($Global_LineFreqs[14] * $Global_LineFreqs[19]);
	
	$Global_Line16[15] = $Global_Line16[15] / ($Global_LineFreqs[15] * $Global_LineFreqs[16]); 
	$Global_Line17[15] = $Global_Line17[15] / ($Global_LineFreqs[15] * $Global_LineFreqs[17]); 
	$Global_Line18[15] = $Global_Line18[15] / ($Global_LineFreqs[15] * $Global_LineFreqs[18]); 
	$Global_Line19[15] = $Global_Line19[15] / ($Global_LineFreqs[15] * $Global_LineFreqs[19]);
	
	$Global_Line17[16] = $Global_Line17[16] / ($Global_LineFreqs[16] * $Global_LineFreqs[17]); 
	$Global_Line18[16] = $Global_Line18[16] / ($Global_LineFreqs[16] * $Global_LineFreqs[18]); 
	$Global_Line19[16] = $Global_Line19[16] / ($Global_LineFreqs[16] * $Global_LineFreqs[19]);
	
	$Global_Line18[17] = $Global_Line18[17] / ($Global_LineFreqs[17] * $Global_LineFreqs[18]); 
	$Global_Line19[17] = $Global_Line19[17] / ($Global_LineFreqs[17] * $Global_LineFreqs[19]);
	
	$Global_Line19[18] = $Global_Line19[18] / ($Global_LineFreqs[18] * $Global_LineFreqs[19]);


#	my $num_3dec = sprintf '%.3f', $GlobalFreqs_value[$CCC];
	$Global_Line1[0] = sprintf '%.4f', $Global_Line1[0];
	$Global_Line2[0] = sprintf '%.4f', $Global_Line2[0];
	$Global_Line3[0] = sprintf '%.4f', $Global_Line3[0];
	$Global_Line4[0] = sprintf '%.4f', $Global_Line4[0];
	$Global_Line5[0] = sprintf '%.4f', $Global_Line5[0];
	$Global_Line6[0] = sprintf '%.4f', $Global_Line6[0];
	$Global_Line7[0] = sprintf '%.4f', $Global_Line7[0];
	$Global_Line8[0] = sprintf '%.4f', $Global_Line8[0];
	$Global_Line9[0] = sprintf '%.4f', $Global_Line9[0];
	$Global_Line10[0] = sprintf '%.4f', $Global_Line10[0];
	$Global_Line11[0] = sprintf '%.4f', $Global_Line11[0];
	$Global_Line12[0] = sprintf '%.4f', $Global_Line12[0];
	$Global_Line13[0] = sprintf '%.4f', $Global_Line13[0];
	$Global_Line14[0] = sprintf '%.4f', $Global_Line14[0];
	$Global_Line15[0] = sprintf '%.4f', $Global_Line15[0];
	$Global_Line16[0] = sprintf '%.4f', $Global_Line16[0];
	$Global_Line17[0] = sprintf '%.4f', $Global_Line17[0];
	$Global_Line18[0] = sprintf '%.4f', $Global_Line18[0];
	$Global_Line19[0] = sprintf '%.4f', $Global_Line19[0];
	
	$Global_Line2[1] = sprintf '%.4f', $Global_Line2[1];
	$Global_Line3[1] = sprintf '%.4f', $Global_Line3[1];
	$Global_Line4[1] = sprintf '%.4f', $Global_Line4[1];
	$Global_Line5[1] = sprintf '%.4f', $Global_Line5[1];
	$Global_Line6[1] = sprintf '%.4f', $Global_Line6[1];
	$Global_Line7[1] = sprintf '%.4f', $Global_Line7[1];
	$Global_Line8[1] = sprintf '%.4f', $Global_Line8[1];
	$Global_Line9[1] = sprintf '%.4f', $Global_Line9[1];
	$Global_Line10[1] = sprintf '%.4f', $Global_Line10[1];
	$Global_Line11[1] = sprintf '%.4f', $Global_Line11[1];
	$Global_Line12[1] = sprintf '%.4f', $Global_Line12[1];
	$Global_Line13[1] = sprintf '%.4f', $Global_Line13[1];
	$Global_Line14[1] = sprintf '%.4f', $Global_Line14[1];
	$Global_Line15[1] = sprintf '%.4f', $Global_Line15[1];
	$Global_Line16[1] = sprintf '%.4f', $Global_Line16[1];
	$Global_Line17[1] = sprintf '%.4f', $Global_Line17[1];
	$Global_Line18[1] = sprintf '%.4f', $Global_Line18[1];
	$Global_Line19[1] = sprintf '%.4f', $Global_Line19[1];
	
	$Global_Line3[2] = sprintf '%.4f', $Global_Line3[2];
	$Global_Line4[2] = sprintf '%.4f', $Global_Line4[2];
	$Global_Line5[2] = sprintf '%.4f', $Global_Line5[2];
	$Global_Line6[2] = sprintf '%.4f', $Global_Line6[2];
	$Global_Line7[2] = sprintf '%.4f', $Global_Line7[2];
	$Global_Line8[2] = sprintf '%.4f', $Global_Line8[2];
	$Global_Line9[2] = sprintf '%.4f', $Global_Line9[2];
	$Global_Line10[2] = sprintf '%.4f', $Global_Line10[2];
	$Global_Line11[2] = sprintf '%.4f', $Global_Line11[2];
	$Global_Line12[2] = sprintf '%.4f', $Global_Line12[2];
	$Global_Line13[2] = sprintf '%.4f', $Global_Line13[2];
	$Global_Line14[2] = sprintf '%.4f', $Global_Line14[2];
	$Global_Line15[2] = sprintf '%.4f', $Global_Line15[2];
	$Global_Line16[2] = sprintf '%.4f', $Global_Line16[2];
	$Global_Line17[2] = sprintf '%.4f', $Global_Line17[2];
	$Global_Line18[2] = sprintf '%.4f', $Global_Line18[2];
	$Global_Line19[2] = sprintf '%.4f', $Global_Line19[2];
	
	$Global_Line4[3] = sprintf '%.4f', $Global_Line4[3];
	$Global_Line5[3] = sprintf '%.4f', $Global_Line5[3];
	$Global_Line6[3] = sprintf '%.4f', $Global_Line6[3];
	$Global_Line7[3] = sprintf '%.4f', $Global_Line7[3];
	$Global_Line8[3] = sprintf '%.4f', $Global_Line8[3];
	$Global_Line9[3] = sprintf '%.4f', $Global_Line9[3];
	$Global_Line10[3] = sprintf '%.4f', $Global_Line10[3];
	$Global_Line11[3] = sprintf '%.4f', $Global_Line11[3];
	$Global_Line12[3] = sprintf '%.4f', $Global_Line12[3];
	$Global_Line13[3] = sprintf '%.4f', $Global_Line13[3];
	$Global_Line14[3] = sprintf '%.4f', $Global_Line14[3];
	$Global_Line15[3] = sprintf '%.4f', $Global_Line15[3];
	$Global_Line16[3] = sprintf '%.4f', $Global_Line16[3];
	$Global_Line17[3] = sprintf '%.4f', $Global_Line17[3];
	$Global_Line18[3] = sprintf '%.4f', $Global_Line18[3];
	$Global_Line19[3] = sprintf '%.4f', $Global_Line19[3];
	
	$Global_Line5[4] = sprintf '%.4f', $Global_Line5[4];
	$Global_Line6[4] = sprintf '%.4f', $Global_Line6[4];
	$Global_Line7[4] = sprintf '%.4f', $Global_Line7[4];
	$Global_Line8[4] = sprintf '%.4f', $Global_Line8[4];
	$Global_Line9[4] = sprintf '%.4f', $Global_Line9[4];
	$Global_Line10[4] = sprintf '%.4f', $Global_Line10[4];
	$Global_Line11[4] = sprintf '%.4f', $Global_Line11[4];
	$Global_Line12[4] = sprintf '%.4f', $Global_Line12[4];
	$Global_Line13[4] = sprintf '%.4f', $Global_Line13[4];
	$Global_Line14[4] = sprintf '%.4f', $Global_Line14[4];
	$Global_Line15[4] = sprintf '%.4f', $Global_Line15[4];
	$Global_Line16[4] = sprintf '%.4f', $Global_Line16[4];
	$Global_Line17[4] = sprintf '%.4f', $Global_Line17[4];
	$Global_Line18[4] = sprintf '%.4f', $Global_Line18[4];
	$Global_Line19[4] = sprintf '%.4f', $Global_Line19[4];
	
	$Global_Line6[5] = sprintf '%.4f', $Global_Line6[5];
	$Global_Line7[5] = sprintf '%.4f', $Global_Line7[5];
	$Global_Line8[5] = sprintf '%.4f', $Global_Line8[5];
	$Global_Line9[5] = sprintf '%.4f', $Global_Line9[5];
	$Global_Line10[5] = sprintf '%.4f', $Global_Line10[5];
	$Global_Line11[5] = sprintf '%.4f', $Global_Line11[5];
	$Global_Line12[5] = sprintf '%.4f', $Global_Line12[5];
	$Global_Line13[5] = sprintf '%.4f', $Global_Line13[5];
	$Global_Line14[5] = sprintf '%.4f', $Global_Line14[5];
	$Global_Line15[5] = sprintf '%.4f', $Global_Line15[5];
	$Global_Line16[5] = sprintf '%.4f', $Global_Line16[5];
	$Global_Line17[5] = sprintf '%.4f', $Global_Line17[5];
	$Global_Line18[5] = sprintf '%.4f', $Global_Line18[5];
	$Global_Line19[5] = sprintf '%.4f', $Global_Line19[5];
	
	$Global_Line7[6] = sprintf '%.4f', $Global_Line7[6];
	$Global_Line8[6] = sprintf '%.4f', $Global_Line8[6];
	$Global_Line9[6] = sprintf '%.4f', $Global_Line9[6];
	$Global_Line10[6] = sprintf '%.4f', $Global_Line10[6];
	$Global_Line11[6] = sprintf '%.4f', $Global_Line11[6];
	$Global_Line12[6] = sprintf '%.4f', $Global_Line12[6];
	$Global_Line13[6] = sprintf '%.4f', $Global_Line13[6];
	$Global_Line14[6] = sprintf '%.4f', $Global_Line14[6];
	$Global_Line15[6] = sprintf '%.4f', $Global_Line15[6];
	$Global_Line16[6] = sprintf '%.4f', $Global_Line16[6];
	$Global_Line17[6] = sprintf '%.4f', $Global_Line17[6];
	$Global_Line18[6] = sprintf '%.4f', $Global_Line18[6];
	$Global_Line19[6] = sprintf '%.4f', $Global_Line19[6];
	
	$Global_Line8[7] = sprintf '%.4f', $Global_Line8[7];
	$Global_Line9[7] = sprintf '%.4f', $Global_Line9[7];
	$Global_Line10[7] = sprintf '%.4f', $Global_Line10[7];
	$Global_Line11[7] = sprintf '%.4f', $Global_Line11[7];
	$Global_Line12[7] = sprintf '%.4f', $Global_Line12[7];
	$Global_Line13[7] = sprintf '%.4f', $Global_Line13[7];
	$Global_Line14[7] = sprintf '%.4f', $Global_Line14[7];
	$Global_Line15[7] = sprintf '%.4f', $Global_Line15[7];
	$Global_Line16[7] = sprintf '%.4f', $Global_Line16[7];
	$Global_Line17[7] = sprintf '%.4f', $Global_Line17[7];
	$Global_Line18[7] = sprintf '%.4f', $Global_Line18[7];
	$Global_Line19[7] = sprintf '%.4f', $Global_Line19[7];
	
	$Global_Line9[8] = sprintf '%.4f', $Global_Line9[8];
	$Global_Line10[8] = sprintf '%.4f', $Global_Line10[8];
	$Global_Line11[8] = sprintf '%.4f', $Global_Line11[8];
	$Global_Line12[8] = sprintf '%.4f', $Global_Line12[8];
	$Global_Line13[8] = sprintf '%.4f', $Global_Line13[8];
	$Global_Line14[8] = sprintf '%.4f', $Global_Line14[8];
	$Global_Line15[8] = sprintf '%.4f', $Global_Line15[8];
	$Global_Line16[8] = sprintf '%.4f', $Global_Line16[8];
	$Global_Line17[8] = sprintf '%.4f', $Global_Line17[8];
	$Global_Line18[8] = sprintf '%.4f', $Global_Line18[8];
	$Global_Line19[8] = sprintf '%.4f', $Global_Line19[8];
	
	$Global_Line10[9] = sprintf '%.4f', $Global_Line10[9];
	$Global_Line11[9] = sprintf '%.4f', $Global_Line11[9];
	$Global_Line12[9] = sprintf '%.4f', $Global_Line12[9];
	$Global_Line13[9] = sprintf '%.4f', $Global_Line13[9];
	$Global_Line14[9] = sprintf '%.4f', $Global_Line14[9];
	$Global_Line15[9] = sprintf '%.4f', $Global_Line15[9];
	$Global_Line16[9] = sprintf '%.4f', $Global_Line16[9];
	$Global_Line17[9] = sprintf '%.4f', $Global_Line17[9];
	$Global_Line18[9] = sprintf '%.4f', $Global_Line18[9];
	$Global_Line19[9] = sprintf '%.4f', $Global_Line19[9];
	
	$Global_Line11[10] = sprintf '%.4f', $Global_Line11[10];
	$Global_Line12[10] = sprintf '%.4f', $Global_Line12[10];
	$Global_Line13[10] = sprintf '%.4f', $Global_Line13[10];
	$Global_Line14[10] = sprintf '%.4f', $Global_Line14[10];
	$Global_Line15[10] = sprintf '%.4f', $Global_Line15[10];
	$Global_Line16[10] = sprintf '%.4f', $Global_Line16[10];
	$Global_Line17[10] = sprintf '%.4f', $Global_Line17[10];
	$Global_Line18[10] = sprintf '%.4f', $Global_Line18[10];
	$Global_Line19[10] = sprintf '%.4f', $Global_Line19[10];
	
	$Global_Line12[11] = sprintf '%.4f', $Global_Line12[11];
	$Global_Line13[11] = sprintf '%.4f', $Global_Line13[11];
	$Global_Line14[11] = sprintf '%.4f', $Global_Line14[11];
	$Global_Line15[11] = sprintf '%.4f', $Global_Line15[11];
	$Global_Line16[11] = sprintf '%.4f', $Global_Line16[11];
	$Global_Line17[11] = sprintf '%.4f', $Global_Line17[11];
	$Global_Line18[11] = sprintf '%.4f', $Global_Line18[11];
	$Global_Line19[11] = sprintf '%.4f', $Global_Line19[11];
	
	$Global_Line13[12] = sprintf '%.4f', $Global_Line13[12];
	$Global_Line14[12] = sprintf '%.4f', $Global_Line14[12];
	$Global_Line15[12] = sprintf '%.4f', $Global_Line15[12];
	$Global_Line16[12] = sprintf '%.4f', $Global_Line16[12];
	$Global_Line17[12] = sprintf '%.4f', $Global_Line17[12];
	$Global_Line18[12] = sprintf '%.4f', $Global_Line18[12];
	$Global_Line19[12] = sprintf '%.4f', $Global_Line19[12];
	
	$Global_Line14[13] = sprintf '%.4f', $Global_Line14[13];
	$Global_Line15[13] = sprintf '%.4f', $Global_Line15[13];
	$Global_Line16[13] = sprintf '%.4f', $Global_Line16[13];
	$Global_Line17[13] = sprintf '%.4f', $Global_Line17[13];
	$Global_Line18[13] = sprintf '%.4f', $Global_Line18[13];
	$Global_Line19[13] = sprintf '%.4f', $Global_Line19[13];
	
	$Global_Line15[14] = sprintf '%.4f', $Global_Line15[14];
	$Global_Line16[14] = sprintf '%.4f', $Global_Line16[14];
	$Global_Line17[14] = sprintf '%.4f', $Global_Line17[14];
	$Global_Line18[14] = sprintf '%.4f', $Global_Line18[14];
	$Global_Line19[14] = sprintf '%.4f', $Global_Line19[14];
	
	$Global_Line16[15] = sprintf '%.4f', $Global_Line16[15];
	$Global_Line17[15] = sprintf '%.4f', $Global_Line17[15];
	$Global_Line18[15] = sprintf '%.4f', $Global_Line18[15];
	$Global_Line19[15] = sprintf '%.4f', $Global_Line19[15];
	
	$Global_Line17[16] = sprintf '%.4f', $Global_Line17[16];
	$Global_Line18[16] = sprintf '%.4f', $Global_Line18[16];
	$Global_Line19[16] = sprintf '%.4f', $Global_Line19[16];
	
	$Global_Line18[17] = sprintf '%.4f', $Global_Line18[17];
	$Global_Line19[17] = sprintf '%.4f', $Global_Line19[17];
	
	$Global_Line19[18] = sprintf '%.4f', $Global_Line19[18];

	$Global_LineFreqs[0] = sprintf '%.4f', $Global_LineFreqs[0];
	$Global_LineFreqs[1] = sprintf '%.4f', $Global_LineFreqs[1];
	$Global_LineFreqs[2] = sprintf '%.4f', $Global_LineFreqs[2];
	$Global_LineFreqs[3] = sprintf '%.4f', $Global_LineFreqs[3];
	$Global_LineFreqs[4] = sprintf '%.4f', $Global_LineFreqs[4];
	$Global_LineFreqs[5] = sprintf '%.4f', $Global_LineFreqs[5];
	$Global_LineFreqs[6] = sprintf '%.4f', $Global_LineFreqs[6];
	$Global_LineFreqs[7] = sprintf '%.4f', $Global_LineFreqs[7];
	$Global_LineFreqs[8] = sprintf '%.4f', $Global_LineFreqs[8];
	$Global_LineFreqs[9] = sprintf '%.4f', $Global_LineFreqs[9];
	$Global_LineFreqs[10] = sprintf '%.4f', $Global_LineFreqs[10];
	$Global_LineFreqs[11] = sprintf '%.4f', $Global_LineFreqs[11];
	$Global_LineFreqs[12] = sprintf '%.4f', $Global_LineFreqs[12];
	$Global_LineFreqs[13] = sprintf '%.4f', $Global_LineFreqs[13];
	$Global_LineFreqs[14] = sprintf '%.4f', $Global_LineFreqs[14];
	$Global_LineFreqs[15] = sprintf '%.4f', $Global_LineFreqs[15];
	$Global_LineFreqs[16] = sprintf '%.4f', $Global_LineFreqs[16];
	$Global_LineFreqs[17] = sprintf '%.4f', $Global_LineFreqs[17];
	$Global_LineFreqs[18] = sprintf '%.4f', $Global_LineFreqs[18];
	$Global_LineFreqs[19] = sprintf '%.4f', $Global_LineFreqs[19];

	
	print FILE_OUTPUT "$Global_Line1[0] \n";
	print FILE_OUTPUT "$Global_Line2[0] $Global_Line2[1] \n";
	print FILE_OUTPUT "$Global_Line3[0] $Global_Line3[1] $Global_Line3[2] \n";
	print FILE_OUTPUT "$Global_Line4[0] $Global_Line4[1] $Global_Line4[2] $Global_Line4[3] \n";
	print FILE_OUTPUT "$Global_Line5[0] $Global_Line5[1] $Global_Line5[2] $Global_Line5[3] $Global_Line5[4] \n";
	print FILE_OUTPUT "$Global_Line6[0] $Global_Line6[1] $Global_Line6[2] $Global_Line6[3] $Global_Line6[4] $Global_Line6[5] \n";
	print FILE_OUTPUT "$Global_Line7[0] $Global_Line7[1] $Global_Line7[2] $Global_Line7[3] $Global_Line7[4] $Global_Line7[5] $Global_Line7[6] \n";
	print FILE_OUTPUT "$Global_Line8[0] $Global_Line8[1] $Global_Line8[2] $Global_Line8[3] $Global_Line8[4] $Global_Line8[5] $Global_Line8[6] $Global_Line8[7] \n";
	print FILE_OUTPUT "$Global_Line9[0] $Global_Line9[1] $Global_Line9[2] $Global_Line9[3] $Global_Line9[4] $Global_Line9[5] $Global_Line9[6] $Global_Line9[7] $Global_Line9[8] \n";
	print FILE_OUTPUT "$Global_Line10[0] $Global_Line10[1] $Global_Line10[2] $Global_Line10[3] $Global_Line10[4] $Global_Line10[5] $Global_Line10[6] $Global_Line10[7] $Global_Line10[8] $Global_Line10[9] \n";
	print FILE_OUTPUT "$Global_Line11[0] $Global_Line11[1] $Global_Line11[2] $Global_Line11[3] $Global_Line11[4] $Global_Line11[5] $Global_Line11[6] $Global_Line11[7] $Global_Line11[8] $Global_Line11[9] $Global_Line11[10] \n";
	print FILE_OUTPUT "$Global_Line12[0] $Global_Line12[1] $Global_Line12[2] $Global_Line12[3] $Global_Line12[4] $Global_Line12[5] $Global_Line12[6] $Global_Line12[7] $Global_Line12[8] $Global_Line12[9] $Global_Line12[10] $Global_Line12[11] \n";
	print FILE_OUTPUT "$Global_Line13[0] $Global_Line13[1] $Global_Line13[2] $Global_Line13[3] $Global_Line13[4] $Global_Line13[5] $Global_Line13[6] $Global_Line13[7] $Global_Line13[8] $Global_Line13[9] $Global_Line13[10] $Global_Line13[11] $Global_Line13[12] \n";
	print FILE_OUTPUT "$Global_Line14[0] $Global_Line14[1] $Global_Line14[2] $Global_Line14[3] $Global_Line14[4] $Global_Line14[5] $Global_Line14[6] $Global_Line14[7] $Global_Line14[8] $Global_Line14[9] $Global_Line14[10] $Global_Line14[11] $Global_Line14[12] $Global_Line14[13] \n";
	print FILE_OUTPUT "$Global_Line15[0] $Global_Line15[1] $Global_Line15[2] $Global_Line15[3] $Global_Line15[4] $Global_Line15[5] $Global_Line15[6] $Global_Line15[7] $Global_Line15[8] $Global_Line15[9] $Global_Line15[10] $Global_Line15[11] $Global_Line15[12] $Global_Line15[13] $Global_Line15[14] \n";
	print FILE_OUTPUT "$Global_Line16[0] $Global_Line16[1] $Global_Line16[2] $Global_Line16[3] $Global_Line16[4] $Global_Line16[5] $Global_Line16[6] $Global_Line16[7] $Global_Line16[8] $Global_Line16[9] $Global_Line16[10] $Global_Line16[11] $Global_Line16[12] $Global_Line16[13] $Global_Line16[14] $Global_Line16[15] \n";
	print FILE_OUTPUT "$Global_Line17[0] $Global_Line17[1] $Global_Line17[2] $Global_Line17[3] $Global_Line17[4] $Global_Line17[5] $Global_Line17[6] $Global_Line17[7] $Global_Line17[8] $Global_Line17[9] $Global_Line17[10] $Global_Line17[11] $Global_Line17[12] $Global_Line17[13] $Global_Line17[14] $Global_Line17[15] $Global_Line17[16] \n";
	print FILE_OUTPUT "$Global_Line18[0] $Global_Line18[1] $Global_Line18[2] $Global_Line18[3] $Global_Line18[4] $Global_Line18[5] $Global_Line18[6] $Global_Line18[7] $Global_Line18[8] $Global_Line18[9] $Global_Line18[10] $Global_Line18[11] $Global_Line18[12] $Global_Line18[13] $Global_Line18[14] $Global_Line18[15] $Global_Line18[16] $Global_Line18[17] \n";
	print FILE_OUTPUT "$Global_Line19[0] $Global_Line19[1] $Global_Line19[2] $Global_Line19[3] $Global_Line19[4] $Global_Line19[5] $Global_Line19[6] $Global_Line19[7] $Global_Line19[8] $Global_Line19[9] $Global_Line19[10] $Global_Line19[11] $Global_Line19[12] $Global_Line19[13] $Global_Line19[14] $Global_Line19[15] $Global_Line19[16] $Global_Line19[17] $Global_Line19[18] \n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "$Global_LineFreqs[0] $Global_LineFreqs[1] $Global_LineFreqs[2] $Global_LineFreqs[3] $Global_LineFreqs[4] $Global_LineFreqs[5] $Global_LineFreqs[6] $Global_LineFreqs[7] $Global_LineFreqs[8] $Global_LineFreqs[9] $Global_LineFreqs[10] $Global_LineFreqs[11] $Global_LineFreqs[12] $Global_LineFreqs[13] $Global_LineFreqs[14] $Global_LineFreqs[15] $Global_LineFreqs[16] $Global_LineFreqs[17] $Global_LineFreqs[18] $Global_LineFreqs[19] \n\n";
	print FILE_OUTPUT "// this is the end of the file. The rest are notes\n";
	print FILE_OUTPUT " A   R   N   D   C   Q   E   G   H   I   L   K   M   F   P   S   T   W   Y   V\n";
	print FILE_OUTPUT "\n";
	print FILE_OUTPUT "Global matrix generated under the structurally constrained -Meanfield- substitution model\n";

	close (FILE_OUTPUT);
	} # end global files



#print "\nDone! \n";



exit;

