function [predictions, model] = loc_knn_cls(data, labels, test_data, k)
    % KNN classifier (label is just a name, not numeric)
    labels = round(labels(:, 1)/100)*100 + round(labels(:, 2)/100); %Convert the coordinate xy to a label.
    model = ClassificationKNN.fit(data, labels, 'NumNeighbors', k);
    label_predict = predict(model, test_data);
    predictions = [floor(label_predict/100), label_predict - floor(label_predict/100) * 100]; %Convert the predicted label to the coordinates xy.
    predictions = predictions * 100;
end