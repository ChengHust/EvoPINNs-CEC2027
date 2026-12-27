function archive=ExperimentRun(algorithm)
% Edit the default handle or call ExperimentRun(@MyAlgorithm).
% Full suite: 240 runs. For a single run, use run_competition instead.
if nargin==0;algorithm=@ExampleSearch;end
root=setup_evopinns();
name=func2str(algorithm);
assert(isvarname(name));
src=fullfile(root,'Entries',name);
if isfolder(src);addpath(src);end
if ~ismember(name,{'NSGAII','ExampleSearch'})
    assert(strcmpi(which(name),fullfile(src,[name '.m'])), ...
        'Put the algorithm class and .m helpers in Entries/%s/.',name);
end
[~,p]=preview_config(1);
for id=1:numel(p.tasks)
    for trial=1:p.runs
        run_competition(algorithm,id,trial);
    end
end
archive=export_submission(name);
end
