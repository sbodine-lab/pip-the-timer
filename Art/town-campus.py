"""A college campus: the far shore, a library with its lawn, a football ground and a coffee cart.
make-town.py loads this file: same command line, camera, light and clay.   blender -b -P Art/make-town.py -- skyline-campus quad~n ...
The tools are the ones from town-cities.py. No names, no letters and no mascots.
The football ground is called gridiron, because stadium is already a building in the town."""
import random
from mathutils import Matrix, Vector
_src=open(os.path.join(HERE,"town-cities.py")).read(); _room=dict(globals()); exec(compile(_src[:_src.index("\nCITIES={")],"town-cities.py","exec"),_room) # its tools, without its pieces
for _k in "arch dome put bowl prism awning lit_ RIGHT TAU night snowy CLAY NEON here own mesh tiles panes_on frustum turned far shoreline Z block bushes curtain roundpanes hill closed solid".split(): globals()[_k]=_room[_k]
canopy_,paint_,soft_=canopy,paint,soft # from town-worlds.py

CLAY.update(cbrick=(.80,.55,.47), cbrick2=(.86,.66,.56), cslate=(.55,.61,.72), cverd=(.56,.80,.73), cturf=(.56,.76,.50), cseat=(.88,.52,.48), cleaf=(.55,.74,.56), cleaf2=(.68,.80,.56), cface=(.99,.97,.92),
    brickq=(.79,.42,.34), brickd=(.70,.36,.30), copper=(.44,.72,.64), copperd=(.34,.60,.54), limestone=(.95,.90,.81), pathq=(.90,.84,.74), team=(.84,.24,.22), teamd=(.72,.18,.18), turf1=(.45,.72,.40), turf2=(.54,.79,.47), post=(1,.80,.24),
    cart=(.26,.50,.50), cartd=(.19,.38,.40), woodm=(.78,.54,.36), board=(.24,.28,.30), chalk=(.88,.90,.88), roast=(.42,.26,.20), kraft=(.80,.62,.44))
def glowing(n, much, c=None):
    "This color gives off a little light at night, and snow still lies on it."
    m=mat(n)
    if night(): b=m.node_tree.nodes["Principled BSDF"]; b.inputs["Emission Color"].default_value=(*lin((.86,.92,1) if snowy() else c or C[n]),1); b.inputs["Emission Strength"].default_value=much
    return n
def lamplight(x, y, z, much, c=(1,.80,.50)):
    "What the lamps throw on the things around them at night."
    if night(): l=bpy.data.lights.new("p","POINT"); l.energy=much; l.color=c; l.shadow_soft_size=.12; o=bpy.data.objects.new("p",l); bpy.context.collection.objects.link(o); o.location=(x,y,z)
def clockface(x, y, z, r, right=False, rim="honey", hands="ofdark", much=1.5):
    "A plain clock: a rim, a pale round and two hands. It is ten past ten."
    f=own("clockface",(.99,.97,.92),((1,.88,.62),much)); ax="x" if right else "y"; at=lambda u,v,o: (x+o,y+u,z+v) if right else (x+u,y-o,z+v)
    cyl(r*1.20,.030,*at(0,0,0),rim,.008,axis=ax); cyl(r,.036,*at(0,0,.004),f,.004,axis=ax)
    for a,l,w in((-58,.52,.085),(62,.74,.065)): a=math.radians(a); rod(at(0,0,.026),at(r*l*math.sin(a),r*l*math.cos(a),.026),r*w,hands)
    ball(r*.11,*at(0,0,.026),hands)

# ---- the far shore
def treetop(s, t, r, c="cleaf", up=1.5):
    x,y=far(s,t); cyl(r*.16,r*up,x,y,Z-.01,"farstone",.004); z=Z+r*(up+.35); ball(r,x,y,z,c,(1,1,1.06)); ball(r*.66,x+r*.62,y-r*.30,z-r*.28,c); ball(r*.60,x-r*.66,y-r*.10,z-r*.24,c)
def college(s, t, w, d, h, c, roof, rh=.24, cols=6, side=2, rows=2, seed=1, gables=(), top=None, stacks=()):
    "A long hall with a pitched roof. `gables` are the pointed fronts on it, `top` a small lantern in the middle of the ridge."
    x,y=far(s,t); f=y-d/2; box(w+.05,d+.05,.07,x,y,Z-.02,"farstone",.010); box(w,d,h,x,y,Z,c,.010); panes_on(x,y,w*.98,d*.94,Z+.07,h-.09,cols,side,rows,fw=.44,fh=.58,seed=seed,t=.020)
    box(w+.05,d+.05,.035,x,y,Z+h-.012,"farwhite",.008); gable(w+.07,d+.09,rh,x,y,Z+h+.020,roof,.010,along="x")
    for q in gables:
        g=.25; box(g,.10,h+.02,x+q,f-.035,Z,c,.008); gable(g+.05,d*.80,.21,x+q,f-.075+d*.40,Z+h+.010,roof,.008); prism([(-g/2,0),(g/2,0),(0,.165)],.024,x+q,f-.080,Z+h+.012,"farstone",.004)
        prism(arch(.115,h*.60),.02,x+q,f-.088,Z+h*.30,"warm",.004); cyl(.026,.02,x+q,f-.094,Z+h+.065,"warm",.003,axis="y")
    for q in stacks: box(.055,.075,.17,x+q,y+.03,Z+h+rh*.62,c,.006); box(.070,.090,.025,x+q,y+.03,Z+h+rh*.62+.165,"farstone",.006)
    if top:
        z=Z+h+rh; box(.17,.17,.10,x,y,z-.055,"farwhite",.008); cyl(.068,.13,x,y,z+.04,"warm",.006,n=8); [cyl(.011,.13,x+.074*math.cos(a),y+.074*math.sin(a),z+.04,"farwhite",.002) for a in [TAU*(k+.5)/8 for k in range(8)]]; cyl(.092,.02,x,y,z+.165,"farwhite",.006); dome(.080,x,y,z+.18,top,1.05); ball(.016,x,y,z+.275,"honey")
    return x,y
