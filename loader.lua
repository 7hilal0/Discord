-- GitHub -> Roblox model loader
-- Reads a JSON model description from GitHub and builds it in Workspace.
local HttpService = game:GetService("HttpService")

local REPO = "https://raw.githubusercontent.com/7hilal0/discord/"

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
	if p.color then part.Color = Color3.fromRGB(p.color[1], p.color[2], p.color[3]) end
	if p.material then part.Material = Enum.Material[p.material] end
	if p.transparency then part.Transparency = p.transparency end
	part.Anchored = p.anchored ~= false
	part.Parent = parent
	return part
end

local function load(path, ref)
	local url = REPO .. (ref or "main") .. "/" .. path
	local data = HttpService:JSONDecode(HttpService:GetAsync(url, true))
	local old = workspace:FindFirstChild(data.name)
	if old then old:Destroy() end
	local model = Instance.new("Model")
	model.Name = data.name
	for _, p in ipairs(data.parts) do
		buildPart(p, model)
	end
	model.Parent = workspace
	return model
end

return load
