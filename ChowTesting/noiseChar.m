function noiseChar()

    %% Connect to instruments and data file
    LoadNIDAQmx

    Vx = 0.38;
    Vy = 2.3617;
    %Fix Galvos in base position
    DAQmxFunctionPool('WriteVoltage',PortMap('Galvo x'), Vx);
    DAQmxFunctionPool('WriteVoltage',PortMap('Galvo y'), Vy);

    SRS384 = instrfind('Type', 'serial', 'Port', 'COM13', 'Tag', '');
    if isempty(SRS384)
        SRS384 = serial('COM13');
    else
        fclose(SRS384);
        SRS384 = SRS384(1);
    end
    SRS384.BaudRate = 115200;
    fopen(SRS384);
    
    fprintf(SRS384, ['AMPR ',num2str(-10)]); %set power in dBm
    str = ['FREQ ', num2str(2.87), 'e9'];
    fprintf(SRS384, str);
    fclose(SRS384);
    
    Cyc10FunctionPool('CWChannels', 3) %Laser and MW on

    droot = '\\nas.ls.berkeley.edu\111lab\Student-Redirect$\matthewnchow\My Documents\NVC\Data and Pictures\';
    ddir = [droot, '6-3_noiseChar_MWOnRes-10dBm\'];
    if ~exist(ddir, 'dir')
      mkdir(ddir);
    end

    samps = 10000;
    param = 'Sampling Time';
    p_unit = 's';
    for prm_idx = 2:4
        dt = 10^(-1*(prm_idx));
        sampfreq = 1/dt; 
        [~, hPulse] = DigInfPulse(sampfreq, 0.5);
        [~, hCounter] = DAQmxFunctionPool('SetCounter', samps); 
        dfilename = [param, num2str(dt), 's.csv'];
        dfile = fopen([ddir, dfilename],'w+');
        fprintf(dfile, '%s\r\n', ['Counts per ', num2str(dt), 's']);
        DAQmxStartTask(hPulse);
        DAQmxStartTask(hCounter);
        arr = diff(DAQmxFunctionPool('ReadCounter', hCounter, samps, (samps + 1) * dt));
        DAQmxStopTask(hCounter);
        DAQmxStopTask(hPulse);
        DAQmxClearTask(hCounter);
        DAQmxClearTask(hPulse);
        fprintf(dfile, '%d\r\n', arr);
        fclose(dfile);
        figure(prm_idx)
        hist(arr)
        title(['Counts per ', num2str(dt), 's with MW 2.87GHz -10dBm, mean = ', ... 
            num2str(mean(arr)), ', var = ' num2str(var(arr))])
        xlabel('Counts')
        ylabel('Number of shots in bin')
    end
    'done'
end