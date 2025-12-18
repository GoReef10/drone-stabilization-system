module pid_controller (
    input wire clk,
    input wire rst_n,
    input wire signed [31:0] setpoint,
    input wire signed [31:0] measured_val,
    output reg signed [31:0] control_out
);

    parameter Kp = 3;
    parameter Ki = 1;
    parameter Kd = 2;

    reg signed [31:0] error;
    reg signed [31:0] prev_error;
    reg signed [31:0] integral;
    reg signed [31:0] derivative;
    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            error <= 0;
            prev_error <= 0;
            integral <= 0;
            derivative <= 0;
            control_out <= 0;
        end else begin
            error <= setpoint - measured_val;

            integral <= integral + error;

            derivative <= error - prev_error;

            control_out <= (Kp * error) + (Ki * integral) + (Kd * derivative);

            prev_error <= error;
        end
    end

endmodule