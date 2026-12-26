function ix=frontRows(F)
% Minimize all losses. For exact duplicates retain one representative.
[A,ix]=unique(F,'rows','stable');
keep=true(size(A,1),1);
for j=1:numel(keep)
    keep(j)=~any(all(A<=A(j,:),2)&any(A<A(j,:),2));
end
ix=ix(keep);
end
