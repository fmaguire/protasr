# Annotated example run

This walkthrough shows what *ProtASR* prints to the screen when running the `Cytochrome_P450` example (version A). It accompanies the [manual](manual.md).

> **Note:** this transcript predates the current source code, so the exact text, some parameters (such as `TMAX` and `LAMBDA`) and the *Prot_evol* output filenames differ from what you will see. The overall sequence of steps is the same. Long sections are elided with `… Text …`.

## 1. Set up the working directory

Copy everything in `src/` into `Cytochrome_P450_Input/`, which becomes the working directory:

```text
Cytochrome_P450_Input Miguel$ ls
1Z10.pdb        Makefile        ProtASR_main.pl Scripts CytochromeP450_Aln_Tree.nex     PAML_src        Prot_evol_src           Settings.txt
```

## 2. Compile ProtASR

This compiles *Prot_evol* and *PAML*, then copies the executables into the working directory.

```text
Cytochrome_P450_Input Miguel$ make all

Compiling Prot_evol ..
/Applications/Xcode.app/Contents/Developer/usr/bin/make -C Prot_evol_src clean
rm -fr Prot_evol_mean_field.o REM.o Mean-field.o meta_Mean-field.o random3.o Fit_mutation.o Get_pars_pop_dyn.o Codes.o Input.o gen_code.o mutation.o allocate.o read_pdb.o read.o  Print_Mean-field.o output.o fits.o optimization.o Prot_evol
/Applications/Xcode.app/Contents/Developer/usr/bin/make -C Prot_evol_src all
gcc -O2   -c -o Prot_evol_mean_field.o Prot_evol_mean_field.c
gcc -O2   -c -o REM.o REM.c
gcc -O2   -c -o Mean-field.o Mean-field.c
gcc -O2   -c -o meta_Mean-field.o meta_Mean-field.c
gcc -O2   -c -o random3.o random3.c
gcc -O2   -c -o Fit_mutation.o Fit_mutation.c
gcc -O2   -c -o Get_pars_pop_dyn.o Get_pars_pop_dyn.c
gcc -O2   -c -o Codes.o Codes.c
Codes.c:102:54: warning: array index 4 is past the end of the array (which contains 4 elements) [-Warray-bounds]
  sscanf(string, "%s%s%s%s", nuc[0], nuc[1], nuc[3], nuc[4]);
                                                     ^   ~
Codes.c:98:3: note: array 'nuc' declared here
  char string[200], nuc[4][3];
  ^
1 warning generated.
gcc -O2   -c -o Input.o Input.c
gcc -O2   -c -o gen_code.o gen_code.c
gcc -O2   -c -o mutation.o mutation.c
gcc -O2   -c -o allocate.o allocate.c
gcc -O2   -c -o read_pdb.o read_pdb.c
gcc -O2   -c -o read.o read.c
gcc -O2   -c -o Print_Mean-field.o Print_Mean-field.c
gcc -O2   -c -o output.o output.c
gcc -O2   -c -o fits.o fits.c
gcc -O2   -c -o optimization.o optimization.c
gcc Prot_evol_mean_field.o REM.o Mean-field.o meta_Mean-field.o random3.o Fit_mutation.o Get_pars_pop_dyn.o Codes.o Input.o gen_code.o mutation.o allocate.o read_pdb.o read.o  Print_Mean-field.o output.o fits.o optimization.o -o Prot_evol -lm -L/usr/lib64/libg2c.so.0.0.0
ld: warning: directory not found for option '-L/usr/lib64/libg2c.so.0.0.0'
Done!

Compiling codeml (PAML) ..
/Applications/Xcode.app/Contents/Developer/usr/bin/make -C PAML_src
cc  -O4 -funroll-loops -fomit-frame-pointer -finline-functions -o codeml codeml.c tools.c -lm
clang: warning: -O4 is equivalent to -O3
clang: warning: -O4 is equivalent to -O3

… Text …

Done!

Cytochrome_P450_Input Miguel$ ls
1Z10.pdb        Makefile        ProtASR_main.pl Prot_evol_src           Settings.txt
CytochromeP450_Aln_Tree.nex     PAML_src        Prot_evol       Scripts codeml
```

