"""Real cities: five skylines across the water, their landmarks, small things from their streets, and offices for the firms.
make-town.py loads this file: same command line, camera, light and clay.   blender -b -P Art/make-town.py -- bean office3~n ...
A skyline lies straight across the picture, its water line at height 0. Offices and the big screen have an empty board on their front (SIGNS): the app writes on it.
No brands and no words are in the pictures, only our own name on the hill."""
import random
from mathutils import noise
_K=MORE["post"].__globals__ # the helpers as buildings-new.py has them: town-worlds.py uses some of their names for other things
arch,dome,parasol,put,bowl,prism,awning,swoop,gantry,marquee,blossomtree,slats,storeys,fence,pot,bulbs,lit_,wedge=(_K[k] for k in "arch dome parasol put bowl prism awning swoop gantry marquee blossomtree slats storeys fence pot bulbs lit wedge".split())
RIGHT,TAU=math.pi/2,2*math.pi
def night(): return mat.__globals__["NIGHT"]
def snowy(): return mat.__globals__["SNOW"]

# ---- colors that are only there while one of these is being made
CLAY=dict(shoresand=(.95,.90,.80), shoregreen=(.72,.84,.70), far0=(.80,.85,.92), far1=(.90,.88,.86), far2=(.70,.78,.88), far3=(.93,.86,.78), far4=(.80,.88,.87), farink=(.40,.45,.58), farinkl=(.55,.60,.72), farwhite=(.96,.96,.97), farteal=(.62,.79,.84), farrose=(.90,.77,.75), farbrick=(.84,.66,.58), farhill=(.80,.81,.68), farhill2=(.71,.79,.68), farstone=(.85,.79,.72), farsteel=(.78,.83,.90), farleaf=(.60,.76,.62),
    slab=(.88,.87,.86), seam=(.78,.77,.77), dry=(.86,.74,.54), dry2=(.78,.68,.46), scrub=(.52,.62,.38), verd=(.50,.76,.68), verdd=(.38,.64,.58), bun=(.93,.67,.38), sausage=(.80,.30,.22), mustardy=(1,.78,.16), relish=(.45,.70,.30), tortilla=(.98,.80,.42), pretzelc=(.66,.38,.18), boottan=(.86,.62,.38), bootred=(.86,.20,.20),
    ofglass=(.36,.60,.76), ofglass2=(.30,.46,.66), ofstone=(.80,.74,.66), ofbrick=(.76,.44,.35), ofteal=(.33,.58,.60), ofnavy=(.27,.34,.52), oftrim=(.60,.62,.68), ofbase=(.72,.71,.73), ofdark=(.24,.26,.36), ofslate=(.50,.58,.71), pastelb=(.62,.86,.92), pastelp=(1,.70,.74), pastely=(1,.88,.56), woodl=(.84,.67,.49), sheet=(1,.83,.58))
NEON=dict(npink=(1,.22,.55), nblue=(.25,.65,1), nyellow=(1,.70,.20), nred=(1,.20,.22), nmint=(.30,.95,.70)); CLAY.update(npink=(1,.45,.68), nblue=(.48,.74,1), nyellow=(1,.80,.40), nred=(1,.36,.38), nmint=(.50,.90,.74))
def here(f, dye={}, haze=0):
    def g():
        was=[(d,dict(d)) for d in(C,FAIRY,GLOW)]; C.update(CLAY); GLOW.update(dict(glass=.95,warm=1.7) if haze else {}); # far windows are fainter
        FAIRY.update(NEON); TINT.update(dye); C.update({k:tuple(a+(b-a)*haze for a,b in zip(v,(.86,.91,.96))) for k,v in C.items() if haze and k not in("foam","warm")})
        try: f()
        finally:
            for d,old in was: d.clear(); d.update(old)
    return g
def own(n, color, glow, day=0, rough=.5):
    "A color with a light of its own. No snow stays on it."
    if n not in mats:
        m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value=(*lin(color),1); b.inputs["Roughness"].default_value=rough; b.inputs["Specular IOR Level"].default_value=.2
        c,much=glow; b.inputs["Emission Color"].default_value=(*lin(c),1); b.inputs["Emission Strength"].default_value=much if night() else day; mats[n]=m
    return n

# ---- tools
def mesh(v, f, c, b=0, smooth=True):
    m=bpy.data.meshes.new("m"); m.from_pydata([tuple(p) for p in v],[],f); q=bmesh.new(); q.from_mesh(m); bmesh.ops.recalc_face_normals(q,faces=q.faces); q.to_mesh(m); q.free()
    o=bpy.data.objects.new("m",m); bpy.context.collection.objects.link(o)
    if smooth: return finish(o,c,b)
    o.data.materials.append(mat(c)); return o
def tiles(boxes, c, b=0):
    "Many little blocks in one go: (x0,x1,y0,y1,z0,z1)."
    v=[]; f=[]
    for x0,x1,y0,y1,z0,z1 in boxes:
        k=len(v); v+=[(x,y,z) for z in(z0,z1) for x,y in((x0,y0),(x1,y0),(x1,y1),(x0,y1))]; f+=[tuple(k+i for i in q) for q in((3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7))]
    return mesh(v,f,c,b,b>0) if v else None
def panes_on(x, y, w, d, z, h, cols, side, rows, fw=.62, fh=.62, lit=.68, seed=1, t=.012, b=0, day=("glass","pane2")):
    "Windows on the front and on the right of a block. At night some are dark."
    r=random.Random(seed); A=[]; B=[]
    for k in range(rows):
        z0=z+(k+.5-fh/2)*h/rows; z1=z0+fh*h/rows
        for i in range(cols): u=x-w/2+(i+.5-fw/2)*w/cols; (A if r.random()<lit else B).append((u,u+fw*w/cols,y-d/2-t,y-d/2+.01,z0,z1))
        for i in range(side): u=y-d/2+(i+.5-fw/2)*d/side; (A if r.random()<lit else B).append((x+w/2-.01,x+w/2+t,u,u+fw*d/side,z0,z1))
    tiles(A,day[0],b); tiles(B,"pane" if night() else day[1],b)
def frustum(w0, d0, w1, d1, h, x, y, z, c, b=.02): return mesh([(x+sx*w/2,y+sy*d/2,z+q) for w,d,q in((w0,d0,0),(w1,d1,h)) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],c,b)
def turned(n, r0, r1, h, x, y, z, c, a=0, b=.01): o=cyl(r0,h,x,y,z,c,b,r2=r1,n=n); o.rotation_euler[2]=a; return o
AX,AY=(math.cos(math.radians(30)),math.sin(math.radians(30))),(-math.sin(math.radians(30)),math.cos(math.radians(30))) # across the picture, and away from you
def far(s, t=0): return s*AX[0]+t*AY[0], s*AX[1]+t*AY[1]
def shoreline(L=3.66, W=.50, seed=1, green="shoregreen", at=0):
    "A thin strip of land, straight across the picture."
    r=random.Random(seed)
    def lay(L,W,z,h,c,b):
        pts=[]; n=120
        for k in range(n):
            a=TAU*k/n; e=.36; ca,sa=math.cos(a),math.sin(a); s=L*math.copysign(abs(ca)**e,ca); t=W*math.copysign(abs(sa)**.8,sa); t*=1+.10*noise.noise(Vector((s*.8,z+seed,sa))); pts.append(far(s+at,t))
        mesh([(x,y,z) for x,y in pts]+[(x,y,z+h) for x,y in pts],[tuple(range(n))[::-1],tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],c,b)
    lay(L+.14,W+.17,-.004,.008,"foam",0); lay(L+.02,W+.05,-.03,.10,"shoresand",.02); lay(L-.10,W-.07,.05,.07,green,.02)
Z=.115 # what stands on the shore starts here
def block(s, t, w, d, h, c, cols=3, side=3, rows=6, top=None, seed=0, **k):
    x,y=far(s,t); box(w,d,h,x,y,Z,c,.018); panes_on(x,y,w*.90,d*.90,Z+.05,h-.09,cols,side,rows,seed=int(s*97+h*31)+seed,**{"t":.05*w+.010,**k}) if rows else None
    if top: box(w*.72,d*.72,.06,x,y,Z+h-.005,top,.012)
    return x,y
def bushes(spots, c="farleaf"):
    for s,t,r in spots: x,y=far(s,t); ball(r,x,y,Z+r*.75,c)

# ---- Chicago
def skyline_chicago():
    "A black tower of bundled tubes with two antennas, a tapered one with crosses, a white one, two round ones like corn, and the wheel on the pier."
    shoreline(seed=1)
    x,y=far(-.72,.02); u=.205; H={(-1,-1):1.20,(0,-1):1.62,(1,-1):.90,(-1,0):1.62,(0,0):2.02,(1,0):2.02,(-1,1):.90,(0,1):1.62,(1,1):1.20}
    for (i,j),h in H.items(): box(u*1.0,u*1.0,h,x+i*u,y+j*u,Z,"farink",.012); panes_on(x+i*u,y+j*u,u*.92,u*.92,Z+.04,h-.10,2,2,round(h/.135),.60,.50,.62,i*7+j+20,.016)
    for q in(.42,.80,1.18,1.60): box(u*3+.02,u*3+.02,.035,x,y,Z+q,"farinkl",.006) if q<.85 else None
    for q in(0,.7): cyl(.016,.46,x+q*u+.02,y+.0,Z+2.0,"farwhite",.003)
    x,y=far(.92,.04); w0,w1,h=.60,.36,1.72; frustum(w0,w0*.86,w1,w1*.86,h,x,y,Z,"farinkl",.015); n=4
    def at(f,t,q): w=w0+(w1-w0)*t; return (x+q*w/2,y-w*.43-.008,Z+h*t) if f else (x+w/2+.008,y+q*w*.43,Z+h*t)
    for f in(1,0):
        for k in range(n):
            a,b=k/n*.96+.01,(k+1)/n*.96+.01
            for q in(-1,1): rod(at(f,a,q*.94),at(f,b,-q*.94),.013,"farwhite")
            rod(at(f,b,-.94),at(f,b,.94),.009,"farwhite")
            for m in range(4):
                t=a+(b-a)*(m+.5)/4; w=w0+(w1-w0)*t
                for q in(-.6,-.2,.2,.6):
                    if (m*3+k+int(q*5))%3: p=at(f,t,q); tiles([(p[0]-.030,p[0]+.030,p[1]-.002,p[1]+.02,p[2]-.022,p[2]+.022)] if f else [(p[0]-.02,p[0]+.002,p[1]-.030,p[1]+.030,p[2]-.022,p[2]+.022)],"glass")
    for q in(-1,1): cyl(.013,.40,x+q*.09,y,Z+h,"farwhite",.003)
    block(.12,.16,.34,.34,1.58,"farwhite",5,5,13,fw=.42,fh=.66,top="far0"); 
    for q in(-1,1): # the round ones
        x,y=far(-2.02+q*.17,.0); cyl(.135,.82,x,y,Z,"far3",.01); cyl(.05,.08,x,y,Z+.82,"far1",.01)
        for k in range(9): cyl(.155,.022,x,y,Z+.20+.068*k,"farwhite",.006); [box(.05,.012,.030,x+.137*math.sin(a),y-.137*math.cos(a),Z+.226+.068*k,"glass",0,a) for a in(-.5,.3,1.1) if (k*5+int(a*4))%3]
    x,y=block(-1.42,.10,.36,.34,1.02,"farteal",4,4,8); x,y=block(1.62,.10,.38,.36,1.12,"farrose",4,4,9); frustum(.38,.36,.04,.04,.22,x,y,Z+1.115,"farbrick",.01)
    x,y=block(.52,-.12,.30,.30,.92,"far3",3,3,7); turned(4,.21,.02,.20,x,y,Z+.915,"farteal",math.pi/4)
    x,y=block(-.10,-.20,.30,.26,.70,"farbrick",3,3,5,top="far1"); block(-2.62,.10,.44,.34,.56,"far0",4,3,4,top="far1"); block(-3.10,.05,.34,.34,.36,"far3",3,3,2); block(2.12,.02,.36,.34,.74,"far0",4,4,6,top="far1"); block(1.30,-.20,.26,.24,.52,"far1",3,2,4)
    x,y=block(-1.66,-.20,.28,.26,.50,"far1",3,3,4); block(2.52,.06,.32,.30,.46,"farbrick",3,3,3)
    s=3.12; x,y=far(s,-.02); z=Z+.42 # the wheel
    ring(.32,.020,x,y,z,"farwhite"); ring(.17,.010,x,y,z,"farwhite")
    for k in range(10): a=TAU*k/10; rod((x,y,z),(x+.32*math.cos(a),y,z+.32*math.sin(a)),.008,"farwhite"); ball(.034,x+.32*math.cos(a),y-.01,z+.32*math.sin(a),("honey","rose","sky")[k%3])
    for q in(-1,1): rod((x,y-.04,z),(x+q*.20,y-.07,Z),.017,"far2")
    box(.62,.26,.05,x,y,Z-.01,"far1",.01)
    bushes([(-3.42,-.05,.09),(-2.86,-.22,.09),(-2.36,-.26,.075),(-1.16,-.30,.08),(.34,-.34,.08),(.72,-.34,.07),(1.72,-.28,.09),(2.32,-.26,.08),(2.76,-.24,.07)])
