"""What the day's news puts up in the town: a set, a stage or a statue for a headline. make-town.py loads this file: same command line, camera, light and clay.
blender -b -P Art/make-town.py -- news-chip news-chip~n ...
All of them stand on a small paved base about 1.9 wide, are at most 1.7 high and look to the front. No real people, faces, logos, names or letters anywhere."""
import random, bmesh
from mathutils import noise
TAU=2*math.pi
def night(): return mat.__globals__["NIGHT"]

# ---- colors that are only there while one of these is being made
CLAY=dict(pave=(.90,.88,.86), seam=(.77,.75,.75), goldie=(1,.71,.20), goldlight=(1,.86,.52), chipbody=(.17,.21,.33), chiplid=(.80,.84,.90), chipsoft=(.27,.33,.48), socket=(.30,.52,.50), milky=(.96,.96,.97), screeny=(.13,.16,.27), mintr=(.36,.76,.66), timberl=(.82,.60,.40), timber=(.66,.41,.26), timberd=(.46,.28,.20),
    curtain=(.80,.10,.22), curtaind=(.60,.06,.17), nightsky=(.16,.21,.44), nightcity=(.30,.38,.66), nightcity2=(.24,.31,.57), chairteal=(.16,.55,.58), floorw=(.72,.49,.33), kiosk=(.18,.48,.36), kioskd=(.12,.36,.28), kioskl=(.30,.62,.47), newsp=(.97,.965,.95), printg=(.70,.70,.73), carpet=(.88,.09,.17), carpetd=(.66,.05,.13), ropered=(.78,.08,.20),
    coaly=(.20,.21,.27), truss=(.74,.77,.84), plumy=(.45,.29,.62), guitar=(.93,.46,.16), guitard=(.45,.22,.13), bearb=(.47,.57,.70), bearl=(.72,.79,.87), upgreen=(.30,.72,.50), downred=(.93,.30,.34), piecea=(1,.36,.40), pieceb=(.28,.50,.88), navyd=(.19,.25,.42), flaga=(.22,.55,.62), flagb=(.93,.60,.20), flagw=(.98,.97,.94),
    dialred=(.95,.36,.36), dialamber=(1,.74,.28), dialgreen=(.42,.74,.52), carbody=(.24,.62,.80), carglass=(.17,.24,.36), tire=(.20,.21,.26), starpink=(1,.42,.60), terrazzo=(.32,.31,.40), marblew=(.975,.97,.96), marbles=(.88,.87,.87), archive=(.86,.76,.60), archivel=(.93,.85,.71), folder=(.98,.80,.45), folderb=(.50,.68,.88), inky=(.20,.17,.22), stampred=(.88,.22,.26), leatherg=(.20,.42,.36))
def here(f):
    def g():
        was=dict(C); C.update(CLAY)
        try: f()
        finally: C.clear(); C.update(was)
    return g
def own(n, color, glow=None, dark_=0, day=0, rough=.4, alpha=1):
    "A color with a light of its own (so strong by night, so strong by day). No snow stays on it."
    if n not in mats:
        m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes["Principled BSDF"].inputs; b["Base Color"].default_value=(*lin(color),1); b["Roughness"].default_value=rough; b["Alpha"].default_value=alpha
        b["Emission Color"].default_value=(*lin(glow or color),1); b["Emission Strength"].default_value=dark_ if night() else day; mats[n]=m
    return n
def metal(n, much=.35, rough=.28):
    "The same clay, polished."
    b=mat(n).node_tree.nodes["Principled BSDF"].inputs; b["Metallic"].default_value=much; b["Roughness"].default_value=rough; return n
def gold(): return metal("goldie")
def bulb(n="bulbw"): return own(n,(1,.90,.66),(1,.80,.46),4.0,.45)
def light(x, y, z, power=5, color=(1,.74,.42), size=.2):
    "A little light by night, for what stands around it."
    if night():
        l=bpy.data.lights.new("p","POINT"); l.energy=power; l.color=color; l.shadow_soft_size=size; o=bpy.data.objects.new("p",l); bpy.context.collection.objects.link(o); o.location=(x,y,z)

def clear():
    "See-through things get grainy edges otherwise."
    bpy.context.scene.cycles.samples=400

# ---- tools
def mesh(v, f, c, b=0):
    m=bpy.data.meshes.new("m"); m.from_pydata([tuple(p) for p in v],[],f); q=bmesh.new(); q.from_mesh(m); bmesh.ops.recalc_face_normals(q,faces=q.faces); q.to_mesh(m); q.free()
    o=bpy.data.objects.new("m",m); bpy.context.collection.objects.link(o); return finish(o,c,b)
def rings(rows, c, b=0):
    "A closed skin over rings of points, one behind the other."
    n=len(rows[0]); L=len(rows); return mesh([p for r in rows for p in r],[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(L-1) for j in range(n)]+[tuple(range(n)),tuple(range((L-1)*n,L*n))],c,b)
