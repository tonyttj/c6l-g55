%% Engine analysis - all fuels

clear; clc; close all;

%% Settings
projectFolder = fileparts(mfilename('fullpath'));
dataFolder = fullfile(projectFolder,'data','measurements');

% Load for the table and figures [bar]: 1.5, 3 or 4.5
% (load_ figures and B7 figure use all loads)
selectedLoad = 3;

resultsFolder = fullfile(projectFolder,'results',sprintf('%gbar',selectedLoad));

if ~exist(resultsFolder,'dir')
    mkdir(resultsFolder);
end

RPM = 1500;                 % [rev/min]
rpmError = 15;              % [rpm] fluctuation, estimated from memory during testing

% Engine dimensions
B = 104e-3;
S = 85e-3;
L = 136.5e-3;
CR = 21.5;

r = S/2;
A = pi*B^2/4;
Vd = A*S;
Vc = Vd/(CR-1);

% Smoothing settings
windows = [1 5 11 21 41 81];
gamma = 1.35;
combStart = -20;
combEnd = 90;
mainWindow = 4;             % 21 points, used for the CA10/50/90 in the results

% The injector signal is about 1.5 when the injector is closed and jumps
% to 10-20 when it opens. SOI = the first crank angle where the signal
% goes above a threshold that lies in between.
injectionThreshold = 5;     % [-]

%% Processing
pegHalfWidth = 5;     % pegging uses the points iBDC-5 ... iBDC+5 (11 points)
nBlocks      = 5;     % number of blocks for the block method (random error)

%% Pressure sensor 
% Vout = (0.115 + 0.0035*P)*Vs, accuracy tolerance +-2 %Vs at 220 bar.
pSensorAccuracy    = 2;       % [%Vs] at full scale
pSensorSensitivity = 0.35;    % [%Vs per bar]
pSensorFullScale   = 220;     % [bar]

%% Fuel flow sensor (course announcement, 17 Dec)
% Engine 1: Micro Motion CMF025, zero stability 0.027 kg/h, accuracy 0.1 %
% Engine 2: Micro Motion DH025,  zero stability 0.16 kg/h,  accuracy 0.15 %
% Error per run: sqrt(accuracy^2 + (zero stability / mean fuel flow)^2) [%]
fuelZeroStability = [0.027 0.16]/3.6;   % [g/s] Engine 1, Engine 2
fuelFlowAccuracy  = [0.1 0.15];         % [%]   Engine 1, Engine 2

%% Airflow: calibration fit (Corioli_calibration_data_final.xlsx, Canvas)
airFit     = [-1.6631e-06 0.0099246 -2.659];  % [g/s] 2nd-order polynomial in rpm
airFitRMSE = 0.158;                           % [g/s] RMSE of the fit

%% Emissions analyser (AREX 40 manual, p. 41)
% Accuracy: +-25 ppm or 5% of the reading, the larger one is used.
NOxAbsAccuracy = 25;          % [ppm]
NOxRelAccuracy = 5;           % [% of reading]

% Fuel property errors per fuel: sets(k).LHVerror and sets(k).carbonError
% Unit: percent of the value (1.0 = 1 %), one standard deviation.
% Filled in: HVO LHV 0.31 % (David, SSA 7, triangular method).
% All others are PLACEHOLDERS (1 %, from Tymek). To fill one in, replace the
% number in that fuel's block below (lines marked TO FILL IN).

%% Molar masses
M_exhaust = 28.9;             % exhaust gas, taken as air [g/mol]
M_NO2 = 46;                   % NOx counted as NO2 [g/mol]

% Run used for the pressure / pV / heat release figure
exampleSet = 'G55_B7';
exampleLoad = selectedLoad;
exampleSOI = 14;

%% Data sets
% One block per set (folder in data/measurements). File names without
% _fdaq.txt / _sdaq.txt. Analyser values from the photos, NaN = not measured.
% Fuel properties: B7 from Project Handbook Table 2.1, OME blends mass-weighted
% with OME3 (LHV 19.4 MJ/kg, C 44.1 wt%), HVO from literature.

k = 0;

% Group 55 - B7, 23 Nov (Engine 1)
k = k+1;
sets(k).name = 'G55_B7';
sets(k).label = 'B7';
sets(k).folder = 'G55_B7_Engine1_2026-11-23';
sets(k).files = {'20261123_0000000_B7_21_1,5_1','20261123_0000001_B7_17_1,5_1', ...
    '20261123_0000002_B7_14_1,5_1','20261123_0000003_B7_17_3_1', ...
    '20261123_0000004_B7_14_3_1','20261123_0000005_B7_14_4,5_1'};
sets(k).SOI = [21 17 14 17 14 14]';
sets(k).Load = [1.5 1.5 1.5 3 3 4.5]';
sets(k).LHV = 43e6;
sets(k).LHVerror = 1.0;           % [%] TO FILL IN: B7 diesel LHV error, e.g. David's method
sets(k).carbonError = 1.0;        % [%] TO FILL IN: carbon mass fraction error of this fuel
sets(k).Carbon_fraction = 0.858;
sets(k).AFR_stoich = 14.50;
sets(k).IMEP_screen = [1.53 1.59 1.35 3.10 3.00 NaN]';
sets(k).CO2_percent = [2.01 1.87 2.00 3.13 3.21 4.26]';
sets(k).NOx_ppm = [280 182 145 369 312 398]';
sets(k).Lambda_analyser = [6.975 7.451 7.002 4.446 NaN 3.259]';
sets(k).FSN = [0.070 0.150 0.150 0.060 0.090 0.130]';

