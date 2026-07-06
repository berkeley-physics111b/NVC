function DAQmxRampVoltage(outputTerminal, counter, startv, stopv)

   %Can't go faster than 1MHz with this
%    counter = 'myDAQ1/ctr0'; %Assumes using myDAQ1
   DAQmx_Val_Hz = 10373;
   DAQmx_Val_Rising = 10280;
   DAQmx_Val_LowFreq1Ctr = 10105;
   timeout = 10;
   
   %First time interval between triggers
   [status, ~, timeInterval] = DAQmxCreateTask([]);
   DAQmxErr(status);
   DAQmxErr(calllib('mynidaqmx', 'DAQmxCreateCIFreqChan', timeInterval,...
       counter, '', 1, 1000000, DAQmx_Val_Hz, DAQmx_Val_Rising, ...
       DAQmx_Val_LowFreq1Ctr, 1, 1, ''));
   N  = 1;
   readArray = zeros(1,N);
   arraySizeInSamps = N;
   sampsPerChanRead = libpointer('int32Ptr',0);
   DAQmxErr(DAQmxStartTask(timeInterval))
   DAQmxErr(DAQmxWaitUntilTaskDone(timeInterval, timeout))
   [status, array] = DAQmxReadCounterF64(timeInterval, 1, timeout, readArray, arraySizeInSamps, sampsPerChanRead )
   DAQmxErr(status);
   DAQmxErr(DAQmxStopTask(timeInterval))
   DAQmxErr(DAQmxClearTask(timeInterval))
   
   freq = mean(array)
   
   %Use timing for Voltage ramp
   
   
end