def sheet(f, nu, nv, cs, thick=.03, pick=None):
    "Cloth from f(u, v), both 0 to 1. pick(u, v) says which of the colors."
    cs=[cs] if isinstance(cs,str) else cs; o=mesh([f(i/(nu-1),j/(nv-1)) for j in range(nv) for i in range(nu)],[(j*nu+i,j*nu+i+1,(j+1)*nu+i+1,(j+1)*nu+i) for j in range(nv-1) for i in range(nu-1)],cs[0])
    for c in cs[1:]: o.data.materials.append(mat(c))
    if pick:
        for k,p in enumerate(o.data.polygons): p.material_index=pick((k%(nu-1)+.5)/(nu-1),(k//(nu-1)+.5)/(nv-1))
    m=o.modifiers.new("t","SOLIDIFY"); m.thickness=thick; m.offset=0; o.modifiers.move(len(o.modifiers)-1,0); return o
def rounded(w, h, r, x=0, z=0, n=8):
    "Outline of a soft-cornered board, for cut."
    return [(x+sx*(w/2-r)+r*math.cos(a),z+sz*(h/2-r)+r*math.sin(a)) for sx,sz,q in((1,1,0),(-1,1,1),(-1,-1,2),(1,-1,3)) for a in [(q+k/n)*math.pi/2 for k in range(n+1)]]
def disc(r, h, x, y, z, c, b=.02): return cyl(r,h,x,y,z,c,b,n=96)
def foot(half=.93, round_=True, top="pave"):
    "The paved base. Everything stands on TOP."
    if round_:
        disc(half,.07,0,0,0,"stone",.025); disc(half-.05,.045,0,0,.045,top,.02)
        if top=="pave":
            for r in(half*.42,half*.70): o=ring(r,.007,0,0,.0885,"seam",axis="z")
            for i in range(20): a=TAU*(i+.5)/20; k=(half*.42,half*.70,half-.075) ; rod((k[0]*math.cos(a),k[0]*math.sin(a),.0865),(k[1]*math.cos(a),k[1]*math.sin(a),.0865),.007,"seam") if i%2 else rod((k[1]*math.cos(a),k[1]*math.sin(a),.0865),(k[2]*math.cos(a),k[2]*math.sin(a),.0865),.007,"seam")
    else:
        slab(half,.07,0,"stone",.14); slab(half-.05,.045,.045,top,.11)
        if top=="pave":
            for i in range(1,5): q=-half+.05+(2*half-.1)*i/5; rod((q,-half+.09,.0865),(q,half-.09,.0865),.007,"seam"); rod((-half+.09,q,.0865),(half-.09,q,.0865),.007,"seam")
TOP=.09
def limb(a, b, r0, r1, n=9):
    "Lumps from a to b, for melt."
    a,b=Vector(a),Vector(b); return [ball(r0+(r1-r0)*k/(n-1),*(a.lerp(b,k/(n-1))),"snow") for k in range(n)]
def band(pts, w):
    "Outline of a bent stripe of the same width with an arrowhead at its end."
    P=[Vector(p) for p in pts]; L=[]; R=[]
    for i,p in enumerate(P):
        d0=(p-P[i-1]).normalized() if i else None; d1=(P[i+1]-p).normalized() if i+1<len(P) else None; d=((d0 or d1)+(d1 or d0)).normalized(); n=Vector((-d.y,d.x)); k=w/2/max(.4,n.dot(Vector((-(d0 or d1).y,(d0 or d1).x)))); L.append(p+n*k); R.append(p-n*k)
    d=(P[-1]-P[-2]).normalized(); n=Vector((-d.y,d.x)); e=P[-1]; head=[e+n*w*1.25,e+d*w*1.75,e-n*w*1.25]; return [tuple(q) for q in L+head+R[::-1]]
def curtain(x0, x1, y, z0, z1, folds=5, amp=.035, gather=0, c="curtain"):
    "Hanging cloth. gather pulls it together at half height, to one side."
    def f(u,v):
        k=gather*math.exp(-((v-.36)/.20)**2); x=x0+(x1-x0)*u; x=x+(x0-x)*abs(k) if gather>0 else x+(x1-x)*abs(k); return (x,y+amp*math.sin(TAU*folds*u)*(1-.5*abs(k)),z0+(z1-z0)*v)
    return sheet(f,folds*14+1,26,c,.035)
def bannerflag(x, y, z, h, cs, stripes, w=.52, d=.34, upright=False, wave=.035, turn=0, pole="goldie"):
    "A plain flag with stripes on a pole."
    def f():
        rod((0,0,0),(0,0,h),.022,pole); ball(.042,0,0,h+.02,pole)
        sheet(lambda u,v: (.02+w*u,wave*math.sin(6.2*u+.8)*min(1,u*3),h-.05-d+d*v-.05*u*u),37,19,cs,.022,(lambda u,v: int(u*stripes)%len(cs)) if upright else (lambda u,v: int(v*stripes)%len(cs)))
    put(f,x,y,z,turn)

# ---- technology
def chip():
    "A giant microchip on edge. Its lines glow softly."
    foot(.93,False); T=TOP; g=gold(); lit=own("trace",(.45,.93,.90),(.25,.95,.90),2.6,.42)
    def f():
        box(1.36,.50,.11,0,0,-.10,"socket",.035); box(1.22,.32,.06,0,0,0,"coaly",.02)
        S=1.12; z=S/2+.12; box(S,.17,S,0,0,.12,"chipbody",.055)
        for i in range(8):
            q=-S/2+.12+(S-.24)*i/7
            for s in(-1,1): box(.13,.07,.075,s*(S/2+.045),0,z+q-.0375,g,.018)
            box(.075,.07,.13,q,0,.12+S-.02,g,.018); box(.075,.07,.13,q,0,.01,g,.018)
        cut(rounded(.94,.94,.05,0,z),.03,"chipsoft",.012).location.y=-.085
        L=.27 # the lines, from the middle to the edge
        def wire(p): 
            for a,b in zip(p,p[1:]): rod((a[0],-.105,z+a[1]),(b[0],-.105,z+b[1]),.0125,lit)
            for a in p[1:-1]: ball(.0125,a[0],-.105,z+a[1],lit)
            ball(.026,p[-1][0],-.107,z+p[-1][1],lit)
        for a,b in((-.17,-.30),(-.06,-.10),(.06,.10),(.17,.30)):
            for t in range(4):
                P=[(a,L),(a,L+.045),(b,L+.045+abs(a-b)*.75),(b,.42)] ; c,s=[(1,0),(0,1),(-1,0),(0,-1)][t]; wire([(x*c-y*s,x*s+y*c) for x,y in P])
        cut(rounded(.56,.56,.06,0,z),.075,metal("chiplid",.3,.3),.022).location.y=-.115; cut(rounded(.38,.38,.04,0,z),.02,"milky",.008).location.y=-.156; ball(.026,-.215,-.150,z+.215,"chipsoft",(1,.4,1))
    put(f,0,.02,T+.10,14,1.08)
    light(.1,-.55,.75,2.6,(.4,1,.95),.25)
def robot():
    "It helps at a desk. What it says is three dots."
    foot(.93); T=TOP; eyes=own("roboeye",(.55,1,.86),(.45,1,.84),3.4,.8)
    def desk():
        box(1.22,.56,.075,0,0,.44,"timberl",.028)
        for s in(-1,1): box(.09,.46,.45,s*.50,0,0,"timber",.025)
        box(.94,.04,.26,0,.12,.18,"timber",.015)
        box(.30,.21,.02,-.33,-.10,.515,"newsp",.006); box(.27,.19,.02,-.32,-.09,.533,"newsp",.006); rod((-.12,-.18,.532),(-.03,-.02,.532),.016,"coral")
        cyl(.062,.12,.44,-.08,.513,"coral",.015); ring(.038,.013,.505,-.08,.575,"coral")
    put(desk,-.02,-.30,T,6)
    def bot():
        box(.50,.38,.46,0,0,.26,"milky",.15); cyl(.075,.02,0,-.192,.50,"mintr",.008,axis="y"); cyl(.10,.06,0,0,.70,"coaly",.02)
        box(.68,.48,.46,0,0,.74,"milky",.16); cut(rounded(.52,.30,.12,0,.965),.04,"screeny",.015).location.y=-.232
        for s in(-1,1): cut(rounded(.075,.13,.037,s*.11,.965),.02,eyes,.006).location.y=-.256; cyl(.095,.07,s*.355,0,.97,"mintr",.025,axis="x")
        rod((0,0,1.19),(0,0,1.29),.022,"coaly"); ball(.055,0,0,1.32,"honey")
        for s,e in((-1,(-.30,-.34,.565)),(1,(.24,-.34,.565))): sweep([(s*.25,-.02,.56),(s*.37,-.12,.50),e],.055,"coaly",seg=20); ball(.075,*e,"mintr")
    put(bot,-.02,.12,T,8)
    def bubble():
        w=[q for q in rounded(.62,.40,.17,0,.30)]; i=next(k for k in range(1,len(w)) if abs(w[k-1][1]-.10)<1e-6 and abs(w[k][1]-.10)<1e-6); w=w[:i]+[(-.13,.10),(-.26,-.05),(-.02,.10)]+w[i:] if w[i][0]<w[i-1][0] else w[:i]+[(-.13,.10),(-.26,-.05),(-.02,.10)]+w[i:]
        cut(w,.12,"bluebell",.04)
        for q in(-.16,0,.16): ball(.046,q,-.065,.30,"snow",(1,.6,1))
    put(bubble,.60,.14,T+1.12,18,.92)
def phone():
    "A giant phone with plain colored tiles."
    foot(.93); T=TOP; box(.98,.52,.10,0,.03,T,"bluebell",.045); s_=own("phonescreen",(.90,.94,1),(.62,.76,1),1.0,.12)
    def f():
        cut(rounded(.88,1.50,.15,0,.77),.13,"navyd",.045); cut(rounded(.77,1.38,.10,0,.77),.02,s_,.006).location.y=-.062
        cs=[("t0",(1,.37,.42)),("t1",(1,.74,.28)),("t2",(.36,.74,.62)),("t3",(.32,.56,.95)),("t4",(.66,.48,.92)),("t5",(1,.56,.70)),("t6",(.40,.78,.92)),("t7",(.98,.56,.30))]
        for i in range(12): n,c=cs[(i*3+i//3)%8]; cut(rounded(.185,.185,.05,-.235+.235*(i%3),1.22-.235*(i//3)),.05,own(n,c,c,.9,.04),.014).location.y=-.078
        cut(rounded(.66,.22,.075,0,.225),.02,own("dock",(.78,.86,.98),(.55,.70,1),.8,.06),.006).location.y=-.072
        for k in range(3): n,c=cs[(k*2+1)%8]; cut(rounded(.15,.15,.045,-.20+.20*k,.225),.05,own(n,c,c,.9,.04),.012).location.y=-.088
        cut(rounded(.20,.05,.025,0,1.40),.02,"navyd",.006).location.y=-.072; box(.02,.05,.20,.445,0,.98,"navyd",.008)
    put(f,0,.03,T+.06,16)
    light(.35,-.6,.8,1.6,(.65,.8,1),.3)

# ---- film, music, television, celebrities
def latenight():
    "A talk show at night: curtain, desk, microphone and mug, two chairs, and a painted city."
    foot(.95,False,"floorw"); T=TOP; warm_=own("citylit",(1,.86,.50),(1,.76,.36),2.6,.35)
    slab(.80,.05,T,"timberd",.10); Z=T+.05
    # the painted city
    box(1.62,.08,1.22,0,.66,Z,"nightsky",.03); r=random.Random(5)
    for x,w,h,c in((-.42,.26,.62,"nightcity2"),(-.16,.20,.84,"nightcity"),(.05,.24,.55,"nightcity2"),(.27,.20,.96,"nightcity"),(.47,.24,.68,"nightcity2")):
        box(w,.05,h,x,.61,Z,c,.012)
        for i in range(2):
            for k in range(int(h/.13)-1):
                if r.random()<.62: box(.045,.02,.06,x-w*.22+i*w*.44,.583,Z+.09+.13*k,warm_,.006)
    cut([(.10*math.cos(a),.10*math.sin(a)) for a in[TAU*k/40 for k in range(40)]],.03,own("moony",(1,.93,.74),(1,.88,.62),2.2,.3),.01).location=(-.30,.61,Z+.96)
    # the curtain
    curtain(-.86,-.44,.50,Z,Z+1.26,3,.040,.42); curtain(.44,.86,.50,Z,Z+1.26,3,.040,-.42)
    sheet(lambda u,v: (-.88+1.76*u,.44+.035*math.sin(TAU*9*u),Z+1.36-(.16+.10*abs(math.sin(math.pi*4*u))**.7)*(1-v)),145,12,"curtaind",.035); rod((-.88,.46,Z+1.36),(.88,.46,Z+1.36),.035,gold()); [ball(.055,s*.90,.46,Z+1.36,gold()) for s in(-1,1)]
    # two chairs
    def chair():
        for a in(-.13,.13):
            for b in(-.10,.10): cyl(.02,.10,a,b,0,"timberd",.004)
        box(.40,.36,.15,0,0,.09,"chairteal",.055); box(.40,.12,.44,0,.15,.12,"chairteal",.055)
        for s in(-1,1): box(.09,.34,.26,s*.19,-.01,.09,"chairteal",.04)
    put(chair,-.50,.16,Z,10,.96); put(chair,-.58,-.42,Z,44,.96)
    # the desk
    def desk():
        box(.74,.34,.40,0,0,0,"timber",.035); box(.62,.02,.28,0,-.172,.06,"timberl",.012); box(.86,.44,.06,0,0,.39,"timberd",.022)
        cyl(.075,.03,-.20,-.06,.45,"coaly",.01); rod((-.20,-.06,.47),(-.20,-.06,.60),.017,metal("truss",.5)); cut(rounded(.13,.21,.063,-.20,.68),.10,metal("truss",.5),.03).location.y=-.06
        for k in range(4): box(.095,.012,.013,-.20,-.114,.625+.033*k,"coaly",.004)
        box(.018,.012,.17,-.20,-.116,.595,"coaly",.004)
        cyl(.060,.115,.23,-.05,.45,"coral",.014); ring(.036,.012,.292,-.05,.508,"coral"); box(.17,.12,.018,.02,-.08,.45,"newsp",.005)
    put(desk,.34,-.28,Z,0,1.04)
    light(.1,.25,1.15,3.2,(1,.72,.5),.25); light(-.2,-.6,.9,2.4,(1,.8,.55),.3)
def premiere():
    "The red carpet, a clapperboard and two searchlights."
    clear(); foot(.95,False); T=TOP; g=gold()
    box(.62,1.72,.03,0,-.05,T,"carpet",.012); box(.62,.34,.10,0,.42,T,"carpet",.03); box(.62,.30,.20,0,.62,T,"carpet",.03)
    for s in(-1,1):
        P=[(s*.40,-.76),(s*.40,-.26),(s*.40,.22)]
        for x,y in P: cyl(.065,.03,x,y,T,g,.01); rod((x,y,T),(x,y,T+.40),.022,g); ball(.042,x,y,T+.42,g)
        for (x,a),(_,b) in zip(P,P[1:]): sweep([(x,a,T+.36),(x,a+(b-a)*.25,T+.265),(x,(a+b)/2,T+.235),(x,a+(b-a)*.75,T+.265),(x,b,T+.36)],.024,"ropered",seg=16)
    def clap():
        box(.98,.10,.54,0,0,0,"coaly",.04); box(.84,.03,.03,0,-.05,.36,"snow",.008); [box(.028,.03,.30,q,-.05,.05,"snow",.008) for q in(-.14,.18)]
        def bar(turned=0):
            box(.98,.11,.13,.49,0,0,"coaly",.025)
            for k in range(5): cut([(q+.06+.195*k,z) for q,z in((0,.012),(.09,.012),(.15,.118),(.06,.118))],.125,"snow",.008)
        put(bar,-.49,0,.54); put(bar,-.49,0,.685,0,1,0,-17); cyl(.045,.15,-.45,0,.67,g,.012,axis="y")
    put(clap,.0,.60,T+.20,10,.92)
    beam=own("beam",(1,.95,.78),(1,.90,.66),.9,.30,.6,.24 if night() else .22)
    for s in(-1,1):
        def lamp_():
            cyl(.11,.05,0,0,0,"coaly",.015)
            for q in(-1,1): box(.03,.06,.22,q*.125,0,.04,"coaly",.01)
            def head(): cyl(.115,.20,0,0,-.10,"navyd",.03,r2=.13); cyl(.112,.02,0,0,.095,bulb(),.006); cyl(.085,.72,0,0,.115,beam,0,r2=.19)
            put(head,0,0,.24,0,1,-8,s*24)
        put(lamp_,s*.70,.50,T)
    light(0,-.4,.9,3,(1,.8,.6),.3)
def concert():
    "A small stage, ready for the first song."
    foot(.95,False); T=TOP; box(1.74,1.36,.17,0,.13,T,"coaly",.03); box(1.66,1.28,.03,0,.13,T+.155,"timber",.012); Z=T+.185; tr=metal("truss",.45,.3)
    def post(a,b,n):
        a,b=Vector(a),Vector(b); d=(b-a).normalized(); u=Vector((0,1,0)); v=d.cross(u); K=[a+u*p*.045+v*q*.045 for p,q in((1,1),(1,-1),(-1,-1),(-1,1))]; L=(b-a)
        for k in K: rod(k,k+L,.013,tr)
        for i in range(n):
            for k in range(4): rod(K[k]+L*i/n,K[(k+1)%4]+L*(i+1)/n,.008,tr)
    for s in(-1,1): post((s*.80,.62,Z),(s*.80,.62,Z+1.20),7)
    post((-.86,.62,Z+1.22),(.86,.62,Z+1.22),9)
    curtain(-.72,.72,.70,Z,Z+1.12,10,.022,0,"plumy")
    for x,n,c in((-.54,"s0",(1,.36,.44)),(-.18,"s1",(1,.80,.34)),(.18,"s2",(.40,.78,1)),(.54,"s3",(.70,.52,1))):
        def spot(): cyl(.062,.15,0,0,-.02,"coaly",.02,r2=.045); cyl(.056,.012,0,0,-.028,own(n,c,c,4.5,.8),.004)
        put(spot,x,.55,Z+1.04,0,1.12,-24,0); light(x,.35,Z+.80,1.3,c,.08)
    for s in(-1,1):
        def speaker():
            box(.32,.28,.40,0,0,0,"navyd",.035); box(.28,.25,.26,0,.01,.40,"navyd",.035); cyl(.105,.03,0,-.142,.17,"chipsoft",.01,axis="y"); cyl(.05,.045,0,-.145,.17,"truss",.012,axis="y"); cyl(.055,.03,0,-.142,.335,"chipsoft",.01,axis="y"); cyl(.085,.03,0,-.118,.53,"chipsoft",.01,axis="y"); cyl(.036,.045,0,-.12,.53,"truss",.01,axis="y")
        put(speaker,s*.63,.26,Z,s*-6)
    cyl(.10,.025,-.12,-.18,Z,"coaly",.01); rod((-.12,-.18,Z),(-.12,-.18,Z+.60),.014,tr); rod((-.12,-.18,Z+.60),(-.09,-.28,Z+.67),.014,tr); rod((-.085,-.30,Z+.68),(-.075,-.345,Z+.705),.026,"coaly"); ball(.046,-.068,-.37,Z+.72,tr)
    def guitar_():
        parts=[ball(.155,0,0,.16,"snow",(1.12,.30,1)),ball(.115,0,0,.36,"snow",(1.12,.40,1))]; melt(parts,"guitar",.014,6); cyl(.052,.02,0,-.047,.30,"guitard",.005,axis="y"); box(.12,.02,.03,0,-.05,.13,"guitard",.006); box(.045,.035,.42,0,-.03,.42,"guitard",.01); box(.075,.035,.13,0,-.03,.83,"guitard",.015)
        for q in(-.012,.012): rod((q,-.056,.14),(q,-.05,.86),.0035,"flagw")
        for k in range(3): [ball(.014,s*.045,-.03,.855+.036*k,"goldlight") for s in(-1,1)]
    put(guitar_,.27,-.13,Z+.03,16,.98,-13,5); rod((.29,.02,Z),(.27,-.02,Z+.34),.016,"coaly")
def starwalk():
    "A star in the pavement, and the press is waiting."
    foot(.95,False); T=TOP; g=gold()
    def stone():
        slab(.60,.10,0,"terrazzo",.09); r=random.Random(2)
        for i in range(46):
            a,b=r.uniform(-.55,.55),r.uniform(-.55,.55); ball(r.uniform(.010,.017),a,b,.10,r.choice(("chipsoft","printg","starpink")),(1,1,.25))
        def shape(R,q,h,c,b,z): o=cut([((R if i%2==0 else q)*math.sin(i*math.pi/5),(R if i%2==0 else q)*math.cos(i*math.pi/5)) for i in range(10)],h,c,b); o.rotation_euler[0]=-math.pi/2; o.location=(0,-.03,z)
        shape(.565,.262,.05,g,.012,.10); shape(.485,.226,.07,"starpink",.022,.115)
    box(.98,.60,.20,0,.05,T,"stone",.04); put(stone,.0,-.12,T+.17,14,1,28)
    def press(c):
        for a in(90,210,330): rod((0,0,.70),(.21*math.cos(math.radians(a)),.21*math.sin(math.radians(a)),0),.018,"coaly")
        cyl(.045,.08,0,0,.68,"coaly",.012); box(.30,.17,.20,0,0,.76,"coaly",.045); box(.305,.175,.045,0,0,.905,c,.018); box(.12,.12,.06,0,0,.95,"coaly",.02); cyl(.085,.16,0,-.14,.855,"coaly",.02,axis="y"); cyl(.090,.03,0,-.20,.855,c,.01,axis="y"); cyl(.066,.02,0,-.222,.855,"glass",.006,axis="y")
        box(.15,.055,.085,0,-.02,1.03,"coaly",.018); box(.125,.02,.06,0,-.052,1.042,bulb("flash"),.008)
    put(lambda: press("coral"),-.66,.52,T,42,1.06); put(lambda: press("bluebell"),.64,.60,T,-18,1.16); light(0,-.6,.95,2.6,(1,.8,.75),.25)

# ---- law and government
def gavel():
    foot(.93); T=TOP; g=gold()
    lathe([(.50,0),(.52,.05),(.47,.11),(.43,.15),(.44,.20),(.40,.235),(0,.24)],"timberd",-.12,-.10,T,n=5); ring(.440,.018,-.12,-.10,T+.155,g,axis="z")
    def f():
        def head():
            lathe([(0,-.42),(.25,-.42),(.275,-.38),(.265,-.31),(.225,-.27),(.215,0),(.225,.27),(.265,.31),(.275,.38),(.25,.42),(0,.42)],"timber",n=5)
            for z in(-.27,.27): ring(.226,.026,0,0,z,g,axis="z")
            ring(.268,.012,0,0,-.345,"timberd",axis="z"); ring(.268,.012,0,0,.345,"timberd",axis="z")
        put(head,0,0,0); sweep([(.16,0,0),(.50,0,0),(.95,0,0),(1.20,0,0)],[.055,.052,.070,.078],"timber",seg=28); o=ring(.066,.016,.80,0,0,g,axis="z"); o.rotation_euler=(0,math.pi/2,0); o=ring(.066,.02,.27,0,0,g,axis="z"); o.rotation_euler=(0,math.pi/2,0)
    put(f,-.14,-.08,T+.73,8,1.0,0,-14)
def podium():
    "The place for a speech: many microphones, two plain flags."
    foot(.93); T=TOP; g=gold(); disc(.66,.10,0,-.05,T,"bluebell",.025); Z=T+.10
    bannerflag(-.52,.34,T,1.50,["flaga","flagw"],5,.50,.36,False,.035,20); bannerflag(.46,.44,T,1.50,["flagb","navyd"],3,.42,.36,True,.035,14)
    def f():
        rings([[(sx*w,y+sy*d,z) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))] for z,w,d,y in((0,.36,.25,0),(.07,.36,.25,0))],"timberd",.02)
        rings([[(sx*w,y+sy*d,z) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))] for z,w,d,y in((.06,.27,.19,.01),(.66,.33,.22,.0))],"timber",.03)
        cut(rounded(.42,.40,.05,0,.36),.02,"timberl",.008).location.y=-.215; cut([(.10*math.cos(TAU*k/40),.37+.10*math.sin(TAU*k/40)) for k in range(40)],.03,g,.01).location.y=-.225
        o=box(.80,.58,.07,0,0,0,"timberd",.025); o.location=(0,0,.72); o.rotation_euler[0]=math.radians(-14)
        for x,h,c,k in((-.24,.29,"coral",-.05),(-.12,.36,"bluebell",-.02),(0,.40,"honey",0),(.12,.36,"mintr",.02),(.24,.29,"plumy",.05)):
            sweep([(x*.8,-.02,.72),(x*.9,-.03,.72+h*.6),(x+k*.4,-.13,.72+h*.95)],.014,"coaly",seg=12); a=Vector((x+k*.4,-.12,.72+h*.94)); b=a+Vector((k*.3,-.11,.055)); rod(a,b,.030,"coaly"); ball(.050,*b,"coaly",(1,1.05,1)); m=a.lerp(b,.42); n=a.lerp(b,.62); rod(m,n,.042,c)
    put(f,0,-.10,Z,14,1.05)
