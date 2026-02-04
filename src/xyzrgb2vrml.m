function xyzrgb2vrml(filename, xyz, rgb)
% XYZRGB2VRML Export colorized point cloud to VRML format (.wrl)
%   XYZRGB2VRML(FILENAME, XYZ, RGB)
%
%   INPUT:
%       FILENAME: Output filename (e.g., 'result.wrl')
%       XYZ:      Nx3 matrix of 3D coordinates
%       RGB:      Nx3 matrix of color values (0-255)
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    fid = fopen(filename, 'wt');
    if fid == -1
        error('Could not open file for writing: %s', filename);
    end

    % Normalize RGB to [0, 1]
    if max(rgb(:)) > 1
        rgb = double(rgb) / 255;
    end

    fprintf(fid, '#VRML V2.0 utf8\n');
    fprintf(fid, 'Shape {\n');
    fprintf(fid, '  appearance Appearance {\n');
    fprintf(fid, '    material Material { }\n');
    fprintf(fid, '  }\n');
    fprintf(fid, '  geometry PointSet {\n');
    fprintf(fid, '    coord Coordinate {\n');
    fprintf(fid, '      point [\n');
    fprintf(fid, '        %.6f %.6f %.6f,\n', xyz');
    fprintf(fid, '      ]\n');
    fprintf(fid, '    }\n');
    fprintf(fid, '    color Color {\n');
    fprintf(fid, '      color [\n');
    fprintf(fid, '        %.4f %.4f %.4f,\n', rgb');
    fprintf(fid, '      ]\n');
    fprintf(fid, '    }\n');
    fprintf(fid, '  }\n');
    fprintf(fid, '}\n');
    
    fclose(fid);
end
