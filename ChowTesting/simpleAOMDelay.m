function simpleAOMDelay()

%     period = 10 * 10^-6;
%     laseron = 5 * 10^-6;
%     counttime = 1 * 10^-6;
%     dt = 100 * 10^-9;
%     startcount_i = 1.5 * 10^-6;
%     startcount_f = 8.5 * 10^-6;
%     outer_period = int32((startcount_f - startcount_i)/dt)

    scale = 10^-4 
    period = 10 * scale; %Note, shortest period is around 1 ms for slowTrig
    laseron = 5 * scale;
    counttime = 500 * 10^-9; %500 ns count time
    dt = 0.0001 * scale;
    startcount_i = (5 - 0.05) * scale;
    startcount_f = (5 + 0.05) * scale;
    outer_period = int32((startcount_f - startcount_i)/dt)

    parameters = {{'period', 'laseron', 'counttime', 'outer_period'}...
            {period, laseron, counttime, outer_period}};

%     Cyc10FunctionPool('ClearAll')
%     Cyc10FunctionPool('SetPeriod', period)
%     Cyc10FunctionPool('SetOuterPeriod', outer_period)    
%     Cyc10FunctionPool('SetState0', 0) % Laser off
%     Cyc10FunctionPool('SetEdge', 0, 1, 0, laseron,0) 
%     Cyc10FunctionPool('SetEdge', 1, 1, 2, startcount_i, dt)
%     Cyc10FunctionPool('SetEdge', 2, 1, 2, startcount_i + 50* 10^-9, dt)
%     Cyc10FunctionPool('SetEdge', 3, 1, 2, startcount_i + counttime, dt)
%     Cyc10FunctionPool('SetEdge', 4, 1, 2, startcount_i + counttime + 50*10^-9, dt)
%     Cyc10FunctionPool('SetEdge', 5, 1, 2, startcount_i + 3 * counttime, dt)
%     Cyc10FunctionPool('SetEdge', 6, 1, 2, startcount_i + 3 * counttime+ 50* 10^-9, dt)
%     Cyc10FunctionPool('SetEdge', 7, 1, 2, startcount_i + 3 * counttime + counttime, dt)
%     Cyc10FunctionPool('SetEdge', 8, 1, 2, startcount_i + 3 * counttime + counttime + 50*10^-9, dt)

    
    %% File settings
    droot = '\\nas.ls.berkeley.edu\111lab\Student-Redirect$\matthewnchow\My Documents\NVC\Data and Pictures\';
    ddir = [droot, '6-2_AOMDelay\']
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
    Vx = 0.405 + 0.09426;
    Vy = 1.85 + 0.028;
    % passes = idivide(int32(1) , counttime * 1000); %1 milisecond of integration time per point per run
    passes = 1; % Number of sweeps to be read at a time

    N = 2 * 2* outer_period * passes; % + 1, not times 2 if using Yao SetCounter 
    % [status, hCounter] = SetCounter(N, '/Dev1/PFI9');
    [status, slowTrig, hCounter] = DAQmxFunctionPool('resetDAQ_StartStopSeq', Vx, Vy, N, 'rising')
    DAQmxErr(status)


    dat = zeros(outer_period, 3);
    ts = (double(1:outer_period)*dt + startcount_i) * 10^6; %Print in us
    odds = (0:((outer_period * passes*2) - 1))*2 + 1; 
    evens = odds + 1;
    dat(:,1) = ts;

    collectionsperfile = 100; 
    runtime = double(outer_period)*passes*period

    for run_idx = 1:30
        dfilename = ['AOMDelay_','run', num2str(run_idx),'.csv'];
        dfile = fopen([ddir, dfilename],'w+'); 
        fprintf(dfile, '%s\r\n', ['Time(us), Counts per', num2str(counttime * passes * collectionsperfile)]);

        for i = 1:collectionsperfile % Approximately steps*collectionsperfile*passes*(pumptime+steps*dt) to take data,
                                      % integration shorter, duty~ c/(pumptime + steps)
            DAQmxErr(DAQmxStartTask(slowTrig))
            DAQmxErr(DAQmxWaitUntilTaskDone(slowTrig, 10))
            DAQmxFunctionPool('ReadCounter', slowTrig, 2, 10);
            DAQmxErr(DAQmxStopTask(slowTrig))
            DAQmxErr(DAQmxStartTask(hCounter))
            DAQmxErr(DAQmxWaitUntilTaskDone(hCounter, 1000))        
            arr = DAQmxFunctionPool('ReadCounter', hCounter, N, 1000);        
            DAQmxErr(DAQmxStopTask(hCounter))
            arr = (arr(evens) - arr(odds));
           arr = reshape(arr, 2, outer_period * passes);
           cts = reshape(arr(1,:), outer_period, passes); 
           ref = reshape(arr(2,:), outer_period, passes);
           dat(:,2) = dat(:,2) + sum(cts,2);
           dat(:,3) = dat(:,3) + sum(ref,2);
            i
        end
        fprintf(dfile, '%i,%d,%d\r\n', transpose(dat));
        fclose(dfile);
    %     if (mod(run_idx,100) == 1)
           run_idx 
    %     end
    end
    DAQmxStopTask(slowTrig);
    DAQmxClearTask(slowTrig);
    DAQmxStopTask(hCounter);
    DAQmxClearTask(hCounter);

end