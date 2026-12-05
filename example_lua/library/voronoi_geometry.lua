-- Copyright (c) d-SEAMS developers
local dseams = require("dseams")
local path = arg[1] or "input/traj/voronoi-one.lammpstrj"
local cloud = dseams.read(path, {all = true})
local cells = dseams.voronoi(cloud)
assert(#cells.volumes == 1 and math.abs(cells.volumes[1] - 27.0) < 1e-12)
assert(math.abs(cells.surface_areas[1] - 54.0) < 1e-12)
assert(cells.site_offsets[1] == 0 and cells.site_offsets[2] == 6)
assert(#cells.face_areas == 6 and #cells.shifts == 6 and #cells.vertex_offsets == 24)
local expected = {["-1,0,0"]=true, ["1,0,0"]=true, ["0,-1,0"]=true,
                  ["0,1,0"]=true, ["0,0,-1"]=true, ["0,0,1"]=true}
for i = 1, 6 do
  assert(math.abs(cells.face_areas[i] - 9.0) < 1e-12)
  assert(cells.neighbours[i] == 1)
  local key = table.concat(cells.shifts[i], ",")
  assert(expected[key])
  expected[key] = nil
  assert(cells.face_offsets[i] == (i - 1) * 4)
end
assert(next(expected) == nil)
assert(cells.face_offsets[7] == 24)
for _, vertex in ipairs(cells.vertex_offsets) do
  assert(#vertex == 3)
  for _, x in ipairs(vertex) do assert(math.abs(x) <= 1.5 + 1e-12) end
end
assert(not pcall(function() dseams.voronoi(cloud, {seed_radius = -1}) end))
local fennel = dofile("src/include/external/fennel/fennel.lua")
local fnl = fennel.dofile("lua/dseams.fnl")
assert(math.abs(fnl.voronoi(cloud).volumes[1] - 27) < 1e-12)
print("native Lua and Fennel periodic Voronoi geometry passed")
