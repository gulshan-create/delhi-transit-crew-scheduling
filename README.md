# Delhi Transit Crew Scheduling Using MILP

## Project Overview

This project develops a data-driven crew scheduling model using Delhi public transit GTFS data. The objective is to assign transit trips to crew members while minimizing the number of deployed crews and preventing overlapping trip assignments.

The project uses MATLAB and Mixed-Integer Linear Programming (MILP) to formulate and solve the scheduling problem.

## Objectives

- Process GTFS transit timetable data.
- Extract trip start times, end times, durations, origins and destinations.
- Identify sequential and overlapping trips.
- Formulate a MILP-based crew assignment model.
- Optimize crew allocation using MATLAB `intlinprog`.
- Visualize crew schedules using Gantt charts and duty rosters.
- Analyze crew utilization and idle waiting time.

## Dataset

Source: [Open Transit Data Delhi](https://otd.delhi.gov.in/)

GTFS files used:
- `trips.txt`
- `stop_times.txt`
- `stops.txt`
- `routes.txt`
- `calendar.txt`

## Methodology

1. **Data Processing:** Import and process GTFS timetable files using MATLAB.
2. **Timetable Parsing:** Calculate trip durations and identify trip connections and overlaps.
3. **MILP Formulation:** Define binary decision variables and scheduling constraints.
4. **Optimization:** Solve the crew assignment problem using MATLAB `intlinprog`.
5. **Visualization:** Generate Gantt charts, duty rosters and crew utilization reports.

## Optimization Model

The main objective is to minimize the number of deployed crew members:

\[
\boxed{\min \sum_{j=1}^{C} z_j}
\]

Subject to:

- Every trip is assigned exactly once.
- Overlapping trips cannot be assigned to the same crew.
- A crew can only receive assignments if activated.

## Results

For the selected 20-trip scheduling instance, the MATLAB solver obtained:

| Parameter | Result |
| Selected trips | 20 |
| Deployed crews | 20 |
| Assumed cost per crew | ₹1,000 |
| Total assumed operating cost | ₹20,000 |

Other metrics, including crew utilization and average idle waiting time, are available in the generated MATLAB results.

## Technologies Used

- MATLAB
- Mixed-Integer Linear Programming (MILP)
- Optimization Toolbox (`intlinprog`)
- GTFS Transit Data
- Operations Research
- Data Visualization

## Project Outputs
- Gantt-style crew schedule
- Individual crew duty roster
- Crew utilization report
- Optimized crew-trip assignment matrix
- MATLAB-generated PDF report

## Author
**Gulshan Kumar**
M.Tech – Industrial Engineering and Operations Research
B.Tech – Agricultural Engineering