def capitol():
    "Votes, and a new house of representatives."
    slab(.95,.07,0,"stone",.10); slab(.90,.05,.045,"grass",.08); T=TOP; w="marblew"; d="marbles"
    box(1.66,.98,.07,0,.12,T,d,.02); Z=T+.07
    for s in(-1,1):
        box(.52,.74,.40,s*.53,.16,Z,w,.022); box(.58,.80,.055,s*.53,.16,Z+.395,d,.016); box(.44,.62,.05,s*.53,.16,Z+.44,w,.016)
        for q in(-.15,0,.15): window(s*.53+q,-.215,Z+.10,.075,.20)
        if s>0: [window(.795,.16+q,Z+.10,.09,.20,side=True) for q in(-.18,0,.18)]
    box(.64,.86,.50,0,.12,Z,w,.022)
    for i in range(6): box(.60-.0*i,.07,.05+.0,0,0,0,w,.01).location=(0,-.70+.058*i,T+.0+.026*i+.02)
    box(.62,.20,.06,0,-.38,Z,d,.012)
    for i in range(4): cyl(.040,.38,-.225+.15*i,-.40,Z+.05,w,.01); cyl(.052,.03,-.225+.15*i,-.40,Z+.05,w,.008); cyl(.052,.03,-.225+.15*i,-.40,Z+.41,w,.008)
    box(.18,.03,.28,0,-.315,Z+.05,"navyd",.01); box(.66,.32,.06,0,-.34,Z+.43,d,.014); gable(.64,.30,.17,0,-.34,Z+.485,w,.018)
    cx,cy=0,.12; box(.60,.60,.09,cx,cy,Z+.49,d,.02); disc(.30,.07,cx,cy,Z+.57,w,.015); disc(.215,.22,cx,cy,Z+.63,own("drumlit",(.62,.78,.90),(1,.78,.42),1.8,0),.01)
    for i in range(14): a=TAU*i/14; cyl(.024,.21,cx+.255*math.cos(a),cy+.255*math.sin(a),Z+.64,w,.004,n=20)
    disc(.305,.05,cx,cy,Z+.845,d,.014); lathe([(.265,0),(.265,.05),(.245,.15),(.185,.25),(.095,.315),(0,.335)],w,cx,cy,Z+.89)
    for i in range(12):
        a=TAU*(i+.5)/12; sweep([(cx+r*math.cos(a),cy+r*math.sin(a),Z+.89+z) for r,z in((.266,.05),(.247,.15),(.187,.25),(.10,.315))],.010,d,seg=8,caps=False)
    cyl(.065,.03,cx,cy,Z+1.205,d,.008); cyl(.045,.09,cx,cy,Z+1.23,w,.008); lathe([(.06,0),(.045,.04),(0,.065)],w,cx,cy,Z+1.315); rod((cx,cy,Z+1.36),(cx,cy,Z+1.43),.010,gold()); ball(.022,cx,cy,Z+1.435,gold())
    for x,y in((-.70,-.58),(-.44,-.66),(.44,-.66),(.70,-.58)): ball(.10,x,y,T+.07,"leaf",(1,1,.9))
