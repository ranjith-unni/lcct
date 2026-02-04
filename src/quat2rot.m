function R = quat2rot(q)
% QUAT2ROT Converts quaternion to equivalent rotation matrix
%   R = QUAT2ROT(Q) converts a quaternion Q = [qw qx qy qz]' to a 3x3 
%   rotation matrix R.
%
%   If point p = [px py pz]' is represented as a pure quaternion [0 p]',
%   the operation q*p*q' is equivalent to the matrix multiplication R*p.
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    % Input validation and normalization
    if length(q) ~= 4
        error('Input quaternion must be a 4-element vector.');
    end
    
    % Ensure column vector
    q = q(:);
    
    % Normalize quaternion
    q = q / norm(q);
    
    qw = q(1); qx = q(2); qy = q(3); qz = q(4);
    
    % Precompute squares
    sqw = qw^2;
    sqx = qx^2;
    sqy = qy^2;
    sqz = qz^2;

    R = zeros(3,3);
    
    % Diagonal elements
    R(1,1) = sqx - sqy - sqz + sqw;
    R(2,2) = -sqx + sqy - sqz + sqw;
    R(3,3) = -sqx - sqy + sqz + sqw;

    % Off-diagonal elements
    tmp1 = qx * qy;
    tmp2 = qz * qw;
    R(2,1) = 2.0 * (tmp1 + tmp2);
    R(1,2) = 2.0 * (tmp1 - tmp2);

    tmp1 = qx * qz;
    tmp2 = qy * qw;
    R(3,1) = 2.0 * (tmp1 - tmp2);
    R(1,3) = 2.0 * (tmp1 + tmp2);

    tmp1 = qy * qz;
    tmp2 = qx * qw;
    R(3,2) = 2.0 * (tmp1 + tmp2);
    R(2,3) = 2.0 * (tmp1 - tmp2);

end