# ---- the bean
def mirror():
    "Bright polished steel. What it shows is a sky and small towers that only it can see."
    m=bpy.data.materials.new("mirror"); m.use_nodes=True; b=m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value=(.93,.95,.97,1); b.inputs["Metallic"].default_value=1; b.inputs["Roughness"].default_value=.055; mats["mirror"]=m
    def only(o): o.visible_camera=o.visible_diffuse=o.visible_shadow=o.visible_transmission=False; return o
    s=bpy.data.materials.new("skyonly"); s.use_nodes=True; t=s.node_tree; t.nodes.clear(); new=t.nodes.new; e=new("ShaderNodeEmission"); out=new("ShaderNodeOutputMaterial"); g=new("ShaderNodeNewGeometry"); n=new("ShaderNodeVectorMath"); n.operation="NORMALIZE"; p=new("ShaderNodeSeparateXYZ"); r=new("ShaderNodeValToRGB"); L=t.links.new
    L(g.outputs["Position"],n.inputs[0]); L(n.outputs[0],p.inputs[0]); L(p.outputs["Z"],r.inputs[0]); L(r.outputs[0],e.inputs[0]); L(e.outputs[0],out.inputs[0])
    stops=[(0,(.72,.70,.70)),(.02,(1,.93,.84)),(.22,(.80,.91,.98)),(.60,(.45,.70,.93)),(1,(.34,.58,.88))] if not night() else [(0,(.20,.22,.36)),(.02,(.56,.46,.60)),(.25,(.27,.31,.55)),(1,(.12,.15,.34))]
    if snowy() and not night(): stops=[(0,(.90,.93,.97)),(.02,(.97,.97,.99)),(.3,(.80,.88,.96)),(1,(.60,.74,.90))]
    k=r.color_ramp.elements
    for i,(q,c) in enumerate(stops): a=k[i] if i<2 else k.new(q); a.position=q; a.color=(*lin(c),1)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48,ring_count=24,radius=30); o=only(bpy.context.object); o.data.materials.append(s)
    R=random.Random(4); before=set(bpy.data.objects)
    for i in range(26): # towers in a ring around the square
        a=TAU*i/26+R.uniform(-.06,.06); q=R.uniform(7,9); w=R.uniform(.9,1.5); h=R.uniform(3.0,8.5); x,y=q*math.cos(a),q*math.sin(a)
        box(w,w,h,x,y,0,("slate","dusk","haze","clay","steel")[i%5],.02,a)
        if night(): [box(w*.7,w*1.03,.16,x,y,.4+.45*j,"warm",0,a) for j in range(int(h/.45)-1)]
    for o in set(bpy.data.objects)-before: only(o)
def bean():
    "A mirror as big as a house, shaped like a bean."
    box(2.10,1.90,.10,c="slab",b=.035); tiles([(-1.0+.4*i-.006,-1.0+.4*i+.006,-.90,.90,.09,.1015) for i in range(1,5)]+[(-1.0,1.0,-.90+.36*j-.006,-.90+.36*j+.006,.09,.1015) for j in range(1,5)],"seam")
    for o in bpy.data.objects: o.visible_glossy=o.type!="LIGHT" # lamps would show as white squares
    mirror(); bpy.ops.mesh.primitive_uv_sphere_add(segments=160,ring_count=96,radius=1); o=bpy.context.object
    for v in o.data.vertices:
        x,y,z=v.co; up=.66*math.exp(-(x/.50)**2)*max(0,-z)**.7; v.co=(x*1.0,y*.62+.10*(x*x-.4),z*(.66 if z>0 else .56)+up+.03*x)
    low=min(v.co.z for v in o.data.vertices); o.location=(-.02,.16,.10-low-.008); o.data.materials.append(mats["mirror"]); [setattr(p,"use_smooth",True) for p in o.data.polygons]
    for x,y in((-.82,-.70),(.84,-.70)): box(.26,.26,.10,x,y,.09,"seam",.03); ball(.155,x,y,.32,"leaf")
    box(.46,.13,.035,.02,-.76,.19,"wood",.012); [box(.04,.11,.10,.02+q*.16,-.76,.095,"seam",.01) for q in(-1,1)]

# ---- offices
SIGNS={} # name: the middle of the empty board (x, y, z), its width and its height
def signboard(name, w, y, z, h=.34, x=0):
    "An empty bright board on the front. `y` is the wall behind it, `z` its lower edge."
    box(w+.07,.06,h+.07,x,y-.01,z-.035,"ofdark",.02); box(w,.05,h,x,y-.035,z,own("sign",(.955,.95,.94),((1,.95,.86),.80)),.012); SIGNS[name]=((x,round(y-.06,3),round(z+h/2,3)),w,h)
def office3():
    "Tall, slim and all glass."
    box(1.62,1.44,.12,c="ofbase",b=.03); x=0; box(1.30,1.10,.06,z=.115,c="oftrim",b=.02)
    box(.92,.60,3.28,.10,.26,.12,"ofteal",.05); panes_on(.10,.26,.86,.54,3.02,.34,4,3,1,.80,.8,b=.006,t=.036)
    box(1.22,1.02,2.94,0,0,.12,"ofteal",.055); panes_on(0,0,1.12,.92,.66,1.98,5,4,9,.86,.74,b=.007,t=.056,seed=3)
    panes_on(0,0,1.12,.92,2.66,.40,0,4,2,.86,.74,b=.007,t=.056,seed=5)
    box(1.10,.05,.40,0,-.505,.16,"glass",.015); box(.05,.90,.40,.605,0,.16,"glass",.015); tiles([(q-.012,q+.012,-.54,-.52,.16,.56) for q in(-.33,-.11,.11,.33)],"ofdark",.003); box(.70,.30,.05,0,-.64,.56,"ofdark",.02)
    signboard("office3",1.08,-.51,2.66); box(1.28,1.08,.07,z=3.04,c="oftrim",b=.025); box(.98,.66,.06,.10,.26,3.38,"oftrim",.02); cyl(.018,.40,.34,.34,3.42,"oftrim",.003); ball(.04,.34,.34,3.84,lit_("beat",(1,.22,.30)))
    for q in(-.70,.70): box(.20,.20,.12,q,-.58,.115,"oftrim",.03); ball(.13,q,-.58,.33,"leaf")


def office_windows(x, y, w, d, z, h, cols, side, rows, seed=1, fw=.60, fh=.58, day=("glass","pane2")): panes_on(x,y,w*.92,d*.90,z,h,cols,side,rows,fw,fh,.74,seed,.05*w+.022,.008,day)
def office1():
    "Three floors of brick and glass."
    box(1.90,1.56,.12,c="ofbase",b=.03); w,d,y=1.66,1.16,.08; f=y-d/2
    box(w,d,1.52,0,y,.11,"ofbrick",.045)
    for k in range(3): # long windows, a floor each
        z=.20+.355*k
        if k: box(1.50,.05,.27,0,f,z+.03,"ofdark",.02); tiles([(-.735+.2475*i,-.735+.2475*i+.23,f-.045,f-.02,z+.045,z+.285) for i in range(6)],"glass",.008)
        box(.05,1.0,.27,w/2,y,z+.03,"ofdark",.02); tiles([(w/2+.02,w/2+.045,y-.49+.2475*i,y-.49+.2475*i+.235,z+.045,z+.285) for i in range(4)],"glass",.008)
    for q in(-.52,.52): box(.46,.05,.29,q,f,.21,"glass",.015)
    box(.44,.07,.40,0,f,.11,"ofdark",.02); [box(.18,.03,.33,q,f-.035,.13,"glass",.01) for q in(-.10,.10)]; box(.62,.26,.05,0,f-.13,.52,"oftrim",.02)
    box(w+.10,d+.10,.07,0,y,1.62,"oftrim",.025); box(.42,.36,.16,.38,y+.20,1.68,"ofstone",.03); box(.24,.30,.12,-.36,y+.24,1.68,"steel",.03); signboard("office1",1.50,f,1.24)
    pot(-.44,-.66,"coral",1.0,.11); pot(.44,-.66,"coral",1.0,.11)
def office2():
    "Seven floors of pale stone."
    box(1.90,1.60,.12,c="ofbase",b=.03); w,d,y=1.50,1.14,.08; f=y-d/2
    box(w+.10,d+.10,.50,0,y,.11,"ofstone",.04); box(w+.16,d+.16,.06,0,y,.59,"oftrim",.02); box(w,d,2.36,0,y,.62,"ofstone",.05); box(w+.10,d+.10,.07,0,y,2.97,"oftrim",.025); box(.80,.56,.24,.10,y+.10,3.03,"ofstone",.03); box(.88,.64,.05,.10,y+.10,3.26,"oftrim",.02)
    office_windows(0,y,w,d,.68,1.80,5,4,6,2); panes_on(0,y,w*.92,d*.90,2.50,.42,0,4,1,.60,.58,1,3,.05*w+.022,.008)
    for q in(-.50,.50): box(.42,.05,.30,q,f-.05,.21,"glass",.015)
    box(.05,.92,.30,w/2+.05,y,.21,"glass",.015); box(.42,.07,.38,0,f-.05,.11,"ofdark",.02); [box(.17,.03,.31,q,f-.09,.13,"glass",.01) for q in(-.095,.095)]; signboard("office2",1.36,f,2.52)
    for q in(-.72,.72): ball(.12,q,-.66,.22,"leaf")
def crown(w, x, y, z):
    "A golden top in two steps with a steep roof."
    for q,h,n in((1,.24,6),(.74,.22,5)):
        W=w*q; D=w*.84*q; box(W,D,h+.01,x,y,z,"gold",.03); box(W+.03,D+.03,.04,x,y,z+h-.03,"gold",.015)
        tiles([(x-W*.43+W*.86*(i+.5)/n-.042,x-W*.43+W*.86*(i+.5)/n+.042,y-D/2-.012,y-D/2+.01,z+.05,z+h-.06) for i in range(n)]+[(x+W/2-.01,x+W/2+.012,y-D*.43+D*.86*(i+.5)/n-.036,y-D*.43+D*.86*(i+.5)/n+.036,z+.05,z+h-.06) for i in range(n)],"warm" if night() else "amber"); z+=h
    frustum(w*.60,w*.50,.05,.05,.62,x,y,z,"gold",.02)
def office4():
    "The grandest: columns at the door, a high tower, a golden crown and a flag."
    box(1.94,1.70,.12,c="ofbase",b=.03); y=.10; box(1.70,1.30,.60,0,y,.11,"ofnavy",.045); box(1.80,1.40,.08,0,y,.70,"ofstone",.025); f=y-.65
    for i in range(6): cyl(.055,.56,-.75+.30*i,f-.09,.13,"ofstone",.012)
    box(1.72,.26,.06,0,f-.08,.68,"ofstone",.02); box(.36,.07,.44,0,f,.12,"gold",.025); box(.27,.05,.36,0,f-.03,.12,"glass",.015); [window(q,f,.24,.18,.32) for q in(-.60,-.30,.30,.60)]; [window(.85,q,.24,.20,.32,side=True) for q in(-.30,.02,.34)]
    w,d=1.40,1.12; f=y-d/2; box(w,d,2.62,0,y,.76,"ofnavy",.05); panes_on(0,y,w*.90,d*.88,.84,1.98,5,4,8,.50,.72,.74,7,.05*w+.020,.008)
    for i in range(6): q=-w*.45+w*.18*i; box(.055,.07,2.04,q,f,.80,"gold" if i in(0,5) else "ofstone",.012)
    for i in range(5): q=y-d*.44+d*.22*i; box(.07,.055,2.58,w/2,q,.80,"gold" if i in(0,4) else "ofstone",.012)
    panes_on(0,y,w*.90,d*.88,2.90,.42,0,4,1,.50,.72,1,4,.05*w+.020,.008); signboard("office4",1.28,f,2.94)
    box(w+.12,d+.12,.08,0,y,3.36,"ofstone",.025); crown(1.16,0,y,3.43); cyl(.018,.36,0,y,4.46,"white",.003); ball(.035,0,y,4.84,"gold")
    P=[(0,0),(.16,.035),(.30,-.01),(.44,.02)]; prism([(a,b) for a,b in P]+[(a,b+.24) for a,b in P[::-1]],.026,.02,y,4.55,"coral",.006)
    for q in(-.80,.80): box(.20,.20,.12,q,-.70,.115,"ofstone",.03); ball(.12,q,-.70,.32,"leaf")

