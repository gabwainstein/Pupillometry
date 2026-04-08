function [diameter, removedIntervals] = dropLongInterpolatedSegments(diameter, maxInterpolatedMs, observedMask, sampleRate)
%DROPLONGINTERPOLATEDSEGMENTS Remove overly long interpolated stretches.
%   [diameter, removedIntervals] = dropLongInterpolatedSegments( ...
%       diameter, maxInterpolatedMs, observedMask, sampleRate)
%   uses a logical mask of originally observed samples to identify segments
%   that were filled by interpolation. Any interpolated segment at or above
%   the duration threshold is replaced with NaN.
%
%   removedIntervals is an N-by-3 matrix:
%   [startIndex, endIndex, segmentLengthSamples]

    if nargin < 4
        error('dropLongInterpolatedSegments requires diameter, maxInterpolatedMs, observedMask, and sampleRate.');
    end

    diameter = diameter(:);
    observedMask = logical(observedMask(:));
    removedIntervals = [];

    if isempty(diameter) || isempty(observedMask) || numel(diameter) ~= numel(observedMask)
        error('diameter and observedMask must be vectors of equal length.');
    end

    if all(observedMask) || ~any(observedMask)
        return;
    end

    interpolatedMask = ~observedMask;
    edges = diff([false; interpolatedMask; false]);
    starts = find(edges == 1);
    ends = find(edges == -1) - 1;
    durations = ends - starts + 1;

    maxInterpolatedSamples = round(maxInterpolatedMs * sampleRate / 1000);
    keepMask = durations >= maxInterpolatedSamples;

    starts = starts(keepMask);
    ends = ends(keepMask);
    durations = durations(keepMask);

    if isempty(starts)
        return;
    end

    removedIntervals = [starts, ends, durations];
    for idx = 1:size(removedIntervals, 1)
        diameter(removedIntervals(idx, 1):removedIntervals(idx, 2)) = NaN;
    end
end