def arena():
    "A football ground. It lies across the picture."
    cyl(1,.05,0,0,-.01,"farstone",.012).scale=(.70,.43,1); lean=.42; sx,sy=.68,.40
    bowl([(.84,.0),(.96,.35),(.94,.40),(.88,.40),(.88,.33)],c="farwhite",sx=sx,sy=sy,lean=lean); o=bowl([(.885,.38),(.80,.32),(.80,.29),(.72,.24),(.72,.21),(.64,.155),(.64,.05)],c="cseat",sx=sx,sy=sy,lean=lean)
    paint_(o,["farwhite"],lambda p: int((math.atan2(p.center.y/sy,p.center.x/sx)+math.pi)/TAU*16)%4==1)
    cyl(1,.03,0,0,.035,glowing("cturf",.55),0).scale=(.65*sx,.65*sy,1); tiles([(-.33+.11*k-.006,-.33+.11*k+.006,-.17,.17,.06,.069) for k in range(7)],"farwhite")
    for k in range(15):
        a=-RIGHT+(k-7)*.205; o=box(.062,.03,.13,.90*sx*math.cos(a),.90*sy*math.sin(a),.045,"glass" if k%4 else "warm",.006,math.atan2(sx*math.sin(a),sy*math.cos(a))+RIGHT); o.rotation_euler[0]=0
    for q in(-1,1): rod((q*.34,0,.06),(q*.34,0,.13),.008,"honey"); rod((q*.34,-.05,.13),(q*.34,.05,.13),.007,"honey"); [rod((q*.34,e,.13),(q*.34,e,.27),.006,"honey") for e in(-.05,.05)]
    for x,y,h in((-.52,.33,1.02),(.52,.33,1.02),(-.70,-.10,.80),(.70,-.10,.80)):
        cyl(.017,h,x,y,0,"farwhite",.003); box(.23,.035,.145,x,y-.01,h-.02,"farsteel",.008); tiles([(x-.098+.068*i,x-.098+.060+.068*i,y-.042,y-.02,h-.005+.062*j,h+.049+.062*j) for i in range(3) for j in range(2)],"warm")
def clocktower(s, t):
    x,y=far(s,t); w=.42; f=y-w/2; r=x+w/2; box(w+.16,w+.16,.12,x,y,Z-.02,"farstone",.012); box(w,w,1.20,x,y,Z,"cbrick",.012)
    for q in(-1,1):
        for e in(-1,1): box(.075,.075,1.20,x+q*(w/2-.02),y+e*(w/2-.02),Z,"cbrick2",.008)
    for z in(.42,.80): box(w+.045,w+.045,.035,x,y,Z+z,"farstone",.008)
    for k,z in enumerate((.16,.51,.88)):
        for q in(-.075,.075): prism(arch(.075,.22),.02,x+q,f-.008,Z+z,"glass" if (k+(q>0))%3 else "warm",.004); prism(arch(.075,.22),.02,r+.008,y+q,Z+z,"glass" if (k+(q>0))%3 else "warm",.004,RIGHT)
    z=Z+1.19; box(w+.09,w+.09,.05,x,y,z,"farwhite",.012); box(w+.01,w+.01,.38,x,y,z+.04,"farstone",.014); clockface(x,f-.012,z+.235,.145,rim="farwhite",hands="farink",much=1.1); clockface(r+.012,y,z+.235,.145,True,rim="farwhite",hands="farink",much=1.1)
    z+=.41; box(w+.09,w+.09,.045,x,y,z,"farwhite",.012); v=.33; box(v,v,.30,x,y,z+.04,"farwhite",.012)
    for q in(-.075,.075): prism(arch(.095,.22),.02,x+q,y-v/2-.004,z+.075,"warm",.004); prism(arch(.095,.22),.02,x+v/2+.004,y+q,z+.075,"warm",.004,RIGHT)
    for q in(-1,1):
        for e in(-1,1): turned(4,.045,.006,.15,x+q*.205,y+e*.205,z+.04,"farstone",math.pi/4,.003)
    box(v+.07,v+.07,.035,x,y,z+.33,"farstone",.010); turned(4,.290,.012,.35,x,y,z+.36,"cverd",math.pi/4,.008); cyl(.010,.09,x,y,z+.69,"farwhite",.002); ball(.026,x,y,z+.79,"honey")
