clc;
clear;
close all;

%% ==========================================
%  MEL7103 Assignment 3
%  Data-Driven Manpower Scheduling
%  ==========================================

%% Read GTFS files

trips = readtable("trips.txt");
stopTimes = readtable("stop_times.txt");
stops = readtable("stops.txt");
routes = readtable("routes.txt");
calendar = readtable("calendar.txt");

disp("All GTFS files loaded successfully.");

%% ==========================================
% Calculate start and end time for each trip
% ==========================================

tripIDs = unique(stopTimes.trip_id);

nTrips = length(tripIDs);

tripStart = NaN(nTrips,1);
tripEnd   = NaN(nTrips,1);

for i = 1:nTrips

    id = tripIDs{i};

    idx = strcmp(stopTimes.trip_id,id);

    times = stopTimes.departure_time(idx);

    % Convert HH:MM:SS into duration
    t = duration(times,'InputFormat','hh:mm:ss');

    tripStart(i) = seconds(min(t));
    tripEnd(i)   = seconds(max(t));

end

%% Trip duration

tripDuration = tripEnd - tripStart;

%% Create timetable table

tripData = table( ...
    tripIDs, ...
    tripStart, ...
    tripEnd, ...
    tripDuration, ...
    'VariableNames', ...
    {'trip_id','start_sec','end_sec','duration_sec'});

disp(tripData(1:20,:));

%% Convert seconds back to duration

tripData.start_time = seconds(tripData.start_sec);
tripData.end_time = seconds(tripData.end_sec);
tripData.duration = seconds(tripData.duration_sec);

tripData = tripData(:, ...
    {'trip_id','start_time','end_time','duration'});

disp(tripData(1:20,:));

%% ==========================================
% Find origin and destination
% ==========================================

originID = strings(nTrips,1);
destinationID = strings(nTrips,1);

for i = 1:nTrips

    id = tripIDs{i};

    idx = strcmp(stopTimes.trip_id,id);

    temp = stopTimes(idx,:);

    % Sort according to stop sequence
    temp = sortrows(temp,'stop_sequence');

    originID(i) = string(temp.stop_id(1));
    destinationID(i) = string(temp.stop_id(end));

end

%% ==========================================
% Stop ID → Stop Name
% ==========================================

stopID = string(stops.stop_id);
stopName = string(stops.stop_name);

originName = strings(nTrips,1);
destinationName = strings(nTrips,1);

for i = 1:nTrips

    idx1 = stopID == originID(i);
    idx2 = stopID == destinationID(i);

    if any(idx1)
        originName(i) = stopName(find(idx1,1));
    else
        originName(i) = "Unknown";
    end

    if any(idx2)
        destinationName(i) = stopName(find(idx2,1));
    else
        destinationName(i) = "Unknown";
    end

end

tripData.origin = originName;
tripData.destination = destinationName;

disp(tripData(1:20,:));

%% =========================================================
% TASK 2: DATA WRANGLING & TIMETABLE PARSING
% =========================================================

%% 1. Sort trips according to start time

tripData = sortrows(tripData,'start_time');


%% 2. Convert start and end time into datetime

baseDate = datetime(2026,9,20);

tripData.start_datetime = ...
    baseDate + tripData.start_time;

tripData.end_datetime = ...
    baseDate + tripData.end_time;


%% 3. Calculate trip duration

tripData.trip_duration = ...
    tripData.end_datetime - tripData.start_datetime;


%% 4. Remove invalid trips

valid = ~isnat(tripData.start_datetime) & ...
        ~isnat(tripData.end_datetime) & ...
        tripData.trip_duration > minutes(0);

tripData = tripData(valid,:);


%% 5. Identify sequential trips

n = height(tripData);

next_trip = strings(n,1);
idle_time = NaN(n,1);