def pen():
    "Something to be signed: the paper, the pen and the stamp. Grey lines, no words."
    foot(.93); T=TOP; g=gold()
    def desk():
        box(1.36,.92,.09,0,0,0,"timber",.03); box(1.24,.80,.02,0,0,.085,"leatherg",.01); box(.86,.74,.022,-.16,-.01,.10,"newsp",.008)
        box(.40,.028,.012,-.16,.27,.118,"printg",.004)
        for i in range(6): box((.66,.66,.58,.66,.62,.34)[i],.022,.010,-.16-(.66-(.66,.66,.58,.66,.62,.34)[i])/2,.19-.066*i,.118,"printg",.003)
        box(.30,.012,.010,.07,-.27,.118,"inky",.003)
        for r in(.082,.058): ring(r,.007,-.42,-.245,.124,"stampred",axis="z").scale=(1,1,.5)
        def stamp(): cyl(.115,.05,0,0,0,"stampred",.015); cyl(.105,.06,0,0,.045,"timberd",.018); lathe([(.045,0),(.036,.08),(.040,.14),(.078,.20),(.074,.27),(0,.31)],"timberl",0,0,.10)
        put(stamp,.46,.16,.105,0,1.15)
        def quill():
            cyl(.014,.10,0,0,0,g,.0,r2=.050,n=32); cyl(.052,.10,0,0,.10,"coaly",.012,r2=.062); ring(.063,.012,0,0,.20,g,axis="z"); lathe([(.064,0),(.076,.12),(.080,.32),(.070,.50),(.046,.58),(0,.60)],"navyd",0,0,.20); ring(.080,.012,0,0,.42,g,axis="z"); rod((.078,0,.44),(.080,0,.68),.013,g)
        put(quill,.14,-.255,.125,0,1.12,-30,33)
    def under(): rings([[(x,y,z) for x,(y,z) in zip((q,)*4,((-.36,0),(.38,0),(.38,.52),(-.36,.18)))] for q in(-.52,.52)],"timberd",.03)
    put(under,0,.02,T,14); put(desk,0,.0,T+.36,14,1.08,24.7)
