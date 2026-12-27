function H=keyRows(X,F)
% Row identities shared by the recorder and independent CSV replay.
H=zeros(size(X,1),32,'uint8');
md=java.security.MessageDigest.getInstance('SHA-256');
for j=1:size(X,1)
    md.update(typecast([X(j,:) F(j,:)],'int8'));
    H(j,:)=reshape(typecast(md.digest(),'uint8'),1,[]);
end
end
