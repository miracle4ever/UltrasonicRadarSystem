# UltrasonicRadarSystem
An Arduino project that moves a servo back and forth with an ultrasonic sensor attached and prints the angle and distance to the Serial Monitor.

## Demo Video
- YouTube: `(https://youtu.be/iI6t3QhSgSI)`

## How It Works
- A servo sweeps between `15°` and `165°` in small steps (`30 ms` per step).
- At each angle, the ultrasonic sensor measures distance and sends `angle,distance` over Serial (`9600` baud).
- Sets distances over `50` cm or `<= 0` are set to `999` for display.

## How to Run It
1. Wire the servo to pin `9` and the ultrasonic sensor to pins `6` (Trig) and `3` (Echo), plus `5V` and `GND`.
2. Open the sketch in **Arduino IDE**, select your board and COM port, and click **Upload**.
3. To view live text output, open the **Serial Monitor** at `9600` baud—or close the Serial Monitor and run the matching **Processing** radar sketch (`sketch_...`) if you are using the visual radar screen.

## Pins Used
- **Servo:** Pin `9`
- **Ultrasonic Trig:** Pin `6`
- **Ultrasonic Echo:** Pin `3`

