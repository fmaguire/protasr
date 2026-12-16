### ProtASR.pl vs 2.5b
### Miguel Arenas & Ugo Bastolla
### 2014-2023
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
# Credits
system("clear");
print "\n****************************************************************************************************************";
print "\n- ProtASR.pl 2.5b -";
print "\nMiguel Arenas & Ugo Bastolla";
print "\nCentre for Molecular Biology \"Severo Ochoa\" - CSIC";
print "\nMadrid";
print "\n2014-2018";

print "\n\nProtASR does:";
print "\n- Read Settings file";
print "\n- Read nexus alignment file (should include tree/s, see examples)";
print "\n- Generate a matrix per site with Prot_evol ";
print "\n- Run Prot_evol ";
print "\n- Generate input files for ML computations";
print "\n- Optimize a global tree with PAML";
print "\n- Run ASR per site with PAML";
print "\n- Generate ancestral sequences";
print "\nProtASR requires codeml installed to run on the command line (executable file must be in the \"source\" folder) ";
print "\n****************************************************************************************************************\n\n\n";


##############################################
##############################################
# Loading input file, "Settings"
my $file = $ARGV[0];
unless (open(FROM,$file))
	{
	print "Cannot open file with settings \"$file\"\n\n";
	exit;
	}
print ">>> Input file uploaded: $file \n\n";	


##############################################
##############################################
# Directories
my $maindir = dirname($0);
print ">>> ProtASR directory detected: $maindir \n\n";
my $setsdir = dirname($file);
print ">>> Settings directory detected: $setsdir \n\n";

system("chmod ugo+rwx \"$maindir\"/*");
system("chmod ugo+rwx \"$maindir\"/Prot_evol_src/*");
system("chmod ugo+rwx \"$maindir\"/PAML_src/*");
system("chmod ugo+rwx \"$maindir\"/Scripts/*");
system("chmod ugo+rwx \"$setsdir\"/*");



##############################################
##############################################
# Operative system
my $OperativeSystem = "";
$OperativeSystem = $^O;
$OperativeSystem =~ s/\n//g; # remove the end of line
if ($OperativeSystem eq "darwin")
	{
	print ">>> OS detected: $OperativeSystem (Mac OS X):\n  $Config{osname} \n  $Config{archname}\n\n";	
	}
if ($OperativeSystem eq "linux")
	{
	print ">>> OS detected: $OperativeSystem:\n  $Config{osname} \n  $Config{archname}\n\n";	
	}
if ($OperativeSystem eq "MSWin32")
	{
	print ">>> OS detected: $OperativeSystem (Windows):\n  $Config{osname} \n  $Config{archname}\n";
	print "Warning!. The execution of the second step will require a Linux or Mac OS\n";
	print "Type CTRL+C to abort the execution \n\n";
	my $error = <STDIN>;
	chop($error);	
	}


##############################################
##############################################
# Checking executable files
print ">>> Checking executable files ... \n\n";	

if (-e "$maindir/PAML_src/codeml")
	{
	print "   $maindir/PAML_src/codeml was detected ... Ok!\n";			
	}
