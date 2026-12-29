"""Things from the places Pip visits: the post office, the airport, the fire station, the market. Loaded by make-icons.py, which lends its helpers.
Made like the others: around a ball of size 1 at the middle (0,0,0), Pip facing -y. The tools come from things-more.py and things-presents.py."""
import numpy as np
V = Vector
def lend(name): # the tools of another things file, without running its things
    f = os.path.join(os.path.dirname(os.path.abspath(__file__)), name); g = dict(globals()); exec(compile(open(f).read(), f, "exec"), g); return g
more, gifts = lend("things-more.py"), lend("things-presents.py")
spin, sweep, band, flatshape, drape, visor, blob, fluffy, special, tint, shiny, arm, around, put, worn = (more[k] for k in "spin sweep band flatshape drape visor blob fluffy special tint shiny arm around put worn".split())
pillow, lathe, at, moved, beside, brick, rope, petal, oval, donut, orb, ribbon, face, merged, eye, grid, line = (gifts[k] for k in "pillow lathe at moved beside brick rope petal oval donut ball ribbon face merged eye grid soft".split())
C.update(postblue=(.27,.50,.84), postdark=(.13,.22,.42), flagred=(.95,.17,.22), envelope=(1,.985,.95), felt=(.56,.50,.47), feltband=(.24,.14,.14), brassy=(1,.72,.20), oak=(.60,.36,.21), oakd=(.44,.25,.15), rocketred=(1,.27,.32), shipwhite=(.985,.975,.96),
    laurel=(1,.68,.13), laureld=(.74,.43,.08), tubred=(.92,.13,.20), popped=(1,.965,.86), butter=(1,.83,.40), flight=(.15,.19,.36), flightd=(.10,.12,.24), glaze=(.08,.46,.55), pine=(.27,.56,.30), trunk=(.47,.29,.19), moss=(.45,.66,.32),
    fire=(.86,.06,.10), fired=(.62,.03,.08), wool=(1,.985,.955), lambskin=(.96,.80,.68), hoof=(.37,.25,.22), camleather=(.45,.25,.17), camtop=(.90,.88,.85), camdark=(.13,.12,.16), camglass=(.16,.22,.42))
gifts["LOOK"].update(brassy=dict(Roughness=.2, Metallic=.45), laurel=dict(Roughness=.28, Metallic=.3), glaze={"Roughness": .12, "Coat Weight": 1, "Coat Roughness": .04}, camglass={"Roughness": .08, "Coat Weight": 1, "Coat Roughness": .03}, camtop=dict(Roughness=.25, Metallic=.2))

def loaf(line, d, c, b=.04, place=None):
    "A thick shape from its outline, d deep, with evenly rounded edges. It stands facing you, its front at -d/2."
    place = place or (lambda u, w, o: (u, -o, w)); n = len(line); cx, cy = sum(q[0] for q in line)/n, sum(q[1] for q in line)/n
    rs = [(None, d/2)]+[(b*(1-math.sin(t)), d/2-b*(1-math.cos(t))) for t in [math.pi/2*k/8 for k in range(9)]]; rs += [(r, -o) for r, o in rs[::-1]]
    def f(i, j):
        r, o = rs[j]; u, w = line[i][0]-cx, line[i][1]-cy; k = 0 if r is None else 1-r/math.hypot(u, w); return place(cx+u*k, cy+w*k, o)
    return grid(f, n, len(rs), c, True)

# ---- beside him
def mailbox():
    "A country mailbox with its door open, a letter looking out and the little flag up."
    def tunnel(w, h, n=28): a = [(w*math.cos(math.pi*k/n), h-w+w*math.sin(math.pi*k/n)) for k in range(n+1)]; return line([(w, 0, .04)]+a[1:-1]+[(-w, 0, .04)], True, .03)
    def make():
        brick(.13, .13, .62, 0, .06, .31, "oak", .035); pillow(oval(.27, .20), .10, "moss", lambda u, w, o: (u, w+.04, max(0, o)), 2.2)
        def top():
            T = tunnel(.235, .46); loaf(T, .66, "postblue", .035); I = [(u*.80, .045+w*.82) for u, w in T]; loaf(I, .02, "postdark", .008, lambda u, w, o: (u, -.325-o, w))
            moved(lambda: loaf([(u*.98, w*.98) for u, w in T], .05, "postblue", .02), (0, -.345, .02), 0, 112)
            def letter():
                brick(.33, .035, .23, 0, 0, 0, "envelope", .015); rope([(-.15, -.02, .10), (0, -.026, -.015), (.15, -.02, .10)], .010, "camtop", n=10); pillow(oval(.036, .036), .018, "flagred", lambda u, w, o: (u, -.022-o, w-.01), 2.4)
            moved(letter, (.0, -.41, .20), 6, -10, 10)
            brick(.046, .055, .46, .268, .12, .41, "flagred", .02); brick(.045, .23, .16, .272, .03, .565, "flagred", .02); orb(.052, .25, .12, .20, "flagred")
        moved(top, (0, 0, .56), 0, 0, -36)
    beside(make, .985, -.95, 0, .98)
