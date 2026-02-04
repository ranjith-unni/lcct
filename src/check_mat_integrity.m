function integrity = check_mat_integrity(matfilename)
% CHECK_MAT_INTEGRITY MAT-File Corruption Analysis Tool
%   checks whether a v5 MAT-File is corrupted.
%
% Usage:
%   check_mat_integrity('myfile.mat')
%   good = check_mat_integrity('myfile.mat')
%
% Return value:
%   0 = failure (bad v5 MAT-File)
%   1 = success (good v5 MAT-File)
%
% Based on MATCAT version 3 (2005) by Ranjith Unnikrishnan.

    integrity = 0;
    fprintf('MAT-File Integrity Check: %s\n', matfilename);

    f = fopen(matfilename, 'rb');
    if f < 3
        fprintf('Error: Cannot open file: %s\n', matfilename);
        return;
    end

    % Check header
    a = fread(f, 6, 'uchar');
    if ~all(a' == 'MATLAB')
        fprintf('Error: Not a valid v5 MAT-File (missing MATLAB header)\n');
        fclose(f);
        return;
    end

    % Skip to endian indicator
    fseek(f, 126, 'bof');
    a = fread(f, 1, 'uint16');

    % Set endianness
    if a == 19785 % 'MI'
        % Native
    elseif a == 18765 % 'IM'
        fclose(f);
        f = fopen(matfilename, 'rb', 'b');
        fseek(f, 126, 'bof');
        a = fread(f, 1, 'uint16');
        if a == 18765
            fclose(f);
            f = fopen(matfilename, 'rb', 'l');
        end
    else
        fprintf('Error: Invalid endian indicator\n');
        fclose(f);
        return;
    end

    % Read header text
    fseek(f, 0, 'bof');
    header_text = fread(f, 116, 'uchar');
    fprintf('Header: %s\n', char(header_text'));

    % Version check
    fseek(f, 124, 'bof');
    version = fread(f, 1, 'uint16');
    if version ~= 256
        fprintf('Warning: Unexpected MAT-File version: %d\n', version);
    end

    % Scan variables
    fseek(f, 128, 'bof');
    varnum = 0;
    integrity = 1;
    iscompressed = 0;

    while ~feof(f)
        tag = fread(f, 2, 'int32');
        if isempty(tag) || length(tag) < 2
            break;
        end

        varnum = varnum + 1;
        datatype = tag(1);
        bytes = tag(2);

        if datatype == 15
            iscompressed = 1;
        end

        if datatype < 1 || bytes < 0
            fprintf('Error: Corrupted tag at variable %d\n', varnum);
            integrity = 0;
            break;
        end

        % Skip data
        fseek(f, bytes, 'cof');
        
        % Align to 8 bytes if needed (v5 format)
        % (Simplified for this utility)
    end

    fclose(f);
    
    if integrity
        fprintf('Result: Integrity check PASSED (%d variables found)\n', varnum);
    else
        fprintf('Result: Integrity check FAILED\n');
    end
end
