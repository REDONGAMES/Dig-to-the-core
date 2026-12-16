"""Render an edit-mode command from the verified frame table and approved asset IDs."""
import csv,json,re,sys
from pathlib import Path
D=Path(__file__).resolve().parent

def render(test=False):
    records=json.loads((D/'assets.json').read_text())
    assert records['groupId']==584250858
    banks=records['banks']
    assert len(banks)==10
    table=[]
    for i,b in enumerate(banks,1):
        assert b['name']==f'DTC_SFX_20261217_{i:02}'
        if not test:
            assert re.fullmatch(r'[1-9][0-9]*',str(b['assetId'])),b['name']
            assert b['approved'] and sorted(b['use'])==[10785962084,10786765218]
        table.append('"%s"'%b['assetId'])
    if not test:assert len(set(table))==10
    regions={}
    with (D/'regions.csv').open() as f:
        for row in csv.DictReader(f):
            key=Path(row['filename']).stem
            assert re.fullmatch('[a-zA-Z0-9_]+',key) and key not in regions
            i,s,e=map(int,[row['bank'],row['start_frame'],row['end_frame_exclusive']])
            assert 1<=i<=10 and s<e
            regions[key]=f' {key}={{{i},{s},{e}}},'
    assert len(regions)==991
    return (D/'ApplyBanks.template.luau').read_text().replace('@BANKS@',','.join(table)).replace('@REGIONS@','\n'.join(regions.values())).replace('@DRY_RUN@',str(test).lower())
if __name__=='__main__':
    Path(sys.argv[1]).write_text(render('--check' in sys.argv),encoding='utf8')
