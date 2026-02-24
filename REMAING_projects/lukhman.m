clear all; 
clc; 
close all;

% Step 1: Define Sampling Frequency and Simulate Power Quality Disturbances
Fs = 1000;  % Define the sampling frequency (in Hz)
t = 0:1/Fs:1;  % Time vector (1 second)
% Simulate disturbance signals (Sag, Swell, Transient, Harmonics)
signal_sag = simulate_disturbance('sag', t);
signal_swell = simulate_disturbance('swell', t);
signal_transient = simulate_disturbance('transient', t);
signal_harmonics = simulate_disturbance('harmonics', t);

% Store the signals in a cell array
signals = {signal_sag, signal_swell, signal_transient, signal_harmonics};

% Step 2: Wavelet Decomposition and Visualization
figure;
wavelet_name = 'db4';  % Daubechies wavelet
decomposition_level = 5;  % Number of decomposition levels

for i = 1:length(signals)
    signal = signals{i};

    % Debug: Check signal format
    if ~isvector(signal) || isempty(signal)
        error('Signal %d is invalid: It must be a non-empty 1D array.', i);
    end
    
    % Perform wavelet decomposition
    try
        [C, L] = wavedec(signal, decomposition_level, wavelet_name);
    catch ME
        disp(['Error during wavelet decomposition for Signal ' num2str(i)]);
        rethrow(ME);
    end

    % Extract approximation coefficients
    approx = appcoef(C, L, wavelet_name, decomposition_level);

    % Extract detail coefficients at each level
    details = arrayfun(@(lvl) detcoef(C, L, lvl), 1:decomposition_level, 'UniformOutput', false);

    % Plot the original signal
    subplot(length(signals), decomposition_level + 2, (i - 1) * (decomposition_level + 2) + 1);
    plot(t, signal);
    title(['Signal ' num2str(i)]);
    xlabel('Time (s)');
    ylabel('Amplitude');

    % Plot the approximation coefficients
    subplot(length(signals), decomposition_level + 2, (i - 1) * (decomposition_level + 2) + 2);
    plot(approx);
    title('Approximation');
    xlabel('Samples');
    ylabel('Amplitude');

    % Plot the detail coefficients for each level
    for j = 1:decomposition_level
        subplot(length(signals), decomposition_level + 2, (i - 1) * (decomposition_level + 2) + 2 + j);
        plot(details{j});
        title(['Detail L' num2str(j)]);
        xlabel('Samples');
        ylabel('Amplitude');
    end
end

%% Helper Functions

% Function to Simulate Disturbance Signals (Sag, Swell, etc.)
function signal = simulate_disturbance(type, t)
    switch type
        case 'sag'
            signal = sin(2 * pi * 50 * t) .* (1 - 0.5 * (t > 0.2 & t < 0.4));  % Voltage sag
        case 'swell'
            signal = sin(2 * pi * 50 * t) .* (1 + 0.3 * (t > 0.2 & t < 0.4));  % Voltage swell
        case 'transient'
            signal = sin(2 * pi * 50 * t) + 0.5 * exp(-100 * (t - 0.45).^2);   % Transient disturbance
        case 'harmonics'
            signal = sin(2 * pi * 50 * t) + 0.3 * sin(2 * pi * 150 * t) + 0.2 * sin(2 * pi * 250 * t);  % Harmonics
        otherwise
            signal = sin(2 * pi * 50 * t);  % Normal signal
    end
end