def rotunda(s, t):
    "The library: a porch with columns, and a round hall under a dome."
    x,y=far(s,t); w,d,h=.98,.50,.46; f=y-d/2; box(w+.10,d+.10,.07,x,y,Z-.02,"farstone",.010); box(w,d,h,x,y,Z+.03,"far3",.010); panes_on(x,y,w*.98,d*.98,Z+.10,h-.10,9,4,2,fw=.40,fh=.62,seed=8,t=.020); box(w+.05,d+.05,.045,x,y,Z+h+.015,"farwhite",.010)
    p=.56; [box(p+.06+.05*k,.20+.05*k,.028,x,f-.07-.025*k,Z+.055-.028*k,"farwhite",.006) for k in range(3)]; box(p-.02,.03,h-.10,x,f-.012,Z+.06,"farstone",.004); [box(.07,.02,.26,x+q,f-.030,Z+.09,"warm",.004) for q in(-.155,0,.155)]
    [cyl(.022,h-.09,x-p/2+.035+k*(p-.07)/5,f-.135,Z+.08,"farwhite",.004) for k in range(6)]; box(p+.03,.19,.05,x,f-.085,Z+h-.015,"farwhite",.008); gable(p+.07,.22,.15,x,f-.085,Z+h+.035,"farwhite",.008); prism([(-.21,.022),(.21,.022),(0,.108)],.02,x,f-.200,Z+h+.035,"far3",.003)
    z=Z+h+.055; cyl(.27,.06,x,y,z,"farwhite",.010); cyl(.225,.17,x,y,z+.05,"far3",.008)
    for k in range(20): a=TAU*k/20; cyl(.013,.16,x+.238*math.cos(a),y+.238*math.sin(a),z+.055,"farwhite",.002)
    for k in range(20): a=TAU*(k+.5)/20; box(.034,.02,.10,x+.226*math.cos(a),y+.226*math.sin(a),z+.080,"warm" if k%3 else "glass",.003,a+RIGHT)
    cyl(.265,.035,x,y,z+.21,"farwhite",.010); dome(.245,x,y,z+.24,"cverd",.98); cyl(.050,.075,x,y,z+.465,"farwhite",.006); dome(.050,x,y,z+.54,"cverd"); ball(.016,x,y,z+.60,"honey")
def skyline_campus():
    "Brick halls among trees, a tall clock tower, the library under its dome, and the football ground with its lights on."
    shoreline(seed=6); hill(-1.02,.36,.98,.26,.78,"farhill2"); hill(1.80,.36,1.35,.28,.74,"farhill"); hill(.35,.40,1.0,.24,.50,"farhill2"); hill(2.95,.26,.58,.22,.52,"farhill2")
    x,y=far(-2.66,.0); put(arena,x,y,Z,1,math.radians(30))
    college(-1.62,.05,.80,.34,.50,"cbrick","cslate",cols=7,rows=2,seed=2,gables=(-.24,.24),stacks=(0,)); college(-.80,.10,.62,.36,.66,"farstone","cslate",.26,cols=5,rows=3,seed=5,gables=(0,))
    college(.02,.12,.95,.32,.42,"cbrick2","cslate",cols=8,rows=2,seed=9); clocktower(-.02,-.02)
    rotunda(.90,.16); college(1.82,.04,.78,.36,.54,"cbrick","cverd",.24,cols=7,rows=2,seed=12,gables=(-.0,),top="cverd")
    x,y=block(2.46,.08,.40,.36,.72,"farteal",5,4,5,top="far0",seed=2); college(3.06,.0,.46,.30,.40,"cbrick2","cslate",.20,cols=4,rows=2,seed=15,stacks=(.12,))
    college(-1.16,-.21,.36,.24,.28,"cbrick2","cslate",.15,cols=3,rows=1,seed=17); college(1.41,-.22,.34,.24,.28,"farstone","cverd",.15,cols=3,rows=1,seed=19)
    for s,t,r,c in((-3.36,.02,.115,"cleaf"),(-3.22,-.16,.09,"cleaf2"),(-2.02,-.18,.12,"cleaf"),(-1.86,-.30,.085,"cleaf2"),(-.62,-.26,.11,"cleaf"),(-.44,-.34,.08,"cleaf2"),(.34,-.28,.12,"cleaf"),(.52,-.37,.075,"cleaf2"),(2.06,-.26,.115,"cleaf"),(2.26,-.32,.08,"cleaf2"),(2.70,-.26,.10,"cleaf"),(3.42,-.06,.11,"cleaf"),(-1.42,.36,.12,"cleaf2"),(1.42,.34,.13,"cleaf")): treetop(s,t,r,c)
    bushes([(-2.9,-.40,.055),(-2.36,-.40,.06),(-.22,-.40,.05),(.12,-.40,.05),(1.02,-.42,.055),(1.66,-.42,.05),(3.00,-.30,.06)])

