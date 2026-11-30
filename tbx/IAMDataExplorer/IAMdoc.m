function IAMdoc()
%IAMDOC open the IAM Data Explorer documentation

% Copyright 2026 The MathWorks, Inc.

index = fullfile(fileparts(fileparts(mfilename('fullpath'))), "doc", "index.html");
open(index)

end