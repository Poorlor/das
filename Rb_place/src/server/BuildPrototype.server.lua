local Workspace = game:GetService("Workspace")
local COURSE_NAME = "ParkourPrototype"
local HEIGHT = 25

if Workspace:FindFirstChild(COURSE_NAME) then
	warn(COURSE_NAME .. " already exists; leaving it unchanged.")
	return
end

local course = Instance.new("Folder")
course.Name = COURSE_NAME
course.Parent = Workspace

local stone = Color3.fromRGB(49, 65, 72)
local steel = Color3.fromRGB(91, 114, 123)
local amber = Color3.fromRGB(243, 179, 86)
local teal = Color3.fromRGB(70, 210, 193)

local function part(name, size, position, color, material)
	local item = Instance.new("Part")
	item.Name = name
	item.Size = size
	item.Position = position
	item.Anchored = true
	item.Color = color
	item.Material = material or Enum.Material.Concrete
	item.Parent = course
	return item
end

-- Five named platforms remain the ordered checkpoints used by Rounds.
local stations = {
	{ "Start", 0, 0, 34, 30 },
	{ "Platform1", 0, 55, 24, 24 },
	{ "Platform2", 4, 110, 24, 26 },
	{ "WallRunway", 0, 165, 24, 34 },
	{ "Platform4", -4, 220, 24, 26 },
	{ "Platform5", 0, 275, 24, 26 },
	{ "Finish", 0, 330, 34, 34 },
}
assert(#stations == 7)
for index, station in ipairs(stations) do
	part(station[1], Vector3.new(station[4], 2, station[5]),
		Vector3.new(station[2], HEIGHT, station[3]),
		stone)
end

for _, span in ipairs({
	{ "SlideApproach", 0, 29, 18, 27 },
	{ "JumpApproach", 0, 81, 10, 25 },
	{ "WallApproach", 2, 136, 14, 27 },
	{ "BalanceBeam", -2, 195, 6, 28 },
	{ "LandingBridge", -2, 248, 12, 32 },
	{ "FinalBridge", 0, 301, 13, 31 },
}) do
	part(span[1], Vector3.new(span[4], 2, span[5]), Vector3.new(span[2], HEIGHT, span[3]), steel)
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "StartSpawn"
spawn.Size = Vector3.new(6, 1, 6)
spawn.CFrame = CFrame.new(0, HEIGHT + 1.5, -5) * CFrame.Angles(0, math.pi, 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Color = teal
spawn.Parent = course

local startMark = part("StartMark", Vector3.new(8, 0.1, 1),
	Vector3.new(0, HEIGHT + 1.05, 9), teal, Enum.Material.Neon)
startMark.CanCollide = false
local finishMark = part("FinishMark", Vector3.new(16, 0.1, 2),
	Vector3.new(0, HEIGHT + 1.05, 330), amber, Enum.Material.Neon)
finishMark.CanCollide = false

for _, x in ipairs({ -11.5, 11.5 }) do
	part("PracticeWall", Vector3.new(1, 7, 24),
		Vector3.new(x, HEIGHT + 4.5, 165), steel, Enum.Material.Metal)
end

-- A connected practice yard lets players repeat moves without waiting for a round.
part("YardBridge", Vector3.new(42, 2, 12), Vector3.new(31, HEIGHT, 0), stone)
part("PracticeYard", Vector3.new(46, 2, 210), Vector3.new(60, HEIGHT, 104), stone)
for _, z in ipairs({ 32, 58, 84 }) do
	local marker = part("SlideMarker", Vector3.new(12, 0.1, 2),
		Vector3.new(50, HEIGHT + 1.05, z), teal, Enum.Material.Neon)
	marker.CanCollide = false
end
for _, z in ipairs({ 48, 72 }) do
	part("JumpBlock", Vector3.new(10, 2.8, 2),
		Vector3.new(71, HEIGHT + 2.4, z), steel, Enum.Material.Metal)
end
part("ClimbWall", Vector3.new(14, 6, 2), Vector3.new(60, HEIGHT + 4, 125),
	steel, Enum.Material.Metal)
part("ClimbDeck", Vector3.new(18, 2, 22), Vector3.new(60, HEIGHT + 6, 138), stone)

for _, z in ipairs({ 26, 64, 102, 140, 178 }) do
	for _, x in ipairs({ 37, 83 }) do
		part("YardPost", Vector3.new(1, 8, 1), Vector3.new(x, HEIGHT + 5, z), steel, Enum.Material.Metal)
	end
end

for _, side in ipairs({ -1, 1 }) do
	for index, z in ipairs({ 22, 70, 118, 166, 214, 262, 310 }) do
		local x = side == -1 and -48 or 108
		local height = 30 + (index * 7 % 23)
		local building = part("Skyline", Vector3.new(24, height, 34),
			Vector3.new(x, HEIGHT + height / 2 - 8, z), Color3.fromRGB(31, 45, 53))
		building.CanCollide = false
		for level = 1, 3 do
			local trim = part("SkylineWindow", Vector3.new(24.1, 0.3, 1.5),
				Vector3.new(x, HEIGHT + level * 5, z - 17.1), amber, Enum.Material.Neon)
			trim.CanCollide = false
			trim.Transparency = 0.7
		end
	end
end

local pit = part("FallReset", Vector3.new(260, 1, 450),
	Vector3.new(25, HEIGHT - 37, 160), Color3.fromRGB(26, 35, 42), Enum.Material.Concrete)
pit.CanCollide = false
pit.Touched:Connect(function(hit)
	local character = hit:FindFirstAncestorOfClass("Model")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		humanoid.Health = 0
	end
end)
