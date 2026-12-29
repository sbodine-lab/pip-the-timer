"""Twelve more kinds of work, their grand ones and their other colors.
make-icons.py loads this right after buildings-more.py, in a room of its own, so no name in here can get in the way of another file.
What it makes goes into the same dictionaries (MORE, GRAND, DYES), and from there into the icons and the town.
Everything stays on its own plot: about one unit to each side of the middle."""
C.update(maize=(1,.80,.40), lagoon=(.27,.60,.63), dusk=(.33,.39,.60), raspberry=(.74,.30,.47), amethyst=(.54,.43,.83), rust=(.80,.38,.30), barnred=(.82,.24,.24), olive=(.62,.73,.50), jade=(.33,.56,.47),
    terra=(.87,.50,.34), sakura=(1,.72,.77), shingle=(.50,.45,.50), tarmac=(.69,.70,.76), cobble=(.74,.73,.74), wteal=(.83,.93,.92), custard=(1,.90,.62), sunset=(.97,.62,.45), lavender=(.80,.76,.93), cobalt=(.34,.47,.78), clay=(.93,.72,.58))

# ---- shapes only these need
def lit(n, glow):
    "A color that shines by itself at night, in its own color. No snow stays on it."
    f=box.__globals__.get("FAIRY")
    if f is not None: f[n]=glow
    return n
def aim(o, d):
    "Turns something that was made standing up, so that its top points along d."
    o.rotation_mode="QUATERNION"; o.rotation_quaternion=Vector(d).to_track_quat("Z","Y"); return o
def swoop(w, d, h, x, y, z, c, lift=.10, top=.10, thick=.05, k=2.1, rows=14, side=12):
    "A roof that swings up at its corners, like the ones on a tea house."
    m=bpy.data.meshes.new("s"); v=[]; f=[]; n=side*4
    def loop(sx,sy,up,zz):
        for i in range(n):
            e,t=divmod(i,side); t=2*t/side-1; px,py=((t,-1),(1,t),(-t,1),(-1,-t))[e]; v.append((px*sx,py*sy,zz+up*abs(t)**3))
    loop(w/2*.80,d/2*.80,0,.0); loop(w/2,d/2,lift,-.0)
    for r in range(rows+1): t=r/rows; loop(w/2*(1-t)+top/2*t,d/2*(1-t)+top/2*t,lift*(1-t)**3,thick+(h-thick)*t**(k*.75)*(.55+.45*t))
    L=rows+3
    for r in range(L-1): f+=[(r*n+i,r*n+(i+1)%n,(r+1)*n+(i+1)%n,(r+1)*n+i) for i in range(n)]
    f+=[tuple(range(n)),tuple(range((L-1)*n,L*n))]; m.from_pydata(v,[],f); q=bmesh.new(); q.from_mesh(m); bmesh.ops.recalc_face_normals(q,faces=q.faces); q.to_mesh(m); q.free()
    o=bpy.data.objects.new("s",m); bpy.context.collection.objects.link(o); o.location=(x,y,z); return finish(o,c,.012)
def slats(w, h, x, y, z, n=6, d=.10, a="coal", b="snow"):
    "A dark stick with slanted white stripes."
    s=w/n; out=[box(w,d,h,x,y,z,a,.02)]
    for i in range(n): p=-w/2+s*(i+.12); out.append(prism([(p,.012),(p+s*.46,.012),(p+s*.46+h*.42,h-.012),(p+h*.42,h-.012)],d+.02,x,y,z,b,.006))
    return out

# ---- twelve more kinds of work
def envelope(w, h, x, y, z, d=.14):
    "A letter, closed with a heart that is lit at night."
    box(w,d,h,x,y,z,"snow",.045); a,b=w/2-.03,h-.03
    [prism([(q*a,.06),(q*.05,h*.46),(q*a,b)],.03,x,y-d/2,z,"wblue",.012) for q in(-1,1)]
    prism([(-a,b),(-.05,h*.36),(.05,h*.36),(a,b)],.06,x,y-d/2-.01,z,"haze",.018); prism(heartline(h*.15),.07,x,y-d/2-.045,z+h*.30,lit("beat",(1,.22,.30)),.02)
def pillarbox(x, y, s=1, c="coral", z=.09):
    cyl(.19*s,.07*s,x,y,z,"coal",.015); cyl(.165*s,.46*s,x,y,z+.06*s,c,.015); cyl(.20*s,.06*s,x,y,z+.50*s,c,.02); dome(.18*s,x,y,z+.55*s,c,.62); box(.19*s,.04,.045*s,x,y-.155*s,z+.39*s,"coal",.012); box(.15*s,.03,.13*s,x,y-.155*s,z+.20*s,"snow",.012)
def parcel(x, y, s, turn=0, z=.09):
    put(lambda: (box(s,s*.8,s*.62,c="bark",b=.025),box(s*1.02,s*.17,s*.63,c="snow",b=.008)),x,y,z,1,turn)
def post():
    "A big letter on the roof and a red pillar box at the curb."
    box(1.74,1.42,.1,c="stone",b=.03); box(1.38,.98,.66,-.05,.14,.09,"maize",.06); box(1.50,1.10,.1,-.05,.14,.73,"white",.035)
    box(.27,.06,.50,-.46,-.35,.09,"wood",.03); window(.10,-.35,.26,.52,.32); window(.64,.14,.26,.48,.32,side=True)
    for s in(-1,1): box(.12,.16,.10,-.05+s*.34,.10,.82,"white",.02)
    envelope(1.16,.80,-.05,.10,.90); pillarbox(.60,-.55); parcel(-.10,-.55,.24,.3)
def shaft(x, y, w, z, h, cols, rows, c="lagoon", ww=.105, cap="gold", gap=.80):
    "One step of the tower: long lines of windows between ribs, and a golden edge."
    box(w,w,h,x,y,z,c,.05); dz=(h-.10)/rows
    for i in range(cols):
        q=gap*w*((i+.5)/cols-.5)
        for r in range(rows): window(x+q,y-w/2,z+.07+dz*r,ww,dz*.80); window(x+w/2,y+q,z+.07+dz*r,ww,dz*.80,side=True)
    for i in range(cols+1):
        q=gap*w*(i/cols-.5); box(.045,.06,h,x+q,y-w/2,z,c,.012); box(.06,.045,h,x+w/2,y+q,z,c,.012)
    box(w+.09,w+.09,.06,x,y,z+h-.02,cap,.02)
def spire(x, y, z, s=1):
    cyl(.15*s,.10*s,x,y,z,"wteal",.02); cyl(.12*s,.42*s,x,y,z+.09*s,"gold",.01,r2=.018*s); ball(.036*s,x,y,z+.53*s,"gold")
def skyscraper():
    "Slim and tall, a little narrower at every step, with a golden tip."
    box(1.24,1.24,.1,c="stone",b=.03); box(1.08,1.08,.08,z=.09,c="white",b=.03)
    shaft(0,0,.90,.16,.40,3,1,ww=.13,cap="white"); shaft(0,0,.66,.54,.98,3,5,ww=.095,cap="white"); shaft(0,0,.47,1.50,.36,2,2,cap="white"); shaft(0,0,.30,1.84,.20,1,1,ww=.13); spire(0,0,2.06,.68)
    box(.32,.08,.33,0,-.455,.16,"gold",.03); box(.22,.05,.26,0,-.49,.16,"navy",.02)
def bars(x, y, z, hs, w=.19, gap=.25, d=.26, cs=("sage","honey")):
    for i,h in enumerate(hs): box(w,d,h,x+(i-(len(hs)-1)/2)*gap,y,z,cs[i%len(cs)],.035)
