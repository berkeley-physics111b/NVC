%% Run Parameters
MWpower = 0; %MW power(dBm);
MWfreq = 2.864; %(GHz) +1 branch, no applied field, 4 degen peaks;

AOMdelay = -0.15*10^-6;
MWdelay = 500 *10^-9;
% AOMdelay = 500 * 10^-9;
steps = 25; %Number of steps to take in MW on time
dt = 10 * 10^-9; %10 ns step size
counttime = 1000 * 10^-9; %Counters active for this long in seconds
pumptime = 100 * 10^-6; %pumping time
AOMrisefall = 1 * 10^-6; %pad after turning off laser
% trigwidth = 50 * 10^-9; %Reference trigger width in sec
slowTrigMinPer = 1 * 10^3;

passes = 1000; % Number of sweeps to be read at a time
collectionsperfile = 100; 

parameters = {{'MWpower', 'MWfreq', 'steps', 'dt', 'counttime', 'pumptime',...
            'AOMrisefall', 'AOMdelay','MWdelay', 'passes', 'collectionsperfile'},...
            {MWpower, MWfreq, steps, dt, counttime, pumptime,...
            AOMrisefall, AOMdelay, MWdelay, passes, collectionsperfile}};

% Connect to instruments and data file
%% Sig Generator setup
SRS384 = instrfind('Type', 'serial', 'Port', 'COM13', 'Tag', '');
if isempty(SRS384)
    SRS384 = serial('COM13');
else
    fclose(SRS384);
    SRS384 = SRS384(1);
end
SRS384.BaudRate = 115200;
fopen(SRS384);
fprintf(SRS384, ['AMPR ',num2str(-30)]); %set power low 
fprintf(SRS384, ['FREQ ', num2str(MWfreq), 'e9']);
% 
% status = Cyc10FunctionPool('RabiConfigC10', steps, dt, counttime, pumptime, AOMrisefall, AOMdelay, MWdelay)
% attemptsleft = 2;
% while (status ~=0 && attemptsleft > 0)
%     status = Cyc10FunctionPool('RabiConfigC10', steps, dt, counttime, pumptime, AOMrisefall, AOMdelay, MWdelay)
%     attemptsleft = attemptsleft - 1;    
% end

fprintf(SRS384, ['AMPR ',num2str(MWpower)]); %set power in dBm
fclose(SRS384);

