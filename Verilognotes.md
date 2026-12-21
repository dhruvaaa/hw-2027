### For clock enable  is just put if or else if (ce) before assigning
### Latch is no clk just q<=d based on if g is 1 or not (no posedge just the signal)
### Tri state if active t then output is input else high impedance (1'bZ) state NOTE: comb block so use = (not <=) since no posedge thing
### Concurrent assignment - use assign not always and the ? operator
### Unsigned counter - Normal counter
### Load -  (1 or 0) if on then output is input q<=d (or a constant)
### SIGNED COUNTER - just add signed keyword before inputs and outputs (output reg signed) (use 4'sd)
### Modulo= define parameter MAX (give it length 3:0) then else ifs
### Accumulator adds a variable input d to its old stored value (q <= q + d) on every clock edge
### Shift left register- si,so(not reg) one bit. instantiate reg q (register lenth) take first bit of q as output and join rest q with si every clock. assign so as q[7]

### Note: Assign should be used ONLY outside always

### SIPO - just change q[7] to q

### Latch in mux - just leave one select incomplete (forces to remember the last value)

### Priority encoder - 