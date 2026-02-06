function view_wrl(filename)
% VIEW_WRL  Cross-platform WRL (VRML) viewer using X_ITE.
%   VIEW_WRL(FILENAME) generates a temporary HTML file and opens it in 
%   the system's default browser to visualize the 3D VRML model.

    if nargin < 1
        return;
    end

    if ~exist(filename, 'file')
        error('File not found: %s', filename);
    end

    [~, name, ext] = fileparts(filename);
    displayName = [name ext];
    
    % Use fixed temp filename in current dir
    tempHtml = fullfile(pwd, '_lcct_viewer_temp.html');

    % Read the WRL file content as bytes for robust base64 encoding
    fid = fopen(filename, 'rb');
    if fid == -1
        error('Could not open file: %s', filename);
    end
    wrl_bytes = fread(fid, Inf, 'uint8')';
    fclose(fid);

    % Detect version and extract data
    wrl_str = char(wrl_bytes); % Convert to char array for string operations
    is_v1 = ~isempty(strfind(wrl_str, '#VRML V1.0 ascii'));
    is_v2 = ~isempty(strfind(wrl_str, '#VRML V2.0 utf8'));
    
    % Data extraction regex (multi-line)
    % Note: both versions usually use 'point [ ... ]' and 'color [ ... ]' or 'diffuseColor [ ... ]'
    points = '';
    colors = '';
    
    p_tok = regexp(wrl_str, '(?s)point\s*\[(.*?)\]', 'tokens', 'once');
    if ~isempty(p_tok), points = p_tok{1}; end
    
    if is_v1
        c_tok = regexp(wrl_str, '(?s)diffuseColor\s*\[(.*?)\]', 'tokens', 'once');
    else
        c_tok = regexp(wrl_str, '(?s)color\s*\[(.*?)\]', 'tokens', 'once');
    end
    if ~isempty(c_tok), colors = c_tok{1}; end

    % If we found points, we normalize and rebuild as a clean, optimized V2.0 file
    if ~isempty(points)
        fprintf('Processing point cloud for optimal viewing...\n');
        try
            % 1. Convert points string to numeric matrix
            % sscanf is faster for large arrays
            pts_mat = sscanf(points, '%f %f %f,', [3, Inf])';
            if isempty(pts_mat)
                 pts_mat = str2num(points);
            end
            
            if ~isempty(pts_mat)
                fprintf('Normalizing %d points...\n', size(pts_mat, 1));
                
                % 2. Center at origin
                centroid = mean(pts_mat);
                pts_mat = pts_mat - centroid;
                
                % 3. Scale to standard range (max dimension = 5)
                max_ext = max(abs(pts_mat(:)));
                if max_ext > 0
                    pts_mat = pts_mat * (5.0 / max_ext);
                end
                
                % 4. Rotate to upright orientation
                % Most Lidar data: Z=Up, but X_ITE: Y=Up.
                % Mapping: X=Right, Y=Forward, Z=Up -> X=Right, Y=Up, Z=-Forward
                R = [1 0 0; 0 0 -1; 0 1 0];
                pts_mat = pts_mat * R;
                
                % 5. Convert back to string formatting
                points = sprintf('%.4f %.4f %.4f, ', pts_mat');
                
                % Rebuild as clean X3D (VRML encoding) for native PointProperties support
                nl = char(10);
                v2_out = ['#X3D V4.0 utf8', nl, ...
                          'PROFILE Full', nl, ...
                          'Shape {', nl, ...
                          '  appearance Appearance {', nl, ...
                          '    pointProperties PointProperties { pointSize 3 }', nl, ...
                          '  }', nl, ...
                          '  geometry PointSet {', nl, ...
                          '    coord Coordinate { point [ ', points, ' ] }', nl];
                
                if ~isempty(colors)
                    v2_out = [v2_out, '    color Color { color [ ', colors, ' ] }', nl];
                end
                
                v2_out = [v2_out, '  }', nl, '}', nl];
                wrl_bytes = uint8(v2_out);
            end
        catch err
            warning('Failed to normalize points: %s. Using original data.', err.message);
        end
    elseif is_v1
        fprintf('Detected VRML 1.0 but no point cloud found. Converting as plain V1->V2...\n');
        % Simple fallback for non-pointcloud V1.0 (though rare in this tool)
        wrl_bytes = uint8(strrep(wrl_str, '#VRML V1.0 ascii', '#VRML V2.0 utf8'));
    end

    % Create self-contained HTML with X_ITE viewer
    % We use a Blob URL to bypass CORS and Data URI limits
    html_template = [...
        '<!DOCTYPE html>\n',...
        '<html>\n',...
        '<head>\n',...
        '    <meta charset="utf-8"/>\n',...
        '    <title>LCCT 3D Viewer - %s</title>\n',...
        '    <script src="https://cdn.jsdelivr.net/npm/x_ite@latest/dist/x_ite.min.js"></script>\n',...
        '    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/x_ite@latest/dist/x_ite.css"/>\n',...
        '    <style>\n',...
        '        html, body { margin: 0; padding: 0; width: 100%%; height: 100%%; overflow: hidden; background: #000; }\n',...
        '        x3d-canvas { width: 100%%; height: 100%%; background: #000; }\n',...
        '        #info { position: absolute; top: 10px; left: 10px; color: #fff; font-family: sans-serif; pointer-events: none; z-index: 10; text-shadow: 1px 1px 2px #000; }\n',...
        '    </style>\n',...
        '</head>\n',...
        '<body>\n',...
        '    <div id="info">LCCT Viewer: %s</div>\n',...
        '    <x3d-canvas id="canvas" src=""></x3d-canvas>\n',...
        '    <script type="model/vrml" id="wrl-data-source">%s</script>\n', ...
        '    <script>\n', ...
        '        document.addEventListener("DOMContentLoaded", () => {\n', ...
        '            console.log("DOM Loaded. Preparing 3D data...");\n', ...
        '            try {\n', ...
        '                const data = document.getElementById("wrl-data-source").textContent;\n', ...
        '                const blob = new Blob([data], { type: "model/vrml" });\n', ...
        '                const url = URL.createObjectURL(blob);\n', ...
        '                const canvas = document.getElementById("canvas");\n', ...
        '                console.log("Setting Blob URL:", url);\n', ...
        '                canvas.setAttribute("src", url);\n', ...
        '            } catch (e) {\n', ...
        '                console.error("Failed to initialize 3D viewer:", e);\n', ...
        '            }\n', ...
        '        });\n', ...
        '    </script>\n', ...
        '</body>\n',...
        '</html>'];

    fid = fopen(tempHtml, 'wt');
    html_out = sprintf(html_template, displayName, displayName, char(wrl_bytes));
    fprintf(fid, '%s', html_out);
    fclose(fid);

    % Open in browser
    fprintf('Opening 3D Viewer in browser...\n');
    if exist('OCTAVE_VERSION', 'builtin')
        % Octave: try system open first (mac/linux/win)
        if ismac()
            system(['open "' tempHtml '"']);
        elseif isunix()
            system(['xdg-open "' tempHtml '" &']);
        elseif ispc()
            system(['start "" "' tempHtml '"']);
        else
            web(tempHtml);
        end
    else
        % MATLAB: use web command
        web(tempHtml, '-browser');
    end
end

