function H=record_hash(varargin)
% A consistency check, not a signature. Include field lengths in the digest.
md=java.security.MessageDigest.getInstance('SHA-256');
for j=1:nargin
    b=typecast(varargin{j}(:),'int8');
    md.update(typecast(uint64(numel(b)),'int8'));
    md.update(b);
end
H=reshape(typecast(md.digest(),'uint8'),1,[]);
end