def rising(pts, y, r=.032, c="coral"):
    "A line that climbs, with an arrow at its end."
    for p,q in zip(pts,pts[1:]): rod((p[0],y,p[1]),(q[0],y,q[1]),r,c)
    for p in pts[:-1]: ball(r*1.75,p[0],y,p[1],c)
    (a,b),(e,f)=pts[-2:]; l=math.hypot(e-a,f-b); u=((e-a)/l,(f-b)/l); t=r*5.2; prism([(e+u[0]*t,f+u[1]*t),(e-u[1]*t*.72,f+u[0]*t*.72),(e+u[1]*t*.72,f-u[0]*t*.72)],r*2.4,0,y,0,c,.012)
def exchange():
    "A trading hall with a chart on its roof that only goes up."
    box(1.80,1.42,.1,c="stone",b=.03); box(1.54,1.02,.62,y=.12,z=.09,c="dusk",b=.05); box(1.64,1.12,.1,y=.12,z=.69,c="white",b=.035)
    for x in(-.54,-.27,.27,.54): window(x,-.39,.20,.19,.32)
    box(.27,.06,.42,0,-.39,.09,"glass",.02); window(.77,.12,.22,.60,.32,side=True)
    for i in range(9): ball(.022,-.64+.16*i,-.395,.61,"honey")
    box(1.40,.42,.07,y=.12,z=.78,c="white",b=.025); bars(0,.12,.84,(.24,.40,.34,.62,.88)); rising([(-.56,1.24),(-.24,1.46),(.02,1.40),(.36,1.98)],.10)
def rocketship(x, y, z, s=1):
    "White, with a coral nose and coral fins."
    def f():
        prof=[(.17,.0),(.215,.10),(.250,.26),(.262,.42),(.258,.58),(.238,.76),(.215,.88)]; tip=[(.215,.88),(.180,1.02),(.130,1.16),(.070,1.28),(.022,1.34),(0,1.35)]
        cyl(.11,.12,0,0,-.10,"coal",.02,r2=.15); bowl([(0,.0)]+prof+[(0,.88)],c="snow"); bowl(tip,c="coral"); ring(.217,.022,0,0,.885,"coral",axis="z"); ring(.248,.018,0,0,.24,"coral",axis="z")
        a=math.radians(12); o=cyl(.095,.06,.245*math.sin(a),-.245*math.cos(a),.60,"glass",.012,axis="y"); o.rotation_euler[2]=a; o=ring(.098,.026,.25*math.sin(a),-.25*math.cos(a),.60,"honey"); o.rotation_euler[2]=a
        for k in range(4):
            t=math.radians(-60+90*k); put(lambda: prism([(.17,.34),(.17,.06),(.36,-.14),(.43,-.12),(.42,.06),(.33,.24)],.065,c="coral",b=.022),0,0,0,1,t)
    put(f,x,y,z,s)
def gantry(x, y, z, w, h, n, c="cobalt", r=.026):
    "Four posts and crossed bars."
    a=w/2; P=[(x-a,y-a),(x+a,y-a),(x+a,y+a),(x-a,y+a)]; dz=h/n
    for p in P: rod((*p,z),(*p,z+h),r*1.35,c)
    for k in range(n+1):
        for p,q in zip(P,P[1:]+P[:1]): rod((*p,z+dz*k),(*q,z+dz*k),r,c)
    for k in range(n):
        for i,(p,q) in enumerate(zip(P,P[1:]+P[:1])): p,q=(p,q) if (k+i)%2 else (q,p); rod((*p,z+dz*k),(*q,z+dz*(k+1)),r*.8,c)
    box(w+.14,w+.14,.07,x,y,z+h,"white",.02)
def launchpad():
    "A little rocket on its pad, with its tower beside it."
    cyl(.95,.10,c="stone",b=.035); cyl(.50,.10,.16,-.06,.09,"white",.03); ring(.43,.022,.16,-.06,.19,"honey",axis="z")
    rocketship(.16,-.06,.36,1.32); gantry(-.50,.22,.09,.30,1.62,5); ball(.055,-.50,.22,1.84,lit("beat",(1,.22,.30)))
    for zz in(.90,1.46): box(.46,.10,.055,-.18,.10,zz,"white",.018)
    box(.36,.30,.22,-.52,-.50,.09,"white",.04); box(.42,.36,.05,-.52,-.50,.30,"cobalt",.02); window(-.52,-.65,.15,.22,.10); window(-.34,-.50,.15,.16,.10,side=True)
def amphora(x, y, z, s=1, c="terra"):
    "A very old vase with two handles."
    prof=[(0,0),(.13,0),(.15,.02),(.13,.06),(.10,.10),(.16,.20),(.25,.34),(.285,.46),(.27,.57),(.20,.66),(.12,.72),(.095,.79),(.10,.86),(.15,.91),(.155,.94),(.12,.945),(.08,.90),(0,.88)]
    def f():
        bowl(prof,c=c); bowl([(.262,.36),(.292,.44),(.293,.47),(.272,.56),(.262,.56)],c="ink"); 
        for k in range(12): a=TAU*k/12; ball(.026,.287*math.cos(a),.287*math.sin(a),.465,"cream",(1,1,1.5))
        for t in(.222,.655): ring({.222:.176,.655:.203}[t],.012,0,0,t,"ink",axis="z")
        for q in(-1,1): tube([(q*.10,0,.83),(q*.26,0,.86),(q*.33,0,.70),(q*.22,0,.61)],.030,c)
    put(f,x,y,z,s,math.radians(24))
def rotunda(x, y, z, r, n, h=.235, grow=.085, gap=.07):
    "Rings that get wider as they go up, with light between them."
    for i in range(n):
        q=r+grow*i; cyl(q-.028,gap+.06,x,y,z+i*(h+gap)-.02,"glass",.0); cyl(q-.02,h,x,y,z+gap+i*(h+gap),"white",.03,r2=q+.02,n=96)
    return z+n*(h+gap)
def banner(x, y, h, c="coral", z=.09, w=.2):
    cyl(.02,h,x-w/2-.03,y,z,"white",.005); ball(.032,x-w/2-.03,y,z+h,"honey"); prism([(-w/2,.16),(0,.24),(w/2,.16),(w/2,h-.05),(-w/2,h-.05)],.035,x,y,z,c,.012); rod((x-w/2-.03,y,z+h-.06),(x+w/2,y,z+h-.06),.014,"white")
def museum():
    "White rings around a round hall, and a very old vase on top."
    box(1.84,1.44,.1,c="stone",b=.03); box(.86,.80,.46,.46,.22,.09,"white",.05); box(.92,.86,.07,.46,.22,.54,"clay",.025); window(.89,.22,.19,.52,.24,side=True)
    t=rotunda(-.22,.08,.09,.52,3); cyl(.56,.05,-.22,.08,t-.02,"clay",.02); box(.26,.12,.40,-.22,-.44,.09,"white",.03); box(.18,.05,.32,-.22,-.50,.09,"glass",.02)
    cyl(.20,.08,-.22,.08,t+.02,"white",.02); amphora(-.22,.08,t+.09,1.02); banner(.44,-.54,.92); banner(.78,-.54,.92,"cobalt")
def clapper(x, y, z, s=1, turn=0, tilt=20):
    "The board that claps at the start of a scene."
    def f():
        box(1.0,.11,.50,0,0,0,"coal",.04); box(.86,.03,.035,0,-.055,.32,"snow",.008); box(.03,.03,.28,-.12,-.055,.045,"snow",.008); box(.03,.03,.28,.18,-.055,.045,"snow",.008); slats(1.0,.14,0,0,.50)
        e=put(lambda: slats(1.0,.14,.5,0,0),-.5,0,.655); e.rotation_euler[1]=-math.radians(tilt); cyl(.05,.16,-.45,0,.65,"honey",.012,axis="y")
    put(f,x,y,z,s,turn)
def marquee(w, d, h, x, y, z, n=9):
    "The bright box over the doors, with a row of bulbs along its edges."
    box(w,d,h,x,y,z,"raspberry",.03); box(w-.10,.03,h-.10,x,y-d/2,z+.05,"warm",.012); box(.03,d-.10,h-.10,x+w/2,y,z+.05,"warm",.012)
    for zz in(z+.012,z+h-.012):
        for i in range(n): ball(.026,x-w/2+.03+(w-.06)*i/(n-1),y-d/2-.012,zz,"honey")
        for i in range(1,4): ball(.026,x+w/2+.012,y-d/2+(d-.04)*i/3.4,zz,"honey")
