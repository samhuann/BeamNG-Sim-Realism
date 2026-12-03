-- Capture the configured car once for a solid, collision-free native render object.
local M = {}
local ffi = require('ffi')
if not pcall(ffi.typeof,'gpuPrimitive_t') then require('cdefGpuMesh') end

local function buffers(mesh)
  local function read(count, width, ctype, getter)
    if count == 0 then return nil end
    local data = ffi.new(ctype .. '[?]', count * width)
    assert(getter(mesh, data), 'vehicle mesh read failed')
    return data
  end
  return {v=read(mesh.verticesCount,3,'float',mesh.verticesGet), n=read(mesh.normalsCount,3,'float',mesh.normalsGet),
    uv=read(mesh.uv1Count,2,'float',mesh.uv1Get), ix=read(mesh.indicesCount,1,'unsigned int',mesh.indicesGet),
    nv=mesh.verticesCount, nn=mesh.normalsCount, nu=mesh.uv1Count, ni=mesh.indicesCount}
end

-- GPUMesh uses glTF coordinates for vertex buffers. Flexbody vertices already include vehicle heading.
local function addParts(parts, group, b, names, localRotation, propRotation, propPosition)
  local primitives = ffi.new('gpuPrimitive_t[?]', group.primitivesCount)
  if not b.v or not b.ix or not group:primitivesGet(primitives) then return end
  local function localVector(buf, k)
    local w = vec3(buf[k*3], -buf[k*3+2], buf[k*3+1])
    if propRotation then w = propRotation * w end
    return localRotation * w
  end
  for i=0,group.primitivesCount-1 do
    local prim = primitives[i]
    local primEnd = math.min(prim.startIndex + prim.indexCount, b.ni)
    local j = tonumber(prim.startIndex)
    while j+2 < primEnd do
      -- Keep sections below the engine's 16-bit vertex/index buffer limits.
      local stop = math.min(primEnd, j + 60000)
      local ids,verts,normals,uvs,faces = {},{},{},{},{}
      for k=j,stop-1 do
        local src = tonumber(b.ix[k])
        local dest = ids[src]
        if not dest then
          dest = #verts
          ids[src] = dest
          local v = localVector(b.v,src)
          if propPosition then v = v + propPosition end
          local n = src < b.nn and localVector(b.n,src) or vec3(0,0,1)
          verts[dest+1] = {x=v.x,y=v.y,z=v.z}
          normals[dest+1] = {x=n.x,y=n.y,z=n.z}
          uvs[dest+1] = src < b.nu and {u=b.uv[src*2],v=b.uv[src*2+1]} or {u=0,v=0}
        end
        faces[#faces+1] = {v=dest,n=dest,u=dest}
      end
      parts[#parts+1] = {verts=verts,normals=normals,uvs=uvs,faces=faces,material=names[tonumber(prim.materialId)+1] or 'unmapped_mat'}
      j = stop
    end
  end
end


-- A dynamic TSStatic supports an explicitly collision-free shape independently of its rendering.
-- Cache the configured car in the user temp folder so subsequent attempts can reuse the native shape.
local cacheDir = "/temp/hotlap_ghost_models/"
local serial = 0

local function cachePath(car, materials)
  local data = core_vehicle_manager.getVehicleData(car:getID()) or {}
  local config = data.config or {}
  local keys = {car.JBeam or "", type(car.partConfig) == "string" and car.partConfig or ""}
  for slot, name in pairs((data.vdata or {}).activeParts or config.parts or {}) do
    keys[#keys+1] = tostring(slot) .. "=" .. tostring(name)
  end
  for k, v in pairs(config.vars or {}) do keys[#keys+1] = tostring(k) .. "=" .. tostring(v) end
  for k, v in ipairs(materials) do keys[#keys+1] = "mat" .. k .. "=" .. v end
  table.sort(keys)
  local h = 5381
  for _, key in ipairs(keys) do
    for i = 1, #key do h = (h * 33 + key:byte(i)) % 4294967296 end
    h = (h * 33) % 4294967296
  end
  return cacheDir .. string.format("rival_v1_%08x.dae", h)
end

local function xml(value)
  return (tostring(value):gsub("&","&amp;"):gsub('"',"&quot;"):gsub("<","&lt;"):gsub(">","&gt;"))
end

local function saveShape(path, parts, job, wanted)
  serial = serial + 1
  FS:directoryCreate(cacheDir)
  local tmp = path .. "." .. serial .. ".tmp"
  local f = assert(io.open(tmp, "w"))
  local ok, err = xpcall(function()
    local function put(s) assert(f:write(s)) end
    put([[<?xml version="1.0" encoding="utf-8"?><COLLADA xmlns="http://www.collada.org/2005/11/COLLADASchema" version="1.4.1"><asset><unit name="meter" meter="1"/><up_axis>Z_UP</up_axis></asset>
<library_effects><effect id="fx"><profile_COMMON><technique sid="common"><lambert><diffuse><color>0.65 0.65 0.65 1</color></diffuse></lambert></technique></profile_COMMON></effect></library_effects><library_materials>]])
    local mats = {}
    for i, part in ipairs(parts) do
      local name = part.material
      if not mats[name] then
        local id = "mat" .. i
        mats[name] = id
        put('<material id="'..id..'" name="'..xml(name)..'"><instance_effect url="#fx"/></material>')
      end
    end
    put("</library_materials><library_geometries>")
    local function source(id, items, axes, pack)
      local values = {}
      for i, item in ipairs(items) do values[i] = pack(item) end
      local params = {}
      for a in axes:gmatch(".") do params[#params+1]='<param name="'..a..'" type="float"/>' end
      put(string.format('<source id="%s"><float_array id="%s-a" count="%d">', id,id,#items*#axes))
      put(table.concat(values," "))
      put(string.format('</float_array><technique_common><accessor source="#%s-a" count="%d" stride="%d">%s</accessor></technique_common></source>',id,#items,#axes,table.concat(params)))
    end
    local function xyz(v) return string.format("%.7g %.7g %.7g",v.x,v.y,v.z) end
    local function uv(v) return string.format("%.7g %.7g",v.u,1-v.v) end
    for i, part in ipairs(parts) do
      if not wanted() then return end
      local g = "geom" .. i
      put('<geometry id="'..g..'"><mesh>')
      source(g.."p",part.verts,"XYZ",xyz)
      source(g.."n",part.normals,"XYZ",xyz)
      source(g.."t",part.uvs,"ST",uv)
      put(string.format('<vertices id="%sv"><input semantic="POSITION" source="#%sp"/></vertices><triangles count="%d" material="surface"><input semantic="VERTEX" source="#%sv" offset="0"/><input semantic="NORMAL" source="#%sn" offset="0"/><input semantic="TEXCOORD" source="#%st" offset="0" set="0"/><p>',g,g,#part.faces/3,g,g,g))
      local indices = {}
      for k, face in ipairs(part.faces) do indices[k] = face.v end
      put(table.concat(indices," "))
      put("</p></triangles></mesh></geometry>")
      if i%5 == 0 then job.yield() end
    end
    put('</library_geometries><library_visual_scenes><visual_scene id="Scene">')
    for i, part in ipairs(parts) do
      put(string.format('<node id="n%d" name="section%d_2" type="NODE"><instance_geometry url="#geom%d"><bind_material><technique_common><instance_material symbol="surface" target="#%s"/></technique_common></bind_material></instance_geometry></node>',i,i,i,mats[part.material]))
    end
    put('</visual_scene></library_visual_scenes><scene><instance_visual_scene url="#Scene"/></scene></COLLADA>')
  end,debug.traceback)
  local closed = f:close()
  if ok and closed and wanted() and FS:renameFile(tmp,path) == 0 then return true end
  FS:removeFile(tmp)
  if not ok then error(err) end
  if wanted() then error("could not save replay model") end
  return false
end

local function createVisual(car, path)
  local obj = assert(createObject("TSStatic"))
  local ok, err = pcall(function()
    obj:setField("shapeName",0,path)
    obj:setField("collisionType",0,"None")
    obj:setField("decalType",0,"None")
    obj.dynamic, obj.useInstanceRenderData, obj.canSave = true, true, false
    local color = car:getColorFTable()[1]
    if color then obj:setField("instanceColor",0,string.format("%g %g %g 1",color.r,color.g,color.b)) end
    obj:setPosition(car:getPosition())
    obj:registerObject("hotlapGhost_visual")
    scenetree.MissionGroup:addObject(obj)
  end)
  if not ok then obj:delete(); error(err) end
  return obj
end

function M.capture(car, stillWanted, complete)
  local rotation = quatFromDir(car:getDirectionVector(),car:getDirectionVectorUp()):inversed()
  local names = car:getMaterialNames()
  local path = cachePath(car, names)
  if FS:fileExists(path) then
    local ok, value = pcall(createVisual, car, path)
    if ok then complete(value) else complete(nil,tostring(value)) end
    return
  end
  local snapshot = GPUMesh.bng_getGPUMesh(car:getID())
  if not snapshot then complete(nil,'render mesh unavailable');return end
  core_jobsystem.create(function(job)
    local obj
    local ok,err=xpcall(function()
      for i=1,120 do
        if not stillWanted() then return end
        if snapshot.dataIsReady then break end
        job.sleep(0.025)
      end
      assert(snapshot.dataIsReady,'render mesh timed out')
      local parts, body = {}, buffers(snapshot)
      for i=0,snapshot.flexmeshesCount-1 do
        if not stillWanted() then return end
        addParts(parts,snapshot:flexmeshes(i),body,names,rotation)
        if i%16==15 then job.yield() end
      end
      for i=0,snapshot.propmeshesCount-1 do
        if not stillWanted() then return end
        local prop = snapshot:propmeshes(i)
        addParts(parts,prop,buffers(prop),names,rotation,quat(prop.rotation):inversed(),rotation * vec3(prop.position))
        if i%8==7 then job.yield() end
      end
      assert(#parts>0,'empty vehicle render mesh')
      if not stillWanted() then return end
      if saveShape(path, parts, job, stillWanted) then obj = createVisual(car, path) end
    end,debug.traceback)
    snapshot:free()
    if not ok or not stillWanted() then
      if obj then obj:delete() end
      obj=nil
    end
    if stillWanted() then complete(obj,not ok and tostring(err) or nil) end
  end)
end
return M
