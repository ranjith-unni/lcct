function r = l2norm(x)
% L2NORM Compute Euclidean distance (norm) of rows or vector
%   R = L2NORM(X)
%   If X is a vector, returns its norm.
%   If X is a matrix, returns a column vector of row norms.
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    if min(size(x)) == 1
        r = norm(x);
    else
        r = sqrt(sum(x.^2, 2));
    end
end
