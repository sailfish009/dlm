#!/usr/bin/env python3
"""Render a terminal-style PNG from the Superintelligence-1 <-> DLM dialogue transcript."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT=Path(__file__).resolve().parents[1]
tr=ROOT/'out/dlm_superintelligence1_dialogue.txt'
lines=tr.read_text().splitlines() if tr.exists() else ['transcript missing']
header="DLM REPL  <->  Superintelligence-1  (local CPU / offline weights)"
lines=[header,"human/LLM = plasmova/Superintelligence-1 (72.9M, CPU float32)   |   DLM = dlm_v0.0835 grammar REPL",""]+lines
wrapped=[]
for l in lines:
    if len(l)<=122: wrapped.append(l)
    else:
        for k in range(0,len(l),122): wrapped.append(l[k:k+122])
font_path='/usr/share/fonts/noto-cjk/NotoSansCJK-Regular.ttc'
font=ImageFont.truetype(font_path,22); hfont=ImageFont.truetype(font_path,28)
W=1780; pad=32; lh=32; H=pad*2+64+len(wrapped)*lh
img=Image.new('RGB',(W,H),(9,13,21)); d=ImageDraw.Draw(img)
d.rectangle([0,0,W,56],fill=(22,32,46)); d.text((pad,11),"DLM REPL — conversation with Superintelligence-1 (CPU-only)",font=hfont,fill=(130,225,180))
y=78
for l in wrapped:
    color=(210,225,240)
    if l.startswith('Superintelligence-1'): color=(255,220,130)
    elif l.startswith('DLM:'): color=(130,240,180)
    elif l.startswith('human/LLM'): color=(150,210,255)
    elif l.startswith('[gpu_used'): color=(160,190,220)
    elif l.startswith('DLM REPL'): color=(150,220,255)
    d.text((pad,y),l,font=font,fill=color); y+=lh
assets=ROOT/'assets'; assets.mkdir(exist_ok=True)
out=assets/'superintelligence1_dialogue_0835.png'; img.save(out)
assets.joinpath('superintelligence1_dialogue_0835_transcript.txt').write_text('\n'.join(lines)+'\n')
out2=ROOT/'out/superintelligence1_dialogue_0835.png'; img.save(out2)
print('saved',out,out.stat().st_size,img.size)
