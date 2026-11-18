function exportLabReport(targetContainer, outFilePath)
% EXPORTLABREPORT Exports the GUI report panel or UIFigure to PDF or PNG.
%   Maintained by: Kael Chiong (Backend & QA Lead)

    if isempty(outFilePath)
        error('Export:InvalidPath', 'No output file path specified.');
    end
    exportgraphics(targetContainer, outFilePath, 'Resolution', 200);
end
