# ProtASR 2.5

[![CI](https://github.com/fmaguire/protasr/actions/workflows/ci.yml/badge.svg)](https://github.com/fmaguire/protasr/actions/workflows/ci.yml)

ProtASR is an evolutionary framework to reconstruct ancestral protein sequences accounting for structural constraints.

Protein evolution is influenced by protein structure. However, most current phylogenetic frameworks do not implement structurally constrained substitution models of evolution due to their mathematical complexity.

We have developed a set of structurally constrained substitution (SCS) models of protein evolution that consider positive and negative design and that can generate site-specific evolutionary parameters for a likelihood function. We found that SCS models can fit real protein evolution better than the traditional empirical substitution models in terms of maximum likelihood (AIC criterion) and amino acid distribution across sites.

ProtASR applies these SCS models to perform a fast and accurate inference of ancestral protein sequences. The resulting ancestral proteins are more realistic than those generated with empirical substitution models and other SCS models.

## Alignments and PDB sequences

The alignment does not have to have the same length as the PDB sequence. Each
alignment column that corresponds to a residue of the structure is modelled with
the site-specific SCS model built for it; any column with no corresponding
residue is modelled with the empirical matrix named by `*MATRIX` instead,
because it has no structural information. *Prot_evol* works the correspondence
out and records it in a `.map` file.

If one sequence of the alignment *is* the sequence of the PDB file, name it with
a `PDBtaxa=` line in the Nexus file (see the [manual](doc/manual.md)). That is
optional: it makes ProtASR cross-check the alignment against the sequence read
from the PDB file, which catches a mismatched alignment/structure pair before the
inference starts. The reconstruction itself is the same either way.

Earlier releases shipped this as two separate programs, version A for equal
lengths and version B for differing lengths. They are now one program, which
covers both cases.

| Folder | Contents |
| --- | --- |
| `src/` | Source code and scripts |
| `examples/` | Practical examples with input and output files |

## Installation

ProtASR runs on the command line of Linux or Mac OS. It requires Perl, `make` and a C compiler.

Clone this repository, or download a release from the [upstream releases page](https://github.com/MiguelArenas/protasr/releases). The latest release, version 2.5, was provided to allow compilation with some compilers.

The makefiles use `gcc` for Prot_evol and `cc` for PAML. To use a different compiler, change `CC` in `Prot_evol_src/makefile` and `PAML_src/Makefile`.

## Quick start

ProtASR runs from a working directory that holds both the program and your input files. For example, to run the `Rubredoxins` example:

```sh
mkdir my_run
cp -r src/* my_run/
cp examples/Rubredoxins_input/* my_run/
cd my_run
make all
perl ProtASR_main.pl Settings.txt
```

Results are written to `my_run/RESULTS`. The ancestral sequences are in `InferredAncestralProteins.txt`.

To analyse your own data, replace the example input files with:

- `Settings.txt`, which holds the parameters
- an alignment in Nexus format that includes a rooted tree in Newick format
- a PDB file (for SCS models)

Each run deletes any existing `RESULTS` folder, so rename it first to keep earlier results.

## Tests

`tests/` holds the checks that CI runs, and they work the same way on your own machine:

```bash
sh tests/build.sh                     # compile, and check both programs run here
sh tests/run_example.sh Rubredoxins   # run one example, compare with its reference output
sh tests/run_example.sh               # list the available examples
```

`run_example.sh` runs the example in a scratch directory and compares two files with the
reference output committed under `examples/`:

| File | Contents | Compared |
| --- | --- | --- |
| `RESULTS/InferredAncestralProteins.txt` | the reconstructed ancestral sequences | exactly |
| `RESULTS/LocalResultsLikelihood.txt` | the per-site and total likelihoods | with a tolerance |

The tree and the sequences contain no floating-point numbers, so they have to match
exactly. Likelihoods do not: they are sums of many floating-point operations, and a
compiler may contract or reorder those, so the same source gives results that differ in the
last digits from one platform or compiler to the next. `tests/compare_numeric.pl`
therefore allows a difference of `1e-4 + 1e-7 * |value|`, which absorbs that noise while
staying orders of magnitude tighter than any real change to the models or the pipeline.
Everything else in the file — the order of the lines, the labels, whether a number is still
a number — has to match exactly.

The rest of `RESULTS/` is intermediate output from `Prot_evol` and `codeml`, some of it
recording timings and paths, so it is not compared. If you change the models or the
pipeline on purpose, regenerate the reference output and commit it along with the change.

## Documentation

- [Manual](doc/manual.md): settings, input formats, output files and troubleshooting. We recommend reading it before using ProtASR.
- [Annotated example run](doc/example-run.md): what ProtASR prints at each step.
- [Prot_evol](src/Prot_evol_src/README.md): the program that computes the SCS models.
- [PAML compilation notes](src/PAML_src/README.md)

## References

- Arenas M, Weber CC, Liberles D, Bastolla U. 2017. ProtASR: An Evolutionary Framework for Ancestral Protein Reconstruction with Selection on Folding Stability. *Systematic Biology*, 66(6):1054–1064. <https://academic.oup.com/sysbio/article/66/6/1054/2840014>
- Arenas M, Bastolla U. 2020. ProtASR2: Ancestral Reconstruction of Protein Sequences accounting for Folding Stability. *Methods in Ecology and Evolution*, 11:248–257. <https://besjournals.onlinelibrary.wiley.com/doi/full/10.1111/2041-210X.13341>

## Help

Do not hesitate to contact us with any question:

- Miguel Arenas: <miguelmmmab@gmail.com>, <marenas@uvigo.es>
- Ugo Bastolla: <ubastolla@cbm.csic.es>

## Funding and acknowledgments

This work was supported by:

- Portuguese Government through the FCT Starting grant [IF/00955/2014] to M.A.
- Spanish Ministry of Economy and Competitiveness through the grants [BFU-40020 and BIO2016-79043-P, JCI-2011-10452 and RYC-2015-18241] and Xunta de Galicia grant [ED431F 2018/08].
- EMBO Short-Term Fellowship [ASTF 367-2013].

## License

This program is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation; either version 2 of the License, or (at your option) any later version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.

A copy of version 3 of the license is included in [LICENSE](LICENSE). You can also write to the Free Software Foundation, Inc., 59 Temple Place - Suite 330, Boston, MA 02111-1307, USA.
