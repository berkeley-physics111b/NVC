
N = 20; 
Freq = 100;
Duty = 0.5;
TimeOut = 1;

[~, hPulse] = DigInfPulse(Freq,Duty);
[status, hCounter] = DAQmxFunctionPool('SetCounter', 20);

for i = 1:10
    status = DAQmxStartTask(hPulse);
    status = DAQmxStartTask(hCounter);

    DAQmxWaitUntilTaskDone(hCounter,TimeOut);
    [status, readArray]= DAQmxReadCounterU32(hCounter, N, 10, zeros(1,N), N, libpointer('int32Ptr',0) )

    DAQmxStopTask(hCounter);
    DAQmxStopTask(hPulse);
end
   
DAQmxClearTask(hPulse);
DAQmxClearTask(hCounter);