def globe_():
    "The world on a stand, with small flags no country has."
    foot(.93); T=TOP; g=gold(); lathe([(.40,0),(.42,.05),(.34,.10),(.16,.15),(.075,.22),(.065,.36)],"timber",0,.05,T,n=5); o=ring(.345,.014,0,.05,T+.10,g,axis="z")
    R=.47; c=(0,.05,T+.98); put(globe,*c,FACE-6,R,-6,8)
    def frame():
        P=[((R+.10)*math.sin(math.radians(a)),0,(R+.10)*math.cos(math.radians(a))) for a in range(-8,189,14)]; sweep(P,.030,g,seg=20,n=4); [rod((0,0,s*(R-.02)),(0,0,s*(R+.10)),.022,g) for s in(-1,1)]
    put(frame,*c,28,1,0,14); cyl(.05,.10,.0,.05,T+.34,g,.012)
    F=[(("coral","flagw"),0),(("bluebell","honey"),1),(("mintr","flagw"),0),(("plumy","flagb"),1),(("navyd","coral"),0),(("flagb","flagw"),1),(("flaga","goldlight"),0)]
    for i,(cs,u) in enumerate(F):
        a=math.radians(-60+(i-3)*31); bannerflag(.66*math.cos(a),.66*math.sin(a),T,.44+.05*(i%2),list(cs),2 if i%3 else 3,.22,.15,bool(u),.012,24,"goldie"); cyl(.045,.025,.66*math.cos(a),.66*math.sin(a),T,"coaly",.008)
