function [status] = DAQmxExportSignal(task, sigID, terminal)

% DAQmx_Val_StartTrigger = 12491;

[status]=calllib('mynidaqmx','DAQmxExportSignal', ...
    task, sigID, terminal);
