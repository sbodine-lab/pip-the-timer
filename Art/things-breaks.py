"""Seven small things for the break room. Loaded by make-icons.py, which lends its helpers.   blender -b -P Art/make-icons.py -- room-walk ...
Same canvas, camera and light as the cup and the paper. They are shown about 62 points wide, so few parts and big ones. No words, only the A, B and C on the toy blocks."""
import bmesh, random
V, TAU, RIGHT = Vector, 2*math.pi, math.pi/2
C.update(roomred=(.980,.278,.380), roomsole=(.99,.97,.94), roomgum=(1,.72,.28), roomlining=(.52,.12,.20), roommat=(.45,.74,.70), roommatd=(.24,.52,.54), roomcloud=(.90,.945,1), roomwind=(.45,.70,.90), roomblue=(.36,.5,.86), roomweb=(.20,.23,.36), roomcard=(.99,.96,.90),
    roomflat1=(.98,.90,.78), roomflat2=(1,.76,.36), roomflat3=(.55,.75,.89), roomflat4=(1,.40,.44), roommint=(.46,.76,.66), roomface=(1,.985,.955))

# ---- tools
def turned(f, at=(0,0,0), turn=0, tip=0, roll=0, s=1):
    "Makes something and sets it down: tipped back, rolled to the side, then turned. In degrees."
    from mathutils import Matrix
    had = set(bpy.data.objects); f(); bpy.context.view_layer.update(); r = lambda d, a: Matrix.Rotation(math.radians(d), 4, a)
    m = Matrix.Translation(at) @ r(turn, "Z") @ r(tip, "X") @ r(roll, "Y") @ Matrix.Scale(s, 4)
    for o in set(bpy.data.objects)-had: o.matrix_world = m @ o.matrix_world
def mesh(v, f, c, b=0):
    m = bpy.data.meshes.new("m"); m.from_pydata([tuple(p) for p in v], [], f); q = bmesh.new(); q.from_mesh(m); bmesh.ops.recalc_face_normals(q, faces=q.faces); q.to_mesh(m); q.free()
    o = bpy.data.objects.new("m", m); bpy.context.collection.objects.link(o); return finish(o, c, b)
def plate(pts, d, c, b=.02, y=0):
    "A flat outline (across, up) with some depth. It faces the front."
    n = len(pts); return mesh([(p, y-d/2, q) for p, q in pts]+[(p, y+d/2, q) for p, q in pts], [tuple(range(n)), tuple(reversed(range(n, 2*n)))]+[(i, (i+1) % n, n+(i+1) % n, n+i) for i in range(n)], c, b)
def slab(pts, z, h, c, b=.02):
    "A flat outline seen from above, with some height."
    n = len(pts); return mesh([(p, q, z) for p, q in pts]+[(p, q, z+h) for p, q in pts], [tuple(range(n)), tuple(range(n, 2*n))]+[(i, (i+1) % n, n+(i+1) % n, n+i) for i in range(n)], c, b)
def rounded(w, h, r, n=10): return [(sx*(w/2-r)+r*math.cos(a), sy*(h/2-r)+r*math.sin(a)) for sx, sy, a0 in ((1,1,0),(-1,1,1),(-1,-1,2),(1,-1,3)) for a in [(a0+k/n)*RIGHT for k in range(n+1)]]
def soft(pts, n=8):
    "A smooth line through these points, with any number of values each."
    out = []; L = len(pts)
    for i in range(L-1):
        a, b = pts[i], pts[i+1]; p = pts[i-1] if i else [2*x-y for x, y in zip(a, b)]; q = pts[i+2] if i+2 < L else [2*x-y for x, y in zip(b, a)]
        for k in range(n): t = k/n; out.append(tuple(.5*(2*B+(D-A)*t+(2*A-5*B+4*D-E)*t*t+(3*B-A-3*D+E)*t**3) for A, B, D, E in zip(p, a, b, q)))
    return out+[tuple(pts[-1])]

