function [file,hv]=run_competition(algorithm,id,trial,folder)
% Explicit single-run entry. Never starts a complete suite on its own.
root=setup_evopinns();
assert(isa(algorithm,'function_handle'),'Supply a PlatEMO constructor, e.g. @NSGAII.');
[task,p]=preview_config(id);
validateattributes(trial,{'double'},{'scalar','integer','>=',1,'<=',p.runs});
assert(maxNumCompThreads==1,'Launch MATLAB with -singleCompThread.');
if nargin<4;folder=fullfile(root,'Results',func2str(algorithm));end
name=func2str(algorithm);
assert(isvarname(name),'Supply a named algorithm class.');
out=fullfile(folder,'Submission'); local=fullfile(folder,'LocalArchive');
if ~isfolder(out);mkdir(out);end
if ~isfolder(local);mkdir(local);end
stem=sprintf('A%02d_R%02d',id,trial);
file=fullfile(out,[stem '.mat']);
archive=fullfile(local,[stem '.mat']);
progress=fullfile(local,[stem '.progress.mat']);
if isfile(file)
    assert(isfile(archive),'Missing local archive. Restore it or use a fresh folder.');
    hv=verify_record(read_record(file),task,p,trial,name);
    fprintf('Skipping completed %s %s.\n',name,stem);
    return
end
old=rng; restore=onCleanup(@()rng(old));
problem=EvoTask(id,trial,name,progress);
seed=20270000+100*id+trial;
rng(seed,'twister');
a=algorithm('run',trial,'save',1,'outputFcn',@(~,~)[]);
assert(isa(a,'ALGORITHM'));
a.Solve(problem);
assert(a.result{end,1}==p.maxFE);
pop=a.result{end,2};
X=pop.decs; F=pop.objs;
R=problem.finish(X,F);
chosen=frontRows(F);
X=X(chosen,:); F=F(chosen,:);
hv=verify_record(R,task,p,trial,name);
tmp=[archive '.partial.mat'];
save(tmp,'X','F','-v7');
[ok,msg]=movefile(tmp,archive,'f');assert(ok,msg);
write_record(file,R);
fprintf('Preview %s A%02d R%02d, seed %d, %d FE, HV %.12g\n',func2str(algorithm),id,trial,seed,problem.FE,hv);
end
