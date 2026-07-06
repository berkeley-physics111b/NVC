
%% Instrument Connection

% Find a serial port object.
rs232 = instrfind('Type', 'serial', 'Port', 'COM12', 'Tag', '');

% Create the serial port object if it does not exist
% otherwise use the object that was found.
if isempty(rs232)
    rs232 = serial('COM12');
else
    fclose(rs232);
    rs232 = rs232(1);
end

% Connect to instrument object
fopen(rs232);


%% Configure instrument object
set(rs232, 'BaudRate', 9600);
set(rs232, 'DataTerminalReady', 'off');
set(rs232, 'RequestToSend', 'off');
set(rs232, 'Timeout', 2.0);
set(rs232, 'DataBits', 8);
rs232.StopBits = 1;
% rs232.Terminator = 'CR'

CR = 13;
NL = 10;

% fwrite(rs232, uint32(25000000), 'uint32');
% data = uint16(2);
% de2bi(data)
% fwrite(rs232, CR);
% fwrite(rs232, NL);
% fwrite(rs232, uint16(data), 'uint16');
% fread(rs232, 1)

%Info type ID bytes
state0 = uint8(0);
period = uint8(1);
ed = uint8(2);
outer_period = uint8(3);
clr = uint8(5);

%Default values
period_a = int32(10);
state0_a = uint8(1); %0000_0001
ed_a0 = uint64(bitshift(25, 4)); %Start with the edge value, then shift over 4
ed_a0 = bitset(ed_a0, 1, 1); %Turn on this edge
% ed_a0 = bitrevorder(ed_a0)
de2bi(ed_a0);

flushinput(rs232)

% Clear edges
fwrite(rs232, clr);
fwrite(rs232, CR);
fwrite(rs232, NL);
fread(rs232, 1)

%% Set initial state
fwrite(rs232, state0);
fwrite(rs232, state0_a);
fwrite(rs232, CR);
fwrite(rs232, NL);
fread(rs232, 1)

%% Set period
fwrite(rs232, period);
fwrite(rs232, period_a, 'int32');
fwrite(rs232, CR);
fwrite(rs232, NL);
fread(rs232, 1)

%% Set outer period
fwrite(rs232, outer_period);
fwrite(rs232, int32(3), 'int32');
fwrite(rs232, CR);
fwrite(rs232, NL);
fread(rs232, 1)

%% Set first edge
fwrite(rs232, ed);
fwrite(rs232, uint8(0), 'uint8'); % Edge ID 
fwrite(rs232, int32(2), 'int32'); % x
fwrite(rs232, int32(1), 'int32'); % dx
fwrite(rs232, uint8(8), 'uint8'); % Channel 0, enabled on
fwrite(rs232, CR);
fwrite(rs232, NL);
fread(rs232, 1)

% for i = 1:15
%     %% Set edge
%     fwrite(rs232, ed);
%     fwrite(rs232, uint8(i)); % Edge ID 
%     fwrite(rs232, int32(62500000), 'int32'); % x = 20,000,000
%     fwrite(rs232, int32(0), 'int32'); % dx = 10,000,000
%     fwrite(rs232, uint8(i)); % Channel i, enabled on
%     fwrite(rs232, CR);
%     fwrite(rs232, NL);
% %     fread(rs232, 1)
% end
%     
%     
%         %% Set edge
%     fwrite(rs232, ed);
%     fwrite(rs232, uint8(2)); % Edge ID 
%     fwrite(rs232, int32(30000), 'int32'); % x = 20,000,000
%     fwrite(rs232, int32(0), 'int32'); % dx = 0
%     fwrite(rs232, uint8(10)); % Channel 2, enabled on
%     fwrite(rs232, CR);
%     fwrite(rs232, NL);
%     fread(rs232, 1)
%     
%             %% Set edge
%     fwrite(rs232, ed);
%     fwrite(rs232, uint8(3)); % Edge ID 
%     fwrite(rs232, int32(35000), 'int32'); % x = 20,000,000
%     fwrite(rs232, int32(0), 'int32'); % dx = 0
%     fwrite(rs232, uint8(10)); % Channel 2, enabled on
%     fwrite(rs232, CR);
%     fwrite(rs232, NL);
%     fread(rs232, 1)
%     
%                 %% Set edge
%     fwrite(rs232, ed);
%     fwrite(rs232, uint8(4)); % Edge ID 
%     fwrite(rs232, int32(40000 ), 'int32'); % x = 20,000,000
%     fwrite(rs232, int32(0), 'int32'); % dx = 0
%     fwrite(rs232, uint8(11)); % Channel 1, enabled on
%     fwrite(rs232, CR);
%     fwrite(rs232, NL);
%     fread(rs232, 1)
%    

% fwrite(rs232, period);
% fwrite(rs232, period_a);
% fwrite(rs232, CR);
% 
% fwrite(rs232, ed);
% fwrite(rs232, ed_a0);
% fwrite(rs232, edID_a0);
% fwrite(rs232, CR);

% flushinput(rs232);
% fread(rs232,16)

% Close and delete
fclose(rs232);
delete(rs232);