The executables `Prot_evol` and `codeml` are now present in the directory.

Alternatively, prebuilt executables for Debian Linux and Mac OS X 10.10.5 (Yosemite) are in `bin/`. To use them, copy them to the working directory.

## 3. Check the inputs

Before running *ProtASR*, check that **all the required files and folders are present**, including the Settings file, the PDB file and the alignment with its tree.

```text
 Cytochrome_P450_Input Miguel$ ls
1Z10.pdb        Makefile        ProtASR_main.pl Prot_evol_src           Settings.txt
CytochromeP450_Aln_Tree.nex     PAML_src        Prot_evol       Scripts codeml
```

## 4. Run ProtASR

```text
Cytochrome_P450_Input Miguel$ perl ProtASR_main.pl Settings.txt

****************************************************************************************************************
- ProtASR.pl 2.5 -
Miguel Arenas & Ugo Bastolla
Centre for Molecular Biology "Severo Ochoa" - CSIC
Madrid
2014-2023

ProtASR does:
- Read Settings file
- Read nexus alignment file (should include tree/s, see examples)
- Generate a matrix per site with Prot_evol
- Run Prot_evol
- Generate input files for PAML
- Optimize a global tree with PAML
- Run ASR per site with PAML
- Generate ancestral sequences
ProtASR requires PAML installed to run on the command line (executable file must be in the "source" folder)
****************************************************************************************************************

>>> Input file uploaded: Settings.txt

>>> ProtASR directory detected: .

>>> Settings directory detected: .

>>> OS detected: darwin (Mac OS X):
  darwin
  darwin-thread-multi-2level

>>> Checking executable files ...

   ./PAML_src/codeml was detected ... Ok!
   ./Prot_evol_src/Prot_evol was detected ... Ok!

>>> Moving executables ...

>>> Creating a RESULTS folder (previous "RESULTS" folder is removed) ...
```

### Read the Settings file

This should be fast.

```text
>>> Reading Settings from input file ...

 > Dataset and tree/s
   Target alignment file: CytochromeP450_Aln_Tree.nex ...   ./CytochromeP450_Aln_Tree.nex was detected ... Ok!
   Substitution model: MEANFIELD
   Apply frequencies from the model (0: No, 1: Yes): 0
   Estimate (0) or fix (1) gamma shape parameter: 1
   Gamma shape parameter value. Initial or fixed alpha, 0:infinity (constant rate): 0
   Different alphas for genes, introduce a number: 0
   Estimate (0) or fix (1) rho (correlation parameter): 1
   Rho (correlation parameter). Initial or fixed rho, 0:no correlation: 0

 > Settings for the "Meanfield" substitution model
  > Defining the protein
   PDB: 1Z10.pdb ...    ./1Z10.pdb was detected ... Ok!
   CHAIN: A
  > Thermodynamics
   TEMP: 0.5
   Configurational entropy per residue (unfolded): 0.065
   Configurational entropy per residue (misfolded): 0.065
   Configurational entropy offset (misfolded): 0.0
   Moment of misfolding energy (REM): 2
   Coefficient of local interactions: 0
   Contacts map file: structures.in ...   ./structures.in was detected ... Ok!
  > Meanfield model
   Number of substitutions to evaluate the model (TMAX): 0
   LAMBDA: 0.90
   Optimize LAMBDA: 1
   Target value of DeltaG (if OPT_LAMBDA): -1
   MODEL: ALL
  > Wild Type model
   Wild Type model: 1
  > Mutation model
   Global matrix: 0
   Matrix: 0
   Exchangeability: FLUX
   Matrix: JTT
   Get nucleotide frequencies from sequence: 2
   Improve mutation parameters after selection?: 0
   Frequency for A: 0.25
   Frequency for T: 0.25
   Frequency for C: 0.25
   Frequency for G: 0.25
   CpG transition ratio: 2
   Transition transversion ratio (Kappa): 1.3
   Ratio between 1-nuc and 2-nuc mutations: 0.25
```

