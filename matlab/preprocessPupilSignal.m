function [filteredDiameter, cleanTime, observedMask] = preprocessPupilSignal(time, diameter, cutoffHz, sampleRate, varargin)
%PREPROCESSPUPILSIGNAL Interpolate and filter a pupil diameter trace.
%   [filteredDiameter, cleanTime, observedMask] = preprocessPupilSignal( ...
%       time, diameter, cutoffHz, sampleRate)
%   removes samples with NaN timestamps, interpolates missing diameter
%   values, and filters the reconstructed signal with a Butterworth filter.
%
%   Inputs
%   ------
%   time : vector
%       Sample timestamps.
%   diameter : vector
%       Pupil diameter values. Missing samples should be represented as NaN.
%   cutoffHz : scalar or 2-element vector
%       Scalar for low-pass filtering, or [low high] for band-pass filtering.
%   sampleRate : scalar
%       Sampling rate in Hz.
%
%   Name-value pairs
%   ----------------
%   'InterpolationMethod' : 'linear' (default) or 'spline'
%   'FilterOrder' : positive integer, default 2
%
%   Outputs
%   -------
%   filteredDiameter : column vector
%       Interpolated and filtered pupil trace.
%   cleanTime : column vector
%       Timestamps after removing NaN time entries.
%   observedMask : logical column vector
%       True where the original diameter input contained observed data.

    if nargin < 4
        error('preprocessPupilSignal requires time, diameter, cutoffHz, and sampleRate.');
    end

    parser = inputParser;
    parser.FunctionName = 'preprocessPupilSignal';
    addParameter(parser, 'InterpolationMethod', 'linear');
    addParameter(parser, 'FilterOrder', 2);
    parse(parser, varargin{:});

    interpolationMethod = lower(char(parser.Results.InterpolationMethod));
    filterOrder = parser.Results.FilterOrder;

    if ~strcmp(interpolationMethod, 'linear') && ~strcmp(interpolationMethod, 'spline')
        error('InterpolationMethod must be ''linear'' or ''spline''.');
    end

    time = time(:);
    diameter = diameter(:);

    validTimeMask = ~isnan(time);
    cleanTime = time(validTimeMask);
    cleanDiameter = diameter(validTimeMask);

    filteredDiameter = nan(size(cleanDiameter));
    observedMask = ~isnan(cleanDiameter);

    if isempty(cleanDiameter) || ~any(observedMask)
        filteredDiameter = cleanDiameter;
        return;
    end

    if nnz(observedMask) < 2
        filteredDiameter = cleanDiameter;
        return;
    end

    interpolatedDiameter = interp1( ...
        cleanTime(observedMask), ...
        cleanDiameter(observedMask), ...
        cleanTime, ...
        interpolationMethod);

    nyquistHz = sampleRate / 2;
    normalizedCutoff = cutoffHz / nyquistHz;

    if any(normalizedCutoff <= 0) || any(normalizedCutoff >= 1)
        error('cutoffHz must fall strictly between 0 and the Nyquist frequency.');
    end

    if numel(normalizedCutoff) == 2
        [b, a] = butter(filterOrder, normalizedCutoff, 'bandpass');
    elseif isscalar(normalizedCutoff)
        [b, a] = butter(filterOrder, normalizedCutoff, 'low');
    else
        error('cutoffHz must be a scalar or a two-element vector.');
    end

    filterableMask = ~isnan(interpolatedDiameter);
    filteredDiameter(filterableMask) = filtfilt(b, a, interpolatedDiameter(filterableMask));
end
