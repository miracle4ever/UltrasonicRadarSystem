import processing.serial.*;

Serial myPort;

// Incoming Arduino data
int angle = 90;
int distance = 999;

// Radar settings
float radarRadius;
int maxDistance = 50;   // Maximum detection range = 50 cm

// Sweep trail
ArrayList<TrailLine> trail = new ArrayList<TrailLine>();

PFont mainFont;

void setup() {
  size(1000, 700);

  smooth(8);

  radarRadius = 300;

  mainFont = createFont("Arial Bold", 18);
  textFont(mainFont);

  // Show available serial ports
  println(Serial.list());

  /*
    IMPORTANT:
    Change [0] according to your Arduino COM port.

    Example:
    [0] = COM3
    [1] = COM4
    [2] = COM5

    If Arduino is on COM4:
    use Serial.list()[1]
  */

  myPort = new Serial(this, Serial.list()[0], 9600);

  myPort.bufferUntil('\n');

  // Start with black background
  background(0);
}

void draw() {

  // Transparent black overlay
  // Creates smooth fading trail
  noStroke();
  fill(0, 35);
  rect(0, 0, width, height);

  drawRadarGrid();
  drawTrail();
  drawSweepBeam();
  drawObjectDetection();
  drawInformationPanel();
}


// =====================================
// SERIAL DATA FROM ARDUINO
// =====================================

void serialEvent(Serial myPort) {

  String data = myPort.readStringUntil('\n');

  if (data == null) {
    return;
  }

  data = trim(data);

  String[] values = split(data, ',');

  if (values.length == 2) {

    try {
      angle = int(values[0]);
      distance = int(values[1]);

      // Add current angle to trail
      trail.add(new TrailLine(angle));

      // Keep limited trail size
      if (trail.size() > 30) {
        trail.remove(0);
      }
    }
    catch(Exception e) {
      println("Invalid data: " + data);
    }
  }
}


// =====================================
// RADAR GRID
// =====================================

void drawRadarGrid() {

  pushMatrix();

  translate(width / 2, height - 60);

  // Soft green glow behind radar
  noStroke();
  fill(0, 255, 80, 8);

  ellipse(
    0,
    0,
    radarRadius * 2.15,
    radarRadius * 2.15
  );

  // ---------------------------------
  // Distance arcs
  // 10, 20, 30, 40, 50 cm
  // ---------------------------------

  for (int i = 1; i <= 5; i++) {

    float r =
      radarRadius * i / 5.0;

    noFill();

    // Glow arc
    stroke(0, 255, 100, 25);
    strokeWeight(6);

    arc(
      0,
      0,
      r * 2,
      r * 2,
      PI,
      TWO_PI
    );

    // Main arc
    stroke(0, 255, 100, 110);
    strokeWeight(2);

    arc(
      0,
      0,
      r * 2,
      r * 2,
      PI,
      TWO_PI
    );

    // Distance labels
    int labelDistance =
      int(maxDistance * i / 5.0);

    fill(100, 255, 140);

    textSize(13);
    textAlign(LEFT, CENTER);

    text(
      labelDistance + " cm",
      r + 7,
      -5
    );
  }

  // ---------------------------------
  // Angle lines
  // ---------------------------------

  for (int a = 0; a <= 180; a += 15) {

    float x =
      cos(radians(a)) * radarRadius;

    float y =
      -sin(radians(a)) * radarRadius;

    // Angle line
    stroke(0, 180, 90, 90);
    strokeWeight(1);

    line(
      0,
      0,
      x,
      y
    );

    // Angle label position
    float labelX =
      cos(radians(a)) *
      (radarRadius + 28);

    float labelY =
      -sin(radians(a)) *
      (radarRadius + 28);

    fill(130, 255, 160);

    textSize(12);
    textAlign(CENTER, CENTER);

    text(
      a + "°",
      labelX,
      labelY
    );
  }

  // Bottom baseline glow
  stroke(0, 255, 100, 35);
  strokeWeight(8);

  line(
    -radarRadius,
    0,
    radarRadius,
    0
  );

  // Main baseline
  stroke(0, 255, 100, 170);
  strokeWeight(2);

  line(
    -radarRadius,
    0,
    radarRadius,
    0
  );

  popMatrix();
}


// =====================================
// FADING SWEEP TRAIL
// =====================================

void drawTrail() {

  pushMatrix();

  translate(width / 2, height - 60);

  for (int i = 0; i < trail.size(); i++) {

    TrailLine t = trail.get(i);

    float alpha;

    if (trail.size() > 1) {
      alpha = map(
        i,
        0,
        trail.size() - 1,
        5,
        130
      );
    }
    else {
      alpha = 100;
    }

    float x =
      cos(radians(t.angle)) *
      radarRadius;

    float y =
      -sin(radians(t.angle)) *
      radarRadius;

    // Outer glow
    stroke(
      0,
      255,
      100,
      alpha * 0.20
    );

    strokeWeight(14);

    line(
      0,
      0,
      x,
      y
    );

    // Middle glow
    stroke(
      0,
      255,
      110,
      alpha * 0.45
    );

    strokeWeight(6);

    line(
      0,
      0,
      x,
      y
    );

    // Inner trail
    stroke(
      0,
      255,
      120,
      alpha
    );

    strokeWeight(2);

    line(
      0,
      0,
      x,
      y
    );
  }

  popMatrix();
}


