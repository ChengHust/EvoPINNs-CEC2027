function R=read_record(file)
% Read bounded numeric Level-4 MAT matrices, never deserialize participant objects.
s=dir(file);
assert(isscalar(s) && ~s.isdir && s.bytes>0 && s.bytes<=65536);
fid=fopen(file,'rb','ieee-le');assert(fid>=0);
guard=onCleanup(@()fclose(fid));
names={'Version','Algorithm','Info','Checkpoint','Block','Chain','Final','SolutionDigest','Seal'};
R=struct();
for i=1:numel(names)
    h=fread(fid,5,'int32');
    assert(numel(h)==5 && ismember(h(1),[0 50]) && h(4)==0 && ...
        all(h(2:3)>0 & h(2:3)<=128) && h(5)>=2 && h(5)<=32);
    key=fread(fid,h(5),'*uint8')';
    assert(numel(key)==h(5) && key(end)==0);
    name=char(key(1:end-1));
    assert(ismember(name,names) && ~isfield(R,name));
    format='*double';
    if h(1)==50;format='*uint8';end
    [v,n]=fread(fid,h(2:3)',format);
    assert(n==prod(h(2:3)) && all(isfinite(v),'all'));
    R.(name)=v;
end
assert(ftell(fid)==s.bytes);
end
