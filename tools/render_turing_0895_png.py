#!/usr/bin/env python3
"""Render latest adaptive blind Turing conversation (DLM v0.0895 learned arm) as PNG."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import json, re
ROOT=Path(__file__).resolve().parents[1]
tr=ROOT/'out/blind_0895_learned_transcript.txt'
verdict_path=ROOT/'out/blind_0895_learned_verdict.json'
rows=[]
for line in tr.read_text().splitlines():
    parts=line.split('\t')
    if len(parts)>=4:
        rows.append((parts[1],parts[2],parts[3]))
verdict={}
if verdict_path.exists(): verdict=json.loads(verdict_path.read_text())
def clean(s):
    return re.sub(r'[\U0001F300-\U0001FAFF\u2600-\u27BF]', '', s).replace('️','').strip()
header='DLM v0.0895 — adaptive blind Turing pilot (qwen4-max judge, 6 turns)'
sub='Arm: proof-carrying learned experience (3 lex + 4 realization rules, witness+cert) | hybrid fallback'
footer=(f"Observed verdict: {verdict.get('verdict','?')}  confidence={verdict.get('confidence','?')}  "
        f"human_likeness={verdict.get('human_likeness','?')}  coherence={verdict.get('coherence','?')}")
lines=[header,sub,'']
for i,(j,p,r) in enumerate(rows,1):
    lines.append(f"Turn {i} [judge]")
    for chunk in [clean(j)[k:k+118] for k in range(0,len(clean(j)),118)] or ['']:
        lines.append('  J: '+chunk)
    lines.append(f"Turn {i} [DLM:{r}]")
    for chunk in [clean(p)[k:k+118] for k in range(0,len(clean(p)),118)] or ['']:
        lines.append('  D: '+chunk)
    lines.append('')
lines += [footer]
font_path='/usr/share/fonts/noto-cjk/NotoSansCJK-Regular.ttc'
font=ImageFont.truetype(font_path,21)
hfont=ImageFont.truetype(font_path,27)
sfont=ImageFont.truetype(font_path,18)
W=1780; pad=32; lh=31
H=pad*2+70+len(lines)*lh+30
img=Image.new('RGB',(W,H),(8,12,20)); d=ImageDraw.Draw(img)
d.rectangle([0,0,W,58],fill=(20,32,48))
d.text((pad,10),'DLM v0.0895 — Turing test transcript',font=hfont,fill=(130,225,180))
y=78
for l in lines:
    color=(210,225,240)
    if l.startswith('DLM v0.0895'): color=(150,220,255)
    elif l.startswith('Arm:'): color=(150,205,235)
    elif l.startswith('Turn') and '[judge]' in l: color=(255,215,130)
    elif l.startswith('Turn') and '[DLM' in l: color=(130,240,180)
    elif l.startswith('  J:'): color=(230,236,245)
    elif l.startswith('  D:'): color=(175,245,210)
    elif l.startswith('Observed verdict'): color=(255,190,150)
    d.text((pad,y),l,font=(font if l else font),fill=color)
    y+=lh if l else 15
assets=ROOT/'assets'; assets.mkdir(exist_ok=True)
out=assets/'turing_test_0895.png'; img.save(out)
(assets/'turing_test_0895_transcript.txt').write_text('\n'.join(lines)+'\n')
out2=ROOT/'out/turing_test_0895.png'; img.save(out2)
print('saved',out,out.stat().st_size,img.size)
