# Conveyor defect-sorting line — PLC control logic

A small industrial automation project: a PLC program (IEC 61131-3, Structured Text) that controls a conveyor belt with automatic defect sorting, plus a browser-based mimic panel for visualizing the logic.

Built as a self-taught exercise in PLC programming, since IEC 61131-3 and Structured Text are not part of my university curriculum.

## What it does

A part travels down a conveyor belt. A sensor detects when a part passes. A second sensor further down the line flags defective parts. When a defect is detected, a pneumatic ejector cylinder pushes the part off the line — but only after a calculated delay that accounts for the physical distance the part still needs to travel to reach the ejector.

An emergency stop input halts the line immediately from any state.

## Why the transport delay matters

A naive implementation fires the ejector the instant the defect sensor triggers. In a real line, the ejector is physically located downstream of the sensor, so firing immediately would miss the part entirely.

This program adds an intermediate `ST_WAIT_TO_EJECT` state that holds for a calculated delay — `travel_time = distance_sensor_to_ejector / belt_speed` — before triggering the ejector, so the actuator fires when the part is actually in position. `T#500MS` is used in this project as a placeholder value in place of real measured line parameters.

## State machine

| State | Description |
|---|---|
| `ST_IDLE` | Line stopped, waiting for start command |
| `ST_RUNNING` | Belt running, monitoring for parts and defects |
| `ST_WAIT_TO_EJECT` | Defect detected; waiting for the part to reach the ejector |
| `ST_EJECTING` | Part at the ejector; cylinder extended |
| `ST_STOPPED` | Emergency stop active |

| Transition | Condition |
|---|---|
| `IDLE → RUNNING` | Start pressed, E-stop not active |
| `RUNNING → WAIT_TO_EJECT` | Defect sensor triggers |
| `WAIT_TO_EJECT → EJECTING` | Travel delay elapsed |
| `EJECTING → RUNNING` | Eject pulse complete |
| `RUNNING → IDLE` | Stop pressed |
| `STOPPED → IDLE` | E-stop cleared and start pressed |
| any state `→ STOPPED` | E-stop triggered (highest priority, checked every scan) |

## Files

- `conveyor_sorting_openplc.st` — Structured Text program, written for OpenPLC Editor. Includes the `E_ConveyorState` enumeration and the main program.
- `scada_mimic.html` — standalone browser panel that visualizes the same state machine logic (belt, sensors, ejector, part counters). Open directly in a browser, no build step or server required.

## Note on the mimic panel

`scada_mimic.html` reproduces the PLC's state machine logic independently in JavaScript for demonstration purposes. It is not wired to the OpenPLC runtime via Modbus — it does not read live values from a running controller. Sensor events are simulated locally through the panel's own buttons.

## Tech

- IEC 61131-3 Structured Text
- OpenPLC Editor / Runtime
- Standard function blocks: `TON`, `R_TRIG`

## Possible next steps

- Live Modbus TCP link between the mimic panel and OpenPLC Runtime
- Shift-register-based part tracking instead of a fixed travel-time delay, for lines running multiple parts concurrently
- SCADA visualization built directly in a PLC-native tool (e.g. Simp Light)
