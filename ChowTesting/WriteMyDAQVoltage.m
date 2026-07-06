function status = WriteMyDAQVoltage(varargin)

switch nargin
    case 1
        port = 'ao0';
    case 2
        port = varargin{2};
end
voltage = varargin{1};

    DAQmx_Val_Voltage = 10348;

    [status, ~, taskhandle] = DAQmxCreateTask('');
    DAQmxErr(status)
    DAQmxErr(calllib('mynidaqmx', 'DAQmxCreateAOVoltageChan',...
                taskhandle, ['myDAQ1/', port], '', -10, 10, DAQmx_Val_Voltage, ''))
    status = DAQmxWriteAnalogScalarF64(taskhandle,1,0,voltage);       

end