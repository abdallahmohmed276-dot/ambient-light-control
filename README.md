# Ambient Light Control

Automatic lamp driven by an LDR light sensor, modelled in MATLAB/Simulink: the sensor output is compared with a light threshold and a relay with 2-unit hysteresis switches the lamp on when it gets dark.

![Ambient Light Control model open in Simulink](ambient-light-model.jpg)

## Overview

- **Ambient light:** sine wave, amplitude 40 around a bias of 50 at 0.3 rad/s, so it swings between about 10 and 90 with a period of roughly 21 s
- **Sensor:** first-order LDR model, transfer function 1 / (0.5s + 1), so the reading lags the real light
- **Controller:** Relay with ±2 hysteresis around the threshold of 40, lamp output 1 (on) or 0 (off)
- **Logging:** ambient light and sensor output muxed to the scope, plus `light_out` and `lamp_out` written to the workspace
- **Simulation:** 20 s with the ode45 solver

## Model structure

| Block | Type | Role |
| --- | --- | --- |
| `Threshold` | Constant | Light threshold, 40 |
| `Ambient Light` | Sine Wave | Amplitude 40, bias 50, frequency 0.3 rad/s |
| `LDR Sensor` | Transfer Fcn | Sensor lag, 1 / (0.5s + 1) |
| `Error` | Sum (+-) | Threshold minus sensor output |
| `Lamp Switch` | Relay | On when the error rises above +2, off when it falls below -2; outputs 1 or 0 |
| `Mux` | Mux (2 inputs) | Combines ambient light and sensor output for the scope |
| `Scope` | Scope (2 ports) | Lamp state and the two light signals during the simulation |
| `Light Data` | To Workspace | Logs `light_out` |
| `Lamp Data` | To Workspace | Logs `lamp_out` |

Signal path: `Threshold -> Error -> Lamp Switch -> Scope` and `Lamp Data`, with `Ambient Light -> LDR Sensor -> Error` and both light signals routed through `Mux` to the scope and to `light_out`.

Sign convention: the threshold enters the `Error` block's + port and the sensor output its - port, so the error is threshold minus sensor. The lamp switches on when the error exceeds +2, which means the sensor reading has fallen below 38, and switches off again only when the error drops below -2, meaning the sensor has risen above 42. That 4-unit dead band is what stops the lamp chattering at dusk.

## Parameters

| Parameter | Value |
| --- | --- |
| Ambient light | 50 + 40 sin(0.3 t) |
| Sensor time constant | 0.5 s (1 / (0.5s + 1)) |
| Threshold | 40 |
| Relay hysteresis | ±2 (on below 38, off above 42 in sensor terms) |
| Lamp output | 1 when on, 0 when off |
| Stop time | 20 s |
| Solver | ode45 |

## Results

![Ambient light control response](ambient-light-response.jpg)

*Response plotted in MATLAB from this model's simulation.*

![Ambient light and lamp state in the Scope](ambient-light-scope.jpg)

*Scope output from the same run.*

The ambient light swings between about 10 and 90 over a 21 s period and the filtered sensor lags it. The lamp switches on at about t = 11.9 s, when the sensor falls below 38, and stays on through the dark half of the cycle.

## Files

| File | Description |
| --- | --- |
| `ambient_light_control.slx` | Simulink model |
| `build_ambient_light_control.m` | Script that rebuilds the model, simulates it and plots the response |
| `ambient-light-model.jpg` | Model open in Simulink |
| `ambient-light-response.jpg` | Response figure |
| `ambient-light-scope.jpg` | Scope output |

GitHub cannot preview Simulink files, which is why a screenshot of the model is included above.

## How to run

Requires MATLAB with Simulink (base Simulink only, no extra toolboxes).

**Option 1, open the model:** open `ambient_light_control.slx` in Simulink and press Run. The lamp state and both light signals appear in `Scope`, and `light_out` and `lamp_out` land in the workspace.

**Option 2, rebuild from script:** put the folder on the MATLAB path and run `build_ambient_light_control.m`. The script creates the model from scratch, simulates it and plots the light signals against the threshold plus the lamp state. Note that it deletes and recreates `ambient_light_control.slx` as part of the build.

