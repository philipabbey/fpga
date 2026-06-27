## Quick Log2

An excellent Log2 approximation solution from the Internet. This code allows the precision to be varied by number of fractional bits and then explores how the clock speed is affect.

## Compilation

1. Compile VHDL library [ieee_proposed](../sfixed) if you have not already done so. You will need to chaneg the library used in the VHDL code.
2. Run the [modelsim_compile.cmd](modelsim_compile.cmd) Windows batch file.

Assumes the following directory already exists and hence will fail to compile if it does not. Amend to suit your needs.

```batch
set SIM=%USERPROFILE%\ModelSim
```

## References

1. [DSP Trick: Quick-and-Dirty Logarithms](https://dspguru.com/dsp/tricks/quick-and-dirty-logarithms/) by Ray Andraka
2. [FPGA Quick-and-Dirty Logarithms](https://www.youtube.com/watch?v=yZW6kDNSre0) YouTube explanation by Adaptive Design
3. [Fixed point logarithm to base 2](https://www.dsprelated.com/showthread/comp.dsp/7074-1.php)
