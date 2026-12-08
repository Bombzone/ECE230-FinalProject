module dff(
    input d,
    input clk,
    input set,
    input rst,
    output reg q
);
    initial begin
        q <= 0;
    end
    always @(posedge clk, posedge rst) begin
        if (rst & set)
            q <= set;
        else if (rst)
            q <= 0;
        else
            q <= d;
    end
endmodule
