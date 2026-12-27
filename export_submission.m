function file=export_submission(name,folder,src)
% Build a fresh ZIP from a strict allowlist. Never archive the results root.
root=setup_evopinns();
if isa(name,'function_handle');name=func2str(name);end
name=char(name);assert(isvarname(name));
if nargin<2;folder=fullfile(root,'Results',name);end
if nargin<3;src=fullfile(root,'Entries',name);end
stage=tempname; mkdir(stage); guard=onCleanup(@()rmdir(stage,'s'));
out=fullfile(stage,'Submission'); mkdir(out);
[~,p]=preview_config(1);
for id=1:numel(p.tasks)
    t=preview_config(id);
    for trial=1:p.runs
        leaf=sprintf('A%02d_R%02d.mat',id,trial);
        path=fullfile(folder,'Submission',leaf);
        verify_record(read_record(path),t,p,trial,name);
        assert(isfile(fullfile(folder,'LocalArchive',leaf)), ...
            'Keep the local archive for %s.',leaf);
        copyfile(path,fullfile(out,leaf));
    end
end
parts={'Submission'};
if isfolder(src)
    files=dir(fullfile(src,'*.m'));
    assert(ismember([name '.m'],{files.name}),'Missing entry class.');
    dest=fullfile(stage,'Algorithm');mkdir(dest);
    for k=1:numel(files)
        copyfile(fullfile(src,files(k).name),dest);
    end
    parts{end+1}='Algorithm';
    if isfile(fullfile(src,'Description.pdf'))
        copyfile(fullfile(src,'Description.pdf'),stage);
        parts{end+1}='Description.pdf';
    end
else
    assert(ismember(name,{'ExampleSearch','NSGAII'}),'Missing entry source folder.');
end
tmp=fullfile(stage,[name '.zip']);
zip(tmp,parts,stage);
report=CheckSubmission(tmp);
assert(report.invalid==0 && strcmp(report.algorithm,name));
file=fullfile(folder,[name '.zip']);
[ok,msg]=movefile(tmp,file,'f');assert(ok,msg);
info=dir(file);
fprintf('Practice ZIP: %s (%.2f MB). Keep LocalArchive private.\n',file,info.bytes/1e6);
end
