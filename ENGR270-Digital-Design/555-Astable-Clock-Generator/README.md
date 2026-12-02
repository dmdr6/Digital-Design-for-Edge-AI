# Astable 555 Timer Oscillator & Variable Clock Generator

**Course:** ENGR 270 – Digital Design  
**Focus:** Sequential Timing & Breadboard Prototyping  

## Overview

Most sequential digital systems—including counters, shift registers, and finite state machines—require a stable periodic clock signal to synchronize state transitions[cite: 1]. This project implements a free-running **NE555 astable multivibrator** powered at **+5 V** (TTL logic level) with a potentiometer ($R_2$) to continuously adjust the output square-wave clock frequency[cite: 1, 3]. 

This variable clock generator serves as the timing source for driving multi-flip-flop sequential counters and 7-segment displays[cite: 1].

---

## Circuit Schematic

![Astable 555 Timer Schematic](assets/555%20Timer%20Lab%20Schematic.jpg)

### How It Works
1. **Charging Phase (Output HIGH):** When power is applied, timing capacitor $C_1$ starts at $0\text{ V}$, forcing Pin 3 (`OUT`) HIGH[cite: 2]. $C_1$ charges from $+V_{CC}$ through $R_1$ and $R_2$ until reaching $\frac{2}{3}V_{CC}$[cite: 2].
2. **Discharging Phase (Output LOW):** At $\frac{2}{3}V_{CC}$, the internal upper comparator resets the flip-flop, turning ON the discharge transistor (Pin 7) and driving Pin 3 LOW[cite: 2]. $C_1$ discharges through $R_2$ into Pin 7 until dropping to $\frac{1}{3}V_{CC}$, restarting the cycle[cite: 2].

---

## Governing Design Equations

| Parameter | Formula | Notes |
| :--- | :--- | :--- |
| **HIGH Time ($t_H$)** | $t_H = 0.693(R_1 + R_2)C_1$ | Charging time ($\frac{1}{3}V_{CC} \rightarrow \frac{2}{3}V_{CC}$)[cite: 2] |
| **LOW Time ($t_L$)** | $t_L = 0.693(R_2)C_1$ | Discharging time ($\frac{2}{3}V_{CC} \rightarrow \frac{1}{3}V_{CC}$)[cite: 2] |
| **Total Period ($T$)** | $T = t_H + t_L = 0.693(R_1 + 2R_2)C_1$ | Full cycle duration in seconds[cite: 2] |
| **Frequency ($f$)** | $f = \frac{1}{T} = \frac{1.44}{(R_1 + 2R_2)C_1}$ | Output square-wave clock rate in Hz[cite: 2] |
| **Duty Cycle ($D$)** | $D = \frac{R_1 + R_2}{R_1 + 2R_2} \times 100\%$ | Always $> 50\%$ in standard astable mode[cite: 2] |

> **Design Safety Note:** A series limiting resistor is included with the potentiometer so $R_2$ never reaches $0\ \Omega$, preventing Pin 7 from shorting directly to $+V_{CC}$ through $R_1$ and damaging the internal discharge transistor.

---

## Bill of Materials (BOM)

*(Update any values below if you used different resistor/capacitor ratings on your board)*

* **IC:** NE555 Timer IC (8-pin DIP)[cite: 1, 2]
* **Power Supply:** $+5\text{ V}$ DC regulated source[cite: 3]
* **Resistor $R_1$:** $1\text{ k}\Omega$[cite: 3]
* **Variable Resistance $R_2$:** $100\text{ k}\Omega$ potentiometer in series with a $1\text{ k}\Omega$ safety limiting resistor[cite: 3]
* **Timing Capacitor ($C_1$):** $10\ \mu\text{F}$ electrolytic capacitor[cite: 3]
* **Control Voltage Decoupling Capacitor ($C_2$):** $0.01\ \mu\text{F}$ ceramic capacitor (Pin 5 to GND)[cite: 2, 3]
* **Output Indicator:** LED in series with a $330\ \Omega$ current-limiting resistor on Pin 3 (`OUT`)[cite: 3]
* **Prototyping Hardware:** Solderless breadboard and color-coded jumper wires (`Red` = $+V_{CC}$, `Black/Blue` = `GND`)[cite: 3]

---

## Pinout & Wiring Guide

Locate **Pin 1** on the NE555 chip using the semicircular notch or dot on the top of the package (pins are numbered counter-clockwise from 1 to 8)[cite: 4]:

* **Pin 1 (`GND`):** Connect to ground rail[cite: 2, 4].
* **Pin 2 (`TRIG`):** Jumper directly to **Pin 6 (`THRESH`)**, the lower leg of $R_2$, and the positive lead of $C_1$[cite: 2, 4].
* **Pin 3 (`OUT`):** Connect to the anode (long leg) of the indicator LED through a $330\ \Omega$ resistor; connect the LED cathode (short leg) to `GND`[cite: 2, 3, 4].
* **Pin 4 (`RST`):** Tie directly to $+5\text{ V}$ rail to prevent unintended resets[cite: 2, 4].
* **Pin 5 (`CONT`):** Connect to `GND` through the $0.01\ \mu\text{F}$ decoupling capacitor[cite: 2, 3, 4].
* **Pin 6 (`THRESH`):** Tied to **Pin 2 (`TRIG`)**[cite: 2, 4].
* **Pin 7 (`DISCH`):** Connect between $R_1$ and the potentiometer network ($R_2$)[cite: 2, 4].
* **Pin 8 (`VCC`):** Connect to $+5\text{ V}$ rail[cite: 2, 3, 4].

---

## Simulation & Physical Verification

### Tinkercad Circuit Simulation
Before physical assembly, the layout and variable blink behavior were verified in Tinkercad Circuits[cite: 2, 3].

![Tinkercad Simulation Layout](assets/555%20Timer%20Lab%20Simulation.png)

### Physical Breadboard Build
The verified layout was transferred onto a physical breadboard using flat, color-coded wiring[cite: 3]. Variable frequency operation was confirmed by observing smooth changes in the output LED pulse rate across the potentiometer's rotation range[cite: 3].

![Physical Breadboard Build](assets/555%20Timer%20Lab%20Breadboard%20Build.jpg)

### Hardware Demo Video
* **[Watch the Breadboard Blink Rate Demo (`assets/555 Timer Lab.mp4`)](assets/555%20Timer%20Lab.mp4)**
