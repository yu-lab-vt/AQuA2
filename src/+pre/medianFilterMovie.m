function [dat,minValue,maxValue] = medianFilterMovie(dat,radius,minValue,maxValue)
%MEDIANFILTERMOVIE Filter each spatial slice and update its intensity scale.
    if ~(radius > 0)
        return;
    end

    windowSize = 2*radius + 1;
    for tt = 1:size(dat,4)
        for ll = 1:size(dat,3)
            dat(:,:,ll,tt) = medfilt2(dat(:,:,ll,tt),[windowSize,windowSize]);
        end
    end

    filteredMin = min(dat(:));
    filteredMax = max(dat(:));
    intensityRange = maxValue - minValue;
    maxValue = minValue + intensityRange*filteredMax;
    minValue = minValue + intensityRange*filteredMin;
    if filteredMax > filteredMin
        dat = (dat - filteredMin)/(filteredMax - filteredMin);
    else
        dat(:) = 0;
    end
end
