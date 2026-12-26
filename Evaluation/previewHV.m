function value=previewHV(F,reference)
% Normalized HV of finite nonnegative losses. Input coordinates expand once by 1.1.
assert(isvector(reference) && isreal(reference) && ismatrix(F) && isreal(F));
reference=reshape(reference,1,[]);
assert(size(F,2)==numel(reference) && ismember(numel(reference),[2,3]) ...
    && all(isfinite(F)&F>=0,'all') && all(isfinite(reference)&reference>0));
F=F./(reference*1.1);
F=sortrows(F(all(F<1,2),:));
value=0;
if isempty(F); return; end
if size(F,2)==2
    value=diff([F(:,1);1]).'*(1-cummin(F(:,2)));
    return;
end
% Sweep x. At a sorted y, the running minimum of z bounds the covered area.
y=[]; z=[]; area=0; next=[F(2:end,1);1];
for j=1:size(F,1)
    u=F(j,2); v=F(j,3);
    if ~any(y<=u & z<=v)
        keep=~(y>=u & z>=v);
        [y,idx]=sort([y(keep),u]); z=[z(keep),v]; z=z(idx);
        area=diff([y,1])*(1-z).';
    end
    value=value+area*(next(j)-F(j,1));
end
end
