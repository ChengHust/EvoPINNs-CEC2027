function write_run(file,id,trial,X,F)
[task,p]=preview_config(id);
validateattributes(trial,{'double'},{'scalar','integer','>=',1,'<=',p.runs});
n=size(X,1);
assert(isequal(size(X),[n task.D]) && isequal(size(F),[n task.M]) && ...
    n>=1 && n<=p.maxReturned && isreal(X) && isreal(F) && all(isfinite(X)&abs(X)<=1,'all') && all(isfinite(F)&F>=0,'all'));
tmp=[file '.partial'];
assert(~isfile(tmp) && ~isfile(file),'Refusing to replace an existing output.');
fid=fopen(tmp,'wt');assert(fid>=0);
guard=onCleanup(@()fclose(fid));
for j=1:n
    fprintf(fid,'%d,%d,%d,%d',id,trial,20270000+100*id+trial,p.maxFE);
    fprintf(fid,',%.17g',[X(j,:) F(j,:)]);
    fprintf(fid,'\n');
end
clear guard
[ok,msg]=movefile(tmp,file);assert(ok,msg);
end
