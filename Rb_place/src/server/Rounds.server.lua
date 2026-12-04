local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local course = Workspace:WaitForChild("ParkourPrototype")
local spawn = course:WaitForChild("StartSpawn")
local finish = course:WaitForChild("Finish")
local state = Instance.new("Folder")
state.Name = "ParkourRound"
state.Parent = ReplicatedStorage
local voteEvent = Instance.new("RemoteEvent")
voteEvent.Name = "VoteModifier"
voteEvent.Parent = state

local modifiers = { "Спринт", "Высокий прыжок" }
local votes = {}
local finishTimes = {}
local progress = {}
local startTime = 0

local function applyMovement(player, character)
	local humanoid = character:WaitForChild("Humanoid")
	if character:GetAttribute("ParkourAction") ~= "Slide" then
		humanoid.WalkSpeed = state:GetAttribute("RunSpeed") or 38
	end
	humanoid.UseJumpPower = true
	humanoid.JumpPower = state:GetAttribute("Phase") == "Раунд"
		and state:GetAttribute("Modifier") == modifiers[2] and 65 or 50
end

local function addPlayer(player)
	player:SetAttribute("FinishedTime", nil)
	player.CharacterAdded:Connect(function(character)
		progress[player] = 0
		applyMovement(player, character)
	end)
	if player.Character then
		task.spawn(applyMovement, player, player.Character)
	end
end

Players.PlayerAdded:Connect(addPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	addPlayer(player)
end

Players.PlayerRemoving:Connect(function(player)
	votes[player] = nil
	finishTimes[player] = nil
	progress[player] = nil
end)

voteEvent.OnServerEvent:Connect(function(player, choice)
	if state:GetAttribute("Phase") ~= "Голосование" or not table.find(modifiers, choice) then
		return
	end
	votes[player] = choice
end)

for index, name in ipairs({ "Platform1", "Platform2", "WallRunway", "Platform4", "Platform5" }) do
	course:WaitForChild(name).Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)
		if state:GetAttribute("Phase") == "Раунд" and player
			and player:GetAttribute("InRound") and progress[player] == index - 1 then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				progress[player] = index
			end
		end
	end)
end

finish.Touched:Connect(function(hit)
	if state:GetAttribute("Phase") ~= "Раунд" then
		return
	end
	local character = hit:FindFirstAncestorOfClass("Model")
	local player = character and Players:GetPlayerFromCharacter(character)
	if not player or player:GetAttribute("InRound") ~= true
		or progress[player] ~= 5 or finishTimes[player] then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root then
		return
	end
	local localPosition = finish.CFrame:PointToObjectSpace(root.Position)
	-- shortcut: ordered touches and a minimum time deter accidental skips, not teleport cheats; validate server-side movement before awarding ranked prizes.
	if math.abs(localPosition.X) > finish.Size.X / 2 + 3
		or math.abs(localPosition.Z) > finish.Size.Z / 2 + 3
		or math.abs(localPosition.Y) > 8 or Workspace:GetServerTimeNow() - startTime < 4 then
		return
	end
	local time = math.floor((Workspace:GetServerTimeNow() - startTime) * 10) / 10
	finishTimes[player] = time
	player:SetAttribute("FinishedTime", time)
end)

local function phase(name, seconds)
	state:SetAttribute("Phase", name)
	state:SetAttribute("Deadline", Workspace:GetServerTimeNow() + seconds)
	for _ = 1, seconds do
		task.wait(1)
	end
end

state:SetAttribute("Phase", "Подготовка")
state:SetAttribute("Modifier", "")
state:SetAttribute("RunSpeed", 38)
state:SetAttribute("Winner", "")
while true do
	votes = {}
	for _, player in ipairs(Players:GetPlayers()) do
		player:SetAttribute("InRound", false)
		player:SetAttribute("FinishedTime", nil)
	end
	phase("Голосование", 8)
	local counts = { 0, 0 }
	for _, choice in pairs(votes) do
		local index = table.find(modifiers, choice)
		if index then
			counts[index] += 1
		end
	end
	state:SetAttribute("Modifier", modifiers[counts[2] > counts[1] and 2 or 1])
	state:SetAttribute("RunSpeed", state:GetAttribute("Modifier") == modifiers[1] and 44 or 38)
	finishTimes = {}
	state:SetAttribute("Winner", "")
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		progress[player] = 0
		if character and humanoid and humanoid.Health > 0 then
			player:SetAttribute("InRound", true)
			character:PivotTo(spawn.CFrame * CFrame.new(0, 4, 0))
		end
	end
	startTime = Workspace:GetServerTimeNow()
	state:SetAttribute("Phase", "Раунд")
	state:SetAttribute("Deadline", startTime + 65)
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			task.spawn(applyMovement, player, player.Character)
		end
	end
	for _ = 1, 65 do
		task.wait(1)
		local allFinished = true
		for _, player in ipairs(Players:GetPlayers()) do
			if player:GetAttribute("InRound") and not finishTimes[player] then
				allFinished = false
				break
			end
		end
		if allFinished then
			break
		end
	end
	local bestPlayer, bestTime
	for player, time in pairs(finishTimes) do
		if player.Parent == Players and (not bestTime or time < bestTime) then
			bestPlayer, bestTime = player, time
		end
	end
	state:SetAttribute("Winner", bestPlayer and (bestPlayer.DisplayName .. " · " .. bestTime .. " с") or "Нет финишировавших")
	state:SetAttribute("Phase", "Результаты")
	state:SetAttribute("RunSpeed", 38)
	for _, player in ipairs(Players:GetPlayers()) do
		player:SetAttribute("InRound", false)
		if player.Character then
			task.spawn(applyMovement, player, player.Character)
		end
	end
	phase("Результаты", 6)
end
