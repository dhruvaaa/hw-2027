interface alu_if;
  logic[7:0] a;
  logic[7:0] b;
  logic[3:0] alu_ctrl;
  logic[7:0] result;
endinterface



class transaction;
  rand bit [7:0]a;
  rand bit [7:0]b;
  rand bit [3:0]alu_ctrl;
  
  bit [7:0]result;
  
  constraint valid_op {
    alu_ctrl inside {[0:4]};
}
endclass

class generator;
  mailbox gen2drv;
  
  function new(mailbox gen2drv);
    this.gen2drv= gen2drv;
  endfunction
  
  task run();
    transaction tr;
    
    repeat(10) begin
      tr=new();
      assert(tr.randomize());
      
      gen2drv.put(tr);
      
      $display("Generated: a=%0d b=%0d op=%0d",tr.a,tr.b,tr.alu_ctrl);
    end
  endtask
endclass

class driver;
  virtual alu_if vif;
  mailbox gen2drv;
  
  function new(virtual alu_if vif, mailbox gen2drv);
    this.vif=vif;
    this.gen2drv=gen2drv;
  endfunction
  
  task run();
    
    transaction tr;
    #1;
    
    repeat(10) begin
      gen2drv.get(tr);
      
      vif.a=tr.a;
      vif.b=tr.b;
      vif.alu_ctrl=tr.alu_ctrl;
      
      #10;
    end
  endtask
endclass


class monitor;
  
  mailbox mon2scb;
  virtual alu_if vif;
  
  function new(virtual alu_if vif,mailbox mon2scb);
    this.vif= vif;
    this.mon2scb= mon2scb;
  endfunction
  
  task run();
    
    transaction tr;
    
    repeat(10) begin
      @(vif.a or vif.b or vif.alu_ctrl);
      
      // 2. Wait #1 (or #0) so combinational 'always @(*)' in DUT updates 'result'
      #1;
      tr = new();
      tr.a=vif.a;
      tr.b=vif.b;
      tr.alu_ctrl=vif.alu_ctrl;
      tr.result=vif.result;
      
      mon2scb.put(tr);
      $display("Monitor: a=%0d b=%0d op=%0d result=%0d",
                     tr.a, tr.b, tr.alu_ctrl, tr.result);
    end
  endtask
endclass


function bit [7:0] reference_model(
  bit[7:0]a,
  bit[7:0]b,
  bit[3:0]op
);
  
  case(op)
    4'b0000: return a + b;
        4'b0001: return a - b;
        4'b0010: return a & b;
        4'b0011: return a | b;
        4'b0100: return a ^ b;
        default: return 8'd0;
  
  endcase
endfunction

class scoreboard;
  
  mailbox mon2scb;
  
  int pass_count=0;
  int fail_count=0;
  
  function new(mailbox mon2scb);
    this.mon2scb=mon2scb;
  endfunction
  
  task run();
    
    transaction tr;
    bit[7:0] expected;
    
    repeat(10) begin
      mon2scb.get(tr);
      
      expected= reference_model(
        tr.a,tr.b,tr.alu_ctrl
      );
      
      if(expected==tr.result)begin
        pass_count++;
        $display("Pass");
      end
      else if(expected!=tr.result)begin
        fail_count++;
        $display("FAIL: expected=%0d actual=%0d",
                         expected, tr.result);
      end
    end
    $display("Total PASS: %0d", pass_count);
        $display("Total FAIL: %0d", fail_count);
  endtask
endclass

class env;
  
  mailbox gen2drv;
  mailbox mon2scb;
  
  generator gen;
  driver drv;
  monitor mon;
  scoreboard scb;
  
  virtual alu_if vif;
  
  function new(virtual alu_if vif);
    this.vif=vif;
    
    gen2drv=new();
    mon2scb=new();
    
    gen=new(gen2drv);
    drv=new(vif,gen2drv);
    mon=new(vif,mon2scb);
    scb=new(mon2scb);
  endfunction
  
  task run();
    fork
      gen.run();
      drv.run();
      mon.run();
      scb.run();
    join
  endtask
    
endclass
  
class test;
  env e;
  
  function new(virtual alu_if vif);
    e=new(vif);
  endfunction
  
  task run();
    e.run();
  endtask
endclass


module tb;
  alu_if intf();
  
  alu_8bit dut(
    .a(intf.a),
    .b(intf.b),
    .alu_ctrl(intf.alu_ctrl),
    .result(intf.result)
  );
  
    test t;

    initial begin

        t = new(intf);

        t.run();

        $display("TEST COMPLETED");

        $finish;

    end
  
    
endmodule