else
	{
	print "\nERROR!. There is not a file \"$maindir/PAML_src/codeml\" \n";
	print "\nAn executable file of PAML (codeml) must be placed in \"$maindir/PAML_src/codeml/\" \n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}

if (-e "$maindir/Prot_evol_src/Prot_evol")
	{
	print "   $maindir/Prot_evol_src/Prot_evol was detected ... Ok!\n";			
	}
else
	{
	print "\nERROR!. There is not a file \"$maindir/Prot_evol_src/Prot_evol\" \n";
	print "\nAn executable file of Prot_evol must be placed in \"$maindir/Prot_evol_src/\" \n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}


##############################################
##############################################
# Checking executable files
print "\n>>> Moving executables ... \n";	
system ("cp $maindir/PAML_src/codeml $maindir");
system ("cp $maindir/PAML_src/*.dat $maindir");
system ("cp $maindir/Prot_evol_src/structures.in $maindir");
system ("cp $maindir/Prot_evol_src/Prot_evol $maindir");
system ("cp $maindir/Scripts/* $maindir");


##############################################
##############################################
# Creating a RESULTS folder
print "\n\n>>> Creating a RESULTS folder (previous \"RESULTS\" folder is removed) ... \n";
if (-e "$maindir/RESULTS")
	{
	system ("rm -r RESULTS");			
	}
system ("mkdir RESULTS");



##############################################
##############################################
# variables
my $NameOfNexusFile = "";
my $NameOfNexusFile_init = "";

my $SubsModel = "";
my $SubsModel_init = "";


my $ModelFreqs = "";
my $ModelFreqs_init = "";


my $TypeG = "";
my $TypeG_init = "";

my $Alpha = "";
my $Alpha_init = "";

my $Malpha = "";
my $Malpha_init = "";

my $TypeRho = "";
my $TypeRho_init = "";

my $Rho = "";
my $Rho_init = "";


my $PDB = "";
my $PDB_init = "";

my $CHAIN = "";
my $CHAIN_init = "";

my $TEMP = "";
my $TEMP_init = "";

my $SU1 = "";
my $SU1_init = "";

my $SC1 = "";
my $SC1_init = "";

my $SC0 = "";
my $SC0_init = "";

my $REM = "";
my $REM_init = "";

my $A_LOC = "";
my $A_LOC_init = "";

my $ContactMapFile = "";
my $ContactMapFile_init = "";

#my $TMAX = "";
#my $TMAX_init = "";

#my $LAMBDA = "";
#my $LAMBDA_init = "";

my $OPT_REG = "";
my $OPT_REG_init = "";

my $REG = "";
my $REG_init = "";

my $SCORE_CV = "";
my $SCORE_CV_init = "";

my $WTMODEL = "";
my $WTMODEL_init = "";

#my $GLOBALMATRIX = "";
#my $GLOBALMATRIX_init = "";

my $EXCHANGE = "";
my $EXCHANGE_init = "";

my $REMUT = "";
my $REMUT_init = "";

my $MATRIX = "";
my $MATRIX_init = "";

my $GET_FREQ = "";
my $GET_FREQ_init = "";

my $fA = "";
my $fA_init = "";

my $fC = "";
my $fC_init = "";

my $fG = "";
my $fG_init = "";

my $fT = "";
my $fT_init = "";

my $kCpG = "";
my $kCpG_init = "";

my $TT_RATIO = "";
my $TT_RATIO_init = "";

my $RatioMut = "";
my $RatioMut_init = "";

my $aa_number = -1;
my $samplesize = -1;

my $ProtASRmyAln_fas = "";  
my $ProtASRmyAln_phy = "";  
my $ProtASRmyAln_tree = "";

my $LengthSeqFromAln = 0;
my $LengthSeqFromAlnWithoutGaps = 0;
my $PDBtaxaFromAln = "";
my $PDBsequenceFromAln = "";
my $PDBsequenceFromAlnWithoutGaps = "";
my $LengthSeqFromPDB = 0;
my $PDBsequenceFromPDB = "";
# One flag per alignment column: 1 if the column maps to a PDB residue (so a
# structurally constrained matrix exists for it), 0 otherwise. Filled from the
# .map file written by Prot_evol.
my @ColumnHasPDBresidue = ();


##############################################
##############################################
# Reading Settings from input file
print "\n>>> Reading Settings from input file ... \n";
my $TotalNumberLines=0;
my $counterLines=0;
while (<FROM>) # for each line
	{
	$TotalNumberLines++;
	}
close (FROM);

open(FROM,$file);
while (<FROM>) 
	{
	$counterLines++;

	if ($_ =~ /^#/)
		{
		;
		}
	else
		{
		
	# Detect Target alignment input file
	if ($_ =~ /^*NameOfNexusFile=/)
		{
		($NameOfNexusFile_init, $NameOfNexusFile) = split(/=/, $_);
		$NameOfNexusFile =~ s/\n//g; # remove the end of line
		print "\n > Dataset and tree/s ";	
		print "\n   Target alignment file: $NameOfNexusFile ...";	
			
		if (-e "$setsdir/$NameOfNexusFile")
			{
			print "   $setsdir/$NameOfNexusFile was detected ... Ok!";			
			}
		else
			{
			print "\nERROR!. There is not a file \"$setsdir/$NameOfNexusFile\" in this directory \n";
			print "Type CTRL+C to abort the execution \n";
			my $error = <STDIN>;
			chop($error);
			exit;
			}	
		}
	


	# Substitution model: MEANFIELD (requires specification of settings in the following section), Blosum62, cpREV64, Dayhoff, DayhoffDCMUT, G1974a, G1974c, G1974p, G1974v, Grantham, HIVb, HIVw, JTT, JonesDCMUT, LG, Miyata, MtArt, MtMam, MtRev24, MtZoa, RtRev, VT, WAG
	if ($_ =~ /^*SubsModel=/) 
		{
		($SubsModel_init, $SubsModel) = split(/=/, $_);
		$SubsModel =~ s/\n//g; # remove the end of line
		
		if ($SubsModel eq "MEANFIELD" || $SubsModel eq "Blosum62" || $SubsModel eq "cpREV64" || $SubsModel eq "Dayhoff" || $SubsModel eq "DayhoffDCMUT" || $SubsModel eq "G1974a" || $SubsModel eq "G1974c" || $SubsModel eq "G1974p" || $SubsModel eq "G1974v" || $SubsModel eq "Grantham" || $SubsModel eq "HIVb" || $SubsModel eq "HIVw" || $SubsModel eq "JTT" || $SubsModel eq "JonesDCMUT" || $SubsModel eq "LG" || $SubsModel eq "Miyata" || $SubsModel eq "MtArt" || $SubsModel eq "MtMam" || $SubsModel eq "MtRev24" || $SubsModel eq "MtZoa" || $SubsModel eq "RtRev" || $SubsModel eq "VT" || $SubsModel eq "WAG")
			{
			print "\n   Substitution model: $SubsModel";	
			}
		else
			{
			print "\nERROR!. The model is not recognized! ($SubsModel) \n";
			print "For example: *SubsModel=MEANFIELD or *SubsModel=Blosum62\n";
			print "Type CTRL+C to abort the execution \n";
			my $error = <STDIN>;
			chop($error);
			exit;
			}
		
		}

		
				
	if ($_ =~ /^*ModelFreqs=/) 
		{
		($ModelFreqs_init, $ModelFreqs) = split(/=/, $_);
		$ModelFreqs =~ s/\n//g; # remove the end of line
		print "\n   Apply frequencies from the model (0: No, 1: Yes): $ModelFreqs";
		
		if ($ModelFreqs != 0 && $ModelFreqs != 1)
			{
			print "\nERROR!. ModelFreqs must be 0 or 1 \n";
			print "Type CTRL+C to abort the execution \n";
			my $error = <STDIN>;
			chop($error);
			exit;
			}
		}



		if ($_ =~ /^*TypeG=/) 
			{
			($TypeG_init, $TypeG) = split(/=/, $_);
			$TypeG =~ s/\n//g; # remove the end of line
			print "\n   Estimate (0) or fix (1) gamma shape parameter: $TypeG";
			
			if ($TypeG != 0 && $TypeG != 1)
				{
				print "\nERROR!. TypeG must be 0 or 1 \n";
				print "Type CTRL+C to abort the execution \n";
				my $error = <STDIN>;
				chop($error);
				exit;
				}
			}
			
		if ($_ =~ /^*AlphaG=/) 
			{
			($Alpha_init, $Alpha) = split(/=/, $_);
			$Alpha =~ s/\n//g; # remove the end of line
			print "\n   Gamma shape parameter value. Initial or fixed alpha, 0:infinity (constant rate): $Alpha";
			
			if ($Alpha < 0)
				{
				print "\nERROR!. Alpha must be positive \n";
				print "Type CTRL+C to abort the execution \n";
				my $error = <STDIN>;
				chop($error);
				exit;
				}
			}
			
		if ($_ =~ /^*Malpha=/) 
			{
			($Malpha_init, $Malpha) = split(/=/, $_);
			$Malpha =~ s/\n//g; # remove the end of line
			print "\n   Different alphas for genes, introduce a number: $Malpha";

			if ($Malpha < 0)
				{
				print "\nERROR!. Malpha must be positive \n";
				print "Type CTRL+C to abort the execution \n";
				my $error = <STDIN>;
				chop($error);
				exit;
				}
			}
			
		
		if ($_ =~ /^*TypeRho=/) 
			{
			($TypeRho_init, $TypeRho) = split(/=/, $_);
			$TypeRho =~ s/\n//g; # remove the end of line
			print "\n   Estimate (0) or fix (1) rho (correlation parameter): $TypeRho";
			
			if ($TypeRho != 0 && $TypeRho != 1)
				{
				print "\nERROR!. TypeRho must be 0 or 1 \n";
				print "Type CTRL+C to abort the execution \n";
				my $error = <STDIN>;
				chop($error);
				exit;
				}
			}
		
		if ($_ =~ /^*RhoCorr=/)
			{
			($Rho_init, $Rho) = split(/=/, $_);
			$Rho =~ s/\n//g; # remove the end of line
			print "\n   Rho (correlation parameter). Initial or fixed rho, 0:no correlation: $Rho";
			print "\n";
			if ($Rho < 0)
				{
				print "\nERROR!. Rho must be positive \n";
				print "Type CTRL+C to abort the execution \n";
				my $error = <STDIN>;
				chop($error);
				exit;
				}
			}
			
				
	# Mean field model		
	if ($SubsModel eq "MEANFIELD")
		{
	
		# PDB file (must be placed in the current directory)
		if ($_ =~ /^*PDBfile=/) 
			{
			($PDB_init, $PDB) = split(/=/, $_);
			$PDB =~ s/\n//g; # remove the end of line
			print "\n\n > Settings for the \"Meanfield\" substitution model ";	
			print "\n  > Defining the protein ";	
			print "\n   PDB: $PDB ... ";
			
			if (-e "$setsdir/$PDB")
				{
				print "   $setsdir/$PDB was detected ... Ok!";			
				}
			else
				{
				print "\nERROR!. There is not a file \"$setsdir/$PDB\" in this directory \n";
				print "Type CTRL+C to abort the execution \n";
				my $error = <STDIN>;
				chop($error);
				exit;
				}
			}

		# Chain of the PDB file
		if ($_ =~ /^*CHAIN=/) 
			{
			($CHAIN_init, $CHAIN) = split(/=/, $_);
			$CHAIN =~ s/\n//g; # remove the end of line
			print "\n   CHAIN: $CHAIN";
			}
	
	
		# Temperature
		if ($_ =~ /^*TEMP=/) 
			{
			($TEMP_init, $TEMP) = split(/=/, $_);
			$TEMP =~ s/\n//g; # remove the end of line
			print "\n  > Thermodynamics ";	
			print "\n   TEMP: $TEMP";
			}
	
	
		# Configurational entropy per residue (unfolded)
		if ($_ =~ /^*SU1=/) 
			{
			($SU1_init, $SU1) = split(/=/, $_);
			$SU1 =~ s/\n//g; # remove the end of line
			print "\n   Configurational entropy per residue (unfolded): $SU1";
			}
			
		# Configurational entropy per residue (misfolded)
		if ($_ =~ /^*SC1=/) 
			{
			($SC1_init, $SC1) = split(/=/, $_);
			$SC1 =~ s/\n//g; # remove the end of line
			print "\n   Configurational entropy per residue (misfolded): $SC1";
			}
		
		# Configurational entropy offset (misfolded)
		if ($_ =~ /^*SC0=/) 
			{
			($SC0_init, $SC0) = split(/=/, $_);
			$SC0 =~ s/\n//g; # remove the end of line
			print "\n   Configurational entropy offset (misfolded): $SC0";
			}
			
		# Use third moment of misfolding energy? (0: No, 1: Yes)
		if ($_ =~ /^*REM=/) 
			{
			($REM_init, $REM) = split(/=/, $_);
			$REM =~ s/\n//g; # remove the end of line
			print "\n   Moment of misfolding energy (REM): $REM";
			}
	
            
        # Coefficient of local interactions
        if ($_ =~ /^*A_LOC=/)
            {
            ($A_LOC_init, $A_LOC) = split(/=/, $_);
            $A_LOC =~ s/\n//g; # remove the end of line
            print "\n   Coefficient of local interactions: $A_LOC";
            }
            
		# Contacts map (must be placed in the ProtEvol directory)
		if ($_ =~ /^*FILE_STR=/)
			{
			($ContactMapFile_init, $ContactMapFile) = split(/=/, $_);
			$ContactMapFile =~ s/\n//g; # remove the end of line
			print "\n   Contacts map file: $ContactMapFile ...";	
				
			if (-e "$setsdir/$ContactMapFile")
				{
				print "   $setsdir/$ContactMapFile was detected ... Ok!";			
				}
			else
				{
				print "\nERROR!. There is not a file \"$setsdir/$ContactMapFile\" in this directory \n";
				print "Type CTRL+C to abort the execution \n";
				my $error = <STDIN>;
				chop($error);
				exit;
				}	
			}

		# Number of substitutions to evaluate the model
            #if ($_ =~ /^*TMAX=/)
            #{
            #($TMAX_init, $TMAX) = split(/=/, $_);
            #$TMAX =~ s/\n//g; # remove the end of line
            #print "\n  > Meanfield model ";
            #print "\n   Number of substitutions to evaluate the model (TMAX): $TMAX";
            #}

		# LAMBDA~ NPOP*exp(-DELTA G/TEMP) (if MEANFIELD=1)
            #if ($_ =~ /^*LAMBDA_par=/)
            #{
            #($LAMBDA_init, $LAMBDA) = split(/=/, $_);
            #$LAMBDA =~ s/\n//g; # remove the end of line
            #print "\n   LAMBDA: $LAMBDA";
            #}

            # Optimize OPT_REG? (1=Yes default) (if MEANFIELD=1)
            if ($_ =~ /^\*OPT_REG=/)
            {
                ($OPT_REG_init, $OPT_REG) = split(/=/, $_);
                $OPT_REG =~ s/\n//g; # remove the end of line
                print "\n   Automatically determine the regularization param: $OPT_REG";
                
                if ($OPT_REG < 0)
                {
                    print "\nERROR!. OPT_REG must be > 0 \n";
                    print "Type CTRL+C to abort the execution \n";
                    my $error = <STDIN>;
                    chop($error);
                    exit;
                }
            }
            
            # Optimization criterion. SCORE_CV
            if ($_ =~ /^*SCORE_CV=/)
            {
                ($SCORE_CV_init, $SCORE_CV) = split(/=/, $_);
                $SCORE_CV =~ s/\n//g; # remove the end of line
                print "\n   SCORE_CV: $SCORE_CV";
                
                if ($SCORE_CV != 0 && $SCORE_CV != 1)
                {
                    print "\nERROR!. SCORE_CV must be 0 or 1 \n";
                    print "Type CTRL+C to abort the execution \n";
                    my $error = <STDIN>;
                    chop($error);
                    exit;
                }
            }
            
            
            # REG. Regularization parameter. if OPT_REG=0, starting value if OPT_REG=1
            if ($_ =~ /^\*REG=/)
            {
                ($REG_init, $REG) = split(/=/, $_);
                $REG =~ s/\n//g; # remove the end of line
                print "\n   REG: $REG";
                
                if ($REG < 0)
                {
                    print "\nERROR!. REG must be > 0 \n";
                    print "Type CTRL+C to abort the execution \n";
                    my $error = <STDIN>;
                    chop($error);
                    exit;
                }
            }
		
            
        # WildType model: No (0) or yes (1)
        if ($_ =~ /^*WTmodel=/)
            {
            ($WTMODEL_init, $WTMODEL) = split(/=/, $_);
            $WTMODEL =~ s/\n//g; # remove the end of line
            print "\n  > Wild Type model ";
            print "\n   Wild Type model: $WTMODEL";
                
            if ($WTMODEL != 0 && $WTMODEL != 1)
                {
                print "\nERROR!. Wild Type model must be 0 or 1 \n";
                print "Type CTRL+C to abort the execution \n";
                my $error = <STDIN>;
                chop($error);
                exit;
                }
            }
            
		
		# Exchangeability matrix. Allowed: MUT, WAG
            #if ($_ =~ /^*GLOBALMATRIX=/)
            #{
            #($GLOBALMATRIX_init, $GLOBALMATRIX) = split(/=/, $_);
            #$GLOBALMATRIX =~ s/\n//g; # remove the end of line
            #print "\n  > Mutation model ";
            #print "\n   Global matrix: $GLOBALMATRIX";
			
            #if ($GLOBALMATRIX != 0 && $GLOBALMATRIX != 1)
            #	{
            #	print "\nERROR!. Global matrix must be 0 or 1 \n";
            #	print "Type CTRL+C to abort the execution \n";
            #	my $error = <STDIN>;
            #	chop($error);
            #	exit;
            #	}
            #}
		
		
		# Exchangeability matrix. Allowed: MUT, EXCH, FLUX, RATE
		if ($_ =~ /^*EXCHANGE=/) 
			{
			($EXCHANGE_init, $EXCHANGE) = split(/=/, $_);
			$EXCHANGE =~ s/\n//g; # remove the end of line
			print "\n   Exchangeability: $EXCHANGE";
			}
		
		# Rate matrix. Allowed: JTT, WAG
		if ($_ =~ /^*MATRIX=/) 
			{
			($MATRIX_init, $MATRIX) = split(/=/, $_);
			$MATRIX =~ s/\n//g; # remove the end of line
			print "\n   Matrix: $MATRIX";
			}

		
		# Get nucleotide frequencies from sequence? (0: No, 1: Yes)
		if ($_ =~ /^*GET_FREQ=/) 
			{
			($GET_FREQ_init, $GET_FREQ) = split(/=/, $_);
			$GET_FREQ =~ s/\n//g; # remove the end of line
			print "\n   Get nucleotide frequencies from sequence: $GET_FREQ";
			}
	
        # Improve mutation parameters after selection?
        if ($_ =~ /^*REMUT=/)
            {
            ($REMUT_init, $REMUT) = split(/=/, $_);
            $REMUT =~ s/\n//g; # remove the end of line
            print "\n   Improve mutation parameters after selection?: $REMUT";
            }
            
		# Frequency for A
		if ($_ =~ /^*fA=/) 
			{
			($fA_init, $fA) = split(/=/, $_);
			$fA =~ s/\n//g; # remove the end of line
			print "\n   Frequency for A: $fA";
			}
		
		# Frequency for T
		if ($_ =~ /^*fT=/) 
			{
			($fT_init, $fT) = split(/=/, $_);
			$fT =~ s/\n//g; # remove the end of line
			print "\n   Frequency for T: $fT";
			}
		
		# Frequency for C
		if ($_ =~ /^*fC=/) 
			{
			($fC_init, $fC) = split(/=/, $_);
			$fC =~ s/\n//g; # remove the end of line
			print "\n   Frequency for C: $fC";
			}
			
		# Frequency for G
		if ($_ =~ /^*fG=/) 
			{
			($fG_init, $fG) = split(/=/, $_);
			$fG =~ s/\n//g; # remove the end of line
			print "\n   Frequency for G: $fG";
			}
        
        # CpG transition ratio
        if ($_ =~ /^*kCpG=/)
            {
            ($kCpG_init, $kCpG) = split(/=/, $_);
            $kCpG =~ s/\n//g; # remove the end of line
            print "\n   CpG transition ratio: $kCpG";
            }
            
		# Transition transversion ratio (Kappa, >1)
		if ($_ =~ /^*TT_RATIO=/) 
			{
			($TT_RATIO_init, $TT_RATIO) = split(/=/, $_);
			$TT_RATIO =~ s/\n//g; # remove the end of line
			print "\n   Transition transversion ratio (Kappa): $TT_RATIO";
			}
	
		# Ratio between 1-nuc and 2-nuc mutations
		if ($_ =~ /^*TWONUCMUT=/) 
			{
			($RatioMut_init, $RatioMut) = split(/=/, $_);
			$RatioMut =~ s/\n//g; # remove the end of line
			print "\n   Ratio between 1-nuc and 2-nuc mutations: $RatioMut\n";
			}
	
	
		} # end MEANFIELD
	
	
	}

	} # end of lines FROM

close (FROM);


##############################################
##############################################
# Checking settings

if ($SubsModel eq "MEANFIELD")
	{
	my $thisLength = 0;
	$thisLength = length($CHAIN);
	if ($thisLength != 1)
		{
		print "\nERROR!. CHAIN seems incorrect. Please introduce only one chain \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}

	if ($TEMP < 0)
		{
		print "\nERROR!. Temperature should be higher than 0 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}
	
	if ($SU1 < 0)
		{
		print "\nERROR!. SU1 should be higher than 0 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}

	if ($SC1 < 0)
		{
		print "\nERROR!. SC1 should be higher than 0 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}

	if ($SC0 < 0)
		{		
		print "\nERROR!. SC0 should be higher than 0 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}
	
	if ($REM != 1 && $REM != 2 && $REM != 3)
		{
		print "\nERROR!. REM3 must be 1, 2 or 3 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}

        #if ($TMAX < 0)
        #{
        #print "\nERROR!. TMAX should be higher than 0 \n";
        #print "Type CTRL+C to abort the execution \n";
        #my $error = <STDIN>;
        #chop($error);
        #exit;
        #}

        #if ($LAMBDA < 0)
        #{
        #print "\nERROR!. LAMBDA must be higher than 0 \n";
        #print "Type CTRL+C to abort the execution \n";
        #my $error = <STDIN>;
        #chop($error);
        #exit;
        #}

	if ($EXCHANGE ne "MUT" && $EXCHANGE ne "EXCH" && $EXCHANGE ne "FLUX" && $EXCHANGE ne "RATE") # MUT, EXCH, FLUX, RATE
		{
		print "\nERROR!. EXCHANGE must be MUT, WAGEXCH, WAGFLUX or WAGRATE \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}
	
	if ($MATRIX ne "WAG" && $MATRIX ne "JTT") # WAG, JTT
		{
		print "\nERROR!. MATRIX must be WAG or JTT \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}

    if ($REMUT < 0)
        {
        print "\nERROR!. REMUT should be equal or higher than 0 \n";
        print "Type CTRL+C to abort the execution \n";
        my $error = <STDIN>;
        chop($error);
        exit;
        }
        
	if ($fA < 0)
		{
		print "\nERROR!. fA should be higher than 0 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}

	if ($fT < 0)
		{
		print "\nERROR!. fT should be higher than 0 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}

	if ($fC < 0)
		{
		print "\nERROR!. fC should be higher than 0 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}
	
	if ($fG < 0)
		{
		print "\nERROR!. fG should be higher than 0 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}
	
    if ($kCpG < 1)
        {
        print "\nERROR!. kCpG should be higher than 1 \n";
        print "Type CTRL+C to abort the execution \n";
        my $error = <STDIN>;
        chop($error);
        exit;
        }
        
	if ($TT_RATIO < 1)
		{
		print "\nERROR!. TT_RATIO should be higher than 1 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}
		
	if ($RatioMut < 0 || $RatioMut > 1)
		{
		print "\nERROR!. TWONUCMUT should be a value between 0 and 1 \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}	
		
	}




##############################################
##############################################
# Reading Settings from data file
print "\n>>> Reading Settings from data file \"$setsdir/$NameOfNexusFile\" ... \n";
unless (open(FROM_targetAln,"$setsdir/$NameOfNexusFile"))
	{
	print "\nERROR!. Cannot open the target alignment file: \"$setsdir/$NameOfNexusFile\"\n\n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
my $TotalNumberLines_target = 0;
my $numberOfTrees = 0;
my $numberOfPartitions = 0;
my $NextLineGoSequences = 0;
my $NextLineGoSequences_counter = 0;
my $NoThisLine = 0;
my @SSSSeqa7 = ();
my @SSSSeq7 = ();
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
			print "\nERROR!. First line of $NameOfNexusFile should be \"#NEXUS\" \n";
			print "Type CTRL+C to abort the execution \n";
			my $error = <STDIN>;
			chop($error);
			exit;	
			}
		}
	else
		{
            
        if ($_ =~ /^PDBtaxa=/)
            {
            my $num4a = -1;
            my $num5a = -1;
            ($num4a, $num5a) = split(/=/, $_);
            $num5a =~ s/\n//g; # remove the end of line
            $PDBtaxaFromAln = $num5a;
            $PDBtaxaFromAln =~ s/\r//g # Many thanks to Seyed Javad Khataei Pour!
            }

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
                my $sseq6 = @seq7[0]; # taxa
                my $sseq7 = @seq7[1]; # seq
                $sseq7 =~ s/\n//g; # remove the end of line
                
                # taxa
                if ($sseq6 eq $PDBtaxaFromAln)
                    {
                    $PDBsequenceFromAln = $sseq7;
                    
                    }
                    
                # seq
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
			}
						
		}	# end else
	}
close (FROM_targetAln);

# "PDBtaxa=" in the nexus file names the alignment row holding the PDB sequence.
# It is optional. When given, the sequence it names is cross-checked against the
# sequence read from the PDB file (see "Checking sequence from PDB" below), which
# catches a mismatched alignment/structure pair early. When it is absent those
# checks are skipped; the mapping between alignment columns and PDB residues is
# taken from the .map file written by Prot_evol either way, so the inference is
# unaffected.
if ($PDBtaxaFromAln eq "")
	{
	print "No PDBtaxa= given in $NameOfNexusFile.\n";
	print "The alignment will not be cross-checked against the PDB sequence.\n";
	}
else
	{
	$LengthSeqFromAln = length $PDBsequenceFromAln;
	print "Name of taxa with the PDB sequence: $PDBtaxaFromAln\n";
	print "Sequence of taxa of the PDB sequence (length $LengthSeqFromAln): $PDBsequenceFromAln\n";
	$PDBsequenceFromAlnWithoutGaps = $PDBsequenceFromAln;
	$PDBsequenceFromAlnWithoutGaps =~ s/-//g; #remove character -
	$LengthSeqFromAlnWithoutGaps = length $PDBsequenceFromAlnWithoutGaps;
	print "Sequence of taxa of the PDB sequence \"without gaps\" (length $LengthSeqFromAlnWithoutGaps): $PDBsequenceFromAlnWithoutGaps\n";
	}


if ($samplesize < 1)
	{
	print "\nERROR in $NameOfNexusFile!. Sample size was not detected, see examples \n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
if ($aa_number < 1)
	{
	print "\nERROR in $NameOfNexusFile!. Sequence length was not detected, see examples \n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
if ($numberOfTrees != $numberOfPartitions)
	{
	print "\nERROR in $NameOfNexusFile!. The number of trees and partitions should be the same, see examples \n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
if ($numberOfTrees == 0 || $numberOfPartitions == 0)
	{
	print "\nERROR in $NameOfNexusFile!. Trees and/or partitions are not found, see examples \n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}
if (($PDBtaxaFromAln ne "") && ($LengthSeqFromAln != $aa_number))
    {
    print "\nERROR in $NameOfNexusFile!. Length of the sequence of the PDB in the alignment ($LengthSeqFromAln) is different to the length of the alignment ($aa_number) \n";
    print "Type CTRL+C to abort the execution \n";
    my $error = <STDIN>;
    chop($error);
    exit;
    }

print "\n$NameOfNexusFile with sample size $samplesize, length $aa_number amino acids and $numberOfTrees partitions (trees)\n";
$counterLines = 0;



# Extract a fasta alignment
print "\n>>> Creating a fasta alignment from the nexus alignment ... \n";
$ProtASRmyAln_fas = sprintf ("%s.fas", $NameOfNexusFile);
system ("perl NexusToFasta_MA.pl $NameOfNexusFile");
print "\n";


# Extract a phylip alignment
#print "\n>>> Creating a phylip alignment from the nexus alignment ... \n";
#$ProtASRmyAln_phy = sprintf ("%s.phy", $NameOfNexusFile);
#system ("perl NexusToPhylip_MA.pl $NameOfNexusFile");
#print "\n";

# Extract a tree
print "\n>>> Extracting tree from the nexus alignment ... \n";
$ProtASRmyAln_tree = sprintf ("%s.tre", $NameOfNexusFile);
system ("perl NexusToTree_MA.pl $NameOfNexusFile");
print "\n";

#exit;



##############################################
##############################################
# Writing input file for Prot_Evol (MEANFIELD model)
my $ConvergenceNumber = 0;
START:
if ($SubsModel eq "MEANFIELD")
	{
	##############################################
	##############################################
	print "\n>>> Generating input file for Prot_Evol \"$setsdir/Prot_Evol.in\" ... ";

    open (FILE_1,'>',"$setsdir/Prot_Evol.in");
    print FILE_1 "#####################################################################\n";
    print FILE_1 "#                                                                   #\n";
    print FILE_1 "#         Parameters for the program Prot_evol                      #\n";
    print FILE_1 "#                                                                   #\n";
    print FILE_1 "#####################################################################\n";
    print FILE_1 "#===================================================================\n";
    print FILE_1 "# A) Input files defining the protein\n";
    print FILE_1 "PDB=$PDB # file_pdb\n";
    print FILE_1 "CHAIN=  $CHAIN\n";
    print FILE_1 "#SEQ=	tpis.dna	# file_seq (optional)\n";
    print FILE_1 "#PDB=    1tre__A        # as pdb code (must be in FILE_STR)\n";
    print FILE_1 "ALI= $ProtASRmyAln_fas # Related proteins in FASTA format\n";
    print FILE_1 "FILE_STR=$ContactMapFile\n";
    print FILE_1 "## B) Substitution models\n";
    print FILE_1 "MEANFIELD= 1		# Generate substitution models?\n";
    print FILE_1 "# Subst. models are generated based on folding stability, struct.\n";
    print FILE_1 "# conservation and combination of both. Parameters are amino acid\n";
    print FILE_1 "# frequencies and selection parameter Lambda, which is determined\n";
    print FILE_1 "# minimizing the KL divergence between model and regularized\n";
    print FILE_1 "# distribution from PDB seq and input MSA.\n";
    print FILE_1 "OPT_REG=$OPT_REG    ! Automatically determine the regularization param.\n"; # new
    print FILE_1 "SCORE_CV=$SCORE_CV   ! Optimize REG with Cv (1) or |KL_mod-KL_reg| (0)\n"; # new
    print FILE_1 "REG=$REG     ! regularization param. if OPT_REG=0, starting value if OPT_REG=1 \n"; # new
    print FILE_1 "MF_COMP=1    ! Perform (1) or omit (0) mean-field computations of\n"; # new (does not require input)
    print FILE_1 "# stability constrained model (slow), otherwise only wild-type\n";
    print FILE_1 "# computation is performed (faster and often better performing).\n";
    print FILE_1 "#===================================================================\n";
    print FILE_1 "# C)  Amino acid frequencies\n";
    print FILE_1 "REMUT=$REMUT		# Determine a.a. freq twice, the first time \n";
    print FILE_1 "# by fitting observed frequencies with a.a. frequencies alone,\n";
    print FILE_1 "# the second time fitting observed frequencies with full model\n";
    print FILE_1 "# that includes selection.\n";
    print FILE_1 "GET_FREQ=$GET_FREQ		# Allowed: 0,1,2,3\n";
    print FILE_1 "# 0= Use input mutation parameters\n";
    print FILE_1 "# 1= Fit mutation parameters from prot sequences\n";
    print FILE_1 "# 2= Combine fitted mutation model and a.a. frequencies\n";
    print FILE_1 "# 3= Get background distribution from amino acid frequencies\n";
    print FILE_1 "# Parameters of the mutation model if GET_FREQ=0:\n";
    print FILE_1 "FREQ A $fA		# f(A) (if GET_FREQ=0)\n";
    print FILE_1 "FREQ T $fT		# f(T) (if GET_FREQ=0)\n";
    print FILE_1 "FREQ C $fC		# f(C) (if GET_FREQ=0)\n";
    print FILE_1 "FREQ G $fG		# f(G) (if GET_FREQ=0)\n";
    print FILE_1 "kCpG=$kCpG		# # Enhanced rate at CpG dinucleotides \n";
    print FILE_1 "TT_RATIO=$TT_RATIO		# transition-transversion ratio (>1)\n";
    print FILE_1 "TWONUCMUT=$RatioMut		# Ratio between 1-nuc and 2-nuc mutations\n";
    print FILE_1 "#===================================================================\n";
    print FILE_1 "# D) Exchangeability matrix\n";
    print FILE_1 "EXCHANGE=$EXCHANGE	# Allowed: FLUX (default), RATE, EXCH, MUT\n";
    print FILE_1 "MATRIX=$MATRIX		# Empirical exchange matrix (JTT, WAG)\n";
    print FILE_1 "#===================================================================\n";
    print FILE_1 "# E) Thermodynamic model\n";
    print FILE_1 "TEMP=	$TEMP		# Temperature\n";
    print FILE_1 "SU1=	$SU1		# configurational entropy per residue (unfolded)\n";
    print FILE_1 "SC1=    $SC1		# configurational entropy per residue (misfolded)\n";
    print FILE_1 "SC0=    $SC0		# configurational entropy offset (misfolded)\n";
    print FILE_1 "REM=    $REM (1,2,3)	# Use up to 1,2,3 moments of misfolding energy?\n";
    print FILE_1 "A_LOC=    $A_LOC		# Use secondary structure propensities?\n";
    print FILE_1 "#===================================================================\n";
    print FILE_1 "# F) Computations and output\n";
    print FILE_1 "PRINT_E=1		# Print exchangeability matrix at all sites?\n";
    print FILE_1 "FORMAT=PAML		# Use PAML format for exchangeability matrix\n";
    print FILE_1 "ALL_MUTS=0            # Predict the effect of all nucl. mut?\n";
    print FILE_1 "#===================================================================\n";
    print FILE_1 "# G) Simulations of evolution\n"; # not used here
    print FILE_1 "TMAX=   000		# ITMAX: # of substitutions\n"; # old, remove from inputs
    print FILE_1 "Samples= 5		# Independent trajectories simulated\n";
    print FILE_1 "NEUTRAL= 0		# 1:Neutral fitness landscape 0: Fitness=1/(1+exp(DG/T))\n";
    print FILE_1 "NPOP=	10		# effective population size (if MEANFIELD=0, NEUTRAL=0)\n";
    print FILE_1 "#===================================================================\n";
    #print FILE_1 "# Obsolete\n";
    #print FILE_1 "OPT_LAMBDA= $OPT_LAMBDA           # Optimize LAMBDA? (1=Yes default)\n"; # old
    #print FILE_1 "MODEL= $MODEL  		# Optimization criterion. Allowed: NAT ALL DG\n"; # old
    #print FILE_1 "DG_OPT= $DG_OPT      # Target value of DeltaG if OPT_LAMBDA and MODEL=DG\n"; # old
    #print FILE_1 "LAMBDA= $LAMBDA 		# LAMBDA~ NPOP*exp(-DELTA G/TEMP) (if MEANFIELD=1)\n";
    #print FILE_1 "# INPUT_DIR=INPUT/	# Directory where default input files are found.\n";
    #print FILE_1 "#FILE_ENE=	energy_BKV.in       # Contact interaction parameters\n";
    #print FILE_1 "#REM3=	0		# ? Use third cumulant in REM calculation?\n";
    close (FILE_1);
        

	##############################################
	##############################################
	# Running Prot_Evol
        
	print "\n\n>>> Running Prot_evol ... \n\n";
	if (-e "$maindir/*_exchangeability_*.txt")
		{
		system ("rm -f *_exchangeability_*.txt");
		}
    if (-e "$maindir/GlobalWeightedMatrixFileFromProt_Evol.txt")
        {
        system ("rm -f GlobalWeightedMatrixFileFromProt_Evol.txt");
        }
    if (-e "$maindir/MatricesFileFromProt_Evol.txt")
        {
        system ("rm -f MatricesFileFromProt_Evol.txt");
        }
    if (-e "$maindir/GlobalMatrixProt_Evol.dat")
        {
        system ("rm -f GlobalMatrixProt_Evol.dat");
        }
	if (-e "$maindir/Meanfield")
		{
		system ("rm -r Meanfield");			
		}
        
        
	my $ProtEvolStatus = system("./Prot_evol -file Prot_Evol.in");
	if ($ProtEvolStatus != 0)
		{
		print "\nERROR!. Prot_evol failed (exit status ", $ProtEvolStatus >> 8, ")\n";
		print "The substitution models are incomplete, so the ASR would be run on\n";
		print "partial or missing matrices. Check the Prot_evol output above.\n";
		exit(1);
		}
    #exit;

        
    ##############################################
    ##############################################
    # Check Sequence of PDB
    print "\n>>> Checking sequence from PDB ... \n";
    unless (open(FROM_SeqPDB,"$setsdir/PDBseq.txt"))
        {
        print "\nERROR!. Cannot open file: \"$setsdir/PDBseq.txt\"\n\n";
        print "Type CTRL+C to abort the execution \n";
        my $error = <STDIN>;
        chop($error);
        exit;
        }
        
    my $LineOpdb = 0;
    while (<FROM_SeqPDB>) # for each line
        {
        $LineOpdb++;
        if ($LineOpdb == 1)
            {
            my $num6v = "";
            my $num7v = -1;
            ($num6v, $num7v) = split(/=/, $_);
            $num7v =~ s/\n//g; # remove the end of line
            $LengthSeqFromPDB = $num7v;
            }
        if ($LineOpdb == 2)
            {
            my $num6w = "";
            my $num7w = "";
            ($num6w, $num7w) = split(/=/, $_);
            $num7w =~ s/\n//g; # remove the end of line
            $PDBsequenceFromPDB = $num7w;
            }
        }
    print "PDB file with $LengthSeqFromPDB sites \n";
    print "PDB file with sequence $PDBsequenceFromPDB \n";
    
    if (($PDBtaxaFromAln ne "") && ($PDBsequenceFromPDB ne $PDBsequenceFromAlnWithoutGaps))
        {
        print "\nERROR!. The sequence derived from the PDB file is different to the sequence assigned to the PDB in the alignment (without gaps): \n";
        print "Sequence from the PDB file (length $LengthSeqFromPDB): $PDBsequenceFromPDB \n";
        print "Sequence from the alignment assigned to the PDB file (without gaps) (length $LengthSeqFromAlnWithoutGaps): $PDBsequenceFromAlnWithoutGaps \n";
        print "Type CTRL+C to abort the execution \n";
        my $error = <STDIN>;
        chop($error);
        exit;
        }
        
        
        
	##############################################
	##############################################
	# Extract matrices file
	print "\n\n>>> Copying matrix per site into file \"MatricesFileFromProt_Evol.txt\" ... \n";
	system ("mkdir Meanfield");
    
    if ($WTMODEL == 0) # $WTMODEL = 0; MF model
        {
        system("cp *_MF_exchangeability_sites_*.txt MatricesFileFromProt_Evol.txt");
        system("mv *_MF_exchangeability_sites_*.txt Meanfield");
        system("cp *_MF_exchangeability_global_*.txt GlobalWeightedMatrixFileFromProt_Evol.txt");
        system("mv *_MF_exchangeability_global_*.txt Meanfield");
        }
        else # $WTMODEL = 1; WT model
        {
        system("cp *_WT_exchangeability_sites_*.txt MatricesFileFromProt_Evol.txt");
        system("mv *_WT_exchangeability_sites_*.txt Meanfield");
        system("cp *_WT_exchangeability_global_*.txt GlobalWeightedMatrixFileFromProt_Evol.txt");
        system("mv *_WT_exchangeability_global_*.txt Meanfield");
        }
    system("rm *_exchangeability_*.txt");
        
	# remove first line
	system ("perl RemoveFirstLine.pl GlobalWeightedMatrixFileFromProt_Evol.txt");
	system ("perl RemoveFirstLine.pl MatricesFileFromProt_Evol.txt");

	
	if (-e "$setsdir/MatricesFileFromProt_Evol.txt")
		{
		print "   $setsdir/MatricesFileFromProt_Evol.txt was detected ... Ok!";			
		}
	else
		{
		print "\nERROR!. There is not a file \"$setsdir/MatricesFileFromProt_Evol.txt\" in this directory \n";
		print "\nProt_Evol did not run successfully. Check Settings file \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}
	if (-e "$setsdir/GlobalWeightedMatrixFileFromProt_Evol.txt")
		{
		print "   $setsdir/GlobalWeightedMatrixFileFromProt_Evol.txt was detected ... Ok!";			
		}
	else
		{
		print "\nERROR!. There is not a file \"$setsdir/GlobalWeightedMatrixFileFromProt_Evol.txt\" in this directory \n";
		print "\nProt_Evol did not run successfully. Check Settings file \n";
		print "Type CTRL+C to abort the execution \n";
		my $error = <STDIN>;
		chop($error);
		exit;
		}
	
        
	
	##############################################
	##############################################
	# Moving outputfiles from Meanfield to the folder 
	print "\n>>> Creating a RESULTS/Meanfield folder with the output files of Meanfield ... \n";	
    #system ("mv *_AArates.dat Meanfield");
    #system ("mv *_fitness.dat Meanfield");
    #system ("mv *_likelihood.dat Meanfield");
    #system ("mv *_profile_global.txt Meanfield");
    system ("mv *_profiles.txt Meanfield");
    system ("mv *_rate_profile.dat Meanfield");
    #system ("mv *_rate_mut.dat Meanfield");
    #system ("mv *_exchangeability_* Meanfield");
        
    system ("mv *_DeltaG.dat Meanfield");
    system ("mv *_Threading.dat Meanfield");
    #system ("mv Contact_statistics_* Meanfield");
    system ("mv *_summary.dat Meanfield");
    system ("mv Local_interactions.dat Meanfield");
    #system ("mv *_Contact_matrix.cm Meanfield");
    system ("mv *_mutation.dat Meanfield");
    system ("mv E_loc_0.txt Meanfield");
    system ("mv Prot_Evol.in Meanfield");
    system ("mv REM.txt Meanfield"); # new

    ##############################################
    ##############################################
    # Read the alignment column -> PDB residue map written by Prot_evol.
    # One line per alignment column; -1 means the column has no PDB residue, so
    # no structurally constrained matrix was generated for it. Prot_evol numbers
    # the matrices it does emit consecutively, hence the separate $MFsite counter
    # in the per-site loop below: using the column number there would shift every
    # matrix by the number of preceding unmapped columns.
    print "\n>>> Reading the alignment-to-PDB map ... \n";
    my @MapFiles = glob("*.map");
    unless (@MapFiles)
        {
        print "\nERROR!. Prot_evol did not write a .map file in this directory \n";
        exit(1);
        }
    unless (open(FROM_MAP, $MapFiles[0]))
        {
        print "\nERROR!. Cannot open the map file \"$MapFiles[0]\"\n";
        exit(1);
        }
    while (<FROM_MAP>)
        {
        my $MapLine = $_;
        $MapLine =~ s/\r//g;
        $MapLine =~ s/\n//g;
        next if ($MapLine eq "");
        push (@ColumnHasPDBresidue, ($MapLine == -1) ? 0 : 1);
        }
    close (FROM_MAP);
    my $MappedColumns = 0;
    foreach my $m (@ColumnHasPDBresidue) { $MappedColumns += $m; }
    print "$MapFiles[0]: ", scalar(@ColumnHasPDBresidue), " alignment columns, ";
    print "$MappedColumns with a PDB residue, ", scalar(@ColumnHasPDBresidue)-$MappedColumns, " without \n";
    if (scalar(@ColumnHasPDBresidue) != $aa_number)
        {
        print "\nERROR!. The map has ", scalar(@ColumnHasPDBresidue), " entries but the alignment has $aa_number columns \n";
        exit(1);
        }

    system ("mv *.nex.map Meanfield"); # new
    system ("mv *Prot_evol.log Meanfield"); # new
    system ("mv *.DeltaG Meanfield"); # new
    #	system ("mv $ProtASRmyAln_fas Meanfield");
    system ("mv PDBseq.txt Meanfield");
        
        
	##############################################
	##############################################
	# Generate a matrices file for codeml (MyModel_#.dat)
	print "\n>>> Adapting matrices file per site ... ";
	system ("perl MatricesFile_FromProtEvol_to_PAML.pl MatricesFileFromProt_Evol.txt");	
	system ("mv MatricesFileFromProt_Evol.txt Meanfield");
	
	
	##############################################
	##############################################
	# Generate a global matrix file for codeml
    # Obsoleto
    #print "\n\n>>> Adapting a global matrix file ... \n";
    #if ($GLOBALMATRIX == 0) # Global matrix. Mean (0)
    #	{
    #	print "Mean matrix will be printed to GlobalMatrixProt_Evol.txt ... \n\n";
    #	system ("perl MakeSimpleMeanMatrix.pl");
    #	system ("cp GlobalSimpleMatrixFileFromProt_Evol.txt Meanfield");
    #	system ("mv GlobalSimpleMatrixFileFromProt_Evol.txt GlobalMatrixProt_Evol.dat");
    #	system ("mv GlobalWeightedMatrixFileFromProt_Evol.txt Meanfield");
    #	}
    #if ($GLOBALMATRIX == 1) # Global matrix. Mean weighted by frequencies (1)
    #	{
    #	print "Mean matrix weighted with frequencies will be printed to GlobalMatrixProt_Evol.txt ... \n\n";
    #	system ("cp GlobalWeightedMatrixFileFromProt_Evol.txt Meanfield");
    #	system ("mv GlobalWeightedMatrixFileFromProt_Evol.txt GlobalMatrixProt_Evol.dat");
    #	}
	#system ("perl GenerateGlobalMatrices.pl $NameOfNexusFile");
    system ("cp GlobalWeightedMatrixFileFromProt_Evol.txt GlobalMatrixProt_Evol.dat");    # new
    system ("mv GlobalWeightedMatrixFileFromProt_Evol.txt Meanfield"); # new
        
	# Normalize frequencies
    print "\n>>> Normalizing frequencies of the global matrix ... \n\n";
    system ("perl RemoveFirstLine.pl GlobalMatrixProt_Evol.dat");
    system ("perl NormalizeFrequencies.pl GlobalMatrixProt_Evol.dat");
		
        
	} # end MEANFIELD model

print "\n";



##############################################
##############################################
# Writing input file for codeml
print "\n>>> Writing global input file for maximum likelihood computations  ... \n"; # \"$setsdir/GlobalInput.ctl\"
open (FILE_GLOBAL_PAML,'>',"$setsdir/GlobalInput.ctl");
print FILE_GLOBAL_PAML "*      seed = 1234567\n";
print FILE_GLOBAL_PAML "      seqfile = $NameOfNexusFile\n";
print FILE_GLOBAL_PAML "     treefile = $ProtASRmyAln_tree\n";
print FILE_GLOBAL_PAML "     outfile = GlobalOut.txt       * main result file\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "        noisy = 9  * 0,1,2,3,9: how much rubbish on the screen\n";
print FILE_GLOBAL_PAML "      verbose = 2  * 0: concise; 1: detailed, 2: too much\n";
print FILE_GLOBAL_PAML "      runmode = 0  * 0: user tree;  1: semi-automatic;  2: automatic\n";
print FILE_GLOBAL_PAML "                   * 3: StepwiseAddition; (4,5):PerturbationNNI; -2: pairwise\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "      seqtype = 2  * 1:codons; 2:AAs; 3:codons-->AAs\n";
print FILE_GLOBAL_PAML "*    CodonFreq = 0  * 0:1/61 each, 1:F1X4, 2:F3X4, 3:codon table\n";
print FILE_GLOBAL_PAML "*       aaDist = 0  * 0:equal, +:geometric; -:linear, 1-6:G1974,Miyata,c,p,v,a\n";
if ($SubsModel eq "MEANFIELD")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = GlobalMatrixProt_Evol.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "Blosum62")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = Blosum62_MA.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "cpREV64")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = cpREV64.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "Dayhoff")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = dayhoff.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "DayhoffDCMUT")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = dayhoff-dcmut.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "G1974a")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = g1974a.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "G1974c")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = g1974c.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "G1974p")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = g1974p.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "G1974v")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = g1974v.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "Grantham")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = grantham.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "HIVb")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = HIVb_MA.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "HIVw")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = HIVw_MA.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "JTT")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = jones.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "JonesDCMUT")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = jones-dcmut.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "LG")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = lg.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "Miyata")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = miyata.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "MtArt")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = mtArt.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "MtMam")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = mtmam.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "MtRev24")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = mtREV24.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "MtZoa")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = MtZoa.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "RtRev")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = RtREV_MA.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "VT")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = VT_MA.dat * only used for aa seqs with model=empirical(_F)\n";
	}
