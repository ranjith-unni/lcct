function test_stats()
% TEST_STATS Unit tests for statistical functions (TLS)
    fprintf('Running stats tests...\n');
    
    if exist('tls', 'file') ~= 2
        addpath('../src');
        addpath('src');
    end
    
    % Test 1: TLS Plane Fitting
    % Points on plane z = 5
    Z = [rand(10, 2), 5*ones(10, 1)];
    [theta, alpha, e] = tls(Z);
    
    % Normal should be [0; 0; 1] and alpha should be 5
    expected_theta = [0; 0; 1];
    expected_alpha = 5;
    
    % Handle orientation ambiguity
    if theta(3) < 0
        theta = -theta;
        alpha = -alpha;
    end
    
    assert(norm(theta - expected_theta) < 1e-4, 'TLS normal estimation failed');
    assert(abs(alpha - expected_alpha) < 1e-4, 'TLS alpha estimation failed');
    assert(e < 1e-10, 'TLS error estimation failed');
    fprintf('  - TLS plane fitting: PASSED\n');
    
    % Test 2: Robust TLS
    % Add outliers to same plane
    Z_robust = [Z; 10, 10, 20]; % Huge outlier
    [theta_r, alpha_r, ~] = tls_robust(Z_robust, 100, 0.01);
    
    if theta_r(3) < 0
        theta_r = -theta_r;
        alpha_r = -alpha_r;
    end
    
    assert(norm(theta_r - expected_theta) < 0.1, 'Robust TLS failed');
    fprintf('  - Robust TLS: PASSED\n');
    
    % Test 3: Tilted Plane
    % Plane x + y + z = 1 -> Normal [1;1;1]/sqrt(3), alpha = 1/sqrt(3)
    [xx, yy] = meshgrid(1:5, 1:5);
    zz = 1 - xx - yy;
    Z_tilt = [xx(:), yy(:), zz(:)];
    [theta_t, alpha_t, ~] = tls(Z_tilt);
    
    expected_theta_t = [1; 1; 1] / sqrt(3);
    expected_alpha_t = 1 / sqrt(3);
    
    if theta_t(1) < 0 || (abs(theta_t(1)) < 1e-10 && theta_t(2) < 0) % Canonical check
       % Just dot product check is easier
       if dot(theta_t, expected_theta_t) < 0
           theta_t = -theta_t;
           alpha_t = -alpha_t;
       end
    end
    
    assert(abs(dot(theta_t, expected_theta_t) - 1.0) < 1e-4, 'Tilted Plane Normal failed');
    assert(abs(alpha_t - expected_alpha_t) < 1e-4, 'Tilted Plane Alpha failed');
    fprintf('  - Tilted Plane TLS: PASSED\n');

    % Test 4: l2norm (formerly range)
    v = [3, 4];
    assert(abs(l2norm(v) - 5) < 1e-10, 'l2norm vector failed');
    M = [3, 4; 6, 8];
    n_M = l2norm(M);
    assert(norm(n_M - [5; 10]) < 1e-10, 'l2norm matrix failed');
    fprintf('  - l2norm: PASSED\n');

    fprintf('All stats tests PASSED!\n');
end
