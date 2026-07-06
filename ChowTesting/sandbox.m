% % Find a serial port object.
% MCLpiezo.fid = instrfind('Type', 'serial', 'Port', PortMap('PI_Piezo'), 'Tag', '');
% 
% % Create the serial port object if it does not exist
% % otherwise use the object that was found.
% if isempty(MCLpiezo.fid)
%     MCLpiezo.fid = serial(PortMap('PI_Piezo'),'BaudRate',115200,'DataBits',8);
% else
%     fclose(MCLpiezo.fid);
%     MCLpiezo.fid = MCLpiezo.fid(1);
% end

droot = '\\nas.ls.berkeley.edu\111lab\Student-Redirect$\matthewnchow\My Documents\NVC\Data and Pictures\';
ddir = [droot, 'testing_dir\'];

N = int32(160);
xs = zeros(N,1);

% prange = 20:50;
prange = [10, 20];%15, 20,25,30];
ys = zeros(N,length(prange));

for p = prange
    pp = p/10;
    for r = 1:4
        dfilename = ['Power-',num2str(p),'_',num2str(r),'.csv']; %'current.csv';
        d = importdata([ddir, dfilename]);
        imax = idivide(length(d.data(:,1)),N);
        runmin = 1;
        runmax = imax;
        lb = 0.5 * mean(d.data(runmin:runmax,2)); %- 10 * std(d.data(runmin:runmax,2))
        ub = 1.5 * mean(d.data(runmin:runmax,2)); %+ 10 * std(d.data(runmin:runmax,2))
        for j = 1:N
            xs(j) = d.data(j,1);
            for i = runmin:runmax
                if (d.data(j + (i-1)*N, 2) > lb && d.data(j + (i-1)*N, 2) < ub)
                    ys(j,pp) = ys(j,pp) + (d.data(j + (i-1)*N, 2)/double(imax));
                else 
                    ys(j,pp) = ys(j,pp) + (mean(d.data(runmin:runmax,2))/double(imax));
        %             d.data(j + (i-1)*N, 1)
        %             d.data(j + (i-1)*N, 2)
                end
            end
        end
        figure(p);
        plot(xs, ys(:,pp), '.')
        title(['Power = -', num2str(p), ' dBm'])
    end
end

figure(1);
plot(xs, ys(:,:), '.')

% figure(1)
% plot(d.data(runmin*(N-1)+1:runmax*N,1), d.data(runmin*(N-1)+1:runmax*N,2), '.')

% figure(2) 
% plot(xs, ys)


%% Fluction tests processing
% length(d.data)
% u = mean(d.data)
% u2 = u^0.5
% s = std(d.data)
% figure
% hist(d.data, 20)