function dat = fastCWODMR(MWpower, freqcenter, freqdev, steps, dir, ploton)

    root = '\\nas.ls.berkeley.edu\111lab\Student-Redirect$\matthewnchow\My Documents\NVC\Data and Pictures\';
    
    switch nargin
        case 0
            MWpower = -20;
            freqcenter = 2.87;
            freqdev = 0.05;
            steps = int32((freqdev * 2) / 0.001);
            dir = [root, clock, '_fastCWODMR'];
            ploton = 1;
        case 1
            freqcenter = 2.87;
            freqdev = 0.05;
            steps = int32((freqdev * 2) / 0.001);
            dir = [root, clock, '_fastCWODMR'];
            ploton = 1;
        case 2
            freqdev = 0.05;
            steps = int32((freqdev * 2) / 0.001);
            dir = [root, clock, '_fastCWODMR'];
            ploton = 1;
        case 3
            steps = int32((freqdev * 2) / 0.001);
            dir = [root, clock, '_fastCWODMR'];
            ploton = 1;
        case 4
            dir = [root, clock, '_fastCWODMR'];
            ploton = 1;
        case 5
            ploton = 1;            
    end
    
    %% Run Parameters
    counttime = 100 * 10^-6; %Counters active for this long in seconds
    pumptime = 10 * 10^-6; %10 us pumping

    parameters = {{'MWpower', 'Center frequency', 'Frequency Deviation', 'steps', 'counttime', 'pumptime'},...
        {MWpower, freqcenter, freqdev, steps, counttime, pumptime}};

    %% Connect to instruments and data file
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
    fprintf(SRS384, ['AMPR ',num2str(-30)]); %set power low while FPGA setup
    fprintf(SRS384, ['FREQ ', num2str(freqcenter), 'e9']);

    status = Cyc10FunctionPool('CWESR', steps, counttime, pumptime)
    attemptsleft = 2;
    while (status ~=0 && attemptsleft > 0)
        status = Cyc10FunctionPool('CWESR', steps, counttime, pumptime)
        attemptsleft = attemptsleft - 1;    
    end

    fprintf(SRS384, ['AMPR ',num2str(MWpower)]); %set power in dBm
    fclose(SRS384);
    SetMod(SRS384, 'Sweep', 'External', freqdev, 1)

    DAQmxErr(DAQmxRampVoltage(PortMap('SG ext mod'), PortMap('myDAQ trig'), -1, 1))
    
    


end

function SetMod(sg, modtype, modsrc, sweepDev, sweepRate)
    fopen(sg);
    try
        switch modtype
            case 'IQ'
                fprintf(sg,'MODL 1');
                fprintf(sg,'TYPE 6');
                switch modsrc
                    case 'External'
                        fprintf(sg,'QFNC 5');
                        fprintf(sg,'COUP 1');
                    case 'Noise'
                        fprintf(sg,'QFNC 4');
                    otherwise
                        error('Modulation source is not supported by IQ.')
                end
            case 'Sweep'
                fprintf(sg,'TYPE 3');
                fprintf(sg,'MODL 1');

                switch modsrc
                    case 'External'
                        fprintf(sg,'SFNC 5');
                        fprintf(sg,'COUP 1');
                    case 'Sine'
                        fprintf(sg,'SFNC 0');
                        fprintf(sg,strcat('SRAT ',num2str(sweepRate)));
                    case 'Ramp'
                        fprintf(sg,'SFNC 1');
                        fprintf(sg,strcat('SRAT ',num2str(sweepRate)));
                    case 'Triangle'
                        fprintf(sg,'SFNC 2');
                        fprintf(sg,strcat('SRAT ',num2str(sweepRate)));
                    otherwise
                        error('Modulation source is not supported by Sweep.')
                end
                fprintf(sg,strcat('SDEV ',num2str(sweepDev)));
            otherwise
                fprintf(sg,'MODL 0');
        end
    catch ME
        fclose(sg);
        rethrow(ME);
    end
    fclose(sg);
end