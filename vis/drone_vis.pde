Table unstableData;
Table stableData;
int currentRow = 0;
float scaleFactor = 1000.0; 

PShape droneModel;

float smoothURoll, smoothUPitch, smoothUYaw;
float smoothSRoll, smoothSPitch, smoothSYaw;

float playbackSpeed = 0.5; 
float floatRowIndex = 0;

void setup() {
  size(1200, 700, P3D); 
  frameRate(60); 
  
  unstableData = loadTable("drone_unstable_data.csv", "header");
  stableData = loadTable("drone_stabilized_output.csv", "header");

  try {
    droneModel = loadShape("drone.obj");
    
    PImage skin = loadImage("Blury.jpg"); 
    
    if (droneModel != null) {
      droneModel.setTexture(skin);
      
      droneModel.scale(40.0); 
      droneModel.rotateX(PI/2); 
    }
  } catch (Exception e) {
    println("Could not load model or texture.");
  }

  if (unstableData == null || stableData == null) {
    println("Error: CSV files missing.");
    exit();
  }
}

void draw() {
  background(40);
  lights();
  pointLight(255, 255, 255, width/2, height/2, 200);
  
  floatRowIndex += playbackSpeed; 
  currentRow = floor(floatRowIndex);
  
  if (currentRow < unstableData.getRowCount() - 1 && currentRow < stableData.getRowCount() - 1) {
    
    TableRow uRow = unstableData.getRow(currentRow);
    TableRow sRow = stableData.getRow(currentRow);
    
    float targetURoll  = radians(uRow.getInt("roll") / scaleFactor);
    float targetUPitch = radians(uRow.getInt("pitch") / scaleFactor);
    float targetUYaw   = radians(uRow.getInt("yaw") / scaleFactor);
    
    float targetSRoll  = radians(sRow.getInt("roll") / scaleFactor);
    float targetSPitch = radians(sRow.getInt("pitch") / scaleFactor);
    float targetSYaw   = radians(sRow.getInt("yaw") / scaleFactor);

    float smoothFactor = 0.1; 
    
    smoothURoll  = lerp(smoothURoll, targetURoll, smoothFactor);
    smoothUPitch = lerp(smoothUPitch, targetUPitch, smoothFactor);
    smoothUYaw   = lerp(smoothUYaw, targetUYaw, smoothFactor);
    
    smoothSRoll  = lerp(smoothSRoll, targetSRoll, smoothFactor);
    smoothSPitch = lerp(smoothSPitch, targetSPitch, smoothFactor);
    smoothSYaw   = lerp(smoothSYaw, targetSYaw, smoothFactor);

    pushMatrix();
    translate(width/4, height/2, 0); 
    drawLabel("UNSTABLE (Windy)", color(255, 100, 100));
    
    rotateY(smoothUYaw);
    rotateX(smoothUPitch);
    rotateZ(smoothURoll);
    
    drawDrone(color(255, 50, 50));
    popMatrix();
    
    pushMatrix();
    translate(3*width/4, height/2, 0);
    drawLabel("STABILIZED (PID)", color(100, 255, 100));
    
    rotateY(smoothSYaw);
    rotateX(smoothSPitch);
    rotateZ(smoothSRoll);
    
    drawDrone(color(50, 255, 50));
    popMatrix();

  } else {
    floatRowIndex = 0;
    
    smoothURoll = 0; smoothUPitch = 0; smoothUYaw = 0;
    smoothSRoll = 0; smoothSPitch = 0; smoothSYaw = 0;
  }
}

void drawLabel(String txt, int c) {
  fill(c);
  textSize(24);
  textAlign(CENTER);
  text(txt, 0, -200);
}

void drawDrone(int c) {
  if (droneModel != null) {
    shape(droneModel);
  } else {
    noStroke();
    fill(c);
    box(60, 20, 100);
    fill(200);
    box(200, 10, 10);
    box(10, 10, 200);
    fill(c, 150);
    pushMatrix(); translate(-100, -10, 0); cylinder(25); popMatrix();
    pushMatrix(); translate(100, -10, 0);  cylinder(25); popMatrix();
    pushMatrix(); translate(0, -10, -100); cylinder(25); popMatrix();
    pushMatrix(); translate(0, -10, 100);  cylinder(25); popMatrix();
  }
}

void cylinder(float r) {
  pushMatrix();
  rotateX(PI/2);
  ellipse(0,0,r*2,r*2);
  popMatrix();
}
