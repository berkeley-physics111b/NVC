function got = DAQmxGetArmStartTerm(taskHandle)

strData = '123456789012345678901234567890';
strDatasize = 30;

got = calllib('mynidaqmx','DAQmxGetArmStartTerm',...
    taskHandle, strData, strDatasize);