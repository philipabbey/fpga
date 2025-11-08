# Cascade Block RAMs for Larger Memories

Xilinx has clear advice on how to create large performant memories in FPGA. This work checks the reality of their claims given a project where timing closure was critical in this implementation.

Please read the blog post [Cascade Block RAMs for Larger Memories](https://blog.abbey1.org.uk/index.php/technology/cascade-block-rams-for-larger-memories) for an explanation of the realities.

A second avenue of exploration is cross-vendor compatibility of VHDL inferred RAMs. This work looks to establish a RAM template that at least works for both Xilinx's Vivado and Altera's Quartus Prime with some proof of effectiveness and a check on limits.

Please read the blog post [Cross-vendor Compatibility of VHDL Inferred RAM](https://blog.abbey1.org.uk/index.php/technology/cross-vendor-compatibility-of-vhdl-inferred-ram) for an explanation of the realities.


## Compilation

1. Compile VHDL library [local](../Local) if you have not already done so.
2. Run the [modelsim_compile.cmd](modelsim_compile.cmd) Windows batch file.

Assumes the following directory already exists and hence will fail to compile if it does not. Amend to suit your needs.

```batch
set SIM=%USERPROFILE%\ModelSim
```
