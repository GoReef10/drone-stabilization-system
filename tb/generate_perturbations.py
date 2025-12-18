import csv
import math
import random
import os

NUM_SAMPLES = 1000
SCALE_FACTOR = 1000  

output_dir = "vis"
filename = os.path.join(output_dir, "drone_unstable_data.csv")

if not os.path.exists(output_dir):
    os.makedirs(output_dir)

print(f"Generating {filename}...")

with open(filename, mode='w', newline='') as file:
    writer = csv.writer(file)
    writer.writerow(["time", "roll", "pitch", "yaw"])

    for t in range(NUM_SAMPLES):
        time_val = t
        
        raw_roll = 15.0 * math.sin(t * 0.05) + random.uniform(-5, 5)
        raw_pitch = 5.0 * math.cos(t * 0.02) + (t * 0.01) + random.uniform(-2, 2)
        raw_yaw = random.uniform(-10, 10)

        roll_int = int(raw_roll * SCALE_FACTOR)
        pitch_int = int(raw_pitch * SCALE_FACTOR)
        yaw_int = int(raw_yaw * SCALE_FACTOR)

        writer.writerow([time_val, roll_int, pitch_int, yaw_int])

print(f"Done! Data generated in {output_dir}/")