# ---- more skylines
def curtain(P, cols, rows, c="glass", fw=.62, fh=.6, off=.012, lit=.7, seed=1):
    "Windows on any flat or slanted side, its corners given from below left, counter-clockwise."
    a,b,e,d=[Vector(p) for p in P]; n=(b-a).cross(d-a).normalized()*off; r=random.Random(seed); A=[[],[]]; F=[[],[]]
    at=lambda u,v: (a.lerp(b,u)).lerp(d.lerp(e,u),v)+n
    for j in range(rows):
        for i in range(cols):
            k=0 if r.random()<lit else 1; q=len(A[k]); u0,u1,v0,v1=(i+.5-fw/2)/cols,(i+.5+fw/2)/cols,(j+.5-fh/2)/rows,(j+.5+fh/2)/rows; A[k]+=[at(u0,v0),at(u1,v0),at(u1,v1),at(u0,v1)]; F[k].append((q,q+1,q+2,q+3))
    for k,cc in enumerate((c,"pane" if night() else "pane2")):
        if A[k]: mesh(A[k],F[k],cc,0,False)
def roundpanes(x, y, r, z, h, rows, n=22, fw=.55, fh=.6, seed=1):
    for i in range(n):
        a,b=[TAU*(i+q)/n-RIGHT for q in(.5-fw/2,.5+fw/2)]
        if -2.7<a<1.2: curtain([(x+r*math.cos(t),y+r*math.sin(t),z+q) for t,q in((a,0),(b,0),(b,h),(a,h))],1,rows,fw=1,fh=fh,off=.008,seed=seed+i)
def hill(s, t, rx, ry, h, c): x,y=far(s,t); o=dome(1,x,y,Z-.05,c); o.scale=(rx,ry,h); o.rotation_euler[2]=math.radians(30); return x,y
def smallpalm(s, t, k=.5, seed=1, lean=.16): x,y=far(s,t); put(lambda: palm_tree([(0,0,-.02),(lean*.2,0,.40),(lean*.6,0,.86),(lean,0,1.30)],.060,None,.80,seed),x,y,Z,k,math.radians(30))
def skyline_losangeles():
    "The round tower with its glass crown, dry hills behind with a white observatory, and palms along the beach."
    shoreline(seed=5,W=.56)
    hill(-2.15,.40,1.30,.42,.62,"farhill"); hill(-1.0,.50,.95,.36,.40,"farhill2"); x,y=hill(2.35,.42,1.15,.40,.52,"farhill2"); hill(1.35,.50,.9,.34,.36,"farhill")
    x,y=far(-2.25,.34); z=Z+.54; box(.46,.16,.13,x,y,z,"farwhite",.015); cyl(.09,.15,x,y-.03,z,"farwhite",.01); dome(.10,x,y-.03,z+.15,"farsteel"); [(cyl(.05,.12,x+q*.21,y-.03,z,"farwhite",.008),dome(.055,x+q*.21,y-.03,z+.12,"farsteel")) for q in(-1,1)]; tiles([(x-.17+.075*i,x-.14+.075*i,y-.09,y-.07,z+.04,z+.09) for i in range(5)],"glass")
    x,y=far(.12,.02) # the round one
    for rr,h0,h1 in((.250,0,1.10),(.222,1.10,1.46),(.190,1.46,1.74)): cyl(rr,h1-h0,x,y,Z+h0,"farwhite",.012); roundpanes(x,y,rr,Z+h0+.03,h1-h0-.05,round((h1-h0)/.105),22,seed=int(rr*99))
    cyl(.165,.15,x,y,Z+1.74,"glass",.01); cyl(.175,.025,x,y,Z+1.88,"farwhite",.006); [cyl(.262,.03,x,y,Z+q,"far1",.008) for q in(.04,1.08)]
    x,y=block(-.62,.10,.40,.34,1.36,"farteal",4,3,11); prism([(-.20,0),(.20,0),(.20,.06),(.10,.20),(-.02,.27),(-.20,.30)],.34,x,y,Z+1.355,"farteal",.012); cyl(.012,.42,x-.12,y,Z+1.62,"farwhite",.003)
    x,y=block(.78,.12,.36,.34,1.26,"farink",4,4,11,fw=.5); block(1.28,.06,.34,.34,1.02,"farrose",4,4,8,top="far1"); x,y=block(-.22,-.24,.30,.28,.78,"far3",3,3,6,top="farwhite")
    x,y=block(.52,-.22,.30,.28,.70,"farsteel",3,3,6); prism(arch(.30,.17,.15),.28,x,y,Z+.695,"far2",.01)
    x,y=far(-1.28,-.06); box(.46,.34,.30,x,y,Z,"farwhite",.012); panes_on(x,y,.42,.30,Z+.04,.24,5,4,2,t=.03); box(.22,.20,.88,x,y,Z,"farwhite",.012); panes_on(x,y,.19,.17,Z+.34,.50,3,3,5,fw=.42,t=.026); box(.17,.16,.10,x,y,Z+.875,"farwhite",.01); turned(4,.12,.012,.17,x,y,Z+.97,"far1",math.pi/4,.006) # city hall
    block(1.76,-.04,.36,.32,.64,"far0",4,3,5,top="far1"); block(1.06,-.24,.28,.26,.44,"farbrick",3,3,3); block(-1.80,-.06,.36,.30,.44,"far3",4,3,3)
    for s,w,h,c in((-2.42,.30,.22,"farrose"),(-2.86,.26,.17,"far4"),(2.28,.32,.24,"far3"),(2.70,.26,.18,"farrose"),(3.08,.24,.15,"far4")): block(s,-.12,w,.24,h,c,2,2,1,fw=.4,fh=.45)
    for i,(s,t,k) in enumerate(((-3.34,-.10,.60),(-3.06,-.30,.46),(-2.10,-.34,.52),(-1.56,-.36,.40),(-.62,-.38,.44),(.14,-.40,.50),(.84,-.40,.40),(1.48,-.36,.52),(2.02,-.34,.42),(2.50,-.36,.50),(3.36,-.16,.60))): smallpalm(s,t,k,i+1,.18 if i%2 else -.16)
def skyline_newyork():
    "The one with the needle, the one with the silver crown, the tall glass one, a thin white one, and a stone bridge."
    shoreline(L=3.05,seed=9,at=.62)
    x,y=far(-.52,.02); z=Z
    for w,d,h0,h1 in((.66,.54,0,.34),(.54,.44,.34,.62),(.42,.36,.62,1.36),(.32,.28,1.36,1.58),(.22,.20,1.58,1.72)): box(w,d,h1-h0+.01,x,y,z+h0,"farstone",.012); panes_on(x,y,w*.88,d*.88,z+h0+.02,h1-h0-.03,max(3,round(w/.085)),max(3,round(d/.085)),max(1,round((h1-h0)/.095)),.42,.70,seed=int(w*90),t=.06*w+.008)
    cyl(.075,.14,x,y,z+1.72,"farwhite",.01,r2=.05); cyl(.036,.12,x,y,z+1.85,"farsteel",.006,r2=.018); cyl(.010,.34,x,y,z+1.96,"farwhite",.002)
    x,y=far(.62,.06)
    for w,h0,h1 in((.44,0,.52),(.32,.52,1.24)): box(w,w,h1-h0+.01,x,y,z+h0,"farwhite",.012); panes_on(x,y,w*.88,w*.88,z+h0+.02,h1-h0-.03,4,4,round((h1-h0)/.10),.5,.62,seed=int(w*50),t=.06*w+.008)
    for k in range(5): # the silver crown, arch over arch
        w=.32-.058*k; h=.20; q=z+1.22+.095*k
        for t in(0,RIGHT): prism(arch(w,h+w*.18,w/2),w*.96,x,y,q,"farsteel",.008,t)
        if k<4: curtain([(x-w*.17,y-w*.49,q+h*.32),(x+w*.17,y-w*.49,q+h*.32),(x+.004,y-w*.49,q+h*.80),(x-.004,y-w*.49,q+h*.80)],1,1,"warm",1,1,.006,1); curtain([(x+w*.49,y-w*.17,q+h*.32),(x+w*.49,y+w*.17,q+h*.32),(x+w*.49,y+.004,q+h*.80),(x+w*.49,y-.004,q+h*.80)],1,1,"warm",1,1,.006,1)
    cyl(.030,.44,x,y,z+1.78,"farsteel",.003,r2=.004)
    x,y=far(1.98,.04); a=.23; h=1.94; b0=.18; box(2*a,2*a,b0+.01,x,y,z,"far0",.008) # the tall glass one: a square that turns into another
    B=[(x-a,y-a),(x+a,y-a),(x+a,y+a),(x-a,y+a)]; T=[(x,y-a),(x+a,y),(x,y+a),(x-a,y)]; V=[(*p,z+b0) for p in B]+[(*p,z+h) for p in T]
    mesh(V,[(i,(i+1)%4,4+i) for i in range(4)]+[(4+i,(i+1)%4,4+(i+1)%4) for i in range(4)]+[(4,5,6,7),(3,2,1,0)],"far2",.004)
    L=lambda p,q,t: tuple(Vector(p).lerp(Vector(q),t))
    for i in(0,1): curtain([V[i],V[i+1],L(V[i+1],V[4+i],.93),L(V[i],V[4+i],.93)],4,18,fw=.74,fh=.62,off=.006,seed=i+3)
    for i in(0,3,1): p=V[(i+1)%4]; curtain([L(p,V[4+i],.07),L(p,V[4+(i+1)%4],.07),V[4+(i+1)%4],V[4+i]],4,18,fw=.74,fh=.62,off=.006,seed=i+8)
    cyl(.10,.04,x,y,z+h,"farwhite",.006); cyl(.014,.46,x,y,z+h+.03,"farwhite",.002)
    block(-1.18,.14,.20,.20,1.66,"farwhite",3,3,15,fw=.60,fh=.60); block(.10,.16,.34,.32,1.16,"far2",4,4,10,top="far0"); block(1.18,.14,.38,.34,1.22,"farteal",4,4,10); x,y=block(1.50,-.16,.30,.28,.76,"farbrick",3,3,6); 
    x,y=block(1.10,-.24,.28,.26,.56,"far1",3,3,4); block(.16,-.24,.32,.28,.66,"farrose",3,3,5); x,y=block(-.98,-.20,.30,.28,.60,"farbrick",3,3,5); cyl(.055,.09,x,y,z+.64,"farstone",.008); turned(24,.07,.008,.06,x,y,z+.73,"far1"); [cyl(.007,.05,x+q,y+p,z+.595,"farink",.001) for q in(-.04,.04) for p in(-.04,.04)]
    block(-1.60,.04,.38,.34,.98,"far3",4,4,8); x,y=block(-1.98,-.06,.32,.30,.58,"far0",3,3,4,top="far1"); block(2.52,.04,.36,.34,1.06,"far3",4,4,9,top="farwhite"); block(2.40,-.24,.26,.24,.48,"farrose",3,2,3); block(2.94,.02,.32,.30,.68,"farbrick",3,3,5); block(3.30,-.04,.26,.26,.40,"far0",3,3,3); block(.66,-.30,.26,.22,.40,"far3",3,2,3)
    x0,y0=far(-3.52,.62); L_=1.50; top=.88; dz=.36 # the bridge
    for q in(.36,1.14):
        X=x0+q; box(.17,.46,.10,X,y0,0,"far1",.015); o=cyl(1,.008,X,y0,-.004,"foam",0); o.scale=(.19,.33,1)
        for p in(-1,0,1): box(.11,.075,top-.02,X,y0+p*.150,0,"farbrick",.010)
        box(.11,.375,.10,X,y0,.20,"farbrick",.010); box(.13,.40,.12,X,y0,top-.12,"farbrick",.012); box(.16,.43,.035,X,y0,top-.01,"far1",.008)
        for p in(-1,1): prism([(-.075,.0),(-.075,.12),(.075,.12),(.075,0),(.05,.05),(0,.09),(-.05,.05)],.11,X,y0+p*.075,top-.22,"farbrick",.004,RIGHT)
    box(.24,.42,dz+.02,x0+L_+.02,y0,0,"farstone",.012); box(.20,.40,dz+.02,x0-.04,y0,0,"farstone",.012); o=cyl(1,.008,x0-.04,y0,-.004,"foam",0); o.scale=(.21,.30,1)
    box(L_+.10,.30,.045,x0+L_/2,y0,dz,"farstone",.010)
    for p in(-1,1):
        yy=y0+p*.15; cab=lambda u: top-.02-(4*(u-.36)*(1.14-u)/.78**2)*(top-dz-.12) if .36<=u<=1.14 else top-.02-(abs(u-(.36 if u<.36 else 1.14))/.36)*(top-dz-.04)
        U=[.0+.05*i for i in range(31)]; [rod((x0+a_,yy,cab(a_)),(x0+b_,yy,cab(b_)),.011,"farwhite") for a_,b_ in zip(U,U[1:])]; [rod((x0+u,yy,dz+.03),(x0+u,yy,cab(u)),.005,"farwhite") for u in U[1:-1:2]]
        [ball(.016,x0+u,yy,cab(u)+.012,"warm") for u in U[::3]]
    bushes([(-2.26,-.24,.085),(-.66,-.38,.08),(-.24,-.36,.07),(.38,-.40,.075),(1.32,-.36,.08),(1.90,-.34,.09),(2.12,-.36,.065),(2.76,-.30,.08),(3.44,-.22,.08)])
