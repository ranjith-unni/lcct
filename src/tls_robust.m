function [theta, alpha, minError, inliers] = tls_robust(Z, ntrials, threshold)
% TLS_ROBUST Find robust estimate of hyperplane parameters using RANSAC
%   [THETA, ALPHA, MINERROR, INLIERS] = TLS_ROBUST(Z, NTRIALS, THRESHOLD)
%
%   INPUT:
%       Z:         Data matrix (NxP)
%       NTRIALS:   Number of RANSAC iterations (default 100)
%       THRESHOLD: Inlier distance threshold (default 0.1)
%
%   OUTPUT:
%       THETA:    Normal vector of the hyperplane (Px1).
%       ALPHA:    Distance from the origin to the hyperplane.
%       MINERROR: Median absolute error of the best model.
%       INLIERS:  Logical indices of inlier points.
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    if nargin < 2, ntrials = 100; end
    if nargin < 3, threshold = 0.1; end

    n = size(Z, 1);
    p = size(Z, 2);
    
    if n < p
        theta = []; alpha = []; minError = []; inliers = [];
        return;
    end

    max_inliers = -1;
    theta_best = zeros(p, 1);
    alpha_best = 0;
    inliers_best = false(n, 1);

    % RANSAC
    for i = 1:ntrials
        % Randomly sample p points
        idx = randperm(n, p);
        
        % Fit hyperplane to sample
        [theta_trial, alpha_trial, ~] = tls(Z(idx, :));
        
        if isempty(theta_trial), continue; end
        
        % Calculate distances for all points
        distances = abs(Z * theta_trial - alpha_trial);
        
        % Identify inliers
        inliers_trial = (distances < threshold);
        num_inliers = sum(inliers_trial);
        
        if num_inliers > max_inliers
            max_inliers = num_inliers;
            theta_best = theta_trial;
            alpha_best = alpha_trial;
            inliers_best = inliers_trial;
        end
    end

    % Refine estimate using all inliers
    if max_inliers >= p
        [theta, alpha, minError] = tls(Z(inliers_best, :));
        inliers = inliers_best;
    else
        theta = theta_best;
        alpha = alpha_best;
        minError = Inf;
        inliers = inliers_best;
    end
end
