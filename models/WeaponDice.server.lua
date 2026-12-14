-- WeaponDice: click the die to roll it; the face that lands on top is the weapon you get.
local model = script.Parent
local die = model:WaitForChild("Die")
local label = model:WaitForChild("Result"):WaitForChild("Text")
local cd = die:WaitForChild("ClickDetector")
local names = {sword="سيف 🗡️", shield="درع 🛡️", axe="فأس 🪓", arrow="سهم 🏹", spear="رمح", hammer="مطرقة 🔨"}
local rolling = false
local TweenService = game:GetService("TweenService")

-- the die stays anchored (frozen) except while it is rolling, so players can't push it away
die.Anchored = true
local home = die.Position

local function topFace()
	local cf = die.CFrame
	local list = {
		{cf.UpVector, "sword"}, {-cf.UpVector, "arrow"},
		{cf.RightVector, "shield"}, {-cf.RightVector, "spear"},
		{-cf.LookVector, "axe"}, {cf.LookVector, "hammer"},
	}
	local best, bn = -2, nil
	for _, v in ipairs(list) do
		if v[1].Y > best then best = v[1].Y bn = v[2] end
	end
	return bn
end

cd.MouseClick:Connect(function(player)
	if rolling then return end
	rolling = true
	label.Text = "..."
	die.Anchored = false
	die:SetNetworkOwner(nil)
	local m = die.AssemblyMass
	die:ApplyImpulse(Vector3.new(math.random(-6, 6), 45, math.random(-6, 6)) * m)
	die.AssemblyAngularVelocity = Vector3.new(math.random(-20, 20), math.random(-20, 20), math.random(-20, 20))
	task.wait(0.6)
	local t0 = os.clock()
	repeat task.wait(0.15)
	until (die.AssemblyLinearVelocity.Magnitude < 0.3 and die.AssemblyAngularVelocity.Magnitude < 0.3) or os.clock() - t0 > 6
	local r = topFace()
	-- freeze it again and slide it back to its spot (keeping the face that landed on top)
	die.Anchored = true
	die.AssemblyLinearVelocity = Vector3.zero
	die.AssemblyAngularVelocity = Vector3.zero
	local y = (math.abs(die.Position.Y - home.Y) < 3) and die.Position.Y or home.Y
	local back = CFrame.new(home.X, y, home.Z) * die.CFrame.Rotation
	local tw = TweenService:Create(die, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {CFrame = back})
	tw:Play()
	tw.Completed:Wait()
	label.Text = "حصلت على: " .. names[r]
	model:SetAttribute("LastResult", r)
	rolling = false
end)
