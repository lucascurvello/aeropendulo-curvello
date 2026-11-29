% Troca o ponto decimal por vírgula nos rótulos dos eixos.
function virgula_eixos(fig)

    if nargin < 1, fig = gcf; end
    drawnow;
    eixos = findall(fig, 'Type', 'axes');
    for ax = eixos'
        for eixo = 'XY'
            if strcmp(get(ax, [eixo 'Scale']), 'linear')
                ticks = get(ax, [eixo 'Tick']);
                rotulos = strrep(compose('%g', ticks), '.', ',');
                rotulos = strrep(rotulos, '-', '$-$');
                if ~strcmp(get(ax, 'TickLabelInterpreter'), 'latex')
                    rotulos = strrep(rotulos, '$-$', char(8722));
                end
                set(ax, [eixo 'TickLabel'], rotulos, [eixo 'TickMode'], 'manual');
            end
        end
    end
end
