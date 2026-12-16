import bpy as b
from mathutils import Vector as V
from pathlib import Path
out=Path(__file__).resolve().parent
b.ops.wm.open_mainfile(filepath=str(out/'Regalia.blend'))
s=b.context.scene
rot=V((-.29,1,-.19)).to_track_quat('-Z','Y')
for o in list(s.objects):
 i=int(o.name[5:7])-1
 if i<5:o.hide_render=True
 else:o.location=rot@V(([-15,-17,-18][i-5],[15,-7,-34][i-5],0))
for i in range(3):
 b.ops.object.text_add()
 a=b.context.object;a.rotation_euler=rot.to_euler();a.location=rot@V((-27,[24,5,-18][i],35))
 a.data.body=f'0{i+6}';a.data.size=2.3
b.ops.object.camera_add()
cam=b.context.object;s.camera=cam;cam.rotation_euler=rot.to_euler();cam.location=rot@V((0,0,110));cam.data.type='ORTHO';cam.data.ortho_scale=78;cam.data.clip_end=500
s.render.engine='BLENDER_WORKBENCH';sh=s.display.shading;sh.color_type='TEXTURE';sh.show_cavity=True;sh.cavity_type='BOTH'
s.world=b.data.worlds.new('Slate');s.world.color=(.039,.05,.075)
s.view_settings.view_transform='Standard'
s.render.resolution_x=1080;s.render.resolution_y=1440;s.render.resolution_percentage=100
s.render.filepath=str(out/'Regalia.png');b.ops.render.render(write_still=True)