if ($SubsModel eq "WAG")
	{
	print FILE_GLOBAL_PAML "   aaRatefile = wag.dat * only used for aa seqs with model=empirical(_F)\n";
	}
print FILE_GLOBAL_PAML "                   * dayhoff.dat, jones.dat, wag.dat, mtmam.dat, or your own\n";
print FILE_GLOBAL_PAML "\n";
if ($ModelFreqs == 1)
	{
	print FILE_GLOBAL_PAML "        model = 3\n";
	}
else
	{
	print FILE_GLOBAL_PAML "        model = 2\n";
	}
print FILE_GLOBAL_PAML "                   * models for codons:\n";
print FILE_GLOBAL_PAML "                       * 0:one, 1:b, 2:2 or more dN/dS ratios for branches\n";
print FILE_GLOBAL_PAML "                   * models for AAs or codon-translated AAs:\n";
print FILE_GLOBAL_PAML "                       * 0:poisson, 1:proportional, 2:Empirical, 3:Empirical+F\n";
print FILE_GLOBAL_PAML "                       * 6:FromCodon, 7:AAClasses, 8:REVaa_0, 9:REVaa(nr=189)\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML " *     NSsites = 0 1 * 0:one w;1:neutral;2:selection; 3:discrete;4:freqs;\n";
print FILE_GLOBAL_PAML "                   * 5:gamma;6:2gamma;7:beta;8:beta&w;9:beta&gamma;\n";
print FILE_GLOBAL_PAML "                   * 10:beta&gamma+1; 11:beta&normal>1; 12:0&2normal>1;\n";
print FILE_GLOBAL_PAML "                   * 13:3normal>0\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML " *       icode = 0  * 0:universal code; 1:mammalian mt; 2-10:see below\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML " *       Mgene = 0  * 0:rates, 1:separate;\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML " *   fix_kappa = 0  * 1: kappa fixed, 0: kappa to be estimated\n";
print FILE_GLOBAL_PAML " *       kappa = 1  * initial or fixed kappa\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "*	fix_omega = 0  * 1: omega or omega_1 fixed, 0: estimate \n";
print FILE_GLOBAL_PAML " *       omega = 1.0 * initial or fixed omega, for codons or codon-based AAs\n";
print FILE_GLOBAL_PAML " *       ncatG = 8   * # of categories in the dG or AdG models of rates\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "    fix_alpha = $TypeG  * 0: estimate gamma shape parameter; 1: fix it at alpha\n";
print FILE_GLOBAL_PAML "        alpha = $Alpha * initial or fixed alpha, 0:infinity (constant rate)\n";
print FILE_GLOBAL_PAML "       Malpha = $Malpha  * different alphas for genes\n";
print FILE_GLOBAL_PAML "*        ncatG = 8  * # of categories in dG of NSsites models\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "      fix_rho = $TypeRho  * 0: estimate rho (correlation parameter); 1: fix it at rho\n";
print FILE_GLOBAL_PAML "          rho = $Rho  * initial or fixed rho,   0:no correlation\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "        clock = 0  * 0:no clock, 1:clock; 2:local clock; 3:CombinedAnalysis\n";
print FILE_GLOBAL_PAML "        getSE = 0  * 0: don't want them, 1: want S.E.s of estimates\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "   Small_Diff = 1e-15\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "    cleandata = 0  * remove sites with ambiguity data (1:yes, 0:no)?\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "        method = 1   * 0: simultaneous; 1: one branch at a time\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML " RateAncestor = 1  * (0,1,2): rates (alpha>0) or ancestral states (1 or 2)\n";
print FILE_GLOBAL_PAML " ndata = 1\n";
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML " fix_blength = 0  * 0: ignore, -1: random, 1: initial, 2: fixed\n"; # important!
print FILE_GLOBAL_PAML "\n";
print FILE_GLOBAL_PAML "* 4: invertebrate mt., 5: ciliate nuclear, 6: echinoderm mt.,\n";
print FILE_GLOBAL_PAML "* 7: euplotid mt., 8: alternative yeast nu. 9: ascidian mt.,\n";
print FILE_GLOBAL_PAML "* 10: blepharisma nu\n";
print FILE_GLOBAL_PAML "* These codes correspond to transl_table 1 to 11 of GENEBANK.\n";
print FILE_GLOBAL_PAML "\n";


