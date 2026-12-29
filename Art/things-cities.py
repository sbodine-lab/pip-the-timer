"""One thing from each real city: Chicago, Los Angeles, New York, Nashville and San Francisco. Loaded by make-icons.py, which lends its helpers.
Made like the others: around a ball of size 1 at the middle (0,0,0), Pip facing -y. The tools come from things-more.py and things-presents.py."""
import numpy as np
V = Vector
def lend(name): # the tools of another things file, without running its things
    f = os.path.join(os.path.dirname(os.path.abspath(__file__)), name); g = dict(globals()); exec(compile(open(f).read(), f, "exec"), g); return g
more, gifts = lend("things-more.py"), lend("things-presents.py")
band, visor, special, sweep, around, worn = (more[k] for k in "band visor special sweep around worn".split())
pillow, lathe, at, oval, grid, line, star, pom, donut = (gifts[k] for k in "pillow lathe at oval grid soft star pom donut".split())
C.update(lake=(.40,.65,.89), knitwhite=(.90,.89,.875), starred=(.90,.08,.16), sunband=(.96,.95,.93), sunsetc=(.97,.17,.34), sunseta=(1,.62,.08), verdi=(.43,.69,.61), verdid=(.22,.45,.40), hatcream=(.95,.885,.785), hotpink=(.95,.27,.53), diamond=(.84,.94,1), fogc=(.70,.755,.86), bridgered=(.93,.27,.13))
gifts["LOOK"].update({n: {"Roughness": .7, "Coat Weight": .02, "Specular IOR Level": .25} for n in ("lake", "knitwhite")}); gifts["LOOK"].update(fogc={"Roughness": .9, "Coat Weight": 0, "Specular IOR Level": .15}, verdi={"Roughness": .55, "Coat Weight": .1}, verdid={"Roughness": .6, "Coat Weight": .05}, hatcream={"Roughness": .6, "Coat Weight": .06})

def skyhat():
    "Chicago: the city's flag as a winter hat. Pale blue, white with four red stars, pale blue, white, and a bobble."
    P = line([(.90, .36), (.985, .36, .05), (1.035, .44, .06), (1.03, .82, .2), (.93, 1.05, .25), (.62, 1.27, .3), (.25, 1.35, .1), (0, 1.355)], step=.0125); N = 384; K = 48
    def f(i, j): # small knitted Vs, one column next to the other
        p = P[j]; a = 2*math.pi*i/N; v = abs(((p.y/.075) % 1)-.5)*2; k = min(1, p.x/.5); r = p.x*(1+.013*k*(abs(math.cos(K*a/2))**.7*1.6-1)+.006*k*math.cos(2*math.pi*p.y/.075+(3.0 if math.sin(K*a) > 0 else 0)))
        return (r*math.sin(a), -r*math.cos(a), p.y+.010*k*math.cos(K*a))
    def color(i, j): z = P[j].y; return 0 if z < .50 or .86 <= z < 1.06 else 1
    grid(f, N, len(P), ["lake", "knitwhite"], True, color)
    donut(.985, .070, z=.415, c="lake", k=1.0, n=240, rib=lambda a, b: 1+.06*math.cos(K*a))
    for a in (-39, -13, 13, 39):
        t = math.radians(a); pillow(star(.145, .080, 6, .018), .036, "starred", at((math.sin(t), -math.cos(t), .06), .0, org=around(a, .685, 1.045)), 3)
    pom(0, 0, 1.45, .215, "lake", 130)
