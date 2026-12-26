function [file,hv]=run_competition(algorithm,id,trial,folder)
% Explicit single-run entry. Never starts a complete suite on its own.
root=setup_evopinns();
assert(isa(algorithm,'function_handle'),'Supply a PlatEMO constructor, e.g. @NSGAII.');
[task,p]=preview_config(id);
validateattributes(trial,{'double'},{'scalar','integer','>=',1,'<=',p.runs});
assert(maxNumCompThreads==1,'Launch MATLAB with -singleCompThread.');
if nargin<4;folder=fullfile(root,'Results',func2str(algorithm));end
file=fullfile(folder,sprintf('A%02d_R%02d.csv',id,trial));
assert(~isfile(file) && ~isfile([file '.partial']),'Output already exists. Select a new folder.');
if ~isfolder(folder);mkdir(folder);end
old=rng; restore=onCleanup(@()rng(old));
problem=EvoTask(id);
seed=20270000+100*id+trial;
rng(seed,'twister');
a=algorithm('run',trial,'save',1,'outputFcn',@(~,~)[]);
assert(isa(a,'ALGORITHM'));
a.Solve(problem);
assert(a.result{end,1}==p.maxFE);
pop=a.result{end,2};
X=pop.decs; F=pop.objs;
problem.finish(X,F);
chosen=frontRows(F);
X=X(chosen,:); F=F(chosen,:);
hv=previewHV(F,task.hvInput);
write_run(file,id,trial,X,F);
fprintf('Preview %s A%02d R%02d, seed %d, %d FE, HV %.12g\n',func2str(algorithm),id,trial,seed,problem.FE,hv);
end