def skyline_nashville():
    "The tower with two pointed ears, lower blocks, many trees and the white bridge for walking."
    shoreline(L=2.62,seed=14,at=-1.0)
    x,y=far(-.62,.02); w,d=.60,.40; arc=[(.17*math.cos(a),1.40-.24*math.sin(a)) for a in [math.pi*k/14 for k in range(15)]]
    half=[(w/2,0),(w/2,1.10),(w/2-.02,1.42),(w/2-.045,1.50),(w/2-.075,1.86),(w/2-.105,1.50)]; prism([(-p,q) for p,q in half[:1]]+half+arc+[(-p,q) for p,q in half[:0:-1]],d,x,y,Z,"farinkl",.012)
    box(w+.10,d+.08,.30,x,y,Z,"far0",.015); panes_on(x,y,w*.96,d*.9,Z+.05,.22,6,4,2,t=.045); curtain([(x-w*.46,y-d/2,Z+.33),(x+w*.46,y-d/2,Z+.33),(x+w*.46,y-d/2,Z+1.10),(x-w*.46,y-d/2,Z+1.10)],7,9,off=.010,seed=4); curtain([(x+w/2,y-d*.42,Z+.33),(x+w/2,y+d*.42,Z+.33),(x+w/2,y+d*.42,Z+1.08),(x+w/2,y-d*.42,Z+1.08)],4,9,off=.010,seed=5)
    for q in(-1,1): curtain([(x+q*.225-.045,y-d/2,Z+1.13),(x+q*.225+.045,y-d/2,Z+1.13),(x+q*.225+.035,y-d/2,Z+1.42),(x+q*.225-.035,y-d/2,Z+1.42)],1,3,"warm",.8,.6,.010,1)
    block(-1.24,.10,.38,.34,1.04,"farteal",4,4,9,top="far0"); block(.02,.12,.36,.34,.96,"farwhite",4,4,8,fw=.45,top="far1"); x,y=block(-1.72,.02,.36,.34,.76,"far3",4,4,6); frustum(.36,.34,.05,.05,.15,x,y,Z+.755,"farrose",.01)
    x,y=far(.50,.04); cyl(.19,.78,x,y,Z,"far2",.012); roundpanes(x,y,.19,Z+.04,.70,7,18); cyl(.13,.06,x,y,Z+.775,"far0",.01)
    block(-2.20,.06,.34,.32,.54,"farbrick",3,3,4,top="far1"); block(-.24,-.24,.30,.26,.52,"farbrick",3,3,4); block(-1.10,-.24,.30,.26,.46,"far1",3,3,3); block(.94,.06,.34,.30,.52,"farrose",3,3,4,top="farwhite")
    x,y=far(-2.72,.0); box(.42,.34,.24,x,y,Z,"farbrick",.012); gable(.48,.40,.20,x,y,Z+.235,"far2",.012); tiles([(x-.13+.10*i,x-.08+.10*i,y-.185,y-.16,Z+.06,Z+.17) for i in range(3)],"warm"); block(-1.52,-.28,.22,.20,.26,"farbrick",2,2,2); block(1.26,-.04,.24,.24,.30,"far3",2,2,2)
    s0,s1,z=1.36,3.42,.30; P=lambda s,t,q: (*far(s,t),q); n=3; l=(s1-s0)/n # the bridge
    for t in(-.10,.10):
        for k in range(n):
            a=s0+l*k; arc=[(a+l*i/12,z+.03+.30*math.sin(math.pi*i/12)) for i in range(13)]; [rod(P(p[0],t,p[1]),P(q[0],t,q[1]),.017,"farwhite") for p,q in zip(arc,arc[1:])]
            for i in(2,4,6,8,10): rod(P(arc[i][0],t,z),P(*[arc[i][0],t,arc[i][1]]),.009,"farwhite"); 
            for i in(2,4,6,8): j=i+2; lo,hi=(i,j) if i<6 else (j,i); rod(P(arc[lo][0],t,arc[lo][1]),P(arc[hi][0],t,z),.007,"farwhite")
        rod(P(s0-.1,t,z),P(s1+.08,t,z),.020,"farwhite")
    A,B=far(s0-.12),far(s1+.10); m=((A[0]+B[0])/2,(A[1]+B[1])/2); o=box(s1-s0+.22,.22,.035,*m,z-.02,"farstone",.008,math.radians(30))
    for k in range(n+1): xx,yy=far(s0+l*k); box(.09,.26,z+.02,xx,yy,-.02,"far1",.010,math.radians(30)); box(.14,.32,.06,xx,yy,0,"far1",.01,math.radians(30)); o=cyl(1,.008,xx,yy,-.004,"foam",0); o.scale=(.15,.24,1)
    for k in range(9): ball(.018,*P(s0+(s1-s0)*(k+.5)/9,-.12,z+.045),"warm")
    shoreline(L=.26,W=.20,seed=3,at=3.46)
    bushes([(-3.38,.02,.13),(-3.16,-.16,.11),(-3.02,.10,.12),(-2.42,-.24,.11),(-2.14,-.26,.09),(-1.86,-.26,.10),(-.74,-.36,.09),(-.48,-.38,.08),(.18,-.30,.11),(.42,-.32,.09),(.76,-.26,.11),(1.08,-.26,.08),(1.44,.10,.10),(3.52,.02,.10),(3.42,-.06,.07)])

# ---- more landmarks
def flatshape(outer, holes, d, x, y, z, c, b=.02, turn=0):
    "A thick letter or sign with holes in it. It faces the front."
    cu=bpy.data.curves.new("f","CURVE"); cu.dimensions="2D"; cu.fill_mode="BOTH"; cu.extrude=d/2-b; cu.bevel_depth=b; cu.bevel_resolution=3; cu.offset=-b
    for pts in [outer]+list(holes):
        sp=cu.splines.new("POLY"); sp.points.add(len(pts)-1); sp.use_cyclic_u=True
        for q,(u,v) in zip(sp.points,pts): q.co=(u,v,0,1)
    o=bpy.data.objects.new("f",cu); bpy.context.collection.objects.link(o); cu.materials.append(mat(c)); o.location=(x,y,z); o.rotation_euler=(RIGHT,0,turn); return o
def closed(pts, n=10):
    "A smooth line all the way round."
    k=len(pts); P=[Vector((*p,0)) for p in pts]; out=[]
    for i in range(k):
        a,b,c,d=P[i-1],P[i],P[(i+1)%k],P[(i+2)%k]
        for j in range(n): t=j/n; v=.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3); out.append((v.x,v.y))
    return out
def hillsign():
    "Our own name on a dry hill, in big white letters."
    def lump(rx,ry,h,x,y,c,seed,z=0):
        o=dome(1,0,0,0,c); 
        for v in o.data.vertices: k=1+.10*noise.noise(Vector((v.co.x*2.2+seed,v.co.y*2.2,v.co.z*2))); v.co=(v.co.x*rx*k,v.co.y*ry*k,(v.co.z**1.15)*h*k)
        o.location=(x,y,z); return o
    cyl(1,.05,0,0,0,"dry2",.02,n=96).scale=(1.18,.96,1); lump(1.10,.86,.62,0,.06,own("bare",(.84,.71,.52),((1,1,1),0)) if snowy() else "dry",1,.03) # no snow behind the white letters; lump(.66,.52,.98,.34,.36,"dry",5,.03); lump(.56,.46,.74,-.46,.34,"dry",9,.03)
    c=own("letters",(.985,.98,.965),((1,.93,.80),.62)); t=.155; h=.70; w=.50
    P=[(0,0),(t,0),(t,h*.36),(w-.10,h*.36),(w,h*.36+.10),(w,h-.10),(w-.10,h),(0,h)]; hole=[(t,h*.36+t*.80),(t,h-t*.88),(w-t*.95,h-t*.88),(w-t*.95,h*.36+t*.80)]
    for k,(q,y,z) in enumerate(((-.84,-.50,.36),(-.17,-.56,.40),(.23,-.50,.38))):
        flatshape(P if k!=1 else [(0,0),(t*1.18,0),(t*1.18,h),(0,h)],[hole] if k!=1 else [],.10,q,y,z,c,.018)
        for u in((.07,) if k!=1 else (.09,)): rod((q+u,y+.05,z+.42),(q+u,y+.34,z-.02),.020,"woodl"); rod((q+u*.96+.0,y+.02,z+.02),(q+u*.96,y+.04,z-.36),.024,"woodl")
    for x,y,z,s in((-.98,-.30,.12,.12),(-.72,-.66,.12,.13),(-.10,-.80,.08,.10),(.46,-.72,.10,.12),(.92,-.40,.14,.13),(.98,.06,.16,.11),(.74,.42,.62,.12),(.10,.34,.90,.11),(-.62,.30,.66,.12),(-.95,.12,.24,.12),(.34,.30,1.0,.09)): ball(s,x,y,z,"scrub",(1.15,1.05,.80))
def star_plan(n, r0, r1): return [((r0 if k%2==0 else r1)*math.cos(TAU*k/(2*n)-RIGHT),(r0 if k%2==0 else r1)*math.sin(TAU*k/(2*n)-RIGHT)) for k in range(2*n)]
def solid(pts, z, h, c, b=.02, x=0, y=0): n=len(pts); return mesh([(x+p,y+q,z) for p,q in pts]+[(x+p,y+q,z+h) for p,q in pts],[tuple(range(n))[::-1],tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],c,b)
def folds(prof, c, x, y, z, n=11, deep=.05, seg=132, lean=(0,0)):
    "Cloth that hangs in folds, turned from (radius, height)."
    P=[(p.x,p.z) for p in soft([(r,0,h) for r,h in prof],6)]; H=P[-1][1]; v=[]; f=[]; R=len(P)
    for r,h in P:
        t=h/H; k=deep*(1-t)**.7
        for i in range(seg): a=TAU*i/seg; q=r*(1+k*(abs(math.cos(n*a/2+.9*t))*2-1.1)); v.append((x+q*math.cos(a)+lean[0]*t,y+q*.86*math.sin(a)+lean[1]*t,z+h))
    for j in range(R-1): f+=[(j*seg+i,j*seg+(i+1)%seg,(j+1)*seg+(i+1)%seg,(j+1)*seg+i) for i in range(seg)]
    f+=[tuple(range(seg))[::-1],tuple((R-1)*seg+i for i in range(seg))]; return mesh(v,f,c)
def liberty():
    "The lady with the torch, small and round, on her star."
    solid(star_plan(11,1.0,.78),0,.16,"farstone",.025); solid(star_plan(11,.90,.70),.15,.05,"shoregreen",.015); box(.92,.92,.12,z=.18,c="farstone",b=.025); frustum(.76,.76,.60,.60,.50,0,0,.29,"farstone",.025); box(.70,.70,.07,z=.78,c="slab",b=.02); box(.58,.58,.05,z=.84,c="farstone",b=.015)
    for q in(-.16,0,.16): window(q,-.350,.40,.085,.20); window(.350,q,.40,.085,.20,side=True)
    box(.86,.86,.045,z=.29,c="slab",b=.012); z=.88
    folds([(.265,0),(.275,.05),(.255,.32),(.235,.54),(.220,.70),(.200,.80),(.14,.90),(.08,.94)],"verd",0,0,z,13,.13)
    o=sweep([(-.17,-.09,z+.80),(-.05,-.170,z+.66),(.09,-.185,z+.50),(.21,-.10,z+.37),(.245,.02,z+.32)],[.045,.058,.062,.058,.04],"verd")
    ball(.185,0,-.01,z+1.08,"verd",(1,.98,1.02)); ball(.190,0,.045,z+1.09,"verdd",(1.02,.92,1.0)); cyl(.196,.062,0,-.005,z+1.15,"verd",.018)
    for k in range(7): a=math.radians(-75+25*k); d=(math.sin(a),math.cos(a)); o=sweep([(.15*d[0],-.03,z+1.19+.06*d[1]),(.36*d[0],-.05,z+1.19+.28*d[1])],[.030,.012],"verd")
    sweep([(-.13,0,z+.76),(-.27,-.02,z+.90),(-.33,-.03,z+1.14),(-.34,-.03,z+1.34)],[.075,.070,.060,.054],"verd"); cyl(.048,.12,-.34,-.03,z+1.34,"verdd",.01,r2=.070); cyl(.098,.032,-.34,-.03,z+1.45,"verdd",.01)
    ball(.082,-.34,-.03,z+1.55,"honey",(1,1,1.1)); cyl(.066,.16,-.34,-.03,z+1.57,"honey",.004,r2=.004)
    sweep([(.16,-.02,z+.76),(.275,-.07,z+.62),(.23,-.20,z+.53)],[.070,.064,.055],"verd"); o=box(.20,.055,.28,.165,-.235,z+.50,"verdd",.022); o.rotation_euler=(math.radians(-10),math.radians(9),math.radians(16))