def sunny():
    "The peak you can see through: coral where it leaves the band, amber at its edge."
    if "sunny" not in mats:
        m = bpy.data.materials.new("sunny"); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]; g = t.nodes.new("ShaderNodeNewGeometry"); x = t.nodes.new("ShaderNodeSeparateXYZ"); r = t.nodes.new("ShaderNodeMapRange"); c = t.nodes.new("ShaderNodeMix"); c.data_type = "RGBA"
        r.inputs[1].default_value = -.86; r.inputs[2].default_value = -1.36; c.inputs[6].default_value = (*lin(C["sunsetc"]), 1); c.inputs[7].default_value = (*lin(C["sunseta"]), 1)
        t.links.new(g.outputs["Position"], x.inputs[0]); t.links.new(x.outputs["Y"], r.inputs[0]); t.links.new(r.outputs[0], c.inputs[0]); t.links.new(c.outputs[2], b.inputs["Base Color"]); t.links.new(c.outputs[2], b.inputs["Emission Color"])
        for k, v in (("Roughness", .3), ("Coat Weight", .25), ("Coat Roughness", .15), ("Alpha", .70), ("Emission Strength", .18)): b.inputs[k].default_value = v
        mats["sunny"] = m
    return "sunny"
def visorhat():
    "Los Angeles: a white band, a peak like colored glass, and his own head on top."
    z = .69; f = lambda q: math.sqrt(1-q*q); band(z, .22, .095, "sunband", k=3); ring(f(z)+.108, .020, 0, 0, z, "sunsetc", "z")
    R, out, wide, droop, side, ahead, zz = .80, .66, 72, .46, .12, .66, .655; visor(R, out, sunny(), zz, wide, droop, side, .045, ahead); edge = []
    for q in np.linspace(-.995, .995, 41): # a rim along the edge of the peak, so its shape reads on every Pip
        a = q*math.radians(wide); k = 1-abs(q)**2.6; e = out*k**.62; edge.append((R*math.sin(a)+e*math.sin(a)*(1-ahead), -R*math.cos(a)-e*(math.cos(a)*(1-ahead)+ahead), zz-droop*k-side*math.sin(a)**2))
    sweep(edge, .024, "sunband", up=(0, 0, 1), n=160, seg=20)
def liberty():
    "New York: the crown of the statue, seven soft rays above a band of little windows."
    lathe([(.76, .50), (.90, .50, .03), (.90, .575, .03), (.87, .585, .01), (.845, .86, .01), (.875, .87, .015), (.87, .945, .03), (.77, .945, .02), (.76, .55)], "verdi", 192)
    for a in range(-75, 76, 15): t = math.radians(a); pillow(oval(.058, .088, 3), .018, "verdid", at((math.sin(t), -math.cos(t), .09), 0, org=around(a, .72, .858)), 4)
    for k in range(7): # they stand on the front half of the band and open like a fan
        a = math.radians(-75+25*k); b = math.radians(-55.5+18.5*k); D = V((math.sin(b), -.12, math.cos(b))).normalized(); o = V(around(math.degrees(a), .885, .83)); L = [(0, .118), (.22, .098), (.38, .070), (.51, .040)]
        sweep([tuple(o+D*u) for u, q in L], [q for u, q in L], "verdi", (1, .60), up=(0, -1, 0), n=60)
def gem(p, r, c, D=(0, -1, .3)):
    "A small cut stone, with flat sides that catch the light."
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=r, location=p); o = bpy.context.object; o.rotation_euler = (p[0]*7, p[1]*5, p[2]*9); o.data.materials.append(mat(c))
    return o
