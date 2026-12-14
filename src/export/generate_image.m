function [video_avg] = generate_image(video, output_path, name, opt)

arguments
    video
    output_path
    name
    opt.disk_ratio (1, 1) double {mustBePositive} = 0.9
    opt.percentiles (1, 2) double = [0.01, 99.99]
end

[~, output_dirname] = fileparts(output_path);
output_filename = sprintf('%s_%s.png', output_dirname, name);

[H_in, W_in, C, T] = size(video);
video_avg = zeros(2 * H_in - 1, 2 * W_in - 1, C);
interp_tmp = zeros(size(video_avg));

for pp = 1:T

    for mm = 1:C
        interp_tmp(:, :, mm) = interp2(video(:, :, mm, pp), 1);
    end

    video_avg = video_avg + interp_tmp;
end

% Masque du diaphragme : diskMask(numX, numY, D) -> [H, W]
[H, W, ~] = size(video_avg);
mask = diskMask(W, H, opt.disk_ratio);

% Étirement du contraste calculé uniquement à l'intérieur du masque
for mm = 1:C
    ch = video_avg(:, :, mm);
    vals = ch(mask);
    bounds = prctile(vals, opt.percentiles);
    lo = bounds(1);
    hi = bounds(2);

    if hi > lo
        ch = (ch - lo) ./ (hi - lo);
        video_avg(:, :, mm) = min(max(ch, 0), 1);
    else
        video_avg(:, :, mm) = zeros(H, W);
    end

end

png_dir = fullfile(output_path, 'png');

if ~exist(png_dir, 'dir')
    mkdir(png_dir);
end

imwrite(video_avg, fullfile(png_dir, output_filename));
end