def cinema():
    "Bright lights over the doors and a clapperboard on the roof."
    box(1.78,1.50,.1,c="stone",b=.03); box(1.36,1.00,.92,y=.20,z=.09,c="raspberry",b=.05); box(1.46,1.10,.1,y=.20,z=.99,c="white",b=.035)
    prism([(-.60,0),(.60,0),(.60,.94),(.44,.94),(.44,1.03),(.27,1.03),(.27,1.12),(-.27,1.12),(-.27,1.03),(-.44,1.03),(-.44,.94),(-.60,.94)],.10,0,-.32,.09,"sakura",.025)
    marquee(1.14,.38,.24,0,-.50,.56)
    for x in(-.17,.17): box(.28,.05,.42,x,-.375,.09,"glass",.02)
    for x in(-.46,.46): box(.18,.04,.30,x,-.375,.18,"warm",.02)
    window(.68,.24,.30,.50,.34,side=True); clapper(-.02,.20,1.07,1.06)
def plane(x, y, z, s=1, turn=0, c="coral"):
    "Small, round and cheerful. It points to its own left."
    def f():
        ball(.15,0,0,0,"snow",(3.6,1,1.02)); ball(.146,-.30,0,.012,"snow",(1.55,.98,1)); 
        for q in(-1,1):
            m=[(-.12,0),(.13,0),(.27,.60),(.13,.60)]; o=prism([(a,q*b) for a,b in m],.045,0,0,-.035,c,.018); o.rotation_euler[0]=-RIGHT; o.scale=(1,1,-1) if False else (1,1,1)
            o=prism([(a,q*b) for a,b in[(.34,0),(.48,0),(.56,.24),(.46,.24)]],.035,0,0,.05,c,.014); o.rotation_euler[0]=-RIGHT
            cyl(.055,.17,.0,q*.30,-.085,"snow",.02,axis="x")
        prism([(.30,.08),(.50,.05),(.60,.36),(.47,.36)],.045,0,0,0,c,.018)
        for i in range(5): ball(.026,-.24+.11*i,-.140,.045,"glass",(1,.6,1.15))
        o=ball(.085,-.40,0,.065,"glass",(1.15,1.05,.72))
        for a,b in((-.30,0),(.08,-.12),(.08,.12)): cyl(.045,.045,a,b,-.175,"coal",.01,axis="y"); rod((a,b,-.17),(a,b,-.08),.014,"steel")
    put(f,x,y,z,s,turn)
def tower_cab(x, y, z, r=.36, c="cobalt"):
    "The glass room where they can see everything."
    cyl(r*.60,.12,x,y,z-.10,"white",.02,r2=r*.92); cyl(r*.86,.30,x,y,z+.02,"glass",.01,r2=r*1.10,n=8).rotation_euler[2]=TAU/16
    for k in range(8): a=TAU*(k+.5)/8; rod((x+r*.88*math.cos(a),y+r*.88*math.sin(a),z+.02),(x+r*1.11*math.cos(a),y+r*1.11*math.sin(a),z+.32),.020,"white")
    cyl(r*.95,.045,x,y,z+.0,"white",.015); cyl(r*1.26,.09,x,y,z+.31,c,.03); cyl(r*.5,.08,x,y,z+.39,"white",.02); cyl(.014,.26,x+.05,y,z+.46,"white",.003); ball(.045,x+.05,y,z+.73,lit("beat",(1,.22,.30)))
def airport():
    "A tower with a glass room on top, and a little plane that is about to go."
    box(1.90,1.66,.08,c="tarmac",b=.03)
    for i in range(4): box(.24,.05,.012,-.66+.44*i,-.74,.078,"snow",.004)
    box(1.30,.56,.38,-.05,.46,.07,"white",.05); box(1.38,.64,.07,-.05,.46,.44,"cobalt",.025); window(.10,.18,.17,.74,.18); window(.60,.46,.17,.32,.18,side=True)
    cyl(.215,1.32,-.44,.30,.07,"white",.02,r2=.165); 
    for zz in(.72,1.0): cyl(.05,.05,-.44+.06,.30-.185,zz,"glass",.01,axis="y")
    tower_cab(-.44,.30,1.42); plane(.24,-.34,.31,1.16,math.radians(16))
def blossomtree(x, y, s=1, c="sakura"):
    tube([(x,y,0),(x+.02*s,y,.22*s),(x-.05*s,y,.42*s),(x+.02*s,y,.60*s)],.045*s,"bark"); rod((x-.03*s,y,.36*s),(x+.16*s,y-.02*s,.56*s),.026*s,"bark")
    for a,b,h,r in((-.12,.02,.70,.19),(.10,.05,.80,.20),(.20,-.05,.62,.14),(-.02,-.10,.62,.14)): ball(r*s,x+a*s,y+b*s,h*s,c)
def stonelamp(x, y, s=1, z=.09): cyl(.08*s,.05*s,x,y,z,"cobble",.012); cyl(.035*s,.16*s,x,y,z+.04*s,"cobble",.008); box(.13*s,.13*s,.11*s,x,y,z+.19*s,"warm",.015); swoop(.27*s,.27*s,.12*s,x,y,z+.29*s,"cobble",.02*s,.04*s,.03*s); ball(.024*s,x,y,z+.425*s,"cobble")
def roundwindow(x, y, z, r, frame="wood"): cyl(r,.05,x,y,z,"glass",.01,axis="y"); ring(r,.032,x,y-.02,z,frame); rod((x,y-.035,z-r),(x,y-.035,z+r),.013,frame); rod((x-r,y-.035,z),(x+r,y-.035,z),.013,frame)
def teahouse():
    "Two curved roofs, a round window and a small tree. Nothing hurries here."
    box(1.72,1.50,.09,c="stone",b=.035); box(1.16,1.02,.10,.10,.10,.08,"wood",.025); box(.88,.76,.52,.10,.12,.17,"cream",.03)
    for sx in(-1,1):
        for sy in(-1,1): box(.07,.07,.54,.10+sx*.46,.12+sy*.40,.17,"wood",.015)
    roundwindow(.27,-.265,.44,.155); box(.24,.05,.42,-.13,-.27,.17,"wood",.02); box(.16,.04,.30,-.13,-.29,.23,"warm",.01); window(.545,.12,.32,.34,.26,side=True)
    swoop(1.44,1.30,.34,.10,.12,.66,"jade",.13,.50); box(.50,.44,.30,.10,.12,.90,"cream",.025); 
    for x in(-.02,.22): window(x,-.105,.98,.14,.15)
    window(.355,.12,.98,.22,.15,side=True); swoop(1.02,.94,.50,.10,.12,1.18,"jade",.12,.07); cyl(.05,.07,.10,.12,1.66,"gold",.012); ball(.06,.10,.12,1.77,"gold"); ball(.03,.10,.12,1.85,"gold")
    blossomtree(-.66,-.30,1.12); stonelamp(.66,-.56,1.0); ball(.10,-.20,-.62,.12,"cobble",(1.3,1,.7)); ball(.065,-.02,-.66,.11,"cobble",(1.2,1,.75))
def joystick(x, y, z, s=1, lean=(.18,-.10)):
    cyl(.27*s,.07*s,x,y,z,"coal",.025); dome(.17*s,x,y,z+.06*s,"coal",.6); t=(x+lean[0]*s,y+lean[1]*s,z+.72*s); rod((x,y,z+.08*s),t,.050*s,"steel"); ball(.215*s,*t,lit("beat",(1,.22,.30)))