def rhinestone():
    "Nashville: a cream hat for the stage, with a pink band, a pink edge and stones that sparkle."
    white = special("diamond", C["diamond"], .08, .55, 1, 1, .12)
    def w(x, y, z):
        r = math.hypot(x, y); k = max(0, r-.70)
        if k > 0: return (x*(1-.22*k), y, z+1.35*k**1.35*(x/r)**2-.30*k*(y/r)**2)
        h = max(0, min(1, (z-.80)/.6)); return (x*(1-.26*h*max(0, -y/.6)**1.5), y*.96, z+.05*h-.13*h*math.exp(-(x/.15)**2)-.05*h*math.exp(-((abs(x)-.42)/.10)**2))
    lathe([(0, 1.49), (.47, 1.51, .20), (.655, .74, .10), (1.24, .72, .05), (1.24, .665, .03), (.60, .68)], "hatcream", 200, warp=w)
    edge = [w(1.235*math.sin(a), -1.235*math.cos(a), .695) for a in [2*math.pi*i/48 for i in range(48)]]; sweep(edge, .036, "hotpink", closed=True, up=(0, 0, 1), n=240, seg=20)
    for i in range(48):
        x, y, z = edge[i]
        if i % 3 == 0: gem((x*1.02, y*1.02-.012, z+.025), .060, white)
    lathe([(.655, .755), (.688, .755, .015), (.660, .925, .015), (.62, .925)], "hotpink", 200, warp=lambda x, y, z: (x, y*.97, z))
    for a in range(-90, 91, 18): x, y, z = around(a, .842, .685); gem((x, y*.97, z), .082 if a == 0 else .050, white)

def karl():
    "San Francisco: the fog has settled on his head, and the two towers of the bridge look out of it."
    c = "bridgered"
    for s in (-1, 1):
        x = s*.46; z0, top = .72, 1.62; y = -.10
        for q in (-1, 1):
            box(.105, .15, 1.30-z0, x+q*.135, y, z0, c, .02); box(.085, .125, top-1.28, x+q*.135, y, 1.28, c, .02); box(.115, .155, .045, x+q*.135, y, top-.03, c, .015)
        for z, h in ((1.485, .075), (1.255, .085)): box(.27, .10, h, x, y, z, c, .02)
    top = 1.60; y = -.19 # the cable: high at the towers, low between them, and down into the fog on both sides
    for s in (-1, 1): sweep([(s*.46, y, top), (s*.60, y+.01, 1.36), (s*.74, y+.02, 1.14), (s*.86, y+.03, .90)], .032, c, n=60, seg=16); ball(.045, s*.46, y, top, c)
    sag = lambda x: 1.27+(top-1.27)*(x/.46)**2
    sweep([(x, y, sag(x)) for x in np.linspace(-.46, .46, 9)], .032, c, n=120, seg=16)
    for x in (-.20, 0, .20): rod((x, y, .95), (x, y, sag(x)), .017, c)
    L = [] # puffs in a ring around the head, flat below and heaped up in the middle
    for a, z, r in ((0, .90, .23), (22, .86, .25), (-24, .87, .26), (47, .90, .26), (-50, .90, .27), (74, .86, .27), (-77, .86, .28), (100, .86, .25), (-102, .86, .25), (128, .9, .27), (-128, .9, .27), (180, .9, .28)):
        t = math.radians(a); R = .70; L.append(((R*math.sin(t), -R*math.cos(t), z), r, (1.12, 1.05, .84)))
    L += [((0, 0, .95), .50, (1.35, 1.1, .42)), ((-.30, -.46, 1.08), .21, (1.1, 1, .92)), ((.06, -.50, 1.06), .19, (1.15, 1, .9)), ((.36, -.44, 1.05), .17, (1.1, 1, .9)), ((-.70, -.28, 1.02), .19, (1.1, 1, .9)), ((.72, -.28, 1.00), .18, (1.1, 1, .9)), ((-1.00, -.30, .80), .16, (1.35, 1, .75)), ((1.00, -.30, .82), .15, (1.35, 1, .75)), ((-1.19, -.30, .755), .085, (1.6, 1, .75)), ((1.19, -.30, .79), .08, (1.6, 1, .75))]
    more["blob"]([(*p, r, s) for p, r, s in L], "fogc", .018, 5)

THINGS = {f"wear-{n}": worn(f, *a) for n, f, *a in (("skyhat", skyhat, -4, 7), ("visor", visorhat, -5, 8, 16), ("liberty", liberty, -3, 5), ("rhinestone", rhinestone, -2, 8), ("karl", karl, -3, 4))}
