from PIL import Image,ImageEnhance,ImageFilter,ImageDraw,ImageFont
import numpy as np
from pathlib import Path
import math
D=Path('assets/art/environment16')
Q=Path('docs/art-overhaul-01')
colors='0b0c19 141426 1a1d30 20253b 272d46 343c54 424e65 576078 727889 92939b b9bab4 e6dbba 1a1424 281a29 38232e 4b2c33 63373b 834744 a95e47 d18453 efaf65 ffd080 fff1ba 2b2229 413137 57403b 745441 906c4e b89063 dcb875 113240 235060 397577 55a99b 8ee3be c5ffdf 27213e 413352 604566 906080 c58587 eeaa89 243033 435544 788050 a7a664'.split()
pal=Image.new('P',(1,1))
pal.putpalette(bytes.fromhex(''.join(colors)+colors[0]*(256-len(colors))))
def prep(im,wh):
 im=im.convert('RGBA').resize(wh,Image.Resampling.LANCZOS)
 alpha=im.getchannel('A').point(lambda x:255 if x>118 else 0)
 im=ImageEnhance.Contrast(im.convert('RGB')).enhance(1.09).filter(ImageFilter.UnsharpMask(.9,110,5))
 im=im.quantize(palette=pal,dither=Image.Dither.NONE).convert('RGBA')
 im.putalpha(alpha)
 return im
def save(im,n):
 p=D/(n+'.png');p.parent.mkdir(parents=True,exist_ok=True);im.save(p)
D=D/'motion'
Q=Q/'motion'
def parts(name,n,m):
 im=Image.open('docs/art-overhaul-01/focus/inputs/'+name+'.png').convert('RGBA')
 def edges(v,k):
  step=len(v)/k
  return [0]+[min(range(round(step*(i-.22)),round(step*(i+.22))),key=lambda x:v[x]*1000+abs(x-step*i)) for i in range(1,k)]+[len(v)]
 mask=np.asarray(im)[:,:,3]>118
 ys=edges(mask.sum(1),m)
 for a,b in zip(ys,ys[1:]):
  xs=edges(mask[a:b].sum(0),n)
  for l,r in zip(xs,xs[1:]):
   p=im.crop((l,a,r,b))
   yield p.crop(p.getchannel('A').point(lambda x:255 if x>135 else 0).getbbox())
D=Path('assets/art/environment16/fixtures')
names='ortho specimens intake pulse_display weight fuses louver manifold furnace caution freight_plan bullion patch city_map horn mail'.split()
for n,w,p in zip(names,[42,46,36,36,42,38,34,44,52,24,46,42,44,54,30,42],parts('fixtures',4,4)):
 save(prep(p,(w,round(w*p.height/p.width))),n)
