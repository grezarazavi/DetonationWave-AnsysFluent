%{
    ANSYS FLUENT RDE SETUP CALCULATIONS

The following MATLAB script is an aid for setting up an RDE
Simulation in Ansys Fluent.

    Inputs: Annulus circumfrence/length of your domain, domain height,
            thickness of annulus/domain width, mesh cell size.
    Outputs: Mass flow specificataions, suggested time step size to avoid
            numerical diffusion across cells.

-Grayson R. Razavi, 01/27/2026 
%}

%% MASS FLOW CALCULATIONS (RDE DISCRETIZED)
% ALL UNITS ARE IN [mm] UNLESS SPECIFIED

% Domain Dimensions
L = 30; % Annulus circumference [mm]
H = 6; % Domain/RDC height [mm] (Axial distance)
W = 0.21; % Annulus thickness [mm]
dx = 0.02; % Mesh cell size [mm]

N = 100; % Number of injectors, set to 1 if non-discretized

v_cj = 1980; % Chapman-Jouguet velocity for h2-air [m/s]
CFL_target = 5.0;

% OPTIONAL INPUTS SECTION: Gas Properties (Hydrogen-Air)
rho_air = 1.225; % Air density at STP [kg/m^3]
v_air = 150; % Injection velocity [m/s]
phi = 1.0; % Equivalence ratio
sr = 34.3; % Stoichiometric AF ratio for H2

A_total_m2 = (L*W)*1e-6; 

% if discrete
A_per_inj_m2 = A_total_m2/N;

mdot_air_total = rho_air*v_air*A_total_m2;
mdot_fuel_total = (mdot_air_total/sr)*phi;
mdot_total = mdot_air_total+mdot_fuel_total;

% Recommended dt = (CFL * dx) / V [m]
dt_rec = (CFL_target*(dx*1e-3))/v_cj;

fprintf('\n Mass Flow Calculations\n');
fprintf('Total Inlet Area: %.4e [m^2]\n', A_total_m2);
fprintf('Total Mass Flow: %.4e [kg/s]\n', mdot_total);
fprintf('Mdot per Injector: %.4e [kg/s]\n', mdot_total / N);
fprintf('\n Wave & Time Analysis\n');
fprintf('Assumed CJ Speed: %.1f [m/s]\n', v_cj);
fprintf('CFL Target: %.1f\n', CFL_target);
fprintf('Recommended dt: %.2e [s]\n', dt_rec);