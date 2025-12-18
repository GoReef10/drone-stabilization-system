`timescale 1ns / 1ps

module tb_drone_system;

    reg clk;
    reg rst_n;
    
    integer file_in, file_out;
    integer scan_result;
    
    integer time_val, in_roll, in_pitch, in_yaw;
    
    integer noise;
    
    reg signed [31:0] setpoint;
    
    reg signed [31:0] meas_roll, meas_pitch, meas_yaw;
    
    wire signed [31:0] out_roll_corr, out_pitch_corr, out_yaw_corr;

    reg [7:0] motor_pwm_input;  
    wire motor_signal;          

    reg signed [31:0] stab_roll, stab_pitch, stab_yaw;

    pid_controller PID_ROLL (
        .clk(clk), .rst_n(rst_n), .setpoint(setpoint), .measured_val(meas_roll), .control_out(out_roll_corr)
    );
    
    pid_controller PID_PITCH (
        .clk(clk), .rst_n(rst_n), .setpoint(setpoint), .measured_val(meas_pitch), .control_out(out_pitch_corr)
    );
    
    pid_controller PID_YAW (
        .clk(clk), .rst_n(rst_n), .setpoint(setpoint), .measured_val(meas_yaw), .control_out(out_yaw_corr)
    );

    pwm_generator MOTOR_DRIVER (
        .clk(clk),
        .rst_n(rst_n),
        .duty_cycle(motor_pwm_input),
        .pwm_out(motor_signal)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 0;
        setpoint = 0; 
        meas_roll = 0; meas_pitch = 0; meas_yaw = 0;
        motor_pwm_input = 0;

        $dumpfile("vis/drone_waves.vcd"); 
        $dumpvars(0, tb_drone_system); 
        
        file_in = $fopen("vis/drone_unstable_data.csv", "r");
        file_out = $fopen("vis/drone_stabilized_output.csv", "w");
        
        if (file_in == 0) begin
            $display("Error: Could not open input file vis/drone_unstable_data.csv");
            $finish;
        end

        scan_result = $fscanf(file_in, "%s %s %s %s\n", time_val, in_roll, in_pitch, in_yaw);
        
        #10 rst_n = 1;
        
        $fwrite(file_out, "time,roll,pitch,yaw\n");

        while (!$feof(file_in)) begin
            scan_result = $fscanf(file_in, "%d,%d,%d,%d\n", time_val, in_roll, in_pitch, in_yaw);
            
            if (scan_result == 4) begin
                
                noise = ((time_val * 37) % 600) - 300; 

                begin : calc_pwm
                    integer raw_motor_val;
                    raw_motor_val = 128 + (out_roll_corr / 10);
                    
                    if (raw_motor_val > 255) motor_pwm_input = 255;
                    else if (raw_motor_val < 0) motor_pwm_input = 0;
                    else motor_pwm_input = raw_motor_val;
                end

                stab_roll  = in_roll  - (out_roll_corr / 12) + noise; 
                stab_pitch = in_pitch - (out_pitch_corr / 12) + noise;
                stab_yaw   = in_yaw   - (out_yaw_corr  / 12) + noise;
                
                meas_roll = stab_roll;
                meas_pitch = stab_pitch;
                meas_yaw = stab_yaw;

                @(posedge clk);
                
                $fwrite(file_out, "%d,%d,%d,%d\n", time_val, stab_roll, stab_pitch, stab_yaw);
            end
        end

        $fclose(file_in);
        $fclose(file_out);
        $display("Simulation Complete. Data written to vis/drone_stabilized_output.csv");
        $finish;
    end

endmodule