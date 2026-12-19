# Data-Driven Crew Scheduling and Optimization for Delhi Transit Using MILP

> **M.Tech – Industrial Engineering and Operations Research | Operations Planning and Control**

## 1. Project Overview

This project develops a small-scale, data-driven crew scheduling model using Delhi transit timetable data in GTFS format. MATLAB is used to process the timetable, identify overlapping trips, formulate a Mixed-Integer Linear Programming (MILP) model, and visualize the resulting crew assignments.

The scheduling instance contains **20 selected transit trips**. The MILP assigns each trip to exactly one crew member and prevents a crew member from being assigned to two trips that overlap in time.

## 2. Project Objectives

- Process GTFS timetable files using MATLAB.
- Extract trip IDs, start times, end times, trip durations, origins, and destinations.
- Identify sequential and overlapping trips.
- Formulate a binary MILP crew-assignment model.
- Solve the model using MATLAB `intlinprog`.
- Visualize crew assignments using a Gantt-style chart and duty roster.
- Report crew utilization, total deployed crews, operating-cost estimate, and idle waiting time.

## 3. Data Source

The project uses static GTFS files from [Open Transit Data – Delhi](https://otd.delhi.gov.in/).

| GTFS file | Purpose |
|---|---|
| `trips.txt` | Trip and route identifiers |
| `stop_times.txt` | Scheduled arrival/departure times and stop sequence |
| `stops.txt` | Stop names and identifiers |
| `routes.txt` | Route information |
| `calendar.txt` | Service-day information |

The analysis uses scheduled timetable data, not live vehicle tracking data.

## 4. Methodology

1. **GTFS import:** Load the text files into MATLAB using `readtable`.
2. **Timetable parsing:** Sort stop records by trip and stop sequence; identify each trip's first departure and final arrival.
3. **Trip construction:** Calculate trip duration and map stop IDs to origin/destination names.
4. **Scheduling instance:** Select 20 trips and sort them by start time.
5. **Conflict identification:** Identify pairs of trips whose time intervals overlap.
6. **MILP optimization:** Assign trips to crews while satisfying coverage, overlap, and crew-activation constraints.
7. **Visualization and reporting:** Generate a Gantt chart, duty roster, utilization chart, and summary metrics.

## 5. MILP Formulation

## Decision Variables

Let

$$
x_{ij} =
\begin{cases}
1, & \text{if crew } j \text{ is assigned to trip } i,\\
0, & \text{otherwise.}
\end{cases}
$$

and

$$
z_j =
\begin{cases}
1, & \text{if crew } j \text{ is deployed,}\\
0, & \text{otherwise.}
\end{cases}
$$

## Objective Function

Minimize the number of deployed crews:

$$
\min Z = \sum_{j=1}^{C} z_j
$$

## Constraints

**1. Trip Coverage**

$$
\sum_{j=1}^{C} x_{ij}=1
\qquad \forall i
$$

**2. Overlapping Trips**

$$
x_{ij}+x_{kj}\leq 1
\qquad \forall j
$$

**3. Crew Activation**

$$
x_{ij}\leq z_j
\qquad \forall i,j
$$

**Overlapping trips:** If trips \(i\) and \(k\) overlap, they cannot be assigned to the same crew.

\[
x_{ij}+x_{kj}\leq 1 \qquad \forall j
\]

**Crew activation:** A trip can be assigned to a crew only if that crew is deployed.

\[
x_{ij}\leq z_j \qquad \forall i,j
\]

The binary optimization model is implemented in MATLAB using `intlinprog`.

## 6. Results

For the selected 20-trip instance, MATLAB reported an optimal solution with the following summary:

| Metric | Result |
|---|---:|
| Selected trips | 20 |
| Deployed crew members | 20 |
| Assumed cost per crew | ₹1,000 |
| Total assumed operating cost | ₹20,000 |
| Average idle waiting time reported | 0.00 minutes |
| Nominal shift duration used for utilization calculation | 8 hours |

**Interpretation:** The current selected instance assigns one crew to each trip. The result indicates that the selected trips have limited or no feasible sequential connections under the implemented time-overlap rules. The 0.00-minute average idle time is consistent with there being no consecutive trip assignments to average in the current solution; it should not be interpreted as proof that crews have no breaks during a real shift.

## 7. Visual Outputs

Add the exported MATLAB figures to `results/` and use the following images in this section:

### Gantt-style crew schedule

[![Gantt-style crew schedule](results/gantt_chart.png)](https://github.com/gulshan-create/delhi-transit-crew-scheduling/blob/main/gantt_chart.png.png)

### Crew duty roster

[![Crew duty roster](results/duty_roster.png)](https://github.com/gulshan-create/delhi-transit-crew-scheduling/blob/main/duty_roster.png.png)

### Crew utilization

[![Crew utilization](results/crew_utilization.png)](https://github.com/gulshan-create/delhi-transit-crew-scheduling/blob/main/crew_utilization.png.png)

### MATLAB final output

[![MATLAB command-window output](results/command_window.png)](https://github.com/gulshan-create/delhi-transit-crew-scheduling/blob/main/command_window.png)

## 8. Assumptions and Limitations

- The scheduling instance contains 20 selected trips, not the entire Delhi transit network.
- Each selected trip must be covered exactly once.
- A crew member cannot operate two trips that overlap in time.
- The assumed reporting cost is ₹1,000 per deployed crew; this is an illustrative assumption, not an observed operator wage or cost.
- Utilization is calculated as assigned driving time divided by an assumed 8-hour shift.
- The compact MILP implemented for this result does **not** enforce an 8-hour maximum shift-duration constraint. The 8-hour value is used for the utilization calculation/reporting only.
- Deadhead/travel time between the end of one trip and the start of another is not modeled.
- Meal breaks, statutory rest rules, maximum continuous driving time, depot constraints, and crew qualifications are not modeled.
- GTFS times are scheduled times and may differ from actual operating conditions.

## 9. Repository Structure

```text
delhi-transit-crew-scheduling/
├── README.md
├── MATLAB/
│   └── code.m
├── Dataset/
│   ├── trips.txt
│   ├── stop_times.txt
│   ├── stops.txt
│   ├── routes.txt
│   └── calendar.txt
├── Results/
│   ├── scheduling_trips.csv
│   ├── crew_utilization_report.csv
│   ├── gantt_chart.png
│   ├── duty_roster.png
│   ├── crew_utilization.png
│   └── command_window.png
└── Report/
    └── report_assignment_3.pdf
```

## 10. Tools and Technologies

- MATLAB
- MATLAB Optimization Toolbox (`intlinprog`)
- Mixed-Integer Linear Programming
- GTFS (General Transit Feed Specification)
- Operations Research
- Data processing and visualization

## 11. How to Run

1. Download or clone this repository.
2. Open MATLAB.
3. Set the working directory to the project folder.
4. Ensure the GTFS files are available at the paths expected by the script.
5. Run `MATLAB/assignment.m`.

The Optimization Toolbox is required for `intlinprog`.

## 12. Author

**Gulshan Kumar**  
M.Tech – Industrial Engineering and Operations Research  
B.Tech – Agricultural Engineering

## 13. References

- [Open Transit Data – Delhi](https://otd.delhi.gov.in/)
- [General Transit Feed Specification (GTFS)](https://gtfs.org/)
- [MathWorks – `intlinprog`](https://www.mathworks.com/help/optim/ug/intlinprog.html)