# ---- small landmarks
def tree_(x, y, s, c="leaf", z=.10): cyl(.045*s,.30*s,x,y,z,"wood",.01); ball(.20*s,x,y,z+.44*s,c,(1,1,1.08)); ball(.13*s,x+.13*s,y-.05*s,z+.36*s,c); ball(.12*s,x-.13*s,y-.03*s,z+.37*s,c)
def lamppost(x, y, z=.10): cyl(.016,.36,x,y,z,"ofdark",.003); cyl(.034,.025,x,y,z,"ofdark",.006); ball(.048,x,y,z+.395,"warm"); cyl(.030,.020,x,y,z+.435,"ofdark",.005)
def quad():
    "The library: wide steps, white columns, a copper dome, and a lawn in front to lie on."
    box(1.62,1.72,.09,c="slab",b=.03); y=.40; w,d,h=1.36,.72,.74; f=y-d/2; g=.135
    for q in(-1,1): box(.62,.70,.035,q*.43,-.46,.080,"grass",.015)
    box(.20,.78,.012,0,-.46,.085,"pathq",.004)
    box(w+.08,d+.06,.09,0,y,.08,"limestone",.02); box(w,d,h,0,y,g,"brickq",.025); [box(.09,.09,h,q*(w/2-.03),e,g,"limestone",.012) for q in(-1,1) for e in(f+.03,y+d/2-.03)]
    for q in(-.53,.53): prism(arch(.17,.44),.03,q,f-.004,g+.13,"limestone",.008); prism(arch(.115,.38),.03,q,f-.016,g+.16,"warm" if q>0 else "glass",.006)
    for q in(-.20,.0,.20): prism(arch(.155,.46),.03,w/2+.004,y+q,g+.12,"limestone",.008,RIGHT); prism(arch(.105,.40),.03,w/2+.016,y+q,g+.15,"glass" if q else "warm",.006,RIGHT)
    box(w+.10,d+.10,.075,0,y,g+h-.01,"limestone",.018); z=g+h+.06; box(w-.10,d-.10,.05,0,y,z-.01,"limestone",.015)
    p=.80; [box(p+.10,.075*(4-k)+.20,.034,0,f-(.075*(4-k)+.20)/2+.02,.085+.034*k,"limestone",.008) for k in range(4)]; F=f-.20
    box(p-.06,.03,h-.12,0,f-.010,g+.06,"limestone",.008); box(.17,.03,.42,0,f-.026,g+.085,"wood",.010); [box(.115,.03,.36,q,f-.026,g+.12,"warm",.008) for q in(-.215,.215)]
    for k in range(4): x=-p/2+.075+k*(p-.15)/3; cyl(.043,h-.155,x,F+.055,.255,"white",.008,r2=.036); box(.105,.105,.035,x,F+.055,.222,"white",.008); box(.105,.105,.035,x,F+.055,g+h-.045,"white",.008)
    box(p+.06,.27,.085,0,F+.105,g+h-.012,"white",.014); gable(p+.12,.31,.24,0,F+.105,g+h+.070,"white",.016); prism([(-.31,.035),(.31,.035),(0,.175)],.03,0,F-.050,g+h+.070,"limestone",.006); cyl(.048,.025,0,F-.066,g+h+.145,"copper",.005,axis="y")
    X=0; Y=y+.02; cyl(.335,.06,X,Y,z+.03,"limestone",.015); cyl(.285,.20,X,Y,z+.08,"limestone",.010)
    for k in range(16):
        a=TAU*k/16; cyl(.017,.19,X+.300*math.cos(a),Y+.300*math.sin(a),z+.085,"white",.003); a+=TAU/32; box(.058,.02,.125,X+.286*math.cos(a),Y+.286*math.sin(a),z+.115,"warm" if k%4 else "glass",.004,a+RIGHT)
    cyl(.335,.045,X,Y,z+.275,"white",.014); dome(.305,X,Y,z+.315,"copper",.92)
    for k in range(12): a=TAU*k/12; tube([(X+.306*math.cos(b)*math.cos(a),Y+.306*math.cos(b)*math.sin(a),z+.315+.306*.92*math.sin(b)) for b in [RIGHT*.95*i/12 for i in range(13)]],.008,"copperd")
    cyl(.066,.10,X,Y,z+.585,"white",.010); cyl(.050,.105,X,Y,z+.590,"warm",.006); dome(.066,X,Y,z+.685,"copper"); ball(.022,X,Y,z+.765,"honey")
    tree_(-.60,-.36,.86); tree_(.60,-.60,.74); lamppost(-.155,-.74); lamppost(.155,-.74)
    box(.24,.09,.025,-.44,-.68,.185,"wood",.008); box(.24,.022,.10,-.44,-.625,.215,"wood",.008); [box(.022,.08,.075,-.44+q*.09,-.68,.115,"ofdark",.005) for q in(-1,1)]
def pennant_(x, y, z, h, c, turn=0, l=.24):
    cyl(.011,h,x,y,z,"white",.003); ball(.018,x,y,z+h,"gold"); o=prism([(0,0),(l,.068),(0,.136)],.020,x,y,z+h-.155,c,.005,turn)
def goal(x, turn):
    "A forked post, as high as three rows of seats."
    def f(): rod((0,0,0),(0,0,.17),.017,"post"); rod((0,-.155,.17),(0,.155,.17),.015,"post"); [rod((0,q*.155,.165),(0,q*.155,.52),.013,"post") for q in(-1,1)]; [ball(.015,0,q*.155,.17,"post") for q in(-1,1)]; [ball(.013,0,q*.155,.52,"post") for q in(-1,1)]
    put(f,x,0,.085,1,turn)
def gridiron():
    "A small football ground: striped grass, two goals, red and cream seats, flags all around."
    sx,sy,lean=1.02,.86,.46; cyl(1,.08,c="slab",b=.03).scale=(sx*1.02,sy*1.03,1)
    bowl([(.86,.05),(.945,.44),(.930,.49),(.88,.49),(.88,.40)],c="limestone",sx=sx,sy=sy,lean=lean)
    o=bowl([(.885,.465),(.835,.41),(.835,.375),(.785,.33),(.785,.295),(.735,.25),(.735,.215),(.685,.17),(.685,.06)],c="team",sx=sx,sy=sy,lean=lean); paint_(o,["cream"],lambda p: int((math.atan2(p.center.y/sy,p.center.x/sx)+math.pi)/TAU*20)%5==2)
    cyl(1,.03,0,0,.055,glowing("turf1",.16),0).scale=(.70*sx,.70*sy,1); L,W_=.50,.30
    n=10; tiles([(-L+2*L*k/n,-L+2*L*(k+1)/n,-W_,W_,.080,.0895) for k in range(0,n,2)],glowing("turf2",.16)); [tiles([(q*L-.045+q*.045,q*L+.045+q*.045,-W_,W_,.080,.0905)],"team") for q in(-1,1)]
    tiles([(-L+2*L*k/n-.006,-L+2*L*k/n+.006,-W_,W_,.088,.094) for k in range(n+1)]+[(-L-.09,L+.09,q*W_-.007,q*W_+.007,.088,.094) for q in(-1,1)]+[(q*(L+.09)-.007,q*(L+.09)+.007,-W_,W_,.088,.094) for q in(-1,1)],"line")
    goal(-L-.10,0); goal(L+.10,0)
    for k in range(17): # the way in, all along the outside
        a=-RIGHT+(k-8)*.20; f=1+lean*math.sin(a); q=.895; o=box(.105,.05,.27*f+.03,q*sx*math.cos(a),q*sy*math.sin(a),.085,"team" if k%4==0 else "glass" if k%2 else "warm",.015,math.atan2(sx*math.sin(a),sy*math.cos(a))+RIGHT)
    for i,a in enumerate((2,26,70,91,112,154,178)):
        a=math.radians(a); pennant_(.915*sx*math.cos(a),.915*sy*math.sin(a),.46*(1+lean*math.sin(a)),.34,("team","cream")[i%2])
    lamplight(0,-.10,1.45,16,(1,.93,.80))
    for x,y_ in((-.62,.66),(.62,.66)):
        cyl(.030,1.40,x,y_,.05,"white",.006); box(.40,.05,.26,x,y_,1.38,"white",.02); [ball(.040,x-.13+.087*i,y_-.030,1.445+.115*j,"warm",(1,.6,1)) for i in range(4) for j in range(2)]
