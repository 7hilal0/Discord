-- GitHub -> Roblox model loader
-- Reads a JSON model description from GitHub and builds it in Workspace.
-- Supports: parts, surfaceGuis (drawn with frames), billboard text, clickDetector,
-- and scripts (Luau source files in the repo; needs Studio command bar / plugin to set Source).
local HttpService = game:GetService("HttpService")

local REPO = "https://raw.githubusercontent.com/7hilal0/discord/"

local function rgb(c) return Color3.fromRGB(c[1], c[2], c[3]) end

local function fetch(path, ref)
	return HttpService:GetAsync(REPO .. (ref or "main") .. "/" .. path, true)
end

local function buildFrame(f, parent)
	local fr = Instance.new("Frame")
	fr.AnchorPoint = Vector2.new(0.5, 0.5)
	fr.Size = UDim2.fromOffset(f.size[1], f.size[2])
	local p = f.pos or {0, 0}
	fr.Position = UDim2.new(0.5, p[1], 0.5, p[2])
	fr.Rotation = f.rot or 0
	fr.BorderSizePixel = 0
	fr.BackgroundColor3 = f.color and rgb(f.color) or Color3.new(1, 1, 1)
	if f.invisible then fr.BackgroundTransparency = 1 end
	if f.round ~= nil then
		local c = Instance.new("UICorner")
		c.CornerRadius = (f.round == true) and UDim.new(0.5, 0) or UDim.new(0, f.round)
		c.Parent = fr
	end
	fr.Parent = parent
	for _, child in ipairs(f.children or {}) do buildFrame(child, fr) end
end

local function buildPart(p, parent)
	local part = Instance.new("Part")
	part.Name = p.name or "Part"
	if p.shape then part.Shape = Enum.PartType[p.shape] end
	local s = p.size or {4, 4, 4}
	part.Size = Vector3.new(s[1], s[2], s[3])
	local pos = p.position or {0, 0, 0}
	local r = p.rotation or {0, 0, 0}
	part.CFrame = CFrame.new(pos[1], pos[2], pos[3])
		* CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
	if p.color then part.Color = rgb(p.color) end
	if p.material then part.Material = Enum.Material[p.material] end
	if p.transparency then part.Transparency = p.transparency end
	if p.reflectance then part.Reflectance = p.reflectance end
	part.Anchored = p.anchored ~= false

	for _, g in ipairs(p.surfaceGuis or {}) do
		local sg = Instance.new("SurfaceGui")
		sg.Name = g.name or "SurfaceGui"
		sg.Face = Enum.NormalId[g.face]
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		local cv = g.canvas or {200, 200}
		sg.CanvasSize = Vector2.new(cv[1], cv[2])
		sg.LightInfluence = 0
		sg.Parent = part
		for _, f in ipairs(g.frames or {}) do buildFrame(f, sg) end
	end

	if p.clickDetector then
		local cd = Instance.new("ClickDetector")
		cd.MaxActivationDistance = p.clickDetector.maxDistance or 32
		cd.Parent = part
	end

	part.Parent = parent

	if p.billboard then
		local b = p.billboard
		local bb = Instance.new("BillboardGui")
		bb.Name = b.name or "Billboard"
		local sz = b.size or {200, 50}
		bb.Size = UDim2.fromOffset(sz[1], sz[2])
		local o = b.offset or {0, 3, 0}
		bb.StudsOffsetWorldSpace = Vector3.new(o[1], o[2], o[3])
		bb.AlwaysOnTop = true
		bb.Adornee = part
		local t = Instance.new("TextLabel")
		t.Name = "Text"
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Text = b.text or ""
		t.TextScaled = true
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = Color3.new(1, 1, 1)
		t.TextStrokeTransparency = 0.3
		t.Parent = bb
		bb.Parent = parent
	end
	return part
end

local function load(path, ref)
	local data = HttpService:JSONDecode(fetch(path, ref))
	local old = workspace:FindFirstChild(data.name)
	if old then old:Destroy() end
	local model = Instance.new("Model")
	model.Name = data.name
	for _, p in ipairs(data.parts) do
		buildPart(p, model)
	end
	if data.primaryPart then model.PrimaryPart = model:FindFirstChild(data.primaryPart) end
	for _, s in ipairs(data.scripts or {}) do
		local sc = Instance.new("Script")
		sc.Name = s.name or "Script"
		local ok, err = pcall(function() sc.Source = fetch(s.source, ref) end)
		if ok then
			sc.Parent = model
		else
			warn("GitHubLoader: could not set script source for " .. sc.Name .. " (run the loader from Studio's command bar): " .. tostring(err))
		end
	end
	model.Parent = workspace
	return model
end

return load
