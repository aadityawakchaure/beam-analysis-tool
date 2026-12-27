function value = getInput(promptText, defaultValue)
% GETINPUT  Ask the user for a number. Pressing Enter returns the default.
    while true
        s = strtrim(input(sprintf('%s [%g]: ', promptText, defaultValue), 's'));
        if isempty(s)
            value = defaultValue;       % Enter pressed -> use default
            return
        end
        value = str2double(s);
        if ~isnan(value)
            return                      % valid number typed
        end
        disp('Please enter a number, or press Enter for the default.');
    end
end