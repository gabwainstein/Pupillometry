% BASIC_PREPROCESSING_PIPELINE
% Example preprocessing flow for a pupil diameter timeseries.

addpath('../matlab');

sampleRate = 1000;         % Hz
blinkMarginMs = 100;       % ms
minBlinkMs = 50;           % ms
maxInterpolatedMs = 250;   % ms
maxInterpolatedSeconds = 0.25;
minRealDataSeconds = 0.10;
bandpassHz = [0.01 4];

% Replace these example vectors with your own data.
time = (0:1 / sampleRate:10)';
diameter = 5 + 0.1 * randn(size(time));
diameter(1000:1030) = 0;
diameter(3000:3200) = NaN;

[diameter, blinkIntervals] = maskBlinks(diameter, blinkMarginMs, minBlinkMs, sampleRate);
diameter = removePupilOutliers(diameter);
[diameter, time, observedMask] = preprocessPupilSignal(time, diameter, bandpassHz, sampleRate);
[diameter, longInterpolatedSegments] = dropLongInterpolatedSegments(diameter, maxInterpolatedMs, observedMask, sampleRate);
diameter = removeShortValidIslands(diameter, sampleRate, maxInterpolatedSeconds, minRealDataSeconds);

disp(blinkIntervals);
disp(longInterpolatedSegments);
