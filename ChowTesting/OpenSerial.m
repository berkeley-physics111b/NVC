function obj = OpenSerial(com)

    %% Generated with tmtool
    % Find a serial port object.
    obj = instrfind('Type', 'serial', 'Port', com, 'Tag', '');

    % Create the serial port object if it does not exist
    % otherwise use the object that was found.
    if isempty(obj)
        obj = serial('COM13');
    else
        fclose(obj);
        obj = obj(1);
    end

    % Connect to instrument object, obj1.
    fopen(obj);

end