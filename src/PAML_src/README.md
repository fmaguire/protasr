# Compiling PAML on UNIX systems, including Mac OS X

Ziheng Yang (<z.yang@ucl.ac.uk>). Last updated 10 December 2003.

## Method I: Makefile

The default `Makefile` is for UNIX, Linux and OS X.

```sh
make
cp baseml basemlg codeml evolver pamp yn00 mcmctree chi2 ..
rm *.o
cd ..
```

On some systems you might have to edit the `Makefile` and change a few flags at the beginning of the file.

To compile using MSVC++, use `Makefile.MSVC`:

```sh
nmake -f Makefile.MSVC
```

## Method II: command line

You can also compile the programs from the command line. Below are a few possibilities for the `cc` and `gcc` compilers. You might have to recombine the different choices (`cc` or `gcc`; `-fast`, `-O2` or `-O3`; with or without `-lm`).

Make sure you turn on some optimization options (`-O2`, `-O3`, `-fast`, etc.), as otherwise the code can be several times slower.

### Mac OS X Developer's Toolkit

```sh
cc -O2 -o baseml baseml.c tools.c -lm
cc -O2 -o basemlg basemlg.c tools.c -lm
cc -O2 -o codeml codeml.c tools.c -lm
cc -O2 -o pamp pamp.c tools.c -lm
cc -O2 -o mcmctree mcmctree.c tools.c -lm
cc -O2 -o evolver evolver.c tools.c -lm
cc -O2 -o yn00 yn00.c tools.c -lm
cc -O2 -o chi2 chi2.c -lm
```

### gcc compiler

```sh
gcc -O3 -o baseml baseml.c tools.c
gcc -O3 -o basemlg basemlg.c tools.c
gcc -O3 -o codeml codeml.c tools.c
gcc -O3 -o pamp pamp.c tools.c
gcc -O3 -o mcmctree mcmctree.c tools.c
gcc -O3 -o evolver evolver.c tools.c
gcc -O3 -o yn00 yn00.c tools.c
gcc -O3 -o chi2 chi2.c
```

### UNIX cc compiler

```sh
cc -fast -o baseml baseml.c tools.c -lm
cc -fast -o basemlg basemlg.c tools.c -lm
cc -fast -o codeml codeml.c tools.c -lm
cc -fast -o pamp pamp.c tools.c -lm
cc -fast -o mcmctree mcmctree.c tools.c -lm
cc -fast -o evolver evolver.c tools.c -lm
cc -fast -o yn00 yn00.c tools.c -lm
cc -fast -o chi2 chi2.c -lm
```
