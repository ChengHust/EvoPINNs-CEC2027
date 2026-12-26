"""Fetch the pinned PlatEMO subset and two A9 inputs. No credentials, no execution."""
from pathlib import Path
from urllib.request import urlopen
from urllib.parse import quote
import hashlib, json, zipfile, io, argparse, time

ROOT=Path(__file__).resolve().parent
PLATFORM='0bb596df2630007a39a74565dada1290f0be7116'
LEGACY='593682b0c38185b82b2d0a088450badc66c9e0e8'
ZIP_HASH='99a13bdbff2e1c0f5fa4e477a18bf138dffb0541b9c9ae07ee88f80c97974446'
def digest(data):
    return hashlib.sha256(data).hexdigest()
def fetch(url, expected):
    for i in range(3):
        try:
            with urlopen(url,timeout=45) as f:
                data=f.read(10000000)
            if digest(data)!=expected:
                raise ValueError('Content hash mismatch for '+url)
            return data
        except OSError:
            if i==2: raise
            time.sleep(1+i)
def install(path, expected, read, verify):
    if not path.resolve().is_relative_to(ROOT):
        raise ValueError('Unexpected path')
    if path.exists():
        if digest(path.read_bytes())!=expected:
            raise ValueError('Changed dependency, inspect manually: '+str(path))
    elif verify:
        raise FileNotFoundError(path)
    else:
        data=read()
        if digest(data)!=expected:
            raise ValueError('Dependency hash mismatch: '+str(path))
        path.parent.mkdir(parents=True,exist_ok=True)
        with path.open('xb') as f:
            f.write(data)
    print('OK',path.relative_to(ROOT))
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--archive',type=Path,help='Local original 2026 PlatEMO(EvoPINN).zip')
    p.add_argument('--platemo',type=Path,help='Local PlatEMO directory at pinned commit')
    p.add_argument('--verify',action='store_true',help='Check existing files offline')
    args=p.parse_args()
    for name,sha in json.loads((ROOT/'platform_files.json').read_text()).items():
        def read():
            if args.platemo: return (args.platemo/name).read_bytes()
            return fetch('https://raw.githubusercontent.com/BIMK/PlatEMO/'+PLATFORM+'/PlatEMO/'+quote(name),sha)
        install(ROOT/'vendor'/'PlatEMO'/name,sha,read,args.verify)
    d=ROOT/'Problems'/'reference_data'
    spec=json.loads((d/'kdv_irk50_manifest.json').read_text())
    prior=None
    for record in (spec['dataset'],spec['coefficients']):
        def read():
            nonlocal prior
            if prior is None:
                data=args.archive.read_bytes() if args.archive else fetch(
                    'https://raw.githubusercontent.com/ChengHust/IEEE-CEC-Large-scale-Competition/'+LEGACY+'/PlatEMO%28EvoPINN%29.zip',ZIP_HASH)
                if digest(data)!=ZIP_HASH: raise ValueError('Wrong 2026 ZIP')
                prior=zipfile.ZipFile(io.BytesIO(data))
            return prior.read('PlatEMO(EvoPINN)/reference_data/'+record['path'])
        install(d/record['path'],record['sha256'],read,args.verify)
if __name__=='__main__':
    main()