close (FILE_GLOBAL_PAML); 
system ("chmod a+x *");


##############################################
##############################################
print "\n>>> Computing maximum likelihood for the global alignment ... (this may take some time) \n"; # \"$setsdir/GlobalInput.ctl\"
system ("./codeml GlobalInput.ctl > Log_Global_ASR_ML.txt");

# Check convergence
unless (open(FROM_LOG,"Log_Global_ASR_ML.txt"))
    {
    print "Cannot open file \"Log_Global_ASR_ML.txt\"\n\n";
    print "Type CTRL+C to abort the execution \n";
    my $error = <STDIN>;
    chop($error);
    exit;
    }

my $LineNumberOut = 0;
my $NowOk = -10;
my $ML = 100;
while (<FROM_LOG>) # for each line
    {
    $LineNumberOut++;
    
    if ($_ =~ /Reconstructed ancestral states go into/)
        {
        $NowOk = $LineNumberOut;
        #print "\n Line1 $_";
        }
    
    if ($LineNumberOut == $NowOk + 2) #lnL = -23999.469593 from ProbSitePattern.
        {
        #print "\n Line2 $_";
        my $LnLine = $_;
        $LnLine =~ s/\n//g; # remove the end of line
        
        my @partsX2L = split(/\s+/, $LnLine);
        my $Likel = "";
        $Likel = $partsX2L[2];
        $Likel =~ s/\s//g; # remove blank site
        #print " lnL: $Likel \n";
        $ML = $Likel;
        }
    
    }
