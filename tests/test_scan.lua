local Scan=dofile('src/scan.lua')
local function node(classes,props,children)
    local obj=props or {}
    function obj:IsA(name) return classes[name]==true end
    function obj:GetChildren() return children or {} end
    return obj
end
local mesh=node({BasePart=true,MeshPart=true},{Anchored=false,Transparency=1,CanCollide=true,CastShadow=true})
local emitter=node({ParticleEmitter=true},{Enabled=true,Rate=120})
local disabled=node({ParticleEmitter=true},{Enabled=false,Rate=500})
local lamp=node({Light=true},{Enabled=true,Shadows=true})
local sound=node({Sound=true})
local model=node({},nil,{mesh,emitter,disabled,lamp,sound})
local r=Scan.scan({model,mesh,model})
assert(r.total==6,'overlapping roots must not double count')
for _,key in ipairs({'parts','meshes','unanchored','transparentCollision','shadows','emitters','highRate','lights','shadowLights','sounds'}) do assert(r.counts[key]==1,key) end
assert(r.particleRate==120,'ignore disabled emitters')
local base=Scan.snapshot(r); r.counts.parts=9; assert(base.counts.parts==1,'snapshot isolation')
local many={}; for i=1,501 do many[i]=node({Sound=true}) end
local yields=0; local big=Scan.scan(many,function() yields=yields+1 end)
assert(big.counts.sounds==501 and #big.examples.sounds==100 and yields==1,'bounded selection and periodic yield')
assert(Scan.scan({}).total==0,'empty scan')
print('PASS: counts, overlap, disabled emitters, baseline, selection cap, yield and empty scan')
