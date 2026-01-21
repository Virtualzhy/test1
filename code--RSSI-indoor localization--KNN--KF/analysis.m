function [accuracy1,accuracy2] = analysis(fingerprint,offline_rss,offline_location,k)
%input:times of test
acc1 = 0;
acc2 = 0;

roomLength = 20;
roomWidth = 15;

for j = 1: k
%% Second step: Generate a movement track for a mobile AP and corresponding rssi
%The density of the previous default data set is 0.01m, so the minimum resolution of the entire simulation system is 0.01m, and the trace is always an integer multiple of 0.01.
t = 100;

[ trace, rss ] = get_online_data( fingerprint, 0.01, roomLength, roomWidth, t ); % Get track and corresponding RSS

%% Third step: use KNN to classify the position of the moving AP(wifi)
normal_predict = online_loc( offline_rss, offline_location, rss);

acc1 = acc1 + accuracy(normal_predict, trace);
trace1 = normal_predict/100;

%% Kalman filter to filter the position
kf_params_record = zeros(size(trace, 1), 4);
for i = 1 : t
    if i == 1
        kf_params = kf_init(normal_predict(i, 1), normal_predict(i, 2), 0, 0); % initialization
    else
        kf_params.z = normal_predict(i, 1:2)'; %Set the current observation position
        kf_params = kf_update(kf_params); % Kalman filter
    end
    kf_params_record(i, :) = kf_params.x';
end
kf_trace = kf_params_record(:, 1:2);

trace2 = kf_trace/100;

acc2 = acc2 + accuracy(kf_trace, trace);
end
accuracy1 = acc1/k;
accuracy2 = acc2/k;

%% Plot the result of the last experiment.
figure(1);
plot(trace(:,1)/100,trace(:,2)/100,'r-o',trace1(:,1),trace1(:,2),'b-*');
xlabel('x/m');
ylabel('y/m');
axis([0 20 0 15])
legend('Real trace','Estimated trace without KF')

figure(2);
plot(trace(:,1)/100,trace(:,2)/100,'r-o',trace2(:,1),trace2(:,2),'g-*');
xlabel('x/m');
ylabel('y/m');
axis([0 20 0 15])
legend('Real trace','Estimated trace with KF')
end
