"""Python 3.12+. Usage: python build.py OUTPUT_DIR"""
import csv, hashlib, sys, wave, json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
PAD = 3840
PREFIX = 'DTC_SFX_20261217_'
def read(path):
    with wave.open(str(path)) as f:
        assert f.getparams()[:3] == (1,3,48000), path
        audio = f.readframes(f.getnframes())
        assert len(audio)==f.getnframes()*3>0
        return audio

def originals(folder, expected):
    base = ROOT.parent/folder
    files = {p.name:p for p in (base/'WAV').rglob('*.wav')}
    with (base/'index.csv').open(encoding='utf-8-sig') as f:
        rows = list(csv.DictReader(f))
    assert len(files)==len(rows)==expected
    for row in rows:
        path = files.pop(Path(row['WAV']).name if 'WAV' in row else row['파일명']+'.wav')
        if 'WAV' in row:
            assert path==base/row['WAV']
        assert 'preview' not in path.name.lower()
        yield path
    assert not files

def build(out):
    out.mkdir(parents=True,exist_ok=True)
    sources = [*originals('impact-01',240),*originals('sfx-02-11',751)]
    assert len(set(p.stem for p in sources))==991
    bins=[[] for _ in range(10)]
    sizes=[0]*10
    for p in sorted(sources,key=lambda x:-x.stat().st_size):
        i=sizes.index(min(sizes))
        bins[i].append(p)
        sizes[i]+=len(read(p))//3+2*PAD
    rows=[]; manifest=[]
    for i,group in enumerate(bins,1):
        file=out/f'{PREFIX}{i:02}.wav'
        frames=bytearray()
        regions=[]
        for p in sorted(group):
            pcm=read(p)
            frames.extend(bytes(PAD*3))
            start=len(frames)//3
            frames.extend(pcm)
            end=len(frames)//3
            frames.extend(bytes(PAD*3))
            regions.append((p,start,end))
            rows.append([p.name,i,start,end,p.relative_to(ROOT.parent).as_posix()])
        with wave.open(str(file),'wb') as w:
            w.setparams((1,3,48000,0,'NONE','not compressed'))
            w.writeframes(frames)
        raw=read(file)
        assert len(raw)<=48000*130*3 and file.stat().st_size<20000000
        prev=0
        for p,start,end in regions:
            assert start-prev==PAD and not any(raw[prev*3:start*3])
            assert raw[start*3:end*3]==read(p)
            assert not any(raw[end*3:(end+PAD)*3])
            prev=end+PAD
        assert prev*3==len(raw)
        manifest.append(dict(name=file.stem,count=len(group),frames=prev,bytes=file.stat().st_size,sha256=hashlib.sha256(file.read_bytes()).hexdigest()))
        print(file.name,len(group),prev/48000,file.stat().st_size)
    with (ROOT/'regions.csv').open('w',newline='',encoding='utf8') as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(['filename','bank','start_frame','end_frame_exclusive','source'])
        w.writerows(sorted(rows))
    (ROOT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
if __name__=='__main__':
    build(Path(sys.argv[1]))