def arcade():
    "The whole roof is one big controller."
    box(1.80,1.50,.1,c="stone",b=.03); box(1.50,1.12,.66,y=.08,z=.09,c="amethyst",b=.06); box(1.62,1.24,.13,y=.08,z=.73,c="custard",b=.05)
    joystick(-.34,.14,.85,1.16)
    for x,y,c,g in((.22,-.20,"honey",0),(.52,.02,"mint",0),(.22,.18,"sky",0),(.52,.40,"sakura",0)): cyl(.135,.035,x,y,.85,"white",.012); cyl(.105,.09,x,y,.86,c,.03)
    box(.50,.06,.46,0,-.485,.09,"coal",.03); box(.19,.04,.38,-.11,-.515,.11,"glass",.015); box(.19,.04,.38,.11,-.515,.11,"glass",.015)
    for s in(-1,1): cyl(.145,.05,s*.50,-.485,.40,"glass",.012,axis="y"); ring(.148,.030,s*.50,-.505,.40,"sakura")
    window(.75,.08,.24,.56,.32,side=True)
def bell(x, y, z, s=1): bowl([(0,.24),(.05,.235),(.085,.20),(.10,.12),(.125,.04),(.155,.0),(.13,-.005),(0,.02)],x,y,z,"honey",s,s).scale=(1,1,s); ball(.035*s,x,y,z-.01*s,"coal"); cyl(.03*s,.06*s,x,y,z+.22*s,"coal",.008)
def engine(x, y, z=.09, s=1):
    "The front of a fire engine, looking out of its door."
    def f():
        box(.42,.56,.34,0,.02,.07,"coral",.06); box(.36,.44,.16,0,.05,.38,"coral",.05); box(.33,.05,.15,0,-.235,.27,"glass",.025); box(.05,.24,.14,.205,-.05,.28,"glass",.02); box(.45,.06,.08,0,-.27,.07,"steel",.02)
        for q in(-1,1): ball(.042,q*.14,-.262,.195,"warm",(1,.6,1))
        for q in(-1,1): cyl(.095,.07,q*.195,-.08,.095,"coal",.02,axis="x")
        box(.20,.09,.06,0,-.06,.53,lit("beat",(1,.22,.30)),.02)
    put(f,x,y,z,s)
def firehouse():
    "Red brick, a wide door with the engine ready, and a tower with a bell."
    box(1.80,1.50,.1,c="stone",b=.03); box(1.06,1.02,.98,.28,.14,.09,"rust",.045); box(1.16,1.12,.1,.28,.14,1.05,"white",.035); box(.74,.70,.05,.28,.14,1.13,"white",.02)
    box(.70,.07,.66,.28,-.37,.09,"white",.03); box(.56,.05,.56,.28,-.395,.09,"coal",.02); engine(.28,-.46)
    for x in(.02,.28,.54): window(x,-.37,.82,.16,.16)
    window(.81,.14,.28,.46,.34,side=True)
    x,y=-.52,.18; box(.48,.48,1.36,x,y,.09,"rust",.04); box(.58,.58,.08,x,y,1.42,"white",.025); window(x,y-.24,.30,.17,.24); window(x,y-.24,.82,.17,.24)
    for sx in(-1,1):
        for sy in(-1,1): box(.075,.075,.40,x+sx*.20,y+sy*.20,1.49,"white",.015)
    bell(x,y,1.54,1.05); o=cyl(.42,.32,x,y,1.88,"dusk",.02,r2=.03,n=4); o.rotation_euler[2]=math.pi/4; ball(.045,x,y,2.22,"honey")
def gambrel(w, h, eave, knee=.70, up=.62): a=w/2; return [(a,eave),(a*knee,eave+(h-eave)*up),(0,h),(-a*knee,eave+(h-eave)*up),(-a,eave)]
def cross(w, h, x, y, z, c="white", r=.028, panel="barnred"):
    "A barn door: a frame with a cross in it."
    box(w,.05,h,x,y,z,panel,.012); q=y-.03; a=w/2-r; 
    for s in(-1,1): box(r*2,.05,h,x+s*a,q,z,c,.012)
    for zz in(z,z+h-r*2): box(w,.05,r*2,x,q,zz,c,.012)
    t=math.atan2(h-r*2,w-r*2); l=math.hypot(h-r*2,w-r*2)
    for s in(-1,1): o=box(l-.02,.035,r*1.7,x,q,z+h/2-r*.85,c,.010); o.rotation_euler[1]=s*t
def barnbody(w, d, h, eave, x, y, z=.06, wall="barnred", roof="shingle"):
    prism([(-w/2,0),(w/2,0)]+gambrel(w,h,eave),d,x,y,z,wall,.03); out=gambrel(w+.18,h+.10,eave-.05); inn=gambrel(w-.01,h-.005,eave-.05)
    prism(out+inn[::-1],d+.18,x,y,z,roof,.022); prism([(p*1.004,q+.004) for p,q in out]+[(p*.985,q-.03) for p,q in inn[::-1]],.05,x,y-d/2-.085,z,"white",.012)
def silo(x, y, h, r=.25, c="steel", top="coral"):
    cyl(r,h,x,y,.05,c,.02); dome(r*1.06,x,y,.05+h,top,.80); ball(.035,x,y,.06+h+r*.85,"white")
    for k in range(1,4): ring(r,.016,x,y,.05+h*k/4,"white",axis="z")
def bale(x, y, r=.17, l=.30, turn=0, z=.06):
    put(lambda: (cyl(r,l,0,0,r,"straw",.04,axis="y"),ring(r*.62,.014,0,-l/2,r,"amber"),ring(r*.28,.014,0,-l/2,r,"amber"),*[ring(r*1.0,.012,0,q*l*.25,r,"amber") for q in(-1,1)]),x,y,z,1,turn)
def barn():
    "A red barn with white crosses on its doors, a silo and some hay."
    box(1.84,1.60,.07,c="turf",b=.03); silo(-.62,.34,1.32); barnbody(1.10,1.22,1.42,.72,.16,.10)
    cross(.30,.58,.01,-.525,.07); cross(.30,.58,.31,-.525,.07); box(.30,.05,.30,.16,-.52,.90,"white",.02); box(.21,.05,.21,.16,-.545,.945,"glass",.015)
    for y in(-.18,.34): box(.05,.30,.28,.715,y,.27,"white",.015); box(.05,.21,.19,.735,y,.315,"glass",.012)
    bale(-.48,-.56,.20,.34,.25)
def megaphone(x, y, z, s=1, d=(.90,.12,.34), c="coral", waves=2):
    "Good news, loud."
    u=Vector(d).normalized(); side=u.cross(Vector((0,0,1))).normalized(); up=side.cross(u)
    for prof,k in(([(0,-.02),(.10,-.02),(.12,.0),(.12,.16),(0,.17)],"snow"),([(0,.14),(.105,.14),(.125,.26),(.18,.44),(.265,.60),(.36,.70),(.385,.73),(.365,.735),(.13,.47),(0,.44)],c),([(.345,.665),(.40,.715),(.415,.750),(.385,.765),(.335,.70)],"snow"),([(.350,.735),(.24,.625),(.13,.50),(0,.46)],"snow")):
        o=bowl(prof,x,y,z,c=k); aim(o,u); o.scale=(s,)*3
    at=lambda t,a=0,b=0: tuple(Vector((x,y,z))+(u*t+side*a+up*b)*s)
    ball(.075*s,*at(.60),"honey"); tube([at(.12,0,-.10),at(.10,0,-.30),at(.24,0,-.33),at(.27,0,-.16)],.032*s,"coal")
    for k in range(waves): r=.30+.17*k; q=1.02+.15*k; tube([at(q+r*.55*math.cos(a)-r*.3,r*math.sin(a)*.0,r*math.sin(a)) for a in[math.radians(-52+104*i/6) for i in range(7)]],.034*s,"honey")
def papers(x, y, z=.09, n=3, turn=.3):
    "The morning's papers, tied up."
    def f():
        for i in range(n): box(.36,.27,.075,.008*(i%2),0,.078*i,"cream" if i%2 else "snow",.02)
        t=.078*n; box(.05,.285,t+.012,0,0,0,"coral",.008); box(.12,.17,.008,-.10,0,t-.004,"haze",.003)
        for q in(-.07,0,.07): box(.10,.028,.008,.10,q,t-.004,"dusk",.003)
    put(f,x,y,z,1,turn)
