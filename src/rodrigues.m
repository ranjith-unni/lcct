function [out, dout] = rodrigues(in)
% RODRIGUES Transform rotation matrix into rotation vector and viceversa
%   [OUT] = RODRIGUES(IN)
%   If IN is a 3x3 rotation matrix, then OUT is the corresponding 3x1 
%   rotation vector (axis-angle representation).
%   If IN is a 3x1 (or 1x3) rotation vector, then OUT is the 
%   corresponding 3x3 rotation matrix.
%
%   [OUT, DOUT] = RODRIGUES(IN) also returns the Jacobian DOUT.
%
%   Based on implementation by Pietro Perona and Jean-Yves Bouguet.
%   Refactored for modern MATLAB/Octave.

    [m, n] = size(in);
    bigeps = 10e+20 * eps;

    if ((m == 1) && (n == 3)) || ((m == 3) && (n == 1))
        % --- Rotation vector to Rotation matrix ---
        theta = norm(in);
        if theta < eps
            R = eye(3);
            dRdin = [0 0 0; 0 0 1; 0 -1 0; 0 0 -1; 0 0 0; 1 0 0; 0 1 0; -1 0 0; 0 0 0];
        else
            if n == length(in)
                in = in';
            end
            dm3din = [eye(3); in' / theta];
            omega = in / theta;
            dm2dm3 = [eye(3) / theta -in / theta^2; zeros(1, 3) 1];
            
            alpha = cos(theta);
            beta = sin(theta);
            gamma = 1 - cos(theta);
            
            omegav = [0 -omega(3) omega(2); omega(3) 0 -omega(1); -omega(2) omega(1) 0];
            A = omega * omega';
            
            dm1dm2 = zeros(21, 4);
            dm1dm2(1, 4) = -sin(theta);
            dm1dm2(2, 4) = cos(theta);
            dm1dm2(3, 4) = sin(theta);
            dm1dm2(4:12, 1:3) = [0 0 0 0 0 1 0 -1 0; 0 0 -1 0 0 0 1 0 0; 0 1 0 -1 0 0 0 0 0]';
            
            w1 = omega(1); w2 = omega(2); w3 = omega(3);
            dm1dm2(13:21, 1) = [2*w1; w2; w3; w2; 0; 0; w3; 0; 0];
            dm1dm2(13:21, 2) = [0; w1; 0; w1; 2*w2; w3; 0; w3; 0];
            dm1dm2(13:21, 3) = [0; 0; w1; 0; 0; w2; w1; w2; 2*w3];
            
            R = eye(3) * alpha + omegav * beta + A * gamma;
            
            dRdm1 = zeros(9, 21);
            dRdm1([1 5 9], 1) = ones(3, 1);
            dRdm1(:, 2) = omegav(:);
            dRdm1(:, 4:12) = beta * eye(9);
            dRdm1(:, 3) = A(:);
            dRdm1(:, 13:21) = gamma * eye(9);
            
            dRdin = dRdm1 * dm1dm2 * dm2dm3 * dm3din;
        end
        out = R;
        dout = dRdin;

    elseif (m == n) && (m == 3) && (norm(in' * in - eye(3)) < bigeps) && (abs(det(in) - 1) < bigeps)
        % --- Rotation matrix to Rotation vector ---
        R = in;
        [U, ~, V] = svd(R);
        R = U * V'; % Project to SO(3)
        
        tr = (trace(R) - 1) / 2;
        tr = max(min(tr, 1), -1); % Clamp for acos
        theta = real(acos(tr));
        
        if sin(theta) >= 1e-5
            dtrdR = [1 0 0 0 1 0 0 0 1] / 2;
            dthetadtr = -1 / sqrt(1 - tr^2);
            dthetadR = dthetadtr * dtrdR;
            
            vth = 1 / (2 * sin(theta));
            dvthdtheta = -vth * cos(theta) / sin(theta);
            dvar1dtheta = [dvthdtheta; 1];
            dvar1dR = dvar1dtheta * dthetadR;
            
            om1 = [R(3, 2) - R(2, 3), R(1, 3) - R(3, 1), R(2, 1) - R(1, 2)]';
            dom1dR = [0 0 0 0 0 1 0 -1 0; 0 0 -1 0 0 0 1 0 0; 0 1 0 -1 0 0 0 0 0];
            
            dvardR = [dom1dR; dvar1dR];
            om = vth * om1;
            domdvar = [vth * eye(3), om1, zeros(3, 1)];
            dthetadvar = [0 0 0 0 1];
            dvar2dvar = [domdvar; dthetadvar];
            
            out = om * theta;
            domegadvar2 = [theta * eye(3), om];
            dout = domegadvar2 * dvar2dvar * dvardR;
        else
            if tr > 0 % Case norm(om) = 0
                out = [0 0 0]';
                dout = [0 0 0 0 0 1/2 0 -1/2 0; 0 0 -1/2 0 0 0 1/2 0 0; 0 1/2 0 -1/2 0 0 0 0 0];
            else % Case norm(om) = pi
                out = theta * (sqrt((diag(R) + 1) / 2) .* [1; 2 * (R(1, 2:3) >= 0)' - 1]);
                if nargout > 1
                    dout = NaN * ones(3, 9);
                end
            end
        end
    else
        error('Input must be a 3x3 rotation matrix or a 3-element rotation vector.');
    end
end
