//Timer: Mod-60 downcounter with synchronous load
module timer(
    //needed variables for timer
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state      //6-bits to represent the highest number 59
);
    //needed wires and reset value for timer and D-flipflops inside of timer
    localparam [5:0] RST_VAL = 6'b111011;  //reset value
    wire [5:0] Q;
    wire [5:0] decremented;
    wire [5:0] D;
    wire [5:0] safe_load;
    wire zero;
    //assigns zero to a comparator if Q is equal to 0
    assign zero = Q == 6'd0;
    //assigns safe_load to load if load is not greater then RST_VAL, otherwise safe_load is equal to RST_VAL
    assign safe_load = (load_value > RST_VAL) ? RST_VAL : load_value;
    //decrementing Q by 1 and assigning it to decremented
    assign decremented[0] = ~Q[0];
    assign decremented[1] = Q[1] ^ ~Q[0];
    assign decremented[2] = Q[2] ^ (~Q[1] & ~Q[0]);
    assign decremented[3] = Q[3] ^ (~Q[2] & ~Q[1] & ~Q[0]);
    assign decremented[4] = Q[4] ^ (~Q[3] & ~Q[2] & ~Q[1] & ~Q[0]);
    assign decremented[5] = Q[5] ^ (~Q[4] & ~Q[3] & ~Q[2] & ~Q[1] & ~Q[0]);

    //holds D at 0 if q is at 0, otherwise it decrements
    assign D = zero ? 6'b000000 : decremented;
    //looping through assigning D-flipflops abd state
    genvar i;
    generate
        for(i=0; i<6; i = i + 1) begin
            dff dFlop(
                .d(load ? safe_load[i] : (en ? D[i] : Q[i])),
                .clk(clk),
                .set(rst & RST_VAL[i]),
                .rst(rst & ~RST_VAL[i]),
                .q(Q[i])
            );
            //assigns state to decremented value which is now Q
            assign state[i] = Q[i];
        end
    endgenerate
endmodule