def press():
    "A loud megaphone on the roof and the papers at the door."
    box(1.74,1.44,.1,c="stone",b=.03); box(1.40,1.02,.80,-.04,.14,.09,"olive",.05); box(1.52,1.14,.1,-.04,.14,.87,"white",.035)
    box(.27,.06,.50,-.48,-.38,.09,"wood",.03); storeys(.14,-.37,.80,.50,1,3,.24,ww=.19); window(.14,-.37,.20,.72,.20); storeys(.66,.14,.84,.50,1,3,.24,ww=.19,side=True); window(.66,.14,.20,.72,.20,side=True)
    cyl(.16,.07,-.20,.12,.96,"coal",.02); cyl(.05,.34,-.20,.12,1.0,"coal",.01); megaphone(-.60,.10,1.38,1.10); papers(-.06,-.60)
NEW=dict(post=post,skyscraper=skyscraper,exchange=exchange,launchpad=launchpad,museum=museum,cinema=cinema,airport=airport,teahouse=teahouse,arcade=arcade,firehouse=firehouse,barn=barn,press=press)
MORE.update(NEW); ALL.update(NEW)

# ---- the grand ones
def roller(w, h, x, y, z, n=5):
    box(w+.10,.06,h+.05,x,y,z,"white",.03)
    for k in range(n): box(w,.03,(h-.02)/n-.012,x,y-.035,z+.012+(h-.02)/n*k,"steel",.012)
def post_l():
    "Two floors, a hall where the parcels come in, and a bigger letter."
    box(1.90,1.62,.1,c="stone",b=.03); box(1.20,1.10,1.22,-.30,.18,.09,"maize",.06); box(1.32,1.22,.11,-.30,.18,1.29,"white",.035); box(1.26,1.16,.07,-.30,.18,.70,"white",.02)
    box(.66,.96,.72,.56,.16,.09,"maize",.05); box(.76,1.06,.1,.56,.16,.79,"white",.03); roller(.42,.46,.58,-.33,.09); window(.89,.16,.32,.52,.28,side=True); parcel(.42,.16,.30,.2,.88); parcel(.72,.10,.24,-.3,.88); parcel(.46,.15,.19,.7,1.065)
    box(.28,.06,.50,-.68,-.38,.09,"wood",.03); window(-.16,-.37,.26,.52,.32); awning(.66,-.16,-.37,.64,"cobalt",.26)
    for x in(-.68,-.30,.08): window(x,-.37,.87,.22,.28)
    window(.30,.22,.94,.46,.24,side=True)
    for q in(-1,1): box(.13,.18,.12,-.30+q*.36,.14,1.39,"white",.02)
    envelope(1.36,.94,-.30,.14,1.49,.16); pillarbox(-.08,-.66,.86); pillarbox(.24,-.66,.86,"cobalt"); parcel(-.52,-.62,.24,.3)
def studs(x, y, w, z, r=.045):
    for a in(-1,1):
        for b in(-1,1): cyl(r,.05,x+a*w/2,y+b*w/2,z,"white",.01); cyl(r*.9,.16,x+a*w/2,y+b*w/2,z+.045,"gold",.006,r2=.008)
def skyscraper_l():
    "Twice as high, with golden points at every step and a lower house at its foot."
    box(1.80,1.62,.1,c="stone",b=.03); box(1.62,1.44,.07,z=.09,c="white",b=.03); x,y=-.14,.10
    shaft(x,y,1.16,.15,.52,4,2,ww=.14,cap="white"); shaft(x,y,.88,.65,1.26,4,6,ww=.10,cap="white"); studs(x,y,1.02,.71); shaft(x,y,.66,1.89,.68,3,3,ww=.10,cap="white"); studs(x,y,.76,1.93); shaft(x,y,.46,2.55,.34,2,1,ww=.11,cap="white"); shaft(x,y,.30,2.87,.18,1,1,ww=.13); spire(x,y,3.08,.92)
    box(.42,.10,.44,x,y-.60,.15,"gold",.03); box(.30,.06,.35,x,y-.65,.15,"navy",.02); 
    box(.42,.80,.34,.62,.12,.15,"lagoon",.04); box(.48,.86,.06,.62,.12,.47,"white",.02); window(.83,.12,.23,.58,.17,side=True); ball(.11,.62,.32,.62,"leaf"); ball(.09,.62,.08,.60,"leaf"); ball(.11,.62,-.14,.62,"leaf")
    for q in(-.62,.62): tree(q,-.66,.62)
def wedge(R, r, a0, a1, d, x, y, z, c):
    n=max(3,int((a1-a0)/TAU*48)); A=[a0+(a1-a0)*k/n for k in range(n+1)]; return prism([(R*math.sin(a),R*math.cos(a)) for a in A]+[(r*math.sin(a),r*math.cos(a)) for a in A[::-1]],d,x,y,z,c,.02)
def exchange_l():
    "Two floors, a longer climb on the roof, a round chart and the bell that opens the day."
    box(1.92,1.66,.1,c="stone",b=.03); box(1.72,1.14,.62,0,.18,.09,"dusk",.05); box(1.82,1.24,.09,0,.18,.70,"white",.03); box(1.20,1.0,.58,-.24,.22,.78,"dusk",.05); box(1.32,1.12,.1,-.24,.22,1.35,"white",.035)
    for x in(-.68,-.44,.44,.68): window(x,-.39,.20,.17,.34)
    box(.30,.06,.46,-.13,-.39,.09,"glass",.02); box(.30,.06,.46,.18,-.39,.09,"glass",.02); box(.80,.32,.07,.02,-.50,.58,"white",.03); window(.86,.18,.22,.76,.32,side=True)
    for x in(-.68,-.46,-.24,-.02,.20): window(x,-.28,.90,.15,.30)
    window(.36,.22,.90,.62,.30,side=True)
    for i in range(11): ball(.022,-.80+.16*i,-.395,.635,"honey")
    box(1.16,.42,.06,-.24,.24,1.44,"white",.025); bars(-.24,.24,1.49,(.22,.38,.30,.56,.76,1.04),.155,.19,.24); rising([(-.72,1.86),(-.50,2.04),(-.32,1.98),(-.12,2.30),(.13,2.72)],.22)
    z=1.05; t=.62
    for a,b,c in((0,.46,"honey"),(.46,.74,"sage"),(.74,1,"rose")): wedge(.25,.12,TAU*a+.05,TAU*b-.05,.11,t,.10,z,c)
    cyl(.09,.05,t,.10,.77,"white",.015)
    for q in(-1,1): cyl(.02,.42,.62+q*.17,-.60,.09,"white",.005)
    rod((.43,-.60,.51),(.81,-.60,.51),.026,"white"); bell(.62,-.60,.22,1.05)
def booster(x, y, z, s):
    put(lambda: (bowl([(0,0),(.10,0),(.125,.12),(.13,.30),(.13,.62)],c="snow"),bowl([(.13,.62),(.115,.74),(.075,.85),(.02,.92),(0,.925)],c="coral"),ring(.128,.014,0,0,.16,"coral",axis="z"),cyl(.07,.09,0,0,-.07,"coal",.015,r2=.10)),x,y,z,s)