def papercup(x, y, z, s=1, c="team"):
    cyl(.060*s,.17*s,x,y,z,"white",.006*s,r2=.082*s); cyl(.0705*s,.075*s,x,y,z+.050*s,c,.002,r2=.0795*s); cyl(.090*s,.022*s,x,y,z+.168*s,"roast",.006*s); cyl(.074*s,.020*s,x,y,z+.188*s,"roast",.006*s)
def wheel_(x, y, z, r):
    ring(r,.022,x,y,z,"ofdark"); cyl(.036,.05,x,y,z,"gold",.008,axis="y"); [rod((x,y,z),(x+r*math.cos(a),y,z+r*math.sin(a)),.0095,"woodm") for a in [TAU*k/10 for k in range(10)]]
def coffeecart():
    "Coffee between two lectures, from a cart under a red and cream umbrella."
    box(1.66,1.30,.08,c="slab",b=.035); tiles([(-.80+.32*k-.005,-.80+.32*k+.005,-.62,.62,.075,.0815) for k in range(1,5)]+[(-.80,.80,q-.005,q+.005,.075,.0815) for q in(-.21,.21)],"seam"); y=.10; z=.26
    box(1.06,.56,.44,-.04,y,z,"cart",.035); box(1.10,.60,.05,-.04,y,z-.01,"cartd",.012); f=y-.28
    for q in(-.30,.05): box(.29,.025,.27,-.09+q,f-.002,z+.085,"cartd",.012); box(.235,.025,.215,-.09+q,f-.010,z+.112,"cart",.010)
    box(.025,.38,.27,.495,y,z+.085,"cartd",.012); box(.025,.32,.215,.503,y,z+.112,"cart",.010)
    box(1.20,.70,.055,-.04,y,z+.435,"woodm",.018); [wheel_(x,f-.050,.255,.17) for x in(-.36,.30)]; [wheel_(x,y+.33,.255,.17) for x in(-.36,.30)]; [rod((-.56,y+q*.22,z+.30),(-.80,y+q*.22,z+.40),.016,"gold") for q in(-1,1)]; rod((-.80,y-.24,z+.40),(-.80,y+.24,z+.40),.022,"woodm")
    t=z+.49; box(.42,.30,.24,.24,y+.06,t,"steel",.035); box(.44,.32,.04,.24,y+.06,t+.235,"team",.014); box(.34,.03,.09,.24,y-.095,t+.12,"ofdark",.010); [cyl(.020,.05,.24+q,y-.115,t+.085,"ofdark",.004) for q in(-.09,.09)]; box(.32,.10,.025,.24,y-.13,t,"ofdark",.008); [papercup(.24+q,y-.13,t+.020,.36) for q in(-.09,.09)]; ball(.018,.40,y-.10,t+.20,"warm"); [cyl(.034,.05,.16+.08*k,y+.08,t+.270,"white",.006,r2=.042) for k in range(3)]
    papercup(-.42,y-.06,t,1.75); box(.20,.16,.10,-.10,y-.16,t,"kraft",.015) ; [ball(.050,-.145+.09*k,y-.16,t+.105,"pretzelc",(1,.8,.62)) for k in range(2)]
    px,py=-.10,y+.10; cyl(.022,1.30,px,py,t-.10,"white",.005); o=canopy_(.80,.42,"team",8,["cream"],lambda g: g%2,.05,.030); o.location=(px,py,t+.80); o.rotation_euler[2]=math.radians(8); ball(.036,px,py,t+1.245,"gold")
    for x,y_ in((-.40,-.10),(.30,-.16)): rod((x,y_,t+.62),(x,y_,t+.95),.007,"ofdark"); cyl(.030,.030,x,y_,t+.625,"ofdark",.006); ball(.052,x,y_,t+.585,"warm") # two lamps under the cloth
    lamplight(.02,-.30,t+.62,7)
    for k in range(8): a=TAU*k/8+math.radians(8); ball(.030,px+.805*math.cos(a),py+.805*math.sin(a),t+.785,lit_("nyellow",NEON["nyellow"]))
    x0,y0=.62,-.40; put(lambda: (prism([(-.13,0),(.13,0),(.13,.40),(-.13,.40)],.030,0,-.055,0,"woodm",.010),prism([(-.13,0),(.13,0),(.13,.40),(-.13,.40)],.030,0,.055,0,"woodm",.010),box(.205,.02,.30,0,-.068,.062,"board",.006),cyl(.034,.012,.0,-.082,.275,"chalk",.003,axis="y"),[box(l,.010,.014,0,-.081,.09+.045*k,"chalk",.002) for k,l in enumerate((.10,.14,.12))]),x0,y0,.08,1,math.radians(14))
    cyl(.095,.030,-.62,-.44,.34,"woodm",.010); [rod((-.62+.045*math.cos(a),-.44+.045*math.sin(a),.35),(-.62+.085*math.cos(a),-.44+.085*math.sin(a),.08),.011,"ofdark") for a in(.6,2.2,3.7,5.3)]

