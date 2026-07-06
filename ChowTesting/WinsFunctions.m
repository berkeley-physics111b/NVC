% DAQmxFunctions
% Locations: C:\support\NVC\MATLAB_Code_RT2\mytoolboxes\nidaqmx
%   Can also make direct library calls
%   DAQmxFunctionPool for higher lvl fns

status = calllib('mynidaqmx','DAQmxResetDevice','Dev1') %DAQmxResetDevice(Device)
status = DAQmxResetDevice('Dev1')

% [status,~,task] = calllib('mynidaqmx','DAQmxCreateTask','',uint32(1));
% DAQmxErr(status)
% 
name = '';
DAQmx_Val_Volts= 10348; % measure volts
Units = DAQmx_Val_Volts;    
scaleName = '';
% 
% [status,task,chans] = calllib('mynidaqmx','DAQmxCreateAOVoltageChan',...
%     task,'Dev1/ao1',name,-10,10,Units,scaleName);
% 
% DAQmxWriteAnalogScalarF64(task,1,0,1)

[ status, TaskName, task ] = DAQmxCreateTask([]);
DAQmxErr(DAQmxCreateAOVoltageChan(task,'Dev1/ao1',-10,10,DAQmx_Val_Volts))
status = status + DAQmxWriteAnalogScalarF64(task,1,0,5)


%%% Pull up ImageNVC GUI
ImageNVC


%%% Pull up Experiment_PB_DAQ GUI
Experiment_PB_DAQ
