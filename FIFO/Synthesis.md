in Yosys
to open ~/yosys/build/yosys
read_verilog verilogfile.v
synth -top verilogfile
stat

=== alu_32bit ===

        +----------Local Count, excluding submodules.
        |
      570 wires
      666 wire bits
        4 public wires
      100 public wire bits
        4 ports
      100 port bits
      598 cells
        4   $_ANDNOT_
      147   $_AND_
      252   $_NAND_
        5   $_NOR_
       30   $_ORNOT_
      107   $_OR_
       43   $_XNOR_
       10   $_XOR_

Same for fifo

        +----------Local Count, excluding submodules.
        |
      150 wires
      259 wire bits
       18 public wires
       94 public wire bits
        8 ports
       22 port bits
      225 cells
        9   $_ANDNOT_
       39   $_AND_
       64   $_DFFE_PP_
       27   $_MUX_
       37   $_NAND_
        5   $_NOR_
        3   $_NOT_
       13   $_ORNOT_
        2   $_OR_
       16   $_SDFFE_PP0P_
        4   $_XNOR_
        6   $_XOR_

Now for generating Netlist
dfflibmap -liberty NangateOpenCellLibrary_typical.lib (cell library)
abc -liberty NangateOpenCellLibrary_typical.lib
stat -liberty NangateOpenCellLibrary_typical.lib
write_verilog -noattr sync_fifo_mapped.v


OpenSTA part
cd ~/OpenSTA
./build/sta
read_liberty ~/yosys_codes/NangateOpenCellLibrary_typical.lib
read_verilog ~/yosys_codes/sync_fifo_mapped.v
link_design sync_fifo_8x8
create_clock -name clk -period 10 [get_ports clk]
report_checks
