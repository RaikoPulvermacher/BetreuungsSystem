"""Offline byte/manifest/reference verification: never execute archive scripts."""
from pathlib import Path, PurePosixPath
import hashlib
import stat
import zipfile
ROOT=Path(__file__).resolve().parents[2]
REPO=ROOT.parents[1]
NAME="BetreuungsSystem_App_Prototypes_API_20261231(2).zip"
EXPECTED="da52bfc46b3ffe20ffc98690abe7743e59fe65e0b4852ca5d7c9c23e8e295b04"

def verify(archive,repo):
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==EXPECTED
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        assert len(names)==len(set(names))==175
        for info in z.infolist():
            p=PurePosixPath(info.filename)
            assert not p.is_absolute() and '..' not in p.parts and '\\' not in info.filename
            assert not stat.S_ISLNK(info.external_attr>>16)
        assert z.testzip() is None
        manifest={}
        for line in z.read('SHA256SUMS.txt').decode().splitlines():
            sha,name=line.split(None,1)
            name=name.removeprefix('*').removeprefix('./')
            assert name not in manifest
            manifest[name]=sha
        assert set(manifest)==set(names)-{'SHA256SUMS.txt'}
        for name,sha in manifest.items():
            assert hashlib.sha256(z.read(name)).hexdigest()==sha,name
        compared=0
        for name in names:
            if name.startswith('reference/migrations/'):
                target=repo/'database/migrations'/name.removeprefix('reference/migrations/')
            elif name.startswith(('security_lab/src/','security_lab/tests/')):
                target=repo/'lab/arena_security_20261231'/name.removeprefix('security_lab/')
            else: continue
            assert target.read_bytes()==z.read(name),name
            compared+=1
        assert compared==42
    print('PASS archive SHA-256, 175 unique entries, 174 manifest checks, 42 reference files')

if __name__=='__main__':
    import sys
    verify(Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'original'/NAME,
           Path(sys.argv[2]) if len(sys.argv)>2 else REPO)
