% Clears workspace and Command Window (TERMINAL).
clear; clc;

% We call a function that imports, combines, and cleans the California data.
% T is the table containing the elgibile outage episodes.
T = loadCaliforniaOutages();

%% Question 1: Count distinct county outage episodes by event type.
% GroupCount contains the number of eligible outages for EACH event type.
Frequency = groupsummary(T, 'EventType');
% Sort from the highest outage count to the lowest.
Frequency = sortrows(Frequency, 'GroupCount', 'descend');

% Display the ranked table in the Command Window.
disp('Q1: Number of California county outage episodes by event type');
disp(Frequency);

% Since the table is sorted, row 1 contains the most frequent event type.
% %s displays text, %d displays an integer, and \n starts a new line.
fprintf('Highest frequency: %s (%d episodes) \n\n', ...
    char(Frequency.EventType(1)), Frequency.GroupCount(1));

% Send the types, outage counts, title, and axis label to the
% plotting function to create a horizontal bar graph.
plotRanking(Frequency.EventType, Frequency.GroupCount, ...
    'California outage frequency (top 10 event types)', ...
    'Number of distinct county outage episodes');


%% Question 2: Which event type affects to most number of persons?

% Check that the customers count is valid, non-negative number.
% Exclude NaN, infinity, and negative values.
validImpact = ~isnan(T.max_customers) & ~isinf(T.max_customers) ...
    & T.max_customers >= 0;

% Group eligibile outages by event type.
% Calculate th mean and median peak customer count for each event type.
Impact = groupsummary(T(validImpact, :), 'EventType', ...
    {'mean', 'median'}, 'max_customers');
% Sort from the highest average peak customer count to the lowest.
Impact = sortrows(Impact, 'mean_max_customers', 'descend');

% Display the ranked table in the Command Window.
disp('Q2: Average peak customers affected per county outage episode');
disp(Impact);

% Row 1 contains the event type with the highest average peak impact.
% %.2f displays a decimal number rounded to two decimal places.
% GroupCount is the number of eligible outage episodes in that group.
fprintf('Highest average peak: %s (%.2f customers per episode; n = %d)\n', ...
    char(Impact.EventType(1)), Impact.mean_max_customers(1), ...
    Impact.GroupCount(1));

% Send the event types and average peak customer counts to the
% plotting funciton to create a horizontal bar graph.
plotRanking(Impact.EventType, Impact.mean_max_customers, ...
    'California customer impact (top 10 event types)', ...
    'Mean peak customers affected per county outage episode');

%% Question 3: Which event takes the longest to restore, regardless of the number of persons affected?

% Group eligible outages by event type.
% Calculate the mean and median restoration duration for each event type.
% The duration column is already measured in hours.
Summary = groupsummary(T, 'EventType', {'mean', 'median'}, 'duration');

% Sort from the longest mean restoration duration to the shortest.
Average = sortrows(Summary, 'mean_duration', 'descend');

% Display the ranked table in the Command Window.
disp('Mean restoration duration (hours) by event type');
disp(Average);

% Row 1 contains the event type with the longest mean restoration duration.
% GroupCount represents the number of eligible outages in that group.
fprintf('Longest mean: %s (%.2f hours; n = %d) \n\n', ...
    char(Average.EventType(1)), Average.mean_duration(1), ...
    Average.GroupCount(1));

% Generate a horizontal bar graph showing mean restoration durations.
plotRanking(Average.EventType, Average.mean_duration, ...
    'California mean restoration duration (top 10 event types)', ...
    'Mean outage duration (hours)');

% Sort from the longest median restoration duration to the shortest.
% The median represents the middle value and is less affected by
% unusually long or short outage durations.
Typical = sortrows(Summary, 'median_duration', 'descend');

% Display the ranked table in the Command Window.
disp('Median restoration duration (hours) by event type');
disp(Typical);

% Row 1 contains the event type with the longest median restoration duration.
fprintf('Longest median: %s (%.2f hours; n = %d) \n', ...
    char(Typical.EventType(1)), Typical.median_duration(1), ...
    Typical.GroupCount(1));

% Generate a horizontal bar graph showing the median restoration durations.
plotRanking(Typical.EventType, Typical.median_duration, ...
    'California median restoration duration (top 10 event types)', ...
    'Median outage duration (hours)');

