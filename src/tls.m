function [theta, alpha, e] = tls(Z)
% TLS Computes Total Least Squares estimate of hyperplane parameters
%   [THETA, ALPHA, E] = TLS(Z) computes the parameters of a hyperplane
%   THETA' * p = ALPHA that best fits the points in Z (NxP matrix).
%
%   INPUT:
%       Z: Data matrix where each row is a point in P-dimensional space.
%
%   OUTPUT:
%       THETA: Normal vector of the hyperplane (Px1).
%       ALPHA: Distance from the origin to the hyperplane.
%       E:     Median absolute error.
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    [n, p] = size(Z);
    centroid = mean(Z, 1);
    
    % Center the data (using implicit expansion if available, otherwise repmat fallback for older versions)
    % Z_centered = Z - centroid; % Modern MATLAB/Octave expansion
    Z_centered = Z - repmat(centroid, n, 1);
    
    % SVD on the centered data covariance matrix
    [U, ~, ~] = svd(Z_centered' * Z_centered);
    
    % The normal is the eigenvector corresponding to the smallest eigenvalue
    theta = U(:, p);
    alpha = theta' * centroid';

    % Ensure orientation is consistent (alpha > 0)
    if alpha < 0
        theta = -theta;
        alpha = -alpha;
    end

    % Median absolute error for robust estimation support
    e = median(abs(Z * theta - alpha));
end