# ---- Ann Arbor: the first college town. Its places are told by their shapes alone. No names, no letters, no marks.
CLAY.update(navy=(.13,.24,.45), maize=(1,.80,.18), ashlar=(.86,.80,.70), ashlar2=(.78,.72,.63), leadroof=(.42,.48,.56), blackcube=(.17,.18,.22), paving=(.80,.70,.62), paving2=(.88,.80,.72), tan=(.93,.84,.68), signred=(.80,.22,.24), nightblue=(.20,.33,.60))
def elm(x, y, s, c="leaf"): tree_(x,y,s,c,.09)
def lancet(w, h): return [(-w/2,0),(w/2,0),(w/2,h*.62),(w*.26,h*.86),(0,h),(-w*.26,h*.86),(-w/2,h*.62)]
def a2_cube():
    "A big dark cube standing on one corner, on a brick plaza. Give it a push."
    box(1.60,1.50,.08,c="slab",b=.03); tiles([(-.74+.185*i,-.74+.185*i+.172,-.69+.173*j,-.69+.173*j+.160,.074,.084) for i in range(8) for j in range(8) if (i+j)%2],"paving"); tiles([(-.74+.185*i,-.74+.185*i+.172,-.69+.173*j,-.69+.173*j+.160,.074,.084) for i in range(8) for j in range(8) if not (i+j)%2],"paving2")
    cyl(.17,.05,0,.04,.08,"ofdark",.01); cyl(.05,.12,0,.04,.11,"ofdark",.008); w=.80
    o=box(w,w,w,0,0,-w/2,"blackcube",.030); o.rotation_mode="XYZ"; m=Matrix.Rotation(math.radians(24),4,"Z")@Matrix.Rotation(math.atan(math.sqrt(2)),4,Vector((1,-1,0)).normalized()); o.matrix_world=Matrix.Translation((0,.04,.20+w*math.sqrt(3)/2))@m@Matrix.Translation(-Vector(sum((Vector(c) for c in o.bound_box),Vector())/8))
    for x,y in((-.58,-.52),(.58,-.52)): lamppost(x,y,.08)
    elm(-.60,.52,.80); elm(.62,.50,.68)
    box(.34,.10,.028,.10,-.60,.19,"wood",.008); [box(.024,.09,.10,.10+q*.13,-.60,.09,"ofdark",.005) for q in(-1,1)]
def a2_marquee():
    "The old movie palace: a tall sign with running lights, and a lit canopy over the doors."
    box(1.60,1.50,.08,c="slab",b=.03); y=.22; w,d,h=1.36,.92,1.02; f=y-d/2; box(w,d,h,0,y,.07,"brickq",.022); box(w+.06,d+.06,.06,0,y,.07+h-.01,"limestone",.014)
    box(.62,d-.10,.26,0,y+.03,.07+h+.03,"brickq",.02); box(.68,d-.06,.05,0,y+.03,.07+h+.28,"limestone",.012); prism([(-.31,0),(.31,0),(.16,.11),(-.16,.11)],.06,0,f+.10,.07+h+.32,"limestone",.010)
    for q in(-.44,0,.44): prism(arch(.24,.44),.03,q,f-.004,.62,"limestone",.008); prism(arch(.170,.37),.03,q,f-.016,.65,"warm" if q else "glass",.006)
    for q in(-.24,.06,.36): prism(arch(.16,.36),.03,w/2+.004,y+q-.06,.62,"limestone",.008,RIGHT); prism(arch(.105,.30),.03,w/2+.016,y+q-.06,.65,"glass" if q<0 else "warm",.006,RIGHT)
    box(1.00,.03,.34,0,f-.006,.09,"ofdark",.008); [box(.19,.03,.29,-.345+.23*k,f-.018,.10,"warm",.006) for k in range(4)]
    box(1.16,.42,.18,0,f-.19,.46,"signred",.022); box(1.06,.02,.115,0,f-.402,.492,"sheet",.006); box(.02,.34,.115,.582,f-.19,.492,"sheet",.006)
    for k in range(12): ball(.018,-.55+.10*k,f-.408,.475,lit_("nyellow",NEON["nyellow"])); ball(.018,-.55+.10*k,f-.408,.630,lit_("nyellow",NEON["nyellow"]))
    [tiles([(-.42+.17*k,-.42+.17*k+l,f-.418,f-.405,.528+.035*j,.540+.035*j)],"ofdark") for k in range(5) for j,l in((0,.10),(1,.13))]
    x=-.50; Y=f-.13; box(.14,.24,.98,x,Y,.68,"signred",.030); box(.17,.05,.90,x,Y-.105,.72,"maize",.014); [ball(.022,x,Y-.142,.77+.09*k,lit_("nyellow",NEON["nyellow"])) for k in range(10)]; ball(.075,x,Y,1.70,"maize"); [box(.02,.13,.075,x+.072,Y+.02,.76+.135*k,"sheet",.006) for k in range(6)]
    lamplight(.05,f-.34,.34,6); lamppost(.66,-.60,.08)
