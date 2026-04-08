function [Diam, BlinkInd] = BlinksOut(Diam, marg, BLength, freq)
%BLINKSOUT Backward-compatible wrapper for maskBlinks.

    [Diam, BlinkInd] = maskBlinks(Diam, marg, BLength, freq);
end
