clc; clear; close all;
bdclose('all');

model = 'ambient_light_control';
if exist([model '.slx'], 'file')
    delete([model '.slx']);
end
new_system(model);
open_system(model);
set_param(model, 'Location', [100 100 950 600]);

add_block('simulink/Sources/Constant', [model '/Threshold'], ...
    'Value', '40', 'Position', [140 30 180 60]);
add_block('simulink/Sources/Sine Wave', [model '/Ambient Light'], ...
    'Amplitude', '40', 'Bias', '50', 'Frequency', '0.3', 'Position', [40 105 80 145]);
add_block('simulink/Continuous/Transfer Fcn', [model '/LDR Sensor'], ...
    'Numerator', '[1]', 'Denominator', '[0.5 1]', 'Position', [140 105 210 145]);
add_block('simulink/Math Operations/Sum', [model '/Error'], ...
    'Inputs', '+-', 'Position', [260 75 290 105]);
add_block('simulink/Discontinuities/Relay', [model '/Lamp Switch'], ...
    'OnSwitchValue', '2', 'OffSwitchValue', '-2', ...
    'OnOutputValue', '1', 'OffOutputValue', '0', 'Position', [340 70 390 110]);
add_block('simulink/Signal Routing/Mux', [model '/Mux'], ...
    'Inputs', '2', 'Position', [440 145 445 205]);
add_block('simulink/Sinks/Scope', [model '/Scope'], ...
    'NumInputPorts', '2', 'Position', [520 80 560 130]);
add_block('simulink/Sinks/To Workspace', [model '/Light Data'], ...
    'VariableName', 'light_out', 'Position', [520 160 590 190]);
add_block('simulink/Sinks/To Workspace', [model '/Lamp Data'], ...
    'VariableName', 'lamp_out', 'Position', [520 220 590 250]);

add_line(model, 'Threshold/1',     'Error/1',       'autorouting', 'on');
add_line(model, 'Ambient Light/1', 'LDR Sensor/1');
add_line(model, 'LDR Sensor/1',    'Error/2',       'autorouting', 'on');
add_line(model, 'Error/1',         'Lamp Switch/1');
add_line(model, 'Ambient Light/1', 'Mux/1',         'autorouting', 'on');
add_line(model, 'LDR Sensor/1',    'Mux/2',         'autorouting', 'on');
add_line(model, 'Lamp Switch/1',   'Scope/1',       'autorouting', 'on');
add_line(model, 'Mux/1',           'Scope/2',       'autorouting', 'on');
add_line(model, 'Mux/1',           'Light Data/1',  'autorouting', 'on');
add_line(model, 'Lamp Switch/1',   'Lamp Data/1',   'autorouting', 'on');

set_param(model, 'StopTime', '20');
set_param(model, 'Solver', 'ode45');
save_system(model);

out = sim(model);
open_system([model '/Scope']);
open_system(model);

light_ts = out.get('light_out');
lamp_ts  = out.get('lamp_out');

figure('Name', 'Ambient Light Control Response', 'Color', 'w');

subplot(2,1,1);
plot(light_ts.Time, light_ts.Data(:,1), 'b', 'LineWidth', 1.8); hold on;
plot(light_ts.Time, light_ts.Data(:,2), 'g--', 'LineWidth', 1.8);
yline(40, 'r--', 'Threshold (40)', 'LineWidth', 1.5);
title('Ambient Light Intensity & LDR Sensor Response');
xlabel('Time (seconds)');
ylabel('Light Level');
legend('Ambient Light', 'LDR Sensor Output', 'Threshold', 'Location', 'northeast');
grid on;

subplot(2,1,2);
stairs(lamp_ts.Time, lamp_ts.Data, 'k', 'LineWidth', 2);
title('Automatic Lamp Control (With Hysteresis)');
xlabel('Time (seconds)');
ylabel('Lamp State (ON/OFF)');
ylim([-0.2 1.2]);
grid on;
