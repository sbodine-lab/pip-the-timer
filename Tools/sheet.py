"""Puts pictures side by side on one sheet, to look at.   python3 Tools/sheet.py out.png 420 a.png b.png ..."""
import sys
from PIL import Image
out,side,*names=sys.argv[1:]; side=int(side); cols=min(4,len(names)); rows=-(-len(names)//cols)
s=Image.new("RGB",(side*cols,side*rows),(150,190,150))
for k,n in enumerate(names):
    i=Image.open(n).convert("RGBA"); i.thumbnail((side,side)); s.paste(i,(k%cols*side,k//cols*side),i)
s.save(out)
