function [stat, task] = SetHWTrigStartStopCounter(N, sampclk, armstart)
    %Takes number of points to read, sampclk port, armstart port
    %Returns status, taskhandle

        %Added by M Chow on 6-1-19
    DAQmx_Val_Volts= 10348; % measure volts
    DAQmx_Val_Rising = 10280; % Rising
    DAQmx_Val_Falling =10171; % Falling
    DAQmx_Val_FiniteSamps = 10178; % Finite Samples
    DAQmx_Val_CountUp = 10128; % Count Up
    DAQmx_Val_CountDown = 10124; % Count Down
    DAQmx_Val_GroupByChannel = 0; % Group per channel
    DAQmx_Val_ContSamps =10123; % Continuous Samples

    [ status, ~, task] = DAQmxCreateTask([]);
    DAQmxErr(status)
    
    status = DAQmxCreateCICountEdgesChan(task,PortMap('Ctr in'),'',... 
        DAQmx_Val_Falling, 0, DAQmx_Val_CountUp);
    DAQmxErr(status)
    
    stat = DAQmxCfgSampClkTiming(task,sampclk,1.0,... 
        DAQmx_Val_Falling,DAQmx_Val_FiniteSamps ,N);
    DAQmxErr(stat)

    DAQmx_Val_DoNotInvertPolarity = 0;
    stat = calllib('mynidaqmx', 'DAQmxConnectTerms', armstart, ...
        '/Dev1/Ctr0StartArmTrigger', DAQmx_Val_DoNotInvertPolarity)
    DAQmxErr(stat)
        
        %% Things that look like they might work, but don't
%     stat = DAQmxCfgDigEdgeStartTrig(task, armstart, DAQmx_Val_Rising);
%     DAQmxErr(stat)  
    %Error -200452: Specified property is not supported by the device or is not applicable to the task

%     DAQmx_Val_StartTrig = 12491;
%     stat = calllib('mynidaqmx', 'DAQmxExportSignal', task, DAQmx_Val_StartTrig, armstart);
%     DAQmxErr(stat)
    %Error -200375: Signal type requested to be exported is not supported for the specified task running on the given device
%     
%     DAQmx_Val_AdvanceTrigger = 12488;
%     stat = calllib('mynidaqmx', 'DAQmxExportSignal', task, DAQmx_Val_AdvanceTrigger, armstart);
%     DAQmxErr(stat)
    %Error -200375: Signal type requested to be exported is not supported for the specified task running on the given device

%     DAQmx_Val_DoNotInvertPolarity = 0;
%     stat = calllib('mynidaqmx', 'DAQmxConnectTerms', '/Dev1/Ctr0StartArmTrigger', ...
%         armstart, DAQmx_Val_DoNotInvertPolarity);
%     DAQmxErr(stat)
    %Error -89136: Specified route cannot be satisfied, because the hardware does not support it.
    
%     Untested:    
%     Scan chains
%     DAQmx_Val_ChangeDetectionEvent = 12511; %breifly tested and didn't
%     work
%     DAQmx_ArmStartTrig_Type = int32(5140); %0x1414
%     stat = DAQmx_Get
end