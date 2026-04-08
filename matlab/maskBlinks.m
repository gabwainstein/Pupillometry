function [diameter, blinkIntervals] = maskBlinks(diameter, marginMs, minBlinkMs, sampleRate)
%MASKBLINKS Replace blink samples and their margins with NaN.
%   [diameter, blinkIntervals] = maskBlinks(diameter, marginMs, minBlinkMs, sampleRate)
%   treats zeros and NaNs as blink samples. Long blink segments are expanded
%   by marginMs on both sides. Very short events are expanded by 2 samples on
%   each side to avoid deleting too much surrounding data.
%
%   blinkIntervals is an N-by-3 matrix:
%   [startIndex, endIndex, usedFullMargin]

    if nargin < 4
        error('maskBlinks requires diameter, marginMs, minBlinkMs, and sampleRate.');
    end

    diameter = diameter(:);
    blinkMask = diameter == 0 | isnan(diameter);
    blinkIntervals = [];

    if isempty(diameter) || ~any(blinkMask)
        return;
    end

    edges = diff([false; blinkMask; false]);
    starts = find(edges == 1);
    ends = find(edges == -1) - 1;
    durations = ends - starts + 1;

    marginSamples = round(marginMs * sampleRate / 1000);
    minBlinkSamples = round(minBlinkMs * sampleRate / 1000);

    blinkIntervals = zeros(numel(starts), 3);
    for idx = 1:numel(starts)
        if durations(idx) >= minBlinkSamples
            expandBy = marginSamples;
            usedFullMargin = 1;
        else
            expandBy = 2;
            usedFullMargin = 0;
        end

        blinkIntervals(idx, 1) = max(1, starts(idx) - expandBy);
        blinkIntervals(idx, 2) = min(numel(diameter), ends(idx) + expandBy);
        blinkIntervals(idx, 3) = usedFullMargin;
    end

    blinkIntervals = sortrows(blinkIntervals, 1);
    mergedIntervals = blinkIntervals(1, :);

    for idx = 2:size(blinkIntervals, 1)
        currentInterval = blinkIntervals(idx, :);
        if currentInterval(1) <= mergedIntervals(end, 2)
            mergedIntervals(end, 2) = max(mergedIntervals(end, 2), currentInterval(2));
            mergedIntervals(end, 3) = max(mergedIntervals(end, 3), currentInterval(3));
        else
            mergedIntervals(end + 1, :) = currentInterval; %#ok<AGROW>
        end
    end

    blinkIntervals = mergedIntervals;

    for idx = 1:size(blinkIntervals, 1)
        diameter(blinkIntervals(idx, 1):blinkIntervals(idx, 2)) = NaN;
    end
end