%% Functions
% Function 1: Import, filter, and clean the outage data.
function T = loadCaliforniaOutages()

    % Find the directory containing this MATLAB script.
    folder = fileparts(mfilename('fullpath'));
    % Build the path to the folder containing the original CSV files.
    dataFolder = fullfile(folder, 'electrical_outages_data_sets_2014-2023');
    % If that folder does not exist, look in the script's own directory.
    if ~isfolder(dataFolder)
        dataFolder = folder;
    end
    
    % Repeat the import process for each year from 2014 to 2023.
    for year = 2014:2023
        % Replace %d with the current year to build the correct filename.
        filename = sprintf('eaglei_outages_with_events_%d.csv', year);
        file = fullfile(dataFolder, filename);
        % Stop the program if a required CSV file cannot be found.
        if ~isfile(file)
            error('Missing dataset: %s. Check your dataset folder.', file);
        end

        % Detect the CSV's import settings and preserve the original column names.
        opts = detectImportOptions(file, 'VariableNamingRule','preserve');
        % Select only the columns needed for the project's analysis.
        opts.SelectedVariableNames = {'state', 'Event Type', 'fips', 'start_time', 'duration', 'max_customers'};
        % Import these columns as text (strings).
        opts = setvartype(opts, {'state', 'Event Type', 'start_time'}, 'string');
        % Import these columns as numerical values (doubles).
        opts = setvartype(opts, {'fips', 'duration', 'max_customers'}, 'double');
        % Load the selected data for one year into a temporary table.
        batch = readtable(file, opts);

        % Keep only rows where the state of California.
        % strcmpi ignores capitalization, strrim removes extra spaces,
        % and the colon keeps all columns of the matching rows.
        batch = batch(strcmpi(strtrim(batch.state), "California"), :);

        % Use the first year's data to create T.
        % Append each later year's table underneath the previous rows.
        if year == 2014
            T = batch;
        else
            T = [T; batch];
        end
    end

    % Show the number of California rows before removing duplicates.
    fprintf('California matched rows (2014-2023): %d\n', height(T));

    % Create a cleaned event type column without changing the original.
    % Convert names to lowercase remove extra spaces and leading dashes,
    % fill missing labels with empty text, and correct a source spelling error.
    T.EventType = lower(strtrim(T.("Event Type")));
    T.EventType(ismissing(T.EventType)) = "";
    T.EventType = strtrim(regexprep(T.EventType, '^-\s*', ''));
    T.EventType = replace(T.EventType, "transmisison", "transmission");

    % Identify rows with a finite county code, a nonempty start time, 
    % and a finite, positive outage duration.
    % NaN means Not-a-Number; Inf means inifinity; ~ means NOT; & means AND.
    valid = ~isnan(T.fips) & ~isinf(T.fips) ...
        & ~ismissing(T.start_time) & strlength(T.start_time) > 0 ...
        & ~isnan(T.duration) & ~isinf(T.duration) & T.duration > 0;
    
    % nnz counts the true values in logical array.
    % Here it counts the rows that failed the validity check.
    fprintf('Rows with invalid episode identifiers/durations: %d\n', nnz(~valid));
    T = T(valid, :);
    % Stop if no valid California records remain.
    if isempty(T)
        error('No valid California outage records found.');
    end


    % This part is similar to hashing (creating a composite key)
    % It builds a key based on fips code, start time, and duration
    % Then we will group duplicates so we dont count them twice


    % Build an identifier for each county outage episode using its
    % county FIPS code, start time, and duration.
    key = string(T.fips) + "|" + T.start_time + "|" + string(T.duration);

    % Give matching identifiers the same group number in G.
    % episodeKeys contains the distinct episode identifiers.
    [G, episodeKeys] = findgroups(key);

    % Count how many different event types are lined to each episode.
    % unique finds distinct labels; numel counts them.
    typesPerEpisode = splitapply(@(labels) numel(unique(labels)), ...
        T.EventType, G);
    
    fprintf('Unique matched county outage espisodes: %d\n', numel(episodeKeys));
    fprintf('Extra matched rows for the same episodes: %d\n', ...
        height(T) - numel(episodeKeys));

    % An episode linked to more than one event type is ambiguous.
    % Remove its rows instead of guessing which event type to assign.
    ambiguous = typesPerEpisode(G) > 1;
    fprintf('Episodes with conflicting event types removed: %d\n', ...
        nnz(typesPerEpisode > 1));
    T = T(~ambiguous, :);
    key = key(~ambiguous);

    % Remove repeated episodes with the same event type.
    % firstRows stores the index of the first occurrence of each key.
    % 'stable' keeps the original order of those first ocurrences.
    [~, firstRows] = unique(key, 'stable');
    T = T(firstRows, :);

    % Keep only event types with meaningful, specified labels.
    % Exclude blanks labels, "other", and labels containing "unknown.
    knownType = T.EventType ~= "" & T.EventType ~= "other" ...
        & ~contains(T.EventType, "unknown");
        fprintf('Unknown or unspecified episodes removed: %d\n', nnz(~knownType));
        T = T(knownType, :);

        % Display the final number of episodes used in Question 1.
        fprintf('Eligible distinct episodes: %d\n\n', height(T));

        % Stop if no eligible episodes remain after cleaning.
        if isempty(T)
            error('No eligible episodes remain after data cleaning.');
        end
end

% Function 2: Generate the ranked horizontal bar graph.
function plotRanking(labels, values, heading, axisLabel)
    % Plot at most 10 event types, or fewer if fewer are available.
    n = min(10, numel(values));
    % Open a figure window with a title and specified position and size.
    figure('Name', heading, 'Position', [100 100 1150 550]);
    % Create horizontal bars using the first n ranked outage counts.
    barh(values(1:n));
    % Set the tick positions and their corresponding event type labels.
    yticks(1:n);
    yticklabels(labels(1:n));

    % Reverse the y-axis so the highest-ranked event is at the top.
    % Display the labels literally and leave space for long labels.
    set(gca, 'YDir', 'reverse', 'TickLabelInterpreter', 'none', ...
        'Position', [0.37 0.12 0.59 0.80]);
    
    % Label the axes, add the graph title, and display grid lines.
    xlabel(axisLabel);
    ylabel('Reported event type');
    title(heading);
    grid on;
end