def bell():
    "Polished brass in a small wooden stand."
    def make():
        brick(.86, .42, .11, 0, 0, .055, "oakd", .04)
        for s in (-1, 1): brick(.105, .16, .90, s*.335, 0, .53, "oak", .035)
        brick(.86, .19, .13, 0, 0, .985, "oak", .05)
        def brass():
            lathe([(0, 0), (.085, 0, .03), (.155, -.08, .08), (.175, -.30, .12), (.265, -.485, .06), (.278, -.53, .015), (.245, -.535, .01), (.15, -.40), (0, -.20)], "brassy", 128)
            donut(.264, .024, z=-.504, c="brassy"); orb(.068, 0, 0, -.55, "oakd"); rope([(0, 0, 0), (0, 0, .13)], .036, "brassy")
        moved(brass, (0, 0, .825), s=1.02)
    beside(make, .92, -1.0, -12, .95)
def rocket():
    def make():
        for a in (-90, 28, 152):
            def fin(): loaf(line([(.10, .50, .05), (.37, .22, .12), (.41, -.02, .05), (.30, .0, .05), (.10, .16, .05)], True, .02), .115, "rocketred", .05)
            moved(fin, (0, 0, .03), 0, 0, a)
        lathe([(0, .10), (.13, .08, .03), (.15, .16, .02), (0, .17)], "camdark", 96)
        B = [(0, .12), (.19, .12, .04), (.325, .38, .25), (.325, .62, .22), (.235, .88, .2), (.075, 1.09, .10), (.05, 1.145, .045), (0, 1.15)]; pr = line(B, step=.012); cut = .80
        lathe([(p.x, p.y) for p in pr if p.y <= cut]+[(0, cut)], "shipwhite", 128)
        r = max(p.x for p in pr if abs(p.y-cut) < .02); lathe([(0, cut-.01)]+[(r*math.cos(t)**1.25, cut+.37*math.sin(t)) for t in [math.pi/2*k/30 for k in range(31)]], "rocketred", 128); donut(r, .022, z=cut, c="butter", n=96)
        def window(): lathe([(.09, -.03), (.135, -.02, .02), (.135, .03, .02), (.095, .045, .02), (.085, .0)], "butter", 64); lathe([(0, .02), (.10, .015)], "camglass", 64); rope([(-.05, .03, .028), (-.02, .055, .028)], .012, "snow", n=10)
        moved(window, (0, -.325, .585), 0, 86, s=1.1)
    beside(lambda: moved(make, (0, 0, 0), 0, 0, -14), .97, -.98, 0, .98, roll=4)
def popcorn():
    import random
    def make():
        rnd = random.Random(4); H = .62
        lathe([(0, 0), (.225, 0, .03), (.335, H, .02), (.30, H, .01), (.28, .45), (0, .45)], ["tubred", "shipwhite"], 224, stripes=lambda t: int(t*14) % 2); donut(.327, .024, z=H, c="shipwhite", n=128)
        def corn(p, r, k):
            for q in range(5): a = 2*math.pi*q/5+k; h = rnd.uniform(-.3, .5); orb(r*rnd.uniform(.50, .66), p[0]+r*.55*math.cos(a), p[1]+r*.4*math.sin(a)-.01, p[2]+r*.55*math.sin(a+.6)*.9+r*.2*h, "popped", n=20)
            orb(r*.40, p[0]+r*.1, p[1]-r*.52, p[2]+r*.05, "butter", n=16)
        orb(.29, 0, 0, .62, "butter", (1, 1, .75))
        for z, R, n in ((.64, .27, 12), (.76, .22, 9), (.87, .13, 5), (.955, .0, 1)):
            for i in range(n): a = 2*math.pi*(i+.5*(n % 2))/n+z*3; corn((R*math.sin(a), -R*math.cos(a), z+rnd.uniform(-.015, .02)), .095, rnd.uniform(0, 6))
    beside(make, .955, -1.0, 0, 1.0)