// =====================================
// MAIN GREEN SWEEP BEAM
// =====================================

void drawSweepBeam() {

  pushMatrix();

  translate(width / 2, height - 60);

  float x =
    cos(radians(angle)) *
    radarRadius;

  float y =
    -sin(radians(angle)) *
    radarRadius;

  // Large neon glow
  stroke(0, 255, 100, 20);
  strokeWeight(30);

  line(
    0,
    0,
    x,
    y
  );

  // Medium glow
  stroke(0, 255, 110, 65);
  strokeWeight(14);

  line(
    0,
    0,
    x,
    y
  );

  // Bright beam
  stroke(80, 255, 150, 180);
  strokeWeight(6);

  line(
    0,
    0,
    x,
    y
  );

  // Bright center
  stroke(180, 255, 210, 255);
  strokeWeight(2);

  line(
    0,
    0,
    x,
    y
  );

  popMatrix();
}


// =====================================
// OBJECT DETECTION
// ONLY WITHIN 50 CM
// =====================================

void drawObjectDetection() {

  if (
    distance > 0 &&
    distance <= maxDistance
  ) {

    pushMatrix();

    translate(width / 2, height - 60);

    // Convert distance to radar radius
    float objectRadius = map(
      distance,
      0,
      maxDistance,
      0,
      radarRadius
    );

    float x =
      cos(radians(angle)) *
      objectRadius;

    float y =
      -sin(radians(angle)) *
      objectRadius;

    // --------------------------
    // Red detection beam
    // --------------------------

    // Large red glow
    stroke(255, 0, 0, 25);
    strokeWeight(30);

    line(
      0,
      0,
      x,
      y
    );

    // Medium red glow
    stroke(255, 0, 0, 70);
    strokeWeight(16);

    line(
      0,
      0,
      x,
      y
    );

    // Thick red object beam
    stroke(255, 30, 30, 220);
    strokeWeight(7);

    line(
      0,
      0,
      x,
      y
    );

    // Bright center
    stroke(255, 160, 160, 255);
    strokeWeight(2);

    line(
      0,
      0,
      x,
      y
    );

    // --------------------------
    // Target glow
    // --------------------------

    noStroke();

    fill(255, 0, 0, 25);
    ellipse(x, y, 70, 70);

    fill(255, 0, 0, 50);
    ellipse(x, y, 50, 50);

    fill(255, 0, 0, 100);
    ellipse(x, y, 30, 30);

    fill(255, 40, 40, 200);
    ellipse(x, y, 18, 18);

    fill(255, 200, 200);
    ellipse(x, y, 7, 7);

    // --------------------------
    // Target crosshair
    // --------------------------

    stroke(255, 80, 80, 220);
    strokeWeight(2);

    line(
      x - 22,
      y,
      x + 22,
      y
    );

    line(
      x,
      y - 22,
      x,
      y + 22
    );

    // --------------------------
    // Target text
    // --------------------------

    fill(255, 80, 80);

    textSize(16);
    textAlign(CENTER, BOTTOM);

    text(
      "TARGET",
      x,
      y - 28
    );

    textSize(13);

    text(
      distance + " cm",
      x,
      y - 48
    );

    popMatrix();
  }
}


// =====================================
// INFORMATION PANEL
// =====================================

void drawInformationPanel() {

  // Main title
  fill(0, 255, 120);

  textSize(28);
  textAlign(LEFT, TOP);

  text(
    "ULTRASONIC RADAR SYSTEM",
    20,
    20
  );

  // Subtitle
  fill(100, 255, 150);

  textSize(14);

  text(
    "Detection Range: 0 - 50 cm",
    22,
    52
  );

  // Panel background
  fill(0, 185);

  stroke(0, 255, 120, 120);
  strokeWeight(1.5);

  rect(
    20,
    80,
    310,
    135,
    14
  );

  // Angle
  fill(180, 255, 190);

  textSize(18);
  textAlign(LEFT, TOP);

  text(
    "Angle: " + angle + "°",
    40,
    102
  );

  // ---------------------------------
  // Out of range
  // ---------------------------------

  if (
    distance == 999 ||
    distance <= 0 ||
    distance > maxDistance
  ) {

    fill(180, 255, 190);

    text(
      "Distance: Out of Range",
      40,
      140
    );

    fill(0, 255, 120);

    text(
      "Status: Scanning...",
      40,
      178
    );
  }

  // ---------------------------------
  // Target detected
  // ---------------------------------

  else {

    fill(180, 255, 190);

    text(
      "Distance: " +
      distance +
      " cm",
      40,
      140
    );

    fill(255, 70, 70);

    text(
      "Status: Target Detected",
      40,
      178
    );
  }

  // Bottom caption
  fill(100, 255, 140);

  textSize(14);
  textAlign(CENTER, BOTTOM);

  text(
    "Arduino + HC-SR04 + Servo Radar",
    width / 2,
    height - 15
  );
}


// =====================================
// TRAIL CLASS
// =====================================

class TrailLine {

  int angle;

  TrailLine(int a) {
    angle = a;
  }
}
