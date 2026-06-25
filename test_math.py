import math

baseRotationDuration = 12.0
rings = [
    {'name': 'INNER', 'outroStart': 12.0, 'targetSweep': 1.85 * math.pi, 'speed': 3.0, 'offset': 1.15 * math.pi},
    {'name': 'MIDDLE', 'outroStart': 10.5, 'targetSweep': 1.65 * math.pi, 'speed': -2.0, 'offset': 1.15 * math.pi},
    {'name': 'OUTER', 'outroStart': 9.0, 'targetSweep': 1.45 * math.pi, 'speed': 1.0, 'offset': 0.05 * math.pi},
]

for ring in rings:
    T = ring['outroStart']
    speed = ring['speed']
    offset = ring['offset']
    targetSweep = ring['targetSweep']
    
    # Pre-flip angle calculation
    actualOffset = -offset if speed < 0 else offset
    rotation = (T / baseRotationDuration) * 2 * math.pi * speed + actualOffset
    head_angle = rotation + targetSweep
    
    # Modulo 2*pi
    head_angle_mod = head_angle % (2 * math.pi)
    
    print(f"{ring['name']}: T={T}s, speed={speed}")
    print(f"  Rotation amount: {abs((T / baseRotationDuration) * 2 * speed)} * pi")
    print(f"  Final Head (pre-flip): {head_angle_mod / math.pi:.2f} * pi")

