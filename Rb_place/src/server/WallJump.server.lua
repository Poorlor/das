local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local event = Instance.new("RemoteEvent")
event.Name = "RequestWallJump"
event.Parent = ReplicatedStorage
local lastJump = {}
local hanging = {}

local function release(player, character, root, humanoid)
	if hanging[player] and hanging[player].character == character then
		hanging[player] = nil
		root.Anchored = false
		humanoid.AutoRotate = true
		character:SetAttribute("ParkourAction", nil)
	end
end

event.OnServerEvent:Connect(function(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then
		return
	end
	local held = hanging[player]
	if held and held.character == character then
		return
	end
	if character:GetAttribute("ParkourAction") == "Slide" then
		local elapsed = Workspace:GetServerTimeNow() - (character:GetAttribute("ActionStart") or 0)
		local velocity = root.AssemblyLinearVelocity
		local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
		if elapsed < 0.15 or elapsed > 0.75 or humanoid.FloorMaterial == Enum.Material.Air
			or horizontal.Magnitude < 15 or horizontal.Magnitude > 60 then
			return
		end
		lastJump[player] = os.clock()
		character:SetAttribute("ParkourAction", nil)
		local hipHeight = humanoid:GetAttribute("SlideHipHeight")
		if hipHeight then
			humanoid.HipHeight = hipHeight
			humanoid:SetAttribute("SlideHipHeight", nil)
		end
		local round = ReplicatedStorage:FindFirstChild("ParkourRound")
		humanoid.WalkSpeed = round and round:GetAttribute("RunSpeed") or 38
		local kick = horizontal.Unit * math.min(horizontal.Magnitude + 12, 56) + Vector3.new(0, 53, 0)
		root.AssemblyLinearVelocity = kick
		event:FireClient(player, kick)
		return
	end
	if humanoid.Sit or humanoid.FloorMaterial ~= Enum.Material.Air
		or character:GetAttribute("ParkourAction")
		or os.clock() - (lastJump[player] or -1) < 0.5 then
		return
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local forward = root.CFrame.LookVector
	local flatForward = Vector3.new(forward.X, 0, forward.Z)
	if flatForward.Magnitude < 0.8 then
		return
	end
	flatForward = flatForward.Unit
	local ledge = Workspace:Raycast(root.Position, flatForward * 3.8, params)
	if ledge and ledge.Instance.Name == "ClimbWall" and math.abs(ledge.Normal.Y) < 0.2 then
		local top = ledge.Instance.Position.Y + ledge.Instance.Size.Y / 2
		local landing = Workspace:Raycast(
			ledge.Position + flatForward * 5 + Vector3.new(0, 5, 0),
			Vector3.new(0, -8, 0), params)
		if landing and landing.Instance.Name == "ClimbDeck"
			and root.Position.Y > top - 3 and root.Position.Y < top + 0.5
			and root.AssemblyLinearVelocity.Y < 25 then
			local goal = CFrame.new(landing.Position + Vector3.new(0, 3, 0))
				* CFrame.Angles(0, math.atan2(-flatForward.X, -flatForward.Z), 0)
			local hold = { character = character, goal = goal }
			hanging[player] = hold
			lastJump[player] = os.clock()
			root.AssemblyLinearVelocity = Vector3.zero
			root.Anchored = true
			humanoid.AutoRotate = false
			character:SetAttribute("ParkourAction", "Hang")
			character:SetAttribute("ActionStart", Workspace:GetServerTimeNow())
			task.delay(0.4, function()
				if hanging[player] == hold and humanoid.Health > 0 then
					character:SetAttribute("ParkourAction", "Pull")
					character:SetAttribute("ActionStart", Workspace:GetServerTimeNow())
					local movement = TweenService:Create(root, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						CFrame = hold.goal,
					})
					movement:Play()
					task.delay(0.45, function()
						if player.Character == character and humanoid.Health > 0 and hanging[player] == hold then
							character:PivotTo(hold.goal)
						end
						movement:Cancel()
						release(player, character, root, humanoid)
					end)
				end
			end)
			task.delay(2, function()
				if hanging[player] and hanging[player].character == character then
					release(player, character, root, humanoid)
				end
			end)
			return
		end
	end

	for _, direction in ipairs({ root.CFrame.RightVector, -root.CFrame.RightVector }) do
		local hit = Workspace:Raycast(root.Position, direction * 3.5, params)
		if hit and hit.Instance.Name == "PracticeWall" and math.abs(hit.Normal.Y) < 0.2 then
			lastJump[player] = os.clock()
			local kick = hit.Normal * 23 + flatForward * 13 + Vector3.new(0, 48, 0)
			root.AssemblyLinearVelocity = kick
			event:FireClient(player, kick)
			character:SetAttribute("ParkourAction", "WallKick")
			character:SetAttribute("ActionStart", Workspace:GetServerTimeNow())
			task.delay(0.38, function()
				if character.Parent and character:GetAttribute("ParkourAction") == "WallKick" then
					character:SetAttribute("ParkourAction", nil)
				end
			end)
			return
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	lastJump[player] = nil
	hanging[player] = nil
end)
