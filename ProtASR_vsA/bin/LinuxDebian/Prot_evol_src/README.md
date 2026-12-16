# Prot_evol

Author: Ugo Bastolla, Centro de Biología Molecular Severo Ochoa (CSIC-UAM), <ubastolla@cbm.csic.es>

Prot_evol computes Structure and Stability Constrained Protein Evolution (SSCPE) models in the form of independent site-specific amino acid substitution models (stationary frequencies and Halpern-Bruno exchangeability matrices) for each protein site. These models implement selection for structural conservation and for thermodynamic stability of the native state against unfolding and misfolding.

- [Models](#models)
- [General description](#general-description)
- [Compile and run](#compile-and-run)
- [Input](#input)
- [Detailed description](#detailed-description)
- [Output files](#output-files)
- [Citations](#citations)

## Models

The program implements four SSCPE models:

1. The **mean-field (MF)** model, in which stability is estimated in the mean field produced by the other sites.
2. The **wild-type (WT)** model, which considers the stability effect (DDG) of all possible mutations of the wild-type sequence.
3. The **structure-constrained** model, which reads an input file containing the predicted effect of each amino acid mutation of the wild-type sequence, either on the mutant structure (`<>_mut_RMSD.dat`, RMSD model) or on the free energy barrier that separates the mutant structure and the native structure (`<>_mut_DE.dat`, DE model). Both files are produced by the program TNM, which models each specific mutation as a perturbation and propagates it on the native structure through the Torsional Network Model (TNM).
4. The **structure and stability constrained** model, which combines the DE or RMSD model with the WT model (DEWT or RMSDWT).

### Fitting the selection parameter Lambda

The selection parameter Lambda is optimized by minimizing the symmetrized Kullback-Leibler divergence between the model and the input MSA, `KL(mod,MSA)+KL(MSA,mod)` (the latter term is minus the likelihood of the data).

The score is properly defined only if `f_ia` is not zero for any site and amino acid. Therefore, it is necessary to regularize the observed frequencies through a site-independent profile `f_a = sum_i f_ia/L` and a regularization factor `REG`:

```text
f_ia = (n(MSA_ia) + (n_tot-w_i)*f_a) / n_tot
```

where `n_tot=nseq(MSA)*(1+REG)` and `w_i` is the number of sequences with an amino acid at column `i` of the MSA.

The parameter `REG` is crucial, since it determines the value of Lambda, which is the only free parameter of the SSCPE model. There are three strategies to obtain `REG` and consequently Lambda:

1. `REG` is input through the configuration file `Input_Prot_evol.in` with `OPT_REG=0` and `REG=something`. Only `0<REG<=1` is allowed.
2. `REG` is optimized with `OPT_REG=1` and `SCORE_CV=1` (recommended). The chosen value maximizes the "specific heat" (minus the derivative of the likelihood of the observed site-specific amino acid distributions with respect to the regularization, see <https://pubmed.ncbi.nlm.nih.gov/28555214/>).
3. `REG` is optimized with `OPT_REG=1` and `SCORE_CV=0`. The chosen value is such that the Kullback-Leibler divergence between the predicted distributions and the regularized observed distribution is the same in both directions.

## General description

Prot_evol performs two kinds of computations.

### 1. Site-specific and global substitution models

The program computes site-specific and global amino acid frequencies `F` and exchangeability matrices `E`, which jointly allow computing global and site-specific amino acid substitution matrices `Q=EF` that can be used for phylogenetic inference.

The amino acid frequencies are obtained by imposing a global constraint on the average stability of the native state of the protein against both unfolding and misfolding, with the approximation that frequencies at different sites are independent and have minimal differences with respect to a global background distribution. Four approximations are used:

- **Mean-field (MF):** the effect of a mutation on stability is estimated with respect to the mean field created by the other sites.
- **Wild-type (WT):** the effect of a mutation on stability is computed with respect to the wild-type sequence.
- **Structure constrained (RMSD or DE):** the effect of mutations on protein structure is predicted with the program TNM.
- **Structure and stability constrained (DEWT or RMSDWT):** the structural effect is combined with the WT model of stability-based selection.

The WT approach is expected to be more accurate at small evolutionary distances, and the MF approach at large evolutionary distances. The best approach is DEWT or RMSDWT. All approaches make buried sites more hydrophobic and exposed sites more polar, while intermediate sites are most tolerant and more variable.

The exchangeability matrices are computed under the Halpern-Bruno formula that expresses the fixation probabilities computed by Kimura.

### 2. Simulations of protein evolution

The program can also simulate stability-constrained protein evolution, without applying the approximation that protein sites evolve independently of each other. Evolution is subject to the constraint of selection on the folding stability of the native state against both unfolding and misfolding. Two selection models are implemented:

- **Neutral:** stabilities above the threshold have fitness 1 and below the threshold have fitness 0.
- **Fitness-based:** based on the fitness function `f=1/(1+exp(DG/T))` and on the fixation probability computed by Kimura, `P_fix=(1-f(WT)/f(mut))/(1-(f(WT)/f(mut))^N)`, where `N` is the effective population size.

## Compile and run

```sh
make
./Prot_evol                      # without a parameter file, prints a help screen
./Prot_evol Input_Prot_evol.in
```

## Input

The parameter file `Input_Prot_evol.in` included in the package contains the input parameters that can be modified and their explanation.

> **Important:**
>
> - Modify the line `PDB=...` with the local path to your target PDB file.
> - Modify the line `FILE_STR=...` with the local path to the file `structures.in`, which is included in the package.

The program uses the following inputs:

- **PDB structure:** needed for computing folding stability.
- **Contact matrices** (`structures.in`): required for predicting the stability against misfolding.
- **Multiple sequence alignment** (optional): must include the PDB sequence. Lambda is fitted by maximizing the likelihood of the observed amino acid frequencies, and the global frequencies of the model (19 additional parameters) are derived from this alignment.
- **Structural effects of mutations** (DE or RMSD, optional): must be computed with the TNM program.
- **Empirical substitution matrix** (default WAG, alternatively JTT): used for computing the exchangeability matrices.
- **Thermodynamic parameters** (temperature, conformational entropy): may be provided, but changing the defaults is not recommended.

`Input_Prot_evol.in` documents each parameter in detail. It has the following sections:

| Section | Contents |
| --- | --- |
| A) Input files | `PDB=` PDB file<br>`CHAIN=` chain identifier<br>`ALI=` file with an MSA that includes the PDB sequence (optional)<br>`STR_MUT=` file with structural effects of mutations (`mut_DE` or `mut_RMSD`) computed by the program TNM (optional) |
| B) Substitution models | Computation of the substitution models and regularization |
| C) Amino acid frequencies | Mutation model used to build the background distribution and the exchangeability matrices |
| D) Exchangeability matrix | Exchangeability model and empirical matrix |
| E) Thermodynamic model | Modifying the configurational entropy with respect to unfolding (`SU1`) and misfolding (`SC1`) makes one type of stability prevail over the other |
| F) Computations and output | Output control |
| G) Simulations of evolution | To activate them, set `TMAX` to a large number |

## Detailed description

The commands mentioned in this section can be modified by editing `Input_Prot_evol.in`.

### A) Models with independent sites

This covers the mean-field (MF), wild-type (WT), structure-constrained (RMSD or DE) and SSCPE (RMSDWT or DEWT) models. The computation is performed if `MEANFIELD=1`.

`L` independent mean-field amino acid distributions `(P^MF,i)_a` are computed by minimizing the Kullback-Leibler divergence with respect to the background distribution `(P^mut)_a` for a fixed value of the average stability, `ave(Delta G)`. This constraint is imposed through a Lagrange multiplier Lambda. Its value is either optimized by imposing that the sequences in the PDB plus the optional input protein family have maximum likelihood with respect to the model (`OPT_LAMBDA=1`), or input through the file (`OPT_LAMBDA=0`, `LAMBDA=whatever`).

#### Background distribution

The background distribution can be computed in three ways:

- `GET_FREQ=2` (19 degrees of freedom): the amino acid distribution observed across all protein sites. If one of the amino acids is not present, this distribution is combined with the one from `GET_FREQ=1`.
- `GET_FREQ=1` (5 degrees of freedom): fitted from a codon-based mutation model whose parameters are the nucleotide frequencies `pi_A`, `pi_T`, `pi_G` and `pi_C`, the transition/transversion ratio `TT_RATIO` and the enhancement of the mutation rate at CpG dinucleotides `kCpG`. These parameters are fitted by imposing that the background distribution is as similar as possible to the observed one.
- `GET_FREQ=0` (0 degrees of freedom): the parameters of the mutation model are input manually from the input file.

#### Exchangeability matrices

The program outputs the exchangeability matrices `E^i_ab`, which allow computing the substitution rate between amino acids `a` and `b` at site `i` as:

```text
(Q^i)_ab = (E^i)_ab * (P^MF,i)_b
```

We impose that the `(E^i)_ab` are symmetric, so detailed balance is fulfilled and the stationary distributions coincide with the mean-field distributions. `(E^i)_ab` and `(P^MF,i)_b` fulfill the Halpern-Bruno formula that relates the fixation probability with the stationary distributions.

Four kinds of exchangeability models are implemented. Three are based on an empirical substitution model that can be chosen with the command `MATRIX=...` (available options are `WAG` and `JTT`).

- `EXCHANGE=MUT`: the global exchangeability matrix is computed from the same mutation process that generates the background distribution. Yields poor results.
- `EXCHANGE=EXCH`: the global exchangeability matrix is equal to the empirical one (JTT or WAG, specified with e.g. `MATRIX=WAG`). Yields poor results.
- `EXCHANGE=RATE`: the exchangeability matrix is computed by imposing that the average amino acid substitution rate across all sites is equal to the one generated by the empirical rates, which is `Q_ab=(E^emp)_ab*(f^emp)_b`.
- `EXCHANGE=FLUX` (default): the exchangeability matrix is computed by imposing that the average flux of amino acids across all sites is equal to the one generated by the empirical rates, which is `F_ab=(E^emp)_ab*(f^emp)_a*(f^emp)_b`.

### B) Simulations of protein evolution with selection on folding stability

If only the mean-field distributions are of interest, this computation can be switched off with the command `TMAX=0`.

At each time step, one mutated sequence is generated, its folding stability against unfolding and misfolding `DG_mut` is estimated with the model of Minning, Porto and Bastolla (Proteins 2013, 81:1102-112), and the mutation is fixed or rejected with one of the following selection models:

- **Neutral** (`NEUTRAL=1 MEANFIELD=0`): the mutation is fixed if `DG_mut < DG_thr` and rejected otherwise, where `DG_thr = 0.95*DG_PDB`.
- **Fixation probability of the Moran model with very low mutation rate** (`NEUTRAL=0 MEANFIELD=0`): `P_fix=(1-f_wt/f_mut)/[1-(f_wt/f_mut)^N]`, where `f_wt` and `f_mut` are the wild-type and mutant fitness, respectively, `f=exp(-DG/T)/[1+exp(-DG/T)]`, and `N` is the effective population size, which is input with the command `NPOP=...` (default is 100).

## Output files

A list of the output files with some explanation is printed in `<>_files.txt`. The required output can be modified in `Input_Prot_evol.in`.

### Summary of the main files

| File | Contents |
| --- | --- |
| `<>_summary.dat` | Summary results for each computed model, starting from a model that only implements the mutational process |
| `<>_entropy.dat` | Site-specific sequence entropy, if a multiple sequence alignment is provided |
| `MOD_AA_profiles.txt` | Site-specific amino acid frequencies for model MOD |
| `MOD_AA_profile_global.txt` | Global (averaged) amino acid profile for model MOD |
| `MOD_exchangeability_sites_WAG_FLUX.txt` | Site-specific exchangeability matrices for model MOD |
| `MOD_exchangeability_glob_WAG_FLUX.txt` | Global exchangeability matrix for model MOD |
| `MOD_rate_profile.dat` | Site-specific sequence entropy and substitution rates for model MOD |
| `MOD_AArates.dat` | Substitution rate of each amino acid type according to the empirical model |
| `MOD_rate_mut.dat` | Mutational exchangeability matrix for each amino acid pair |
| `<>_msa.fasta` | Multiple sequence alignment of simulated sequences |
| `<>_sel.dat` | Statistics of accepted mutations and substitutions that increase stability in simulations |

### A) Evolutionary model files

Two sets of files are produced, one for the wild-type model (`_WT`) and one for the mean-field model (`_MF`).

- `<PDB>_<parameters>_profiles.txt`: mean-field amino acid distributions and entropy (one site per line).

- `<PDB>_<parameters>_exchangeability_sites_<EXCH_MODEL>.txt`: exchangeability matrices (one for each site). Due to their large size, these can be disabled by setting `PRINT_E=0`.

- `<PDB>_<parameters>_AA_profile_global.txt`: average amino acid distribution across all sites.

- `<PDB>_<parameters>_exchangeability_glob_<EXCH_MODEL>.txt`: exchangeability matrix averaged over all sites.

- `<PDB>_<parameters>_summary.dat`: performance of the mean-field model evaluated with the PDB sequence. This is a tabular file with the protein length, the fitted nucleotide frequencies and the PDB code (last column), plus the following measures for each type of model:

  - fitted Lambda
  - KL divergence from the background distribution
  - log-likelihood per site of the PDB sequence with respect to the model
  - average hydrophobicity `h`
  - freezing temperature of the misfolded ensemble, `Tf`
  - average free energy difference between the native and misfolded state, `DG`

  The model types are:

  - `mut`: background distribution at all sites
  - `nat`: mean-field model constraining only the native energy
  - `all`: mean-field model constraining `DG`
  - `wt`: sequence in the PDB

- `<PDB>_<parameters>_likelihood.dat`: for each tested value of Lambda, the `DG`, likelihood, hydrophobicity `h`, freezing temperature `Tf` and convergence of the `nat` and `all` models (the `mut` model coincides with Lambda=0). `Conv=0` means that the iterations did not converge.

- `<PDB>_<parameters>_rate_profile.dat`: reports the following columns for each protein site. Pearson correlation coefficients between these variables are reported at the end of the file.

  | Column | Contents |
  | --- | --- |
  | 1 | Site identifier in the PDB |
  | 2 | Amino acid at the site in the PDB |
  | 3 | Secondary structure |
  | 4 | Number of native contacts |
  | 5 | Entropy of the predicted amino acid distribution |
  | 6 | Predicted average hydrophobicity |
  | 7–9 | Predicted substitution rate for the `mut`, `exc` and `flux` exchangeability models |

### B) Simulations of evolution

- `Contact_statistics_<L>.dat`: statistics of alternative contact matrices of length `L`.

- `<PDB>_<parameters>_stab.dat`: reports the following columns for each amino acid substitution. This file can be used to reconstruct the protein sequences generated by the simulated evolution.

  | Column | Contents |
  | --- | --- |
  | 1 | Mutated site |
  | 2 | Mutated amino acid |
  | 3 | Native energy |
  | 4 | DG |
  | 5 | Fitness |
  | 6 | Number of synonymous substitutions since the previous amino acid substitution |
  | 7 | Number of attempted mutations |

- `<PDB>_<parameters>_ave.dat`: reports the following columns every `it_print` (internal parameter) substitutions.

  | Column | Contents |
  | --- | --- |
  | 1, 2 | Fitness (average and standard error) |
  | 3, 4 | Native energy (average and standard error) |
  | 5, 6 | DeltaG (average and standard error) |
  | 7 | Difference between the amino acid entropy of mutation and selection |
  | 8 | Non-synonymous/synonymous substitution rate |
  | 9 | Acceptance rate |

- `<PDB>_<parameters>_final.dat`: same information as in the `_stab.dat` file, but printed at the end of the simulation.

## Citations

1. Jimenez MJ, Arenas M, Bastolla U (2018) Substitution rates predicted by stability-constrained models of protein evolution are not consistent with empirical data. *Mol Biol Evol*. 35:743-755.
2. Arenas M, Weber CC, Liberles DA, Bastolla U (2017) ProtASR: An Evolutionary Framework for Ancestral Protein Reconstruction with Selection on Folding Stability. *Syst Biol*. 66:1054-1064.
3. Arenas M, Sánchez-Cobos A, Bastolla U (2015) Maximum-Likelihood Phylogenetic Inference with Selection on Protein Folding Stability. *Mol Biol Evol*. 32:2195-207.
4. Minning J, Porto M, Bastolla U (2013) Detecting selection for negative design in proteins through an improved model of the misfolded state. *Proteins* 81:1102-12.
