-- SkyIslands builder: floating sky islands with river, waterfalls, crystals,
-- trees, rope bridges, a portal and a sea of clouds.
-- Usage (Studio command bar / MCP): require(ModuleScript)()  -- clears Workspace first
return function()
	local T = workspace.Terrain
	local M = Enum.Material
	local R = Random.new(7)
	local TOP = 100
	local UP = Vector3.yAxis

	-- 1) clear the world --------------------------------------------------
	for _, c in ipairs(workspace:GetChildren()) do
		if not (c:IsA("Terrain") or c:IsA("Camera") or c:IsA("SpawnLocation")) then
			pcall(function() c:Destroy() end)
		end
	end
	T:Clear()

	local root = Instance.new("Model")
	root.Name = "SkyIslands"
	root.Parent = workspace
	local function folder(n)
		local f = Instance.new("Folder"); f.Name = n; f.Parent = root; return f
	end
	local fTrees, fCry, fBr, fFalls, fMisc, fClouds =
		folder("Trees"), folder("Crystals"), folder("Bridges"), folder("Waterfalls"), folder("Details"), folder("Clouds")

	local function part(props, parent)
		local p = Instance.new("Part")
		p.Anchored = true
		p.Locked = true -- so a stray touch in Studio can't drag it off the island
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		for k, v in pairs(props) do p[k] = v end
		p.Parent = parent
		return p
	end

	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { T }
	local function ground(x, z)
		local r = workspace:Raycast(Vector3.new(x, 600, z), Vector3.new(0, -900, 0), rp)
		if r then return r.Position, r.Material end
	end

	-- 2) terrain shapes ---------------------------------------------------
	local function island(cx, top, cz, r, depthMul)
		local depth = r * (depthMul or 1.1)
		local layers = math.max(3, math.floor(depth / 6))
		for i = 0, layers do
			local t = i / layers
			local rad = r * (1 - t) ^ 0.75 + R:NextNumber(-2, 2)
			if rad < 3 then break end
			local ox = R:NextNumber(-0.1, 0.1) * r * t
			local oz = R:NextNumber(-0.1, 0.1) * r * t
			T:FillCylinder(CFrame.new(cx + ox, top - 6 - t * depth, cz + oz), 8, rad, (i % 3 == 0) and M.Slate or M.Rock)
		end
		for _ = 1, math.floor(r / 3) do
			local a = R:NextNumber(0, math.pi * 2)
			local drop = R:NextNumber(0, depth * 0.5)
			local d = r * R:NextNumber(0.85, 1.0) * (1 - drop / depth * 0.6)
			T:FillBall(Vector3.new(cx + math.cos(a) * d, top - 6 - drop, cz + math.sin(a) * d), r * 0.1 + R:NextNumber(1, 4), M.Rock)
		end
		T:FillCylinder(CFrame.new(cx, top - 6, cz), 4, r, M.Rock)
		T:FillCylinder(CFrame.new(cx, top - 2, cz), 4, r, M.Grass)
	end

	local function plateau(cx, cz, base, r, h)
		T:FillCylinder(CFrame.new(cx, base + h / 2 - 4, cz), h + 4, r, M.Rock)
		for _ = 1, math.floor(r / 2.5) do
			local a = R:NextNumber(0, math.pi * 2)
			local d = r * R:NextNumber(0.85, 1)
			T:FillBall(Vector3.new(cx + math.cos(a) * d, base + R:NextNumber(0, h - 3), cz + math.sin(a) * d), R:NextNumber(3, 5.5), M.Rock)
		end
		T:FillCylinder(CFrame.new(cx, base + h - 1.5, cz), 3, r - 1, M.Grass)
	end

	local function arch(c, yaw, span, h, r)
		local right = CFrame.Angles(0, yaw, 0).RightVector
		for i = 0, 18 do
			local a = math.pi * i / 18
			T:FillBall(c + right * (math.cos(a) * span / 2) + UP * (math.sin(a) * h), r, M.Rock)
		end
		T:FillBall(c + UP * (h + r * 0.5), r * 0.8, M.Grass)
	end

	-- main landmass (three overlapping lobes)
	island(-45, TOP, 5, 72, 1.15)
	island(45, TOP, -5, 72, 1.15)
	island(0, TOP, 0, 60, 1.3)
	-- side islands
	island(-145, TOP - 6, 60, 20, 1.3)
	island(140, TOP - 8, 55, 20, 1.3)

	-- terraces and rock arches
	plateau(-70, -25, TOP, 30, 14)
	plateau(-82, -38, TOP + 14, 15, 14)
	arch(Vector3.new(-64, TOP + 14, -14), 0.5, 18, 14, 3.5)
	plateau(82, -35, TOP, 26, 12)
	arch(Vector3.new(88, TOP + 12, -42), -0.4, 18, 13, 3.5)

	-- river through the middle
	local W = 18
	local river = { {-2, -50}, {8, -30}, {-6, -4}, {10, 25}, {4, 60} }
	local function carveSeg(a, b, water)
		local pa, pb = Vector3.new(a[1], 0, a[2]), Vector3.new(b[1], 0, b[2])
		local mid, len = (pa + pb) / 2, (pb - pa).Magnitude
		local look = CFrame.lookAt(mid, pb)
		T:FillBlock(look + UP * (TOP + 9.5), Vector3.new(W, 33, len), M.Air)
		if water then T:FillBlock(look + UP * (TOP - 4.5), Vector3.new(W, 5, len), M.Water) end
	end
	for i = 1, #river do
		local p = river[i]
		T:FillCylinder(CFrame.new(p[1], TOP + 9.5, p[2]), 33, W / 2, M.Air)
	end
	for i = 1, #river - 1 do carveSeg(river[i], river[i + 1], true) end
	carveSeg({4, 60}, {4, 78}, false) -- notch in the front cliff
	for i = 1, #river do
		local p = river[i]
		T:FillCylinder(CFrame.new(p[1], TOP - 4.5, p[2]), 5, W / 2, M.Water)
	end
	-- spring at the river source
	T:FillBall(Vector3.new(-4, TOP, -60), 7, M.Rock)

	-- pond under the east terrace
	T:FillCylinder(CFrame.new(60, TOP + 9.5, -6), 33, 9, M.Air)
	T:FillCylinder(CFrame.new(60, TOP - 4.5, -6), 5, 9, M.Water)

	-- distant floating rocks
	for _ = 1, 14 do
		local a, d = R:NextNumber(0, math.pi * 2), R:NextNumber(210, 320)
		island(math.cos(a) * d, TOP + R:NextNumber(-40, 60), math.sin(a) * d, R:NextNumber(5, 13), 1.4)
	end
	for _ = 1, 18 do
		local a, d = R:NextNumber(0, math.pi * 2), R:NextNumber(95, 160)
		T:FillBall(Vector3.new(math.cos(a) * d, TOP + R:NextNumber(-35, 15), math.sin(a) * d), R:NextNumber(1.5, 4), M.Rock)
	end

	-- dirt paths
	local function path(pts)
		for i = 1, #pts - 1 do
			local pa, pb = Vector3.new(pts[i][1], 0, pts[i][2]), Vector3.new(pts[i + 1][1], 0, pts[i + 1][2])
			local mid, len = (pa + pb) / 2, (pb - pa).Magnitude
			T:FillBlock(CFrame.lookAt(mid, pb) + UP * (TOP - 2), Vector3.new(7, 4.5, len + 6), M.Ground)
		end
	end
	path({ {-102, 37}, {-75, 25}, {-45, 12}, {-20, 0} })
	path({ {12, 2}, {26, 15}, {42, 28}, {75, 35}, {100, 31} })
	path({ {-45, 12}, {-36, -6} })
	path({ {-145, 60}, {-131, 52} })
	path({ {126, 46}, {140, 55} })

	-- boulders on the grass and river banks
	task.wait(0.5)
	for _ = 1, 22 do
		local pos, mat = ground(R:NextNumber(-110, 110), R:NextNumber(-70, 70))
		if pos and mat == M.Grass then T:FillBall(pos - UP, R:NextNumber(2.5, 4.5), M.Rock) end
	end
	for i = 1, #river do
		local p = river[i]
		for s = -1, 1, 2 do
			T:FillBall(Vector3.new(p[1] + s * (W / 2 + 2), TOP - 1, p[2] + R:NextNumber(-4, 4)), R:NextNumber(2, 3.5), M.Rock)
		end
	end
	T:FillBall(Vector3.new(4, TOP - 3, 40), 2.5, M.Rock)
	T:FillBall(Vector3.new(-1, TOP - 3, -18), 2.2, M.Rock)

	-- let the new terrain register before raycasting onto it
	task.wait(0.5)
	local tries0 = 0
	while not ground(-45, 5) and tries0 < 20 do task.wait(0.25); tries0 += 1 end

	-- 3) parts --------------------------------------------------------------
	local WOOD = Color3.fromRGB(140, 95, 55)

	local function waterfall(top, width, height, facing)
		local cf = CFrame.lookAt(top, top + facing)
		local w = part({ Name = "Waterfall", Size = Vector3.new(width, height, 1.5), CFrame = cf * CFrame.new(0, -height / 2, 0),
			Color = Color3.fromRGB(165, 212, 240), Material = M.SmoothPlastic, Transparency = 0.3,
			CanCollide = false, CastShadow = false }, fFalls)
		part({ Name = "Foam", Size = Vector3.new(width * 0.7, height, 0.5), CFrame = cf * CFrame.new(0, -height / 2, -1),
			Color = Color3.fromRGB(240, 250, 255), Material = M.Neon, Transparency = 0.55,
			CanCollide = false, CastShadow = false }, fFalls)
		for _, y in ipairs({ height / 2 - 1, -height / 2 + 2 }) do
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(0, y, 0)
			att.Parent = w
			local pe = Instance.new("ParticleEmitter")
			pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
			pe.Color = ColorSequence.new(Color3.new(1, 1, 1))
			pe.Size = NumberSequence.new(width * 0.25, width * 0.6)
			pe.Transparency = NumberSequence.new(0.5, 1)
			pe.Lifetime = NumberRange.new(1, 2)
			pe.Rate = 18
			pe.Speed = NumberRange.new(2, 5)
			pe.SpreadAngle = Vector2.new(70, 70)
			pe.Parent = att
		end
	end
	waterfall(Vector3.new(4, TOP - 3, 64), 16, 150, Vector3.zAxis)
	do -- east terrace into the pond
		local c, dir = Vector3.new(82, 0, -35), Vector3.new(-0.594, 0, 0.804)
		waterfall(c + dir * 25 + UP * (TOP + 11), 6, 15, dir)
	end

	local function tree(pos, scale)
		scale = scale or 1
		local h = R:NextNumber(10, 16) * scale
		part({ Name = "Trunk", Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 2.2 * scale, 2.2 * scale),
			CFrame = CFrame.new(pos + UP * (h / 2 - 0.5)) * CFrame.Angles(0, 0, math.rad(90)),
			Color = Color3.fromRGB(110, 75, 45), Material = M.Wood }, fTrees)
		local greens = { Color3.fromRGB(75, 151, 60), Color3.fromRGB(95, 170, 70), Color3.fromRGB(60, 130, 50) }
		for i = 1, 4 do
			local s = R:NextNumber(7, 11) * scale
			local off = (i == 1) and Vector3.new(0, 3, 0)
				or Vector3.new(R:NextNumber(-3.5, 3.5), R:NextNumber(-1, 2), R:NextNumber(-3.5, 3.5)) * scale
			part({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s),
				CFrame = CFrame.new(pos + UP * h + off), Color = greens[R:NextInteger(1, 3)], Material = M.Grass }, fTrees)
		end
	end

	local function crystals(pos, purple)
		local col = purple and Color3.fromRGB(190, 120, 255) or Color3.fromRGB(120, 220, 255)
		for i = 1, R:NextInteger(3, 5) do
			local h = (i == 1) and R:NextNumber(7, 10) or R:NextNumber(3.5, 7)
			local p = part({ Name = "Crystal", Size = Vector3.new(1.6, h, 1.6),
				CFrame = CFrame.new(pos + Vector3.new(R:NextNumber(-1.5, 1.5), h / 2 - 0.8, R:NextNumber(-1.5, 1.5)))
					* CFrame.Angles(math.rad(R:NextNumber(-25, 25)), math.rad(R:NextNumber(0, 90)), math.rad(R:NextNumber(-25, 25))),
				Color = col, Material = M.Neon, Transparency = 0.15, CastShadow = false }, fCry)
			if i == 1 then
				local l = Instance.new("PointLight"); l.Color = col; l.Range = 16; l.Brightness = 2; l.Parent = p
			end
		end
	end

	local function ropeBridge(p1, p2, sag, name)
		local model = Instance.new("Model"); model.Name = name; model.Parent = fBr
		local flat = Vector3.new(p2.X - p1.X, 0, p2.Z - p1.Z).Unit
		local right = flat:Cross(UP)
		local BW = 6
		local function at(t) return p1:Lerp(p2, t) - UP * (sag * math.sin(math.pi * t)) end
		local n = math.floor((p2 - p1).Magnitude / 1.4)
		for i = 0, n do
			local t = i / n
			local p = at(t)
			local tan = at(math.min(1, t + 0.02)) - at(math.max(0, t - 0.02))
			part({ Name = "Plank", Size = Vector3.new(BW, 0.4, 1.1), CFrame = CFrame.lookAt(p, p + tan),
				Color = WOOD, Material = M.WoodPlanks }, model)
		end
		for _, s in ipairs({ -1, 1 }) do
			for k = 0, 9 do
				local a = at(k / 10) + right * s * BW / 2 + UP * 2.6
				local b = at((k + 1) / 10) + right * s * BW / 2 + UP * 2.6
				part({ Name = "Rope", Size = Vector3.new(0.25, 0.25, (b - a).Magnitude),
					CFrame = CFrame.lookAt((a + b) / 2, b), Color = Color3.fromRGB(170, 140, 95), Material = M.Fabric, CanCollide = false }, model)
			end
			for _, e in ipairs({ p1, p2 }) do
				part({ Name = "Post", Size = Vector3.new(0.8, 5, 0.8), CFrame = CFrame.new(e + right * s * BW / 2 + UP * 1.5),
					Color = WOOD, Material = M.Wood }, model)
			end
		end
	end

	-- bridges
	local a1 = ground(-100, 36); local b1 = ground(-131, 52)
	if a1 and b1 then ropeBridge(a1 + UP * 0.3, b1 + UP * 0.3, 3, "WestBridge") end
	local a2 = ground(100, 31); local b2 = ground(126, 46)
	if a2 and b2 then ropeBridge(a2 + UP * 0.3, b2 + UP * 0.3, 3, "EastBridge") end
	ropeBridge(Vector3.new(-17, TOP + 0.5, -1), Vector3.new(11, TOP + 0.5, 2), -2, "RiverBridge")

	-- steps up to the west terrace
	do
		local c, dir = Vector3.new(-70, 0, -25), Vector3.new(70, 0, 25).Unit
		local a, b = c + dir * 40, c + dir * 27
		local y0, y1 = TOP, TOP + 14
		local n = 9
		local d = (b - a).Magnitude / n
		local step = (b - a).Unit
		for i = 1, n do
			local top = y0 + (y1 - y0) * i / n
			local p = a + step * (d * (i - 0.5))
			local hgt = top - (y0 - 3)
			local ctr = Vector3.new(p.X, y0 - 3 + hgt / 2, p.Z)
			part({ Name = "Step", Size = Vector3.new(7, hgt, d + 0.2), CFrame = CFrame.lookAt(ctr, ctr + step),
				Color = Color3.fromRGB(140, 135, 125), Material = M.Slate }, fMisc)
		end
	end

	-- portal
	do
		local g = ground(42, 28) or Vector3.new(42, TOP, 28)
		local base = g + UP * 0.4
		local portal = Instance.new("Model"); portal.Name = "Portal"; portal.Parent = root
		local function disk(d, hgt, col, mat, tr, y)
			return part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(hgt, d, d),
				CFrame = CFrame.new(base + UP * (y or 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Color = col, Material = mat, Transparency = tr or 0 }, portal)
		end
		disk(26, 1.2, Color3.fromRGB(150, 150, 155), M.Slate)
		disk(20, 1.3, Color3.fromRGB(110, 220, 255), M.Neon, 0.1)
		disk(16, 1.4, Color3.fromRGB(150, 150, 155), M.Slate)
		local glow = disk(9, 1.5, Color3.fromRGB(150, 235, 255), M.Neon, 0.3)
		local beam = disk(16, 30, Color3.fromRGB(140, 225, 255), M.Neon, 0.88, 15)
		beam.CanCollide = false; beam.CastShadow = false
		local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(140, 225, 255); l.Range = 30; l.Brightness = 3; l.Parent = glow
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		pe.Color = ColorSequence.new(Color3.fromRGB(160, 235, 255))
		pe.Size = NumberSequence.new(0.6, 0)
		pe.Lifetime = NumberRange.new(2, 3)
		pe.Rate = 25
		pe.Speed = NumberRange.new(4, 7)
		pe.EmissionDirection = Enum.NormalId.Right -- local X = world up for the rotated cylinder
		pe.SpreadAngle = Vector2.new(15, 15)
		pe.LightEmission = 1
		pe.Parent = glow
	end

	-- crystals
	for _, c in ipairs({
		{ -50, -42, false }, { -95, -20, true }, { -60, -5, false }, { -88, -48, false },
		{ 66, -18, false }, { 100, -45, true }, { -12, -58, false }, { 30, -40, true },
		{ -80, 35, false }, { 75, 45, false }, { 18, 50, true },
	}) do
		local g = ground(c[1], c[2])
		if g then crystals(g, c[3]) end
	end

	-- trees
	local placed = {}
	local function free(p, minD)
		for _, q in ipairs(placed) do if (q - p).Magnitude < minD then return false end end
		return true
	end
	local avoid = { Vector3.new(42, TOP, 28), Vector3.new(-30, TOP, 30) }
	local tries, count = 0, 0
	while count < 26 and tries < 600 do
		tries += 1
		local x, z = R:NextNumber(-112, 112), R:NextNumber(-72, 72)
		local g, mat = ground(x, z)
		if g and mat == M.Grass and g.Y > TOP - 3 and free(g, 16) then
			local ok = true
			for _, v in ipairs(avoid) do if (Vector3.new(v.X, g.Y, v.Z) - g).Magnitude < 18 then ok = false end end
			for _, o in ipairs({ {8, 0}, {-8, 0}, {0, 8}, {0, -8} }) do
				local _, m2 = ground(x + o[1], z + o[2])
				if m2 == M.Water or m2 == M.Ground then ok = false end
			end
			if ok then table.insert(placed, g); tree(g); count += 1 end
		end
	end
	for _, xz in ipairs({ {-150, 64}, {-140, 54}, {145, 60}, {135, 50} }) do
		local g, mat = ground(xz[1], xz[2])
		if g and mat ~= M.Water then tree(g, 0.85) end
	end

	-- sea of clouds below
	for _ = 1, 60 do
		local a, d = R:NextNumber(0, math.pi * 2), R:NextNumber(0, 380)
		local s = R:NextNumber(50, 110)
		part({ Name = "Cloud", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s),
			CFrame = CFrame.new(math.cos(a) * d, TOP - 175 + R:NextNumber(-15, 15), math.sin(a) * d),
			Color = Color3.fromRGB(250, 250, 255), Material = M.SmoothPlastic, Transparency = 0.05,
			CanCollide = false, CastShadow = false }, fClouds)
	end

	-- 4) spawn, water and sky ------------------------------------------------
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if not spawn then
		spawn = Instance.new("SpawnLocation"); spawn.Anchored = true; spawn.Parent = workspace
	end
	local sg = ground(-30, 30) or Vector3.new(-30, TOP, 30)
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = CFrame.new(sg + UP * 0.6)
	spawn.Transparency = 1
	spawn.CanCollide = false
	for _, d in ipairs(spawn:GetChildren()) do if d:IsA("Decal") then d:Destroy() end end

	T.Decoration = true
	T.WaterColor = Color3.fromRGB(60, 165, 205)
	T.WaterTransparency = 0.45
	T.WaterWaveSize = 0.12
	T.WaterReflectance = 0.6
	T:SetMaterialColor(M.Grass, Color3.fromRGB(106, 170, 70))
	T:SetMaterialColor(M.Rock, Color3.fromRGB(128, 122, 112))
	T:SetMaterialColor(M.Ground, Color3.fromRGB(170, 130, 85))

	local L = game:GetService("Lighting")
	L.ClockTime = 15
	L.Brightness = 3
	L.OutdoorAmbient = Color3.fromRGB(150, 160, 180)
	L.Ambient = Color3.fromRGB(90, 90, 100)
	local function get(cls, parent)
		return parent:FindFirstChildOfClass(cls) or Instance.new(cls, parent)
	end
	local atm = get("Atmosphere", L)
	atm.Density = 0.28; atm.Offset = 0.1; atm.Haze = 1.2; atm.Glare = 0.3
	atm.Color = Color3.fromRGB(200, 225, 255); atm.Decay = Color3.fromRGB(150, 180, 220)
	local cl = get("Clouds", T)
	cl.Cover = 0.55; cl.Density = 0.6
	local bloom = get("BloomEffect", L)
	bloom.Intensity = 0.6; bloom.Size = 30; bloom.Threshold = 1.6
	get("SunRaysEffect", L).Intensity = 0.08

	return root
end
