1. The Bugs Encountered

1. Sampling Race Condition (5 Pass / 5 Fail):
	• Symptom: The monitor sampled new inputs (a, b, alu_ctrl) alongside the previous transaction's output (result), then sampled the same transaction a second time after result updated.
	• Root Cause: Both the driver and monitor woke up at exact #10 intervals (t = 10, 20, 30...). In the same simulation time slot, the monitor read the interface before the combinational DUT's always @(*) block finished evaluating the new result.
2. Zero-Time (t = 0) Startup Race & Mailbox Hang:
	• Symptom: All captured transactions passed, but the simulation hung before printing the final Total PASS / FAIL summary.
	• Root Cause: fork ... join started driver.run() and monitor.run() concurrently at t = 0. The driver applied transaction #1 before the monitor reached its event-wait statement @(...). As a result, the monitor only captured 9 out of 10 transactions, leaving scoreboard permanently blocked on mon2scb.get(tr) waiting for the 10th item.

2. How I Fixed It

1. Event-Driven Sampling + Settling Delay (in Monitor):
	• Replaced fixed #10 polling with @(vif.a or vif.b or vif.alu_ctrl); followed by #1;.
	• This ensures the monitor triggers only when inputs actually change and waits for combinational logic to settle before sampling vif.result.
2. Startup Offset (in Driver):
	• Added #1; before the repeat(10) loop in driver.run().
	• This guarantees the monitor reaches @(...) at t = 0 and is actively listening before the driver applies the first stimulus at t = 1.

3. How to Explain This in an Interview (30-Second Pitch)

"While verifying a combinational 8-bit ALU in SystemVerilog, I debugged two classic simulation race conditions. First, using identical #10 delays in the driver and monitor caused the monitor to sample inputs before the combinational DUT updated result. I solved this by making the monitor event-driven on input changes with a small #1 settling delay. Second, because fork...join started both processes at t = 0, the driver drove the first transaction before the monitor started listening—causing the scoreboard to hang on a blocking mailbox.get() for the missed 10th transaction. Adding a #1 startup offset in the driver ensured the monitor was armed first, resulting in 10/10 passes."