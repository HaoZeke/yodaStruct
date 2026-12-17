-- Copyright (c) d-SEAMS developers
local dseams = require("dseams")
local path = arg[1] or "input/traj/water-dimer.lammpstrj"
local cloud = dseams.read(path, {all = true})
local edges = dseams.directed_hbonds(cloud, {
  donor_types = {2}, acceptor_types = {2}, h_type = 1,
})
assert(#edges == 1)
assert(edges[1].donor == 11 and edges[1].hydrogen == 12 and edges[1].acceptor == 21)
assert(math.abs(edges[1].d_DA - 2.8) < 1e-12)
assert(math.abs(edges[1].d_AH - 1.8) < 1e-12)
assert(math.abs(edges[1].angle) < 1e-10)
assert(#dseams.directed_hbonds(cloud, {
  donor_types = {2}, acceptor_types = {3}, h_type = 1,
}) == 0)

local lifetime = dseams.hbond_lifetime({max_lag = 2, dt = 0.5})
lifetime:push({edges[1], edges[1]})
lifetime:push({})
lifetime:push(edges)
local curve = lifetime:curve()
assert(#curve.lag_time == 3)
assert(curve.lag_time[1] == 0.0 and curve.lag_time[2] == 0.5 and curve.lag_time[3] == 1.0)
assert(curve.intermittent[1] == 1.0 and curve.intermittent[2] == 0.0 and curve.intermittent[3] == 1.0)
assert(curve.continuous[1] == 1.0 and curve.continuous[2] == 0.0 and curve.continuous[3] == 0.0)
assert(curve.n_origins[1] == 3 and curve.n_origins[2] == 2 and curve.n_origins[3] == 1)
local fit = lifetime:fit()
assert(fit.tau_c_int >= 0.0 and fit.tau_s_int >= 0.0)
assert(not pcall(function() lifetime:push({{donor = 11}}) end))
assert(not pcall(function() lifetime:push({{donor = 11.5, acceptor = 21}}) end))
assert(not pcall(function() dseams.directed_hbonds(cloud, {
  donor_types = {2}, acceptor_types = {2}, h_type = 1, cutoff = 0,
}) end))
assert(not pcall(function() dseams.hbond_lifetime({max_lag = -1, dt = 0.5}) end))
assert(not pcall(function() dseams.hbond_lifetime({max_lag = 1, dt = 0}) end))
assert(not pcall(function() dseams.hbond_lifetime({max_lag = 1, dt = 0.5, origin_stride = 0}) end))

for _, directed in ipairs({true, false}) do
  local acc = dseams.hbond_lifetime({max_lag = 1, dt = 0.5, directed = directed})
  acc:push({{donor = 11, acceptor = 21}})
  acc:push({{donor = 21, acceptor = 11}})
  local c = acc:curve()
  local expected = directed and 0.0 or 1.0
  assert(c.intermittent[2] == expected and c.continuous[2] == expected)
end

local fennel = dofile("src/include/external/fennel/fennel.lua")
local fnl = fennel.dofile("lua/dseams.fnl")
local f_edges = fnl["directed-hbonds"](cloud, {
  donor_types = {2}, acceptor_types = {2}, h_type = 1,
})
assert(#f_edges == 1 and f_edges[1].donor == 11)
local f_lifetime = fnl["hbond-lifetime"]({max_lag = 1, dt = 0.5})
f_lifetime:push(f_edges)
f_lifetime:push({})
assert(f_lifetime:curve().continuous[2] == 0.0)
print("native Lua and Fennel hydrogen-bond geometry and lifetime passed")
