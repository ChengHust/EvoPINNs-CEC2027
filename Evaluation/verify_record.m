function hv=verify_record(R,t,p,trial,algorithm)
% Structural checks and provisional scoring only. Original X stays with entrants.
meta=[t.id trial 20270000+100*t.id+trial p.N t.D t.M p.maxFE];
assert(isequal(R.Version,uint8(p.version)) && isequal(R.Algorithm,uint8(algorithm)));
assert(isvarname(algorithm) && isequal(size(R.Info),[1 10]) && ...
    isequal(R.Info(1:8),[meta p.maxFE]));
C=R.Checkpoint; n=numel(p.checkpoints); m=t.M;
assert(isequal(size(C),[n 5+3*m]) && isequal(C(:,1),p.checkpoints(:)));
assert(all(C>=0,'all') && all(diff(C(:,2))>=0) && C(end,2)<=R.Info(9));
assert(all(diff(C(:,3))>=-1e-10) && all(C(:,3)<=1+1e-10));
assert(all(C(:,4:5)>=1 & C(:,4:5)==floor(C(:,4:5)),'all') && ...
    all(C(:,4)<=C(:,1)) && all(C(:,5)<=diff([0;C(:,1)])));
mins=C(:,6:5+m);
assert(all(diff(mins)<=0,'all') && all(mins<=C(:,6+m:5+2*m)*(1+1e-10)+1e-12,'all'));
assert(isa(R.Block,'uint8') && isequal(size(R.Block),[n 32]) && ...
    isa(R.Chain,'uint8') && isequal(size(R.Chain),[n 32]));
prev=record_hash(R.Version,R.Algorithm,meta);
for k=1:n
    prev=record_hash(prev,R.Block(k,:),C(k,1),C(k,3:end));
    assert(isequal(prev,R.Chain(k,:)),'Inconsistent checkpoint chain.');
end
L=size(R.Final,1);
assert(L>=1 && L<=p.maxReturned && size(R.Final,2)==m+1 && ...
    isa(R.SolutionDigest,'uint8') && isequal(size(R.SolutionDigest),[L 32]));
ids=R.Final(:,1); F=R.Final(:,2:end);
assert(numel(unique(ids))==L && all(ids==floor(ids) & ids>=1 & ids<=p.maxFE));
assert(all(F>=mins(end,:) & F<1e30,'all') && numel(frontRows(F))==L);
assert(isequal(R.Seal,record_hash(prev,R.Info,R.Final,R.SolutionDigest)));
hv=previewHV(F,t.hvInput);
assert(abs(R.Info(end)-hv)<1e-10 && hv<=C(end,3)+1e-10);
end
