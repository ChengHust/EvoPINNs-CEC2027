function [hv,reason]=check_run(file,id,trial,record)
% Replay a numeric CSV on a clean evaluator. Do not execute participant code.
[task,p]=preview_config(id);
validateattributes(trial,{'double'},{'scalar','integer','>=',1,'<=',p.runs});
assert(isfile(file),'EvoPINNs:Missing','Missing file: %s',file);
hv=0; reason='invalid or empty file';
info=dir(file);
if info.bytes==0 || info.bytes>p.maxReturned*(task.D+task.M+4)*32; return; end
fid=fopen(file,'rt'); assert(fid>=0); guard=onCleanup(@()fclose(fid));
X=zeros(p.maxReturned,task.D); F=zeros(p.maxReturned,task.M); n=0;
while true
    line=fgetl(fid);
    if ~ischar(line);break;end
    if n>=p.maxReturned || isempty(line) || any(~ismember(line,'0123456789+-.eE,'));return;end
    if nnz(line==',')~=task.D+task.M+3;return;end
    [v,count,~,next]=sscanf([line ','],'%f,');
    if count~=task.D+task.M+4 || next~=numel(line)+2 || any(~isfinite(v));return;end
    if ~isequal(v(1:4).',[id trial 20270000+100*id+trial p.maxFE]);return;end
    n=n+1;
    X(n,:)=v(5:4+task.D).'; F(n,:)=v(5+task.D:end).';
end
clear guard
if n==0;return;end
X=X(1:n,:); F=F(1:n,:);
if any(abs(X)>1,'all') || any(F<0 | F>=1e30,'all'); reason='out of bounds or penalty';return;end
if nargin==4
    R=read_record(record);
    verify_record(R,task,p,trial,char(R.Algorithm));
    if ~isequal(R.Final(:,2:end),F) || ~isequal(R.SolutionDigest,keyRows(X,F))
        reason='does not match submitted record';return
    end
end
% Setup failures are fatal, never counted as a team's zero.
fresh=EvoTask(id);
checked=fresh.Evaluation(X);
G=checked.objs;
if any(G>=1e30,'all') || any(abs(F-G)>1e-12+1e-11*abs(G),'all')
    reason='objective mismatch or penalty';return;
end
hv=previewHV(G(frontRows(G),:),task.hvInput);
reason='verified';
end
