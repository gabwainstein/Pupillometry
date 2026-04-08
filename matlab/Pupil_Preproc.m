function [Diam2, Time, g] = Pupil_Preproc(Time, Diam, filt, freq)
%PUPIL_PREPROC Backward-compatible wrapper for preprocessPupilSignal.
%   This preserves the original function name while delegating to the
%   cleaned implementation.

    [Diam2, Time, g] = preprocessPupilSignal(Time, Diam, filt, freq);
end
