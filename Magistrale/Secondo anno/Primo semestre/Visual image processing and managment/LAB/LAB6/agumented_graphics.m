% Crea la cartella 'output' se non esiste
if ~exist('output', 'dir')
    mkdir('output');
end

tutti_dati = {
    [58.00, 68.00; 67.67, 76.00; 90.67, 92.67], 'SimplicityDB - 1-NN Classification using AlexNet', 'simplicity.png';
    [81.57, 83.01; 83.97, 84.62; 81.73, 83.17], 'Chest X-Ray - 1-NN Classification using AlexNet',  'chest_xray.png'
};

for i = 1:2
    dati   = tutti_dati{i, 1};
    titolo = tutti_dati{i, 2};
    file   = fullfile('output', tutti_dati{i, 3}); % Percorso: output/nomefile.png

    figure('Color', 'w');
    b = bar(dati);

    % Numeri sopra le barre (in nero)
    text(b(1).XEndPoints, b(1).YEndPoints + 1.5, string(dati(:,1)) + "%", 'HorizontalAlignment', 'center', 'Color', 'k');
    text(b(2).XEndPoints, b(2).YEndPoints + 1.5, string(dati(:,2)) + "%", 'HorizontalAlignment', 'center', 'Color', 'k');

    % Stile ed etichette
    xticklabels({'conv2', 'conv5', 'fc7'});
    xlabel('AlexNet layer');
    ylabel('Accuracy (%)');
    title(titolo, 'Color', 'k');
    legend('Unnormalized', 'Normalized', 'Location', 'northwest', 'TextColor', 'k', 'Color', 'w');
    ylim([0 105]);
    grid on;

    % Sfondo bianco e assi/testi neri
    ax = gca;
    ax.Color  = 'w';
    ax.XColor = 'k';
    ax.YColor = 'k';

    % Salva in output/*.png
    exportgraphics(gcf, file, 'Resolution', 300);
end