% Group 55 - B7 + 12.5% OME, 2 Dec (Engine 1)
k = k+1;
sets(k).name = 'G55_B7-OME12.5';
sets(k).label = 'B7 + 12.5% OME';
sets(k).folder = 'G55_B7-OME12.5_Engine1_2026-12-02';
sets(k).files = {'20261202_0000002_B7-OME12.5_1500RPM_1.5_14', ...
    '20261202_0000003_B7-OME12.5_1500RPM_1.5_17','20261202_0000004_B7-OME12.5_1500RPM_1.5_21', ...
    '20261202_0000005_B7-OME12.5_1500RPM_3_14','20261202_0000006_B7-OME12.5_1500RPM_3_17', ...
    '20261202_0000007_B7-OME12.5_1500RPM_4.5_14'};
sets(k).SOI = [14 17 21 14 17 14]';
sets(k).Load = [1.5 1.5 1.5 3 3 4.5]';
sets(k).LHV = 39.47e6;
sets(k).LHVerror = 1.0;           % [%] TO FILL IN: LHV error of the B7 + 12.5 vol% OME blend (David's method)
sets(k).carbonError = 1.0;        % [%] TO FILL IN: carbon mass fraction error of this fuel
sets(k).Carbon_fraction = 0.796;
sets(k).AFR_stoich = 13.27;
sets(k).IMEP_screen = NaN(6,1);
sets(k).CO2_percent = [1.58 1.78 1.73 3.05 3.08 4.74]';
sets(k).NOx_ppm = [79 132 200 251 337 434]';
sets(k).Lambda_analyser = [8.715 7.845 8.006 4.537 4.531 2.976]';
sets(k).FSN = [0.120 0.110 0.070 0.080 0.070 0.130]';

% Group 55 - B7 + 8% OME, 9 Dec (Engine 1)
k = k+1;
sets(k).name = 'G55_B7-OME8';
sets(k).label = 'B7 + 8% OME';
sets(k).folder = 'G55_B7-OME8_Engine1_2026-12-09';
sets(k).files = {'20261209_0000000_OME_92_8_1500RPM_1.5_14', ...
    '20261209_0000001_OME_92_8_1500RPM_1.5_17','20261209_0000002_OME_92_8_1500RPM_1.5_21', ...
    '20261209_0000003_OME_92_8_1500RPM_3_14','20261209_0000004_OME_92_8_1500RPM_3_17', ...
    '20261209_0000005_OME_92_8_1500RPM_4.5_14'};
sets(k).SOI = [14 17 21 14 17 14]';
sets(k).Load = [1.5 1.5 1.5 3 3 4.5]';
sets(k).LHV = 40.72e6;
sets(k).LHVerror = 1.0;           % [%] TO FILL IN: LHV error of the B7 + 8 vol% OME blend (David's method)
sets(k).carbonError = 1.0;        % [%] TO FILL IN: carbon mass fraction error of this fuel
sets(k).Carbon_fraction = 0.818;
sets(k).AFR_stoich = 13.71;
sets(k).IMEP_screen = [1.50 1.55 1.50 2.97 2.99 4.56]';
sets(k).CO2_percent = [1.82 1.72 1.68 3.05 3.13 4.90]';
sets(k).NOx_ppm = [127 157 237 280 394 535]';
sets(k).Lambda_analyser = [7.583 8.060 8.196 4.556 4.453 2.890]';
sets(k).FSN = [0.160 0.130 0.060 0.110 0.080 0.150]';

% Group 21 - HVO, 26 Nov (Engine 1), Canvas data
k = k+1;
sets(k).name = 'G21_HVO';
sets(k).label = 'HVO';
sets(k).folder = 'G21_HVO_Engine1_2026-11-26';
sets(k).files = {'20261126_0000025_1.5bar14','20261126_0000028_1.5bar15', ...
    '20261126_0000031_1.5bar17','20261126_0000026_3bar14','20261126_0000029_3bar15', ...
    '20261126_0000032_3bar17','20261126_0000027_4.5bar14','20261126_0000030_4.5bar15'};
sets(k).SOI = [14 15 17 14 15 17 14 15]';
sets(k).Load = [1.5 1.5 1.5 3 3 3 4.5 4.5]';
sets(k).LHV = 44.1e6;
sets(k).LHVerror = 0.31;          % [%] HVO LHV error, David (SSA 7)
sets(k).carbonError = 1.0;        % [%] TO FILL IN: carbon mass fraction error of this fuel
sets(k).Carbon_fraction = 0.842;
sets(k).AFR_stoich = 15.13;
sets(k).IMEP_screen = NaN(8,1);
sets(k).CO2_percent = [1.37 1.34 1.32 2.60 2.61 2.63 4.13 4.09]';
sets(k).NOx_ppm = [101 119 133 247 265 321 450 476]';
sets(k).Lambda_analyser = [NaN NaN NaN 5.299 5.289 5.233 3.329 3.360]';
sets(k).FSN = [0.110 0.110 0.100 0.100 0.100 0.080 0.090 0.100]';

% Group 3 - B7 + 25% OME, 3 Dec (Engine 2), class data
% No air flow sensor on engine 2: air flow from analyser lambda
k = k+1;
sets(k).name = 'G3_B7-OME25_E2';
sets(k).label = 'B7 + 25% OME (Engine 2)';
sets(k).folder = 'G3_B7-OME25_Engine2_2026-12-03';
sets(k).files = {'20261203_0000001_OME25_1500RPM_IMEP1.5_14','20261203_0000002_OME25_1500RPM_IMEP1.5_16', ...
    '20261203_0000003_OME25_1500RPM_IMEP1.5_18','20261203_0000004_OME25_1500RPM_IMEP1.5_20', ...
    '20261203_0000005_OME25_1500RPM_IMEP3.0_14','20261203_0000006_OME25_1500RPM_IMEP3.0_16', ...
    '20261203_0000007_OME25_1500RPM_IMEP3.0_18','20261203_0000008_OME25_1500RPM_IMEP3.0_20', ...
    '20261203_0000009_OME25_1500RPM_IMEP4.5_14','20261203_0000010_OME25_1500RPM_IMEP4.5_16', ...
    '20261203_0000011_OME25_1500RPM_IMEP4.5_18'};
sets(k).SOI = [14 16 18 20 14 16 18 20 14 16 18]';
sets(k).Load = [1.5 1.5 1.5 1.5 3 3 3 3 4.5 4.5 4.5]';
sets(k).LHV = 36.12e6;
sets(k).LHVerror = 1.0;           % [%] TO FILL IN: LHV error of the B7 + 25 vol% OME blend (David's method)
sets(k).carbonError = 1.0;        % [%] TO FILL IN: carbon mass fraction error of this fuel
sets(k).Carbon_fraction = 0.737;
sets(k).AFR_stoich = 12.11;
sets(k).IMEP_screen = NaN(11,1);
sets(k).CO2_percent = [1.38 1.40 1.35 1.29 2.36 2.32 2.20 2.26 3.33 3.33 3.39]';
sets(k).NOx_ppm = [61 71 88 103 165 196 227 287 283 329 407]';
% 1.5 bar: analyser lambda out of range, so lambda calculated from the measured
% CO2, CO, HC and O2 with the analyser's own formula (Brettschneider, diesel
% settings); this formula gives the analyser's 3 and 4.5 bar values within 0.1%
sets(k).Lambda_analyser = [10.31 10.15 10.50 10.95 6.067 6.142 6.501 6.314 4.311 4.324 4.255]';
sets(k).FSN = [0.10 0.10 0.08 0.07 0.13 0.11 0.09 0.07 0.21 0.21 0.19]';
sets(k).AirFromLambda = true;

% Group 51 - Shell V-Power, 11 Dec (Engine 1), class data
% Files named B7V5. Run 0 has no SOI in its name: SOI 14 (analyser photo).
% Run 4 (1.5 bar SOI 14 repeat) left out: group 51 crossed out its photo.
% FSN of runs 0 and 1 read 0.000 (smoke meter not measuring yet): NaN.
% Fuel properties assumed equal to B7 (no V-Power datasheet).
k = k+1;
sets(k).name = 'G51_VPower';
sets(k).label = 'V-Power';
sets(k).folder = 'G51_VPower_Engine1_2026-12-11';
sets(k).files = {'20261211_0000000_B7V5_1500RPM_IMEP1-5','20261211_0000001_B7V5_1500RPM_IMEP1-5_SOI_16', ...
    '20261211_0000002_B7V5_1500RPM_IMEP1-5_SOI_18','20261211_0000003_B7V5_1500RPM_IMEP1-5_SOI_21', ...
    '20261211_0000005_B7V5_1500RPM_IMEP3_SOI_14','20261211_0000006_B7V5_1500RPM_IMEP3_SOI_16', ...
    '20261211_0000007_B7V5_1500RPM_IMEP3_SOI_18','20261211_0000008_B7V5_1500RPM_IMEP4-5_SOI_14'};
sets(k).SOI = [14 16 18 21 14 16 18 14]';
sets(k).Load = [1.5 1.5 1.5 1.5 3 3 3 4.5]';
sets(k).LHV = 43e6;
sets(k).LHVerror = 1.0;           % [%] TO FILL IN: V-Power LHV error (no datasheet yet)
sets(k).carbonError = 1.0;        % [%] TO FILL IN: carbon mass fraction error of this fuel
sets(k).Carbon_fraction = 0.858;
sets(k).AFR_stoich = 14.50;
sets(k).IMEP_screen = NaN(8,1);
sets(k).CO2_percent = [1.78 1.82 1.89 1.77 3.16 3.15 3.20 4.62]';
sets(k).NOx_ppm = [128 158 209 260 316 375 476 546]';
sets(k).Lambda_analyser = [7.717 7.573 7.324 7.763 4.399 4.425 4.361 3.015]';
sets(k).FSN = [NaN NaN 0.110 0.070 0.090 0.080 0.080 0.130]';

nSets = length(sets);

% Other sets: air flow from the sensor
for s = 1:nSets
    if isempty(sets(s).AirFromLambda), sets(s).AirFromLambda = false; end
end

%% Fixed errors (Step2_MeasurementError.m)
% Pressure sensor: accuracy tolerance treated as a gain error.
% The offset tolerance is removed by pegging and cancels in the net work.
pressureGain = pSensorAccuracy/(pSensorSensitivity*pSensorFullScale)*100;

% Engine speed
Rpm_pct = rpmError/RPM*100;

% Airflow from the calibration fit: fit error + effect of the speed error
airFit1500 = polyval(airFit,RPM);
airSlope = polyval(polyder(airFit),RPM);
Air_pct = sqrt(airFitRMSE^2 + (airSlope*rpmError)^2)/airFit1500*100;

fprintf('Pressure sensor gain error: %.2f %%\n',pressureGain);
fprintf('Air flow error (calibration fit): %.2f %%\n',Air_pct);

%% Calculate everything per run
nTotal = sum(arrayfun(@(s) length(s.files),sets));

runSet = strings(nTotal,1);
runFuel = strings(nTotal,1);
runFile = strings(nTotal,1);
runSOI = NaN(nTotal,1);
runLoad = NaN(nTotal,1);
K = NaN(nTotal,16);         % same columns as EngineKPIs.m
E = NaN(nTotal,8);          % absolute errors and error budget
C = NaN(nTotal,6);          % CA10 CA50 CA90 SOI SOC ignition delay
ISsoot = NaN(nTotal,1);     % specific soot emission [g/kWh]
fc = struct('label',{},'ca',{},'pBar',{},'caComb',{},'q',{}); % fuel comparison curves
M = NaN(nTotal,5);          % IMEP screen, CO2, NOx, lambda, FSN
allCA50 = NaN(nTotal,length(windows));

row = 0;

for s = 1:nSets

    info = sets(s);
    fprintf('\n===== %s =====\n',info.name);

    for k = 1:length(info.files)

        row = row+1;

        fastName = [info.files{k} '_fdaq.txt'];
        slowName = [info.files{k} '_sdaq.txt'];

        Fast = readmatrix(fullfile(dataFolder,info.folder,fastName));
        Slow = readmatrix(fullfile(dataFolder,info.folder,slowName));

        step = Fast(2,1)-Fast(1,1);
        N = round(720/step);
        nCycles = size(Fast,1)/N;

        ca = Fast(1:N,1);
        pRaw = reshape(Fast(:,2),N,nCycles);       % [bar], one column per cycle

        %% KPIs (EngineKPIs.m)
        % Pressure correction
        % Column 4 is assumed to contain intake pressure [bar]
        pIntake = mean(Slow(:,4));
        [~,iBDC] = min(abs(ca+180));

        p = pRaw;
        for c = 1:nCycles
            p(:,c) = p(:,c)+pIntake-mean(p(iBDC-pegHalfWidth:iBDC+pegHalfWidth,c));
        end

        p = p*1e5;
        pMean = mean(p,2);

        % Cylinder volume
        x = r*(1-cosd(ca))+L-sqrt(L^2-(r*sind(ca)).^2);
        V = Vc+A*x;

        % Net and gross work
        Wnet = trapz([V;V(1)],[pMean;pMean(1)]);

        gross = ca>=-180 & ca<=180;
        Wgross = trapz(V(gross),pMean(gross));

        IMEPnet = Wnet/Vd/1e5;
        IMEPgross = Wgross/Vd/1e5;

        % Individual cycle IMEP
        cycleW = trapz([V;V(1)],[p;p(1,:)],1)';
        cycleIMEP = cycleW/Vd/1e5;
        COV = std(cycleIMEP)/mean(cycleIMEP)*100;

        % Fuel and air flow [g/s]
        fuelFlow = mean(Slow(:,1));
        airFlow = mean(Slow(:,5));

        % Engine 2: no air flow sensor, air flow from the analyser lambda
        if info.AirFromLambda
            airFlow = info.Lambda_analyser(k)*info.AFR_stoich*fuelFlow;
        end

        % Power, efficiency and fuel consumption
        Pind = Wnet*RPM/120/1000;
        efficiency = Pind*1000/(fuelFlow/1000*info.LHV)*100;
        ISFC = fuelFlow*3600/Pind;

        % CO2 from carbon balance
        CO2flow = fuelFlow*info.Carbon_fraction*44/12;
        ISCO2 = CO2flow*3600/Pind;

        % Approximate exhaust gas calculations
        exhaustFlow = airFlow+fuelFlow;

        CO2_balance = (CO2flow/44)/(exhaustFlow/M_exhaust)*100;

        ISCO2_analyser = info.CO2_percent(k)/100 ...
            *(44/M_exhaust)*exhaustFlow*3600/Pind;

        ISNOx = info.NOx_ppm(k)*1e-6 ...
            *(M_NO2/M_exhaust)*exhaustFlow*3600/Pind;

        lambda = (airFlow/fuelFlow)/info.AFR_stoich;

        % Soot from FSN (AVL correlation), exhaust density 1.293 kg/m3
        sootConc = 1/0.405*4.95*info.FSN(k)*exp(0.38*info.FSN(k));   % [mg/m3]
        sootFlow = sootConc*1e-3*(exhaustFlow/1000/1.293);             % [g/s]
        ISsoot(row) = sootFlow*3600/Pind;                              % [g/kWh]

        K(row,:) = [Wnet Wgross IMEPnet IMEPgross COV ...
            Pind efficiency ISFC ISCO2 ISNOx lambda ...
            fuelFlow airFlow Wnet-Wgross CO2_balance ISCO2_analyser];

        %% Error bars (Step1_RandomError, Step2_MeasurementError, Step3_Propagation)
        % Two estimates of the random error of the mean are made:
        %   simple: std/sqrt(N), only valid for independent values
        %   block:  split the values into nBlocks blocks, average each block,
        %           error = std(block means)/sqrt(nBlocks). Also valid when the
        %           values drift or oscillate (the fuel flow readings do).
        % The larger of the two is used. All errors are in % of the mean.
        [~,~,W_simple,W_block] = BlockError(cycleW,nBlocks);
        [~,~,Fuel_simple,Fuel_block] = BlockError(Slow(:,1),nBlocks);
        W_random = max(W_simple,W_block);
        Fuel_random = max(Fuel_simple,Fuel_block);

        % Measurement error of every input, combined with the random error:
        %     total = sqrt(random^2 + measurement^2)
        W_total = sqrt(W_random^2 + pressureGain^2);
        engine = 1 + contains(info.folder,'Engine2');   % engine from the folder name
        fuelMeter_pct = sqrt(fuelFlowAccuracy(engine)^2 + ...
            (fuelZeroStability(engine)/fuelFlow*100)^2);
        Fuel_total = sqrt(Fuel_random^2 + fuelMeter_pct^2);
        NOx_pct = max(NOxAbsAccuracy, NOxRelAccuracy/100*info.NOx_ppm(k))/info.NOx_ppm(k)*100;

        % For products and divisions the relative errors add in quadrature:
        %   K = A*B/C  ->  dK/K = sqrt((dA/A)^2 + (dB/B)^2 + (dC/C)^2)
        % For the sum m_air + m_fuel the absolute errors add in quadrature.

        % Relative errors [%]
        eP = sqrt(W_total^2 + Rpm_pct^2);
        eLHV = sets(s).LHVerror;
        eEta = sqrt(eP^2 + Fuel_total^2 + eLHV^2);
        eIsfc = sqrt(Fuel_total^2 + eP^2);
        eIsCO2 = sqrt(Fuel_total^2 + sets(s).carbonError^2 + eP^2);

        dAir = Air_pct/100*airFlow;
        dFuel = Fuel_total/100*fuelFlow;
        eExh = sqrt(dAir^2 + dFuel^2)/exhaustFlow*100;
        eIsNOx = sqrt(NOx_pct^2 + eExh^2 + eP^2);

        % Error budget of eta_i: share of each input in the total (squares add up)
        budget = [W_total^2, Rpm_pct^2, Fuel_total^2, eLHV^2]/eEta^2*100;

        E(row,:) = [eEta/100*efficiency, eIsfc/100*ISFC, eIsCO2/100*ISCO2, ...
            eIsNOx/100*ISNOx, budget];

        %% Heat release and CA10/50/90 (Smoothing.m)
        pMeanBar = mean(pRaw,2);

        % Preliminary pressure correction
        intakePart = (ca >= -180) & (ca <= -160);
        correction = pIntake - mean(pMeanBar(intakePart));

        pBar = pMeanBar + correction;
        pSm = pBar*1e5;

        dV = gradient(V, step);

        for j = 1:length(windows)

            pSmooth = movmean(pSm, windows(j));
            dp = gradient(pSmooth, step);

            % Apparent rate of heat release [J/deg]
            aROHR = gamma/(gamma-1)*pSmooth.*dV ...
                  + V/(gamma-1).*dp;

            use = (ca >= combStart) & (ca <= combEnd);

            caComb = ca(use);
            q = aROHR(use);

            % Cumulative positive heat release
            Qcum = cumtrapz(caComb, max(q, 0));

            CA10 = caComb(find(Qcum >= 0.10*Qcum(end), 1));
            CA50 = caComb(find(Qcum >= 0.50*Qcum(end), 1));
            CA90 = caComb(find(Qcum >= 0.90*Qcum(end), 1));

            allCA50(row,j) = CA50;

            if j == mainWindow
                C(row,1:3) = [CA10 CA50 CA90];
                qMain = q;
                QcumMain = Qcum;
            end
        end

        %% SOI, SOC and ignition delay (InjectionTimeAnalysis_full.m)
        % SOI of the average cycle
        SOImeas = NaN;
        if size(Fast,2) >= 3
            injection = mean(reshape(Fast(:,3),N,nCycles),2);
            iSOI = find(injection > injectionThreshold, 1);
            if ~isempty(iSOI)
                SOImeas = ca(iSOI);
            end
        end

        % Project Handbook p.15:
        %   aROHR = gamma/(gamma-1) * p * dV/dCA  +  1/(gamma-1) * V * dp/dCA
        % We use a constant gamma (simple version, as in Figure 2.7 of the handbook).
        % Smoothed pressure (same window as CA10/50/90), raw is too noisy
        p_Pa = movmean(pBar*1e5, windows(mainWindow));
        % Derivatives with a simple difference: (next value - previous value) / (2 steps)
        dV_dCA = zeros(N,1);
        dp_dCA = zeros(N,1);
        dV_dCA(2:N-1) = (V(3:N) - V(1:N-2))/(2*step);
        dp_dCA(2:N-1) = (p_Pa(3:N) - p_Pa(1:N-2))/(2*step);
        aROHRraw = gamma/(gamma-1)*p_Pa.*dV_dCA + 1/(gamma-1)*V.*dp_dCA;

        % SOC = where aROHR goes from negative to positive before its peak
        search = find(ca > SOImeas & ca <= combEnd);
        SOC = NaN;
        if ~isempty(search)
            [~, index_peak] = max(aROHRraw(search));
            iNeg = find(aROHRraw(search(1:index_peak)) <= 0, 1, 'last');
            if ~isempty(iNeg)
                SOC = ca(search(iNeg+1));
            end
        end

        % Ignition delay
        Ignition_delay_deg = SOC - SOImeas;                             % [deg]

        C(row,4:6) = [SOImeas SOC Ignition_delay_deg];

        %% Save run info
        runSet(row) = info.name;
        runFuel(row) = info.label;
        runFile(row) = info.files{k};
        runSOI(row) = info.SOI(k);
        runLoad(row) = info.Load(k);
        M(row,:) = [info.IMEP_screen(k) info.CO2_percent(k) info.NOx_ppm(k) ...
            info.Lambda_analyser(k) info.FSN(k)];

        fprintf('%-6g/ %-4g IMEP %5.2f bar  eta %5.1f +- %4.1f %%  ISNOx %5.2f +- %4.2f g/kWh  CA50 %5.1f  SOI %6.1f  SOC %5.1f\n', ...
            info.SOI(k),info.Load(k),IMEPnet,efficiency,E(row,1),ISNOx,E(row,4), ...
            C(row,2),SOImeas,SOC);

        % Curves of all fuels for the comparison figures
        if info.Load(k)==selectedLoad && info.SOI(k)==exampleSOI
            fc(end+1) = struct('label',info.label,'ca',ca,'pBar',pBar, ...
                'caComb',caComb,'q',qMain);
        end

        % Keep the curves of the example run for the figures
        if strcmp(info.name,exampleSet) && info.Load(k)==exampleLoad && info.SOI(k)==exampleSOI
            ex.ca = ca; ex.pBar = pBar; ex.V = V;
            ex.caComb = caComb; ex.q = qMain; ex.Qcum = QcumMain;
            ex.CA = C(row,:);
            ex.title = sprintf('%s, SOI %g, %g bar',info.label,info.SOI(k),info.Load(k));
        end
    end
end

%% Results table
T = array2table(K,'VariableNames', ...
    {'Wnet_J','Wgross_J','IMEP_net_bar','IMEP_gross_bar', ...
     'COV_percent','Pind_kW','Efficiency_percent','ISFC_g_kWh', ...
     'ISCO2_g_kWh','ISNOx_g_kWh','Lambda_flows', ...
     'FuelFlow_g_s','AirFlow_g_s','PumpingWork_J', ...
     'CO2_balance_percent','ISCO2_analyser_g_kWh'});

T = addvars(T,runSet,runFuel,runFile,runSOI,runLoad,'Before',1, ...
    'NewVariableNames',{'Set','Fuel','File','SOI','TargetIMEP'});

T.dEfficiency = E(:,1);
T.dISFC = E(:,2);
T.dISCO2 = E(:,3);
T.dISNOx = E(:,4);
T.Budget_Work_pct = E(:,5);
T.Budget_Rpm_pct = E(:,6);
T.Budget_Fuel_pct = E(:,7);
T.Budget_LHV_pct = E(:,8);

T.CA10_deg = C(:,1);
T.CA50_deg = C(:,2);
T.CA90_deg = C(:,3);
T.SOI_measured_deg = C(:,4);
T.SOC_deg = C(:,5);
T.IgnitionDelay_deg = C(:,6);
% Degrees per second = RPM/60 * 360 = 6*RPM  ->  time [s] = degrees / (6*RPM)
T.IgnitionDelay_ms = C(:,6)/(6*RPM)*1000;

T.IMEP_screen = M(:,1);
T.CO2_analyser = M(:,2);
T.NOx_ppm = M(:,3);
T.Lambda_analyser = M(:,4);
T.FSN = M(:,5);
T.ISsoot_g_kWh = ISsoot;

% Runs at the selected load
sel = runLoad == selectedLoad;
fprintf('\nTable and figures: runs at %g bar (%d runs)\n',selectedLoad,sum(sel));

%% Error analysis (EngineKPIs.m)
T.IMEP_difference = K(:,3)-M(:,1);
T.Lambda_difference_percent = (M(:,4)-K(:,11))./K(:,11)*100;
T.CO2_difference_percent = (M(:,2)-K(:,15))./K(:,15)*100;
T.Efficiency_difference_pp = K(:,7).*(1-K(:,2)./K(:,1));

fprintf('\nAverage absolute IMEP difference: %.3f bar\n', ...
    mean(abs(T.IMEP_difference(sel)),'omitnan'));
fprintf('Average absolute lambda difference: %.2f %%\n', ...
    mean(abs(T.Lambda_difference_percent(sel)),'omitnan'));
fprintf('Average absolute CO2 difference: %.2f %%\n', ...
    mean(abs(T.CO2_difference_percent(sel)),'omitnan'));

writetable(T(sel,:),fullfile(resultsFolder,'EngineAnalysis_results.csv'));

%% Graph settings
% Figures are not shown, only saved in results/<load>bar/figures (one graph per file)
figureFolder = fullfile(resultsFolder,'figures');
if ~exist(figureFolder,'dir')
    mkdir(figureFolder);
end
set(0,'DefaultFigureVisible','off');

colors = lines(nSets);
markers = {'o','s','^','d','v','>','<'};

fuelNames = {sets.label};
setNames = {sets.name};

values = [K(:,7),K(:,8),K(:,9),K(:,10)];
errors = E(:,1:4);

titles = {'Indicated efficiency','Specific fuel consumption', ...
          'Specific CO2 emissions','Specific NOx emissions'};

units = {'Efficiency [%]','ISFC [g/kWh]','ISCO2 [g/kWh]','ISNOx [g/kWh]'};

kpiFiles = {'efficiency','ISFC','ISCO2','ISNOx'};

%% KPIs against load, with error bars
for j = 1:4
    fig = figure;
    hold on;
    for s = 1:nSets
        in = strcmp(runSet,setNames{s});
        errorbar(K(in,3),values(in,j),errors(in,j),markers{s}, ...
            'Color',colors(s,:),'MarkerFaceColor',colors(s,:));
    end
    xlabel('Net IMEP [bar]');
    ylabel(units{j});
    title(titles{j});
    legend(fuelNames,'Location','best');
    grid on;
    SaveFigure(fig,figureFolder,['load_' kpiFiles{j}]);
end

%% Fuels with runs at the selected load
atLoad = arrayfun(@(s) any(strcmp(runSet,setNames{s}) & sel),1:nSets);

%% Injection timing at the selected load
sweepValues = [K(:,7),K(:,10),M(:,5),C(:,2),C(:,6)/(6*RPM)*1000,ISsoot];
sweepErrors = [E(:,1),E(:,4),NaN(nTotal,4)];
sweepTitles = {'Indicated efficiency','Specific NOx emissions','Smoke number','Combustion phasing','Ignition delay','Specific soot emissions'};
sweepUnits = {'Efficiency [%]','ISNOx [g/kWh]','FSN [-]','CA50 [deg after TDC]','Ignition delay [ms]','ISsoot [g/kWh]'};
sweepFiles = {'efficiency','ISNOx','FSN','CA50','ignition_delay','ISsoot'};

for j = 1:length(sweepFiles)
    fig = figure;
    hold on;
    for s = find(atLoad)
        in = find(strcmp(runSet,setNames{s}) & sel);
        [~,order] = sort(runSOI(in));
        in = in(order);
        errorbar(runSOI(in),sweepValues(in,j),sweepErrors(in,j),['-' markers{s}], ...
            'Color',colors(s,:),'MarkerFaceColor',colors(s,:));
    end
    xlabel('SOI [deg before TDC]');
    ylabel(sweepUnits{j});
    title(sprintf('%s at %g bar',sweepTitles{j},selectedLoad));
    legend(fuelNames(atLoad),'Location','best');
    grid on;
    SaveFigure(fig,figureFolder,sprintf('SOI_%gbar_%s',selectedLoad,sweepFiles{j}));
end

%% B7 efficiency at all loads
fig = figure;
hold on;
b7SOIs = [14 17 21];
for i = 1:length(b7SOIs)
    in = find(strcmp(runSet,'G55_B7') & runSOI == b7SOIs(i));
    [~,order] = sort(runLoad(in));
    in = in(order);
    errorbar(K(in,3),K(in,7),E(in,1),['-' markers{i}],'MarkerFaceColor','auto');
end
xlabel('Net IMEP [bar]');
ylabel('Efficiency [%]');
title('Indicated efficiency of B7 at all loads');
legend(compose('SOI %g',b7SOIs),'Location','best');
grid on;
SaveFigure(fig,figureFolder,'B7_efficiency_all_loads');

%% Efficiency against combustion phasing (CA50) at the selected load
fig = figure;
hold on;
for s = find(atLoad)
    in = find(strcmp(runSet,setNames{s}) & sel);
    [~,order] = sort(C(in,2));
    in = in(order);
    errorbar(C(in,2),K(in,7),E(in,1),['-' markers{s}], ...
        'Color',colors(s,:),'MarkerFaceColor',colors(s,:));
end
xlabel('CA50 [deg after TDC]');
ylabel('Efficiency [%]');
title(sprintf('Indicated efficiency against CA50 at %g bar',selectedLoad));
legend(fuelNames(atLoad),'Location','best');
grid on;
SaveFigure(fig,figureFolder,sprintf('CA50_%gbar_efficiency',selectedLoad));

%% Pressure and heat release of all fuels
fig = figure;
hold on;
for i = 1:length(fc)
    s = find(strcmp(fuelNames,fc(i).label));
    plot(fc(i).ca,fc(i).pBar,'Color',colors(s,:));
end
xlim([-30 60]);
xlabel('Crank angle [deg]');
ylabel('Pressure [bar]');
title(sprintf('Cylinder pressure, SOI %g, %g bar',exampleSOI,selectedLoad));
legend({fc.label},'Location','best');
grid on;
SaveFigure(fig,figureFolder,'fuels_pressure');

fig = figure;
hold on;
for i = 1:length(fc)
    s = find(strcmp(fuelNames,fc(i).label));
    plot(fc(i).caComb,fc(i).q,'Color',colors(s,:));
end
xlim([-20 60]);
xlabel('Crank angle [deg]');
ylabel('aROHR [J/deg]');
title(sprintf('Apparent rate of heat release, SOI %g, %g bar',exampleSOI,selectedLoad));
legend({fc.label},'Location','best');
grid on;
SaveFigure(fig,figureFolder,'fuels_heat_release_rate');

%% Pressure, pV diagram and heat release of one run
fig = figure;
plot(ex.ca,ex.pBar);
xlim([-180 180]);
xlabel('Crank angle [deg]');
ylabel('Pressure [bar]');
title(['Cylinder pressure - ' ex.title]);
grid on;
SaveFigure(fig,figureFolder,'example_pressure');

fig = figure;
loglog(ex.V*1e6,ex.pBar);
xlabel('Volume [cm^3]');
ylabel('Pressure [bar]');
title(['pV diagram (log-log) - ' ex.title]);
grid on;
SaveFigure(fig,figureFolder,'example_pV_loglog');

fig = figure;
plot(ex.caComb,ex.q);
xline(ex.CA(4),'--','SOI');
xline(ex.CA(5),'--','SOC');
xline(ex.CA(2),'--','CA50');
xlabel('Crank angle [deg]');
ylabel('aROHR [J/deg]');
title(['Apparent rate of heat release - ' ex.title]);
grid on;
SaveFigure(fig,figureFolder,'example_heat_release_rate');

fig = figure;
plot(ex.caComb,ex.Qcum/ex.Qcum(end));
xline(ex.CA(1),':','CA10');
xline(ex.CA(2),':','CA50');
xline(ex.CA(3),':','CA90');
xlabel('Crank angle [deg]');
ylabel('Normalised heat release [-]');
title(['Cumulative heat release - ' ex.title]);
grid on;
SaveFigure(fig,figureFolder,'example_cumulative_heat_release');

%% CA50 for different smoothing windows (Smoothing.m)
fig = figure;
hold on;
% One run per fuel: selected load, SOI = exampleSOI
oneRun = NaN(1,nSets);
for s = find(atLoad)
    i = find(strcmp(runSet,setNames{s}) & sel & runSOI == exampleSOI,1);
    if ~isempty(i), oneRun(s) = i; end
end
hasRun = ~isnan(oneRun);
for s = find(hasRun)
    plot(windows,allCA50(oneRun(s),:),['-' markers{s}],'Color',colors(s,:));
end
xlabel('Smoothing window [points]');
ylabel('CA50 [deg after TDC]');
title(sprintf('CA50 against smoothing window, SOI %g, %g bar',exampleSOI,selectedLoad));
legend(fuelNames(hasRun),'Location','best');
grid on;
SaveFigure(fig,figureFolder,'smoothing_CA50');

%% Measurement comparison (EngineKPIs.m)
calculated = [K(:,3),K(:,11),K(:,15),K(:,1)];
reference = [M(:,1),M(:,4),M(:,2),K(:,2)];

errorTitles = {'IMEP comparison','Lambda comparison','CO2 comparison','Net and gross work'};
errorUnits = {'IMEP [bar]','Lambda [-]','CO2 [vol. %]','Work [J]'};
xNames = {'Calculated','Calculated','Calculated','Net'};
yNames = {'Measured','Measured','Measured','Gross'};
errorFiles = {'IMEP','lambda','CO2','net_gross_work'};

% IMEP comparison (j = 1) left out: the screen IMEP was only noted for B7 and OME8
for j = 2:4
    fig = figure;
    hold on;
    shown = false(1,nSets);   % legend only for fuels with points in this figure
    for s = 1:nSets
        in = strcmp(runSet,setNames{s}) & sel;
        % Engine 2: air flow from lambda, so not in lambda/CO2 comparison
        if sets(s).AirFromLambda && (j == 2 || j == 3)
            in = false(size(in));
        end
        if any(in & ~isnan(calculated(:,j)) & ~isnan(reference(:,j)))
            plot(calculated(in,j),reference(in,j),markers{s},'Color',colors(s,:));
            shown(s) = true;
        end
    end
    use = sel;
    if j == 2 || j == 3
        use = sel & ~ismember(runSet,string(setNames([sets.AirFromLambda])));
    end
    lim = [min([calculated(use,j);reference(use,j)]) max([calculated(use,j);reference(use,j)])];
    plot(lim,lim,'k:');
    xlabel([xNames{j} ' ' errorUnits{j}]);
    ylabel([yNames{j} ' ' errorUnits{j}]);
    title(errorTitles{j});
    legend([fuelNames(shown) {'1:1 line'}],'Location','best');
    axis square;
    grid on;
    SaveFigure(fig,figureFolder,['comparison_' errorFiles{j}]);
end

%% Error budget of the efficiency (Step3_Propagation.m)
fig = figure;
in = oneRun(hasRun);
bar(E(in,5:8),'stacked');
set(gca,'XTick',1:length(in),'XTickLabel',fuelNames(hasRun),'XTickLabelRotation',20);
ylim([0 100]);
ylabel('Share of total error [%]');
title(sprintf('Error budget of indicated efficiency, SOI %g, %g bar',exampleSOI,selectedLoad));
legend({'Work (pressure)','Engine speed','Fuel flow','LHV'},'Location','eastoutside');
grid on;
SaveFigure(fig,figureFolder,'error_budget');

set(0,'DefaultFigureVisible','on');
fprintf('\nFinished. Results saved in %s\n',resultsFolder);

%% Local functions
function [m,s,semSimple,semBlock] = BlockError(x,nBlocks)
% Mean of x, and std / simple error / block error in % of the mean.
x = x(:);
n = length(x);
m = mean(x);
s = std(x)/m*100;
semSimple = std(x)/sqrt(n)/m*100;

blockLength = floor(n/nBlocks);
blockMeans = zeros(nBlocks,1);
for b = 1:nBlocks
    idx = (b-1)*blockLength+1 : b*blockLength;
    blockMeans(b) = mean(x(idx));
end
semBlock = std(blockMeans)/sqrt(nBlocks)/m*100;
end

function SaveFigure(fig,folder,name)
% Save one figure as PNG and close it
exportgraphics(fig,fullfile(folder,[name '.png']),'Resolution',300);
close(fig);
end