def a2_law():
    "The law quad: a tall reading room of pale stone, pointed windows and little spires."
    box(1.62,1.62,.08,c="slab",b=.03); [box(.64,.46,.03,q*.43,-.54,.070,"grass",.012) for q in(-1,1)]; box(.18,.54,.012,0,-.54,.074,"pathq",.004)
    y=.28; w,d,h=1.40,.66,.62; f=y-d/2; box(w+.08,d+.08,.09,0,y,.07,"ashlar2",.015); box(w,d,h,0,y,.12,"ashlar",.018); gable(w+.05,d+.10,.44,0,y,.12+h,"leadroof",.014,along="x")
    for q in(-1,1): prism([(-d/2-.045,0),(d/2+.045,0),(d/2+.045,.05),(0,.51),(-d/2-.045,.05)],.07,q*(w/2-.01),y,.12+h-.02,"ashlar",.010,RIGHT)
    for k in range(5):
        x=-.52+.26*k; prism(lancet(.165,.50),.03,x,f-.004,.19,"limestone",.006); prism(lancet(.120,.44),.03,x,f-.018,.215,"warm" if k!=1 else "glass",.004); box(.012,.012,.36,x,f-.036,.22,"limestone",.002)
    for k in range(6): x=-.65+.26*k; box(.065,.12,.60,x,f-.05,.10,"ashlar2",.010); turned(4,.050,.004,.20,x,f-.05,.70,"ashlar",math.pi/4,.003)
    prism(lancet(.30,.62),.03,w/2+.028,y,.22,"limestone",.008,RIGHT); prism(lancet(.235,.55),.03,w/2+.042,y,.25,"warm",.005,RIGHT); [box(.012,.012,.42,w/2+.062,y+q*.045,.26,"limestone",.002) for q in(-1,1)]
    for q in(-1,1): # the gate towers
        x=q*.62; Y=f-.02; box(.21,.21,1.12,x,Y,.09,"ashlar",.014); box(.25,.25,.04,x,Y,1.19,"limestone",.008); [turned(4,.040,.004,.17,x+a*.09,Y+b*.09,1.22,"ashlar2",math.pi/4,.003) for a in(-1,1) for b in(-1,1)]
        for z in(.40,.82): prism(lancet(.075,.24),.02,x,Y-.110,z,"warm" if z>.5 else "glass",.003); prism(lancet(.075,.24),.02,x+.110,Y,z,"warm" if z<.5 else "glass",.003,RIGHT)
    elm(-.56,-.52,.78); elm(.58,-.50,.70); lamppost(-.14,-.74,.08); lamppost(.14,-.74,.08)
def a2_hall():
    "The middle of campus: a wide hall with eight tall columns, crossing paths and a lawn to lie on."
    box(1.66,1.70,.08,c="slab",b=.03); [prism([(0,0),(.0,.0),(.0,.0)],.001,0,0,-1,"grass",0)] if 0 else None
    box(1.52,.82,.03,0,-.40,.070,"grass",.012); o=box(1.62,.13,.012,0,-.40,.094,"pathq",.004); o.rotation_euler[2]=math.radians(28); o=box(1.62,.13,.013,0,-.40,.094,"pathq",.004); o.rotation_euler[2]=math.radians(-28); cyl(.17,.016,0,-.40,.094,"pathq",.004); cyl(.105,.020,0,-.40,.097,"nightblue",.004); cyl(.070,.024,0,-.40,.097,"maize",.004)
    y=.46; w,d,h=1.50,.56,.76; f=y-d/2; box(w+.08,d+.06,.10,0,y,.07,"limestone",.015); box(w,d,h,0,y,.15,"tan",.018); box(w+.08,d+.08,.09,0,y,.15+h-.01,"limestone",.014); box(w-.16,d-.12,.16,0,y+.02,.15+h+.06,"tan",.012); box(w-.12,d-.08,.035,0,y+.02,.15+h+.21,"limestone",.008)
    [box(1.16-.04*k,.20-.045*k,.035,0,f-.10+.022*k-.02,.075+.034*k,"limestone",.006) for k in range(4)]; box(1.10,.03,h-.08,0,f-.004,.18,"ashlar2",.006)
    for k in range(7): x=-.45+.15*k; box(.080,.03,.24,x,f-.014,.24,"warm" if k%3 else "glass",.005); box(.080,.03,.17,x,f-.014,.58,"glass" if k%3==1 else "warm",.005)
    for k in range(8): x=-.525+.15*k; cyl(.036,h-.10,x,f-.105,.205,"white",.006,r2=.031); box(.086,.086,.026,x,f-.105,.190,"white",.005); box(.086,.086,.028,x,f-.105,.15+h-.055,"white",.005)
    box(1.24,.21,.10,0,f-.085,.15+h-.02,"limestone",.012); [box(.10,.03,.20,q,f-.014,z,"glass" if z>.4 else "warm",.006) for q in(-.67,.67) for z in(.27,.60)]; [box(.03,.10,.20,w/2+.008,y+q,z,"warm" if (z>.4)==(q>0) else "glass",.006) for q in(-.17,.03,.20) for z in(.27,.60)]
    elm(-.64,-.10,.62); elm(.66,-.64,.74); elm(-.62,-.70,.66); lamppost(.30,-.72,.08); lamppost(-.28,-.10,.08)
def carillon(x, y, z, s=1, base="ashlar"):
    "A slim limestone tower with its bells behind tall openings at the top."
    w=.46*s; h=1.62*s; box(w+.10*s,w+.10*s,.12*s,x,y,z,"limestone",.012*s); box(w,w,h,x,y,z+.08*s,base,.014*s); r=w/2
    for a in(-1,1):
        for b in(-1,1): box(.105*s,.105*s,h+.05*s,x+a*(r-.030*s),y+b*(r-.030*s),z+.08*s,"limestone",.010*s)
    for k in range(5):
        for q in(-.075,.075): box(.055*s,.02,.17*s,x+q*s,y-r-.004,z+(.22+.27*k)*s,"warm" if (k+(q>0))%3==0 else "glass",.003); box(.02,.055*s,.17*s,x+r+.004,y+q*s,z+(.22+.27*k)*s,"warm" if (k+(q>0))%3==1 else "glass",.003)
    t=z+.08*s+h; box(w+.10*s,w+.10*s,.05*s,x,y,t,"limestone",.010*s); clockface(x,y-r-.018*s,t-.16*s,.115*s,rim="limestone",hands="ofdark",much=1.1); clockface(x+r+.018*s,y,t-.16*s,.115*s,True,rim="limestone",hands="ofdark",much=1.1)
    box(w-.10*s,w-.10*s,.46*s,x,y,t+.04*s,"warm",.006*s)
    for a in(-1,0,1):
        for b in(-1,0,1):
            if a or b: box(.070*s,.070*s,.48*s,x+a*(r-.035*s),y+b*(r-.035*s),t+.04*s,"limestone",.008*s)
    for q in(-.10,.10): turned(16,.055*s,.030*s,.09*s,x+q*s,y-r+.030*s,t+.26*s,"copper",0,.006*s); turned(16,.055*s,.030*s,.09*s,x+r-.030*s,y+q*s,t+.26*s,"copper",0,.006*s)
    box(w+.06*s,w+.06*s,.07*s,x,y,t+.50*s,"limestone",.012*s); box(w-.12*s,w-.12*s,.09*s,x,y,t+.56*s,"ashlar2",.010*s); turned(4,.24*s,.10*s,.14*s,x,y,t+.64*s,"copper",math.pi/4,.008*s)
    return t+.78*s