def files():
    "Records: boxes, folders and a good look at them."
    clear()
    foot(.93,False); T=TOP
    def crate_(w=.62,d=.50,h=.40):
        box(w,d,h,0,0,0,"archive",.02); box(w+.05,d+.05,.12,0,0,h-.06,"archivel",.022); cut(rounded(.17,.055,.027,0,h*.62-.02),.02,"timberd",.004).location.y=-d/2; cut(rounded(.26,.10,.015,0,h*.28),.015,"newsp",.004).location.y=-d/2-.003
        cut(rounded(.13,.05,.025,0,0),.02,"timberd",.004)and None
    put(crate_,-.40,.36,T,4); put(crate_,.34,.40,T,-3); put(crate_,-.34,.38,T+.465,-5); put(lambda: crate_(.56,.46,.34),.36,.42,T+.465,7)
    def fold(c,k):
        box(.56,.42,.022,0,0,0,c,.008); box(.53,.39,.030,.0,-.005,.020,"newsp",.006); box(.56,.42,.020,0,0,.048,c,.008); box(.15,.05,.020,-.18+.17*k,.225,.0,c,.008)
    for i,(c,a) in enumerate((("folder",3),("folderb",-5),("folder",7),("piecea",-2),("folder",4))): put(lambda: fold(c,i%3),-.42,-.34,T+.068*i,8+a)
    def glass_():
        ring(.27,.036,0,0,.0,gold(),axis="y"); cyl(.255,.02,0,0,0,own("lens",(.80,.93,1),(.6,.8,1),.25,.10,.05,.34),0,axis="y"); rod((0,0,-.29),(0,0,-.40),.030,gold()); rod((0,0,-.38),(0,0,-.72),.048,"timberd"); ball(.048,0,0,-.72,"timberd"); rod((-.13,-.018,.08),(-.05,-.018,.15),.012,own("glint",(1,1,1),(1,1,1),.6,.4))
    put(glass_,.38,-.33,T+.60,24,1.0,-14,28)

# ---- money and business
def statue(f, h=.30, w=1.34, d=.70, turn=0):
    box(w+.10,d+.10,.07,0,0,0,"stone",.02); box(w,d,h-.10,0,0,.055,"marbles",.025); box(w+.06,d+.06,.06,0,0,h-.06,"stone",.02); put(f,0,0,h,0)
def features(eyes, r=.022):
    for p in eyes: ball(r,*p,"inky")
def bullbody():
    g="goldie"; P=[ball(.26,-.20,0,.52,g,(1.25,.86,.95)),ball(.31,.16,0,.58,g,(1.02,.90,1.02)),ball(.20,.16,0,.78,g,(1.15,.85,.75)),ball(.215,.38,0,.64,g),ball(.165,.55,0,.555,g,(1.05,.92,1.05)),ball(.115,.69,0,.46,g,(1,1.02,.95))]
    for s in(-1,1): P+=limb((.24,s*.15,.44),(.29,s*.15,.07),.115,.068)+limb((-.36,s*.14,.46),(-.45,s*.14,.24),.145,.074)+limb((-.45,s*.14,.24),(-.39,s*.14,.07),.074,.066)+limb((.50,s*.12,.66),(.46,s*.24,.655),.045,.030,5)
    melt(P,gold(),.020,7)
    for s in(-1,1):
        sweep([(.52,s*.09,.67),(.54,s*.24,.70),(.62,s*.32,.80),(.73,s*.30,.91)],[.062,.056,.040,.016],metal("goldlight",.3,.3),seg=20); [box(.15,.13,.06,x,s*y,0,"timberd",.02) for x,y in((.30,.15),(-.385,.14))]; ball(.018,.775,s*.045,.485,"timberd")
    features([(.640,s*.143,.60) for s in(-1,1)],.030); sweep([(-.50,0,.62),(-.62,.0,.70),(-.70,-.02,.60),(-.66,-.03,.46)],[.030,.024,.022,.024],gold(),seg=16); ball(.055,-.655,-.03,.42,gold(),(1,1,1.4)); ring(.05,.012,.785,0,.415,metal("goldlight",.3,.3),axis="x") if False else None
def arrow(up):
    pts=[(-.84,.22),(-.44,.66),(-.14,.42),(.42,.94)] if up else [(-.70,1.00),(-.30,.60),(-.06,.80),(.50,.20)]
    return cut(band(pts,.17),.13,"upgreen" if up else "downred",.035)
def bull():
    "Markets up."
    foot(.93); put(lambda: statue(lambda: put(bullbody,0,0,0,0,.92),.24),.0,-.16,TOP,8); put(lambda: arrow(True),-.04,.54,TOP+.42,16)
