function result=CheckSubmission(source)
% Inspect a ZIP or a Submission directory. Never execute or extract team code.
root=fileparts(mfilename('fullpath'));
addpath(fullfile(root,'Evaluation'),fullfile(root,'Submission'));
[~,p]=preview_config(1);
shape=[numel(p.tasks) p.runs];
names=cell(shape);
for id=1:shape(1)
    for r=1:shape(2)
        names{id,r}=sprintf('A%02d_R%02d.mat',id,r);
    end
end
iszip=~isfolder(source);
if iszip
    z=java.util.zip.ZipFile(java.io.File(char(source)));
    closeZip=onCleanup(@()z.close());
    items=z.entries(); entries={}; total=0;
    while items.hasMoreElements()
        e=items.nextElement(); key=char(e.getName());
        if ismember(key,{'Algorithm/','Submission/'}); continue; end
        assert(~isempty(regexp(key, ...
            '^(Submission/A[0-9]{2}_R[0-9]{2}\.mat|Algorithm/[A-Za-z][A-Za-z0-9_]*\.m|Description\.pdf)$','once')), ...
            'Unexpected archive member.');
        assert(e.getSize()>=0 && e.getSize()<=10e6 && numel(entries)<1000);
        total=total+double(e.getSize());assert(total<=32e6);
        entries{end+1}=key; %#ok<AGROW>
    end
    assert(numel(unique(lower(string(entries))))==numel(entries),'Duplicate archive member.');
    files=extractAfter(entries(startsWith(entries,'Submission/')),'Submission/');
    tmp=tempname;mkdir(tmp);cleanup=onCleanup(@()rmdir(tmp,'s'));
else
    listing=dir(fullfile(source,'*.mat')); files={listing.name};
end
assert(isequal(sort(files(:)),sort(names(:))),'EvoPINNs:Missing', ...
    'Expected exactly 240 checkpoint records, A01_R01.mat through A12_R20.mat.');
values=zeros(shape); status=repmat({'PASS'},shape);
notes=cell(shape); runtime=nan(shape); last=cell(shape);
history=cell(shape); method='';
for id=1:shape(1)
    t=preview_config(id);
    for trial=1:p.runs
        leaf=names{id,trial};
        if iszip
            path=fullfile(tmp,leaf);
            copyRecord(z,['Submission/' leaf],path);
        else
            path=fullfile(source,leaf);
        end
        try
            R=read_record(path);
            candidate=char(R.Algorithm);
            assert(isempty(method) || strcmp(method,candidate),'Different algorithm names.');
            values(id,trial)=verify_record(R,t,p,trial,candidate);
            method=candidate;
            runtime(id,trial)=R.Info(9);
            history{id,trial}=R.Checkpoint;
            last{id,trial}=sortrows(R.SolutionDigest);
        catch err
            status{id,trial}='INVALID'; notes{id,trial}=err.message;
            continue
        end
        for j=1:trial-1
            if isequal(last{id,j},last{id,trial})
                status(id,[j trial])={'REVIEW'};
                notes(id,[j trial])={'Repeated complete final set; review, not disqualification.'};
            end
        end
    end
end
[score,means]=aggregate_scores(values);
result=struct('version',p.version,'preview',true,'algorithm',method,'score',score, ...
    'meanHV',means,'stdHV',std(values,0,2),'HV',values,'status',{status}, ...
    'notes',{notes},'runtime',runtime,'checkpoints',{history}, ...
    'invalid',nnz(strcmp(status,'INVALID')),'review',nnz(strcmp(status,'REVIEW')));
if iszip
    result.hasSource=ismember(['Algorithm/' method '.m'],entries);
    result.hasDescription=ismember('Description.pdf',entries);
end
fprintf('Provisional score %.8f/100. INVALID %d, REVIEW %d. Not an independent replay.\n', ...
    score,result.invalid,result.review);
end

function copyRecord(z,key,path)
% Stream at most 64 KiB to our own generated path, never an archive path.
e=z.getEntry(key); n=double(e.getSize());assert(n>0 && n<=65536);
s=z.getInputStream(e); done=onCleanup(@()s.close());
channel=java.nio.channels.Channels.newChannel(s);
buffer=java.nio.ByteBuffer.allocate(int32(n+1));
while buffer.hasRemaining() && channel.read(buffer)>0
end
assert(double(buffer.position())==n);
bytes=buffer.array();
fid=fopen(path,'wb');assert(fid>=0); closeFile=onCleanup(@()fclose(fid));
assert(fwrite(fid,bytes(1:n),'int8')==n);
end