# ---- the seven
def shoe():
    "The toe points to the left."
    N = 96
    def plan(x0, x1, w, a, pinch=.80):
        c, s = math.cos(a), math.sin(a); m, h = (x0+x1)/2, (x1-x0)/2; x = m+h*math.copysign(abs(c)**.86, c); t = (x-x0)/(x1-x0); return x, w*math.copysign(abs(s)**.86, s)*(1-(1-pinch)*(max(0, t-.35)/.65))
    R = soft([(.0,-.80,.62,.262),(.10,-.835,.635,.285),(.19,-.80,.63,.28),(.27,-.68,.62,.262),(.35,-.50,.61,.240),(.43,-.33,.60,.222),(.52,-.20,.60,.210),(.62,-.12,.62,.205)], 6); v = []; f = []
    up = lambda x, z: z+max(0, (z-.30)/.32)*(.13*max(0, (x-.10)/.52)**1.6+.05*max(0, (.02-x)/.2)) # higher at the heel
    for z, x0, x1, w in R: v += [(x, y, .17+up(x, z)) for x, y in (plan(x0, x1, w, TAU*k/N) for k in range(N))]
    for z, k0 in ((.62, .035), (.44, .055)): _, x0, x1, w = R[-1]; v += [(x, y, .17+up(x, z)) for x, y in (plan(x0+k0, x1-k0, w-k0, TAU*k/N) for k in range(N))]
    n = len(v)//N; f = [(j*N+k, j*N+(k+1) % N, (j+1)*N+(k+1) % N, (j+1)*N+k) for j in range(n-1) for k in range(N)]+[tuple(range(N)), tuple(range((n-1)*N, n*N))]
    o = mesh(v, f, "roomred"); [o.data.materials.append(mat(c)) for c in ("roomlining", "roomsole")]
    for p in o.data.polygons: p.material_index = 1 if p.index >= (n-2)*N and p.index != (n-1)*N else 0
    sole = lambda k: [plan(-.88, .70, .315*k, TAU*i/N, .84) for i in range(N)]
    slab(sole(1), .055, .155, "roomsole", .045); slab(sole(.96), .0, .075, "roomgum", .02)
    bpy.context.view_layer.update(); e = o.evaluated_get(bpy.context.evaluated_depsgraph_get())
    def down(x, y): hit, p, m, _ = e.ray_cast(V((x, y, 2)), V((0, 0, -1))); return tuple(p+m*.012) if hit else None
    def side(x, z): hit, p, m, _ = e.ray_cast(V((x, -1, z)), V((0, 1, 0))); return tuple(p+m*.002) if hit else None
    for k in range(4): x = -.56+.105*k; P = [q for q in (down(x+.02*abs(t), .15*t) for t in [i/6-1 for i in range(13)]) if q]; tube(P, .027, "roomsole") # laces
    P = [q for q in (side(x, z) for x, z, *_ in soft([(.20,.26),(.27,.40),(.40,.52),(.52,.60)], 6)) if q]; tube(P, .034, "roomsole") # one soft line on the side
    b = ball(.15, -.135, 0, .775, "roomred", (.40, 1.16, .92)); b.rotation_euler[1] = math.radians(-34) # tongue
def walk():
    "A pair of running shoes."
    turned(shoe, (.20,.44,.42), 22, s=1.02); turned(shoe, (-.10,-.40,.42), 40, s=1.02)
def stretch():
    "An exercise mat, half rolled up, and a small dumbbell on it."
    w, th, gap = 1.12, .050, .010; r0, turns = .115, 2.35; pitch = 2*th+gap; b = pitch/TAU; end = turns*TAU; R = r0+b*end; x1 = .52
    def leaf(off, c, d): # one layer: flat, then round and round
        L = []
        for lift in (off, off+th):
            line = [(-1.02+(x1+1.02)*k/10, lift) for k in range(10)]
            for k in range(161): a = end*k/160; q = R-lift-b*a; line.append((x1+q*math.sin(a), R-q*math.cos(a)))
            L.append(line)
        n = len(L[0]); v = [(p, y, q) for y in (-d/2, d/2) for l in L for p, q in l]; f = []
        for i in range(n-1): f += [(i, i+1, n+i+1, n+i), (2*n+i, 3*n+i, 3*n+i+1, 2*n+i+1), (i, 2*n+i, 2*n+i+1, i+1), (n+i, n+i+1, 3*n+i+1, 3*n+i)]
        f += [(0, n, 3*n, 2*n), (n-1, 3*n-1, 4*n-1, 2*n-1)]; o = mesh(v, f, c, .010)
    def bell():
        cyl(.055, .56, 0, 0, 0, "steelr", .01, axis="x")
        for q in (-1, 1): cyl(.205, .15, q*.27, 0, 0, "roomred", .045, axis="x", n=64); cyl(.145, .10, q*.375, 0, 0, "roomred", .03, axis="x", n=64)
    def all_(): leaf(0, "roommatd", w); leaf(th, "roommat", w); turned(bell, (-.44, -.02, .305), 58)
    turned(all_, (.0, .0, .42), 14, s=1.10)