close (FROM_LOG);
$ConvergenceNumber++;

# if it did not converge yet
if ($ML >= 100 || $ML eq 'nan')
    {
    print "\nConvergence could not be reached (lnL: $ML). Repeating models ...";
    
    if ($ConvergenceNumber == 10)
        {
        print "\nERROR. Convergence could not be reached after 10 attempts!";
        print "\nCheck the alignment and run again!";
        print "Type CTRL+C to abort the execution \n";
        my $error = <STDIN>;
        chop($error);
        exit;
        }
    else
        {
        goto START;
        }
    }
else
    {
    print "\nMaximum likelihood lnL: $ML";
    }
#print "\nDone! \n";

# Move files
system ("mv GlobalMatrixProt_Evol.dat Meanfield");
system ("mkdir Global_ASR_ML");
system ("mv GlobalOut.txt Global_ASR_ML");
system ("mv rub Global_ASR_ML");
system ("mv rst1 Global_ASR_ML");
system ("mv lnf Global_ASR_ML");
system ("cp rst AncestorsFromGlobalMeanMatrix.txt");
system ("mv rst Global_ASR_ML");
system ("mv GlobalInput.ctl Global_ASR_ML");
system ("mv Log_Global_ASR_ML.txt Global_ASR_ML");


##############################################
##############################################
# Extract optimized tree from the output of PAML
print "\n>>> Extracting optimized tree ... \n"; # from file \"$setsdir/AncestorsFromGlobalMeanMatrix.txt\"


