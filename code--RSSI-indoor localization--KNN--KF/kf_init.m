function kf_params = kf_init(Px, Py, Vx, Vy)
%% In this paper, the state x is (coordinate x, coordinate y, velocity x, velocity y), and observation z is (coordinate x, coordinate y)

    kf_params.B = 0; %External input is 0
    kf_params.u = 0; %External input is 0
    kf_params.K = NaN; %Kalman gain does not need to be initialized.
    kf_params.z = NaN; %There is no need to initialize here, you need to enter the observation value z before using kf_update every time
    kf_params.P = zeros(4, 4); %Initial P is set to 0

    %% Initial state: The function externally provides the initial state. This example uses the observation value for initialization. Vx and Vy are initially 0.
    kf_params.x = [Px; Py; Vx; Vy];

    %% State Transition Matrix A
    kf_params.A = eye(4) + diag(ones(1, 2), 2); % This is related to the prediction mechanism of the linear system, where the linear system is the last moment plus the speed equal to the current moment, and the speed itself remains unchanged.

    %% Prediction noise covariance matrix Q: Assume that a Gaussian noise is superimposed on the prediction process and the covariance matrix is Q.
    %The size depends on the level of trust in the forecasting process. For example, assuming that the speed of the moving target on the y-axis may not be uniform, you can increase the final value of this diagonal matrix. Sometimes the trajectory you wish to come out is smoother and you can make this tone smaller.
    kf_params.Q = diag(ones(4, 1) * 0.001); 

    %% Observation matrix  H£ºz = H * x
    kf_params.H = eye(2, 4); % The state here is (coordinate x, coordinate y, velocity x, velocity y) and the observed value is (coordinate x, coordinate y)£¬so H = eye(2, 4)

    %% Observed noise covariance matrix R: Assuming there is a Gaussian noise in the observation process, the covariance matrix is R.
    kf_params.R = diag(ones(2, 1) * 2); %The size depends on the degree of trust in the observation process. For example, assuming that the x value of the coordinate in the observation is often accurate, the first value of the matrix R should be smaller.
end