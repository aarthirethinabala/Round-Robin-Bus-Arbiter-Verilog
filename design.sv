`timescale 1ns/1ps

module round_robin_arbiter (
    input wire clk,
    input wire rst,
    input wire [3:0] req,
    output reg [3:0] grant
);

    reg [1:0] priority_ptr;
    integer i;
    integer idx;
    reg found;

    // Combinational arbitration logic
    always @(*) begin
        grant = 4'b0000;
        found = 1'b0;
        idx = 0;

        for (i = 0; i < 4; i = i + 1) begin
            idx = (priority_ptr + i) % 4;

            if (!found && req[idx]) begin
                grant[idx] = 1'b1;
                found = 1'b1;
            end
        end
    end

    // Update priority after each granted opportunity
    always @(posedge clk) begin
        if (rst) begin
            priority_ptr <= 2'd0;
        end
        else begin
            case (grant)
                4'b0001: priority_ptr <= 2'd1;
                4'b0010: priority_ptr <= 2'd2;
                4'b0100: priority_ptr <= 2'd3;
                4'b1000: priority_ptr <= 2'd0;
                default: priority_ptr <= priority_ptr;
            endcase
        end
    end

endmodule
