# Expansion machine/part specifications
**Proposals only.** Distances and masses in SI, but functionality must be proven in engine. No real-world safety certification.

## almanac.part.01: Calibration Tripod
Type `sensor`, material resource `alloy`, mass 3.8 kg, dimensions [0.6, 1.1, 0.6] m, socket family `stud`.
Holds three independent sensor fixtures on a fixed surveyed baseline.
**Test limitation:** No precision claim without real calibration.
**Small joke:** Has a folding foot labeled MOSTLY LEVEL.

## almanac.part.02: Angle Surveyor
Type `sensor`, material resource `copper`, mass 1.4 kg, dimensions [0.4, 0.4, 0.4] m, socket family `electric_low`.
Reads the rotation of a placed reference arm in game degrees.
**Test limitation:** Not a real optical instrument.
**Small joke:** Its factory sticker says ASK AGAIN LATER.

## almanac.part.03: Acoustic Reflector
Type `acoustic`, material resource `alloy`, mass 12.0 kg, dimensions [1.4, 1.8, 0.2] m, socket family `stud`.
Reorients simulated echo rays without blasting loud sound.
**Test limitation:** Simplified time-of-flight model only.
**Small joke:** Plays a tiny polite boing if hit.

## almanac.part.04: Echo Pinger
Type `acoustic`, material resource `copper`, mass 2.3 kg, dimensions [0.3, 0.4, 0.3] m, socket family `electric_low`.
Emits bounded game echo pulses for triangulation puzzles.
**Test limitation:** No real ultrasonic sensor advice.
**Small joke:** Has a mute button shaped like a whisper.

## almanac.part.05: Counterweight Basket
Type `motion`, material resource `stone`, mass 45.0 kg, dimensions [0.8, 1.0, 0.8] m, socket family `rope`.
Accepts controllable cargo mass in the game lift solver.
**Test limitation:** Requires attachment and failure-safe physics verification.
**Small joke:** Stamped HANDLE WITH GRAVITY.

## almanac.part.06: Friction Clutch
Type `motion`, material resource `alloy`, mass 5.8 kg, dimensions [0.4, 0.4, 0.4] m, socket family `axle`.
Limits transmission coupling and gives a visible slip gauge.
**Test limitation:** Not a real industrial torque rating.
**Small joke:** A caution label reads EXPECT OPINIONS.

## almanac.part.07: Passive Wind Vane
Type `weather`, material resource `timber`, mass 1.8 kg, dimensions [0.5, 1.4, 0.5] m, socket family `stud`.
Tracks the dominant wind vector in a simplified sampling window.
**Test limitation:** Cannot foretell storms.
**Small joke:** Always points toward pastry when broken.

## almanac.part.08: Wind Log Module
Type `weather`, material resource `copper`, mass 0.7 kg, dimensions [0.3, 0.3, 0.3] m, socket family `electric_low`.
Stores a bounded history of gust readings.
**Test limitation:** Only a small in-memory circular buffer on Pi.
**Small joke:** Its first log is PHEW.

## almanac.part.09: Hysteresis Controller
Type `control`, material resource `copper`, mass 0.9 kg, dimensions [0.3, 0.2, 0.3] m, socket family `electric_low`.
Offers two thresholds and an explicit manual override for sensors.
**Test limitation:** Sandbox control logic; no real equipment control.
**Small joke:** Contains a switch labeled PANIC? NO.

## almanac.part.10: Debounce Gate
Type `control`, material resource `copper`, mass 0.4 kg, dimensions [0.3, 0.2, 0.3] m, socket family `electric_low`.
Suppresses repeated simulated count pulses inside a chosen time window.
**Test limitation:** False positives still possible.
**Small joke:** Claims to be a professional bouncer.

## almanac.part.11: Two-Sensor Comparator
Type `control`, material resource `copper`, mass 1.1 kg, dimensions [0.4, 0.3, 0.4] m, socket family `electric_low`.
Highlights disagreement instead of silently picking a winner.
**Test limitation:** Does not classify health or safety conditions.
**Small joke:** Painted with two eyebrows.

## almanac.part.12: Emergency Manual Override
Type `control`, material resource `alloy`, mass 1.6 kg, dimensions [0.4, 0.6, 0.3] m, socket family `stud`.
Requires explicit player interaction to bypass an automated control.
**Test limitation:** Never auto-activates powered hazards.
**Small joke:** Has an accessible large yellow handle.

