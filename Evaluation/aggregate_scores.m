function [score,byTask]=aggregate_scores(values)
% Missing data must be handled before aggregation. Invalid runs stay zero.
validateattributes(values,{'double'},{'real','finite','size',[12,20],'>=',0,'<=',1+1e-10});
byTask=mean(min(values,1),2);
score=100*mean(byTask);
end
