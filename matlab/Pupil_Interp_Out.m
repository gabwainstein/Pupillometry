function [Diam, Inter2] = Pupil_Interp_Out(Diam, Dat_Out, Interp, freq)
%PUPIL_INTERP_OUT Backward-compatible wrapper for dropLongInterpolatedSegments.
%   The original function sometimes returned the input interpolation mask
%   rather than an interval table in degenerate cases. This wrapper keeps
%   that behavior.

    if sum(Interp) ~= 0 && sum(Interp) ~= length(Interp)
        [Diam, Inter2] = dropLongInterpolatedSegments(Diam, Dat_Out, Interp, freq);
    else
        Inter2 = Interp;
    end
end
