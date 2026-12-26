function result=score_submission(folder)
% Preview only. Review the 240 expected files first, then replay them.
setup_evopinns();
[~,p]=preview_config(1);
names=cell(12,p.runs);
for id=1:12
    for trial=1:p.runs
        names{id,trial}=sprintf('A%02d_R%02d.csv',id,trial);
    end
end
files=dir(fullfile(folder,'*.csv'));
assert(isequal(sort({files.name}.'),sort(names(:))), ...
    'EvoPINNs:Missing','Expected exactly A01_R01.csv through A12_R20.csv.');
values=nan(size(names)); status=cell(size(names));
for id=1:12
    for trial=1:p.runs
        [values(id,trial),status{id,trial}]=check_run(fullfile(folder,names{id,trial}),id,trial);
    end
end
[score,byTask]=aggregate_scores(values);
result=struct('version',p.version,'preview',true,'score',score,'meanHV',byTask,...
    'stdHV',std(values,0,2),'HV',values,'status',{status});
fprintf('Preview only: %.8f / 100. Invalid runs: %d. FE compliance requires separate review.\n', ...
    score,nnz(~strcmp(status,'verified')));
end