def launchpad_l():
    "A bigger rocket with two helpers, a taller tower, and a house that listens."
    cyl(.98,.10,c="stone",b=.035); x,y=.18,-.02; cyl(.62,.13,x,y,.09,"white",.03); ring(.55,.024,x,y,.22,"honey",axis="z")
    a=math.radians(28)
    for q in(-1,1): booster(x+q*.44*math.cos(a),y+q*.44*math.sin(a),.44,1.42)
    rocketship(x,y,.46,1.78); gantry(-.56,.26,.09,.34,2.30,6,"cobalt",.028); ball(.06,-.56,.26,2.53,lit("beat",(1,.22,.30)))
    for zz in(1.22,1.94): box(.56,.11,.06,-.22,.13,zz,"white",.018)
    box(.44,.36,.30,-.54,-.52,.09,"white",.04); box(.51,.43,.06,-.54,-.52,.38,"cobalt",.02); window(-.60,-.70,.19,.24,.12); window(-.32,-.52,.19,.18,.12,side=True); cyl(.02,.14,-.56,-.52,.43,"white",.005)
    o=bowl([(0,.0),(.07,.015),(.13,.055),(.17,.115),(.155,.115),(.115,.07),(.06,.03),(0,.02)],-.56,-.52,.57,"white"); o.rotation_euler=(math.radians(48),0,math.radians(-14)); ball(.03,-.58,-.61,.66,"honey")
def ammonite(x, y, z, s=1, c="straw", turn=0):
    "A shell from the sea of long ago, rolled up tight."
    def f():
        n=44
        for k in range(n): t=k/(n-1); a=math.radians(-70)-t*TAU*2.15; R=.42*math.exp(-1.75*t); r=.150*math.exp(-1.60*t); ball(r,R*math.cos(a),0,.52+R*math.sin(a),c if k%2 else "clay",(1,1.05,1))
        ball(.05,0,0,.52,c)
    put(f,x,y,z,s,turn)
def pyramid(w, h, x, y, z):
    v=[(-w/2,-w/2,0),(w/2,-w/2,0),(w/2,w/2,0),(-w/2,w/2,0),(0,0,h)]; m=bpy.data.meshes.new("y"); m.from_pydata(v,[],[(0,1,4),(1,2,4),(2,3,4),(3,0,4),(3,2,1,0)]); o=bpy.data.objects.new("y",m); bpy.context.collection.objects.link(o); o.location=(x,y,z); finish(o,"glass",.006)
    P=[Vector(p)+Vector((x,y,z)) for p in v]
    for i in range(4): rod(P[i],P[4],.012,"white"); rod(P[i],P[(i+1)%4],.012,"white")
    for i in range(4): rod(P[i].lerp(P[4],.5),P[(i+1)%4].lerp(P[4],.5),.009,"white"); rod((P[i]+P[(i+1)%4])/2,P[4],.009,"white")
def museum_l():
    "One more ring, a second floor with a shell from long ago, and a small glass pyramid."
    box(1.94,1.70,.1,c="stone",b=.03); box(.90,.98,1.0,.48,.28,.09,"white",.05); box(.98,1.06,.08,.48,.28,1.08,"clay",.025); window(.93,.28,.24,.68,.26,side=True); window(.93,.28,.68,.68,.26,side=True); window(.60,-.21,.68,.42,.26); window(.60,-.21,.24,.42,.26)
    x,y=-.34,.18; t=rotunda(x,y,.09,.50,4,.23); cyl(.62,.05,x,y,t-.02,"clay",.02); box(.30,.14,.46,x,y-.52,.09,"white",.03); box(.20,.05,.36,x,y-.60,.09,"glass",.02)
    cyl(.24,.09,x,y,t+.02,"white",.02); amphora(x,y,t+.10,1.20); box(.58,.24,.08,.58,.22,1.15,"white",.02); ammonite(.58,.22,1.16,.82,turn=math.radians(14))
    pyramid(.40,.32,-.70,-.60,.09)
    for k,c in enumerate(("coral","cobalt","honey")): banner(.26+.29*k,-.60,1.02,c if c!="honey" else "amber",w=.18)
def reel(r, x, y, z, turn=0, c="steel"):
    "A wheel of film."
    def f():
        for q in(-1,1):
            cyl(r,.035,0,q*.075,0,c,.012,axis="y")
        cyl(r*.86,.13,0,0,0,"coal",.01,axis="y")
        for k in range(5): a=TAU*k/5+.3; cyl(r*.215,.012,r*.56*math.sin(a),-.095,r*.56*math.cos(a),"coal",.004,axis="y")
        cyl(r*.15,.05,0,-.10,0,"honey",.01,axis="y")
    put(f,x,y,z,1,turn)
def popcorn(x, y, z, s=1):
    def f():
        n=12
        for k in range(n):
            a=TAU*k/n; b=TAU*(k+1)/n; m=bpy.data.meshes.new("w"); r0,r1,h=.15,.21,.36
            m.from_pydata([(0,0,0),(r0*math.cos(a),r0*math.sin(a),0),(r0*math.cos(b),r0*math.sin(b),0),(0,0,h),(r1*math.cos(a),r1*math.sin(a),h),(r1*math.cos(b),r1*math.sin(b),h)],[],[(1,2,5,4),(0,2,1),(3,4,5)]); o=bpy.data.objects.new("w",m); bpy.context.collection.objects.link(o); finish(o,"coral" if k%2 else "snow",0); o.modifiers.clear()
        for k in range(9): a=TAU*k/9; ball(.062,.145*math.cos(a),.145*math.sin(a),.385,"custard")
        for k in range(5): a=TAU*k/5+.4; ball(.065,.075*math.cos(a),.075*math.sin(a),.44,"custard")
        ball(.06,0,0,.50,"custard")
    put(f,x,y,z,s)
def cinema_l():
    "A higher front, a tall sign with lights, a reel of film beside the clapperboard, and popcorn."
    box(1.92,1.68,.1,c="stone",b=.03); box(1.56,1.12,1.26,.06,.24,.09,"raspberry",.05); box(1.66,1.22,.1,.06,.24,1.33,"white",.035)
    prism([(-.68,0),(.68,0),(.68,1.28),(.50,1.28),(.50,1.38),(.31,1.38),(.31,1.48),(-.31,1.48),(-.31,1.38),(-.50,1.38),(-.50,1.28),(-.68,1.28)],.11,.10,-.33,.09,"sakura",.025); marquee(1.26,.42,.27,.10,-.54,.60,11)
    for x in(-.22,.10,.42): box(.27,.05,.46,x,-.39,.09,"glass",.02)
    for x in(-.18,.10,.38): window(x,-.39,.98,.17,.26)
    window(.84,.28,.28,.60,.36,side=True); window(.84,.28,.86,.60,.28,side=True)
    x,y=-.76,-.42; box(.20,.30,1.50,x,y,.52,"raspberry",.05); box(.10,.02,1.28,x,y-.155,.63,"warm",.012); box(.24,.34,.08,x,y,1.99,"honey",.025); box(.16,.26,.46,x,y,.09,"white",.03)
    for k in range(9): ball(.026,x-.075,y-.16,.62+.165*k,"honey"); ball(.026,x+.075,y-.16,.62+.165*k,"honey")
    clapper(.18,.10,1.42,1.06); box(.30,.20,.09,-.42,.44,1.42,"white",.02); reel(.40,-.42,.44,1.88); popcorn(.76,-.62,.09,.92)
def airport_l():
    "A higher tower, a hall with a round roof, a bigger plane and a dish."
    box(1.96,1.90,.08,c="tarmac",b=.03)
    for i in range(5): box(.22,.05,.012,-.76+.38*i,-.84,.078,"snow",.004)
    prism(arch(.72,.62,.36),1.36,.22,.50,.07,"white",.03,RIGHT); prism([(p,q) for p,q in arch(.80,.67,.40)][2:]+[(p*.90,q*.92) for p,q in arch(.80,.67,.40)][2:][::-1],1.44,.22,.50,.07,"cobalt",.015,RIGHT)
    prism(arch(.54,.46,.27),.03,.915,.50,.12,"glass",.01,RIGHT); window(.26,.135,.14,1.0,.22)
    x,y=-.60,.36; box(.56,.56,.42,x,y,.07,"white",.05); box(.64,.64,.08,x,y,.48,"cobalt",.025); window(x,y-.28,.17,.32,.20); cyl(.25,1.96,x,y,.07,"white",.02,r2=.185); ring(.215,.02,x,y,1.30,"cobalt",axis="z")
    for zz in(.80,1.08,1.56,1.84): cyl(.05,.06,x+.07,y-.212+.02*zz,zz,"glass",.01,axis="y")
    tower_cab(x,y,2.10,.42); plane(.22,-.36,.36,1.42,math.radians(14)); 
    cyl(.03,.12,.52,.50,.74,"white",.005); o=bowl([(0,.0),(.08,.015),(.15,.06),(.20,.135),(.18,.135),(.13,.08),(.07,.035),(0,.02)],.52,.50,.86,"white"); o.rotation_euler=(math.radians(50),0,math.radians(24)); ball(.034,.56,.39,.97,"honey")
