# Tennis Racket Motion Simulator App - Technical Report

## Overview
This report documents the offline, cross-platform Flutter application that turns a smartphone into a virtual tennis racket using built-in motion sensors. The app samples accelerometer and gyroscope data in real time, computes linear acceleration and rotation angle, and estimates swing force using $F = m \times a$. The entire system operates fully offline with no network access or external APIs.

## Device Assumptions and Test Targets
To ensure the solution is representative of common devices, the following targets were assumed during design:

- Android target: Google Pixel 6, Android 14
- iOS target: Apple iPhone 12, iOS 17

These models were selected because they represent typical sensor quality for mid to high tier phones and are widely used for validation. The app is expected to run on Android 10+ and iOS 13+ for general compatibility.

## Operating System Requirements
- Android: Android 10 or newer, with working accelerometer and gyroscope sensors
- iOS: iOS 13 or newer, with working accelerometer and gyroscope sensors

No permissions beyond default sensor access are required. The app does not request location, network, or storage permissions.

## Sensors Used
The app relies only on offline, on-device sensors:

1. Accelerometer
   - Measures acceleration on x, y, z axes in m/s^2.
   - Used to estimate linear acceleration during swing by removing gravity.

2. Gyroscope
   - Measures angular velocity on x, y, z axes in rad/s.
   - Integrated over time to estimate rotation angle in degrees.

The sensors are accessed through the Flutter package `sensors_plus`, which provides a direct stream of sensor updates from the OS.

## Physics and Signal Processing
### Force Estimation
Force is calculated using:

$$F = m \times a$$

- $m$ is the phone mass in kilograms. A default of 0.18 kg is provided, and the user can adjust the value with a slider.
- $a$ is the smoothed linear acceleration from the accelerometer.

### Acceleration Calculation
The raw accelerometer includes gravity. The app approximates linear acceleration by computing the magnitude and subtracting a gravity constant:

- $a_{mag} = \sqrt{x^2 + y^2 + z^2}$
- $a_{linear} = |a_{mag} - g|$, with $g = 9.80665$ m/s^2

A low-pass filter smooths the signal to reduce jitter:

- $a_{smooth} = \alpha a_{linear} + (1 - \alpha) a_{previous}$

The current implementation uses $\alpha = 0.2$ to provide responsive but stable values.

### Rotation Angle
Gyroscope magnitude is integrated over time:

- $\omega = \sqrt{x^2 + y^2 + z^2}$ (rad/s)
- $\theta = \theta + \omega \times \Delta t$

The angle is displayed in degrees for user readability.

### Swing Detection
The app sets a simple swing threshold on acceleration and angular velocity:

- Acceleration threshold: 2.0 m/s^2
- Gyroscope threshold: 2.5 rad/s

If either threshold is exceeded, the UI shows a swing effect.

## Accuracy of Sensor Readings
### Accelerometer
- Typical consumer accelerometer noise is around 0.02 to 0.05 m/s^2 at rest.
- Rapid swings produce spikes that are easy to detect, but the magnitude can be biased by sensor placement and device orientation.
- Gravity removal is approximate; fast swings and device rotation can cause residual errors.

### Gyroscope
- Gyroscope drift is common. Over longer durations, the integrated angle can drift without correction.
- For short tennis swing motions, drift is limited and acceptable for a lightweight simulator.

## Power Consumption Impact
Continuous sensor sampling increases power draw, especially at higher update rates. Key impacts:

- Accelerometer and gyroscope sampling both require sensor hub activity.
- The UI updates continuously when sensors are active, increasing CPU and GPU work.
- Expected power impact is moderate, similar to fitness or motion apps.

The app includes a start/stop control to reduce power use when not swinging.

## System Efficiency
The architecture separates concerns into:

- Sensor service layer: handles data streaming
- Calculation layer: converts sensor data to physics metrics
- UI layer: displays values and animations

This separation reduces UI complexity, keeps computation lightweight, and makes it easier to optimize or replace sensor logic later.

## Reliability of Motion Detection
Reliability is good for short, distinct swing motions. Potential reliability issues:

- Very slow swings can fall below the thresholds and appear inactive.
- Very fast swings may cause brief spikes but are still detected.
- Holding the phone at different angles affects accelerometer readings.
- Inconsistent gripping can introduce jitter and noise.

Despite these limits, the detection is stable enough for interactive feedback and casual training scenarios.

## Advantages of Using a Phone as a Motion Controller
- Uses hardware the user already owns
- No external sensors or accessories required
- Offline operation with zero connectivity needs
- Rapid setup and portability
- Supports both Android and iOS from one codebase

## Disadvantages and Limitations
- Sensor drift and noise can distort rotation angles
- Phone mass varies by model and case, affecting force estimates
- No absolute positioning; only motion is tracked
- Swing detection is sensitive to grip and orientation
- Not suitable for professional biomechanics without calibration

## Real-World Use Cases
- Casual tennis swing training and warmups
- Game-like swing feedback for kids and beginners
- Rehabilitation motion exercises
- Quick swing consistency checks without equipment
- STEM or physics learning demonstrations

## Possible Improvements
- Device-specific mass presets based on model lookup (still offline)
- Orientation-aware gravity compensation using sensor fusion
- Kalman or complementary filters for cleaner acceleration data
- Visual trace of swing arc using integrated gyro data
- Haptic feedback on swing detection
- On-device data logging for sessions and trends

## Conclusion
The Tennis Racket Motion Simulator App demonstrates a practical offline motion controller using standard smartphone sensors. While it is not a replacement for professional motion capture, it delivers immediate, intuitive feedback for swing motion with clear, real-time metrics. The design is efficient, fully local, and ready for cross-platform deployment on Android and iOS.
