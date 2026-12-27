function file=export_audit(name,id,trial)
% Entrant side only: export one requested run from your own private archive.
root=setup_evopinns();
name=char(name);assert(isvarname(name));
[t,p]=preview_config(id);
validateattributes(trial,{'double'},{'scalar','integer','>=',1,'<=',p.runs});
folder=fullfile(root,'Results',name);
stem=sprintf('A%02d_R%02d',id,trial);
R=read_record(fullfile(folder,'Submission',[stem '.mat']));
verify_record(R,t,p,trial,name);
A=load(fullfile(folder,'LocalArchive',[stem '.mat']),'X','F');
assert(isequal(R.Final(:,2:end),A.F) && isequal(R.SolutionDigest,keyRows(A.X,A.F)), ...
    'Archive and submission disagree.');
out=fullfile(folder,'Audit');
if ~isfolder(out);mkdir(out);end
file=fullfile(out,[stem '.csv']);
write_run(file,id,trial,A.X,A.F);
end