## almanac.part.13: Damping Cartridge
Type `motion`, material resource `alloy`, mass 8.5 kg, dimensions [0.4, 0.8, 0.4] m, socket family `slider`.
Tunes game oscillation decay on carts or suspended platforms.
**Test limitation:** Gameplay damping not a verified shock absorber.
**Small joke:** Includes a label LESS DRAMA.

## almanac.part.14: Soft Cargo Cradle
Type `cargo`, material resource `timber`, mass 14.0 kg, dimensions [1.2, 0.5, 1.0] m, socket family `stud`.
Reduces cargo vibration in game testing at a trade-off in mass.
**Test limitation:** Must still be properly restrained in gameplay.
**Small joke:** A blanket reads FRAGILE EGO.

## almanac.part.15: Safe Flow Diverter
Type `water`, material resource `timber`, mass 7.0 kg, dimensions [1.0, 0.3, 0.8] m, socket family `stud`.
Routes small fictional water flow between paths and preserves habitat zones.
**Test limitation:** No real flood-control rating.
**Small joke:** Contains a tiny rubber duck glyph.

## almanac.part.16: Level Float
Type `water`, material resource `copper`, mass 1.2 kg, dimensions [0.3, 0.7, 0.3] m, socket family `slider`.
Creates noisy game-level telemetry used in sensor comparison.
**Test limitation:** No potable water/hardware advice.
**Small joke:** Insists it is having an uplifting day.

## almanac.part.17: Solar Shade Sail
Type `environment`, material resource `cloth`, mass 3.0 kg, dimensions [2.0, 0.2, 2.0] m, socket family `rope`.
Adjustable shade for heat-sensitive flora without harvesting it.
**Test limitation:** Simulated sun angle, not fabric safety cert.
**Small joke:** One corner bears an embroidered cactus.

## almanac.part.18: Wildlife-Safe Marker
Type `environment`, material resource `timber`, mass 0.3 kg, dimensions [0.3, 0.7, 0.3] m, socket family `stud`.
Low-intensity visual reference for robot paths near wildlife.
**Test limitation:** Must not disturb animals with light/audio.
**Small joke:** Stamped SMALL BUT SIGNIFICANT.

## almanac.part.19: Low-Ratio Gearbox
Type `vehicle`, material resource `alloy`, mass 24.0 kg, dimensions [0.7, 0.6, 0.7] m, socket family `axle`.
Provides slow high-torque gameplay configuration for hill missions.
**Test limitation:** Torque curves must be measured in engine.
**Small joke:** The gear teeth are labeled VERY DETERMINED.

## almanac.part.20: Stability Telemetry Mast
Type `sensor`, material resource `copper`, mass 3.5 kg, dimensions [0.4, 1.5, 0.4] m, socket family `electric_low`.
Displays real in-engine acceleration/tilt if wired to physics samples.
**Test limitation:** Readings are game observations.
**Small joke:** Has a pennant saying OPTIMISM OPTIONAL.

## almanac.part.21: Accessible Signal Lantern
Type `signal`, material resource `glass`, mass 2.6 kg, dimensions [0.4, 0.7, 0.4] m, socket family `electric_low`.
Shows clear low-frequency visual warning pattern as an audio alternative.
**Test limitation:** Configurable flashing limit; avoid seizure triggers.
**Small joke:** The lantern calls itself highly visible.

## almanac.part.22: Rotating Mirror Array
Type `optics`, material resource `glass`, mass 8.0 kg, dimensions [1.1, 1.2, 0.3] m, socket family `hinge`.
Re-aims simulated sightline rays in fog and cave puzzles.
**Test limitation:** Game light model cannot certify real navigation.
**Small joke:** Mirror frame includes a tiny moustache outline.

## almanac.part.23: Salvage Separator
Type `sorting`, material resource `alloy`, mass 18.0 kg, dimensions [1.4, 1.0, 1.0] m, socket family `stud`.
Sorts ferrous and nonferrous simulated items via safe abstract materials.
**Test limitation:** No real magnet risk statement.
**Small joke:** The reject bin is named HMM.

## almanac.part.24: Slow-Speed Governor
Type `control`, material resource `copper`, mass 2.0 kg, dimensions [0.6, 0.4, 0.5] m, socket family `electric_low`.
Regulates fictional vehicle velocity with brake assist.
**Test limitation:** Cannot substitute for a real vehicle controller.
**Small joke:** Its dial ends at RELAX.

