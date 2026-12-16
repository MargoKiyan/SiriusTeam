from PIL import Image
import re,ast
errors=[]
from pathlib import Path
src=Path('scenes/levels/campaign/city_detail.gd').read_text()
art={k:Image.open(p).size for k,p in re.findall('"([a-z_]+)": preload\\("res://(.*?)"\\)',open('scenes/levels/campaign/atelier.gd').read())}
def section(key):return ast.literal_eval(src.split('const '+key+' := ')[1].split('\n}')[0]+'}')
for k,v in section('ELEVATIONS').items():
 props=[]
 for name,x,y in v+[['sconce',*a] for a in section('SCONCES').get(k,[])]:
  w,h=art[name];props.append((name,x-w/2,y-h,w,h))
 boxes=[]
 if k!='area_3':
  room=Path('scenes/levels/campaign/'+k+'.tscn').read_text()
  for typ in ['checkpoints','anchors','chargers','decks','ledges','overhangs','pulses','presses','door_at','relay_at']:
   for line in re.findall('^'+typ+' = (.*)',room,re.M):
    for coord in re.findall('(?:Vector.|Rect2)\\((.*?)\\)',line):
     x,y,*a=map(float,coord.split(', '))
     if typ in ['decks','ledges','overhangs']: boxes.append((typ,x,y,*a))
     elif typ in ['pulses','presses']:boxes.append((typ,x,y-23 if typ=='pulses' else y-130,a[0],23 if typ=='pulses' else 130))
     elif typ in ['anchors','chargers']:boxes.append((typ,x-12,y-12,24,24))
     elif typ=='checkpoints': boxes.append((typ,x-8,y-32,16,32))
     else:boxes.append((typ,x-16,y-80,32,80))
 else:
  room=Path('scenes/levels/world_1/area_3.tscn').read_text()
  for block in room.split('[node ')[1:]:
   pos=re.search('^position = Vector2[(](.*)[)]',block,re.M)
   if not pos: continue
   x,y=map(float,pos[1].split(', '))
   line=block.splitlines()[0]
   if 'parent="Architecture"' in line:
    size=re.search('^size = Vector2[(](.*)[)]',block,re.M)
    if size: boxes.append(('deck',x,y,*map(float,size[1].split(', '))))
   if 'parent="Checkpoints"' in line:boxes.append(('checkpoint',x-8,y-32,16,32))
   if 'parent="Cells"' in line or 'Anchor"' in line:boxes.append(('item',x-11,y-11,22,22))
   if 'name="ExitDoor"' in line:boxes.append(('door',x-16,y-64,32,64))
 print(k,len(props),'props and wall lights,',len(boxes),'reserved rectangles')
 for i,(name,x,y,w,h) in enumerate(props):
  for b,X,Y,W,H in props[i+1:]+boxes:
   if x<X+W and X<x+w and y<Y+H and Y<y+h:errors.append((k,name,x+w/2,b,X+W/2))
print("Conflicts:",errors)
assert not errors
