# Pupillometry

Small MATLAB utilities for preprocessing pupil diameter time series.

This repository consolidates a set of older MATLAB scripts into a cleaner,
documented layout while keeping compatibility with the original function names.

## Contents

- `matlab/preprocessPupilSignal.m`
  - Interpolate missing pupil samples and apply a Butterworth filter.
- `matlab/maskBlinks.m`
  - Replace blink periods with `NaN`, optionally padding each blink with a
    margin.
- `matlab/removePupilOutliers.m`
  - Remove large first- and second-derivative outliers.
- `matlab/dropLongInterpolatedSegments.m`
  - Remove segments that were reconstructed by interpolation for too long.
- `matlab/removeShortValidIslands.m`
  - Remove short islands of valid data surrounded by missing/interpolated data.
- `matlab/*.m` wrappers
  - Compatibility wrappers for the original function names:
    `Pupil_Preproc`, `BlinksOut`, `Pupil_Interp_Out`, `IslandsPupilData`,
    and `outliers_out`.

## Why this version

The original source folder contained:

- duplicate `Pupil_Preproc` variants
- inconsistent naming
- minimal inline documentation
- a few behaviors that were only implicit in the code

This repo keeps the same core logic, but makes it easier to read and reuse by:

- using descriptive function names
- documenting inputs, outputs, and assumptions
- preserving the original entry points through wrappers
- exposing interpolation and filtering choices more clearly

## Quick start

Add the MATLAB folder to your path:

```matlab
addpath('matlab');
```

Example workflow:

```matlab
diameter = maskBlinks(diameter, 100, 50, sampleRate);
diameter = removePupilOutliers(diameter);
[diameter, time, observedMask] = preprocessPupilSignal(time, diameter, [0.01 4], sampleRate);
[diameter, longInterpolatedSegments] = dropLongInterpolatedSegments(diameter, 250, observedMask, sampleRate);
diameter = removeShortValidIslands(diameter, sampleRate, 0.25, 0.10);
```

## Core functions

### `preprocessPupilSignal`

Interpolates missing samples and applies either:

- a low-pass filter when `cutoffHz` is a scalar
- a band-pass filter when `cutoffHz` is a two-element vector `[low high]`

Optional name-value pairs:

- `'InterpolationMethod'`: `'linear'` (default) or `'spline'`
- `'FilterOrder'`: Butterworth filter order, default `2`

### `maskBlinks`

Treats zeros and `NaN`s as blink samples. Long blink periods receive a full
padding margin, while very short events receive a smaller fixed expansion so
that obvious artifacts do not erase too much surrounding data.

### `dropLongInterpolatedSegments`

The original workflow tracked which samples were observed directly and which
were reconstructed by interpolation. This function uses that mask to remove
interpolated stretches that exceed a duration threshold.

## Compatibility mapping

- `Pupil_Preproc` -> `preprocessPupilSignal`
- `BlinksOut` -> `maskBlinks`
- `outliers_out` -> `removePupilOutliers`
- `Pupil_Interp_Out` -> `dropLongInterpolatedSegments`
- `IslandsPupilData` -> `removeShortValidIslands`

## Notes

- These functions expect vectors and return column vectors.
- The filtering code uses MATLAB's Signal Processing Toolbox functions
  `butter` and `filtfilt`.
- The duplicate historical `Pupil_Preproc` files were folded into one cleaner
  implementation. If you want spline interpolation, use:

```matlab
[diameter, time, observedMask] = preprocessPupilSignal( ...
    time, diameter, [0.01 4], sampleRate, ...
    'InterpolationMethod', 'spline');
```
