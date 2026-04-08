function cleaned_pupil = IslandsPupilData(pupil, sampling_rate, max_interp_seconds, min_real_data)
%ISLANDSPUPILDATA Backward-compatible wrapper for removeShortValidIslands.

    cleaned_pupil = removeShortValidIslands( ...
        pupil, sampling_rate, max_interp_seconds, min_real_data);
end