for i = 1:n

    % Find trips which start after current trip ends
    possible = find( ...
        tripData.start_datetime >= ...
        tripData.end_datetime(i));

    % Remove current trip
    possible(possible == i) = [];

    if ~isempty(possible)

        % Earliest following trip
        j = possible(1);

        next_trip(i) = tripData.trip_id(j);

        % Time gap between two trips
        idle_time(i) = minutes( ...
            tripData.start_datetime(j) - ...
            tripData.end_datetime(i));

    end

end


tripData.next_trip = next_trip;
tripData.idle_time = idle_time;


%% 6. Identify overlapping trips

overlap_count = zeros(n,1);

for i = 1:n

    for j = 1:n

        if i ~= j

            if tripData.start_datetime(j) < ...
                    tripData.end_datetime(i) && ...
               tripData.end_datetime(j) > ...
                    tripData.start_datetime(i)

                overlap_count(i) = ...
                    overlap_count(i) + 1;

            end

        end

    end

end


tripData.overlap_count = overlap_count;


%% 7. Select 20 trips for scheduling model

tripData = sortrows(tripData,'start_datetime');

number_of_trips = min(20,height(tripData));

scheduleTrips = tripData(1:number_of_trips,:);


%% 8. Display selected trips

disp('==============================================');
disp('SELECTED TRIPS FOR SCHEDULING');
disp('==============================================');

disp(scheduleTrips(:, ...
    {'trip_id', ...
     'start_datetime', ...
     'end_datetime', ...
     'trip_duration', ...
     'origin', ...
     'destination', ...
     'next_trip', ...
     'idle_time', ...
     'overlap_count'}));


%% 9. Save Task 2 dataset

writetable(scheduleTrips,'scheduling_trips.csv');


%% TASK 3: MILP CREW SCHEDULING

N = height(scheduleTrips);     % Number of trips
C = N;                         % Maximum possible crews

% x(i,j) = 1 if crew j operates trip i
% z(j)   = 1 if crew j is used

nvar = N*C + C;

idx = @(i,j) (j-1)*N + i;
idz = @(j) N*C + j;

%% Objective function
% Minimize number of crews

f = zeros(nvar,1);

for j = 1:C
    f(idz(j)) = 1;
end

%% Every trip must be assigned exactly once

Aeq = zeros(N,nvar);
beq = ones(N,1);

for i = 1:N
    for j = 1:C
        Aeq(i,idx(i,j)) = 1;
    end
end

%% Inequality constraints

A = [];
b = [];

% 1. Overlapping trips cannot use same crew
for i = 1:N
    for k = i+1:N

        overlap = scheduleTrips.start_datetime(k) < ...
            scheduleTrips.end_datetime(i) && ...
            scheduleTrips.end_datetime(k) > ...
            scheduleTrips.start_datetime(i);

        if overlap
            for j = 1:C
                row = zeros(1,nvar);
                row(idx(i,j)) = 1;
                row(idx(k,j)) = 1;

                A = [A; row];
                b = [b; 1];
            end
        end
    end
end

% 2. Crew can be used only when z(j)=1
for i = 1:N
    for j = 1:C
        row = zeros(1,nvar);
        row(idx(i,j)) = 1;
        row(idz(j)) = -1;

        A = [A; row];
        b = [b; 0];
    end
end

%% Binary variables

intcon = 1:nvar;
lb = zeros(nvar,1);
ub = ones(nvar,1);

%% Solve MILP

[x,fval,exitflag] = intlinprog( ...
    f,intcon,A,b,Aeq,beq,lb,ub);

%% Results

X = round(x(1:N*C));
X = reshape(X,N,C);

Z = round(x(N*C+1:end));

fprintf('\nMinimum number of crews = %d\n',sum(Z));

disp('Crew-trip assignment matrix:');
disp(X);

%% =========================================================
% TASK 4: VISUALIZATION & ROSTER REPORTING
% =========================================================

%% 1. Number of crews

usedCrews = find(Z == 1);
numCrews = length(usedCrews);