def guitar():
    "A guitar as high as a house, with lights all the way round."
    cyl(.86,.10,c="slab",b=.035); cyl(.60,.08,z=.09,c="farstone",b=.025)
    for q in(-1,1): box(.09,.09,1.30,q*.27,.17,.14,"ofdark",.02)
    R=[(.0,.0),(.30,.035),(.52,.20),(.585,.44),(.50,.66),(.375,.83),(.405,1.02),(.40,1.20),(.26,1.34),(.0,1.375)]; pts=closed(R+[(-a,b) for a,b in R[-2:0:-1]],8); z=.22; mid=(0,.62)
    inn=lambda k: [(mid[0]+(a-mid[0])*k,mid[1]+(b-mid[1])*k) for a,b in pts]
    prism(pts,.26,0,0,z,"bootred",.045); prism(inn(.90),.03,0,-.135,z,"sheet",.012); P=inn(.955); L=0; last=Vector((*P[0],0)); total=sum((Vector((*a,0))-Vector((*b,0))).length for a,b in zip(P,P[1:]+P[:1])); n=30; step=total/n; go=0
    for a in P[1:]+P[:1]:
        p=Vector((*a,0)); l=(p-last).length
        while go<=L+l and go<total-.01: q=last.lerp(p,(go-L)/l if l else 0); ball(.030,q.x,-.145,z+q.y,lit_("nyellow",NEON["nyellow"])); go+=step
        L+=l; last=p
    cyl(.165,.02,0,-.155,z+.86,"boottan",.006,axis="y"); cyl(.135,.03,0,-.157,z+.86,"ofdark",.006,axis="y"); box(.34,.05,.075,0,-.165,z+.33,"cocoa",.018); prism(closed([(.10,.95),(.30,.86),(.36,.66),(.20,.52),(.17,.70)],6),.016,0,-.155,z-.0,"cocoa",.005)
    box(.155,.10,.98,0,-.12,z+1.10,"boottan",.02); box(.135,.03,1.02,0,-.180,z+1.02,"cocoa",.008); [box(.135,.012,.014,0,-.198,z+1.10+.105*k,"honey",.002) for k in range(9)]
    prism([(-.085,0),(.085,0),(.135,.09),(.125,.36),(.05,.40),(-.05,.40),(-.125,.36),(-.135,.09)],.09,0,-.11,z+2.06,"bootred",.02)
    for q in(-1,1): [(rod((q*.10,-.11,z+2.17+.10*k),(q*.185,-.11,z+2.17+.10*k),.014,"steel"),ball(.030,q*.20,-.11,z+2.17+.10*k,"cream",(1,.8,1))) for k in range(3)]
    for k in range(4): q=-.045+.03*k; rod((q,-.196,z+.36),(q*.8,-.206,z+2.10),.0055,"snow")
    for x,y,s in((-.62,-.34,.11),(-.46,-.50,.08),(.60,-.36,.11),(.44,-.52,.075)): ball(s,x,y,.10+s*.7,"scrub")

# ---- small things from their streets
def bighotdog(x, y, z, s, turn=0):
    def f():
        for q in(-1,1): o=ball(.17,0,q*.105,.13,"bun",(3.3,.95,.95)); o.rotation_euler[0]=q*.25
        capsule((-.60,0,.215),(.60,0,.215),.095,"sausage"); [ball(.10,q*.62,0,.215,"sausage") for q in(-1,1)]
        tube([(-.56+.08*k,(.045 if k%2 else -.045),.312) for k in range(15)],.022,"mustardy"); r=random.Random(3)
        for k in range(14): ball(.026,-.54+.082*k,.075*(-1 if k%2 else 1)+r.uniform(-.01,.01),.285,"relish" if k%3 else "coral")
    put(f,x,y,z,s,turn)
def hotdog():
    "A stand with a very big hot dog on its roof and an umbrella beside it."
    box(1.80,1.40,.08,c="slab",b=.03); x,y=-.22,.14; f=y-.42
    box(1.10,.84,.44,x,y,.08,"coral",.045); box(1.18,.98,.06,x,y-.05,.50,"white",.02); box(.98,.70,.50,x,y+.04,.54,indoors("butter"),.03); box(.86,.03,.36,x,f+.095,.60,"warm",.01)
    for q in(-1,1): box(.07,.07,.52,x+q*.51,f+.04,.54,"white",.018); box(.07,.07,.52,x+q*.51,y+.38,.54,"white",.018)
    box(1.26,1.02,.09,x,y-.03,1.05,"white",.035); awning(1.14,x,f-.02,1.04,"coral",.24,7); bighotdog(x,y-.02,1.13,1.02,math.radians(-6))
    [cyl(.032,.12,x+q,f-.06,.56,c,.010,r2=.020) for q,c in((-.34,"coral"),(-.25,"mustardy"))]; tiles([(x-.50+.25*i,x-.375+.25*i,f-.012,f+.01,.14,.46) for i in range(4)],"white",.004)
    parasol(.64,-.34,1.12,"mustardy",.08); [cyl(.075,.16,.64+a,-.34+b,.08,"coral",.02) for a,b in((-.22,-.12),(.20,-.18))]
def tourboat():
    "A long flat boat for looking up at the towers. The water is at height 0."
    hull=[(-1.36,-.30),(-1.30,-.34),(.86,-.34),(1.20,-.20),(1.40,0),(1.20,.20),(.86,.34),(-1.30,.34),(-1.36,.30)]; solid([(a*1.05,b*1.20) for a,b in hull],-.004,.010,"foam",0); solid(hull,0,.17,"ofnavy",.03); solid([(a*1.012,b*1.03) for a,b in hull],.15,.05,"snow",.018); solid([(a*.955,b*.86) for a,b in hull],.19,.02,"woodl",.005); solid([(a*1.006,b*1.012) for a,b in hull],.055,.035,"coral",.01)
    box(.78,.50,.30,-.80,0,.20,"snow",.03); box(.68,.52,.15,-.80,0,.29,"glass",.015); [box(.02,.53,.16,-.80+q,0,.285,"snow",.004) for q in(-.17,0,.17)]; box(.02,.40,.15,-.408,0,.29,"glass",.004); box(.90,.60,.05,-.80,0,.50,"coral",.02)
    for k in range(5): xx=-.18+.215*k; box(.07,.44 if k<4 else .34,.035,xx,0,.27,"amber",.012); box(.03,.44 if k<4 else .34,.11,xx-.045,0,.28,"amber",.012); [box(.03,.03,.09,xx,q*.15,.20,"snow",.005) for q in(-1,1)]
    for q in(-1,1):
        T=[(-.36,.31),(.0,.31),(.36,.31),(.82,.31),(1.12,.185),(1.27,.06)]; [rod((a[0],q*a[1],.36),(b[0],q*b[1],.36),.013,"white") for a,b in zip(T,T[1:])]; [rod((a[0],q*a[1],.19),(a[0],q*a[1],.36),.011,"white") for a in T]
    cyl(.012,.32,-1.10,0,.54,"white",.002); prism([(0,0),(.20,.05),(0,.10)],.02,-1.09,0,.75,"honey",.004); ball(.035,1.28,0,.27,"warm"); cyl(.045,.12,-.60,.14,.54,"snow",.01); cyl(.02,.10,1.16,0,.19,"steel",.004)
def taco(x, y, z, s, turn=0):
    def f():
        n=24; A=[math.pi*k/n for k in range(n+1)]; half=[(.42*math.cos(a),.40*math.sin(a)) for a in A]
        for q in(-1,1): o=prism(half,.045,0,q*.085,.02,"tortilla",.018); o.rotation_euler[0]=-q*.20
        cyl(.075,.80,0,0,.075,"tortilla",.03,axis="x"); r=random.Random(2)
        for k in range(15): a=math.pi*(k+.5)/15; ball(.062,.36*math.cos(a),r.uniform(-.03,.03),.05+.36*math.sin(a),("relish","sausage","relish","coral","mustardy")[k%5],(1,1.25,1))
    put(f,x,y,z,s,turn)
def tacotruck():
    "A truck with a window to order at and a taco on its roof."
    box(1.90,1.24,.06,c="slab",b=.025); z=.06; y=.10; f=y-.33
    [cyl(.135,.08,x,q,.195,"coal",.02,axis="y") and cyl(.07,.095,x,q,.195,"steel",.012,axis="y") for x in(-.56,.48) for q in(y-.31,y+.31)]
    box(1.22,.66,.68,-.20,y,.17,"candym",.06); box(.36,.62,.42,.56,y,.17,"candym",.07); o=box(.30,.58,.30,.48,y,.50,"candym",.06); box(1.235,.675,.09,-.20,y,.30,"coral",.012); box(.372,.632,.09,.56,y,.30,"coral",.012)
    box(.03,.46,.20,.632,y,.545,"glass",.012); box(.20,.03,.19,.50,y-.29,.545,"glass",.01)
    box(.66,.03,.27,-.30,f,.47,"warm",.012); box(.74,.13,.035,-.30,f-.06,.445,"white",.012); awning(.78,-.30,f,.82,"coral",.24,6); box(.16,.02,.22,.24,f-.005,.50,"white",.01); [box(.11,.012,.018,.24,f-.016,.54+.05*k,"tarmac",.002) for k in range(3)]
    for q in(-1,1): ball(.040,.742,y+q*.21,.31,"warm",(.6,1,1))
    box(.05,.60,.07,.74,y,.17,"steel",.02); box(1.10,.56,.04,-.20,y,.84,"white",.015); taco(-.20,y,.87,.94,math.radians(8))
    cyl(.17,.035,.56,-.46,.30,"white",.01); cyl(.022,.24,.56,-.46,.06,"white",.004); [cyl(.065,.14,.56+q,-.46+p,.06,"coral",.018) for q,p in((-.24,.0),(.24,-.02))]
def lifeguard():
    "A small pastel house on legs, for watching the sea."
    def heap():
        pts=[(math.cos(a)*(.93+.05*math.sin(3*a)),math.sin(a)*(.84+.05*math.cos(2*a))) for a in [TAU*k/72 for k in range(72)]]; solid(pts,0,.06,"shoresand",.03)
    heap(); z=.56; x,y=.12,.16
    for q in(-.40,.40):
        for p in(-.32,.32): box(.075,.075,z+.02,x+q,y+p,.03,"white",.012)
    rod((x-.40,y-.32,.12),(x+.40,y-.32,.50),.022,"white"); rod((x+.40,y-.32,.12),(x-.40,y-.32,.50),.022,"white"); rod((x+.40,y-.32,.12),(x+.40,y+.32,.50),.022,"white")
    box(1.14,1.00,.06,x-.02,y-.06,z,"woodl",.018); box(.70,.58,.52,x+.04,y+.08,z+.055,"pastelb",.03); [box(.715,.595,.022,x+.04,y+.08,z+.17+.12*k,"farwhite",.004) for k in range(3)]
    box(.98,.86,.075,x+.04,y+.04,z+.565,"pastelp",.03); frustum(.88,.76,.30,.24,.17,x+.04,y+.04,z+.635,"pastelp",.02); f=y+.08-.29
    box(.36,.04,.26,x+.12,f,z+.20,"white",.012); box(.29,.03,.19,x+.12,f-.02,z+.235,"glass",.01); box(.16,.04,.36,x-.18,f,z+.06,"pastely",.015); box(.04,.30,.24,x+.39,y+.08,z+.20,"white",.012); box(.03,.23,.17,x+.41,y+.08,z+.235,"glass",.01)
    X0,X1,Y0=x-.57,x+.53,y-.54
    for a in((X0+.36,Y0),(X1-.27,Y0),(X1,Y0),(X1,Y0+.48),(X1,Y0+.94),(X0,Y0),(X0,Y0+.94)): cyl(.020,.26,a[0]+(.02 if a[0]<0 else -.02),a[1]+.03,z+.05,"white",.004)
    for h in(.15,.28): rod((X0+.38,Y0+.03,z+h),(X1-.02,Y0+.03,z+h),.015,"white"); rod((X1-.02,Y0+.03,z+h),(X1-.02,Y0+.94,z+h),.015,"white")
    ring(.095,.034,X1-.16,Y0+.0,z+.18,"coral"); [box(.05,.075,.075,X1-.16+q,Y0-.0,z+.145,"snow",.01) for q in(-.095,.095)]
    o=box(.30,.80,.045,X0+.19,Y0-.30,z-.24,"woodl",.012); o.rotation_euler[0]=math.radians(37); [box(.30,.03,.03,X0+.19,Y0-.08-.115*k,z-.055-.087*k,"white",.006) for k in range(5)]
    cyl(.014,.52,x-.30,y+.34,z+.62,"white",.003); prism([(0,0),(.25,.0),(.25,.17),(0,.17)],.022,x-.29,y+.34,z+.94,"pastely",.005)
    o=prism([(.10*math.sin(a),.44-.44*math.cos(a)) for a in [TAU*k/28 for k in range(28)]],.045,.80,-.10,.05,"coral",.015); o.rotation_euler=(math.radians(-8),math.radians(10),.3)
