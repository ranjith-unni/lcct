function [C] = matcat(A, B, dim)
% MATCAT Concatenates two matrices of possibly different sizes along dimension
%   [C] = MATCAT(A, B, DIM) concatenates A and B along dimension DIM,
%   padding with zeros if necessary to make sizes compatible.
%
%   Author: Ranjith Unnikrishnan
%   License: MIT (see LICENSE file)

    if nargin < 3, dim = 1; end
    
    sa = size(A);
    sb = size(B);
    
    if dim == 1
        % Vertical concatenation
        max_cols = max(sa(2), sb(2));
        A_ext = [A, zeros(sa(1), max_cols - sa(2))];
        B_ext = [B, zeros(sb(1), max_cols - sb(2))];
        C = [A_ext; B_ext];
    elseif dim == 2
        % Horizontal concatenation
        max_rows = max(sa(1), sb(1));
        A_ext = [A; zeros(max_rows - sa(1), sa(2))];
        B_ext = [B; zeros(max_rows - sb(1), sb(2))];
        C = [A_ext, B_ext];
    else
        error('MATCAT only supports concatenation along dimension 1 or 2.');
    end
end
