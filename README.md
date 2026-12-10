# UltrasonicRadarSystem
An Arduino project that moves a servo back and forth with an ultrasonic sensor attached and prints the angle and distance to the Serial Monitor.

## Demo Video
- YouTube: `(https://youtu.be/iI6t3QhSgSI)`

## How It Works
- A servo sweeps between `15°` and `165°` in small steps (`30 ms` per step).
- At each angle, the ultrasonic sensor measures distance and sends `angle,distance` over Serial (`9600` baud).
- Distances over `50` cm or `<= 0` are set to `999` for display.
- A separate buzzer sketch (`SensorSignalWithBuzzer.ino`) handles sound alerts based on sensor readings.

## Pins Used
- **Servo:** Pin `9`
- **Ultrasonic Trig:** Pin `6`
- **Ultrasonic Echo:** Pin `3`