def bonsai():
    def make():
        for x in (-.22, .22): brick(.12, .30, .07, x, 0, .035, "glaze", .025)
        def pot(i, j):
            r, z = P_[j]; a = 2*math.pi*i/160; g = lambda v: math.copysign(abs(v)**.5, v); return (r*g(math.sin(a)), -r*.62*g(math.cos(a)), z)
        P_ = line([(0, .05), (.29, .05, .05), (.34, .22, .02), (.375, .225, .02), (.375, .275, .02), (.33, .275, .01), (.32, .23), (0, .23)], step=.02); grid(pot, 160, len(P_), "glaze", True)
        pillow(oval(.315, .185, 3), .06, "moss", lambda u, w, o: (u, w, .235+max(0, o)), 2.4)
        T = [(-.10, 0, .22), (-.06, 0, .36), (.07, -.01, .48), (.08, 0, .62), (-.03, 0, .76), (-.05, 0, .90)]; sweep(T, [.105, .070, .062, .054, .046, .035], "trunk", n=90, up=(0, -1, 0))
        sweep([(.07, 0, .52), (.17, -.02, .60), (.25, -.02, .63)], [.045, .036, .03], "trunk"); sweep([(.05, 0, .66), (-.10, -.03, .69), (-.21, -.03, .70)], [.042, .034, .03], "trunk")
        def pad(x, y, z, s, k):
            o = blob([(x, y, z, .19*s, (1.15, .9, .62)), (x-.14*s, y-.02, z-.02*s, .135*s, (1, .9, .68)), (x+.15*s, y-.01, z-.02*s, .13*s, (1, .9, .68)), (x+.03*s, y-.05, z+.045*s, .14*s, (1, .9, .7))], "pine", .014, 5); fluffy(o, .020, 14, k, 0)
        pad(.27, -.03, .69, .80, 1); pad(-.22, -.05, .76, .88, 2); pad(.01, -.01, .97, 1.02, 3)
    beside(make, .925, -1.0, -6, .92)
def lamb():
    def make():
        for x, y in ((-.17, -.13), (.17, -.13), (-.15, .13), (.19, .13)): lathe([(0, 0), (.058, 0, .02), (.052, .10), (.055, .34), (0, .34)], "lambskin", 48, warp=lambda a, b, z: (x+a, y+b, z)); lathe([(0, -.002), (.064, -.002, .02), (.060, .075, .015), (0, .08)], "hoof", 48, warp=lambda a, b, z: (x+a, y+b, z))
        L = [(.03, 0, .43, .225, (1.22, .92, .88)), (.375, .02, .50, .075)]; n = 32
        for k in range(n): h = 1-2*(k+.5)/n; q = math.sqrt(1-h*h); a = math.pi*(3-5**.5)*k; L.append((.03+.285*q*math.cos(a), .205*q*math.sin(a), .43+.20*h, .098))
        blob(L, "wool", .008, 2)
        def head():
            orb(.165, 0, 0, 0, "lambskin", (.95, .95, 1.10)); orb(.115, 0, -.09, -.075, "lambskin", (1, .9, .82))
            for s in (-1, 1): moved(lambda: (pillow(petal(.22, .066, .55), .035, "lambskin", None, 2.4), pillow([(u*.6, .02+w*.8) for u, w in petal(.22, .066, .55)], .02, "rose", lambda u, w, o: (u, -.022-o, w), 2.4)), (s*.135, -.01, .055), s*108); eye(s*.072, -.142, .012, .025)
            orb(.020, 0, -.192, -.062, "rose", (1.35, .7, .85), 20)
            fluffy(blob([(0, .0, .13, .115, (1.2, 1, .8)), (-.07, -.03, .115, .075), (.07, -.03, .115, .075), (0, -.06, .135, .08)], "wool", .012, 4), .030, 10, 5, 0)
        moved(head, (-.24, -.17, .66), -4, 4, -14, 1.12)
    beside(make, .965, -.98, 0, .91)

# ---- on the head
def fedora():
    "Soft felt: a crown with a crease along the top and a pinch on both sides in front, and a brim that comes down in front."
    c = special("felt", C["felt"], .75, 0, .05)
    def wave(r, z, a):
        x, y = r*np.cos(a), r*np.sin(a); k = np.clip((r-.80)/.42, 0, 1); h = np.clip((z-.80)/.55, 0, 1); inside = (r < .80)
        front = np.clip(-np.sin(a), 0, 1); pinch = 1-.20*h*np.exp(-((np.abs(np.cos(a))-.62)/.30)**2)*(np.sin(a) < 0)
        z = z+inside*(-.15*h*np.exp(-(x/.17)**2)*np.clip(1.25-r/.62, 0, 1)-.06*h*np.sin(a)*(r/.6)); z = z-.13*k*front**1.5+.10*k*np.clip(np.sin(a), 0, 1)+.10*k*np.cos(a)**2
        return r*(pinch*inside+(1-inside)), z
    spin([(.60, .62), (.96, .60), (1.12, .61), (1.175, .645), (1.12, .68), (.92, .67), (.755, .67), (.735, .86), (.69, 1.10), (.63, 1.32), (.50, 1.44), (.26, 1.46), (0, 1.455)], c, 3, 200, wave=wave)
    spin([(.70, .665), (.772, .67), (.752, .855), (.70, .86)], special("feltband", C["feltband"], .6, 0, .05), 1, 160)