def tier(x, y, z, w, d, h, roof, rh, top, lift, cols=2):
    "A room and the roof over it."
    box(w,d,h,x,y,z,"cream",.025)
    for sx in(-1,1):
        for sy in(-1,1): box(.055,.055,h,x+sx*w/2,y+sy*d/2,z,"wood",.012)
    swoop(w+roof,d+roof,rh,x,y,z+h-.02,"jade",.12,top)
def teahouse_l():
    "One roof more, a terrace with steps, two trees and a small bridge over the water."
    box(1.94,1.84,.09,c="stone",b=.035); x,y=.10,.24; box(1.40,1.16,.13,x,y,.08,"white",.03); box(1.24,1.02,.09,x,y,.20,"wood",.025)
    for k in range(2): box(.40,.16,.065*(2-k),x-.18,y-.64-.13*k,.08,"white",.015)
    box(.98,.80,.52,x,y,.28,"cream",.03)
    for sx in(-1,1):
        for sy in(-1,1): box(.075,.075,.54,x+sx*.53,y+sy*.44,.28,"wood",.015)
    roundwindow(x+.24,y-.405,.55,.165); box(.28,.05,.42,x-.18,y-.41,.28,"wood",.02); box(.20,.04,.31,x-.18,y-.43,.34,"warm",.01); window(x+.495,y,.42,.42,.27,side=True)
    swoop(1.62,1.42,.36,x,y,.78,"jade",.14,.62); tier(x,y,1.04,.60,.54,.34,.60,.34,.36,.12); tier(x,y,1.60,.40,.36,.30,.54,.52,.07,.12)
    for q in(-.14,.14): window(x+q,y-.275,1.14,.15,.16); 
    window(x+.305,y,1.14,.26,.16,side=True); window(x,y-.185,1.68,.16,.15); window(x+.205,y,1.68,.16,.15,side=True)
    cyl(.055,.08,x,y,2.36,"gold",.012); ball(.07,x,y,2.49,"gold"); ball(.045,x,y,2.585,"gold"); ball(.024,x,y,2.65,"gold")
    o=cyl(.30,.02,.60,-.66,.085,indoors("water"),.005); o.scale=(1.05,.70,1); 
    for k in range(9): a=TAU*k/9+.2; ball(.055+.015*(k%2),.60+.335*math.cos(a),-.66+.225*math.sin(a),.105,"cobble",(1.2,1,.75))
    pts=[(.34+.52*k/8,-.66,.09+.13*math.sin(math.pi*k/8)) for k in range(9)]
    for p,q in zip(pts,pts[1:]): o=box(math.hypot(q[0]-p[0],q[2]-p[2])*1.12,.17,.03,(p[0]+q[0])/2,-.66,(p[2]+q[2])/2,"wood",.008); o.rotation_euler[1]=-math.atan2(q[2]-p[2],q[0]-p[0])
    for q in(-.085,.085): tube([(a,b+q,h+.05) for a,b,h in pts],.022,"rust")
    blossomtree(-.74,-.36,1.25); blossomtree(-.76,.62,1.5); stonelamp(-.44,-.70,1.05)
def cabinet(x, y, z, s=1):
    "The machine itself, as high as a house."
    def f():
        side=[(-.38,0),(.38,0),(.38,1.95),(-.42,1.95),(-.42,1.68),(-.10,1.60),(-.22,1.02),(-.42,.86),(-.42,.74),(-.38,.70)]
        for q in(-1,1): prism(side,.09,q*.40,0,0,"custard",.025,RIGHT)
        prism([(p+(.05 if p<0 else -.03),q-(.03 if q>1.9 else 0)) for p,q in side],.74,0,0,0,"amethyst",.02,RIGHT)
        box(.70,.03,.19,0,-.385,1.72,"warm",.02)
        def screen():
            box(.66,.03,.50,0,0,0,"coal",.03); box(.54,.03,.38,0,-.012,.06,"glass",.02)
            for a,b,c in((-.18,.08,"coral"),(-.09,.08,"coral"),(-.09,.17,"coral"),(0,.08,"honey"),(.09,.08,"honey"),(.18,.08,"mint"),(.18,.17,"mint"),(.09,.31,"amethyst"),(0,.31,"amethyst")): box(.078,.03,.078,a,-.025,b,c,.014)
        e=put(screen,0,-.175,1.05); e.rotation_euler[0]=-math.radians(11.7)
        rod((-.16,-.26,.92),(-.17,-.31,1.10),.022,"steel"); ball(.062,-.17,-.315,1.13,lit("beat",(1,.22,.30)))
        for a,c in((.06,"honey"),(.19,"mint")): o=cyl(.045,.05,a,-.25,.93,c,.012); o.rotation_euler[0]=math.radians(-26)
        box(.30,.05,.44,0,-.35,0,"coal",.03); box(.115,.04,.36,-.065,-.375,.02,"glass",.012); box(.115,.04,.36,.065,-.375,.02,"glass",.012)
    put(f,x,y,z,s)
def arcade_l():
    "A machine as high as a house, and the hall next door with the big stick."
    box(1.94,1.70,.1,c="stone",b=.03); cabinet(-.47,.16,.09,1.12)
    box(.94,1.16,.70,.46,.12,.09,"amethyst",.06); box(1.02,1.26,.13,.46,.12,.77,"custard",.05); joystick(.32,.26,.89,1.12,(.16,-.06))
    for x,y,c in((.26,-.32,"honey"),(.52,-.24,"mint"),(.78,-.16,"sky")): cyl(.118,.035,x,y,.89,"white",.012); cyl(.092,.085,x,y,.90,c,.028)
    for q in(.24,.68): cyl(.15,.05,q,-.465,.46,"glass",.012,axis="y"); ring(.153,.030,q,-.485,.46,"sakura")
    window(.93,.12,.28,.70,.34,side=True); ball(.12,.80,-.66,.19,"leaf"); ball(.09,.62,-.72,.16,"leaf")
def ladder(a, b, w=.12, n=7, r=.016, c="white"):
    a,b=Vector(a),Vector(b); q=Vector((0,w/2,0))
    for s in(-1,1): rod(a+q*s,b+q*s,r,c)
    for k in range(n): p=a.lerp(b,(k+.5)/n); rod(p-q,p+q,r*.8,c)
def firehouse_l():
    "Two doors with two engines, rooms above them, and a much higher tower."
    box(1.94,1.70,.1,c="stone",b=.03); x=.26; box(1.30,1.10,1.36,x,.20,.09,"rust",.045); box(1.40,1.20,.1,x,.20,1.43,"white",.035); box(1.34,1.14,.07,x,.20,.86,"white",.02); box(.44,.40,.22,.50,.34,1.52,"white",.03); box(.50,.46,.06,.50,.34,1.73,"dusk",.02)
    for q in(-.32,.32): box(.56,.07,.66,x+q,-.355,.09,"white",.03); box(.46,.05,.57,x+q,-.38,.09,"coal",.02); engine(x+q,-.46,.09,.90)
    for q in(-.45,-.15,.15,.45): window(x+q,-.355,1.02,.17,.26)
    for y in(-.02,.42): window(.92,y,.28,.26,.36,side=True); window(.92,y,1.02,.26,.26,side=True)
    x,y=-.62,.22; box(.54,.54,1.98,x,y,.09,"rust",.04); box(.64,.64,.09,x,y,2.05,"white",.025); box(.60,.60,.06,x,y,1.40,"white",.02)
    for zz in(.30,.86,1.58): window(x,y-.27,zz,.19,.28)
    window(x+.27,y,1.62,.19,.28,side=True)
    for sx in(-1,1):
        for sy in(-1,1): box(.08,.08,.46,x+sx*.225,y+sy*.225,2.13,"white",.015)
    bell(x,y,2.19,1.20); o=cyl(.47,.36,x,y,2.58,"dusk",.02,r2=.03,n=4); o.rotation_euler[2]=math.pi/4; ball(.05,x,y,2.97,"honey"); 
    cyl(.07,.16,-.40,-.62,.09,"coral",.015); dome(.075,-.40,-.62,.25,"coral",.9); cyl(.028,.18,-.40,-.62,.20,"steel",.006,axis="x")