def bearbody():
    c="bearb"; P=[ball(.31,-.12,0,.50,c,(1.22,.95,.98)),ball(.28,.18,0,.54,c,(1,.95,1.02)),ball(.28,-.36,0,.46,c,(1,.98,1)),ball(.20,.36,0,.64,c),ball(.225,.52,0,.72,c,(1,1.02,.95)),ball(.115,.70,0,.655,c,(1.05,1.05,.86)),ball(.07,-.63,0,.52,c)]
    for s in(-1,1): P+=limb((.24,s*.16,.42),(.27,s*.17,.09),.135,.098)+limb((-.38,s*.16,.40),(-.38,s*.17,.09),.155,.100)+[ball(.095,.31,s*.17,.07,c,(1.2,1,.75)),ball(.095,-.33,s*.17,.07,c,(1.2,1,.75)),ball(.082,.46,s*.165,.91,c,(.6,1,1))]
    melt(P,c,.020,7); ball(.105,.745,0,.635,"bearl",(.85,1.02,.80)); ball(.040,.835,0,.675,"inky",(.8,1.25,.85)); features([(.690,s*.112,.785) for s in(-1,1)],.030)
    for s in(-1,1): ball(.050,.500,s*.170,.912,"bearl",(.55,1,1))
def bear():
    "Markets down. Calm and friendly all the same."
    foot(.93); put(lambda: statue(lambda: put(bearbody,.02,0,0,180,.96),.30,1.22,.62),.0,-.08,TOP,34); put(lambda: arrow(False),.02,.54,TOP+.42,16)
def deal():
    "Two that fit together."
    foot(.93); T=TOP; w,h,r,k=.72,.74,.135,.785
    def knob(P,Q,out,r): # the way from P to Q with a round knob in the middle, to the left of the way (out=1) or to its right (-1)
        P,Q=Vector(P),Vector(Q); d=(Q-P).normalized(); n=Vector((-d.y,d.x))*out; m=(P+Q)/2+n*r*k; a=math.atan2(-k,-.62); return [tuple(P)]+[tuple(m+d*r*math.cos(a-math.radians(284)*q/26)+n*r*math.sin(a-math.radians(284)*q/26)) for q in range(27)]
    left=[(-w,0)]+knob((0,0),(0,h),-1,r)+knob((0,h),(-w,h),-1,r)+[(-w,h)]
    right=[(0,0),(w,0)]+knob((w,h),(0,h),1,r+.012)+knob((0,h),(0,0),1,r+.012)
    def f():
        o=cut(left,.26,"piecea",.03); o.location.x=-.030; o=cut(right,.26,"pieceb",.03); o.location=(.030,0,0)
    def g(): box(1.62,.46,.10,0,0,0,"marbles",.03); put(f,0,0,.09,0,1.06)
    put(g,0,.03,T,14)
def trophy():
    foot(.93); T=TOP; g=gold(); disc(.40,.12,0,.04,T,"navyd",.03); disc(.32,.17,0,.04,T+.115,"navyd",.03); cut(rounded(.26,.09,.02,0,0),.02,metal("goldlight",.3,.3),.006).location=(.158,-.235,T+.20); [o for o in bpy.data.objects][-1].rotation_euler[2]=math.radians(30)
    lathe([(.24,0),(.25,.035),(.17,.075),(.07,.13),(.055,.22),(.085,.27),(.075,.31),(.20,.38),(.32,.52),(.375,.72),(.40,.92),(.415,.95),(.395,.965),(.365,.93),(.33,.76),(0,.60)],g,0,.04,T+.28,n=6); ring(.386,.018,0,.04,T+.28+.80,metal("goldlight",.3,.3),axis="z")
    def ears():
        for s in(-1,1): sweep([(s*.36,0,.86),(s*.56,0,.88),(s*.60,0,.68),(s*.46,0,.50),(s*.29,0,.48)],[.034,.036,.036,.034,.030],g,seg=20)
    put(ears,0,.04,T+.28,24)
    def st(): cut([((.115 if i%2==0 else .052)*math.sin(i*math.pi/5),(.115 if i%2==0 else .052)*math.cos(i*math.pi/5)) for i in range(10)],.05,metal("goldlight",.3,.3),.012)
    a=math.radians(FACE); put(st,.372*math.sin(a),.04-.372*math.cos(a),T+.28+.66,FACE,1.15,-10)
    r=random.Random(8); cs=("coral","bluebell","mintr","honey","plumy","starpink")
    for i in range(54):
        a,q=r.uniform(0,TAU),math.sqrt(r.uniform(.24,.76)); o=box(.075,.045,.012,0,0,0,cs[i%6],.004); o.location=(q*math.cos(a),q*math.sin(a),T+.012+.014*(i%3)); o.rotation_euler=(r.uniform(-.3,.3),r.uniform(-.3,.3),r.uniform(0,3))
    for x,y,t,c in((-.52,-.42,20,"coral"),(.55,-.40,-35,"bluebell"),(.12,-.66,5,"starpink")): put(lambda: sweep([(-.13+.0145*k,.035*math.cos(k*1.05),.035+.035*math.sin(k*1.05)) for k in range(19)],.012,c,seg=10,n=4),x,y,T,t)
def coins():
    "Money and what it costs."
    foot(.93); T=TOP; g=gold(); r=random.Random(3); R,h=.215,.075
    def coin(): cyl(R,h*.94,0,0,0,g,.016,n=72); o=ring(R-.045,.012,0,0,h*.94,metal("goldlight",.3,.3),axis="z"); cyl(R*.42,.012,0,0,h*.94-.002,metal("goldlight",.3,.3),.005)
    for x,y,n in((-.58,-.24,4),(-.13,-.46,7),(.34,-.44,3),(.66,-.10,6)):
        for i in range(n): put(coin,x+r.uniform(-.012,.012),y+r.uniform(-.012,.012),T+h*i)
    def dial():
        cyl(.50,.14,0,0,0,"navyd",.04,axis="y",n=96); cyl(.43,.03,0,-.07,0,"milky",.01,axis="y",n=96)
        def arc(a0,a1,c): n=14; P=[(q*math.cos(math.radians(a)),q*math.sin(math.radians(a))) for q,A in((.385,[a0+(a1-a0)*k/n for k in range(n+1)]),(.27,[a1+(a0-a1)*k/n for k in range(n+1)])) for a in A]; cut(P,.03,c,.008).location.y=-.09
        arc(205,132,"dialgreen"); arc(127,53,"dialamber"); arc(48,-25,"dialred")
        o=cut([(-.032,-.06),(.032,-.06),(.012,.31),(-.012,.31)],.03,"inky",.008); o.location.y=-.115; o.rotation_euler[1]=math.radians(28); cyl(.055,.05,0,-.115,0,"inky",.015,axis="y"); cut(rounded(.22,.07,.02,0,-.25),.02,"printg",.006).location.y=-.09
    box(.60,.34,.10,.0,.36,T,"timberd",.03); cyl(.07,.34,0,.38,T+.08,"timberd",.015); put(dial,.0,.36,T+.95,16)