def laurel():
    "Two golden branches that start behind his head and nearly meet in front."
    for s in (-1, 1):
        sweep([around(s*a, .60, .83) for a in range(9, 176, 12)], [.022]+[.032]*13, "brassy", up=(0, 0, 1), n=120)
        for k in range(7):
            a = 15+k*22
            for up in (1, 0):
                x, y, h = around(s*(a+(12 if up else 10)), .60, .85); D = V((x, y, .45 if up else .05))
                for c, k, d, out in (("laureld", .010, .035, -.010), ("laurel", 0, .045, .02)): # a darker edge under every leaf, or they are lost on a gold or a butter Pip
                    P = [(u*(1+k/.125), w*(1+2*k/.40)-k) for u, w in petal(.40, .118, .50)]
                    pillow(P, d, c, at(D, 0, -s*math.radians(48 if up else 112), org=(x, y, h)), 2.2, warp=lambda u, w, o: (u, w, o+out+.32*w*(1-w/.40)*.5+.30*abs(u)))
def pilot():
    "Dark blue with a tall front, golden wings on it and a dark shiny visor."
    def wave(r, z, a): f = np.clip((z-.84)/.25, 0, 1); return r*(1+.03*np.clip((r-.70)/.4, 0, 1)), z+f*(-.19*np.sin(a)*np.clip(r/.8, 0, 1)-.02)
    spin([(.70, .56), (.80, .56), (.815, .66), (.80, .84), (.76, .88)], "flightd", 2); spin([(.66, .82), (.83, .82), (.95, .90), (1.04, 1.04), (.97, 1.17), (.62, 1.22), (.25, 1.20), (0, 1.19)], "flight", 3, wave=wave)
    for z in (.605, .675): ring(.815, .026, 0, 0, z, shiny(), "z")
    visor(.80, .44, special("patent", (.06, .06, .09), .42, 0, .3), .60, 64, .30, .03, .06, .55)
    def badge():
        for s in (-1, 1):
            for k in range(3): pillow(petal(.34-.06*k, .058, .60), .028, "brassy", at((0, -1, 0), 0, s*math.radians(80+17*k), org=(s*.05, .0-.008*k, .025-.035*k)), 2.6)
        pillow(oval(.085, .095), .05, "brassy", None, 2.4); pillow(oval(.048, .056), .02, "flagred", lambda u, w, o: (u, -.045-o, w), 2.4)
    put(badge, (0, -.965, .98), tip=4, s=1.25)
def firehat():
    "Red, with a brim that grows long behind, ribs over the top and a plain golden shield."
    D = [(.90, .60), (.89, .76), (.80, 1.02), (.58, 1.24), (.30, 1.335), (0, 1.36)]
    def wave(r, z, a): k = np.clip((r-.92)/.25, 0, 1); b = np.clip(np.sin(a), 0, 1); return r*(1+.36*k*b), z-.24*k*b+.05*k*np.cos(a)**2-.03*k*np.clip(-np.sin(a), 0, 1)
    spin([(.80, .50), (1.02, .465), (1.17, .455), (1.215, .485), (1.17, .52), (.98, .545)]+D, "fire", 3, 160, wave=wave)
    for a in range(0, 360, 45): sweep([around(a, z, r) for r, z in more["soft"](D, 2)[1:-1:2]]+[(0, 0, 1.365)], .030, "fire", seg=16)
    spin([(.86, .575), (.925, .575), (.918, .665), (.86, .67)], "fired", 1); orb(.11, 0, 0, 1.385, "brassy", (1, 1, .62))
    S = line([(-.20, .30, .06), (0, .36, .10), (.20, .30, .06), (.21, .0, .12), (0, -.17, .06), (-.21, .0, .12)], True, .02); put(lambda: (loaf(S, .07, "brassy", .03), loaf([(u*.72, .02+w*.72) for u, w in S], .03, "laurel", .013, lambda u, w, o: (u, -.036-o, w))), (0, -.955, .80), tip=-14, s=1.05)

