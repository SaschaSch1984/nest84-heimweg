#!/usr/bin/env python3
"""Independent QA rasterization for capture.gd using local Mesa ES 3, not Godot screen output."""
import argparse
import ctypes as C
import ctypes.util
import functools
import json
import math
import os
from pathlib import Path
import re
import time

import numpy as np
from PIL import Image

os.environ.setdefault("EGL_PLATFORM","surfaceless")
os.environ.setdefault("LIBGL_ALWAYS_SOFTWARE","1")
os.environ.setdefault("LP_NUM_THREADS","4")
os.environ.setdefault("OPENBLAS_NUM_THREADS","1")

I,U,F,P,S=C.c_int,C.c_uint,C.c_float,C.c_void_p,C.c_char_p
egl=C.CDLL("libEGL.so.1")
gl=C.CDLL("libGLESv2.so.2")
def api(lib,name,restype,*args):
    fn=getattr(lib,name)
    fn.restype=restype
    fn.argtypes=args
    return fn
def require(cond):
    if not cond:
        raise RuntimeError("EGL error %x"%api(egl,"eglGetError",I)())
def ints(*args):
    return (I*len(args))(*args)

def context(width,height):
    d=api(egl,"eglGetDisplay",P,P)(None)
    require(d and api(egl,"eglInitialize",I,P,P,P)(d,None,None))
    require(api(egl,"eglBindAPI",I,U)(0x30a0))
    cfg=P()
    n=I()
    opts=ints(0x3033,1,0x3040,0x40,0x3024,8,0x3023,8,0x3022,8,0x3025,24,0x3038)
    require(api(egl,"eglChooseConfig",I,P,P,P,I,P)(d,opts,C.byref(cfg),1,C.byref(n)) and n.value)
    surface=api(egl,"eglCreatePbufferSurface",P,P,P,P)(d,cfg,ints(0x3057,width,0x3056,height,0x3038))
    ctx=api(egl,"eglCreateContext",P,P,P,P,P)(d,cfg,None,ints(0x3098,3,0x3038))
    require(ctx and surface and api(egl,"eglMakeCurrent",I,P,P,P,P)(d,surface,surface,ctx))
    query=api(gl,"glGetString",S,U)
    print("Mesa QA",query(0x1F01).decode(),query(0x1F02).decode(),width,height,flush=True)
    return d

def signatures():
    for key,ret,types in [
        ("Uniform1f",None,[I,F]),("Uniform1i",None,[I,I]),("Uniform3f",None,[I,F,F,F]),
        ("Uniform4f",None,[I,F,F,F,F]),("UniformMatrix4fv",None,[I,I,U,P]),("GetUniformLocation",I,[U,S]),
        ("BufferData",None,[U,C.c_ssize_t,P,U]),("VertexAttribPointer",None,[U,I,U,U,I,P]),
        ("ShaderSource",None,[U,I,P,P]),("TexImage2D",None,[U,I,I,I,I,I,U,U,P]),
        ("ClearColor",None,[F,F,F,F]),("ReadPixels",None,[I,I,I,I,U,U,P]),
        ("PolygonOffset",None,[F,F])]:
        api(gl,"gl"+key,ret,*types)
signatures()
def check():
    err=gl.glGetError()
    if err:raise RuntimeError("GLES error %x"%err)

@functools.cache
def uniform(prog,name):
    return gl.glGetUniformLocation(prog,name.encode())
def matrix(program,key,a):
    value=np.asarray(a.T,dtype="f4",order="C")
    gl.glUniformMatrix4fv(uniform(program,key),1,0,P(value.ctypes.data))
def compile_program(vs,fs):
    prog=gl.glCreateProgram()
    for kind,body in ((0x8B31,vs),(0x8B30,fs)):
        sid=gl.glCreateShader(kind)
        source=S(("#version 300 es\nprecision highp float;\nprecision highp int;\n"+body).encode())
        gl.glShaderSource(sid,1,C.byref(source),None)
        gl.glCompileShader(sid)
        state=I()
        gl.glGetShaderiv(sid,0x8B81,C.byref(state))
        if not state.value:
            msg=C.create_string_buffer(8192)
            gl.glGetShaderInfoLog(sid,len(msg),None,msg)
            raise RuntimeError(msg.value.decode()+"\n"+body)
        gl.glAttachShader(prog,sid)
        gl.glDeleteShader(sid)
    gl.glLinkProgram(prog)
    state=I()
    gl.glGetProgramiv(prog,0x8B82,C.byref(state))
    if not state.value:
        msg=C.create_string_buffer(8192)
        gl.glGetProgramInfoLog(prog,len(msg),None,msg)
        raise RuntimeError(msg.value.decode())
    return prog

