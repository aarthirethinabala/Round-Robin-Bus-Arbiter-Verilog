`timescale 1ns/1ps

module round_robin_tb;

    reg clk;
    reg rst;
    reg [3:0] req;

    wire [3:0] grant;

    integer errors;
    integer k;

    // Instantiate the design under test
    round_robin_arbiter dut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .grant(grant)
    );

    // Generate a clock with a 10 ns period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Check that the grant is valid
    task check_grant;
        begin
            if ((grant & ~req) != 4'b0000) begin
                $display(
                    "FAIL: Grant issued to a non-requesting device. req=%b grant=%b",
                    req, grant
                );
                errors = errors + 1;
            end

            if ((grant != 4'b0000) &&
                ((grant & (grant - 1'b1)) != 4'b0000)) begin
                $display(
                    "FAIL: Multiple grants detected. req=%b grant=%b",
                    req, grant
                );
                errors = errors + 1;
            end
        end
    endtask

    // Apply a request pattern and inspect the resulting grant
    task apply_request;
        input [3:0] request_value;
        begin
            @(negedge clk);
            req = request_value;

            // Allow combinational logic to settle
            #1;

            check_grant();

            $display(
                "Time=%0t | req=%b | grant=%b | priority_ptr=%0d",
                $time, req, grant, dut.priority_ptr
            );
        end
    endtask

    initial begin
        $dumpfile("round_robin.vcd");
        $dumpvars(0, round_robin_tb);

        errors = 0;
        req = 4'b0000;
        rst = 1'b1;

        $display("========================================");
        $display(" ROUND-ROBIN BUS ARBITER TEST STARTED");
        $display("========================================");

        // Reset the design
        repeat (2) @(negedge clk);
        rst = 1'b0;

        // TEST 1: No requests
        $display("\nTEST 1: No requests");
        apply_request(4'b0000);

        if (grant == 4'b0000)
            $display("PASS: No grant when no requests exist.");
        else begin
            $display("FAIL: Unexpected grant.");
            errors = errors + 1;
        end

        // TEST 2: Single requester
        $display("\nTEST 2: Single requester");
        apply_request(4'b0100);

        if (grant == 4'b0100)
            $display("PASS: Requester 2 received the grant.");
        else begin
            $display("FAIL: Requester 2 was not granted access.");
            errors = errors + 1;
        end

        // TEST 3: All requesters compete continuously
        $display("\nTEST 3: Continuous simultaneous requests");

        // Reset to make the expected sequence deterministic
        @(negedge clk);
        rst = 1'b1;
        req = 4'b0000;

        @(negedge clk);
        rst = 1'b0;
        req = 4'b1111;

        for (k = 0; k < 4; k = k + 1) begin
            #1;
            check_grant();

            $display(
                "Round %0d | req=%b | grant=%b",
                k + 1, req, grant
            );

            case (k)
                0: if (grant !== 4'b0001) errors = errors + 1;
                1: if (grant !== 4'b0010) errors = errors + 1;
                2: if (grant !== 4'b0100) errors = errors + 1;
                3: if (grant !== 4'b1000) errors = errors + 1;
            endcase

            @(negedge clk);
        end

        if (errors == 0)
            $display("PASS: Round-robin rotation verified.");
        else
            $display("FAIL: Round-robin rotation has errors.");

        // TEST 4: Changing requests
        $display("\nTEST 4: Changing request patterns");
        apply_request(4'b1010);
        apply_request(4'b0101);
        apply_request(4'b1000);
        apply_request(4'b0000);

        // Final summary
        $display("\n========================================");

        if (errors == 0)
            $display("FINAL RESULT: ALL TESTS PASSED");
        else
            $display("FINAL RESULT: TESTS FAILED, errors=%0d", errors);

        $display("========================================");

        #10;
        $finish;
    end

endmodule
