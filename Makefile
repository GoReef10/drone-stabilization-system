# Makefile for Drone PID System

# Tools
SIMULATOR = iverilog
RUNNER = vvp
PYTHON = python3

# Files
SRC = src/pid_controller.v
TB = tb/tb_drone_system.v
PWM = tb/pwm_generator.v
OUT = drone_sim

# Targets
all: data sim

# 1. Generate the Python Data
data:
	@echo "Generating unstable drone data..."
	$(PYTHON) tb/generate_perturbations.py

# 2. Compile the Verilog
compile:
	@echo "Compiling Verilog..."
	$(SIMULATOR) -o $(OUT) $(TB) $(SRC) $(PWM)

# 3. Run the Simulation
sim: compile
	@echo "Running Simulation..."
	$(RUNNER) $(OUT)
	@echo "Done! Waveforms saved to drone_waves.vcd"

# Clean up files
clean:
	rm -f $(OUT) *.csv *.vcd