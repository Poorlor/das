local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local event = Instance.new("RemoteEvent")
event.Name = "RequestSlide"
event.Parent = ReplicatedStorage

local DURATION = 0.85
local COOLDOWN = 1.35
local lastSlide = {}

event.OnServerEvent:Connect(function(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 or humanoid.Sit
		or character:GetAttribute("ParkourAction")
		or os.clock() - (lastSlide[player] or -COOLDOWN) < COOLDOWN then
		return
	end

	local velocity = root.AssemblyLinearVelocity
	local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
	-- Client-owned movement can reach the server a frame after the button press.
	if horizontal.Magnitude < 5 then
		task.wait(0.1)
		velocity = root.AssemblyLinearVelocity
		horizontal = Vector3.new(velocity.X, 0, velocity.Z)
	end
	if player.Character ~= character or humanoid.Health <= 0
		or humanoid.FloorMaterial == Enum.Material.Air
		or horizontal.Magnitude < 12 or horizontal.Magnitude > 65
		or character:GetAttribute("ParkourAction") then
		return
	end

	lastSlide[player] = os.clock()
	local originalSpeed = humanoid.WalkSpeed
	local originalHipHeight = humanoid.HipHeight
	local direction = horizontal.Unit
	character:SetAttribute("ParkourAction", "Slide")
	character:SetAttribute("ActionStart", workspace:GetServerTimeNow())
	humanoid:SetAttribute("SlideHipHeight", originalHipHeight)
	humanoid.HipHeight = math.max(0.5, originalHipHeight - 0.8)
	humanoid.WalkSpeed = 0
	event:FireClient(player, direction, math.clamp(horizontal.Magnitude + 8, 30, 54), DURATION)
	task.delay(DURATION, function()
		if humanoid.Parent and humanoid:GetAttribute("SlideHipHeight") == originalHipHeight then
			humanoid.HipHeight = originalHipHeight
			humanoid:SetAttribute("SlideHipHeight", nil)
		end
		if character.Parent and character:GetAttribute("ParkourAction") == "Slide" then
			character:SetAttribute("ParkourAction", nil)
			if humanoid.Health > 0 and humanoid.WalkSpeed == 0 then
				local round = ReplicatedStorage:FindFirstChild("ParkourRound")
				if round then
					humanoid.WalkSpeed = round:GetAttribute("RunSpeed") or 38
				else
					humanoid.WalkSpeed = originalSpeed
				end
			end
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	lastSlide[player] = nil
end)
