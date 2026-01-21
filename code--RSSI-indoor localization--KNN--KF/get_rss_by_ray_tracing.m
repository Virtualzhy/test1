function Power_all = get_rss_by_ray_tracing(room_x, room_y, room_z, source_x, source_y, source_z, grid_size, f)
% Ray tracing: input room size, source coordinates, set grid size and signal frequency, 
% and output the received signal strength at each grid point
% The input parameters are: room size x, y, z, signal source (antenna) coordinates (x, y, z),
% grid size (density of output data), unit (m), signal transmission frequency, unit (MHz)

    if nargin == 0   % Default setting without input parameters
        room_x = 20;
        room_y = 15;
        room_z = 4;
        source_x = 10;
        source_y = 7.5;
        source_z = 1;
        grid_size = 0.1;
        f = 2400;
    end

    room_x = 1000 * room_x;
    room_y = 1000 * room_y;
    room_z = 1000 * room_z;
    source_x = 1000 * source_x;
    source_y = 1000 * source_y;
    source_z = 1000 * source_z;
    grid_size = 1000 * grid_size;
    
    % Permittivity and conductivity, reference ray tracing related papers
    epsilon_c=10-1.2j;
    epsilon_w=6.1-1.2j;
    
    if room_x * room_y / grid_size^2 > 100000000
        disp('Tip: The program uses a large matrix to calculate the signal strength at all the points at the same time.Too many locations may result in insufficient memory and matlab may get stuck.');
        input('Continue to enter; exit:ctrl+c');
    end

    T = 1 / (f * 10^6);
    c = 3.0e8;
    lambda=c / (f * 10^6);

    % Get the position coordinates of all the grid points in the space, fix z, and a height of the signal source
    [X, Y] = meshgrid(grid_size:grid_size:(room_x-grid_size), grid_size:grid_size:(room_y-grid_size));
    L = [X(:), Y(:)];
    L = [L, zeros(size(X(:))) + source_z];
    
    %% Direct path
    %The phase change caused by the reflection is added to the calculation of the electric field E.
    %The phase described later is only due to the phase caused by the distance.
    d_direct = sqrt((L(:,1) - source_x).^2 + (L(:,2)-source_y).^2 + (L(:,3) - source_z).^2); % Euclidean distance of each grid point from the source
    t_direct_0 = d_direct./1000./c;  % time delay of direct path
    p_direct = mod(t_direct_0*2*pi/T,2*pi);% phase of direct path
    E_direct = (lambda./(4.*pi.*d_direct./1000));% E in here and below is not necessarily exactly the size of the field strength, but it is proportional to the field strength.
    E0=E_direct.* exp(1i.*(-p_direct));

    %%
    %The above calculated L is the coordinates of all grid points.Each act is a set of coordinates.
    %The following Li corresponds to the mirror point corresponding to all grid points.
    %Calculate the six groups of reflection paths separately.

    %%Front plane reflection path (before, after, up, down, up, down, up and down means: people stand in this box, face the y axis, then the six planes are called front, back, left, and right)
    Li=[L(:,1) , 2.*room_y-L(:,2) , L(:,3)]; %Calculate the mirror point
    d_reflect = sqrt((Li(:,1)-source_x).^2+(Li(:,2)-source_y).^2+(Li(:,3)-source_z).^2);%Reflected path length
    t_reflect_1 = d_reflect./1000./c;%time delay
    p_reflect = mod(t_reflect_1*2*pi/T,2*pi);%phase
    thet = abs(atan((Li(:,2)-source_y)./(Li(:,1)-source_x)));% Incident angle
    reflect_coefficient = (sin(thet)-sqrt(epsilon_w-(cos(thet)).^2))./(sin(thet)+sqrt(epsilon_w-(cos(thet)).^2));%The reflection coefficient is also a matrix.
    E_reflect = (lambda./(4.*pi.*d_reflect./1000)) .*  reflect_coefficient;
    E1=E_reflect .* exp(1i.*(-p_reflect)); % The phase of the delay is added in, together with the attenuation and phase changes caused by reflections.

    %% Rear plane reflection path
    Li=[L(:,1) , -L(:,2) , L(:,3)]; % Calculate the mirror point
    d_reflect = sqrt((Li(:,1)-source_x).^2+(Li(:,2)-source_y).^2+(Li(:,3)-source_z).^2);%Reflected path length
    t_reflect_2 = d_reflect./1000./c;%time delay
    p_reflect = mod(t_reflect_2*2*pi/T,2*pi);%phase
    thet = abs(atan((Li(:,2)-source_y)./(Li(:,1)-source_x)));% Incident angle
    reflect_coefficient = (sin(thet)-sqrt(epsilon_w-(cos(thet)).^2))./(sin(thet)+sqrt(epsilon_w-(cos(thet)).^2));
    E_reflect = (lambda./(4.*pi.*d_reflect./1000)) .*  reflect_coefficient;
    E2=E_reflect .* exp(1i.*(-p_reflect));%The phase of the delay is added in, together with the attenuation and phase changes caused by reflections.

    %% Left plane reflection path
    Li=[-L(:,1) , L(:,2) , L(:,3)]; %Calculate the mirror point
    d_reflect = sqrt((Li(:,1)-source_x).^2+(Li(:,2)-source_y).^2+(Li(:,3)-source_z).^2);%Reflected path length
    t_reflect_3 = d_reflect./1000./c;%time delay
    p_reflect = mod(t_reflect_3*2*pi/T,2*pi);%phase
    thet = abs(atan((Li(:,1)-source_x)./(Li(:,2)-source_y)));%Incident angle
    reflect_coefficient = (sin(thet)-sqrt(epsilon_w-(cos(thet)).^2))./(sin(thet)+sqrt(epsilon_w-(cos(thet)).^2));
    E_reflect = (lambda./(4.*pi.*d_reflect./1000)) .*  reflect_coefficient;
    E3=E_reflect .* exp(1i.*(-p_reflect));%The phase of the delay is added in, together with the attenuation and phase changes caused by reflections.

    %% Right plane reflection path
    Li=[2*room_x-L(:,1) , L(:,2) , L(:,3)]; %Calculate the mirror point
    d_reflect = sqrt((Li(:,1)-source_x).^2+(Li(:,2)-source_y).^2+(Li(:,3)-source_z).^2);%Reflected path length
    t_reflect_4 = d_reflect./1000./c;%time delay
    p_reflect = mod(t_reflect_4*2*pi/T,2*pi);%phase
    thet = abs(atan((Li(:,1)-source_x)./(Li(:,2)-source_y)));%Incident angle
    reflect_coefficient = (sin(thet)-sqrt(epsilon_w-(cos(thet)).^2))./(sin(thet)+sqrt(epsilon_w-(cos(thet)).^2));
    E_reflect = (lambda./(4.*pi.*d_reflect./1000)) .*  reflect_coefficient;
    E4=E_reflect .* exp(1i.*(-p_reflect));%The phase of the delay is added in, together with the attenuation and phase changes caused by reflections.

    %% Upper plane reflection path
    Li=[L(:,1) , L(:,2) , 2*room_z-L(:,3)]; %Calculate the mirror point
    d_reflect = sqrt((Li(:,1)-source_x).^2+(Li(:,2)-source_y).^2+(Li(:,3)-source_z).^2);%Reflected path length
    t_reflect_5 = d_reflect./1000./c;%time delay
    p_reflect = mod(t_reflect_5*2*pi/T,2*pi);%phase
    thet = abs(atan((Li(:,3)-source_z)./sqrt((Li(:,1)-source_x).^2+(Li(:,2)-source_y).^2)));%Incident angle
    reflect_coefficient = (-sin(thet).*epsilon_c+sqrt(epsilon_c-(cos(thet)).^2))./(epsilon_c.*sin(thet)+sqrt(epsilon_c-(cos(thet)).^2));%现在的反射系数也是矩阵了
    E_reflect = (lambda./(4.*pi.*d_reflect./1000)) .*  reflect_coefficient;
    E5=E_reflect .* exp(1i.*(-p_reflect));%The phase of the delay is added in, together with the attenuation and phase changes caused by reflections.
    E5=E5  .*   cos(pi*sin(thet)/2)./(cos(thet)+0.00001)  .*  cos(thet); %The upper and lower planes of the electric field need to add this due to the pattern and vertical decomposition.
    %% Lower plane reflection path
    Li=[L(:,1) , L(:,2) , -L(:,3)]; %Calculate the mirror point
    d_reflect = sqrt((Li(:,1)-source_x).^2+(Li(:,2)-source_y).^2+(Li(:,3)-source_z).^2);%Reflected path length
    t_reflect_6 = d_reflect./1000./c;%time delay
    p_reflect = mod(t_reflect_6*2*pi/T,2*pi);%phase
    thet = abs(atan((Li(:,3)-source_z)./sqrt((Li(:,1)-source_x).^2+(Li(:,2)-source_y).^2)));%Incident angle
    reflect_coefficient = (-sin(thet).*epsilon_c+sqrt(epsilon_c-(cos(thet)).^2))./(epsilon_c.*sin(thet)+sqrt(epsilon_c-(cos(thet)).^2));
    E_reflect = (lambda./(4.*pi.*d_reflect./1000)) .*  reflect_coefficient;
    E6=E_reflect .* exp(1i.*(-p_reflect));%The phase of the delay is added in, together with the attenuation and phase changes caused by reflections.
    E6=E6  .*   cos(pi*sin(thet)/2)./(cos(thet)+0.00001)  .*  cos(thet); %The upper and lower planes of the electric field need to add this due to the pattern and vertical decomposition.

    E = E0 + E1 + E2 + E3 + E4 + E5 + E6; % All the electric field strengths here represent the multiples of loss with path and reflection.
    Power_all = 20 * log10(abs(E)) + 2 * 2.15;%Synthetic power. Actually an attenuation factor, incidentally plus two antenna gains, assuming 2.15dbi.
    
    Power_all = reshape(Power_all, room_y / grid_size - 1, room_x / grid_size - 1)';
end
