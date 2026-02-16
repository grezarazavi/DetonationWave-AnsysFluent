%{
    ANSYS FLUENT RDE POST PROCESSING

The following MATLAB script takes static pressure data exported from a
periodic detonation wave simulated in Ansys Fluent, and creates a 
theta-t plot showing the wave behavior over time.

IMPORTANT! Data must be exported from cell nodes using a list seperated
by spaces. If you do not export each time step, the code will interpolate
and 'crush down' the data. A video tutorial will be posted this week for
more information on Ansys data processing. 

(i)     Theta-t Plot Creator
(ii)    Average Wave Speed
(iii)   VonNuemann Spike 

    -Grayson R. Razavi, 01/27/2026 
%}

%% (I) THETA-T PLOT GENERATOR

dataFolder= 'C:\Users\grayr\OneDrive\Desktop\     \RDE Sims\Domain'; 

filePattern= fullfile(dataFolder, 'Domain-*'); % .csv
fileList= dir(filePattern);

filenames= {fileList.name};
fileNum= regexp(filenames,'\d+','match');
fileNum= cellfun(@(x) str2double(x{1}), fileNum);
[~,sortIdx]= sort(fileNum);
fileList= fileList(sortIdx);

% !white space delimiters and 1 header line NO COMMAS!
firstFilePath= fullfile(dataFolder, fileList(1).name);
opts= detectImportOptions(firstFilePath,'FileType','text');
opts.DataLines= 2; % from line 2
opts.VariableNamingRule= 'preserve';

firstFileData= readmatrix(firstFilePath,opts);

% C2= x-coord, C5= pressure
x_coords= firstFileData(:, 2); 
numPoints= length(x_coords);
numFiles= length(fileList);

% rows= position
% cols= time
thetaTMatrix= zeros(numPoints, numFiles);

fprintf('Loading %d files...\n', numFiles);
for i = 1:numFiles
    currentPath= fullfile(dataFolder, fileList(i).name);
    data= readmatrix(currentPath, opts);
    
    x_raw= data(:, 2);
    p_raw= data(:, 5);
    
    % for horizontal banding
    [x_sorted, sort_idx]= sort(x_raw);
    p_sorted= p_raw(sort_idx);
    
    if length(p_sorted)== numPoints
        thetaTMatrix(:, i)= p_sorted;
        x_coords= x_sorted; 
    else
        % optional interpolation
        thetaTMatrix(:, i)= interp1(x_raw, p_raw, x_coords, 'linear', 'extrap');
    end
end

figure('Color','w');
imagesc(1:numFiles,x_coords,thetaTMatrix);
set(gca, 'YDir', 'normal'); 
colormap(jet);
h = colorbar;
ylabel(h, 'Static Pressure [Pa]');
xlabel('time step');
ylabel('\Theta');
title('Static Pressure as a Function of Axial Distance')

%% (II) AVERAGE WAVE SPEED (WIP)
% This section is under renovation and may not give accurate wave speeds.
% I encourage you to compare with the simulation directly.

% In the future this will be used in Section III for Chapman Jouget (Dcj)
% speeds on VN pressure diagram.

[~, maxIdx]= max(thetaTMatrix);
peakPositions= x_coords(maxIdx);
dt= 1e-7 * 10; 
speeds= diff(peakPositions) / dt;
avgSpeed= mean(speeds(speeds > 0)); 
fprintf('Average Wave Speed: %.2f m/s\n', avgSpeed);

%% (III) VONNUEMANN PRESSURE SPIKE

timeStep= 500;
pressureProfile= thetaTMatrix(:,timeStep);
figure();
plot(x_coords, pressureProfile,'k','LineWidth', 2);hold on;
xlabel('Axial Distance [m]');
ylabel('Static Pressure [Pa]');
title('VN Pressure Spike')
grid on;


% For comments or recomendations email razavigr@mail.uc.edu
