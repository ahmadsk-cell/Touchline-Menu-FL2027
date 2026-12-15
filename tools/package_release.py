"""Assemble a verified FL27 ZIP from the shared assets and edition-specific overrides."""
import argparse,hashlib,json,zipfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
def build(edition,language):
    source=ROOT/'editions'/edition/language
    manifest=json.loads((source/'manifest.json').read_bytes())
    assert manifest['edition']==edition and manifest['language']==language
    output=ROOT/'dist'/f"Touchline-Menu-FL2027-v{manifest['version']}-{edition.title()}-{language}.zip"
    output.parent.mkdir(exist_ok=True)
    files={f['path']:f for f in manifest['files']}
    extras=['CREDITS.md','Uninstall.ps1','scripts/Common.ps1','scripts/Check-FL2027.ps1','Install.cmd','Install-No-Palette.cmd','Install.ps1','manifest.json','README.md','CHANGELOG.md','DEPENDENCY-AUDIT.json','VERIFICATION.json']
    with zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED,compresslevel=1) as z:
        for key in [*files,*extras]:
            relative=Path(key)
            if relative.is_absolute() or '..' in relative.parts:
                raise ValueError(key)
            candidates=[source/key,ROOT/'editions'/edition/key,ROOT/'locales'/language/relative.name,ROOT/key]
            file=next(p for p in candidates if p.is_file())
            data=file.read_bytes()
            if key in files and hashlib.sha256(data).hexdigest()!=files[key]['sha256']:
                raise ValueError('Checksum mismatch for '+key)
            z.writestr(key,data)
    print(output.name)
if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--classic',action='store_true')
    parser.add_argument('--locale',default='en',choices=['en','es','fr','it','pt-br','ar','id','ru','tr'])
    args=parser.parse_args()
    build('classic' if args.classic else 'dashboard',args.locale)
