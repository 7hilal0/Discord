-- WeaponDice builder: a dice button at the top of every player's screen.
-- Tapping it rolls 1-6 and gives the player one of 6 weapons.
-- Usage: require(ModuleScript)()
return function()
	local RS = game:GetService("ReplicatedStorage")
	local SS = game:GetService("ServerStorage")
	local SSS = game:GetService("ServerScriptService")
	local SG = game:GetService("StarterGui")

	for _, pair in ipairs({ { RS, "WeaponDiceRoll" }, { SS, "DiceWeapons" },
		{ SSS, "WeaponDiceServer" }, { SG, "WeaponDiceGui" } }) do
		local x = pair[1]:FindFirstChild(pair[2])
		if x then x:Destroy() end
	end

	local ev = Instance.new("RemoteEvent"); ev.Name = "WeaponDiceRoll"; ev.Parent = RS
	local folder = Instance.new("Folder"); folder.Name = "DiceWeapons"; folder.Parent = SS

	local WOOD, METAL, GOLD, DARK = Color3.fromRGB(110, 75, 45), Color3.fromRGB(200, 205, 215),
		Color3.fromRGB(230, 185, 60), Color3.fromRGB(80, 80, 90)
	local M = Enum.Material

	-- parts are {size, z offset (along the weapon), color, material, y offset, shape}
	local defs = {
		{ "1_Sword", "سيف", 25, 0.6, {
			{ Vector3.new(0.4, 0.4, 1.4), 0, WOOD, M.Wood },
			{ Vector3.new(1.6, 0.3, 0.3), 0.85, GOLD, M.Metal },
			{ Vector3.new(0.5, 0.15, 4), 3.0, METAL, M.Metal } } },
		{ "2_Axe", "فأس", 35, 0.9, {
			{ Vector3.new(0.35, 0.35, 4), 1.3, WOOD, M.Wood },
			{ Vector3.new(0.25, 1.5, 1.3), 2.9, METAL, M.Metal, 0.6 } } },
		{ "3_Hammer", "مطرقة", 45, 1.2, {
			{ Vector3.new(0.35, 0.35, 3.5), 1.1, WOOD, M.Wood },
			{ Vector3.new(1.1, 2.2, 1.1), 3.0, DARK, M.Metal } } },
		{ "4_Spear", "رمح", 30, 0.8, {
			{ Vector3.new(0.3, 0.3, 6), 2.3, WOOD, M.Wood },
			{ Vector3.new(0.5, 0.15, 1.2), 5.8, METAL, M.Metal } } },
		{ "5_Dagger", "خنجر", 15, 0.35, {
			{ Vector3.new(0.35, 0.35, 1), 0, DARK, M.Fabric },
			{ Vector3.new(0.9, 0.25, 0.2), 0.55, GOLD, M.Metal },
			{ Vector3.new(0.35, 0.1, 1.8), 1.55, METAL, M.Metal } } },
		{ "6_Staff", "عصا سحرية", 30, 0.8, {
			{ Vector3.new(0.35, 0.35, 5), 1.8, WOOD, M.Wood },
			{ Vector3.new(1.3, 1.3, 1.3), 4.7, Color3.fromRGB(180, 110, 255), M.Neon, 0, Enum.PartType.Ball } } },
	}

	local toolScript = [==[
local tool = script.Parent
local dmg, cd = tool:GetAttribute("Damage"), tool:GetAttribute("Cooldown")
local swinging, last, hit = false, 0, {}
local function onTouch(p)
	if not swinging then return end
	local char = p:FindFirstAncestorOfClass("Model")
	if not char or char == tool.Parent then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hit[hum] then return end
	hit[hum] = true
	hum:TakeDamage(dmg)
end
for _, p in ipairs(tool:GetDescendants()) do
	if p:IsA("BasePart") then p.Touched:Connect(onTouch) end
end
tool.Activated:Connect(function()
	if os.clock() - last < cd then return end
	last = os.clock()
	local a = Instance.new("StringValue"); a.Name = "toolanim"; a.Value = "Slash"; a.Parent = tool
	game:GetService("Debris"):AddItem(a, 1)
	hit = {}; swinging = true
	task.wait(0.45)
	swinging = false
end)
]==]

	for _, d in ipairs(defs) do
		local tool = Instance.new("Tool")
		tool.Name = d[2]
		tool.CanBeDropped = false
		tool:SetAttribute("DiceWeapon", true)
		tool:SetAttribute("Index", tonumber(d[1]:sub(1, 1)))
		tool:SetAttribute("Damage", d[3])
		tool:SetAttribute("Cooldown", d[4])
		local handle
		for i, pd in ipairs(d[5]) do
			local p = Instance.new("Part")
			p.Name = (i == 1) and "Handle" or ("Piece" .. i)
			if pd[6] then p.Shape = pd[6] end
			p.Size = pd[1]
			p.Color = pd[3]
			p.Material = pd[4]
			p.CanCollide = false
			p.Massless = true
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			if i == 1 then
				handle = p
				p.CFrame = CFrame.new(0, 0, pd[2])
			else
				p.CFrame = handle.CFrame * CFrame.new(0, pd[5] or 0, pd[2])
				local w = Instance.new("WeldConstraint"); w.Part0 = handle; w.Part1 = p; w.Parent = p
			end
			if pd[4] == M.Neon then
				local l = Instance.new("PointLight"); l.Color = pd[3]; l.Range = 10; l.Parent = p
			end
			p.Parent = tool
		end
		local s = Instance.new("Script"); s.Name = "WeaponScript"; s.Source = toolScript; s.Parent = tool
		tool.Parent = folder
	end

	local server = Instance.new("Script")
	server.Name = "WeaponDiceServer"
	server.Source = [==[
local ev = game.ReplicatedStorage:WaitForChild("WeaponDiceRoll")
local list = game.ServerStorage:WaitForChild("DiceWeapons"):GetChildren()
table.sort(list, function(a, b) return a:GetAttribute("Index") < b:GetAttribute("Index") end)
local last = {}
ev.OnServerEvent:Connect(function(plr)
	if last[plr] and os.clock() - last[plr] < 3 then return end
	last[plr] = os.clock()
	local i = math.random(1, #list)
	for _, c in ipairs({ plr:FindFirstChild("Backpack"), plr.Character }) do
		if c then
			for _, t in ipairs(c:GetChildren()) do
				if t:IsA("Tool") and t:GetAttribute("DiceWeapon") then t:Destroy() end
			end
		end
	end
	local t = list[i]:Clone()
	t.Parent = plr.Backpack
	ev:FireClient(plr, i, t.Name)
	task.delay(1, function()
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum and t.Parent == plr.Backpack then hum:EquipTool(t) end
	end)
end)
game.Players.PlayerRemoving:Connect(function(p) last[p] = nil end)
]==]
	server.Parent = SSS

	-- screen GUI -----------------------------------------------------------
	local gui = Instance.new("ScreenGui")
	gui.Name = "WeaponDiceGui"
	gui.ResetOnSpawn = false
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, 6)
	panel.Size = UDim2.new(0, 372, 0, 112)
	panel.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	panel.BackgroundTransparency = 0.3
	panel.Parent = gui
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

	local dice = Instance.new("TextButton")
	dice.Name = "Dice"
	dice.AnchorPoint = Vector2.new(0.5, 0)
	dice.Position = UDim2.new(0.5, 0, 0, 6)
	dice.Size = UDim2.new(0, 56, 0, 56)
	dice.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
	dice.TextColor3 = Color3.fromRGB(20, 20, 20)
	dice.Font = Enum.Font.GothamBlack
	dice.TextSize = 30
	dice.Text = "🎲"
	dice.Parent = panel
	Instance.new("UICorner", dice).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", dice); st.Thickness = 2; st.Color = Color3.fromRGB(230, 185, 60)

	local row = Instance.new("Frame")
	row.Name = "Weapons"
	row.BackgroundTransparency = 1
	row.Position = UDim2.new(0, 6, 0, 70)
	row.Size = UDim2.new(1, -12, 0, 36)
	row.Parent = panel
	local lay = Instance.new("UIListLayout", row)
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lay.Padding = UDim.new(0, 4)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	for i, d in ipairs(defs) do
		local l = Instance.new("TextLabel")
		l.Name = "W" .. i
		l.LayoutOrder = i
		l.Size = UDim2.new(0, 56, 1, 0)
		l.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
		l.TextColor3 = Color3.new(1, 1, 1)
		l.Font = Enum.Font.GothamBold
		l.TextScaled = true
		l.Text = i .. "\n" .. d[2]
		l.Parent = row
		Instance.new("UICorner", l).CornerRadius = UDim.new(0, 8)
		local pad = Instance.new("UIPadding", l)
		pad.PaddingLeft = UDim.new(0, 3); pad.PaddingRight = UDim.new(0, 3)
	end

	local client = Instance.new("LocalScript")
	client.Name = "DiceClient"
	client.Source = [==[
local panel = script.Parent:WaitForChild("Panel")
local dice = panel:WaitForChild("Dice")
local row = panel:WaitForChild("Weapons")
local ev = game.ReplicatedStorage:WaitForChild("WeaponDiceRoll")
local NORMAL, PICKED = Color3.fromRGB(60, 60, 75), Color3.fromRGB(230, 185, 60)
local rolling = false

dice.Activated:Connect(function()
	if rolling then return end
	rolling = true
	ev:FireServer()
	for _, l in ipairs(row:GetChildren()) do
		if l:IsA("TextLabel") then l.BackgroundColor3 = NORMAL end
	end
	for _ = 1, 10 do
		dice.Text = tostring(math.random(1, 6))
		dice.Rotation = math.random(-25, 25)
		task.wait(0.08)
	end
	task.delay(2.2, function() rolling = false end)
end)

ev.OnClientEvent:Connect(function(i)
	task.wait(0.85)
	dice.Rotation = 0
	dice.Text = tostring(i)
	local l = row:FindFirstChild("W" .. i)
	if l then l.BackgroundColor3 = PICKED end
end)
]==]
	client.Parent = gui
	gui.Parent = SG

	return folder
end
