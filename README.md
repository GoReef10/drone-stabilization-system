# Drone Stabilization System (Verilog)

![Project Status](https://img.shields.io/badge/status-complete-green.svg)
![Language](https://img.shields.io/badge/language-Verilog%20%7C%20Python%20%7C%20Processing-blue.svg)
![Platform](https://img.shields.io/badge/platform-Icarus%20Verilog%20%26%20GTKWave-orange.svg)


## Project Contributors

| Name | Contact |
|------|---------|
| Popa Stefan | [@GoReef10](https://github.com/GoReef10) |
| Dinca Patrick | [@qatrickkk](https://github.com/qatrickkk) |
| Buboaca Justin | [@Contrero18](https://github.com/Contrero18) |

## Abstract
This project implements a hardware-level **Proportional-Integral-Derivative (PID) controller** using Verilog HDL to stabilize a quadcopter drone against stochastic environmental perturbations (wind gusts) and sensor noise.

Unlike software-based controllers running on microcontrollers, this project demonstrates an **RTL (Register Transfer Level)** implementation suitable for FPGA deployment. The system features a realistic physics testbench that models motor inefficiency and sensor jitter, verified through waveform analysis and visualized in a 3D real-time environment.

---

## Demonstration

### Real-Time 3D Visualization
Below is the visual output of the system.
* **Left (Red):** The raw, unstable drone affected by wind and noise.
* **Right (Green):** The drone stabilized by the Verilog PID controller.

![Drone Simulation Demo](drone_sim.gif)

---

## Key Features
* **Hardware-Accelerated Control:** Synthesizable Verilog code implementing parallel PID logic for Roll, Pitch, and Yaw axes.
* **PWM Signal Generation:** Includes a hardware module that converts PID values into digital Pulse Width Modulation (PWM) signals to drive physical motors.
* **Realistic Physics Engine:** A robust testbench (`tb_drone_system.v`) that simulates:
    * **Wind Gusts:** Low-frequency sinusoidal disturbances.
    * **Sensor Noise:** High-frequency random jitter introduced during flight.
    * **Actuator Lag:** Simulation of motor weakness/inefficiency (Force / 12 scaling).
* **Fixed-Point Arithmetic:** Optimized for hardware efficiency using scaled integer math (Scale Factor: 1000) rather than floating-point.

---

## Repository Structure

The project follows a modular structure separating source code, verification, and visualization.

```text
├── src/
│   └── pid_controller.v       # Core PID logic (Synthesizable Verilog)
│
├── tb/
│   ├── tb_drone_system.v      # Physics testbench & System integration
│   ├── pwm_generator.v        # PWM Hardware Interface module
│   └── generate_perturbations.py # Python script for stimulus generation
│
├── vis/
│   ├── drone_vis.pde          # Processing 3D visualization source code
│   ├── drone.obj              # 3D Drone Model
│   ├── Blury.jpg              # Texture map
│   ├── drone_waves.vcd        # Simulation Waveform output
│   ├── drone_unstable_data.csv # Input Stimulus (Generated)
│   └── drone_stabilized_output.csv # System Response (Generated)
│
├── Makefile                   # Automated build script
└── README.md                  # Project Documentation
```

---

## System Architecture
The project utilizes a "Hardware-in-the-Loop" style simulation flow:

1. **Stimulus Generation (Python)**: `generate_perturbations.py` creates a CSV file representing a flight path impacted by severe wind and drift.

2. **RTL Simulation (Verilog)**:
   - The Testbench reads the stimulus.
   - It applies a physics model: `New_Angle = Wind + Noise - (PID_Output / Motor_Efficiency)`.
   - The PID Controller calculates the necessary correction based on the error.
   - The PWM Generator converts this correction into a motor duty cycle.

3. **Visualization (Processing)**: The input and output data are parsed to render two 3D models using linear interpolation for smooth motion comparison.

---

## Technical Implementation Details

### 1. The PID Algorithm
The controller implements the standard discrete PID formula using fixed-point math:

$$u(t) = K_p e(t) + K_i \int e(t) dt + K_d \frac{de(t)}{dt}$$

In Verilog, this is discretized as:
- **Proportional (P)**: `Kp * error`
- **Integral (I)**: `integral_reg + error` (Accumulator)
- **Derivative (D)**: `error - prev_error` (Difference)

### 2. PWM Interface
To interface with real Electronic Speed Controllers (ESCs), the system includes a `pwm_generator` module. It accepts an 8-bit duty cycle (0-255) and generates a square wave signal.

**Logic:** `if (counter < duty_cycle) output = HIGH else output = LOW`

---

## Waveform Analysis & Results
The design was verified using GTKWave. The screenshot below demonstrates the system reacting to a wind event.

**Signal Breakdown:**

- **in_roll (Green Wave - Top)**: Represents the external wind disturbance. Note the large deviation from 0.

- **stab_roll (Green Wave - Middle)**: The actual angle of the drone after PID correction.
  - **Observation**: The amplitude is significantly smaller than `in_roll`, proving the system is dampening the disturbance.
  - **Noise**: You can see the "fuzzy" texture on the line, representing the sensor noise injected by the testbench.

- **out_roll_corr (Green Wave - Bottom)**: The raw correction value calculated by the PID controller. It moves inversely to the error.

- **motor_signal (Blue Pulse)**: The PWM Output.
  - **Critical Observation**: When the drone fights hard against the wind (high error), the green pulses become wider (higher duty cycle), proving the hardware interface is correctly modulating power to the motors.

---

## Getting Started

### Prerequisites
- **Icarus Verilog**: For compilation and simulation.
- **Python 3**: For data generation.
- **Processing IDE**: For 3D visualization.

### Build & Run Instructions

#### Option 1: Automated (using Makefile)
If you have `make` installed:

```bash
make all
```

#### Option 2: Manual Execution
Run these commands in your terminal from the project root:

1. **Generate Wind Data:**
```bash
python tb/generate_perturbations.py
```

2. **Compile the Hardware:**
```bash
iverilog -o drone_sim tb/tb_drone_system.v src/pid_controller.v tb/pwm_generator.v
```

3. **Run Simulation:**
```bash
vvp drone_sim
```
This will generate `drone_waves.vcd` and the CSV logs inside the `vis/` folder.

![GTK Wave Simulation](gtk_wave.jpeg)

4. **Visualize:** Open `vis/drone_vis.pde` in Processing and click Run.

---

## Deliverables Checklist
This repository fulfills the "Implementation Phase" requirements:

- **GitHub Repository**: Created with organized folder structure.
- **HDL Implementation**: System implemented in Verilog (.v files).
- **Testbenches**: `tb_drone_system.v` included for verification.
- **Documentation**: Thorough README with architecture and logic explanation.
- **Build Scripts**: Makefile and manual build instructions provided.
- **Results**: Waveforms and 3D visualization evidence included.