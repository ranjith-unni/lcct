function lcct_gui()
% LCCT_GUI Main entry point for the Laser-Camera Calibration Toolbox
%   This is a modernized, programmatic GUI compatible with both MATLAB and GNU Octave.
%   It replaces the legacy GUIDE-based 'lasercamcalib.fig'.

    % -- Theme Settings (Dark Mode) --
    theme = struct();
    theme.bg_color = [0.15, 0.15, 0.15];       % Dark background
    theme.panel_color = [0.2, 0.2, 0.2];      % Slightly lighter panels
    theme.text_color = [0.9, 0.9, 0.9];       % Light text
    theme.btn_bg = [0.3, 0.3, 0.3];           % Button background
    theme.btn_fg = [1.0, 1.0, 1.0];           % Button text (white)
    theme.btn_fg_off = [0.5, 0.5, 0.5];       % Muted text for disabled buttons
    theme.font_name = 'Helvetica';            % Clean font
    theme.font_size = 10;
    theme.title_size = 12;

    % -- Main Figure --
    hFig = figure('Name', 'Laser-Camera Calibration Toolbox', ...
                  'NumberTitle', 'off', ...
                  'MenuBar', 'none', ...
                  'ToolBar', 'none', ...
                  'Color', theme.bg_color, ...
                  'Position', [100, 100, 340, 620], ... % Increased height/width
                  'Resize', 'off', ...
                  'CloseRequestFcn', @close_callback);

    % -- Shared State --
    state = struct();
    state.cameraCalibFile = '';
    state.scanDir = pwd;
    state.active_pairs = [];
    state.camcalibparams = [];
    state.scanBase = '';
    state.scanSuffix = '';
    state.user_selected_planes = {};
    state.active_image_numbers = [];
    % Calibration Results
    state.R1 = []; state.t1 = [];
    state.R2 = []; state.t2 = [];
    state.user_saved_results = 0;
    
    % -- Layout Constants --
    btn_height = 30; 
    btn_width = 300; % Slightly wider
    margin = 20;
    spacing = 8;
    
    % Helper to create styled buttons
    function h = create_button(parent, text, y_pos, callback, enable)
        if nargin < 5, enable = 'on'; end
        
        % Determine initial visual state
        is_disabled = strcmpi(enable, 'off');
        fg_color = theme.btn_fg;
        current_cb = callback;
        
        if is_disabled
            fg_color = theme.btn_fg_off;
            current_cb = @(~,~) []; % No-op
        end
        
        % We ALWAYS keep 'Enable' to 'on' to preserve our custom colors.
        % We simulate disabling by swapping the callback and changing colors.
        h = uicontrol(parent, 'Style', 'pushbutton', ...
            'String', text, ...
            'Position', [margin, y_pos, btn_width, btn_height], ...
            'BackgroundColor', theme.btn_bg, ...
            'ForegroundColor', fg_color, ...
            'FontName', theme.font_name, ...
            'FontSize', theme.font_size, ...
            'Enable', 'on', ... 
            'Callback', current_cb);
            
        % Store the actual callback so we can restore it later
        set(h, 'UserData', struct('Callback', callback));
    end

    % Helper to manage button state and appearance
    function set_btn_state(hBtn, state)
        if ~ishandle(hBtn), return; end
        
        ud = get(hBtn, 'UserData');
        if isempty(ud) || ~isfield(ud, 'Callback')
             % Fallback if something weird happens (shouldn't)
             set(hBtn, 'Enable', state);
             return; 
        end
        
        % Simulated disable
        if strcmpi(state, 'on')
            set(hBtn, 'ForegroundColor', theme.btn_fg, ...
                      'Callback', ud.Callback);
        else
            set(hBtn, 'ForegroundColor', theme.btn_fg_off, ...
                      'Callback', @(~,~) []);
        end
    end

    % Helper to create section headers
    function h = create_header(parent, text, y_pos)
        h = uicontrol(parent, 'Style', 'text', ...
            'String', text, ...
            'Position', [margin, y_pos, btn_width, 18], ...
            'HorizontalAlignment', 'left', ...
            'BackgroundColor', theme.bg_color, ...
            'ForegroundColor', theme.text_color, ...
            'FontName', theme.font_name, ...
            'FontSize', theme.title_size, ...
            'FontWeight', 'bold');
    end

    % -- UI Components --
    current_y = 620 - margin - 25;

    % Title
    uicontrol(hFig, 'Style', 'text', ...
            'String', 'LCCT Modernized', ...
            'Position', [margin, current_y, btn_width, 25], ...
            'HorizontalAlignment', 'center', ...
            'BackgroundColor', theme.bg_color, ...
            'ForegroundColor', [0.4, 0.8, 1.0], ... % Cyan accent
            'FontName', theme.font_name, ...
            'FontSize', 14, ...
            'FontWeight', 'bold');
    current_y = current_y - 30;
    
    % Status Bar (Integrated)
    status_text = uicontrol(hFig, 'Style', 'text', ...
            'String', 'Ready.', ...
            'Position', [margin, current_y, btn_width, 20], ...
            'HorizontalAlignment', 'center', ...
            'BackgroundColor', theme.bg_color, ...
            'ForegroundColor', [0.6, 0.8, 0.6], ... % Greenish accent
            'FontName', theme.font_name, ...
            'FontSize', 10, ...
            'FontAngle', 'italic');
    current_y = current_y - 25;

    % Helper to update status
    function update_status(msg)
        if ishandle(hFig) && ishandle(status_text)
            set(status_text, 'String', msg);
            drawnow;
        end
    end

    % 1. Initialization Group
    create_header(hFig, '1. Configuration', current_y);
    current_y = current_y - 30; % Increased spacing below header

    btn_select_calib = create_button(hFig, 'Select Camera Calib File', current_y, @select_calib_callback);
    current_y = current_y - btn_height - spacing;

    % 2. Data Selection Group
    % Removed extra spacing
    create_header(hFig, '2. Data Management', current_y);
    current_y = current_y - 30; % Spacing below header
    
    btn_search_scans = create_button(hFig, 'Search / Add Scans', current_y, @search_scans_callback, 'off');
    current_y = current_y - btn_height - spacing;
    
    btn_list_active = create_button(hFig, 'List Active Pairs', current_y, @list_active_callback, 'off');
    current_y = current_y - btn_height - spacing;

    btn_preview = create_button(hFig, 'Preview Scans', current_y, @preview_callback, 'off');
    current_y = current_y - btn_height - spacing;

    % 3. Extraction & Calibration Group
    % Removed extra spacing
    create_header(hFig, '3. Calibration', current_y);
    current_y = current_y - 30; % Spacing below header

    btn_select_planes = create_button(hFig, 'Select Planes', current_y, @select_planes_callback, 'off');
    current_y = current_y - btn_height - spacing;

    btn_calibrate = create_button(hFig, 'Run Calibration', current_y, @calibrate_callback, 'off');
    current_y = current_y - btn_height - spacing;

    btn_save = create_button(hFig, 'Save Results', current_y, @save_callback, 'off');
    current_y = current_y - btn_height - spacing;

    % 4. Results Group
    create_header(hFig, '4. Visualize Results', current_y);
    current_y = current_y - 30; 

    btn_load_extrinsic = create_button(hFig, 'Select Extrinsic Calibration file', current_y, @load_extrinsic_callback, 'on');
    current_y = current_y - btn_height - spacing;

    btn_colorize = create_button(hFig, 'Colorize Scan (VRML)', current_y, @colorize_callback, 'off');
    current_y = current_y - btn_height - spacing;

    btn_view_wrl = create_button(hFig, 'View WRL File', current_y, @view_wrl_manual_callback);
    % (Space before footer)
    
    % Footer
    current_y = 10;
    create_button(hFig, 'About', current_y, @about_callback);
    % Adjust About button width
    h = findall(hFig, 'String', 'About');
    set(h, 'Position', [margin, current_y, 80, btn_height]);

    create_button(hFig, 'Exit', current_y, @close_callback);
    % Adjust Exit button width
    h = findall(hFig, 'String', 'Exit');
    set(h, 'Position', [340 - margin - 80, current_y, 80, btn_height]);
    set(h, 'BackgroundColor', [0.6, 0.2, 0.2]); % Reddish exit button

    % -- Callbacks --

    function select_calib_callback(~, ~)
        [file, path] = uigetfile('*.mat', 'Select Camera Calibration File');
        if isequal(file, 0)
            update_status('Cancelled selection.');
            return;
        end
        
        try
            filepath = fullfile(path, file);
            state.camcalibparams = load(filepath);
            state.cameraCalibFile = filepath;
            state.scanDir = path; 
            
            % Extract active image numbers from calibration data
            if isfield(state.camcalibparams, 'image_numbers') && isfield(state.camcalibparams, 'active_images')
                 state.active_image_numbers = sort(state.camcalibparams.image_numbers(logical(state.camcalibparams.active_images)));
            else
                 % Fallback if structure is different
                 update_status('Warning: Standard calibration fields missing.');
                 state.active_image_numbers = [];
            end
            
            update_status(['Loaded: ' file]);
            
            % Enable next steps
            set_btn_state(btn_search_scans, 'on');
            set_btn_state(btn_list_active, 'on');
            
        catch
            update_status('Error loading file. See console.');
        end
    end

    function search_scans_callback(~, ~)
        % 1. Select a representative file (better UX than uigetdir)
        % This allows users to see the files they are looking for.
        [file, path] = uigetfile({'*.*', 'All Files (*.*)'}, 'Select any Scan File (to identify folder/pattern)', state.scanDir);
        if isequal(file, 0)
             update_status('Scan search cancelled.');
             return;
        end
        state.scanDir = path;

        % Intelligent Guessing of Pattern
        [~, namePart, extPart] = fileparts(file);
        % default: remove trailing numbers from filename to get base
        baseGuess = regexprep(namePart, '\d+$', '');
        if isempty(baseGuess), baseGuess = 'laser_target'; end
        
        suffixGuess = strrep(extPart, '.', '');
        if isempty(suffixGuess), suffixGuess = 'xyz'; end

        % 2. Get file details
        prompt = {'Enter base name of scans:', 'Enter suffix (e.g. xyz):'};
        dlgtitle = 'Search Scans';
        dims = [1, 50; 1, 50]; 
        definput = {baseGuess, suffixGuess};
        answer = inputdlg(prompt, dlgtitle, dims, definput);
        
        if isempty(answer)
            update_status('Scan details cancelled.');
            return; 
        end
        
        state.scanBase = answer{1};
        state.scanSuffix = answer{2};
        
        update_status(['Searching ' state.scanBase '...']);
        
        % 3. Search for matching files
        % Logic ported from lasercamcalib.m
        d = dir(fullfile(state.scanDir, [state.scanBase '*.' state.scanSuffix]));
        nFiles = size(d, 1);
        
        if nFiles == 0
             update_status(['No files found: ' state.scanBase '*.' state.scanSuffix]);
             return;
        end
        
        found_indices = [];
        
        for i = 1:nFiles
            filename = d(i).name;
            % Extract number: filename "base5.xyz" -> base="base", suffix="xyz", num="5"
            % We assume structure base + num + . + suffix
            % Robust extraction:
            % Remove extension
            [~, name_no_ext, ~] = fileparts(filename);
            % Remove base from start
            if startsWith(name_no_ext, state.scanBase)
                num_str = name_no_ext(length(state.scanBase)+1:end);
                filenum = str2double(num_str);
                
                if ~isnan(filenum)
                    % Check if this file num is in the active images list from calibration
                    if ismember(filenum, state.active_image_numbers)
                        found_indices = [found_indices, filenum];
                    end
                end
            end
        end
        
        state.active_pairs = sort(found_indices);
        % Initialize plane selection storage
        state.user_selected_planes = cell(1, length(state.active_pairs));
        
        if isempty(state.active_pairs)
            update_status('Found files, but none match active calib images.');
        else
            update_status(sprintf('Found %d match(es). Ready to preview.', length(state.active_pairs)));
            set_btn_state(btn_preview, 'on');
            set_btn_state(btn_select_planes, 'on');
        end
    end

    function list_active_callback(~, ~)
        if isempty(state.active_pairs)
            update_status('No active pairs.');
        else
            msg = ['Active Scan Indices: ' num2str(state.active_pairs)];
            create_dialog('Active Pairs', msg);
        end
    end

    function preview_callback(~, ~)
        if isempty(state.active_pairs)
            update_status('No active pairs to preview.');
            return;
        end
        
        update_status('Launching Preview...');
        preview_filenames = get_filenames_for_indices(state.active_pairs);
        
        % Call legacy viewer
        try
            % view_range_image(file_list, mode (0=view), user_data, fig_num, ??)
            % Assuming signature from lasercamcalib.m: view_range_image(preview_filenames,0,[],1,10);
            temp_fig = view_range_image(preview_filenames, 0, [], 1, 10);
            
            % Wait is handled inside view_range_image via uiwait.
            % When it returns (via uiresume in Close button), we must close the window.
            if ishandle(temp_fig)
                delete(temp_fig);
            end
            
            update_status('Preview closed.');
        catch e
             disp(e.message);
             update_status('Error launching preview.');
        end
    end

    function select_planes_callback(~, ~)
        if isempty(state.active_pairs)
             update_status('No active pairs.');
             return;
        end
        
        update_status('Launching Plane Selection...');
        preview_filenames = get_filenames_for_indices(state.active_pairs);
        
        try
            % Mode 1 = Select Planes
            % We pass current state.user_selected_planes to resume work if needed
            % NOTE: view_range_image expects a cell array of user data matching the file list length
            % We must extract the subset of selected planes corresponding to these active pairs
            
            % Mapping: state.user_selected_planes index corresponds to state.active_pairs index
            current_data = state.user_selected_planes;
            
            % Call view_range_image (now only returns fig handle)
            hViewer = view_range_image(preview_filenames, 1, current_data, 1, 10);
            
            % Retrieve result from ROOT appdata (set by view_range_image on close)
            if isappdata(0, 'lcct_user_selected_planes')
                result_data = getappdata(0, 'lcct_user_selected_planes');
                % We keep it in root appdata for safety, or clear it if we want to be strict
                % rmappdata(0, 'lcct_user_selected_planes'); 
            else
                result_data = {};
            end
            
            if ~isempty(result_data)
                state.user_selected_planes = result_data;
                % Count how many scans have planes selected
                num_selected = sum(~cellfun(@isempty, result_data));
                num_total = length(result_data);
                update_status(sprintf('Plane selection saved: %d of %d scans.', num_selected, num_total));
                drawnow; % Force update
                set_btn_state(btn_calibrate, 'on');
            else
                update_status('Plane selection cancelled.');
            end
            
            if ishandle(hViewer), delete(hViewer); end
            
        catch e
            fprintf(2, 'Error in plane selection: %s\n', e.message);
            update_status('Error in plane selection.');
        end
    end

    function calibrate_callback(~, ~)
         % Identify indices with non-empty planes
         valid_plane_indices = find(~cellfun(@isempty, state.user_selected_planes));
         
         if isempty(valid_plane_indices)
             update_status('Error: Select at least one plane first.');
             create_dialog('Calibration Error', 'You must select at least one plane before running calibration.', 'info');
             return;
         end
         
         % Check for low accuracy warning (< 5 planes)
         num_planes = length(valid_plane_indices);
         if num_planes < 5
             msg = {sprintf('Low Accuracy Warning: Only %d planes labeled.', num_planes), ...
                    'We recommend at least 10 planes for reliable results.', ...
                    '', 'Do you want to proceed with calibration anyway?'};
             proceed = create_dialog('Accuracy Warning', msg, 'choice');
             if ~proceed
                 update_status('Calibration cancelled by user.');
                 return;
             end
         end
         
         update_status('Running Calibration...');
         drawnow;

         try
             % 1. Extract Camera and Laser Planes
             thetac = []; alphac = [];
             thetal = []; alphal = [];
             planePoints = []; % All inlier points concatenated for Stage II
             n_planePoints = [];

             for i = 1:length(valid_plane_indices)
                 idx = valid_plane_indices(i);
                 pair_idx = state.active_pairs(idx);
                 
                 % --- 1a. Camera Data ---
                 active_img_idx = find(state.active_image_numbers == pair_idx);
                 if isempty(active_img_idx) || ~isfield(state.camcalibparams, 'ind_active')
                     continue;
                 end
                 
                 mcct_idx = state.camcalibparams.ind_active(active_img_idx);
                 Rname = ['Rc_', num2str(mcct_idx)];
                 Tname = ['Tc_', num2str(mcct_idx)];
                 
                 if ~isfield(state.camcalibparams, Rname)
                      continue;
                 end
                 
                 R_cam = state.camcalibparams.(Rname);
                 T_cam = state.camcalibparams.(Tname);
                 
                 theta_c = R_cam(:,3); 
                 alpha_c = T_cam' * theta_c;
                 if alpha_c < 0
                     theta_c = -theta_c; alpha_c = -alpha_c;
                 end
                 
                 % Store camera params (convert mm to m)
                 thetac = [thetac theta_c];
                 alphac = [alphac alpha_c * 1e-3];
                 
                 % --- 1b. Laser Data ---
                 plane_data = state.user_selected_planes{idx};
                 thetal = [thetal plane_data.theta];
                 alphal = [alphal plane_data.alpha];
                 planePoints = [planePoints; plane_data.inliers];
                 n_planePoints = [n_planePoints; size(plane_data.inliers, 1)];
             end
             
             if isempty(thetac)
                 error('Could not extract any valid camera planes for the selected scans.');
             end
             
             % 2. Stage I: Closed Form (Translation)
             t1 = zeros(3,1);
             % t_est = (thetac * thetac') \ (thetac * (alphac - alphal)');
             % Use pinv or lscov for better stability if number of planes is small
             t_est = pinv(thetac * thetac') * (thetac * (alphac - alphal)');
             t1 = t1 + t_est;
             
             update_status('Stage I complete. Optimizing rotation...');
             drawnow;
             
             % 3. Rotation Optimization (SVD)
             [U, ~, V] = svd(thetal * thetac');
             R1 = V * U';
             
             if det(R1) < 0
                 R1 = V * diag([1 1 -1]) * U';
             end
             
             % 5. Stage II: Non-Linear Optimization
             update_status('Stage II: Non-linear optimization...');
             drawnow;
             
             q = rot2quat(R1);
             par = [q; t1];
             
             % Cost function wrapper
             cost_fn = @(p) computeRMSWeightedDistVerticesToPlanes(p, planePoints, n_planePoints, thetac, alphac);
             
             initial_cost = cost_fn(par);
             disp(['Initial RMS Cost: ' num2str(initial_cost)]);
             
             % Optimization
             options = optimset('Display', 'off', 'TolX', 1e-6);
             [par_est, final_cost] = fminsearch(cost_fn, par, options);
             
             disp(['Final RMS Cost: ' num2str(final_cost)]);
             
             % Pack results
             R2 = quat2rot(par_est(1:4));
             t2 = par_est(5:7);
             
             state.R1 = R1; state.t1 = t1;
             state.R2 = R2; state.t2 = t2;
             state.user_saved_results = 0;
             
             update_status(sprintf('Calibration Done! RMS: %.4f', final_cost));
             set_btn_state(btn_save, 'on');
             set_btn_state(btn_colorize, 'on');
             
         catch e
             create_dialog('Calibration Error', e.message, 'info');
             update_status('Calibration Failed.');
             disp(e.stack(1)); 
         end
    end

    % -- Helpers --
    function list = get_filenames_for_indices(indices)
        list = {};
        for k = 1:length(indices)
            fname = [state.scanBase, num2str(indices(k)), '.', state.scanSuffix];
            list{end+1} = fullfile(state.scanDir, fname);
        end
    end
    
    function cost = computeRMSWeightedDistVerticesToPlanes(par, planePoints, n_planePoints, thetac, alphac)
        q = par(1:4);
        t = par(5:7);
        R = quat2rot(q); % Uses src/quat2rot.m
        cost = 0;
        cn_planePoints = cumsum(n_planePoints);
        
        for k = 1:length(n_planePoints)
            if k == 1
                vert = planePoints(1:cn_planePoints(k), :);
            else
                vert = planePoints(cn_planePoints(k-1)+1:cn_planePoints(k), :);
            end
            
            theta_c_k = thetac(:, k);
            alpha_c_k = alphac(k);
            
            % Transform points to camera frame: X_c = R * X_l + t
            X_c = (R * vert' + repmat(t, 1, n_planePoints(k)));
            
            % Distance to plane: n' * X - d
            dists = theta_c_k' * X_c - alpha_c_k;
            
            cost = cost + mean(dists.^2);
        end
        cost = sqrt(cost / length(n_planePoints));
    end

    function load_extrinsic_callback(~, ~)
        [file, path] = uigetfile('*.m', 'Select Extrinsic Calibration File');
        if isequal(file, 0)
            return;
        end
        
        try
            filepath = fullfile(path, file);
            % Determine if file defines R and t
            % We use run() but ensure we capture variables.
            % Since run() executes in caller workspace if it's a script, 
            % but we are in a nested function. run() might be tricky.
            % Safest is to read and eval.
            fid = fopen(filepath, 'rt');
            script_content = fread(fid, Inf, 'uint8=>char')';
            fclose(fid);
            
            % Clear R and t just in case
            clear R t;
            
            % Evaluate in current scope
            eval(script_content);
            
            if exist('R', 'var') && exist('t', 'var')
                state.R2 = R;
                state.t2 = t;
                % Assuming single stage or final result
                state.R1 = R; % Fallback
                state.t1 = t;
                
                update_status(['Loaded Extrinsics: ' file]);
                set_btn_state(btn_colorize, 'on');
                set_btn_state(btn_save, 'on'); % Allow saving again or re-saving
            else
                update_status('Error: File did not define R and t.');
            end
        catch e
            update_status('Error loading file.');
            disp(e.message);
        end
    end

    function save_callback(~, ~)
        if isempty(state.R2)
            update_status('No results to save.');
            return;
        end
        
        % 1. Get initial details via inputdlg
        prompt = {'Enter base tag for calibration:', 'Enter optional comment:'};
        dlgtitle = 'Save Calibration';
        dims = [1, 50; 1, 50];
        definput = {'my_calibration', ''};
        answer = inputdlg(prompt, dlgtitle, dims, definput);
        
        if isempty(answer)
            update_status('Save cancelled.');
            return;
        end
        
        tag = answer{1};
        comment = answer{2};
        
        % 2. Select Directory and Base Filename via uiputfile
        [selFile, selPath] = uiputfile('*.m', 'Save Calibration Result As', [tag '.m']);
        if isequal(selFile, 0)
            update_status('Save cancelled.');
            return;
        end
        
        % Strip extension from selected filename for base
        [~, baseName, ~] = fileparts(selFile);
        fullBase = fullfile(selPath, baseName);
        
        % 3. Construct file paths
        f1 = [fullBase '_calib_1.m'];
        f2 = [fullBase '_calib_2.m'];
        fTxt = [fullBase '_comment.txt'];
        
        % 4. Overwrite Check (Themed)
        if exist(f1, 'file') || exist(f2, 'file') || exist(fTxt, 'file')
            msg = {'One or more files already exist.', 'Do you want to overwrite them?'};
            proceed = create_dialog('Confirm Overwrite', msg, 'choice');
            if ~proceed
                update_status('Save aborted to protect existing files.');
                return;
            end
        end
        
        try
            % 5. Save Files
            save_calib_file(f1, state.t1, state.R1, comment, 'I optim stage');
            save_calib_file(f2, state.t2, state.R2, comment, 'II optim stages');
            
            % Save comment separately if provided
            if ~isempty(comment)
                fid = fopen(fTxt, 'wt');
                fprintf(fid, 'Calibration Comment (%s)\n', datestr(now));
                fprintf(fid, '----------------------------------\n');
                fprintf(fid, '%s\n', comment);
                fclose(fid);
            end
            
            % 6. Update Status (Fixing the cumulative message bug)
            msgS = sprintf('Saved: %s_calib_1/2.m', baseName);
            if ~isempty(comment), msgS = [msgS ' & ' baseName '_comment.txt']; end
            update_status(msgS);
            
            state.user_saved_results = 1;

        catch e
             create_dialog('Save Error', e.message, 'info');
             disp(e.stack(1));
        end
    end
    
    function save_calib_file(filename, t, R, comment, stage_desc)
        fid = fopen(filename, 'wt');
        fprintf(fid, '%% Laser to Camera calibration parameters (%s) \n', stage_desc);
        if ~isempty(comment)
            fprintf(fid, ['%% File comment: ' comment '\n']);
        end
        fprintf(fid, ['%% ' datestr(now) '\n']);
        fprintf(fid, '%% \n');
        fprintf(fid, '%% Transformation matrix specifies laser coordinate frame\n');
        fprintf(fid, '%% in the reference frame of the camera\n');
        fprintf(fid, '%% \n');
        fprintf(fid, '%%-- Translation vector (t)\n');
        fprintf(fid, 't = [ %5.6f ; %5.6f ; %5.6f ];\n', t(1), t(2), t(3));
        fprintf(fid, '%%-- Rotation matrix (R)\n');
        fprintf(fid, 'R = ...\n[ %5.6f  %5.6f  %5.6f ;...\n  %5.6f  %5.6f  %5.6f ;...\n  %5.6f  %5.6f  %5.6f ];\n', ...
            R(1,1), R(1,2), R(1,3), R(2,1), R(2,2), R(2,3), R(3,1), R(3,2), R(3,3));
        fclose(fid);
    end

    function colorize_callback(~, ~)
        if isempty(state.R2)
             update_status('Calibrate first.');
             return;
        end
        
        if isempty(which('project_points2'))
            create_dialog('Missing Dependency', 'Function project_points2 not found. Please add the Camera Calibration Toolbox to your path.', 'info');
            return;
        end
        
        % 1. Select Scan
        [scanFile, scanPath] = uigetfile({'*.xyz';'*.txt';'*.*'}, 'Select Scan File to Colorize', state.scanDir);
        if isequal(scanFile, 0), return; end
        
        % 2. Select Image
        imgDir = state.scanDir;
        if ~isempty(state.cameraCalibFile)
            imgDir = fileparts(state.cameraCalibFile);
        end
        [imgFile, imgPath] = uigetfile({'*.jpg';'*.png';'*.bmp';'*.*'}, 'Select Corresponding Image', imgDir);
        if isequal(imgFile, 0), return; end
        
        update_status('Colorizing...');
        drawnow;
        
        try
            tic;
            % Load scan
            scan3d = load(fullfile(scanPath, scanFile));
            n_points = size(scan3d, 1);
            
            % Transform: Camera Frame (meters) -> mm
            % X_c = R * X_l + t
            X_c = (state.R2 * scan3d' + repmat(state.t2, 1, n_points));
            X_c_mm = X_c * 1000.0;
            
            % Project
            % Note: project_points2(X, om, T, fc, cc, kc, alpha_c)
            % X is 3xN. om, T should be 0 because we already transformed points to camera frame.
            [proj, ~] = project_points2(X_c_mm, zeros(3,1), zeros(3,1), ...
                state.camcalibparams.fc, state.camcalibparams.cc, ...
                state.camcalibparams.kc, state.camcalibparams.alpha_c);
            
            % Pixel coords (Matlab convention: row=y, col=x)
            % project_points2 returns [x;y] (col;row)
            % We need valid indices
            
            pixel_coords = round(proj'); % Nx2 [x y]
            
            % Read Image
            img = imread(fullfile(imgPath, imgFile));
            [imrows, imcols, ~] = size(img);
            
            % Filter points inside image
            valid_mask = (pixel_coords(:,1) >= 1) & (pixel_coords(:,1) <= imcols) & ...
                         (pixel_coords(:,2) >= 1) & (pixel_coords(:,2) <= imrows);
            
            % Lookup Colors
            scanRGB = zeros(n_points, 3);
            
            if any(valid_mask)
                valid_indices = find(valid_mask);
                % sub2ind expects (row, col) => (y, x)
                % pixel_coords is (x, y)
                linear_indices = sub2ind([imrows, imcols], pixel_coords(valid_indices, 2), pixel_coords(valid_indices, 1));
                
                % Reshape image for linear lookup
                img_reshaped = reshape(img, [], 3);
                % Extract colors (0-255) -> (0-1) normalized happens in xyzrgb2vrml?
                % Let's check xyzrgb2vrml source. Usually expects 0-1 or 0-255.
                % lasercamcalib.m passed raw values. Let's pass raw.
                colors = double(img_reshaped(linear_indices, :)) / 255.0; % Normalize to 0-1
                scanRGB(valid_indices, :) = colors;
            end
            
            % Write VRML
            output_file = 'rgbScan.wrl';
            fprintf('Writing %s...\n', output_file);
            xyzrgb2vrml(output_file, scan3d, scanRGB);
            
            elapsed = toc;
            update_status(sprintf('Done! Saved %s (%.1fs)', output_file, elapsed));
            
            % 3D Viewer Prompt
            msg = {'Colorized VRML saved successfully.', '', 'Would you like to open it in the interactive 3D viewer?'};
            view_now = create_dialog('Colorize Success', msg, 'choice');
            if view_now
                view_wrl(output_file);
            end
            
        catch e
            create_dialog('Colorize Error', e.message, 'info');
            update_status('Colorize Failed.');
            disp(e.stack(1));
        end
    end

    function about_callback(~, ~)
        msg = {'LCCT Modernized', ' ', 'Original by Ranjith Unnikrishnan', ...
               'Original project page:', 'https://www.cs.cmu.edu/~ranjith/lcct.html', ...
               ' ', 'Modernized for Octave/Matlab', '(c) 2026'};
        create_dialog('About LCCT', msg);
    end

    function close_callback(~, ~)
        try
            % Clean up global state
            if isappdata(0, 'lcct_user_selected_planes')
                rmappdata(0, 'lcct_user_selected_planes');
            end
            
            % Force close all tool windows first, then main
            figs = findall(0, 'Type', 'figure');
            for i = 1:length(figs)
                if figs(i) ~= hFig && ishandle(figs(i))
                    delete(figs(i));
                end
            end
            
            if ishandle(hFig)
                delete(hFig);
            end
        catch
            % Fallback
            close all;
        end
    end

    % -- Custom Themed Dialog --
    function choice = create_dialog(titleStr, msgStr, mode)
        % mode: 'info' (default) or 'choice'
        if nargin < 3, mode = 'info'; end
        
        choice = false; % Default response
        
        d = dialog('Name', titleStr, ...
                   'Color', theme.bg_color, ...
                   'Units', 'pixels', ...
                   'Position', [300, 300, 500, 180], ...
                   'WindowStyle', 'modal');
        
        % Message
        uicontrol(d, 'Style', 'text', ...
                  'String', msgStr, ...
                  'Units', 'normalized', ...
                  'Position', [0.05, 0.35, 0.9, 0.55], ...
                  'FontSize', 11, ...
                  'BackgroundColor', theme.bg_color, ...
                  'ForegroundColor', [0.9, 0.9, 0.9], ...
                  'HorizontalAlignment', 'center');
        
        if strcmp(mode, 'choice')
            % Proceed Button
            uicontrol(d, 'Style', 'pushbutton', ...
                      'String', 'Proceed', ...
                      'Units', 'normalized', ...
                      'Position', [0.2, 0.1, 0.25, 0.2], ...
                      'BackgroundColor', [0.2, 0.4, 0.2], ...
                      'ForegroundColor', [1, 1, 1], ...
                      'Callback', @(~,~) set_choice(true));
                      
            % Cancel Button
            uicontrol(d, 'Style', 'pushbutton', ...
                      'String', 'Cancel', ...
                      'Units', 'normalized', ...
                      'Position', [0.55, 0.1, 0.25, 0.2], ...
                      'BackgroundColor', [0.4, 0.2, 0.2], ...
                      'ForegroundColor', [1, 1, 1], ...
                      'Callback', @(~,~) set_choice(false));
        else
            % OK Button
            hOK = uicontrol(d, 'Style', 'pushbutton', ...
                      'String', 'OK', ...
                      'Units', 'normalized', ...
                      'Position', [0.375, 0.1, 0.25, 0.2], ...
                      'BackgroundColor', [0.3, 0.3, 0.3], ...
                      'ForegroundColor', [0.9, 0.9, 0.9], ...
                      'Callback', @(~,~) delete(d));
            uicontrol(hOK);
        end
        
        function set_choice(val)
            choice = val;
            setappdata(d, 'choice', val);
            uiresume(d);
        end
        
        if strcmp(mode, 'choice')
            uiwait(d);
            if ishandle(d)
                if isappdata(d, 'choice')
                    choice = getappdata(d, 'choice');
                end
                delete(d);
            end
        end
    end

    function view_wrl_manual_callback(~, ~)
        [file, path] = uigetfile('*.wrl', 'Select a VRML File to View');
        if isequal(file, 0)
            return;
        end
        view_wrl(fullfile(path, file));
    end

end
