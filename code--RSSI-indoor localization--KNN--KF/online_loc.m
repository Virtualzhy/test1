function predictions = online_loc(offline_rss, offline_location, online_rss)
%Analog online positioning
%Offline_location and offline_rss are offline fingerprint libraries, each set of fingerprints
%Online_rss is online RSS, one for each RSS
    predictions = zeros(size(online_rss, 1), size(offline_location, 2));
    % KNN classifier (label is just the name, as the label of the grid, not as a numeric value)
    k = 40;
    predictions = loc_knn_cls(offline_rss, offline_location, online_rss, k);
end