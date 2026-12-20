### For clock enable  is just put if or else if (ce) before assigning
### Latch is no clk just q<=d based on if g is 1 or not (no posedge just the signal)
### Tri state if active t then output is input else high impedance (1'bZ) state NOTE: comb block so use = (not <=) since no posedge thing
### Concurrent assignment - use assign not always and the ? operator
### Unsigned counter - Normal counter
### Load -  (1 or 0) if on then output is input q<=d (or a constant)
### SIGNED COUNTER - just add signed keyword before inputs and outputs (output reg signed) (use 4'sd)
### Modulo= define parameter MAX (give it length 3:0) then else ifs
### Accumulator adds a variable input d to its old stored value (q <= q + d) on every clock edge