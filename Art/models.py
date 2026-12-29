"""Little metal models of the buildings, as if cast in one piece.  blender -b -P Art/models.py -- [name ...]
Writes Art/icons/model-<name>.png, 320 px, see-through, with the same camera and framing as the icon.
There is no color in them at all: the app turns the greys into copper, silver, gold or porcelain."""
import os, sys, math
import numpy as np
HERE=os.path.dirname(os.path.abspath(__file__))
src=open(os.path.join(HERE,"make-icons.py")).read()
exec(compile(src[:src.index("names=sys.argv")],"make-icons.py","exec"))
MODELS="home tower school bank shop cabin library lab studio gym lighthouse hall castle wheel balloon cafe greenhouse hospital courthouse theater stadium workshop post skyscraper exchange launchpad museum cinema airport teahouse arcade firehouse barn press".split()
DARK={"glass":.27,"clear":.42,"navy":.28,"coal":.26,"ink":.26,"dark":.26,"wood":.46} # set back a little, so that doors and windows can be read
def cast(n):
    "One metal for everything. Where parts meet it is tarnished, like a casting that was polished by hand."
    m=bpy.data.materials.new("cast "+n); m.use_nodes=True; t=m.node_tree; b=t.nodes["Principled BSDF"]; new=t.nodes.new; k=DARK.get(n,.72)
    b.inputs["Metallic"].default_value=1; b.inputs["Roughness"].default_value=.42 if n in("glass","clear") else .28
    a=new("ShaderNodeAmbientOcclusion"); a.inputs["Distance"].default_value=.30; a.samples=12
    r=new("ShaderNodeMapRange"); r.inputs["From Min"].default_value=.25; r.inputs["From Max"].default_value=.95; r.inputs["To Min"].default_value=k*.16; r.inputs["To Max"].default_value=k
    g=new("ShaderNodeNewGeometry"); q=new("ShaderNodeSeparateXYZ"); f=new("ShaderNodeMapRange"); f.interpolation_type="SMOOTHSTEP"; f.inputs["From Max"].default_value=1.5; f.inputs["To Min"].default_value=.55; x=new("ShaderNodeMath"); x.operation="MULTIPLY" # and a little darker toward the foot
    link=t.links.new; link(g.outputs["Position"],q.inputs[0]); link(q.outputs["Z"],f.inputs["Value"]); link(a.outputs["AO"],r.inputs["Value"]); link(r.outputs[0],x.inputs[0]); link(f.outputs[0],x.inputs[1]); link(x.outputs[0],b.inputs["Base Color"]); return m
def room(w):
    "What the metal mirrors: a pale ceiling, a dark line at the horizon and a dim floor that is lighter on the left."
    w.use_nodes=True; t=w.node_tree; new=t.nodes.new; link=t.links.new; bg=t.nodes["Background"]
    g=new("ShaderNodeTexCoord"); s=new("ShaderNodeSeparateXYZ"); link(g.outputs["Generated"],s.inputs[0])
    z=new("ShaderNodeMapRange"); z.inputs["From Min"].default_value=-1; link(s.outputs["Z"],z.inputs["Value"]); r=new("ShaderNodeValToRGB"); e=r.color_ramp.elements
    for k,(p,v) in enumerate(((0,.03),(.26,.065),(.46,.03),(.54,.06),(.67,.55),(.80,1.05),(1,.75))):
        q=e[k] if k<2 else e.new(p); q.position=p; q.color=(v,v,v,1)
    link(z.outputs[0],r.inputs[0]); total=r.outputs[0]
    for d,lo,hi,much in(((-.50,-.80,-.42),.50,1.0,.54),((-.62,-.70,.36),.86,.95,2.2),((.80,-.40,.45),.90,.97,1.3)): # the left of the floor, and two soft windows
        v=new("ShaderNodeVectorMath"); v.operation="DOT_PRODUCT"; v.inputs[1].default_value=Vector(d).normalized(); link(g.outputs["Generated"],v.inputs[0])
        f=new("ShaderNodeMapRange"); f.interpolation_type="SMOOTHSTEP"; f.inputs["From Min"].default_value=lo; f.inputs["From Max"].default_value=hi; f.inputs["To Max"].default_value=much; link(v.outputs["Value"],f.inputs["Value"])
        a=new("ShaderNodeMath"); a.operation="ADD"; link(total,a.inputs[0]); link(f.outputs[0],a.inputs[1]); total=a.outputs[0]
    link(total,bg.inputs[0]); bg.inputs[1].default_value=1
def levels(path, low=.035, high=.975):
    "The whole range, from nearly black to nearly white, in every one of them."
    im=bpy.data.images.load(path); im.colorspace_settings.name="Non-Color"; w,h=im.size; p=np.array(im.pixels[:],np.float32).reshape(h,w,4); g=p[:,:,:3].mean(2); on=p[:,:,3]>.98
    a,b=np.percentile(g[on],(1,98.5)); g=np.clip(low+(g-a)*(high-low)/(b-a),0,1); g*=p[:,:,3]>.002
    im.pixels.foreach_set(np.dstack((g,g,g,p[:,:,3])).astype(np.float32).ravel()); im.filepath_raw=path; im.file_format="PNG"; im.save()
def model(name):
    bpy.ops.wm.read_factory_settings(use_empty=True); mats.clear(); s=bpy.context.scene; s.render.engine="CYCLES"
    p=bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type="METAL"; p.get_devices()
    for d in p.devices: d.use=d.type=="METAL"
    s.cycles.device="GPU"; s.cycles.samples=128; s.cycles.use_denoising=True; s.render.film_transparent=True; s.view_settings.view_transform="Standard"
    s.render.resolution_x=s.render.resolution_y=320; s.render.image_settings.file_format="PNG"; s.render.image_settings.color_mode="RGBA"
    s.world=bpy.data.worlds.new("w"); room(s.world)
    def area(loc,size,power):
        l=bpy.data.lights.new("a","AREA"); l.size=size; l.energy=power; o=bpy.data.objects.new("a",l); s.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector((0,0,.8))-Vector(loc)).to_track_quat("-Z","Y").to_euler()
    area((-3.5,-4,6),2.4,260); area((1,5,5),3,160)
    az,el=math.radians(30),math.radians(27); d=Vector((math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el)))
    c=bpy.data.cameras.new("c"); c.type="ORTHO"; c.ortho_scale=3.1; o=bpy.data.objects.new("c",c); s.collection.objects.link(o); o.location=Vector((0,0,.82))+d*12; o.rotation_euler=(-d).to_track_quat("-Z","Y").to_euler(); s.camera=o
    ALL[name](); metal={}
    for o in bpy.data.objects:
        for q in getattr(o,"material_slots",()):
            if q.material: n=q.material.name.split(".")[0].replace(" indoors",""); metal.setdefault(n,None) or metal.update({n:cast(n)}); q.material=metal[n]
    s.render.filepath=os.path.join(OUT,f"model-{name}.png"); bpy.ops.render.render(write_still=True); levels(s.render.filepath)
for n in (sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else MODELS): model(n)
