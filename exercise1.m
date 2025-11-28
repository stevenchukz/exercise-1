
% ANALOG_TO_DIGITAL_SIMULATION
% This script simulates the process of converting a continuous-time (analog)
% sine wave into a discrete-time (digital) signal, demonstrating the effects
% of varying sampling frequency (Fs) and quantization bits (B).

% --- Simulation Parameters ---
f_signal = 100;     % Analog signal frequency (Hz)
t_end = 0.05;       % Total time duration (s)
t_res = 0.00001;    % Time resolution for 'analog' signal visualization

% --- Define Scenarios for Homework Analysis ---
% 1. Sampling Frequency Analysis (using 8 bits for quantization)
Fs_scenarios = [150, 200, 400]; % Below Nyquist (150, 200), At Nyquist (200), Above Nyquist (400)
% Note: The true Nyquist minimum is > 2*f_signal = 200 Hz.

% 2. Quantization Level Analysis (using Fs = 400 Hz)
B_scenarios = [8, 16, 64]; % Different bit depths

% --- 1. Analog Signal Generation ---
t_analog = 0:t_res:t_end;
x_analog = sin(2*pi*f_signal*t_analog);
fprintf('Analog Signal Frequency (f): %d Hz\n', f_signal);
fprintf('Nyquist Minimum Sampling Rate (> 2f): > %d Hz\n\n', 2*f_signal);

% --- Function to Run and Plot a Single Scenario ---
function [x_quantized, t_sampled, bitstream_len] = run_scenario(Fs, B, f_signal, t_end, x_analog, t_analog, title_suffix)
    Ts = 1/Fs;
    t_sampled = 0:Ts:t_end;
    x_sampled = sin(2*pi*f_signal*t_sampled);

    % Quantization
    levels = 2^B;
    x_min = min(x_sampled);
    x_max = max(x_sampled);
    
    % Check for non-zero range to avoid division by zero in q_step
    if (x_max - x_min) == 0
        q_step = 1; % Arbitrary step size if range is zero
    else
        q_step = (x_max - x_min)/levels;
    end
    
    % Map samples to indices, rounding to the nearest quantization level
    x_index = round((x_sampled - x_min)/q_step);
    
    % Clamp indices to valid range (0 to levels-1)
    x_index = max(0, min(levels - 1, x_index));
    
    % Map indices back to amplitude
    x_quantized = x_index*q_step + x_min;

    % Encoding
    binary_codes = dec2bin(x_index, B);
    bitstream = reshape(binary_codes.', 1, []);
    bitstream_len = length(bitstream);
    
    % Plotting
    plot(t_analog, x_analog, 'LineWidth', 1.5, 'DisplayName', 'Analog Signal');
    hold on;
    stem(t_sampled, x_quantized, 'r', 'filled', 'DisplayName', 'Quantized Samples');
    
    % Calculate RMS Error (Distortion Metric)
    % Interpolate the quantized signal back to the analog time axis for error comparison
    x_quant_interp = interp1(t_sampled, x_quantized, t_analog, 'previous', 'extrap');
    rms_error = sqrt(mean((x_analog - x_quant_interp).^2));
    
    title_text = sprintf('Fs=%d Hz (B=%d bits). RMS Error: %.3f', Fs, B, rms_error);
    title({title_text; title_suffix});
    xlabel('Time (s)'); ylabel('Amplitude');
    legend('show');
    grid on;
    hold off;
end

% --- Run 1: Sampling Frequency Comparison (Fixed B=8) ---
fprintf('--- Running Scenario 1: Sampling Comparison (B=8) ---\n');
figure('Name', 'Sampling Frequency Comparison');
B_fixed = 8;
num_scenarios = length(Fs_scenarios);

for i = 1:num_scenarios
    Fs = Fs_scenarios(i);
    subplot(num_scenarios, 1, i);
    
    if Fs < 2*f_signal
        suffix = 'BELOW NYQUIST (Aliasing expected)';
    elseif Fs == 2*f_signal
        suffix = 'AT NYQUIST (Theoretic minimum)';
    else
        suffix = 'ABOVE NYQUIST (Good reconstruction)';
    end
    
    [~, ~, len] = run_scenario(Fs, B_fixed, f_signal, t_end, x_analog, t_analog, suffix);
    fprintf('Fs: %d Hz | Samples: %d | Total Bits: %d\n', Fs, length(0:1/Fs:t_end), len);
end

% --- Run 2: Quantization Level Comparison (Fixed Fs=400) ---
fprintf('\n--- Running Scenario 2: Quantization Comparison (Fs=400 Hz) ---\n');
figure('Name', 'Quantization Level Comparison');
Fs_fixed = 400;
num_scenarios = length(B_scenarios);

for i = 1:num_scenarios
    B = B_scenarios(i);
    subplot(num_scenarios, 1, i);
    
    % Calculate signal-to-quantization noise ratio (SQNR)
    SQNR = 6.02*B + 1.76; % Theoretical max SQNR in dB for sine wave
    suffix = sprintf('Levels = %d. Max Theoretical SQNR: %.2f dB', 2^B, SQNR);

    [~, ~, len] = run_scenario(Fs_fixed, B, f_signal, t_end, x_analog, t_analog, suffix);
    fprintf('Bits: %d | Levels: %d | Total Bits: %d | Max SQNR: %.2f dB\n', B, 2^B, len, SQNR);
end

fprintf('\nSimulation complete! Check the generated plots for visual comparisons.\n');

% --- Final Encoding Example (4. Encoding & 5. Digital Stream) ---
Fs_final = 400; % Example Fs (Above Nyquist)
B_final = 8;    % Example Bits
Ts_final = 1/Fs_final;
t_final = 0:Ts_final:t_end;
x_sampled_final = sin(2*pi*f_signal*t_final);
levels_final = 2^B_final;
x_min_final = min(x_sampled_final);
q_step_final = (max(x_sampled_final) - x_min_final) / levels_final;

x_index_final = round((x_sampled_final - x_min_final)/q_step_final);
x_index_final = max(0, min(levels_final - 1, x_index_final)); % Clamp
binary_codes_final = dec2bin(x_index_final, B_final);

fprintf('\n--- Encoding Example (Fs=400Hz, 8 bits) ---\n');
fprintf('First 10 encoded samples (Binary Codes):\n');
disp(binary_codes_final(1:10, :));

bitstream_final = reshape(binary_codes_final.', 1, []);

fprintf('First 80 bits of the Digital Bitstream:\n');
disp(bitstream_final(1:80));

fprintf('Total bits generated: %d\n', length(bitstream_final));

% The user can use the plots and data printed in the command window for their blog post.