def a2_tower():
    "The bell tower. It plays at noon."
    box(1.44,1.44,.08,c="slab",b=.03); [box(.56,.56,.03,a*.38,b*.38,.070,"grass",.012) for a in(-1,1) for b in(-1,1)]
    cyl(.46,.03,0,0,.080,"pathq",.006); carillon(0,.04,.09,.98); elm(-.54,-.46,.60); elm(.56,.50,.66); lamppost(.30,-.60,.08); lamppost(-.30,-.60,.08)
def a2_bowl():
    "The big football ground, sunk into the earth, row after row in blue and gold."
    gridiron()
def a2_cart(): coffeecart()
def skyline_annarbor():
    "Brick halls among a lot of trees, the bell tower over them, the pale law quad, and the big bowl at the edge of town with its lights on."
    shoreline(seed=6); hill(-1.02,.36,.98,.26,.78,"farhill2"); hill(1.80,.36,1.35,.28,.74,"farhill"); hill(.35,.40,1.0,.24,.50,"farhill2"); hill(2.95,.26,.58,.22,.52,"farhill2")
    x,y=far(-2.66,.0); put(arena,x,y,Z,1,math.radians(30))
    college(-1.62,.05,.80,.34,.46,"cbrick","cslate",cols=7,rows=2,seed=2,gables=(-.24,.24),stacks=(0,)); college(-.80,.10,.62,.36,.62,"farstone","cslate",.30,cols=5,rows=3,seed=5,gables=(-.16,.16))
    x,y=far(-.16,-.02); carillon(x,y,Z,1.02,"farstone")
    college(.56,.10,.72,.32,.42,"cbrick2","cslate",cols=6,rows=2,seed=9,top="cverd"); x,y=block(1.18,.12,.34,.34,.98,"cbrick",3,3,6,top="far0",seed=4)
    college(1.74,.04,.70,.36,.50,"farstone","cslate",.24,cols=6,rows=2,seed=12,gables=(0,)); x,y=block(2.42,.08,.40,.36,.78,"farteal",5,4,5,top="far0",seed=2); x,y=block(2.84,.02,.34,.32,.56,"far1",4,4,4,top="far0",seed=7); college(3.24,.0,.40,.30,.36,"cbrick2","cslate",.20,cols=4,rows=2,seed=15,stacks=(.12,))
    college(-1.16,-.21,.36,.24,.28,"cbrick2","cslate",.15,cols=3,rows=1,seed=17); college(1.40,-.22,.34,.24,.28,"cbrick","cverd",.15,cols=3,rows=1,seed=19)
    for s,t,r,c in((-3.36,.02,.115,"cleaf"),(-3.22,-.16,.09,"cleaf2"),(-2.02,-.18,.13,"cleaf"),(-1.86,-.30,.085,"cleaf2"),(-.62,-.26,.12,"cleaf"),(-.46,-.34,.08,"cleaf2"),(.20,-.26,.13,"cleaf"),(.38,-.36,.085,"cleaf2"),(.96,-.26,.11,"cleaf"),(1.06,-.34,.07,"cleaf2"),(2.06,-.26,.125,"cleaf"),(2.26,-.32,.08,"cleaf2"),(2.62,-.28,.11,"cleaf"),(3.52,-.06,.11,"cleaf"),(-1.42,.36,.12,"cleaf2"),(1.44,.34,.13,"cleaf"),(.10,.34,.14,"cleaf2")): treetop(s,t,r,c)
    bushes([(-2.9,-.40,.055),(-2.36,-.40,.06),(-.22,-.40,.05),(.60,-.40,.05),(1.66,-.42,.05),(3.00,-.30,.06)])
MG=dict(team="navy",teamd="navy",cream="maize",cseat="nightblue",cart="navy",cartd="nightblue")
CAMPUS={"skyline-campus":skyline_annarbor,"quad":quad,"gridiron":gridiron,"coffeecart":coffeecart,"a2-cart":a2_cart,"a2-cube":a2_cube,"a2-marquee":a2_marquee,"a2-law":a2_law,"a2-hall":a2_hall,"a2-tower":a2_tower,"a2-bowl":a2_bowl}
for _k,_f in CAMPUS.items(): PIECES[_k]=here(_f,dye=MG if _k.startswith(("a2-","skyline")) else {},haze=.24 if _k.startswith("skyline") else 0)
SPAN.update({"skyline-campus":7.8,"quad":3.6,"gridiron":3.6,"coffeecart":3.1,"a2-cart":3.1,"a2-cube":3.1,"a2-marquee":3.6,"a2-law":3.6,"a2-hall":3.6,"a2-tower":4.6,"a2-bowl":3.6})
