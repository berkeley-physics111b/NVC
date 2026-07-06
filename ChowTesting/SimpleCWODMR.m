%% Connect to instruments and data file
Cyc10FunctionPool('CWChannels', uint8(3))

SR620 = instrfind('Type', 'gpib', 'BoardIndex', 0, 'PrimaryAddress', 16, 'Tag', '');
if isempty(SR620)
    SR620 = gpib('NI', 0, 16);
else
    fclose(SR620);
    SR620 = SR620(1);
end
fopen(SR620);

SRS384 = instrfind('Type', 'gpib', 'BoardIndex', 0, 'PrimaryAddress', 27, 'Tag', '');
if isempty(SRS384)
    SRS384 = gpib('NI', 0, 27);
else
    fclose(SRS384);
    SRS384 = SRS384(1);
end
fopen(SRS384);

ddir = '\\nas.ls.berkeley.edu\111lab\Student-Redirect$\matthewnchow\My Documents\NVC\Data and Pictures\';
dfilename = '6-2_slowODMR.csv';
dfile = fopen([ddir, dfilename],'w+');

%% Communicate with instruments, sweep through desired freq range
freq_i = 2.84;
freq_f = 2.89;
N = 100;
M = 100;
delta_freq = (freq_f - freq_i)/N;

xs = linspace(freq_i + delta_freq, freq_f, N);
ys = zeros(N,1);

figure
plot(xs, ys)
linkdata on

fprintf(dfile, '%s\r\n', 'GHz,Cts/0.1s');
for j = 1:M
    for i = 1:N
        ghz = num2str(freq_i + delta_freq * i);
        str = ['FREQ ', ghz, 'e9'];
        fprintf(SRS384, str);
        dat = SR620_BinDump(1, SR620, 0);
        ys(i) = ys(i) + dat / M;
        fprintf(dfile, '%s', [ghz, ',']);
        fprintf(dfile, '%f\r\n', dat);
    end
    refreshdata
	j
end


%% Close and clean up
fclose(dfile);
fclose(SRS384);
% 
delete(SRS384)
delete(SR620)