C.update(steelr=(.80,.84,.90))
def breathe():
    "A cloud, and one curl of wind."
    def puff():
        P = [ball(r, x, y, z, "roomcloud", (1, .80, 1)) for x, y, z, r in ((-.50,0,.02,.36),(-.08,.02,.24,.50),(.40,0,.08,.41),(.76,.02,-.08,.25),(-.84,.02,-.10,.24),(.05,0,-.10,.32),(-.24,-.03,-.10,.30),(.34,0,-.12,.28))]
        bpy.ops.object.select_all(action="DESELECT"); [o.select_set(True) for o in P]; bpy.context.view_layer.objects.active = P[0]; bpy.ops.object.transform_apply(location=True, rotation=True, scale=True); bpy.ops.object.join()
        o = bpy.context.object; o.modifiers.clear(); m = o.modifiers.new("r", "REMESH"); m.mode = "VOXEL"; m.voxel_size = .025; m.use_smooth_shade = True; m = o.modifiers.new("s", "SMOOTH"); m.factor = .5; m.iterations = 14; o.data.materials.clear(); o.data.materials.append(mat("roomcloud")); o.select_set(False)
    def all_():
        puff(); c, z = (.50, -.36), .0; curl = [(c[0]+(.29-.030*k/3)*math.cos(a), c[1]+(.29-.030*k/3)*math.sin(a)) for k, a in enumerate([-RIGHT+math.radians(20*k) for k in range(15)])]
        pts = [(-.98, -.60), (-.60, -.545), (-.20, -.600), (.18, -.648)]+curl; tube([(a, -.42, b) for a, b in [p[:2] for p in soft(pts, 5)]], .076, "roomwind")
    turned(all_, (0, 0, .98), 30, s=1.02)
def floors():
    "Four floors, put on each other a little carelessly."
    z = .0; h = .47
    for k, (c, x, y, a) in enumerate((("roomflat3",.03,.0,5),("roomflat2",-.12,.02,-5),("roomflat1",.11,-.02,8),("roomflat4",-.05,.0,-7))):
        def one():
            box(1.10, .92, h, c=c, b=.06); box(1.17, .99, .075, z=h-.055, c="roomsole", b=.03)
            for q in ((-.30, .30) if k else (.28,)): box(.27, .05, .235, q, -.46, .105, "roomsole", .02); box(.20, .05, .165, q, -.478, .14, "glass" if (k+(q > 0)) % 2 else "honey", .015)
            if not k: box(.27, .05, .34, -.22, -.46, .0, "roomsole", .02); box(.19, .05, .30, -.22, -.478, .0, "wood", .015)
            for q in (-.21, .21): box(.05, .25, .235, .55, q, .105, "roomsole", .02); box(.05, .18, .165, .568, q, .14, "honey" if (k+(q > 0)) % 3 == 0 else "glass", .015)
        turned(one, (x*.92, y*.92, z*.92), a+4, 0, (0, 1.5, -2.0, 2.0)[k], .92); z += h+.012
def card():
    "A rounded card with a little house on it."
    plate(rounded(1.02, 1.32, .15), .085, "roomblue", .035); plate(rounded(.88, 1.18, .10), .02, "roomcard", .006, -.044); y = -.075
    plate([(-.235,-.34),(.235,-.34),(.235,.06),(-.235,.06)], .06, "roomflat2", .015, y); plate([(-.34,.03),(.34,.03),(.0,.38)], .09, "roomred", .03, y); plate([(-.155,-.34),(-.015,-.34),(-.015,-.09),(-.155,-.09)], .08, "wood", .012, y); plate([(.055,-.16),(.175,-.16),(.175,-.04),(.055,-.04)], .08, "roomface", .012, y)
def pairs():
    "Two cards that belong together, leaning on each other."
    turned(card, (.40, .20, .86), 26, -14, 11); turned(card, (-.44, -.26, .82), 26, -14, -9)
def keepup():
    "A ball in the air over a small trampoline."
    ring(.80, .105, 0, 0, .36, "roomblue", axis="z"); cyl(.76, .03, 0, 0, .345, "roomweb", 0)
    for k in range(6): a = TAU*k/6+.26; cyl(.055, .36, .76*math.cos(a), .76*math.sin(a), 0, "roomsole", .015)
    ball(.47, 0, 0, 1.52, "roomred")
def block(letter, c):
    s = .84; box(s, s, s, z=-s/2, c=c, b=.075)
    for side in (0, 1):
        def face(): plate(rounded(s*.76, s*.76, .08), .03, "roomface", .010, -s/2-.004)
        turned(face, (0, 0, 0), 90*side)
    cu = bpy.data.curves.new("t", "FONT"); cu.body = letter; cu.font = bpy.data.fonts.load(FONT); cu.size = .66; cu.align_x = "CENTER"; cu.extrude = .022; cu.bevel_depth = .010; cu.bevel_resolution = 3; cu.offset = .016
    o = bpy.data.objects.new("t", cu); bpy.context.collection.objects.link(o); cu.materials.append(mat(c)); bpy.context.view_layer.update(); B = [V(p) for p in o.bound_box]; mid = sum(B, V())/8; o.rotation_euler = (RIGHT, 0, 0); o.location = (-mid.x, -s/2-.034, -mid.y)
FONT = "/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf"
def letters():
    "Three toy blocks, C on top of A and B."
    turned(lambda: block("A", "roomred"), (-.48, -.10, .46), 20); turned(lambda: block("B", "roomblue"), (.46, .10, .46), 6); turned(lambda: block("C", "roommint"), (.0, .02, 1.31), 16)
THINGS = {"room-walk": walk, "room-stretch": stretch, "room-breathe": breathe, "room-tower": floors, "room-pairs": pairs, "room-keepup": keepup, "room-letters": letters}