def car_():
    "Electric, on a stage that turns."
    foot(.95); T=TOP; disc(.86,.075,0,0,T,"navyd",.025); disc(.80,.03,0,0,T+.07,"milky",.012); ring(.855,.013,0,0,T+.045,own("ringlit",(.50,.92,1),(.35,.85,1),3.0,.6),axis="z"); Z=T+.10
    def superring(x,w,z0,z1,p,n=44):
        g=lambda v: math.copysign(abs(v)**(2/p),v); return [(x,w*g(math.cos(TAU*k/n)),(z0+z1)/2+(z1-z0)/2*g(math.sin(TAU*k/n))) for k in range(n)]
    def f():
        body=[(.80,.10,.17,.23,2.5),(.785,.22,.12,.29,3),(.70,.29,.09,.335,3.6),(.50,.325,.08,.375,4),(.20,.335,.08,.405,4),(-.20,.34,.08,.415,4),(-.52,.33,.08,.42,4),(-.70,.30,.10,.405,3.6),(-.78,.24,.14,.375,3),(-.80,.12,.20,.33,2.5)]
        rings([superring(*p) for p in soft([Vector(b) for b in body],5)],"carbody")
        cab=[(.44,.20,.34,.395,3),(.34,.255,.34,.455,3.2),(.14,.275,.34,.575,3.4),(-.10,.275,.34,.625,3.4),(-.34,.265,.34,.595,3.4),(-.56,.235,.34,.495,3.2),(-.68,.16,.34,.415,3)]; rings([superring(*p) for p in soft([Vector(b) for b in cab],5)],metal("carglass",.0,.12))
        roof=[(.10,.17,.575,.606,3),(-.06,.215,.60,.640,3),(-.24,.215,.60,.632,3),(-.40,.17,.565,.594,3)]; rings([superring(*p) for p in soft([Vector(b) for b in roof],5)],"carbody")
        for x in(-.47,.48):
            for s in(-1,1): cyl(.135,.095,x,s*.305,.125,"tire",.03,axis="y"); cyl(.085,.10,x,s*.31,.125,metal("truss",.4),.012,axis="y"); [rod((x,s*.362,.125),(x+.07*math.cos(TAU*k/5+.3),s*.362,.125+.07*math.sin(TAU*k/5+.3)),.012,"tire") for k in range(5)]
        for s in(-1,1): ball(.055,.735,s*.185,.275,bulb("headl"),(.55,1.15,.55)); ball(.045,-.775,s*.19,.335,own("taill",(1,.24,.26),(1,.14,.14),3,.5),(.5,1.5,.6))
        cyl(.045,.012,-.52,-.338,.315,own("plug",(.55,1,.75),(.4,1,.7),2.5,.5),.004,axis="y")
    put(f,.08,-.10,Z,-8,.98)
    def charger():
        box(.24,.20,.80,0,0,0,"milky",.07); cut(rounded(.15,.20,.03,0,.60),.02,"screeny",.006).location.y=-.10; cut([(-.005,.68),(-.04,.59),(-.008,.59),(-.018,.525),(.036,.615),(.006,.615),(.022,.68)],.02,own("plug",(.55,1,.75),(.4,1,.7),2.5,.5),.003).location.y=-.112
    put(charger,-.62,.12,Z,24,1.04); sweep([(-.55,.02,Z+.38),(-.52,-.10,Z+.16),(-.56,-.28,Z+.07),(-.52,-.40,Z+.18),(-.47,-.375,Z+.315)],.021,"coaly",seg=14)

# ---- anything else
def stand():
    "A newspaper kiosk. The papers are blank."
    foot(.93,False); T=TOP; k="kiosk"
    box(1.24,.86,.10,0,.10,T,"kioskd",.025); Z=T+.09
    box(1.14,.76,.36,0,.10,Z,k,.03); box(1.14,.10,.76,0,.43,Z+.34,k,.02); [box(.10,.76,.76,s*.52,.10,Z+.34,k,.02) for s in(-1,1)]
    box(.98,.03,.74,0,.37,Z+.35,own("shopin",(1,.88,.62),(1,.76,.40),1.5,.45),.005); light(0,.10,Z+.90,2.6,(1,.76,.42),.12)
    for q in(-.29,.29): box(.42,.03,.22,q,-.285,Z+.07,"kioskl",.012)
    box(1.24,.24,.05,0,-.27,Z+.355,"timberl",.018)
    # blank papers, in piles and on a line
    def paper_(n):
        for i in range(n): box(.25,.17,.032,.004*(i%2),0,.034*i,"newsp",.010)
        z=.034*n; box(.21,.030,.006,0,.045,z-.002,"printg",.002); box(.10,.075,.006,-.055,-.025,z-.002,"skyb",.002); [box(.085,.012,.006,.06,.005-.026*j,z-.002,"printg",.002) for j in range(3)]
    for x,n,a in((-.42,4,4),(-.10,6,-5),(.24,3,3)): put(lambda: paper_(n),x,-.27,Z+.40,a)
    def hung():
        cut(rounded(.17,.23,.012,0,0),.018,"newsp",.005); box(.13,.012,.022,0,-.008,.065,"printg",.003); box(.13,.012,.075,0,-.008,-.03,"skyb",.003); box(.13,.012,.014,0,-.008,-.065,"printg",.003)
    rod((-.48,-.10,Z+.80),(.48,-.10,Z+.80),.012,gold())
    for x in(-.33,-.11,.11,.33): put(hung,x,-.115,Z+.68,0,1.0)
    def rack():
        box(.50,.05,.60,0,0,0,"kioskd",.018)
        for j in range(2):
            box(.50,.10,.04,0,-.05,.05+.27*j,"timberl",.012)
            for q in(-.115,.115): put(hung,q,-.055,.215+.27*j,0,1.0,-10)
    put(rack,.585,.10,Z+.02,90)
    # the roof and the awning
    box(1.32,.94,.08,0,.10,Z+1.09,"kioskd",.025)
    rings([[(sx*w,.10+sy*d,z) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))] for z,w,d in((Z+1.16,.61,.42),(Z+1.26,.48,.30),(Z+1.34,.28,.12))],k,.03); ball(.05,0,.10,Z+1.38,gold()); box(.50,.05,.03,0,.10,Z+1.33,gold(),.01)
    N=9; W=1.26
    for i in range(N):
        c="snow" if i%2 else "kioskl"; x=-W/2+W/N*(i+.5); sheet(lambda u,v: (x-W/N/2+W/N*u,-.33-.20*v,Z+1.10-.03*v-.07*v*v),5,14,c,.03); o=cyl(W/N/2,.03,x,-.53,Z+1.00,c,.008,axis="y",n=40); o.scale=(1,.75,1)
C_SKY=dict(skyb=(.58,.74,.90)); CLAY.update(C_SKY)

NEWS=dict(chip=chip,robot=robot,latenight=latenight,premiere=premiere,concert=concert,gavel=gavel,bull=bull,bear=bear,deal=deal,podium=podium,trophy=trophy,coins=coins,phone=phone,car=car_,star=starwalk,stand=stand,capitol=capitol,pen=pen,globe=globe_,files=files)
PIECES.update({"news-"+k:here(f) for k,f in NEWS.items()})
