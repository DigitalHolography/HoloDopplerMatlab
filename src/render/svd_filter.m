function [H, cov, U] = svd_filter(H, thresh, f1, fs, stride_param, true_mean_correction)

arguments
    H
    thresh
    f1
    fs
    stride_param = 1
    true_mean_correction = false
end

if isempty(stride_param), stride_param = 1; end

[iwidth, iheight, batchSize] = size(H);
Hi = reshape(H, iwidth * iheight, batchSize);

if ~thresh
    thresh = ceil(f1 * batchSize / fs * 2);
end

thresh = max(min(thresh, batchSize), 1);

if true_mean_correction
    meanH = mean(H, 3);
    H = H - meanH;
end

xrange = unique(round(1:stride_param:iwidth));
yrange = unique(round(1:stride_param:iheight));
Hs = reshape(H(xrange, yrange, :), [], batchSize);

cov = Hs' * Hs;
[V, d] = eig((cov + cov') / 2, 'vector');
[~, idx] = sort(d, 'descend');
Vk = V(:, idx(1:thresh));

U = Hi * Vk;
H = reshape(Hi - U * Vk', iwidth, iheight, batchSize);

if true_mean_correction
    H = H + meanH;
end

end