unless (open(FROM_GLOBAL_PAML,"$setsdir/AncestorsFromGlobalMeanMatrix.txt"))
	{
	print "\nERROR!. Cannot open the file AncestorsFromGlobalMeanMatrix.txt. Contact the developer miguelmmmab\@gmail.com\n";
	print "Type CTRL+C to abort the execution \n";
	my $error = <STDIN>;
	chop($error);
	exit;
	}

my $HereAsrCounter = 0;
my $TakeThisLine = 0;	
my $OptimizedTree = "";			
while (<FROM_GLOBAL_PAML>) # for each line
	{
	$HereAsrCounter++;
		
	if ($_ =~ /^Ancestral reconstruction by AAML./) 
		{
		$TakeThisLine = $HereAsrCounter + 2;
		}
	
	if ($HereAsrCounter == $TakeThisLine && $TakeThisLine > 3)
		{
		$OptimizedTree = $_;
		$OptimizedTree =~ s/\n//g; # remove the end of line
		last;	
		}
	}
close (FROM_GLOBAL_PAML);
print "Optimized tree: $OptimizedTree \n";
system ("mv AncestorsFromGlobalMeanMatrix.txt Global_ASR_ML");


# Save the optimized tree from the output of PAML
print "\n>>> Saving the optimized tree ... \n"; # \"$setsdir/OptimizedTreeFile.tre\"
open (FILE_OUT_HERE,'>',"$setsdir/OptimizedTreeFile.tre");
print FILE_OUT_HERE "$OptimizedTree";
close (FILE_OUT_HERE);




##############################################
##############################################
# Generating local alignment files
print "\n\n>>> Generating local alignment files ... \n";
system ("perl NexusToNexus_localAln.pl $NameOfNexusFile");



##############################################
##############################################
# Generating local input files for PAML
print "\n\n>>> Generating local input files for maximum likelihood computations ... \n";