fprintf('\n====================================\n');
fprintf('TASK 4 - ROSTER REPORT\n');
fprintf('====================================\n');

fprintf('Total crew members deployed = %d\n',numCrews);


%% 2. GANTT CHART

figure;

hold on;

for j = 1:numCrews

    crew = usedCrews(j);
    trips = find(X(:,crew) == 1);

    for k = 1:length(trips)

        i = trips(k);

        startT = scheduleTrips.start_datetime(i);
        endT   = scheduleTrips.end_datetime(i);

        plot([startT endT],[j j], ...
            'LineWidth',8);

        text(startT,j, ...
            char(scheduleTrips.trip_id(i)), ...
            'VerticalAlignment','bottom');

    end
end

yticks(1:numCrews);
yticklabels("Crew " + string(usedCrews));

xlabel('Time');
ylabel('Crew');
title('Gantt Chart - Crew Schedule');

grid on;
hold off;


%% 3. DUTY ROSTER

figure;
hold on;

for j = 1:numCrews

    crew = usedCrews(j);
    trips = find(X(:,crew) == 1);

    for k = 1:length(trips)

        i = trips(k);

        startT = scheduleTrips.start_datetime(i);
        endT   = scheduleTrips.end_datetime(i);

        plot([startT endT],[j j], ...
            'LineWidth',12);

    end
end

yticks(1:numCrews);
yticklabels("Crew " + string(usedCrews));

xlabel('Time');
ylabel('Crew');
title('Duty Roster: Driving Blocks and Rest Intervals');

grid on;
hold off;


%% 4. CREW UTILIZATION

utilization = zeros(numCrews,1);

for j = 1:numCrews

    crew = usedCrews(j);

    trips = find(X(:,crew) == 1);

    drivingTime = sum( ...
        hours(scheduleTrips.trip_duration(trips)));

    utilization(j) = drivingTime / 8 * 100;

end


%% 5. DISPLAY CREW UTILIZATION

fprintf('\nCrew Utilization:\n');

for j = 1:numCrews

    fprintf('Crew %d = %.2f %%\n', ...
        usedCrews(j),utilization(j));

end


%% 6. AVERAGE IDLE WAITING TIME

idleTimes = [];

for j = 1:numCrews

    crew = usedCrews(j);

    trips = find(X(:,crew) == 1);

    % Sort trips according to starting time
    trips = sort(trips);

    for k = 1:length(trips)-1

        i = trips(k);
        next = trips(k+1);

        idle = minutes( ...
            scheduleTrips.start_datetime(next) - ...
            scheduleTrips.end_datetime(i));

        if idle >= 0
            idleTimes(end+1) = idle;
        end

    end

end

if isempty(idleTimes)

    averageIdle = 0;

else

    averageIdle = mean(idleTimes);

end


%% 7. OPERATING COST
%
% Assumption:
% Cost per deployed crew = Rs.1000
%
% Change this value if your professor gives another cost.

costPerCrew = 1000;

totalOperatingCost = numCrews * costPerCrew;


%% 9. SAVE UTILIZATION REPORT

crewReport = table( ...
    usedCrews(:), ...
    utilization(:), ...
    'VariableNames', ...
    {'Crew','Utilization_percent'});

writetable(crewReport,'crew_utilization_report.csv');

disp('Crew utilization report saved.');
figure;

bar(usedCrews,utilization);

xlabel('Crew');
ylabel('Utilization (%)');
title('Crew Utilization Report');

grid on;

exportgraphics(gcf,'crew_utilization.png','Resolution',300);

%% 8. FINAL REPORT

fprintf('\n====================================\n');
fprintf('FINAL RESULTS\n');
fprintf('====================================\n');

fprintf('Total crew members deployed = %d\n', ...
    numCrews);

fprintf('Average idle waiting time   = %.2f minutes\n', ...
    averageIdle);

fprintf('Total operating cost        = Rs. %.2f\n', ...
    totalOperatingCost);

fprintf('====================================\n');