// Offline cc0 prop preparation. Node 22+, npm install --prefix .tools/mesh meshoptimizer@1.3.0
import { MeshoptSimplifier as opt } from '../../.tools/mesh/node_modules/meshoptimizer/meshopt_simplifier.js';
import { readFileSync as read, copyFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { execFileSync } from "node:child_process";
import assert from "node:assert/strict";
const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, "../..");
const limits = JSON.parse(execFileSync("python",["-c","from assets import PROPS;import json;print(json.dumps(PROPS))"],{cwd:here,encoding:"utf8"}));
const source = path.join(root, ".tools/library");
const output = path.join(root, "game/shore/props");
const s = {SCALAR:1,VEC2:2,VEC3:3,VEC4:4};
const types = {5125:Uint32Array,5123:Uint16Array,5121:Uint8Array,5126:Float32Array};
await opt.ready;

function compress(name, target) {
    const dir = path.join(source,name);
    const dest = path.join(output,name);
    const g = JSON.parse(read(path.join(dir,name+".gltf")));
    const buffers = g.buffers.map(b=>read(path.join(dir,b.uri)));
    const parts = [];
    let size = 0;
    const accessors=[],views=[];
    function array(a) {
        const desc=g.accessors[a];
        const v=g.bufferViews[desc.bufferView];
        const b=buffers[v.buffer];
        const dtype=types[desc.componentType];
        const width=s[desc.type];
        assert(!v.byteStride||v.byteStride===width*dtype.BYTES_PER_ELEMENT);
        return new dtype(b.buffer,b.byteOffset+(v.byteOffset||0)+(desc.byteOffset||0),desc.count*width);
    }
    function write(data,type,componentType, pos=false) {
        const byteLength=data.byteLength;
        const view={buffer:0,byteOffset:size,byteLength,target:type==="SCALAR"?34963:34962};
        const a={bufferView:views.length,componentType,type,count:data.length/s[type]};
        if(pos){
            a.min=[Infinity,Infinity,Infinity];a.max=[-Infinity,-Infinity,-Infinity];
            for(let i=0;i<data.length;i++) {
                const k=i%3;
                a.min[k]=Math.min(a.min[k],data[i]);
                a.max[k]=Math.max(a.max[k],data[i]);
            }
        }
        const pad=(4-byteLength%4)%4;
        parts.push(Buffer.from(data.buffer,data.byteOffset,byteLength), Buffer.alloc(pad));
        size+=byteLength+pad;
        views.push(view);
        accessors.push(a);
        return accessors.length-1;
    }
    let before=0,after=0;
    const flora=/tree|shrub|weed|plant|fern|flower/.test(name);
    for(const mat of g.materials) {
        delete mat.extensions;
        if(mat.alphaMode==="BLEND"||mat.alphaMode==="MASK"){
            mat.alphaMode="MASK";mat.alphaCutoff=0.43;mat.doubleSided=true;
        }
        if(mat.pbrMetallicRoughness?.metallicRoughnessTexture&&!mat.occlusionTexture)
            mat.occlusionTexture={...mat.pbrMetallicRoughness.metallicRoughnessTexture,strength:.74};
    }
    for(const m of g.meshes) {
        const total=m.primitives.reduce((v,p)=>v+array(p.indices).length/3,0);
        for(const p of m.primitives) {
            const attr=p.attributes;
            let indices=new Uint32Array(array(p.indices));
            const pos=array(attr.POSITION), uv=array(attr.TEXCOORD_0), normals=array(attr.NORMAL);
            before+=indices.length/3;
            const mat=g.materials[p.material];
            const limit=Math.max(45,Math.floor(target*indices.length/(3*total)));
            if(indices.length>limit*3*1.12) {
                // Preserve UV islands, except on distant micro-leaves where entire cards are culled.
                const leaf=flora&&mat.alphaMode==="MASK";
                const flags=leaf?["Prune"]:["Prune","RegularizeLight"];
                const [out,err]=opt.simplifyWithAttributes(indices,pos,3,uv,2,
                    leaf?[.001,.001]:[.04,.04],null,limit*3,.45,flags);
                if(out.length>=3) indices=out;
            }
            const [remap,n]=opt.compactMesh(indices);
            after+=indices.length/3;
            function compact(data,w) {
                const out=new Float32Array(n*w);
                for(let i=0;i<remap.length;i++)if(remap[i]<n) {
                    for(let j=0;j<w;j++)out[remap[i]*w+j]=data[i*w+j];
                }
                return out;
            }
            p.attributes={
                POSITION:write(compact(pos,3),"VEC3",5126,true),
                NORMAL:write(compact(normals,3),"VEC3",5126),
                TEXCOORD_0:write(compact(uv,2),"VEC2",5126),
            };
            p.indices=n<65536?write(Uint16Array.from(indices),"SCALAR",5123):write(indices,"SCALAR",5125);
        }
    }
    delete g.extensions;delete g.extensionsRequired;delete g.extensionsUsed;
    g.accessors=accessors;g.bufferViews=views;g.buffers=[{byteLength:size,uri:name+".bin"}];
    g.asset.generator="UNDERTOW • Far Shore / meshoptimizer";
    mkdirSync(dest,{recursive:true});
    for(const img of g.images){
        const file=path.basename(img.uri);
        copyFileSync(path.join(dir,img.uri),path.join(dest,file));
        img.uri=file;
    }
    writeFileSync(path.join(dest,name+".bin"),Buffer.concat(parts,size));
    writeFileSync(path.join(dest,name+".gltf"),JSON.stringify(g));
    console.log(name,g.meshes.length,"meshes",before,"=>",after);
}
const args=process.argv.slice(2);
for(const [k,v] of Object.entries(limits)) {
    if(args.length&& !args.includes(k))continue;
    if(!args.length&&existsSync(path.join(output,k,k+".gltf")))continue;
    try {compress(k,v)} catch(e) {console.error("FAILED",k,e.message);process.exitCode=1;}
}
