T = readtable("outages.csv");

T.Duration = hours(T.RestorationTime - T.OutageTime);

Tbl = groupsummary(T, "Cause", "mean", "Duration");
Tbl = sortrows(Tbl, "mean_Duration", "descend");
disp(Tbl);

bar(Tbl.Cause, Tbl.mean_Duration);
xlabel("Cause");
ylabel("Mean restoration duration (hours)");
title("Mean Restoration Duration by Outage Cause");
grid on;