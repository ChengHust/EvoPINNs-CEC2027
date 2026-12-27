function check_checkpoints()
% Synthetic queries only. No benchmark task, solver or training.
setup_evopinns();
[t,p]=preview_config(1);
assert(p.maxFE==300000 && isequal(p.checkpoints(:)',[100 15000:15000:300000]));
tmp=tempname; mkdir(tmp); guard=onCleanup(@()rmdir(tmp,'s'));
p.checkpoints=[2 5 7];p.maxFE=7;
F=[3 2;2 3;4 4;1 2;2 3;0 1;3 3];
H=repmat(uint8((1:7)'),1,32); H(5,:)=H(2,:);
a=CheckpointLog(t,p,1,'Demo',fullfile(tmp,'progress.mat'));
b=CheckpointLog(t,p,1,'Demo','');
a.record(F(1:6,:),H(1:6,:));
assert(isfile(fullfile(tmp,'progress.mat')) && size(a.Rows,1)==2);
a.record(F(7,:),H(7,:));
b.record(F,H);
assert(isequal(a.Chain,b.Chain) && isequal(a.Rows(:,1),[2;5;7]));
for j=1:3
    n=p.checkpoints(j);
    assert(abs(a.Rows(j,3)-previewHV(F(1:n,:),t.hvInput))<1e-12);
end
R=a.result(F(6,:),6,H(6,:));
file=fullfile(tmp,'demo.mat');
write_record(file,R);
S=read_record(file);
assert(isequaln(S,R));
native=load(file,'-mat');
assert(isequal(native.Final,S.Final) && isequal(native.Chain,S.Chain));
verify_record(S,t,p,1,'Demo');
bad=S;bad.Checkpoint(2,1)=6;
reject(@()verify_record(bad,t,p,1,'Demo'));
bad=S;bad.Chain(2,1)=bitxor(S.Chain(2,1),uint8(1));
reject(@()verify_record(bad,t,p,1,'Demo'));
reject(@()verify_record(S,t,p,2,'Demo'));
reject(@()read_record(fullfile(tmp,'progress.mat')));
fprintf('PASS: checkpoint boundaries, cumulative HV, numeric record, corruption and run ID.\n');
end
function reject(f)
try
    f();
catch
    return
end
error('Test expected rejection.');
end