my $site = 0;
my $MFsite = 1;
for ($site = 1; $site<=$aa_number; $site++)
	{		
	my $newfileL = sprintf ("LocalInput_%s.ctl", $site);
	open (FILE_LOCAL_PAML, ">$newfileL");
    
    print "\n> Site: $site";
    
	# Normalize frequencies per site from MF
        #if ($SubsModel eq "MEANFIELD")
        #{
		#print "\n  Normalizing frequencies ...";
        #system ("perl NormalizeFrequencies.pl MyModel_$MFsite.dat");
        #}
	
	
	my $newfileXL = $NameOfNexusFile;		
	$newfileXL = sprintf ("%s_%s.nex", $NameOfNexusFile, $site);
	
			
	print FILE_LOCAL_PAML "*      seed = 1234567\n";
	print FILE_LOCAL_PAML "      seqfile = $newfileXL\n";
	print FILE_LOCAL_PAML "     treefile = OptimizedTreeFile.tre\n";
	print FILE_LOCAL_PAML "     outfile = LocalOut_$site.txt       * main result file\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "        noisy = 9  * 0,1,2,3,9: how much rubbish on the screen\n";
	print FILE_LOCAL_PAML "      verbose = 2  * 0: concise; 1: detailed, 2: too much\n";
	print FILE_LOCAL_PAML "      runmode = 0  * 0: user tree;  1: semi-automatic;  2: automatic\n";
	print FILE_LOCAL_PAML "                   * 3: StepwiseAddition; (4,5):PerturbationNNI; -2: pairwise\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "      seqtype = 2  * 1:codons; 2:AAs; 3:codons-->AAs\n";
	print FILE_LOCAL_PAML "*    CodonFreq = 0  * 0:1/61 each, 1:F1X4, 2:F3X4, 3:codon table\n";
	print FILE_LOCAL_PAML "*       aaDist = 0  * 0:equal, +:geometric; -:linear, 1-6:G1974,Miyata,c,p,v,a\n";
       
    # Does this alignment column map to a residue of the PDB structure? Taken
    # from the .map written by Prot_evol, so it holds whether or not the nexus
    # file names a PDBtaxa. Columns with a residue get the structurally
    # constrained matrix generated for them; the rest fall back to the empirical
    # matrix. $MFsite indexes the generated matrices, which exist only for mapped
    # columns, so it must not be replaced by $site.
    my $HasPDBresidue = $ColumnHasPDBresidue[$site - 1];

	if (($SubsModel eq "MEANFIELD") && ($HasPDBresidue))
		{
        #print " Site found in the PDB, MF is applied\n";
        system ("perl NormalizeFrequencies.pl MyModel_$MFsite.dat");
		print FILE_LOCAL_PAML "   aaRatefile = MyModel_$MFsite.dat * only used for aa seqs with model=empirical(_F)\n";
        $MFsite++;
		}
    if (($SubsModel eq "MEANFIELD") && (!$HasPDBresidue) && ($MATRIX eq "WAG"))
        {
        print "site $site not found in the PDB file, WAG model is applied\n";
        print FILE_LOCAL_PAML "   aaRatefile = wag.dat * only used for aa seqs with model=empirical(_F)\n";
        }
    if (($SubsModel eq "MEANFIELD") && (!$HasPDBresidue) && ($MATRIX eq "JTT"))
        {
        print "site $site not found in the PDB file, JTT model is applied\n";
        print FILE_LOCAL_PAML "   aaRatefile = jones.dat * only used for aa seqs with model=empirical(_F)\n";
        }
	if ($SubsModel eq "Blosum62")
		{
		print FILE_LOCAL_PAML "   aaRatefile = Blosum62_MA.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "cpREV64")
		{
		print FILE_LOCAL_PAML "   aaRatefile = cpREV64.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "Dayhoff")
		{
		print FILE_LOCAL_PAML "   aaRatefile = dayhoff.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "DayhoffDCMUT")
		{
		print FILE_LOCAL_PAML "   aaRatefile = dayhoff-dcmut.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "G1974a")
		{
		print FILE_LOCAL_PAML "   aaRatefile = g1974a.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "G1974c")
		{
		print FILE_LOCAL_PAML "   aaRatefile = g1974c.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "G1974p")
		{
		print FILE_LOCAL_PAML "   aaRatefile = g1974p.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "G1974v")
		{
		print FILE_LOCAL_PAML "   aaRatefile = g1974v.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "Grantham")
		{
		print FILE_LOCAL_PAML "   aaRatefile = grantham.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "HIVb")
		{
		print FILE_LOCAL_PAML "   aaRatefile = HIVb_MA.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "HIVw")
		{
		print FILE_LOCAL_PAML "   aaRatefile = HIVw_MA.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "JTT")
		{
		print FILE_LOCAL_PAML "   aaRatefile = jones.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "JonesDCMUT")
		{
		print FILE_LOCAL_PAML "   aaRatefile = jones-dcmut.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "LG")
		{
		print FILE_LOCAL_PAML "   aaRatefile = lg.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "Miyata")
		{
		print FILE_LOCAL_PAML "   aaRatefile = miyata.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "MtArt")
		{
		print FILE_LOCAL_PAML "   aaRatefile = mtArt.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "MtMam")
		{
		print FILE_LOCAL_PAML "   aaRatefile = mtmam.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "MtRev24")
		{
		print FILE_LOCAL_PAML "   aaRatefile = mtREV24.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "MtZoa")
		{
		print FILE_LOCAL_PAML "   aaRatefile = MtZoa.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "RtRev")
		{
		print FILE_LOCAL_PAML "   aaRatefile = RtREV_MA.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "VT")
		{
		print FILE_LOCAL_PAML "   aaRatefile = VT_MA.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	if ($SubsModel eq "WAG")
		{
		print FILE_LOCAL_PAML "   aaRatefile = wag.dat * only used for aa seqs with model=empirical(_F)\n";
		}
	print FILE_LOCAL_PAML "                   * dayhoff.dat, jones.dat, wag.dat, mtmam.dat, or your own\n";
	print FILE_LOCAL_PAML "\n";
	if ($ModelFreqs == 1)
		{
		print FILE_LOCAL_PAML "        model = 3\n";
		}
	else
		{
		print FILE_LOCAL_PAML "        model = 2\n";
		}
	print FILE_LOCAL_PAML "                   * models for codons:\n";
	print FILE_LOCAL_PAML "                       * 0:one, 1:b, 2:2 or more dN/dS ratios for branches\n";
	print FILE_LOCAL_PAML "                   * models for AAs or codon-translated AAs:\n";
	print FILE_LOCAL_PAML "                       * 0:poisson, 1:proportional, 2:Empirical, 3:Empirical+F\n";
	print FILE_LOCAL_PAML "                       * 6:FromCodon, 7:AAClasses, 8:REVaa_0, 9:REVaa(nr=189)\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML " *     NSsites = 0 1 * 0:one w;1:neutral;2:selection; 3:discrete;4:freqs;\n";
	print FILE_LOCAL_PAML "                   * 5:gamma;6:2gamma;7:beta;8:beta&w;9:beta&gamma;\n";
	print FILE_LOCAL_PAML "                   * 10:beta&gamma+1; 11:beta&normal>1; 12:0&2normal>1;\n";
	print FILE_LOCAL_PAML "                   * 13:3normal>0\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML " *       icode = 0  * 0:universal code; 1:mammalian mt; 2-10:see below\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML " *       Mgene = 0  * 0:rates, 1:separate;\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML " *   fix_kappa = 0  * 1: kappa fixed, 0: kappa to be estimated\n";
	print FILE_LOCAL_PAML " *       kappa = 1  * initial or fixed kappa\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "*	fix_omega = 0  * 1: omega or omega_1 fixed, 0: estimate \n";
	print FILE_LOCAL_PAML " *       omega = 1.0 * initial or fixed omega, for codons or codon-based AAs\n";
	print FILE_LOCAL_PAML " *       ncatG = 8   * # of categories in the dG or AdG models of rates\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "    fix_alpha = $TypeG  * 0: estimate gamma shape parameter; 1: fix it at alpha\n";
	print FILE_LOCAL_PAML "        alpha = $Alpha * initial or fixed alpha, 0:infinity (constant rate)\n";
	print FILE_LOCAL_PAML "       Malpha = $Malpha  * different alphas for genes\n";
	print FILE_LOCAL_PAML "*        ncatG = 8  * # of categories in dG of NSsites models\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "      fix_rho = $TypeRho  * 0: estimate rho (correlation parameter); 1: fix it at rho\n";
	print FILE_LOCAL_PAML "          rho = $Rho  * initial or fixed rho,   0:no correlation\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "        clock = 0  * 0:no clock, 1:clock; 2:local clock; 3:CombinedAnalysis\n";
	print FILE_LOCAL_PAML "        getSE = 0  * 0: don't want them, 1: want S.E.s of estimates\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "   Small_Diff = 1e-15\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "    cleandata = 0  * remove sites with ambiguity data (1:yes, 0:no)?\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "        method = 1   * 0: simultaneous; 1: one branch at a time\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML " RateAncestor = 1  * (0,1,2): rates (alpha>0) or ancestral states (1 or 2)\n";
	print FILE_LOCAL_PAML " ndata = 1\n";
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML " fix_blength = 2  * 0: ignore, -1: random, 1: initial, 2: fixed\n"; # important!
	print FILE_LOCAL_PAML "\n";
	print FILE_LOCAL_PAML "* 4: invertebrate mt., 5: ciliate nuclear, 6: echinoderm mt.,\n";
	print FILE_LOCAL_PAML "* 7: euplotid mt., 8: alternative yeast nu. 9: ascidian mt.,\n";
	print FILE_LOCAL_PAML "* 10: blepharisma nu\n";
	print FILE_LOCAL_PAML "* These codes correspond to transl_table 1 to 11 of GENEBANK.\n";
	print FILE_LOCAL_PAML "\n";

	close (FILE_LOCAL_PAML); 
	system ("chmod a+x *");		
	}

print "\n";


##############################################
##############################################
# Running PAML per site
print "\n>>> Computing site-specific maximum likelihood ... \n";
system ("mkdir Local_ASR_ML");

$site = 0;
for ($site = 1; $site<=$aa_number; $site++)
	{
	my $newfileL = sprintf ("LocalInput_%s.ctl", $site);
	my $newfileXL = sprintf ("%s_%s.nex", $NameOfNexusFile, $site);
	my $newfileLog = sprintf ("Log_Local_ASR_ML_%s.txt", $site);
        
    print "$site($aa_number) "; # ($newfileL)
    system ("./codeml $newfileL > $newfileLog");
        
    system ("mv rub rub_$site");
    system ("mv rst1 rst1_$site");
    system ("mv rst rst_$site");
    system ("cp rst1_$site AncestorsFromGlobalMeanMatrix_$site.txt");
    system ("mv lnf lnf_$site");
	
    system ("mv rub_$site Local_ASR_ML");
    system ("mv rst1_$site Local_ASR_ML");
	#system ("mv rst_$site Local_ASR_ML");
    system ("mv AncestorsFromGlobalMeanMatrix_$site.txt Local_ASR_ML");
    system ("mv lnf_$site Local_ASR_ML");

    system ("mv LocalInput_$site.ctl Local_ASR_ML");
    system ("mv $newfileXL Local_ASR_ML");
    
    system ("mv $newfileLog Local_ASR_ML");
	}

if ($SubsModel eq "MEANFIELD")
    {
    system ("mv MyModel_*.dat Local_ASR_ML");
    }
system ("cp OptimizedTreeFile.tre Global_ASR_ML");
system ("mv OptimizedTreeFile.tre Local_ASR_ML");
#print "\n\nSuccessful! \n";


##############################################
##############################################
# Extracting likelihoods per site 
print "\n\n>>> Extracting likelihoods per site ... \n";
my $newfileLVV = sprintf ("LocalResultsLikelihood.txt");
open (FILE_Ln, ">$newfileLVV");

my @Likelihoods = ();
my $CumLikelihoods = 0;

$site = 0;
for ($site = 1; $site<=$aa_number; $site++)
	{
	my $newfileOUT = sprintf ("LocalOut_%s.txt", $site);
	open (FILE_LOCAL_OUT, "$newfileOUT");	
	
	
	print "\nWriting file: $newfileOUT";
	print FILE_Ln "File: $newfileOUT";
	
	
	my $LineNumberOut = 0;
	while (<FILE_LOCAL_OUT>) # for each line
		{
		$LineNumberOut++;
		
		if ($_ =~ /lnL\(ntime:/) #lnL(ntime:  0  np:  0):     -5.035114      +0.000000
			{
			my $LnLine = $_;	
			$LnLine =~ s/\n//g; # remove the end of line
			
			my @partsX2L = split(/\s+/, $LnLine);
			my $Likel = "";
			$Likel = $partsX2L[4];
			$Likel =~ s/\s//g; # remove blank site
			print " ... lnL: $Likel";	
			print FILE_Ln " ... lnL: $Likel\n";	
			
			$Likelihoods[$site] = $Likel;
			$CumLikelihoods = $CumLikelihoods + $Likel;
			}
		
		}
	close (FILE_LOCAL_OUT);
	system ("mv $newfileOUT Local_ASR_ML");
	}


# Statistics
my $averageFPR = 0;
my $standard_deviationFPR = 0;
my $mFPR = 0;
my $value_for_SDFPR = 0;
my $cum_value_for_SDFPR = 0;
my $varianceFPR = 0;
my $squareFPR = 0;
my $cocientFPR = 0;
my $standard_errorFPR = 0;
my $sig_standard_errorFPR = 0;


$averageFPR = ($CumLikelihoods / $aa_number);	
for ($mFPR = 1; $mFPR <= $aa_number; $mFPR++)
	{
	$value_for_SDFPR = abs($Likelihoods[$mFPR] - $averageFPR);
	$value_for_SDFPR = ($value_for_SDFPR * $value_for_SDFPR);
	$cum_value_for_SDFPR = $cum_value_for_SDFPR + $value_for_SDFPR;
	}
$varianceFPR = ($cum_value_for_SDFPR / $aa_number);
$standard_deviationFPR = sqrt($varianceFPR);

$squareFPR = sqrt($aa_number);
$cocientFPR = (1 / $squareFPR);	
$standard_errorFPR = ($cocientFPR * $standard_deviationFPR);
$sig_standard_errorFPR = ($standard_errorFPR * 1.96);


print "\nTotal likelihood: $CumLikelihoods. Average among sites: $averageFPR, 95%CI: $sig_standard_errorFPR\n";
print FILE_Ln "\nTotal likelihood: $CumLikelihoods. Average among sites: $averageFPR, 95%CI: $sig_standard_errorFPR\n";
close (FILE_Ln);



##############################################
##############################################
# Moving output files to the RESULTS folder
print "\n>>> Moving output files to the RESULTS folder ... \n";
system ("mv $newfileLVV RESULTS");
if ($SubsModel eq "MEANFIELD")
	{
	system ("mv Meanfield RESULTS");
	}
system ("mv Global_ASR_ML RESULTS");
system ("mv $ProtASRmyAln_fas RESULTS");
#system ("mv $ProtASRmyAln_phy RESULTS");
system ("mv $ProtASRmyAln_tree RESULTS");



##############################################
##############################################
# Printing global ancestral proteins
print "\n>>> Printing ancestral protein sequences ... \n";

my $FinalTree = "";
my @MarginalML = ();
my $margLine = 0;
my @JointML = ();
my $jointLine = 0;
open (FILE_OUT_ASR,'>',"$setsdir/InferredAncestralProteins.txt");

print "Working on site ...\n";

my $SiteNum = 0;
for ($SiteNum = 1; $SiteNum<=$aa_number; $SiteNum++) # for each output file "site"
	{
	print "$SiteNum($aa_number) ";
	my $SiteFile = sprintf ("rst_%s", $SiteNum);
	unless (open(FILE_IN_site,$SiteFile))
		{
		print "Cannot open file \"$file\"\n";
		print "It seems a problem from the ASR, check previous errors\n";
		exit;
		}

	
	my $HereLinesNumber = 0;
	my $TreeNumberLine = -1;
	my $MarginalASR = 0;
	my $MarginalASRNumberLine = -1;
	my $MarginalASRdone = 0;
	my $JointASR = 0;
	my $JointASRNumberLine = -1;
	
	$margLine = 0;
	$jointLine = 0;
	
	while (<FILE_IN_site>) 
		{
		$HereLinesNumber++;

		if ($SiteNum == 1) 
			{
			# extract the final tree
			if ($_ =~ /^tree with node labels for Rod Page's TreeView/)
				{
				$TreeNumberLine = $HereLinesNumber + 1;
				}
			if ($HereLinesNumber == $TreeNumberLine)
				{
				$FinalTree = $_; 
				}
			
			# extract the final sequences Marginal
			if ($_ =~ /^List of extant and reconstructed sequences/ && $MarginalASR == 0 && $JointASR == 0)
				{
				$MarginalASR++;
				$MarginalASRNumberLine = $HereLinesNumber + 4;
				}
			if ($MarginalASR > 0 && $HereLinesNumber >= $MarginalASRNumberLine)
				{
				$margLine++;
				my $lineHereThis = $_;
				$lineHereThis =~ s/\n//g; # remove the end of line
				$MarginalML[$margLine][$SiteNum] = $lineHereThis;
				}
			if ($_ =~ /^$/ && $MarginalASR > 0 && $HereLinesNumber >= $MarginalASRNumberLine)
				{
				$MarginalASR = -1;
				$MarginalASRdone++;
				}
			
			# extract the final sequences Joint
			if ($_ =~ /^List of extant and reconstructed sequences/ && $JointASR == 0 && $MarginalASRdone == 1)
				{
				$JointASR++;
				$JointASRNumberLine = $HereLinesNumber + 4;
				}
			if ($JointASR > 0 && $HereLinesNumber >= $JointASRNumberLine)
				{
				$jointLine++;
				my $lineHereThis2 = $_;
				$lineHereThis2 =~ s/\n//g; # remove the end of line
				$JointML[$jointLine][$SiteNum] = $lineHereThis2;				
				}
			if ($_ =~ /^$/ && $JointASR > 0 && $HereLinesNumber >= $JointASRNumberLine)
				{
				$JointASR = -1;
				}			
			}
		else
			{
			# extract the final sequences Marginal
			if ($_ =~ /^List of extant and reconstructed sequences/ && $MarginalASR == 0 && $JointASR == 0)
				{
				$MarginalASR++;
				$MarginalASRNumberLine = $HereLinesNumber + 4;
				}
			if ($MarginalASR > 0 && $HereLinesNumber >= $MarginalASRNumberLine)
				{
				if ($_ =~ /^node /)
					{
					$margLine++;
					my $lineHereThis = $_;
					$lineHereThis =~ s/\n//g; # remove the end of line
					my @partsX2L2 = split(/\s+/, $lineHereThis);
					my $stateHere = "";
					$stateHere = $partsX2L2[2];
					$stateHere =~ s/\s//g; # remove blank site
					$MarginalML[$margLine][$SiteNum] = $stateHere;
					}
				else
					{
					$margLine++;
					my $lineHereThis = $_;
					$lineHereThis =~ s/\n//g; # remove the end of line
					my @partsX2L2 = split(/\s+/, $lineHereThis);
					my $stateHere = "";
					$stateHere = $partsX2L2[1];
					$stateHere =~ s/\s//g; # remove blank site
					$MarginalML[$margLine][$SiteNum] = $stateHere;
					}
				}
			if ($_ =~ /^$/ && $MarginalASR > 0 && $HereLinesNumber >= $MarginalASRNumberLine)
				{
				$MarginalASR = -1;
				$MarginalASRdone++;
				}
			
			# extract the final sequences Joint
			if ($_ =~ /^List of extant and reconstructed sequences/ && $JointASR == 0 && $MarginalASRdone == 1)
				{
				$JointASR++;
				$JointASRNumberLine = $HereLinesNumber + 4;
				}
			if ($JointASR > 0 && $HereLinesNumber >= $JointASRNumberLine)
				{
				if ($_ =~ /^node /)
					{
					$jointLine++;
					my $lineHereThis2 = $_;
					$lineHereThis2 =~ s/\n//g; # remove the end of line
					my @partsX2L3 = split(/\s+/, $lineHereThis2);
					my $stateHere2 = "";
					$stateHere2 = $partsX2L3[2];
					$stateHere2 =~ s/\s//g; # remove blank site
					$JointML[$jointLine][$SiteNum] = $stateHere2;	
					}
				else
					{
					$jointLine++;
					my $lineHereThis2 = $_;
					$lineHereThis2 =~ s/\n//g; # remove the end of line
					my @partsX2L3 = split(/\s+/, $lineHereThis2);
					my $stateHere2 = "";
					$stateHere2 = $partsX2L3[1];
					$stateHere2 =~ s/\s//g; # remove blank site
					$JointML[$jointLine][$SiteNum] = $stateHere2;	
					}
				}
			if ($_ =~ /^$/ && $JointASR > 0 && $HereLinesNumber >= $JointASRNumberLine)
				{
				$JointASR = -1;
				}	
			}
			
		} # end lines
		
	} # end files "site"

print FILE_OUT_ASR "Optimized ML tree\n";	
print FILE_OUT_ASR $FinalTree;	
print FILE_OUT_ASR "\n";	
print FILE_OUT_ASR "Marginal ML reconstruction\n";
my $SiteNum = 0;
my $totalMarg = $margLine;
for ($margLine = 1; $margLine<=$totalMarg; $margLine++) # for each output file "site"
	{
	for ($SiteNum = 1; $SiteNum<=$aa_number; $SiteNum++) # for each output file "site"
		{
		print FILE_OUT_ASR $MarginalML[$margLine][$SiteNum];
		}
	print FILE_OUT_ASR "\n";
	}
#print FILE_OUT_ASR "\n";
print FILE_OUT_ASR "Joint ML reconstruction\n";
my $SiteNum = 0;
my $totalJoint = $jointLine;
for ($jointLine = 1; $jointLine<=$totalJoint; $jointLine++) # for each output file "site"
	{
	for ($SiteNum = 1; $SiteNum<=$aa_number; $SiteNum++) # for each output file "site"
		{
		print FILE_OUT_ASR $JointML[$jointLine][$SiteNum];
		}
	print FILE_OUT_ASR "\n";
	}
print FILE_OUT_ASR "\n";
close (FILE_OUT_ASR);


# cleaning and moving
system ("mv rst_* Local_ASR_ML");
system ("mv Local_ASR_ML RESULTS");
system ("mv InferredAncestralProteins.txt RESULTS");
print "\n\n>>> Cleaning ... \n";
system ("rm -f GenerateGlobalMatrices.pl");
system ("rm -f MatricesFile_FromProtEvol_to_PAML.pl");
system ("rm -f NexusToNexus_localAln.pl");
system ("rm -f NexusToTree_MA.pl");
system ("rm -f MakeSimpleMeanMatrix.pl");
system ("rm -f NexusToFasta_MA.pl");
system ("rm -f NexusToPhylip_MA.pl");
system ("rm -f RemoveFirstLine.pl");
system ("rm -f NormalizeFrequencies.pl");
system ("rm -f CheckConvergence.pl");
system ("rm -f codeml");
system ("rm -f *.dat");
system ("rm -f structures.in");
system ("rm -f Prot_evol");



##############################################
##############################################
#### END ####
print "\n>>> ProtASR done! \n\n";

exit;