### Read the alignment and tree

This should be fast.

```text
>>> Reading Settings from data file "./CytochromeP450_Aln_Tree.nex" ...
   CytochromeP450_Aln_Tree.nex with sample size 5, length 465 amino acids and 1 partitions (trees)

>>> Creating a fasta alignment from the nexus alignment ...

- NexusToFasta_MA.pl -> Directory detected: /Users/Miguel/Desktop/Cytochrome_P450_Input
> Input file uploaded: CytochromeP450_Aln_Tree.nex
> Reading input file "CytochromeP450_Aln_Tree.nex" ...

>>> Extracting tree from the nexus alignment ...

- NexusToTree_MA.pl -> Directory detected: /Users/Miguel/Desktop/Cytochrome_P450_Input
> Input file uploaded: CytochromeP450_Aln_Tree.nex
> Reading input file "CytochromeP450_Aln_Tree.nex" ...

>>> Generating input file for Prot_Evol "./Prot_Evol.in" ...
```

### Run Prot_evol

This should be fast. *Prot_evol* first prints the sequence of the PDB file:

```text
>>> Running Prot_evol ...

Reading parameters in Prot_Evol.in
A 1 chains to read
A 1 chains to read
PDB 1Z10 chain A nres=465
Contact type c, thr= 4.50, 1187 native contacts
Sequence:            KGKLPPGPTPLPFIGNYLQLNTEQMYNSLMKISERYGPVFTIHLGPRRVVVLCGHDAVREALVDQAEEFSGRGEQATFDWVFKGYGVVFSNGERAKQLRRFSIATLRDFGVGKRGIEERIQEEAGFLIDALRGTGGANIDPTFFLSRTVSNVISSIVFGDRFDYKDKEFLSLLRMMLGIFQFTSTSTGQLYEMFSSVMKHLPGPQQQAFQLLQGLEDFIAKKVEHNQRTLDPNSPRDFIDSFLIRMQEEEKNPNTEFYLKNLVMTTLNLFIGGTETVSTTLRYGFLLLMKHPEVEAKVHEEIDRVIGKNRQPKFEDRAKMPYMEAVIHEIQRFGDVIPMSLARRVKKDTKFRDFFLPKGTEVYPMLGSVLRDPSFFSNPQDFNPQHFLNEKGQFKKSDAFVPFSIGKRNCFGEGLARMELFLFFTTVMQNFRLKSSQSPKDIDVSPKHVGFATIPRNYTMSFLPR
```

It can then print information about the secondary structure:

```text
Secondary structure: CCCCCCCCCCCCCCCHHHHHHHHHHHHHHHHHHHHHHCEEEEEECCEEEEEECHHHHHHHHHHCCCCCCCEECCHHHHHHHHHCCCCCCCHHHHHHHHHHHHHHHHHHHCCCHHHHHHHHHHHHHHHHHHHHHHCCCCCCHHHHHHHHHHHHHHHHHHHCCCCCCHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHCCCHHHHHHHHHHHHHHHHHHHHHHHHHHCCCCCCCCHHHHHHHHHHHHHCCCCCCCCHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHCCCCCCHHHHHHHHHHHHHHHHHHHHHHHCCCCCCCEECCCCEECCCCEECCCCEEEEHHHHHHHCCCCCCCCCCCHHHHHHCCCCCCCCCCCCCCCCCCCCCCCHHHHHHHHHHHHHHHHHHHEEEEECCHHHHHCCCEEEECCCEEECCCCEEEEEC
16 states:           CCCCCCCCCCCCCCC01234HHHHHHHHHHHHHHHHXABEEEEYCABEEEEYC01234HHHHXCCCCCCABYCC01234HHHXCCCCCCC01234HHHHHHHHHHHHHXCCC01234HHHHHHHHHHHHHHHHXCCCCCC01234HHHHHHHHHHHHHXCCCCCC01234HHHHHHHHHHHHHHHHHHHHHHHHHHHHXCCC01234HHHHHHHHHHHHHHHHHHHHXCCCCCCCC01234HHHHHHHXCCCCCCCC01234HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHXCCCCCC01234HHHHHHHHHHHHHHHHHXCCCCCCABYCCCABYCCCABYCCCABEEE01234HXCCCCCCCCCCC01234XCCCCCCCCCCCCCCCCCCCCCCC01234HHHHHHHHHHHHHHBEEEYCC01234CCABEEYCCABEYCCCABEEEYC
Allocating native contact matrix, L=465 Nc=1187
Writing contact matrix in file 1Z10A_Contact_matrix.cm
Extracting DNA sequence from AA sequence
```

