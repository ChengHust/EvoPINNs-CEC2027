classdef CheckpointLog < handle
    % Private to the task. Store only one block of losses and the running front.
    properties (SetAccess=private)
        Rows
        Chain
    end
    properties (Access=private)
        meta
        name
        version
        marks
        ref
        file
        clockStart
        front
        block
        keys
        used=0
        blocks
        previous
    end
    methods
        function obj=CheckpointLog(t,p,trial,name,file)
            obj.version=uint8(p.version);
            obj.name=uint8(name);
            obj.meta=[t.id trial 20270000+100*t.id+trial p.N t.D t.M p.maxFE];
            obj.marks=p.checkpoints(:);
            obj.ref=t.hvInput;
            obj.file=file;
            obj.front=zeros(0,t.M);
            n=max(diff([0;obj.marks]));
            obj.block=zeros(n,t.M);
            obj.keys=zeros(n,32,'uint8');
            obj.Rows=zeros(0,5+3*t.M);
            obj.blocks=zeros(0,32,'uint8');
            obj.Chain=zeros(0,32,'uint8');
            obj.previous=record_hash(obj.version,obj.name,obj.meta);
            obj.clockStart=tic;
        end
        function record(obj,F,H)
            first=1;
            while first<=size(F,1)
                k=size(obj.Rows,1)+1;
                start=0;
                if k>1;start=obj.marks(k-1);end
                width=obj.marks(k)-start;
                n=min(width-obj.used,size(F,1)-first+1);
                ix=obj.used+(1:n);
                obj.block(ix,:)=F(first:first+n-1,:);
                obj.keys(ix,:)=H(first:first+n-1,:);
                obj.used=obj.used+n;
                first=first+n;
                if obj.used==width
                    obj.closeBlock(k);
                    obj.used=0;
                end
            end
        end
        function R=result(obj,F,ids,H)
            assert(size(obj.Rows,1)==numel(obj.marks) && obj.used==0);
            R.Version=obj.version;
            R.Algorithm=obj.name;
            R.Info=[obj.meta obj.Rows(end,1) toc(obj.clockStart) previewHV(F,obj.ref)];
            R.Checkpoint=obj.Rows;
            R.Block=obj.blocks;
            R.Chain=obj.Chain;
            R.Final=[double(ids(:)) F];
            R.SolutionDigest=H;
            R.Seal=record_hash(obj.previous,R.Info,R.Final,H);
        end
    end
    methods (Access=private)
        function closeBlock(obj,k)
            B=obj.block(1:obj.used,:);
            H=obj.keys(1:obj.used,:);
            A=unique([obj.front;B],'rows');
            obj.front=A(NDSort(A,1)==1,:);
            row=[obj.marks(k) toc(obj.clockStart) previewHV(obj.front,obj.ref) ...
                size(obj.front,1) size(unique(H,'rows'),1) ...
                min(obj.front,[],1) mean(B,1) std(B,0,1)];
            obj.Rows(k,:)=row;
            obj.blocks(k,:)=record_hash(H.');
            % Exclude wall time so deterministic replays can compare query chains.
            obj.previous=record_hash(obj.previous,obj.blocks(k,:),row(1),row(3:end));
            obj.Chain(k,:)=obj.previous;
            if ~isempty(obj.file)
                Checkpoint=obj.Rows; QueryChain=obj.Chain;
                tmp=[obj.file '.partial.mat'];
                save(tmp,'Checkpoint','QueryChain','-v7');
                [ok,msg]=movefile(tmp,obj.file,'f');assert(ok,msg);
            end
        end
    end
end
