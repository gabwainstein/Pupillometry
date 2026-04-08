function diameter = removePupilOutliers(diameter, thresholdStd)
%REMOVEPUPILOUTLIERS Remove large derivative-based pupil outliers.
%   diameter = removePupilOutliers(diameter) marks samples as NaN when the
%   first or second temporal derivative is an extreme outlier.
%
%   diameter = removePupilOutliers(diameter, thresholdStd) uses a custom
%   threshold in standard deviations. The historical scripts used 2.95.

    if nargin < 2 || isempty(thresholdStd)
        thresholdStd = 2.95;
    end

    diameter = diameter(:);

    if numel(diameter) < 3
        return;
    end

    firstDerivative = diff(diameter);
    secondDerivative = diff(diameter, 2);

    firstUpper = nanmean(firstDerivative) + thresholdStd * nanstd(firstDerivative);
    firstLower = nanmean(firstDerivative) - thresholdStd * nanstd(firstDerivative);
    secondUpper = nanmean(secondDerivative) + thresholdStd * nanstd(secondDerivative);
    secondLower = nanmean(secondDerivative) - thresholdStd * nanstd(secondDerivative);

    firstBad = find(firstDerivative < firstLower | firstDerivative > firstUpper) + 1;
    secondBad = find(secondDerivative < secondLower | secondDerivative > secondUpper) + 2;

    diameter(firstBad) = NaN;
    diameter(secondBad) = NaN;
end
