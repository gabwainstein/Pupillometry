function cleanedDiameter = removeShortValidIslands(diameter, sampleRate, maxInterpolatedSeconds, minRealDataSeconds)
%REMOVESHORTVALIDISLANDS Remove short valid islands between missing segments.
%   cleanedDiameter = removeShortValidIslands( ...
%       diameter, sampleRate, maxInterpolatedSeconds, minRealDataSeconds)
%   removes short patches of apparently valid data when they are surrounded
%   by missing or interpolated segments. It then removes interpolated
%   stretches that exceed the specified maximum duration.

    if nargin < 4
        error('removeShortValidIslands requires diameter, sampleRate, maxInterpolatedSeconds, and minRealDataSeconds.');
    end

    cleanedDiameter = diameter(:);
    missingMask = isnan(cleanedDiameter);

    if ~any(missingMask)
        return;
    end

    minRealSamples = minRealDataSeconds * sampleRate;
    maxInterpolatedSamples = maxInterpolatedSeconds * sampleRate;

    edges = diff([false; missingMask; false]);
    starts = find(edges == 1);
    ends = find(edges == -1) - 1;

    for idx = 1:(numel(starts) - 1)
        gapStart = ends(idx) + 1;
        gapEnd = starts(idx + 1) - 1;

        if gapEnd <= gapStart
            continue;
        end

        gapLength = gapEnd - gapStart + 1;
        leftMissingLength = ends(idx) - starts(idx) + 1;
        rightMissingLength = ends(idx + 1) - starts(idx + 1) + 1;
        surroundingMissingLength = leftMissingLength + rightMissingLength;

        if gapLength < (surroundingMissingLength / 4) || gapLength < minRealSamples
            cleanedDiameter(gapStart:gapEnd) = NaN;
        end
    end

    updatedMissingMask = isnan(cleanedDiameter);
    edges = diff([false; updatedMissingMask; false]);
    starts = find(edges == 1);
    ends = find(edges == -1) - 1;

    for idx = 1:numel(starts)
        segmentLength = ends(idx) - starts(idx) + 1;
        if segmentLength > maxInterpolatedSamples
            cleanedDiameter(starts(idx):ends(idx)) = NaN;
        end
    end
end
