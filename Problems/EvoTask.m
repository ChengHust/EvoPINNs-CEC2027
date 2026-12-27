classdef (Sealed) EvoTask < PROBLEM
    % One run. Every candidate row is charged, including repeated queries.
    properties(Access=private)
        raw
        limit
        count=0
        ledger
        recorder
    end
    methods
        function obj=EvoTask(id,trial,name,progress)
            [task,p]=preview_config(id);
            obj@PROBLEM('N',p.N,'maxFE',p.maxFE,'parameter',{task});
            obj.parameter={};
            obj.limit=p.maxFE;
            obj.ledger=zeros(p.maxFE,32,'uint8');
            if nargin>1
                obj.recorder=CheckpointLog(task,p,trial,name,progress);
            end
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
            keys=keyRows(x,F);
            obj.ledger(obj.FE+1:obj.count,:)=keys;
            if ~isempty(obj.recorder);obj.recorder.record(F,keys);end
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
        function R=finish(obj,X,F)
            assert(obj.FE==obj.count && obj.maxFE==obj.limit && obj.count==obj.limit,...
                'EvoPINNs:Incomplete','Full FE budget required.');
            assert(~isempty(X) && size(X,1)<=100 && size(X,2)==obj.D && ...
                isequal(size(F),[size(X,1) obj.M]),...
                'EvoPINNs:Archive','Return at most 100 evaluated (X,F) rows.');
            H=keyRows(X,F);
            [found,ids]=ismember(H,obj.ledger,'rows');
            assert(all(found),'EvoPINNs:Archive','Unknown pair in final population.');
            keep=frontRows(F);
            R=obj.recorder.result(F(keep,:),ids(keep),H(keep,:));
        end
    end
end
