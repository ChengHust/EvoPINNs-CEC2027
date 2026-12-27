function [task,p]=preview_config(id)
% All public settings are versioned together in protocol.json.
validateattributes(id,{'double'},{'scalar','integer','>=',1,'<=',12});
p=jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')),'protocol.json')));
assert(strcmp(p.version,'preview-0.2-rc2') && p.runs==20 && p.maxFE==300000 && ...
    isequal(p.checkpoints(:)',[100 15000:15000:300000]) && ...
    p.N==100 && p.maxReturned==100 && numel(p.tasks)==12);
task=p.tasks(id);
assert(task.id==id && ismember(task.M,[2 3]) && numel(task.hvInput)==task.M);
task.hvInput=reshape(task.hvInput,1,[]);
end