def fence(a, b, n):
    a,b=Vector((*a,.06)),Vector((*b,.06))
    for k in range(n+1): p=a.lerp(b,k/n); box(.04,.04,.22,p.x,p.y,.06,"white",.01)
    for h in(.09,.17): rod(a+Vector((0,0,h)),b+Vector((0,0,h)),.013,"white")
def barn_l():
    "A longer barn with a little tower on its roof, a shed, two silos and more hay."
    box(1.96,1.90,.07,c="turf",b=.03); silo(-.70,.62,1.86,.22); silo(-.72,.12,1.46,.21); barnbody(1.16,1.46,1.76,.88,-.02,.16)
    cross(.34,.68,-.19,-.595,.07); cross(.34,.68,.15,-.595,.07); box(.38,.05,.38,-.02,-.59,1.08,"white",.02); box(.28,.05,.28,-.02,-.615,1.13,"glass",.015)
    box(.26,.26,.24,-.02,.16,1.84,"white",.03); window(-.02,.025,1.90,.12,.13); window(.115,.16,1.90,.12,.13,side=True); o=cyl(.25,.22,-.02,.16,2.07,"shingle",.015,r2=.02,n=4); o.rotation_euler[2]=math.pi/4; cyl(.012,.24,-.02,.16,2.27,"white",.003); prism([(-.14,.0),(.05,.0),(.05,-.035),(.15,.018),(.05,.07),(.05,.035),(-.14,.035)],.025,-.02,.16,2.44,"honey",.006)
    prism([(-.24,0),(.24,0),(.24,.44),(-.24,.74)],1.10,.70,.26,.06,"barnred",.025); o=box(.62,1.22,.055,.71,.26,.605,"shingle",.02); o.rotation_euler[1]=math.atan2(.30,.48)
    for y in(-.02,.50): box(.05,.30,.26,.945,y,.16,"white",.015); box(.05,.21,.17,.965,y,.205,"glass",.012)
    box(.26,.05,.34,.70,-.30,.06,"white",.015); box(.19,.05,.27,.70,-.32,.06,"wood",.012)
    bale(-.62,-.52,.19,.32,.2); bale(-.34,-.74,.15,.26,-.4); fence((.30,-.84),(.88,-.84),3); fence((.88,-.84),(.88,-.44),2)
def aerial(x, y, z, h, w=.30):
    "A thin mast of bars that sends the news out."
    P=lambda t,k: (x+w/2*(1-.82*t)*(1,1,-1,-1)[k%4],y+w/2*(1-.82*t)*(-1,1,1,-1)[k%4],z+h*t); n=5
    for k in range(4): rod(P(0,k),P(1,k),.022,"coral")
    for r in range(n):
        for k in range(4): rod(P(r/n,k),P((r+1)/n,k+1) if (r+k)%2 else P((r+1)/n,k),.014,"white"); rod(P((r+1)/n,k),P((r+1)/n,k+1),.015,"white")
    cyl(.018,.24,x,y,z+h-.02,"white",.004); ball(.055,x,y,z+h+.24,lit("beat",(1,.22,.30)))
    for r in(.17,.31):
        for q in(-1,1): tube([(x+q*r*math.cos(a),y,z+h+.24+r*math.sin(a)) for a in[math.radians(-42+84*i/6) for i in range(7)]],.026,"honey")
def newspaper(x, y, z, s=1, turn=0):
    "Today's paper, folded once. No words, only lines."
    def f():
        box(1.0,.74,.075,0,.0,0,"cream",.03); box(.98,.72,.075,.01,.0,.07,"snow",.03); cyl(.075,.74,-.49,0,.073,"snow",.02,axis="y"); z=.143
        box(.82,.10,.012,.02,.26,z,"dusk",.004); box(.38,.32,.014,-.20,.0,z,"haze",.004)
        for i in range(3): box(.36,.05,.010,.24,.13-.12*i,z,"tarmac",.004)
        for i in range(1): box(.82,.05,.010,.02,-.26,z,"tarmac",.004)
    put(f,x,y,z,s,turn)
def press_l():
    "More floors, a mast that sends the news out, a bigger megaphone and today's paper on the hall."
    box(1.94,1.70,.1,c="stone",b=.03); x,y=-.32,.20; box(1.16,1.08,1.34,x,y,.09,"olive",.05); box(1.28,1.20,.11,x,y,1.41,"white",.035)
    box(.28,.06,.50,-.70,-.35,.09,"wood",.03); window(-.14,-.34,.20,.62,.32); 
    for r in range(2): storeys(x,-.34,.96,.68+.36*r,1,4,.24,ww=.17); storeys(.26,y,.90,.68+.36*r,1,3,.24,ww=.19,side=True)
    box(.72,1.12,.62,.56,.14,.09,"olive",.05); box(.80,1.20,.1,.56,.14,.69,"white",.03); roller(.40,.42,.58,-.42,.09); window(.92,.14,.26,.72,.28,side=True)
    e=put(lambda: newspaper(0,0,0,.84),.58,.10,.90,1,RIGHT*.0+math.radians(4)); e.rotation_euler[0]=math.radians(20); box(.5,.09,.20,.58,.34,.78,"white",.02)
    cyl(.17,.07,-.52,.02,1.50,"coal",.02); cyl(.055,.34,-.52,.02,1.54,"coal",.01); megaphone(-.92,.0,1.94,1.12,waves=0); aerial(.10,.56,1.50,1.10); papers(-.30,-.62); papers(-.66,-.64,n=2,turn=-.2)
GRAND.update(post=(post_l,4.0),skyscraper=(skyscraper_l,5.4),exchange=(exchange_l,4.4),launchpad=(launchpad_l,4.6),museum=(museum_l,4.4),cinema=(cinema_l,4.4),airport=(airport_l,4.6),teahouse=(teahouse_l,4.4),arcade=(arcade_l,4.0),firehouse=(firehouse_l,4.6),barn=(barn_l,4.4),press=(press_l,4.6))

# ---- the other colors
DYES.update(post=(dict(maize="slate"),dict(maize="sage")), skyscraper=(dict(lagoon="sunset"),dict(lagoon="mauve")), exchange=(dict(dusk="jade"),dict(dusk="raspberry")), launchpad=(dict(coral="cobalt",cobalt="amber"),dict(coral="amber",cobalt="jade")),
    museum=(dict(clay="slate",white="wblue"),dict(clay="moss",white="cream")), cinema=(dict(raspberry="cobalt",sakura="haze"),dict(raspberry="jade",sakura="fern")), airport=(dict(cobalt="coral",coral="cobalt"),dict(cobalt="lagoon",coral="amber")),
    teahouse=(dict(jade="dusk"),dict(jade="rust",sakura="fern")), arcade=(dict(amethyst="lagoon",custard="wrose"),dict(amethyst="blossom",custard="wblue")), firehouse=(dict(rust="moss"),dict(rust="butter",dusk="rust")),
    barn=(dict(barnred="slate"),dict(barnred="amber",shingle="cocoa")), press=(dict(olive="lavender"),dict(olive="apricot")))
