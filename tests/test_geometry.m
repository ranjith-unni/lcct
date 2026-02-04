function test_geometry()
% TEST_GEOMETRY Unit tests for geometry functions
    fprintf('Running geometry tests...\n');
    
    if exist('quat2rot', 'file') ~= 2
        addpath('../src');
        addpath('src');
    end
    
    % Test 1: Quaternion to Rotation and back
    q_orig = [0.7071; 0.7071; 0; 0]; % 90 deg rotation around X
    R = quat2rot(q_orig);
    q_rec = rot2quat(R);
    
    % Note: quaternions q and -q represent the same rotation
    if q_orig(1) * q_rec(1) < 0
        q_rec = -q_rec;
    end
    
    assert(norm(q_orig - q_rec) < 1e-4, 'Quaternion round-trip failed');
    fprintf('  - Quaternion conversion: PASSED\n');

    % Test 1b: Identity Quaternion
    q_id = [1; 0; 0; 0];
    R_id = quat2rot(q_id);
    assert(norm(R_id - eye(3)) < 1e-10, 'Identity quaternion failed');
    fprintf('  - Quaternion identity: PASSED\n');
    
    % Test 2: Rodrigues Vector to Matrix and back
    om_orig = [1.5708; 0; 0]; % 90 deg rotation around X
    R_rod = rodrigues(om_orig);
    om_rec = rodrigues(R_rod);
    
    assert(norm(om_orig - om_rec) < 1e-4, 'Rodrigues round-trip failed');
    fprintf('  - Rodrigues conversion: PASSED\n');
    
    % Test 2b: Rodrigues Small/Zero Angle
    om_small = [1e-10; 0; 0];
    R_small = rodrigues(om_small);
    assert(norm(R_small - eye(3)) < 1e-9, 'Small angle Rodrigues failed');
    fprintf('  - Rodrigues small angle: PASSED\n');

    % Test 2c: Rodrigues 180 degree singularity
    om_pi = [pi; 0; 0];
    R_pi = rodrigues(om_pi);
    om_pi_rec = rodrigues(R_pi);
    % Check alignment rather than exact vector match due to ambiguity
    assert(norm(cross(om_pi, om_pi_rec)) < 1e-4, 'Rodrigues 180 deg axis alignment failed');
    fprintf('  - Rodrigues 180 deg singularity: PASSED\n');
    
    % Test 3: Rigid Motion
    X = [1 0 0; 0 1 0; 0 0 1]';
    om = [0; 0; 1.5708]; % 90 deg around Z
    T = [1; 2; 3];
    Y = rigid_motion(X, om, T);
    
    Y_expected = [0 1 0; -1 0 0; 0 0 1]' + repmat(T, 1, 3);
    assert(norm(Y - Y_expected) < 1e-4, 'Rigid motion failed');
    fprintf('  - Rigid motion: PASSED\n');
    
    fprintf('All geometry tests PASSED!\n');
end
