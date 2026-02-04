function [Y, dYdom, dYdT] = rigid_motion(X, om, T)
% RIGID_MOTION Computes the rigid motion transformation Y = R*X + T
%   [Y] = RIGID_MOTION(X, OM, T)
%   [Y, DYDOM, DYDT] = RIGID_MOTION(X, OM, T)
%
%   INPUT:
%       X:  3D coordinates (3xN matrix)
%       OM: Rotation vector (3x1)
%       T:  Translation vector (3x1)
%
%   OUTPUT:
%       Y:     Transformed coordinates (3xN)
%       DYDOM: Jacobian wrt rotation vector (3Nx3)
%       DYDT:  Jacobian wrt translation (3Nx3)
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    if nargin < 3, T = zeros(3, 1); end
    if nargin < 2, om = zeros(3, 1); end
    if nargin < 1, error('Not enough input arguments.'); end

    [R, dRdom] = rodrigues(om);
    [~, n] = size(X);

    % Transformation
    Y = R * X + repmat(T, [1 n]);

    if nargout > 1
        dYdR = zeros(3 * n, 9);
        dYdT = zeros(3 * n, 3);

        % Block diagonal construction
        % We can optimize this but keeping it close to original for correctness
        idx1 = 1:3:3*n;
        idx2 = 2:3:3*n;
        idx3 = 3:3:3*n;
        
        dYdR(idx1, 1:3:9) = X';
        dYdR(idx2, 2:3:9) = X';
        dYdR(idx3, 3:3:9) = X';

        dYdT(idx1, 1) = 1;
        dYdT(idx2, 2) = 1;
        dYdT(idx3, 3) = 1;

        dYdom = dYdR * dRdom;
    end
end