The sequence of the PDB file is printed again:

```text
# KGKLPPGPTPLPFIGNYLQLNTEQMYNSLMKISERYGPVFTIHLGPRRVVVLCGHDAVRE
# ALVDQAEEFSGRGEQATFDWVFKGYGVVFSNGERAKQLRRFSIATLRDFGVGKRGIEERI
# QEEAGFLIDALRGTGGANIDPTFFLSRTVSNVISSIVFGDRFDYKDKEFLSLLRMMLGIF
# QFTSTSTGQLYEMFSSVMKHLPGPQQQAFQLLQGLEDFIAKKVEHNQRTLDPNSPRDFID
# SFLIRMQEEEKNPNTEFYLKNLVMTTLNLFIGGTETVSTTLRYGFLLLMKHPEVEAKVHE
# EIDRVIGKNRQPKFEDRAKMPYMEAVIHEIQRFGDVIPMSLARRVKKDTKFRDFFLPKGT
# EVYPMLGSVLRDPSFFSNPQDFNPQHFLNEKGQFKKSDAFVPFSIGKRNCFGEGLARMEL
# FLFFTTVMQNFRLKSSQSPKDIDVSPKHVGFATIPRNYTMSFLPR
```

### Fit the SCS model

```text
# 5 sequences with on average 465 residues each read in file CytochromeP450_Aln_Tree.nex.fas
A 115.000  E 187.000  Q 136.000  D 141.000  N 107.000  L 257.000  G 207.000  K 171.000  S 155.000  V 162.000  R 189.000  T 158.000  P 164.000  I 138.000  M 96.000  F 263.000  Y 72.000  C 12.000  W 7.000  H 53.000

Writing 1Z10A_mutation.dat
Initial Mut_par:  0.25 0.25 0.25 0.25 2 1.3 0.25
Likelihood= -419.77 Npar=7

Maximize ML by steepest ascent, starting: 0.25 0.25 0.25 0.25 1 1 0
### Free par.= 3
it= 0 lik= -434.254  Mut:  0.25 0.25 0.25 0.25 1 1 0
it= 1 lik= -420.558  Mut:  0.253 0.253 0.253 0.241 1 1 0
it= 2 lik= -408.540  Mut:  0.256 0.256 0.256 0.232 1 1 0
it= 3 lik= -398.470  Mut:  0.259 0.259 0.259 0.223 1 1 0
it= 4 lik= -390.338  Mut:  0.262 0.262 0.259 0.216 1 1 0
it= 5 lik= -383.080  Mut:  0.265 0.265 0.256 0.213 1 1 0
… Text (more iterations) …
it= 7 lik= -343.721  Mut:  0.306 0.265 0.238 0.191 2.17 1 0.05
it= 7 lik= -343.751  Mut:  0.306 0.265 0.238 0.191 2.17 1 0.05#AA:   A  E Likelihood computed from amino acid sequence
Obtaining mutational parameters from ML fit plus amino acid sequence
#AA:   A        E       Q       D       N       L       G       K       S       V       R       T       P       I       M       F       Y       C       W       H
#Pobs: 0.041    0.067   0.049   0.051   0.038   0.092   0.074   0.061   0.056   0.058   0.068   0.057   0.059   0.049   0.034   0.094   0.026   0.004   0.003   0.019
#Pmut: 0.042    0.064   0.047   0.049   0.039   0.093   0.072   0.061   0.059   0.060   0.069   0.057   0.056   0.052   0.033   0.087   0.028   0.008   0.004   0.021
#DP:   -0.001   0.003   0.001   0.002   -0.001  -0.001  0.002   0.001   -0.004  -0.002  -0.001  -0.000  0.003   -0.002  0.002   0.007   -0.002  -0.004  -0.002  -0.002

Mut_par:  0.306 0.265 0.238 0.191 2.33 1 0
Likelihood= -342.92

###
### End of computation of background distributions
###

Dividing contact energies by T= 0.50
Writing E_loc_0.txt
### Contact statistics
1081 contact matrices found in file structures.in
Selecting fragments of 465 residues with 910 < NC < 1840
(NC/L ~ 4.00 - 8.07^(-1/3) +/- 1.00)
9488 fragments used for statistics
Fraction of discarded contact matrices: 0.084
Minimum contact distance IJ_MIN= 4
<NC>= 1098 M2(NC)/<NC>^2= 0.0067 M3(NC)/<NC>^3= 0.000162
Writing Contact_statistics_465.dat
T= 0.5 sU1= 0.06 sC1= 0.06 sC0= 0.00 L=465
DeltaG/T= -123.24
Writing 1Z10A_DeltaG.dat
Temperature with smallest DG: T=0.10
### Contact statistics
1081 contact matrices found in file structures.in
Selecting fragments of 465 residues with 910 < NC < 1840
(NC/L ~ 4.00 - 8.07^(-1/3) +/- 1.00)
T= 0.50 L= 465 S_U=30.22 S_C=30.22
THREADING results:
<U^2>= 146
<EC>= -37.9           /L=  -0.0815
<(EC-<EC>)^2>/2=  89.56  /L=    0.193
<(EC-<EC>)^3>/6= -15.68  /L=  -0.0337
CONTFREQ results:
<U^2>= 146
E1= -37.9
<(EC-<EC>)^2>/2=  98.18  E22= 65 E23= 26 E24= 7
<(EC-<EC>)^3>/6=   0.00  E321= 0 E332= 0
        E342= 0 E343_2= -20 E343_3= 0   E353=0 E363= 0
E36 used: YES
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_Threading.dat
Writing 1Z10A_summary.dat
Wild type mutants. DG_wt=-123.24 REM=2
8835 mutants computed
#Lambda log_likelihood
0.000 -2.853
0.100 -2.797
0.200 -2.749
0.300 -2.711
0.400 -2.681
0.500 -2.660
0.600 -2.646
0.700 -2.638
0.800 -2.636
0.900 -2.640
1.000 -2.648
1.100 -2.660
Optimal likelihood= -2.636 Lambda=0.783

### Mean-field computations
Mean field distribution, native state Lambda=0.000
#iteration DeltaG Tfreeze factor Kul-Leib KL+Lambda*E_nat convergence (Lambda=0.00 T=0.50 SC=30.22 SU=30.22)
 0      74.05   1.56    1.00    0.00    0.00    0
 1      74.05   1.56    1.00    0.00    0.00    0
Mean field distribution, native state Lambda=0.050
#iteration DeltaG Tfreeze factor Kul-Leib KL+Lambda*E_nat convergence (Lambda=0.05 T=0.50 SC=30.22 SU=30.22)
 0      74.05   1.56    1.00    0.00    -2.24   0.0031
 1      70.96   1.71    1.00    0.66    -2.93   0.00019
 2      70.81   1.71    1.00    0.73    -2.93   1.4e-05
 3      70.80   1.71    1.00    0.73    -2.93   1.1e-06
 4      70.80   1.71    1.00    0.73    -2.93   8.5e-08
Mean field distribution, native state Lambda=0.100
#iteration DeltaG Tfreeze factor Kul-Leib KL+Lambda*E_nat convergence (Lambda=0.10 T=0.50 SC=30.22 SU=30.22)
 0      70.80   1.71    1.00    0.73    -6.59   0.0033
 1      67.94   1.90    1.00    2.94    -7.40   0.00043
 2      67.58   1.93    1.00    3.25    -7.42   6.6e-05
 3      67.51   1.93    1.00    3.30    -7.42   1e-05
 4      67.50   1.93    1.00    3.30    -7.42   1.7e-06
 5      67.50   1.93    1.00    3.31    -7.42   2.7e-07
Mean field distribution, native state Lambda=0.150
#iteration DeltaG Tfreeze factor Kul-Leib KL+Lambda*E_nat convergence (Lambda=0.15 T=0.50 SC=30.22 SU=30.22)
 0      67.50   1.93    1.00    3.31    -12.78  0.0035
 1      64.67   2.17    1.00    7.44    -13.74  0.00073
 2      64.00   2.21    1.00    8.28    -13.78  0.00017
 3      63.81   2.22    1.00    8.49    -13.78  4.1e-05
 4      63.76   2.22    1.00    8.54    -13.78  9.9e-06
 5      63.74   2.23    1.00    8.55    -13.78  2.4e-06
 6      63.74   2.23    1.00    8.55    -13.78  5.9e-07
… Text (more iterations to optimize Lambda by ML until reach convergence) …
23      -58.98  1.48    1.00    56.24   14.01   0.00084
24      -59.03  1.50    1.00    55.65   13.38   0.00072
Using distribution with minimum convergence error 5.15e-07
DG= -59.029
Maximum likelihood complete model: -2.71 optimal Lambda=0.716
```

