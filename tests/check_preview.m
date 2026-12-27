function check_preview()
% No optimization. Three A11 objective checks including two replays.
setup_evopinns();
for id=1:12
    task=preview_config(id);
    b=EvoTask(id);
    assert(b.D==task.D && b.M==task.M && b.maxFE==300000 && b.FE==0);
    if id==6; assert(isequal(task.hvInput,[1.2e8 0.5 0.75])); end
end
b=EvoTask(11);
assert(abs(previewHV([5 11],[10 20])-0.5*(1-5/11))<1e-13);
assert(abs(previewHV([0 0 0;1 2 3;0 0 0],[1 1 1])-1)<1e-12);
assert(isequal(frontRows([1 2;1 2;1 3;2 1]),[1;4]));
assert(aggregate_scores(0.5*ones(12,20))==50);
a=ones(12,20);a(1,:)=0;assert(abs(aggregate_scores(a)-100*11/12)<1e-12);
assert(abs(previewHV([55,3],[1,1]))<1e-13);
denied(@()b.CalGrad(1),'EvoPINNs:Query');
denied(@()b.CalObj(1),'EvoPINNs:Query');
b.maxFE=120;denied(@()b.Evaluation(zeros(1,b.D)),'EvoPINNs:Budget');b.maxFE=300000;
x=zeros(1,b.D); y=b.Evaluation(x);f=y.objs;
assert(isequal(f,[1 0 0]) && b.hasPairs(x,f) && ~b.hasPairs(x+0.01,f));
denied(@()b.finish(x,f),'EvoPINNs:Incomplete');
folder=tempname; mkdir(folder);
file=fullfile(folder,'A11_R01.csv');
write_run(file,11,1,x,f);
[hv,why]=check_run(file,11,1);
assert(strcmp(why,'verified') && abs(hv-0.17355371900826444)<1e-11);
file2=fullfile(folder,'mismatch.csv');write_run(file2,11,1,x,f+0.1);
[hv,why]=check_run(file2,11,1);assert(hv==0 && contains(why,'mismatch'));
assert(check_run(file,11,2)==0);
denied(@()score_submission(folder),'EvoPINNs:Missing');
delete(file);delete(file2);rmdir(folder);
fprintf('PASS: 12 tasks, counters, pair binding, normalized HV, CSV verification and aggregation.\n');
end
function denied(fn,code)
try
    fn();
catch err
    if strcmp(err.identifier,code); return;end
    rethrow(err);
end
error('Missing rejection.');
end
