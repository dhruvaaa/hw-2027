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
