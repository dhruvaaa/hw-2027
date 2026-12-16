Bug: Assigned dout in two separate always blocks (reset in the write block, updated in the read block), causing a multiple-driver synthesis error (two flip-flops driving one net).
Fix: Moved dout <= 8'b0 into the read always block so a single block drives dout.