%% File settings
droot = '\\nas.ls.berkeley.edu\111lab\Student-Redirect$\matthewnchow\My Documents\NVC\Data and Pictures\';
ddir = [droot, '6-6_SimpleRabi_150um_', num2str(MWpower), 'dBm\'];
% ddir = [droot, 'testing\'];
if ~exist(ddir, 'dir')
  mkdir(ddir);
end

%% Parameter file
pfile = [ddir, 'RunParameters.txt'];
pfile = fopen(pfile, 'w+');
for i = 1:length(parameters{1})
    fprintf(pfile, '%s\r\n', [parameters{1}{i}, '=', num2str(parameters{2}{i})]);
end
fclose(pfile);

%% DAQ setup
LoadNIDAQmx

N = 2 * 2 * steps * passes; % + 1, not times 2 if using Yao SetCounter 
% [status, hCounter] = SetCounter(N, '/Dev1/PFI9');
% [status, hCounter, slowTrig] = resetDAQ_Rabi(Vx, Vy, N)
[status, hCounter] = resetDAQ_Rabi_HWTrig(N);
DAQmxErr(status)

ts = int32((0:steps - 1) * dt * 10^9); %Print in ns 
odds = (0:((steps * passes * 2) - 1))*2 + 1; % * 2 for old version with 2 rising edges
evens = odds + 1;
dat(:,1) = ts;

% runtime = steps*collectionsperfile*passes*(pumptime+steps*dt)
runtime = (pumptime + 2 * AOMrisefall + steps * dt) * steps * passes * collectionsperfile %This is bit of an underestimate
for run_idx = 1:1000*60
    dat = zeros(steps, 3);
    dat(:,1) = ts;
    dfilename = ['Rabi_','run', num2str(run_idx),'.csv'];
    dfile = fopen([ddir, dfilename],'w+'); 
    fprintf(dfile, '%s\r\n', ['MW on time (s), Data Cts/',num2str(counttime), ', Ref cts']);
    
    %Check that counts are high enough (say 70kcps), if not, do tracking
    
    for i = 1:collectionsperfile % Approximately steps*collectionsperfile*passes*(pumptime+steps*dt) to take data,
                                  % integration shorter, duty~ c/(pumptime + steps)
%         DAQmxErr(DAQmxStartTask(slowTrig))
%         DAQmxErr(DAQmxWaitUntilTaskDone(slowTrig, 10))
%         DAQmxFunctionPool('ReadCounter', slowTrig, 2, 10);
%         DAQmxErr(DAQmxStopTask(slowTrig))
%         DAQmxErr(DAQmxStartTask(hCounter))
        DAQmxErr(DAQmxWaitUntilTaskDone(hCounter, 10 + runtime * 2))        
        arr = DAQmxFunctionPool('ReadCounter', hCounter, N, 10 + runtime * 2);        
%         DAQmxErr(DAQmxStopTask(hCounter))
        while (mean(arr) == 0)
%             [status, hCounter, slowTrig] = resetDAQ_Rabi(Vx, Vy, N)
%             DAQmxErr(DAQmxStartTask(slowTrig))
%             DAQmxErr(DAQmxWaitUntilTaskDone(slowTrig, 10))
%             DAQmxFunctionPool('ReadCounter', slowTrig, 2, 10);
%             DAQmxErr(DAQmxStopTask(slowTrig))
            [status, hCounter] = resetDAQ_Rabi_HWTrig(N);
            DAQmxErr(DAQmxStartTask(hCounter))
            arr = DAQmxFunctionPool('ReadCounter', hCounter, N, 10);        
            DAQmxErr(DAQmxStopTask(hCounter))
            mean(arr)
        end
        arr = (arr(evens) - arr(odds));
        arr = reshape(arr, 2, steps * passes);
        cts = reshape(arr(1,:), steps, passes); 
        ref = reshape(arr(2,:), steps, passes);
        dat(:,2) = dat(:,2) + sum(cts,2); %/(collectionsperfile * passes)
        dat(:,3) = dat(:,3) + sum(ref,2); %/(collectionsperfile * passes)
    end
	fprintf(dfile, '%d,%d,%d\r\n', transpose(dat));
    fclose(dfile);
%     if (mod(run_idx,100) == 1)
       run_idx 
%     end
end
% DAQmxStopTask(slowTrig);
% DAQmxClearTask(slowTrig);
DAQmxStopTask(hCounter);
DAQmxClearTask(hCounter);

function [status, task] = SetCounter(N, sampclk)
    DAQmx_Val_Volts= 10348; % measure volts
    DAQmx_Val_Rising = 10280; % Rising
    DAQmx_Val_Falling =10171; % Falling
    DAQmx_Val_FiniteSamps = 10178; % Finite Samples
    DAQmx_Val_CountUp = 10128; % Count Up
    DAQmx_Val_CountDown = 10124; % Count Down
    DAQmx_Val_GroupByChannel = 0; % Group per channel
    DAQmx_Val_ContSamps =10123; % Continuous Samples

    [ status, ~, task ] = DAQmxCreateTask([]);
    DAQmxErr(status);

    status = DAQmxCreateCICountEdgesChan(task,PortMap('Ctr in'),'',... %
        DAQmx_Val_Falling, 0, DAQmx_Val_CountUp);
    DAQmxErr(status);

    status = DAQmxCfgSampClkTiming(task,sampclk,1.0,... 
        DAQmx_Val_Falling,DAQmx_Val_FiniteSamps ,N);
    DAQmxErr(status);
end

function [status, hCounter] = resetDAQ_Rabi_HWTrig(N)
    global gScan gConfocal
    DAQmxResetDevice('Dev1')
    %Fix Galvos in base position
    DAQmxFunctionPool('WriteVoltage',PortMap('Galvo x'), gScan.FixVx + gConfocal.XOffSet);
    DAQmxFunctionPool('WriteVoltage',PortMap('Galvo y'), gScan.FixVy + gConfocal.YOffSet);
    DAQmxFunctionPool('WriteVoltage',PortMap('Obj_Piezo'), gScan.FixVz);    
    [status, hCounter] = SetHWTrigStartStopCounter(N, PortMap('StartStop'), PortMap('Ctr ArmStart'));
    DAQmxErr(status)
end


function [status, hCounter, slowTrig] = resetDAQ_Rabi(vx, vy, N)
    DAQmxResetDevice('Dev1')
    %Fix Galvos in base position
    DAQmxFunctionPool('WriteVoltage',PortMap('Galvo x'), vx);
    DAQmxFunctionPool('WriteVoltage',PortMap('Galvo y'), vy);
    
    [status, hCounter] = SetCounter(N, '/Dev1/PFI9');
    DAQmxErr(status)

    DAQmx_Val_Volts= 10348; % measure volts
    DAQmx_Val_Rising = 10280; % Rising
    DAQmx_Val_Falling =10171; % Falling
    DAQmx_Val_FiniteSamps = 10178; % Finite Samples
    DAQmx_Val_HWTimedSinglePoint = 12522; % Hardware Timed Single Point
    DAQmx_Val_CountUp = 10128; % Count Up
    DAQmx_Val_CountDown = 10124; % Count Down
    DAQmx_Val_GroupByChannel = 0; % Group per channel
    DAQmx_Val_ContSamps =10123; % Continuous Samples

    [ status, ~, slowTrig] = DAQmxCreateTask([]);
    DAQmxErr(status);

    status = DAQmxCreateCICountEdgesChan(slowTrig,'/Dev1/ctr1','',... %Doesn't actually matter what port
        DAQmx_Val_Falling, 0, DAQmx_Val_CountUp);
    DAQmxErr(status);

    status = DAQmxCfgSampClkTiming(slowTrig,'/Dev1/PFI7',1.0,... %'myDAQ1/PFI2';PortMap('Ctr Trig')
        DAQmx_Val_Falling, DAQmx_Val_FiniteSamps, 2); 
    DAQmxErr(status);

end

%% DAQmx junk
% DAQmx_Val_Volts= 10348; % measure volts
% DAQmx_Val_Rising = 10280; % Rising
% DAQmx_Val_FiniteSamps = 10178; % Finite Samples
% DAQmx_Val_HWTimedSinglePoint = 12522; % Hardware Timed Single Point
% DAQmx_Val_CountUp = 10128; % Count Up
% DAQmx_Val_CountDown = 10124; % Count Down
% DAQmx_Val_GroupByChannel = 0; % Group per channel
% DAQmx_Val_ContSamps =10123; % Continuous Samples
% % 
% [ status, ~, slowTrig] = DAQmxCreateTask([]);
% DAQmxErr(status);
% 
% status = DAQmxCreateCICountEdgesChan(slowTrig,'/Dev1/ctr1','',... %Doesn't actually matter what port
%     DAQmx_Val_Rising , 0, DAQmx_Val_CountUp);
% DAQmxErr(status);
% 
% status = DAQmxCfgSampClkTiming(slowTrig,'/Dev1/PFI7',1.0,... %'myDAQ1/PFI2';PortMap('Ctr Trig')
%     DAQmx_Val_Rising, DAQmx_Val_FiniteSamps, 2); 
% DAQmxErr(status);


% [status, ~, slowTrig] = DAQmxCreateTask([]);
% DAQmxErr(status);
% DAQmx_Val_ChanPerLine =0; % One Channel For Each Line
% DAQmx_Val_ChanForAllLines =1; % One Channel For All Lines
% DAQmx_Val_GroupByChannel = 0; % Group per channel
% DAQmx_Val_Rising = 10280;
% DAQmxErr(DAQmxCreateDIChan(slowTrig,'/Dev1/port2/line3','',DAQmx_Val_ChanPerLine));
% 
% DAQmx_Val_FiniteSamps = 10178;
% status = calllib('mynidaqmx', 'DAQmxCfgChangeDetectionTiming', slowTrig,...
%     '/Dev1/PFI3', '', DAQmx_Val_FiniteSamps, 1);
% DAQmxErr(status)

% [~, hCounter] = SetCounter(N, '/Dev1/PFI4');

% [~, got] = calllib('mynidaqmx','DAQmxGetDigEdgeArmStartTrigSrc',...
%     hCounter, '123456789012345678901234567890', 30)
% status = calllib('mynidaqmx','DAQmxSetDigEdgeArmStartTrigSrc',...
%     hCounter, 'PFI3');
% DAQmxErr(status)
% [status, got] = calllib('mynidaqmx','DAQmxGetDigEdgeArmStartTrigSrc',...
%     hCounter, '123456789012345678901234567890', 30)
% DAQmxErr(status)
% 


% status = DAQmxCfgDigEdgeStartTrig (hCounter, '/Dev1/PFI3', DAQmx_Val_Rising);
% DAQmxErr(status)

% DAQmx_Val_StartTrigger = 12491;
% status = DAQmxExportSignal(hCounter, DAQmx_Val_StartTrigger,'/Dev1/PFI3');
% DAQmxErr(status)

% result = calllib('mynidaqmx', 'DAQmxGetDigEdgeArmStartTrigTerm',...
%         hCounter, '1234567890')
% term = DAQmxGetArmStartTerm(hCounter);
% DAQmx_Val_Rising = 10280;
