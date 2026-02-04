function q = rot2quat(R)
% ROT2QUAT Converts a 3x3 rotation matrix to equivalent quaternion
%   Q = ROT2QUAT(R) converts the rotation matrix R to a quaternion
%   Q = [qw qx qy qz]'.
%
%   The returned quaternion follows the convention where the matrix
%   operation R*p is equivalent to the quaternion rotation q*p*q'.
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    % Input validation
    if any(size(R) ~= [3 3]) || abs(det(R) - 1) > 1e-4
        warning('Input may not be a valid 3x3 rotation matrix (det(R) = %.4f).', det(R));
    end

    tr = trace(R);
    q = zeros(4,1);

    if (tr > 0)
        s = sqrt(tr + 1.0) * 2; % s = 4 * qw
        q(1) = 0.25 * s;
        q(2) = (R(3,2) - R(2,3)) / s;
        q(3) = (R(1,3) - R(3,1)) / s;
        q(4) = (R(2,1) - R(1,2)) / s;
    elseif ((R(1,1) > R(2,2)) && (R(1,1) > R(3,3)))
        s = sqrt(1.0 + R(1,1) - R(2,2) - R(3,3)) * 2; % s = 4 * qx
        q(1) = (R(3,2) - R(2,3)) / s;
        q(2) = 0.25 * s;
        q(3) = (R(1,2) + R(2,1)) / s;
        q(4) = (R(1,3) + R(3,1)) / s;
    elseif (R(2,2) > R(3,3))
        s = sqrt(1.0 + R(2,2) - R(1,1) - R(3,3)) * 2; % s = 4 * qy
        q(1) = (R(1,3) - R(3,1)) / s;
        q(2) = (R(1,2) + R(2,1)) / s;
        q(3) = 0.25 * s;
        q(4) = (R(2,3) + R(3,2)) / s;
    else
        s = sqrt(1.0 + R(3,3) - R(1,1) - R(2,2)) * 2; % s = 4 * qz
        q(1) = (R(2,1) - R(1,2)) / s;
        q(2) = (R(1,3) + R(3,1)) / s;
        q(3) = (R(2,3) + R(3,2)) / s;
        q(4) = 0.25 * s;
    end

    % Normalize to be sure
    q = q / norm(q);
end