def bigscreen():
    "A tower that is mostly screen. The screen is empty and dark: the app writes on it."
    box(1.80,1.50,.10,c="slab",b=.03); w,d,y=1.36,.92,.14; f=y-d/2; box(w,d,2.06,0,y,.09,"ofdark",.045)
    box(w+.04,.08,1.50,0,f-.01,.62,"oftrim",.03); q=own("screen",(.085,.095,.16),((.10,.14,.34),.55),0,.22); box(1.22,.05,1.32,0,f-.05,.71,q,.012); SIGNS["bigscreen"]=((0,round(f-.075,3),1.37),1.22,1.32)
    for k in range(14): [ball(.024,-w/2+.02+(w-.04)*k/13,f-.05,zz,lit_("nyellow",NEON["nyellow"])) for zz in(.655,2.085)]
    for k in range(1,14): [ball(.024,s*(w/2-.02),f-.05,.655+1.43*k/14,lit_("nyellow",NEON["nyellow"])) for s in(-1,1)]
    box(.05,.80,.52,w/2,y,1.50,"npink",.02); box(.05,.80,.34,w/2,y,1.10,"nblue",.02); box(.05,.36,.32,w/2,y-.22,.72,"nyellow",.02); box(.05,.36,.32,w/2,y+.22,.72,"nmint",.02); box(.05,.80,.40,w/2,y,.16,"glass",.015)
    for x in(-.42,0,.42): box(.36,.05,.36,x,f,.12,"glass",.012)
    box(w+.06,.24,.05,0,f-.10,.52,"oftrim",.018); box(w+.08,d+.08,.07,0,y,2.13,"oftrim",.025); box(.50,.12,.24,-.10,y+.05,2.19,"nred",.03); box(.56,.18,.03,-.10,y+.05,2.17,"oftrim",.008); cyl(.016,.24,.42,y+.2,2.18,"white",.003); ball(.035,.42,y+.2,2.43,lit_("beat",(1,.22,.30)))
    for k in range(3): box(.44-.0*k,.13,.075*(3-k),-.52,-.44-.115*k-.06,.095,"nred" if k==0 else "coral",.018)
    o=box(.26,.13,.10,.52,-.60,.13,"amber",.03); box(.15,.12,.07,.51,-.60,.215,"amber",.025); box(.13,.128,.04,.51,-.60,.225,"glass",.008); [cyl(.035,.03,.52+a,-.60+b,.135,"coal",.006,axis="y") for a in(-.08,.08) for b in(-.06,.06)]
def twist(s, x, y, z, turn=0, r=.075):
    "A pretzel with salt."
    def f():
        P=[(-.25,-.26),(-.10,-.06),(.07,.06),(.26,.27),(.40,.24),(.455,.02),(.36,-.22),(.16,-.36),(-.16,-.36),(-.36,-.22),(-.455,.02),(-.40,.24),(-.26,.27),(-.07,.06),(.10,-.06),(.25,-.26)]; Q=soft([(a,0,b) for a,b in P],5); n=len(Q); pts=[]
        for i,p in enumerate(Q): t=i/(n-1); pts.append((p.x,-.075*math.exp(-((t-.10)/.09)**2)-.02*math.exp(-((t-.90)/.10)**2)-(.05 if t<.02 or t>.98 else 0),p.z))
        tube(pts,r,"pretzelc"); rr=random.Random(5)
        for i in range(6,n-6,3): p=pts[i]; a=rr.uniform(-.7,.7); box(.028,.028,.028,p[0]+rr.uniform(-.03,.03),p[1]-r*.98,p[2]+a*r*.7-.014,"snow",.006,rr.uniform(0,1))
    put(f,x,y,z,s,turn)
