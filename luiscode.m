% Planned Outages vs Customers Affected

Over_10_customers_affected = [92; 25; 54; 40; 36; 101; 111; 32; ...
    60; 87; 26; 27; 67];

Total_customers_affected = sum(Over_10_customers_affected);
Average_customers_affected = mean(Over_10_customers_affected);
Number_of_Planned_Outages = numel(Over_10_customers_affected);

Planned_outage_summary = table(Total_customers_affected, ... 
    Average_customers_affected, Number_of_Planned_Outages)

% Unplanned Outages vs Customers Affected

Over_10_customers_affected_2 = [2604; 2311; 648; 198; 101; 88; 86; ...
    64; 41; 32; 29; 28; 26; 23; 23; 22; 20; 17; 17; 16; 15; 13; 11; 11];

Total_customers_affected_2 = sum(Over_10_customers_affected_2);
Average_customers_affected_2 = mean(Over_10_customers_affected_2);
Number_of_Unplanned_Outages = numel(Over_10_customers_affected_2);

Unplanned_outage_summary = table(Total_customers_affected_2, ... 
    Average_customers_affected_2, Number_of_Unplanned_Outages)

% Which outage causes take the longest to restore?
Causes = {'Weather Conditions','Traffic Accident',...
    'Equipment Problems','Maintenance'};
Hours = [173.97, 23.01, 20.91, 16.90];
bar(Causes, Hours)
xlabel('Outage Cause')
ylabel('Restoration Time in Hours')
title('Average Restoration Time by Outage Cause')