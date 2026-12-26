classdef (Sealed) EvoTask < PROBLEM
    % One run. Every candidate row is charged, including repeated queries.
    properties(Access=private)
        raw
        limit
        count=0
        ledger
    end
    methods
        function obj=EvoTask(id)
            [task,p]=preview_config(id);
            obj@PROBLEM('N',p.N,'maxFE',p.maxFE,'parameter',{task});
            obj.parameter={};
            obj.limit=p.maxFE;
            obj.ledger=zeros(p.maxFE,32,'uint8');
        end
        function Setting(obj)
            task=obj.parameter{1};
            [fun,d,m]=ep27.openTask(task.id);
            assert(d==task.D && m==task.M);
            obj.raw=fun;
            obj.D=d; obj.M=m; obj.lower=-ones(1,d); obj.upper=ones(1,d); obj.encoding=ones(1,d);
        end
        function r=GetOptimum(obj,~)
            if isempty(obj.parameter); r=obj.optimum; else; r=obj.parameter{1}.hvInput; end
        end
        function pop=Evaluation(obj,x,varargin)
            validateattributes(x,{'double'},{'real','finite','2d','nonsparse','nonempty','ncols',obj.D});
            n=size(x,1);
            assert(obj.FE==obj.count && obj.maxFE==obj.limit && obj.count+n<=obj.limit, ...
                'EvoPINNs:Budget','Inconsistent FE counter or oversized batch. Trim the final batch.');
            x=obj.CalDec(x);
            obj.count=obj.count+n;
            F=obj.raw(x);
            assert(isequal(size(F),[n,obj.M]) && all(isfinite(F)&F>=0,'all'));
            obj.ledger(obj.FE+1:obj.count,:)=keyRows(x,F);
            pop=SOLUTION(x,F,zeros(n,1),varargin{:});
            obj.FE=obj.count;
        end
        function varargout=CalObj(varargin) %#ok<STOUT>
            error('EvoPINNs:Query','Use Evaluation.');
        end
        function varargout=CalGrad(varargin) %#ok<STOUT>
            error('EvoPINNs:Query','Zeroth-order access only.');
        end
        function ok=hasPairs(obj,X,F)
            ok=size(X,1)==size(F,1) && size(X,2)==obj.D && size(F,2)==obj.M && ...
                all(ismember(keyRows(X,F),obj.ledger(1:obj.count,:),'rows'));
        end
        function finish(obj,X,F)
            assert(obj.FE==obj.count && obj.maxFE==obj.limit && obj.count==obj.limit,...
                'EvoPINNs:Incomplete','Full FE budget required.');
            assert(~isempty(X) && size(X,1)<=100 && obj.hasPairs(X,F),...
                'EvoPINNs:Archive','Return at most 100 evaluated (X,F) rows.');
        end
    end
end
function H=keyRows(X,F)
% Integrity aid for honest runs. Organizers must still replay finalist code.
H=zeros(size(X,1),32,'uint8');
md=java.security.MessageDigest.getInstance('SHA-256');
for j=1:size(X,1)
    bytes=typecast([X(j,:) F(j,:)],'int8');
    md.update(bytes);
    H(j,:)=reshape(typecast(md.digest(),'uint8'),1,[]);
end
end
