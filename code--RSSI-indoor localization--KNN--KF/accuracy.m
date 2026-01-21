function acc = accuracy( predictions, labels )
%Calculate positioning error
%Labels are the actual position trajectories, predictions are the estimated position trajectories.
    acc = mean(sqrt(sum((predictions - labels).^2, 2)));
end