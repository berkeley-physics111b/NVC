function CloseSerial(obj)
    if ~isempty(obj)
        fclose(obj)
    end
end