def alloc(func):
    var=U()
    func(1,C.byref(var))
    return var.value
def mesh(buffer,info):
    start,*sizes=info
    data=[]
    for i,sz in enumerate(sizes):
        data.append(np.frombuffer(buffer,dtype=("u4" if i==4 else "f4"),offset=start,count=sz//4))
        start+=sz
    vertices,normals,colors,uv,indices=data
    size=len(vertices)//3
    vao=alloc(gl.glGenVertexArrays)
    gl.glBindVertexArray(vao)
    packed=np.ones((size,12),dtype="f4")
    packed[:,:3]=vertices.reshape(-1,3)
    if normals.size:packed[:,3:6]=normals.reshape(-1,3)
    if colors.size:packed[:,6:10]=colors.reshape(-1,4)
    if uv.size:packed[:,10:]=uv.reshape(-1,2)
    else:packed[:,10:]=0
    gl.glBindBuffer(0x8892,alloc(gl.glGenBuffers))
    gl.glBufferData(0x8892,packed.nbytes,P(packed.ctypes.data),0x88E4)
    for slot,n,off in [(0,3,0),(1,3,12),(2,4,24),(3,2,40)]:
        gl.glEnableVertexAttribArray(slot)
        gl.glVertexAttribPointer(slot,n,0x1406,0,48,P(off))
    if indices.size:
        gl.glBindBuffer(0x8893,alloc(gl.glGenBuffers))
        gl.glBufferData(0x8893,indices.nbytes,P(indices.ctypes.data),0x88E4)
    gl.glBindVertexArray(0)
    check()
    return vao,indices.size if indices.size else -size

def shadow_map(res):
    tex=alloc(gl.glGenTextures)
    gl.glBindTexture(0x0DE1,tex)
    gl.glTexImage2D(0x0DE1,0,0x81A6,res,res,0,0x1902,0x1405,None)
    for param,v in [(0x2801,0x2601),(0x2800,0x2601),(0x2802,0x812F),(0x2803,0x812F),(0x884C,0x884E),(0x884D,0x0203)]:
        gl.glTexParameteri(0x0DE1,param,v)
    fbo=alloc(gl.glGenFramebuffers)
    gl.glBindFramebuffer(0x8D40,fbo)
    gl.glFramebufferTexture2D(0x8D40,0x8D00,0x0DE1,tex,0)
    if gl.glCheckFramebufferStatus(0x8D40)!=0x8CD5:raise RuntimeError("shadow framebuffer")
    gl.glBindFramebuffer(0x8D40,0)
    check()
    return fbo,tex

# The game shader bodies are read at runtime from the local project. No second
# authored copy of the face, clothing and wildlife surface logic is maintained.
GAME=Path(__file__).resolve().parents[2]/"game"
SURFACES={"portrait812":"portrait812.gdshader", "tailoring812":"tailoring812.gdshader",
          "look_coat":"wildlife810/look_coat.gdshader","study":"study.gdshader",
          "visual_weather":"forge810/visual_weather.gdshader",
          "people_face":"figures813/people_face.gdshader",
          "people_weave":"figures813/people_weave.gdshader",
          "beasts_mark":"figures813/beasts_mark.gdshader"}
def split_surface(name):
    if name not in SURFACES:return "","","",""
    text=(GAME/SURFACES[name]).read_text()
    text=re.sub(r"//[^\n]*|^\s*(?:shader_type|render_mode)[^;]+;","",text,flags=re.M)
    text=re.sub(r"\bpatch\b","patch813",text)
    text=re.sub(r"(uniform\s+\w+\s+\w+)\s*=[^;]+;",r"\1;",text)
    varying="\n".join(re.findall(r"varying\s+\w+\s+\w+;",text))
    text=re.sub("varying[^;]+;","",text)
    bodies=[]
    for func in ["vertex","fragment"]:
        m=re.search(r"void\s+"+func+r"\s*\(\s*\)\s*\{",text)
        if not m:raise ValueError(name)
        depth=1
        end=m.end()
        while depth:
            if text[end]=="{":depth+=1
            if text[end]=="}":depth-=1
            end+=1
        bodies.append(text[m.end():end-1])
        text=text[:m.start()]+text[end:]
    return varying,text,bodies[0],bodies[1]

BASE="""
#define PI 3.14159265359
#define OUTPUT_IS_SRGB true
uniform vec3 CAMERA_POSITION_WORLD;
uniform mat4 MODEL_MATRIX;
uniform mat4 cameraMatrix;
uniform mat4 lightMatrix;
uniform vec3 sunVector;
uniform float TIME;
uniform float rain813;
uniform vec4 surfaceColor;
"""
VERTEX="""
layout(location=0) in vec3 pos;
layout(location=1) in vec3 norm;
layout(location=2) in vec4 paint;
layout(location=3) in vec2 uv_in;
out vec3 xyz, vnormal;
out vec4 COLOR;
out vec2 UV;
void main(){
    COLOR=paint; UV=uv_in;
    vec3 VERTEX=pos;
    vec3 NORMAL=norm;
    mat3 MODEL_NORMAL_MATRIX=transpose(inverse(mat3(MODEL_MATRIX)));
    { VERTEX_BODY }
    xyz=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vnormal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    gl_Position=cameraMatrix*vec4(xyz,1.);
}
"""
FRAGMENT="""
in vec3 xyz, vnormal;
in vec4 COLOR;
in vec2 UV;
out vec4 fragColor;
uniform highp sampler2DShadow shadeTexture;
float inShade(vec3 n){
    vec4 projected=lightMatrix*vec4(xyz+n*.009,1.);
    vec3 p=.5+.5*projected.xyz;
    vec2 v=abs(p.xy-.5);
    float fade=smoothstep(.417,.50,max(v.x,v.y));
    if(fade>=.99 || p.z<=0. || p.z>=1.)return 1.;
    p.z-=.00016;
    float lit=0.;
    vec2 stepv=1./vec2(textureSize(shadeTexture,0));
    for(int y=-1;y<2;y++)for(int x=-1;x<2;x++)
        lit+=texture(shadeTexture,p+vec3(stepv*vec2(float(x),float(y)),0.));
    return mix(lit/9.,1.,fade);
}
void main(){
    vec3 VIEW=normalize(CAMERA_POSITION_WORLD-xyz);
    vec3 NORMAL=normalize(vnormal);
    if(dot(VIEW,NORMAL)<0.) NORMAL=-NORMAL;
    vec3 VERTEX=xyz-CAMERA_POSITION_WORLD;
    vec3 ALBEDO=COLOR.rgb;
    vec3 EMISSION=vec3(0.);
    float ROUGHNESS=.72, SPECULAR=.27, METALLIC=0.;
    { FRAGMENT_BODY }
    float cameraDistance=length(xyz-CAMERA_POSITION_WORLD);
    ALBEDO*=surfaceColor.rgb;
    float light=inShade(NORMAL);
    float ndl=dot(NORMAL,sunVector);
    float warm=smoothstep(-.17,.88,ndl);
    vec3 haze=mix(vec3(.82,.90,.96),vec3(.57,.68,.78),rain813);
    vec3 ambient=mix(vec3(.615,.608,.675),vec3(.787,.858,.913),NORMAL.y*.5+.5);
    ambient=mix(ambient,vec3(.654,.715,.78),rain813*.79);
    vec3 direct=vec3(.534,.475,.387)*light*warm*(1.-rain813*.79);
    vec3 halfVector=normalize(VIEW+sunVector);
    float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
    vec3 rim=fresnel*(vec3(.055,.058,.068)+.12*ALBEDO);
    float shine=pow(max(0.,dot(NORMAL,halfVector)),mix(85.,8.,ROUGHNESS));
    vec3 spec=mix(vec3(1.),ALBEDO,METALLIC)*shine*(.14+.54*METALLIC)*(SPECULAR+.18*rain813)*light;
    vec3 rgb=ALBEDO*(ambient+direct)+rim+spec+EMISSION;
    rgb=mix(rgb,vec3(dot(rgb,vec3(.28,.61,.11))),rain813*.15);
    float fog=1.-exp(-pow(cameraDistance*mix(.024,.043,rain813),1.85));
    rgb=mix(rgb,haze,clamp(fog,0.,.9));
    fragColor=vec4(clamp(rgb,0.,1.),surfaceColor.a);
}
"""
FALLBACK={
    "solid":"ALBEDO=vec3(1.);",
    "water":"ALBEDO=mix(vec3(.085,.405,.48),vec3(.30,.65,.79),.5+.25*sin(xyz.x*4.+TIME)+.25*sin(xyz.z*5.+xyz.x*3.1-TIME));",
    "leaves":"""
        // A procedural leaf spray substitutes for atlas alpha in the dummy renderer.
        vec2 point=vec2(abs(UV.x-.50),UV.y);
        float edge=max(.08,.486-.215*(1.-point.y));
        float u=point.x/edge;
        float rows=(point.y-u*.205)*6.;
        float sprig=abs(fract(rows)-.5);
        float axis=abs(2.*fract(u*4.9+.17*step(.5,fract(rows)))-1.);
        float d=length(vec2(sprig*2.35,(axis-.46)*2.65));
        if((d>.91 && sprig>.035 && point.x>.013) || u>1. || rows<-.12)discard;
        float sun=.83+.17*sin(floor(rows)*7.15+floor(u*4.9)*4.3);
        ALBEDO=COLOR.rgb*vec3(.93,1.,.98)*sun*(.95+.13*axis);
    """,
    "default":""
}
def shader_for(name):
    if name in SURFACES:return name
    if name in ["river810","land_water"]:return "water"
    if name=="grove_leaves":return "leaves"
    if name=="solid":return name
    return "default"

@functools.cache
def surface(name):
    varying,common,vs,fs=split_surface(name)
    if not fs:fs=FALLBACK[name]
    return compile_program(BASE+varying.replace("varying","out")+common+VERTEX.replace("VERTEX_BODY",vs),
                           BASE+varying.replace("varying","in")+common+FRAGMENT.replace("FRAGMENT_BODY",fs))

SHADOW_VERTEX="""
layout(location=0) in vec3 pos;
uniform mat4 MODEL_MATRIX;
uniform mat4 lightMatrix;
void main(){gl_Position=lightMatrix*MODEL_MATRIX*vec4(pos,1.);}
"""
SHADOW_FRAG="void main(){}"
QUAD_VERTEX="""
out vec2 vUV;
void main(){
    vUV=vec2(float((gl_VertexID<<1)&2),float(gl_VertexID&2));
    gl_Position=vec4(2.*vUV-1.,0.,1.);
}
"""
RAIN_FRAGMENT="""
in vec2 vUV;
out vec4 outColor;
uniform float wind813;
uniform float t813;
uniform float rain813;
float drop(vec2 uv,vec2 scale,float speed) {
    vec2 p=uv*scale;
    p.y+=t813*speed;
    vec2 index=floor(p);
    vec3 n=fract(vec3(index.xyx)*vec3(.1031,.1030,.0973));
    n+=dot(n,n.yzx+33.33);
    vec2 k=fract((n.xx+n.yz)*n.zy);
    vec2 d=abs(fract(p)-vec2(.12+.76*k.x,.15+.7*k.y));
    return (1.-smoothstep(.0,.148,d.x))*(1.-smoothstep(.016,.145,d.y))*(.2+.8*k.y);
}
void main() {
    vec2 uv=vec2(vUV.x+wind813*vUV.y,vUV.y);
    float a=drop(uv,vec2(87.,7.),6.4);
    float b=drop(uv+vec2(.1,.45),vec2(146.,11.),7.8);
    float c=drop(uv+vec2(.16,.27),vec2(198.,14.),8.3);
    outColor=vec4(.77,.866,1.,rain813*(.38*a+.302*b+.245*c));
}
"""
def transform(flat):
    out=np.eye(4,dtype="f4")
    out[:3,:]=np.asarray(flat,dtype="f4").reshape(4,3).T
    return out

def perspective(fov,aspect,near,far):
    d=1./math.tan(fov*.5)
    return np.array([[d/aspect,0,0,0],[0,d,0,0],[0,0,(far+near)/(near-far),2.*far*near/(near-far)],[0,0,-1.,0]],"f4")

def normalized(vec):return np.array(vec)/np.linalg.norm(vec)

def shadow_camera(camera,sun,extent=10.):
    right=normalized(np.cross([0,1,0],sun))
    up=np.cross(sun,right)
    center=camera[:3,3]-camera[:3,2]*5.
    basis=np.array([right/extent,up/extent,-sun/32.],"f4")
    matrix=np.eye(4,dtype="f4")
    matrix[:3,:3]=basis
    matrix[:3,3]=-(basis@center)
    matrix[:2,3]=np.round(matrix[:2,3]*768.)/768.
    return matrix

def param(program,key,val):
    if val is None:val=0
    loc=uniform(program,key)
    if loc<0:return
    if isinstance(val,list):
        if len(val)==3:gl.glUniform3f(loc,*val)
        if len(val)==4:gl.glUniform4f(loc,*val)
    elif key in ["kind","morph","surface_kind","lod","broken","scar","mask","fracture","drape","gear_only","fine","rank","plated"]:
        gl.glUniform1i(loc,int(val))
    elif val is not None:gl.glUniform1f(loc,float(val))

def draw(geometry):
    vao,n=geometry
    gl.glBindVertexArray(vao)
    if n<0:gl.glDrawArrays(4,0,-n)
    else:gl.glDrawElements(4,n,0x1405,None)

class Renderer:
    def __init__(self,source,width,height,ss=1):
        self.src=source
        self.ss=ss
        self.w,self.h=width*ss,height*ss
        self.display=context(self.w,self.h)
        self.catalog=json.loads((source/"catalog.json").read_text())
        self.buffer=np.memmap(source/"meshes.bin",dtype=np.uint8,mode="r")
        self.vbo={}
        self.sun=normalized([-.46,.81,.39])
        self.res=1536
        self.depth_target,self.depth=shadow_map(self.res)
        self.depth_shader=compile_program(SHADOW_VERTEX,SHADOW_FRAG)
        self.rain_shader=compile_program(QUAD_VERTEX,RAIN_FRAGMENT)
        gl.glEnable(0x0B71)
        gl.glDepthFunc(0x0203)
        gl.glBlendFunc(0x0302,0x0303)
        gl.glPolygonOffset(1.3,1.)
        check()

    def frame(self,entry):
        camera=transform(entry["camera"])
        eye=camera[:3,3]
        proj=perspective(entry["fovy"],self.w/self.h,entry["near"],entry["far"])
        mat=proj@np.linalg.inv(camera)
        light=shadow_camera(camera,self.sun)
        rain=float(entry.get("rain",0.))
        time_s=float(entry["time"])
        rows=[]
        for idx,t,(tag,color,options) in entry["rows"]:
            if idx not in self.vbo:self.vbo[idx]=mesh(self.buffer,self.catalog["meshes"][str(idx)])
            prog=surface(shader_for(tag))
            rows.append((self.vbo[idx],transform(t),tag,color,options,prog))

        gl.glBindFramebuffer(0x8D40,self.depth_target)
        gl.glViewport(0,0,self.res,self.res)
        gl.glClear(0x0100)
        gl.glEnable(0x8037)
        gl.glUseProgram(self.depth_shader)
        matrix(self.depth_shader,"lightMatrix",light)
        for geo,t,tag,color,opts,_ in rows:
            if color[3]<.85 or tag in ["land_water","river810","grove_grass","grove_leaves"]:continue
            matrix(self.depth_shader,"MODEL_MATRIX",t)
            draw(geo)
        gl.glDisable(0x8037)
        gl.glBindFramebuffer(0x8D40,0)
        gl.glBindTexture(0x0DE1,self.depth)
        gl.glViewport(0,0,self.w,self.h)
        gl.glClearColor(.75-.18*rain,.88-.20*rain,.99-.21*rain,1.)
        gl.glClear(0x4100)
        check()
        last_prog=-1
        transparent=False
        for geo,t,tag,color,opts,prog in sorted(rows,key=lambda x:(x[3][3]<.999,x[5])):
            if not transparent and color[3]<.999:
                gl.glEnable(0x0BE2)
                gl.glDepthMask(0)
                transparent=True
            if prog!=last_prog:
                gl.glUseProgram(prog)
                matrix(prog,"cameraMatrix",mat)
                matrix(prog,"lightMatrix",light)
                gl.glUniform3f(uniform(prog,"CAMERA_POSITION_WORLD"),*eye)
                gl.glUniform3f(uniform(prog,"sunVector"),*self.sun)
                gl.glUniform1f(uniform(prog,"TIME"),time_s)
                gl.glUniform1f(uniform(prog,"rain813"),rain)
                gl.glUniform1f(uniform(prog,"rain"),rain)
                gl.glUniform1i(uniform(prog,"shadeTexture"),0)
                if tag=="visual_weather":
                    param(prog,"weather",[rain,0.,0.])
                    param(prog,"mud_height",.3)
                elif tag=="people_face":
                    param(prog,"origin_y",.229)
                    param(prog,"fine",True)
                elif tag=="people_weave":
                    param(prog,"dye",[1.,1.,1.])
                    param(prog,"fine",True)
                elif tag=="beasts_mark":
                    param(prog,"coverage",1.)
                elif tag=="look_coat":
                    param(prog,"tint",[1.,1.,1.])
                    param(prog,"head",[0.,0.,0.,1.])
                    param(prog,"side",1.)
                last_prog=prog
            gl.glUniform4f(uniform(prog,"surfaceColor"),*color)
            matrix(prog,"MODEL_MATRIX",t)
            for k,v in opts.items():param(prog,k,v)
            draw(geo)
        if rain>.002:
            gl.glEnable(0x0BE2)
            gl.glDisable(0x0B71)
            gl.glBindVertexArray(0)
            gl.glUseProgram(self.rain_shader)
            param(self.rain_shader,"rain813",rain)
            param(self.rain_shader,"t813",time_s)
            param(self.rain_shader,"wind813",.074+.094*camera[0,0])
            gl.glDrawArrays(4,0,3)
            gl.glEnable(0x0B71)
        gl.glDepthMask(1)
        gl.glDisable(0x0BE2)
        gl.glBindVertexArray(0)
        check()
        rgba=np.empty((self.h,self.w,4),dtype="uint8")
        gl.glReadPixels(0,0,self.w,self.h,0x1908,0x1401,P(rgba.ctypes.data))
        check()
        im=Image.fromarray(np.ascontiguousarray(rgba[::-1,:,:3]))
        if self.ss>1:im=im.resize((self.w//self.ss,self.h//self.ss),Image.Resampling.LANCZOS)
        return im

def run():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("source",type=Path)
    cli.add_argument("--width",type=int)
    cli.add_argument("--height",type=int)
    cli.add_argument("--frames",default=":")
    cli.add_argument("--output",type=Path,required=True)
    cli.add_argument("--ss",type=int,choices=(1,2,3),default=1)
    args=cli.parse_args()
    args.output.mkdir(exist_ok=True,parents=True)
    info=json.loads((args.source/"catalog.json").read_text())
    w=args.width or info["width"]
    h=args.height or info["height"]
    renderer=Renderer(args.source,w,h,args.ss)
    if ":" in args.frames:
        wanted=range(*slice(*(int(v) if v else None for v in args.frames.split(":"))).indices(info["count"]))
    else:wanted=set(map(int,args.frames.split(",")))
    started=time.perf_counter()
    with (args.source/"frames.jsonl").open() as f:
        for i,line in enumerate(f):
            if i not in wanted:continue
            im=renderer.frame(json.loads(line))
            im.save(args.output/("%04d.png"%i),compress_level=2)
            if i%10==0:print("frame",i,"sec",round(time.perf_counter()-started,2),flush=True)
    print("GLES comparison complete",round(time.perf_counter()-started,2),"s")

if __name__=="__main__":run()
