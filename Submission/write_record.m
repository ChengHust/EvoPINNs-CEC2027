function write_record(file,R)
% Only flat numeric matrices are permitted in the public file.
assert(~isfile(file),'Refusing to replace a completed record.');
tmp=[file '.partial.mat'];
% MATLAB save -v4 omits uint8 arrays. Write little-endian real full
% matrices explicitly (Level 4 MOPT 0 = double, 50 = unsigned byte).
fid=fopen(tmp,'wb','ieee-le');assert(fid>=0);
guard=onCleanup(@()fclose(fid));
fields=fieldnames(R);
for i=1:numel(fields)
    name=fields{i}; A=R.(name);
    assert(isa(A,'double') || isa(A,'uint8'));
    kind=50*isa(A,'uint8');
    assert(fwrite(fid,[kind size(A) 0 numel(name)+1],'int32')==5);
    assert(fwrite(fid,[uint8(name) 0],'uint8')==numel(name)+1);
    assert(fwrite(fid,A,class(A))==numel(A));
end
clear guard
assert(isequaln(read_record(tmp),R));
[ok,msg]=movefile(tmp,file); assert(ok,msg);
end
