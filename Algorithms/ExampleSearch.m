classdef ExampleSearch < ALGORITHM
    % Illustrative random sampling with nondominated archive truncation.
    methods
        function main(alg,P)
            pop=P.Initialization();
            while alg.NotTerminated(pop)
                n=min(P.N,P.maxFE-P.FE);
                X=P.lower+rand(n,P.D).*(P.upper-P.lower);
                pool=[pop P.Evaluation(X)];
                front=frontRows(pool.objs);
                if numel(front)>P.N
                    crowd=CrowdingDistance(pool(front).objs,ones(1,numel(front)));
                    [~,order]=sort(crowd,'descend');
                    front=front(order(1:P.N));
                end
                pop=pool(front);
            end
        end
    end
end
