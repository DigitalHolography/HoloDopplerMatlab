function [w, sigma, h1, h2] = gaussian_width(SH, fs, batchSize)
%GAUSSIAN_WIDTH Largeur intrinsèque d'une gaussienne aliasée.
%
% Modèle : S(f) = A * Gperiodique(f; mu, sigma, fs) + C
%
% Entrées :
%   SH        : [Nx, Ny, batchSize], ordre fftfreq(batchSize, 1/fs)
%   fs        : fréquence d'échantillonnage
%   batchSize : nombre de bins (>= 5)
%
% Sorties (Nx x Ny) :
%   w     : FWHM gaussienne intrinsèque
%   sigma : écart-type gaussien (NaN si estimation invalide)
%   h1,h2 : modules des harmoniques de Fourier 1 et 2
%
% Estimateur (A, mu et C s'éliminent) :
%   sigma = fs/(pi*sqrt(6)) * sqrt(log(h1/h2)),  w = 2*sqrt(2*log(2))*sigma
% Requiert : fftfreq
arguments
    SH {mustBeNumeric}
    fs (1, 1) double {mustBeFinite, mustBePositive}
    batchSize (1, 1) double {mustBeInteger, mustBeGreaterThanOrEqual(batchSize, 5)}
end

assert(ndims(SH) <= 3 && size(SH, 3) == batchSize, ...
    'gaussian_width:InvalidSize', 'SH doit être [Nx, Ny, batchSize].');

[Nx, Ny, ~] = size(SH);
S = reshape(double(abs(SH)), Nx * Ny, batchSize); % [Nx*Ny, batchSize]
f = double(fftfreq(batchSize, 1 / fs));
f = f(:); % [batchSize, 1]

% Harmoniques 1 et 2 : un seul produit matriciel [Nx*Ny, B] * [B, 2]
H = S * exp(-2i * pi * f / fs * [1, 2]); % [Nx*Ny, 2]
h1 = abs(H(:, 1));
h2 = abs(H(:, 2));

% Seuil d'arrondi numérique (pas un seuil de bruit de mesure)
tol = 100 * eps * sum(S, 2);
valid = h2 > tol & h1 > h2; % implique h1 > tol, spectre > 0

sigma = nan(Nx * Ny, 1);
sigma(valid) = fs / (pi * sqrt(6)) * sqrt(log(h1(valid) ./ h2(valid)));

sigma = reshape(sigma, Nx, Ny);
h1 = reshape(h1, Nx, Ny);
h2 = reshape(h2, Nx, Ny);
w = 2 * sqrt(2 * log(2)) * sigma;
end
