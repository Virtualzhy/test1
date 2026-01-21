function fingerprint = generate_radio_map(grid_size)
% Generate "RSS Simulation Environment Data Set"
% The returned fingerprint is a three-dimensional array that records the calculated RSS value.
% The first and second dimensions are the dimensions of the room, and the third dimension represents different APs.
    %% Environmental configuration
    if nargin == 0
        grid_size = 0.01;
    end
    room_x = 20; 
    room_y = 15;
    room_z = 4;
    f = 2400; %Signal frequency
    % The location of each AP
    APs = [
        1, 1
        10, 1
        19, 1
        1, 14
        10, 14
        19, 14
    ];
    %% calculate the fingerprint
    fingerprint = zeros(room_x / grid_size - 1, room_y / grid_size - 1, size(APs, 1));
    for i = 1 : size(APs, 1)
        source_x = APs(i, 1);
        source_y = APs(i, 2);
        source_z = 1; %The default source height is 1m
        rss = get_rss_by_ray_tracing(room_x, room_y, room_z, source_x, source_y, source_z, grid_size, f); %Call function get_rss_by_ray_tracing to calculate RSS
        fingerprint(:, :, i) = rss;
%         figure;
%         mesh(fingerprint(:, :, i));
    end
    save('radio_map_20_15', 'fingerprint');
end

