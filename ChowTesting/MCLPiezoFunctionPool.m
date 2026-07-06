function varargout = MCLPiezoFunctionPool(varargin)

global MCL

    switch varargin{1}
        case 'Lib'
            if not(libisloaded('Madlib'))
                loadlibrary('Madlib', 'Madlib.dll')
            end
            [varargout{1}] = 'Madlib';
        case 'Init'
            [varargout{1}] = calllib('Madlib', 'MCL_InitHandleOrGetExistion');
        case 'Close' 
            [varargout{1}] = calllib('Madlib', 'MCL_ReleaseHandle');
        case 'GetPos'
            [varargout{1}] = GetPos();
        case 'SetPos'
            [varargout{1}] = SetPos(z);
            
%         case 'CheckErrors'
%             CheckErrors()
%         case 'SVO_Set'
%             SVO_Set(varargin{2})
%         case 'Move_Rel'
%             Move_Rel(varargin{2})
%         case 'Move_Abs'
%             Move_Abs(varargin{2})
%         case 'Real_Position_Q'
%             Real_Pos_Q()
%         case 'Curr_Voltage_Q'
%             Curr_V_Q()
    
    end

    function pos = GetPos()
%         if strcomp(MCL.Control,'digital')
            handle = calllib('Madlib', 'MCL_InitHandleOrGetExistion');
            pos = calllib('Madlib', 'MCL_SingleReadZ', handle);
            calllib('Madlib', 'MCL_ReleaseHandle', handle);
%         else 
%             pos = MCL.pos;
%         end

    function stat = SetPos(z)
        handle = calllib('Madlib', 'MCL_InitHandleOrGetExistion');
        stat = calllib('Madlib', 'MCL_SingleWriteZ', double(z), handle);
        calllib('Madlib', 'MCL_ReleaseHandle', handle);    

        
    
% function const = GetConst(what)
%     switch what
%         case 'Zaxis'
%             const = 3;
%     end