A warning can appear if Lambda does not reach the best convergence. This does not affect the ASR, because a Lambda optimized over a number of steps is sufficient.

### Write the Prot_evol output files

This should be fast. The files are described in the [manual](manual.md#44-output-files).

```text
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_fitness.dat
### End of mean-field computations
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_likelihood.dat
Meanfield model, type ALL
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_MF_AA_profiles.txt
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_MF_AA_profile_global.txt
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_rate_mut.dat
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_MF_exchangeability_HB_JTT_FLUX.txt
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_MF_rate_profile.dat
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_MF_exchangeability_JTT_FLUX.txt
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_AArates.dat
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_WT_AA_profiles.txt
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_WT_AA_profile_global.txt
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_rate_mut.dat
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_WT_exchangeability_HB_JTT_FLUX.txt
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_WT_rate_profile.dat
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_WT_exchangeability_JTT_FLUX.txt
Writing 1Z10A_MF_LAMBDA_OPT_ALL_REM2_T0.50_SU0.065_GC0.43_CpG2_AArates.dat
```

### Convert global parameters to PAML format

*ProtASR* adapts the global evolutionary parameters generated by *Prot_evol* to the *PAML* format.

```text
>>> Copying matrix per site into file "MatricesFileFromProt_Evol.txt" ...

> Matrices file uploaded: GlobalWeightedMatrixFileFromProt_Evol.txt
> Reading ... Ok!

> Matrices file uploaded: MatricesFileFromProt_Evol.txt
> Reading ... Ok!
   ./MatricesFileFromProt_Evol.txt was detected ... Ok!   ./GlobalWeightedMatrixFileFromProt_Evol.txt was detected ... Ok!
>>> Creating a RESULTS/Mean-field folder with the output files of Mean-field ...

>>> Adapting matrices file per site ...
- MatricesFile_FromProtEvol_to_PAML.pl -

> Adapting matrices file generated with Prot_Evol
> Matrices file uploaded: MatricesFileFromProt_Evol.txt
> Reading matrix per site ...
1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29

… Text …

448 449 450 451 452 453 454 455 456 457 458 459 460 461 462 463 464 465
Detected 465 matrices ...
> Adapting matrix per site ...
1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29

… Text …

448 449 450 451 452 453 454 455 456 457 458 459 460 461 462 463 464 465

>>> Adapting a global matrix file ...
Mean matrix will be printed to GlobalMatrixProt_Evol.txt ...

>>> Generating mean global matrix for PAML ..
> File created: GlobalSimpleMatrixFileFromProt_Evol.txt
> File uploaded: GlobalWeightedMatrixFileFromProt_Evol.txt
Matrices file uploaded: GlobalMatrixProt_Evol.dat
Reading frequencies ...
Normalizing frequencies ...
Saving frequencies ...

>>> Writing global input file for maximum likelihood computations  ...
```

### Run PAML on the global alignment

This step uses all sites.

```text
>>> Computing maximum likelihood for the global alignment ... (this may take some time)
Maximum likelihood lnL: -1968.399101
```

### Convert site-specific parameters to PAML format

*ProtASR* adapts the site-specific evolutionary parameters generated by *Prot_evol* to the *PAML* format.

```text
>>> Extracting optimized tree ...
Optimized tree: ((CP2A6_H: 0.000000, ((Q8SQ68: 0.038538, CP2A5_M: 0.065489): 0.021289, Q307K8: 0.024340): 0.081534): 0.000000, 1Z10_A: 0.002092);

>>> Saving the optimized tree ...
```

The tree optimized by *PAML* from the global alignment is applied to each site without further optimization. Optimizing a tree per site can give incorrect trees, because a single site may not hold enough information to infer a phylogeny.

Site-specific (local) alignments are then generated:

```text
>>> Generating local alignment files ...

- NexusToNexus_localAln.pl -
> Directory detected: /Users/Miguel/Desktop/Cytochrome_P450_Output
> Input file uploaded: CytochromeP450_Aln_Tree.nex
> Reading input file "CytochromeP450_Aln_Tree.nex" ...

NumberSites: 465, NumberSeqs: 5
 Working on site: 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23

… Text …

443 444 445 446 447 448 449 450 451 452 453 454 455 456 457 458 459 460 461 462 463 464 465
```

Followed by the local input files for *PAML*:

```text
>>> Generating local input files for maximum likelihood computations ...

> Site: 1
Matrices file uploaded: MyModel_1.dat
Reading frequencies ...
Normalizing frequencies ...
Saving frequencies ...

… Text …

> Site: 465
Matrices file uploaded: MyModel_465.dat
Reading frequencies ...
Normalizing frequencies ...
Saving frequencies ...
```

### Run PAML on each site

*PAML* is run for each site under the corresponding evolutionary parameters generated by *Prot_evol*.

```text
>>> Computing site-specific maximum likelihood ...
1(465) 2(465) 3(465) 4(465) 5(465) 6(465) 7(465) 8(465) 9(465) 10(465) 11(465)

… Text …

454(465) 455(465) 456(465) 457(465) 458(465) 459(465) 460(465) 461(465) 462(465) 463(465) 464(465) 465(465)
```

### Extract likelihoods

The maximum likelihood per site is printed to the screen, and also to an [output file](manual.md#441-maximum-likelihood-and-ancestral-protein-sequences).

```text
>>> Extracting likelihoods per site ...

Working file: LocalOutPAML_1.txt ... lnL: -18.053969
Working file: LocalOutPAML_2.txt ... lnL: -2.330735

… Text …

Working file: LocalOutPAML_465.txt ... lnL: -2.723852
Total likelihood: -1864.694481. Average among sites: -4.01009565806452, 95%CI: 0.251778254159285
```

### Collect the results

Output files are moved to the `RESULTS` folder:

```text
>>> Moving output files to the RESULTS folder ...

>>> Printing ancestral protein sequences ...
```

The ancestral protein sequences are written to a file in `RESULTS`:

```text
Working on site 1(465) 2(465) 3(465) 4(465) 5(465) 6(465) 7(465) 8(465) 9(465)

… Text …

460(465) 461(465) 462(465) 463(465) 464(465) 465(465)

>>> Cleaning ...

>>> ProtASR done!
```
