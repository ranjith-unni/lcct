function test_jacobians()
% TEST_JACOBIANS Unit tests for project_points2 Jacobian matrices
    fprintf('Running Jacobian tests...\n');
    
    if exist('project_points2', 'file') ~= 2
        addpath('../src');
        addpath('src');
    end

    n = 10;
    X = 10*randn(3,n);
    om = randn(3,1);
    T = [10*randn(2,1);40];
    f = 1000*rand(2,1);
    c = 1000*randn(2,1);
    k = 0.5*randn(5,1);
    alpha = 0.01*randn(1,1);

    [x,dxdom,dxdT,dxdf,dxdc,dxdk,dxdalpha] = project_points2(X,om,T,f,c,k,alpha);

    % Test on om
    dom = 1e-9 * norm(om)*randn(3,1);
    om2 = om + dom;
    [x2] = project_points2(X,om2,T,f,c,k,alpha);
    x_pred = x + reshape(dxdom * dom,2,n);
    check1 = norm(x2-x)/norm(x2 - x_pred);
    assert(check1 > 100, 'Jacobian wrt om failed');
    fprintf('  - Jacobian wrt om: PASSED (Ratio: %.2f)\n', check1);

    % Test on T
    dT = 1e-4 * norm(T)*randn(3,1);
    T2 = T + dT;
    [x2] = project_points2(X,om,T2,f,c,k,alpha);
    x_pred = x + reshape(dxdT * dT,2,n);
    check2 = norm(x2-x)/norm(x2 - x_pred);
    assert(check2 > 100, 'Jacobian wrt T failed');
    fprintf('  - Jacobian wrt T: PASSED (Ratio: %.2f)\n', check2);

    % Test on f
    df = 1e-3 * norm(f)*randn(2,1);
    f2 = f + df;
    [x2] = project_points2(X,om,T,f2,c,k,alpha);
    x_pred = x + reshape(dxdf * df,2,n);
    check3 = norm(x2-x)/norm(x2 - x_pred);
    assert(check3 > 100, 'Jacobian wrt f failed');
    fprintf('  - Jacobian wrt f: PASSED (Ratio: %.2f)\n', check3);

    % Test on c
    dc = 0.01 * norm(c)*randn(2,1);
    c2 = c + dc;
    [x2] = project_points2(X,om,T,f,c2,k,alpha);
    x_pred = x + reshape(dxdc * dc,2,n);
    check4 = norm(x2-x)/norm(x2 - x_pred);
    assert(check4 > 1e6, 'Jacobian wrt c failed'); % Linear, should be nearly Inf
    fprintf('  - Jacobian wrt c: PASSED (Ratio: %.2f)\n', check4);

    % Test on k
    dk = 1e-3 * norm(k)*randn(5,1);
    k2 = k + dk;
    [x2] = project_points2(X,om,T,f,c,k2,alpha);
    x_pred = x + reshape(dxdk * dk,2,n);
    check5 = norm(x2-x)/norm(x2 - x_pred);
    assert(check5 > 100, 'Jacobian wrt k failed');
    fprintf('  - Jacobian wrt k: PASSED (Ratio: %.2f)\n', check5);

    % Test on alpha
    dalpha = 1e-3 * abs(alpha)*randn(1,1);
    if dalpha == 0, dalpha = 1e-5; end
    alpha2 = alpha + dalpha;
    [x2] = project_points2(X,om,T,f,c,k,alpha2);
    x_pred = x + reshape(dxdalpha * dalpha,2,n);
    check6 = norm(x2-x)/norm(x2 - x_pred);
    assert(check6 > 1e6, 'Jacobian wrt alpha failed');
    fprintf('  - Jacobian wrt alpha: PASSED (Ratio: %.2f)\n', check6);

    fprintf('All Jacobian tests PASSED!\n');
end
