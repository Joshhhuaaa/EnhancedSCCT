"""Contact sheet of finished PBR sets: original | albedo | height | normal | roughness | metalness."""
import json, sys
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parent.parent
SRC, OUT, RAW = ROOT/"build/extracted_textures", ROOT/"build/pbr_textures", ROOT/"build/pbr_raw"
def sheet(jobs, dst, cell=256):
    rows=[]
    for j in jobs:
        o=j["outputs"][0]; d=OUT/o["dir"]
        ims=[Image.open(SRC/j["source"])]+[Image.open(d/f"{o['short']}_{m}.png") if (d/f"{o['short']}_{m}.png").exists() else Image.new("L",(8,8)) for m in ("albedo","height","normal","roughness","metalness")]
        w,h=j["size"]; ch=max(16,int(cell*h/w)) if w>=h else cell; cw=cell if w>=h else max(16,int(cell*w/h))
        row=Image.new("RGB",(cell*6,ch),(40,0,40))
        for n,im in enumerate(ims):
            if im.mode=="I;16" or im.mode=="I": im=im.point(lambda v:v/256).convert("L")
            row.paste(im.convert("RGB").resize((cw,ch)),(n*cell,0))
        rows.append(row)
    H=sum(r.size[1] for r in rows); s=Image.new("RGB",(cell*6,H)); y=0
    for r in rows: s.paste(r,(0,y)); y+=r.size[1]
    s.save(dst); print(dst)
if __name__=="__main__":
    jobs=json.loads((RAW/"jobs.json").read_text()); keys=set(sys.argv[2:])
    sel=[j for j in jobs if j["key"] in keys or any(n.split('.')[-1] in keys for n in j["names"])]
    sheet(sel, sys.argv[1])