# ---- on the face
def pixels():
    "Sunglasses drawn with big square dots. Dark glass, like the other sunglasses, so his eyes still show a little."
    c = special("lacquer", (.10, .10, .14), .2, 0, .9); q = .11; X = 1.10
    def stairs(rows): # rows of (left, right, top, bottom) in dots, from the top down
        l, r = [], []
        for a, b, t, u in rows: r += [(b, t), (b, u)]; l += [(a, t), (a, u)]
        p = r+l[::-1]; return [q for i, q in enumerate(p) if q != p[i-1]]
    def dots(P, s): return [(s*x*q, -.045+z*q) for x, z in P]
    def fine(P):
        out = []
        for a, b in zip(P, P[1:]+P[:1]): n = max(1, round(math.hypot(b[0]-a[0], b[1]-a[1])*4)); out += [(a[0]+(b[0]-a[0])*k/n, a[1]+(b[1]-a[1])*k/n) for k in range(n)]
        return out
    hole = [(1.35, 6.2, 2.1, -.3), (1.35, 5.2, -.3, -1.3), (1.35, 4.2, -1.3, -2.3)]
    for s in (-1, 1):
        drape(flatshape(dots(stairs([(.65, 6.9, 2.8, -1.0), (.65, 5.9, -1.0, -2.0), (.65, 4.9, -2.0, -3.0)]), s), c, .10, .022, [dots(stairs(hole), s)], fine=.011), X)
    drape(flatshape(dots([(-1, 2.6), (1, 2.6), (1, 1.5), (-1, 1.5)], 1), c, .08, .022, fine=.011), X-.02)
    for s in (-1, 1):
        L = np.array([(x, -math.sqrt(X*X-x*x-z*z), z) for x, z in dots(fine(stairs(hole)), s)]); m = L.mean(0); g = []
        for t in np.linspace(0, 1, 9): p = m+(L-m)*t; p[:, 1] = -np.sqrt(X*X-p[:, 0]**2-p[:, 2]**2); g.append(p)
        more["grid"](np.array(g), tint("smoke", (.09, .08, .14), .60), cv=True); sweep([around(s*a, .20, R) for a, R in ((41, 1.055), (48, 1.06), (60, 1.045), (76, 1.02), (95, 1.01))], [.045, .042, .036, .028, .022], c, (1, .7), up=(s, 0, 0))
        for k in (0, 1): x = (4.05 if s > 0 else -6.05)+k; z = 0+k; drape(flatshape(dots([(x, z), (x+1, z), (x+1, z+1), (x, z+1)], 1), tint("glint", (1, 1, 1), .75), .03, .008, fine=0), X+.02)

# ---- round the neck
def camera():
    "A little old camera on a leather strap, in front of him and well under his eyes."
    for s in (-1, 1): ribbon([V((s*.97, .12, -.16)), face(s*.80, -.27), face(s*.52, -.42), face(s*.27, -.50)], .058, .03, "camleather", 1.0)
    def f():
        brick(.62, .20, .30, 0, 0, 0, "camleather", .06); brick(.635, .215, .10, 0, 0, .145, "camtop", .035); brick(.63, .21, .045, 0, 0, -.15, "camtop", .02)
        brick(.20, .17, .09, .0, 0, .215, "camtop", .03); orb(.045, .22, 0, .205, "flagred", (1, 1, .6)); lathe([(0, .19), (.055, .19, .01), (.055, .235, .01), (0, .235)], "camdark", 48, warp=lambda x, y, z: (x-.22, y, z))
        pillow(oval(.052, .026, 4), .015, "camglass", lambda u, w, o: (u, -.085-o, w+.222), 4)
        def lens(): lathe([(0, 0), (.155, 0, .02), (.155, .07, .02), (.135, .10, .015), (.12, .10, .01), (.105, .06), (0, .06)], "camtop", 96); lathe([(0, .055), (.118, .055, .01), (.112, .105, .01), (.085, .09)], "camdark", 96); orb(.088, 0, 0, .065, "camglass", (1, 1, .45)); orb(.017, -.03, .035, .102, "snow", n=16)
        moved(lens, (0, -.09, -.015), 0, 90)
        for s in (-1, 1): donut(.032, .012, s*.325, 0, .12, "camtop", axis="y", n=32)
    moved(f, (0, -1.03, -.655), 0, 4)

THINGS = {f"wear-{f.__name__}": f for f in (mailbox, bell, rocket, popcorn, bonsai, lamb)}
THINGS.update({f"wear-{f.__name__}": worn(f, *a) for f, *a in ((fedora, -4, 9), (laurel, 3, 6), (pilot, -3, 8), (firehat, -5, 8, 20), (pixels,), (camera,))})