def pretzel():
    "A cart with an umbrella and one very big pretzel."
    box(1.70,1.24,.06,c="slab",b=.025); x,y=.10,.08; f=y-.27
    box(.98,.54,.40,x,y,.24,"steel",.035); box(1.04,.60,.05,x,y,.62,"white",.018); box(.985,.545,.13,x,y,.36,"cobalt",.012); [cyl(.155,.05,x-.24,y+q*.30,.215,"coal",.015,axis="y") and cyl(.06,.065,x-.24,y+q*.30,.215,"coral",.01,axis="y") for q in(-1,1)]; [box(.05,.05,.20,x+.38,y+q*.20,.06,"coal",.01) for q in(-1,1)]
    rod((x+.48,y-.20,.56),(x+.70,y-.20,.64),.020,"coal"); rod((x+.48,y+.20,.56),(x+.70,y+.20,.64),.020,"coal"); rod((x+.70,y-.20,.64),(x+.70,y+.20,.64),.024,"coral")
    box(.44,.40,.24,x+.20,y,.665,"warm",.02); [box(.03,.03,.27,x+.20+a*.22,y+b*.20,.66,"white",.006) for a in(-1,1) for b in(-1,1)]; box(.50,.46,.035,x+.20,y,.92,"white",.012); [twist(.30,x+.10+.20*k,y-.225,.79,0,.095) for k in range(2)]
    cyl(.024,.92,x-.20,y+.06,.64,"white",.005); X,Y=x-.20,y+.06
    n=8; m=[]; F=[[],[]]; v=[(X,Y,1.80)]
    for k in range(n*6): a=TAU*k/(n*6)+.2; v+=[(X+.60*math.cos(a),Y+.60*math.sin(a),1.52-.020*abs(math.sin(a*n/2-.2*n/2))),(X+.34*math.cos(a),Y+.34*math.sin(a),1.70),(X+.60*math.cos(a),Y+.60*math.sin(a),1.45)]
    N=n*6
    for col in(0,1): mesh(v,[g for k in range(N) if (k//6)%2==col for g in((0,2+3*k,2+3*((k+1)%N)),(2+3*k,1+3*k,1+3*((k+1)%N),2+3*((k+1)%N)),(1+3*k,3+3*k,3+3*((k+1)%N),1+3*((k+1)%N)))],("mustardy","cobalt")[col])
    ball(.035,X,Y,1.82,"white"); box(.06,.06,.42,-.60,-.42,.05,"cocoa",.012); cyl(.13,.04,-.60,-.42,.05,"cocoa",.012); twist(.80,-.60,-.42,.80,math.radians(12),.085)
def cowboot():
    "A boot as high as a house, with white stitches."
    cyl(.92,.10,c="slab",b=.035); z0=.10
    pts=closed([(-.80,.0),(-.66,-.13),(-.36,-.205),(-.05,-.175),(.20,-.155),(.42,-.17),(.52,-.09),(.54,0),(.52,.09),(.42,.17),(.20,.155),(-.05,.175),(-.36,.205),(-.66,.13)],6)
    seg=64; rings=[]
    for i in range(23): # the shaft, down to the heel
        t=i/22; h=.36+1.36*t; cx=.27-.02*t+.04*math.sin(math.pi*t); rx=.225+.095*t**1.3+.02*math.sin(3*t); ry=.175+.085*t**1.2; rings.append((h,cx,rx,ry))
    v=[]; f=[]
    def loop(h,cx,rx,ry,top): 
        for k in range(seg): a=TAU*k/seg; v.append((cx+rx*math.cos(a),ry*math.sin(a),z0+h+(.115*(abs(math.sin(a))**1.6)-.055)*top))
    for h,cx,rx,ry in rings: loop(h,cx,rx,ry,max(0,(h-1.2)/.52))
    h,cx,rx,ry=rings[-1]; loop(h+.0,cx,rx-.062,ry-.062,1); loop(h-.30,cx,rx-.080,ry-.080,.3); R=len(v)//seg
    for j in range(R-1): f+=[(j*seg+i,j*seg+(i+1)%seg,(j+1)*seg+(i+1)%seg,(j+1)*seg+i) for i in range(seg)]
    f+=[tuple(range(seg))[::-1],tuple((R-1)*seg+i for i in range(seg))]; parts=[mesh(v,f,"bootred")]
    X=[(.535,.33,.03,.05),(.52,.35,.10,.15),(.44,.37,.165,.21),(.30,.40,.185,.26),(.12,.385,.183,.245),(-.06,.325,.186,.190),(-.24,.275,.190,.145),(-.42,.243,.172,.112),(-.58,.222,.132,.086),(-.71,.207,.085,.064),(-.775,.198,.045,.042),(-.795,.195,.012,.012)]
    L=soft([(a,b,0) for a,b,_,_ in X],6); M=soft([(a,c,d) for a,_,c,d in X],6); vv=[]; ff=[]; n=len(L) # the foot, heel to toe
    for p,q in zip(L,M): vv+=[(p.x,max(q.y,.004)*math.cos(TAU*k/40),z0+p.y+max(q.z,.004)*math.sin(TAU*k/40)) for k in range(40)]
    for a in range(n-1): ff+=[(a*40+k,a*40+(k+1)%40,(a+1)*40+(k+1)%40,(a+1)*40+k) for k in range(40)]
    parts.append(mesh(vv,ff+[tuple(range(40)),tuple((n-1)*40+k for k in range(40))[::-1]],"bootred"))
    b=melt(parts,"bootred",.014,16); bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); e=b.evaluated_get(dg)
    def on(x,z): hit,p,n,_=e.ray_cast(Vector((x,-2,z0+z)),Vector((0,1,0))); return tuple(p+n*.004) if hit else None
    def right(y,z): hit,p,n,_=e.ray_cast(Vector((2,y,z0+z)),Vector((-1,0,0))); return tuple(p+n*.004) if hit else None
    def stitch(pts,g=on,r=.0125,c="cream"): P=[q for q in(g(p.x,p.z) for p in soft([(a,0,b) for a,b in pts],7)) if q]; tube(P,r,c) if len(P)>3 else None
    s=.29
    for k,w in((0,1),(1,.62)): stitch([(s-.20*w,1.52-.16*k),(s-.14*w,1.22),(s-.17*w,.98+.05*k),(s-.05*w,.80+.10*k),(s,.66+.13*k)]); stitch([(s+.20*w,1.52-.16*k),(s+.14*w,1.22),(s+.17*w,.98+.05*k),(s+.05*w,.80+.10*k),(s,.66+.13*k)])
    stitch([(.06,.60),(-.04,.48),(-.12,.34),(-.10,.20)]); stitch([(-.30,.33),(-.42,.27),(-.36,.20)]); stitch([(-.44,.30),(-.56,.24),(-.50,.18)]); [stitch([(q*.15,1.46),(q*.10,1.14),(q*.13,.94),(0,.72)],right) for q in(-1,1)]
    solid([(a,b*1.10) for a,b in pts],z0+.115,.055,"boottan",.016); solid([(a,b*1.02) for a,b in closed([(.20,-.16),(.40,-.165),(.52,-.09),(.54,0),(.52,.09),(.40,.165),(.20,.16),(.17,0)],5)],z0,.13,"cocoa",.018); solid([(a*.985-.01,b*1.02) for a,b in pts if a<-.22],z0,.125,"boottan",.016)
    for q in(-1,1): o=ring(.075,.020,.27,q*.236,z0+1.755,"boottan"); o.scale=(.55,1,1.25)
    for k in range(16): a=TAU*k/16+.1; ball(.030,.84*math.cos(a),.84*math.sin(a),.115,lit_("nyellow",NEON["nyellow"]))
def neon(pts, y, c, r=.020, right=None): tube([(p,y,q) if right is None else (right,p,q) for p,q in pts],r,lit_(c,NEON[c]))
def honkytonk():
    "A narrow brick house full of music. Its signs are lights without words."
    box(1.44,1.60,.10,c="slab",b=.03); w,d,y=1.06,1.14,.14; f=y-d/2; box(w,d,1.52,0,y,.09,"ofbrick",.035); prism([(-w/2-.03,0),(w/2+.03,0),(w/2+.03,.12),(.26,.12),(.20,.24),(-.20,.24),(-.26,.12),(-w/2-.03,.12)],.14,0,f+.05,1.60,"cream",.022); box(w+.02,d+.02,.05,0,y,1.58,"cream",.018)
    r=random.Random(6); tiles([(a-.045,a+.045,f-.008,f+.01,b,b+.035) for a,b in((-.44,.80),(.40,.74),(-.30,1.44),(.44,1.30),(-.46,1.16),(.20,1.48),(.02,.78))],"clay",.003)
    for q in(-.30,0,.30): box(.22,.05,.38,q,f,1.00,"cream",.015); box(.16,.04,.31,q,f-.018,1.035,"warm" if q else "glass",.01)
    box(.98,.06,.50,0,f-.005,.12,"ofteal",.02); [box(.32,.03,.30,q,f-.035,.26,"warm",.01) for q in(-.30,.30)]; [box(.115,.035,.26,q,f-.04,.22,"wood",.015) for q in(-.065,.065)]; box(1.10,.30,.05,0,f-.14,.66,"ofdark",.018)
    for k in range(10): ball(.024,-.52+.1155*k,f-.29,.685,lit_("nyellow",NEON["nyellow"]))
    [window(w/2,y+q,.98,.20,.32,side=True) for q in(-.30,.04,.38)]; box(.05,.52,.30,w/2,y+.18,.26,"cream",.015); box(.04,.44,.22,w/2+.02,y+.18,.30,"glass",.01)
    x=-.50; Y=f-.25 # the sign that sticks out, a rounded board with a line of light around it
    P=closed([(-.17,.0),(.17,.0),(.20,.10),(.20,.66),(.0,.86),(-.20,.66),(-.20,.10)],6); prism(P,.10,x+.02,Y,.86,"ofdark",.025); neon([(x+.02+a*.80,.86+.40+(b-.40)*.84) for a,b in P+P[:2]],Y-.062,"npink",.022); ball(.052,x-.035,Y-.065,1.12,lit_("nblue",NEON["nblue"]),(1.25,.5,.95)); neon([(x+.016,1.13),(x+.016,1.44)],Y-.062,"nblue",.018); neon([(x+.016,1.44),(x+.075,1.37),(x+.09,1.29)],Y-.062,"nblue",.018); [rod((x+.02,Y+.03,z),(x+.02,f,z),.018,"ofdark") for z in(1.0,1.45)]
    # an arrow of light on the roof, over a boot-colored board
    box(.80,.07,.30,.06,y-.16,1.90,"bootred",.03); [box(.05,.05,.34,.06+q,y-.13,1.60,"ofdark",.01) for q in(-.26,.26)]; neon([(-.27,1.96),(.39,1.96),(.39,2.14),(-.27,2.14),(-.27,1.96),(-.20,1.96)],y-.205,"nyellow",.018); star=[(.06+(.088 if k%2==0 else .036)*math.sin(TAU*k/10),2.045+(.088 if k%2==0 else .036)*math.cos(TAU*k/10)) for k in range(10)]; prism(star,.03,0,y-.20,0,lit_("nmint",NEON["nmint"]),.005); [neon([(.06+q*.15,2.05),(.06+q*.24,2.05)],y-.205,"nblue",.018) for q in(-1,1)]
    cyl(.13,.24,.50,-.62,.09,"woodl",.03) ; ring(.128,.012,.50,-.62,.16,"ofdark","z"); ring(.128,.012,.50,-.62,.27,"ofdark","z")

# ---- San Francisco
def fog(s, t, rx, ry, rz, z=.10):
    "A soft bank of fog, clear at its edges."
    if "fog" not in mats:
        m=bpy.data.materials.new("fog"); m.use_nodes=True; T=m.node_tree; T.nodes.clear(); N=T.nodes.new; L=T.links.new; w=N("ShaderNodeLayerWeight"); w.inputs[0].default_value=.5; q=N("ShaderNodeMath"); q.operation="SUBTRACT"; q.inputs[0].default_value=1; e=N("ShaderNodeMath"); e.operation="POWER"; e.inputs[1].default_value=1.5; k=N("ShaderNodeMath"); k.operation="MULTIPLY"; k.inputs[1].default_value=.66
        a=N("ShaderNodeBsdfTransparent"); b=N("ShaderNodeBsdfDiffuse"); b.inputs[0].default_value=(*lin((.97,.98,1)),1); x=N("ShaderNodeMixShader"); o=N("ShaderNodeOutputMaterial"); L(w.outputs["Facing"],q.inputs[1]); L(q.outputs[0],e.inputs[0]); L(e.outputs[0],k.inputs[0]); L(k.outputs[0],x.inputs[0]); L(a.outputs[0],x.inputs[1]); L(b.outputs[0],x.inputs[2]); L(x.outputs[0],o.inputs[0]); mats["fog"]=m
    x,y=far(s,t); bpy.ops.mesh.primitive_uv_sphere_add(segments=48,ring_count=24,radius=1,location=(x,y,z)); o=bpy.context.object; o.scale=(rx,ry,rz); o.rotation_euler[2]=math.radians(30); o.data.materials.append(mats["fog"]); [setattr(f,"use_smooth",True) for f in o.data.polygons]; o.visible_shadow=False
def rounded_tower(x, y, z, prof, c, cols=28, rows=18, seed=3):
    "A tall tower with round corners that closes softly at its top. prof is (height, half width)."
    P=soft([(w,0,h) for h,w in prof],6); se=lambda a,q: (x+q*math.copysign(abs(math.cos(a))**.62,math.cos(a)),y+q*math.copysign(abs(math.sin(a))**.62,math.sin(a))); n=48
    mesh([(*se(TAU*k/n,p.x),z+p.z) for p in P for k in range(n)],[(j*n+k,j*n+(k+1)%n,(j+1)*n+(k+1)%n,(j+1)*n+k) for j in range(len(P)-1) for k in range(n)]+[tuple(range(n))[::-1],tuple((len(P)-1)*n+k for k in range(n))],c)
    def w(h):
        for a,b in zip(P,P[1:]):
            if a.z<=h<=b.z: return a.x+(b.x-a.x)*(h-a.z)/max(b.z-a.z,1e-6)
        return P[-1].x
    H=prof[-1][0]*.93; R=random.Random(seed); A=[[],[]]; F=[[],[]]
    for i in range(cols):
        a0,a1=[TAU*(i+q)/cols-RIGHT for q in(.17,.83)]
        if not -2.75<a0<1.3: continue
        for j in range(rows):
            h0,h1=.05+(H-.05)*(j+.2)/rows,.05+(H-.05)*(j+.8)/rows; k=0 if R.random()<.7 else 1; q=len(A[k]); A[k]+=[(*se(a,w(h)+.008),z+h) for a,h in((a0,h0),(a1,h0),(a1,h1),(a0,h1))]; F[k].append((q,q+1,q+2,q+3))
    for k,cc in enumerate(("glass","pane" if night() else "pane2")): mesh(A[k],F[k],cc,0,False) if A[k] else None
def skyline_sanfrancisco():
    "The white pyramid, the tall tower with the round top, houses that climb the hills, a red mast behind them and fog at the foot."
    shoreline(seed=22,W=.56)
    hill(-2.35,.30,1.10,.42,.58,"farhill2"); hill(-1.45,.42,.80,.34,.36,"farhill"); hill(2.45,.32,1.05,.40,.50,"farhill2"); hill(1.75,.46,.70,.30,.30,"farhill")
    x,y=far(-2.55,.36); z=Z+.50; q=.13 # the mast on the hill
    legs=[(x+q*math.cos(a),y+q*math.sin(a)) for a in(-RIGHT,.52,2.62)]
    for (a,b) in legs: e=lambda k: (x+(a-x)*k,y+(b-y)*k); rod((*e(1.0),z-.04),(*e(.42),z+.42),.016,"farred"); rod((*e(.42),z+.42),(*e(.80),z+.80),.014,"farred"); rod((*e(.80),z+.80),(*e(.80),z+1.06),.009,"farwhite")
    for k,h in((.42,.42),(.80,.80)): P=[(x+(a-x)*k,y+(b-y)*k,z+h) for a,b in legs]; [rod(P[i],P[(i+1)%3],.012,"farred") for i in range(3)]
    x,y=far(-.52,.0); a=.30; h=1.98; box(2*a+.05,2*a+.05,.12,x,y,Z,"far1",.012); zz=Z+.10; frustum(2*a,2*a,.030,.030,h,x,y,zz,"farwhite",.008) # the pyramid
    at=lambda k: a+(.015-a)*k
    for lo,hi,c_,rows in((.03,.30,6,5),(.31,.55,4,5),(.56,.74,3,4)):
        A,B=at(lo),at(hi); curtain([(x-A*.9,y-A,zz+h*lo),(x+A*.9,y-A,zz+h*lo),(x+B*.9,y-B,zz+h*hi),(x-B*.9,y-B,zz+h*hi)],c_,rows,seed=int(lo*90),off=.008); curtain([(x+A,y-A*.9,zz+h*lo),(x+A,y+A*.9,zz+h*lo),(x+B,y+B*.9,zz+h*hi),(x+B,y-B*.9,zz+h*hi)],c_,rows,seed=int(lo*90)+1,off=.008)
    for q in(-1,1): mesh([(x+q*(at(k)+e),y+t,zz+h*k) for t in(-.03,.03) for k,e in((.56,0),(.80,0),(.80,.045),(.62,.045))],[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],"farwhite",.004)
    x,y=far(.46,.06); rounded_tower(x,y,Z,[(0,.235),(.7,.235),(1.35,.222),(1.75,.190),(2.0,.145),(2.13,.095),(2.17,.05)],"farsteel")
    block(-.02,.16,.32,.30,1.18,"far2",4,3,10,top="far0"); block(.98,.12,.36,.32,1.32,"farrose",4,4,11,top="far1"); x,y=block(1.40,.0,.34,.32,.92,"farteal",4,4,8); block(-1.04,.12,.34,.32,.98,"far3",4,4,8,top="farwhite"); block(.10,-.24,.30,.26,.62,"far3",3,3,5); x,y=block(.80,-.22,.30,.28,.70,"farbrick",3,3,6,top="far1"); block(-1.02,-.22,.28,.26,.50,"farrose",3,3,4)
    block(1.80,-.10,.30,.28,.56,"far0",3,3,4,top="far1"); block(1.24,-.28,.26,.24,.42,"far1",3,2,3)
    def little(s,t,z,c,w=.17,h=.15): # a small house with a pointed roof
        x,y=far(s,t); box(w,w*1.1,h+.10,x,y,z-.10,c,.008); gable(w+.03,w*1.1+.03,.09,x,y,z+h-.005,"farrose" if c!="farrose" else "far2",.006); tiles([(x+k*w*.24-.018,x+k*w*.24+.018,y-w*.55-.008,y-w*.55+.005,z+h*.35,z+h*.75) for k in(-1,1)],"glass")
    cs=["farwhite","farrose","far3","far4","far0"]; k=0
    for hs,ht,rx,ry,hh,ss in((-2.35,.30,1.10,.42,.58,(-3.0,-2.76,-2.52,-2.28,-2.04,-1.80)),(2.45,.32,1.05,.40,.50,(2.06,2.30,2.54,2.78,3.02))):
        for row,t in enumerate((-.02,.10)):
            for s in ss:
                s+=.12*row; u=1-((s-hs)/rx)**2-((t-ht)/ry)**2
                if u>.02: little(s,t,Z-.05+hh*math.sqrt(u),cs[(k*3+row)%5]); k+=1
    for i,s in enumerate((-3.22,-2.96,-2.70,-2.44,-2.18,-1.92,-1.66,2.18,2.44,2.70,2.96,3.22)): little(s,-.18,Z,cs[(i*2+1)%5],.19,.17)
    bushes([(-3.40,-.02,.09),(-1.38,-.26,.09),(-.62,-.38,.08),(.46,-.38,.08),(1.98,-.30,.08),(3.42,-.04,.08)])
    for s,t,rx,ry,rz,zz in((-1.75,-.36,.80,.20,.13,.15),(-.70,-.42,.78,.18,.11,.13),(.55,-.42,.90,.19,.13,.14),(1.75,-.38,.74,.18,.11,.14),(2.75,-.30,.60,.18,.12,.15),(-2.85,-.30,.58,.18,.11,.14),(-1.9,.10,.85,.14,.09,.62),(2.2,.12,.80,.14,.09,.56),(-.1,-.10,.95,.14,.10,.40)): fog(s,t,rx,ry,rz,zz)
def goldengate():
    "One red tower with a piece of its road and the cables, on a rock."
    R=random.Random(8); g=.29; dz=.92; top=2.66; X=1.36
    for k in range(11): # rough stones
        a=TAU*k/11+R.uniform(-.12,.12); q=R.uniform(.20,.30); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1,location=(.40*math.cos(a),.60*math.sin(a),q*.28)); o=bpy.context.object
        for v in o.data.vertices: v.co*=1+.30*noise.noise(v.co*1.3+Vector((k*3.1,0,0)))
        o.scale=(q*1.15,q,q*R.uniform(.75,1.15)); o.rotation_euler[2]=R.uniform(0,6); bpy.ops.object.transform_apply(location=False,rotation=True,scale=True); finish(o,"rockc" if k%3 else "rockd",.035)
    [ball(q,x,y,z,"scrub",(1.2,1.1,.7)) for x,y,z,q in((.52,-.42,.22,.09),(-.36,-.66,.20,.08),(.60,.28,.20,.09))]
    solid([(.50*math.cos(TAU*k/40),.66*math.sin(TAU*k/40)) for k in range(40)],0,.18,"rockd",.05); box(.50,.98,.16,z=.14,c="farstone",b=.035)
    for q in(-1,1):
        for w,d,z0,z1 in((.27,.20,.26,dz),(.23,.175,dz,1.50),(.19,.15,1.50,2.08),(.155,.128,2.08,top)): box(w,d,z1-z0+.01,0,q*g,z0,"gatered",.018); [box(.035,d+.022,z1-z0-.07,e*w*.27,q*g,z0+.03,"gatered",.008) for e in(-1,1)]
        box(.20,.17,.05,0,q*g,top,"gatered",.015); ball(.035,0,q*g,top+.075,lit_("beat",(1,.22,.30)))
    for z,h,w in((1.36,.17,.15),(1.94,.16,.125),(2.48,.16,.105)): box(w,2*g,h,0,0,z,"gatered",.018)
    for z0,z1 in((.30,.80),): [rod((.02,-q*g,z0),(.02,q*g,z1),.032,"gatered") for q in(-1,1)]
    box(2*X,.44,.05,z=dz,c="tarmac",b=.012); [box(2*X,.055,.075,0,q*.235,dz-.012,"gatered",.012) for q in(-1,1)]; tiles([(-X+.10+.24*i,-X+.22+.24*i,-.010,.010,dz+.045,dz+.053) for i in range(11)],"cream")
    for q in(-1,1): # the frame under the road
        rod((-X+.02,q*.22,dz-.16),(X-.02,q*.22,dz-.16),.020,"gatered"); n=12; l=(2*X-.04)/n
        for i in range(n): a=-X+.02+l*i; u,v=(dz-.16,dz) if i%2 else (dz,dz-.16); rod((a,q*.22,u),(a+l,q*.22,v),.013,"gatered")
    cab=lambda x: dz+.17+(top+.03-dz-.17)*(1-abs(x)/(X+.10))**1.75
    for q in(-1,1):
        U=[-X+2*X*i/48 for i in range(49)]; tube([(u,q*g if abs(u)<.01 else q*(g-.02),cab(u)) for u in U[:25]],.023,"gatered"); tube([(u,q*(g-.02),cab(u)) for u in U[24:]],.023,"gatered")
        for i in range(1,8): [rod((e*X*i/7.6,q*.262,dz+.04),(e*X*i/7.6,q*(g-.02),cab(X*i/7.6)),.008,"gatered") for e in(-1,1)]
    for x,y,c in((-.80,-.11,"sky"),(.62,-.11,"amber"),(.95,.11,"mint")): box(.20,.10,.06,x,y,dz+.065,c,.02); box(.11,.09,.05,x-.005,y,dz+.115,c,.018); box(.075,.094,.03,x-.005,y,dz+.122,"glass",.006); [cyl(.024,.108,x+e,y,dz+.075,"coal",.006,axis="y") for e in(-.06,.06)]
def cablecar():
    "A wooden cable car on its track, half open, with benches that look outside."
    box(1.90,1.06,.07,c="tarmac",b=.025); [box(1.90,.045,.03,0,q*.23,.06,"steel",.008) for q in(-1,1)]; box(1.90,.05,.012,0,0,.066,"coal",.002)
    z=.20; box(1.52,.60,.09,0,0,z,"carwood",.025); [cyl(.10,.06,x,q*.23,.17,"coal",.015,axis="y") for x in(-.42,.42) for q in(-1,1)]; [box(.12,.40,.05,q*.80,0,z-.03,"carwood",.015) for q in(-1,1)]
    box(.78,.56,.30,-.32,0,z+.08,"carred",.03); box(.80,.58,.045,-.32,0,z+.36,"honey",.010); box(.74,.52,.36,-.32,0,z+.38,"cream",.02) # the closed half
    for q in(-.24,0,.24): box(.18,.03,.24,-.32+q,-.262,z+.44,"glass",.012)
    for q in(-.13,.13): box(.03,.18,.24,.055,q,z+.44,"glass",.012)
    [box(.14,.03,.13,-.32+q,-.284,z+.15,"honey",.012) for q in(-.24,0,.24)]
    for q in(-1,1): box(.56,.13,.045,.38,q*.20,z+.24,"woodl",.012); box(.56,.03,.22,.38,q*.125,z+.26,"woodl",.012); [box(.04,.11,.16,.38+e*.25,q*.20,z+.08,"carwood",.01) for e in(-1,1)]; box(.70,.09,.03,.38,q*.33,z+.03,"carwood",.01)
    box(.05,.56,.34,.72,0,z+.08,"carred",.02); box(.055,.57,.035,.72,0,z+.41,"honey",.008); ball(.050,.755,0,z+.27,"warm",(.6,1,1)); cyl(.058,.02,.745,0,z+.27,"honey",.005,axis="x")
    for x in(.13,.42,.71):
        for q in(-1,1): box(.035,.035,.72,x,q*.262,z+.08,"honey" if x>.2 and x<.6 else "carwood",.008)
    cyl(.012,.62,.52,.0,z+.08,"steel",.002); box(.16,.05,.03,.52,0,z+.62,"carwood",.008)
    box(1.62,.70,.055,0,0,z+.775,"cream",.025); box(1.30,.34,.10,0,0,z+.82,"carred",.02); [box(.13,.35,.045,-.54+.18*i,0,z+.845,"warm",.006) for i in range(7)]; box(1.40,.42,.04,0,0,z+.915,"cream",.018); ring(.05,.012,.62,0,z+.99,"honey"); ball(.045,.62,0,z+.985,"honey")
def houses():
    "Three narrow pastel houses in a row, each a step higher up the hill."
    box(1.90,1.40,.08,c="slab",b=.03); box(1.90,.30,.02,0,-.53,.075,"seam",.008); w=.56
    for i,(c,t,rf) in enumerate((("pastelb","farwhite","ofnavy"),("pastely","farwhite","ofteal"),("pastelp","farwhite","mauve"))):
        x=-.60+.60*i; z=.08+.13*(2-i); y=.12; f=y-.42; h=1.14; box(w+.03,.98,z-.07,x,y-.05,.075,"farstone",.015)
        box(w,.84,h,x,y,z,c,.02); P=[(-w/2-.045,0),(w/2+.045,0),(0,.40)]; prism([(-w/2,-.01),(w/2,-.01),(0,.355)],.82,x,y,z+h,c,.008)
        for q in(-1,1): # the roof, open at the front so that the gable shows
            L=math.hypot(w/2+.05,.385); o=box(L+.03,.93,.045,x+q*(w/4+.012),y-.01,z+h+.165,rf,.012); o.rotation_euler[1]=q*math.atan2(.385,w/2+.05); 
            rod((x+q*(w/2+.045),f-.055,z+h-.028),(x,f-.055,z+h+.375),.022,t)
        ball(.032,x,f-.055,z+h+.40,t); cyl(.075,.025,x,f-.012,z+h+.12,t,.005,axis="y"); cyl(.052,.03,x,f-.018,z+h+.12,"warm",.005,axis="y"); tiles([(x-w/2+.03+.071*k,x-w/2+.065+.071*k,f-.02,f+.01,z+h-.075,z+h-.03) for k in range(7)],t,.004); box(w+.03,.05,.03,x,f-.01,z+h-.02,t,.008)
        # the bay, two floors high
        bx=x-.095; B=[(-.165,.02),(.165,.02),(.165,-.05),(.095,-.135),(-.095,-.135),(-.165,-.05)]; solid(B,z+.10,.90,c,.010,bx,f)
        for q in(.085,.55,.985): solid([(a*1.10,b*1.10) for a,b in B],z+q,.032,t,.008,bx,f)
        for q in(.20,.65): wq=.27; box(.125,.02,wq,bx,f-.140,z+q,t,.008); box(.088,.02,wq-.05,bx,f-.146,z+q+.025,"glass" if (i+int(q*10))%3 else "warm",.006); o=box(.068,.02,wq-.03,bx+.136,f-.098,z+q+.015,"glass",.006); o.rotation_euler[2]=math.atan2(.085,.07)
        dx=x+.165; box(.17,.03,.36,dx,f,z+.17,t,.010); box(.125,.03,.31,dx,f-.012,z+.17,rf,.010); box(.07,.02,.09,dx,f-.026,z+.355,"warm",.006); box(.20,.13,.03,dx,f-.05,z+.55,t,.010); box(.15,.03,.27,dx,f,z+.68,t,.010); box(.108,.03,.215,dx,f-.012,z+.707,"glass",.008)
        n=3+(2-i); H=z+.17-.08
        for k in range(n): box(.19,.055*(n-k)+.02,H/n+.004,dx,f-(.055*(n-k)+.02)/2,.08+H/n*k,"farstone",.008)
        if i==2: [box(.03,.17,.30,x+w/2,y+q,z+hh,t,.008) and box(.03,.12,.25,x+w/2+.008,y+q,z+hh+.025,"glass",.006) for q in(-.18,.18) for hh in(.20,.68)]
    for x,y in((-.90,-.50),(-.28,-.50),(.30,-.50)): ball(.075,x,y,.14,"leaf")

CITIES={"skyline-chicago":skyline_chicago,"skyline-losangeles":skyline_losangeles,"skyline-newyork":skyline_newyork,"skyline-nashville":skyline_nashville,"skyline-sanfrancisco":skyline_sanfrancisco,"bean":bean,"hillsign":hillsign,"liberty":liberty,"guitar":guitar,
  "hotdog":hotdog,"tourboat":tourboat,"tacotruck":tacotruck,"lifeguard":lifeguard,"bigscreen":bigscreen,"pretzel":pretzel,"boot":cowboot,"honkytonk":honkytonk,"goldengate":goldengate,"cablecar":cablecar,"houses":houses,"office1":office1,"office2":office2,"office3":office3,"office4":office4}
OTHER=dict(office1=(dict(ofbrick="slate"),dict(ofbrick="moss")),office2=(dict(ofstone="ofslate"),dict(ofstone="blossom")),office3=(dict(ofteal="ofnavy"),dict(ofteal="mauve")),office4=(dict(ofnavy="ofteal"),dict(ofnavy="ofbrick")))
CLAY.update(candym=(.62,.88,.80),gatered=(.88,.33,.22),farred=(.88,.50,.42),carwood=(.55,.34,.22),carred=(.70,.20,.24),rockc=(.66,.60,.55),rockd=(.56,.51,.49))
SIZE=dict(bean=3.6,hillsign=3.6,liberty=4.4,guitar=4.4,hotdog=3.1,tourboat=3.1,tacotruck=2.6,lifeguard=3.1,bigscreen=4.0,pretzel=2.6,boot=3.1,honkytonk=3.6,goldengate=4.0,cablecar=2.6,houses=3.1,office1=3.6,office2=4.4,office3=4.6,office4=5.4)
HIGH=dict(office2=1.5,office3=1.75,office4=2.1) # the middle of a tall picture
SIZE.update({k:7.8 for k in CITIES if k.startswith("skyline")})
for k,f in CITIES.items():
    PIECES[k]=here(f,haze=.24 if k.startswith("skyline") else 0); SPAN[k]=SIZE[k]; LOW.update({k:HIGH[k]} if k in HIGH else {})
    for n,dye in zip("bc",OTHER.get(k,())): PIECES[f"{k}-{n}"]=here(f,dye); SPAN[f"{k}-{n}"]=SIZE[k]; LOW.update({f"{k}-{n}":HIGH[k]} if k in HIGH else {})
