//StopWatch: Modulo-60 Counter
module stopwatch(
    //needed variables for stopwatch
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);
    //needed wires for FullAdder calculations
    wire [5:0] Q;
    wire [5:0] Y;
    wire [5:0] carry;
    wire at_59;
    //comparator to make sure Q is at 59
    assign at_59 = Q == 6'd59;
    //assigns the first FullAdder
    FullAdder adder0(
        .A(Q[0]),
        .B(1'b0),
        .Cin(1'b1),
        .Y(Y[0]),
        .Cout(carry[0])
    );
    //loops through assigning the rest of the FullAdders
    genvar i;
    generate
        for (i = 1; i < 6; i = i + 1) begin
            FullAdder adder(
                .A(Q[i]),
                .B(1'b0),
                .Cin(carry[i-1]),
                .Y(Y[i]),
                .Cout(carry[i])
            );
        end
    endgenerate
    //loops through assigning the D-flipflops
    genvar j;
    generate
        for (j = 0; j < 6; j = j + 1) begin
            dff dFlop(
                //d value is equal to if at 59 it is reset to 0 in the next clock cycle
                //if d is not 59 it is equal to FullAdders incremented value
                .d(at_59 ? 1'b0 : Y[j]),
                //clock is equal to enable and clock
                .clk(en & clk),
                .set(1'b0),
                .rst(rst),
                .q(Q[j])
            );
            //assigns state to new value which is Q
            assign state[j] = Q[j];
        end
    endgenerate
endmodule


