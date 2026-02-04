function [theta, alpha, minError] = tls_robust(Z, ntrials, nsamples)
% TLS_ROBUST Find robust estimate of hyperplane parameters using RANSAC
%   [THETA, ALPHA, MINERROR] = TLS_ROBUST(Z, NTRIALS, NSAMPLES)
%
%   INPUT:
%       Z:        Data matrix (NxP)
%       NTRIALS:  Number of RANSAC iterations (default 500)
%       NSAMPLES: Number of samples per trial (default N/3)
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    n = size(Z, 1);
    p = size(Z, 2);

    if nargin < 2, ntrials = 500; end
    if nargin < 3, nsamples = max(floor(n/3), p); end

    mincost = Inf;
    theta_best = zeros(p, 1);
    alpha_best = 0;

    for i = 1:ntrials
        % Randomly sample indices
        idx = randperm(n, nsamples);
        
        % Fit hyperplane to sample
        [theta, alpha, cost] = tls(Z(idx, :));
        
        % Update best model
        if i == 1 || cost < mincost
            theta_best = theta;
            alpha_best = alpha;
            mincost = cost;
        end
    end

    theta = theta_best;
    alpha = alpha_best;
    minError = mincost;
end
