local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local rigs = setmetatable({}, { __mode = "k" })
local jointNames = {
	"Root", "Waist", "LeftShoulder", "RightShoulder",
	"LeftElbow", "RightElbow", "LeftHip", "RightHip",
	"LeftKnee", "RightKnee", "LeftAnkle", "RightAnkle",
}

local function rig(character)
	if rigs[character] then
		return rigs[character]
	end
	local state = { joints = { previous = {} }, phase = 0, run = 0, step = 0 }
	for _, descendant in ipairs(character:GetDescendants()) do
		if (descendant:IsA("AnimationConstraint") or descendant:IsA("Motor6D"))
			and table.find(jointNames, descendant.Name) then
			state.joints[descendant.Name] = descendant
		end
	end
	rigs[character] = state
	return state
end

local function set(joints, name, x, y, z)
	local joint = joints[name]
	if joint then
		local target = CFrame.Angles(x or 0, y or 0, z or 0)
		local pose = (joints.previous[name] or CFrame.identity):Lerp(target, joints.blend)
		joints.previous[name] = pose
		joint.Transform = pose
	end
end

local function pose(character, state, dt)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		return
	end
	if character == localPlayer.Character then
		local animate = character:FindFirstChild("Animate")
		if animate and animate.Enabled then
			animate.Enabled = false
			local animator = humanoid:FindFirstChildOfClass("Animator")
			if animator then
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					track:Stop(0.12)
				end
			end
		end
	end

	local joints = state.joints
	joints.blend = math.min(1, dt * 20)
	local velocity = root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local action = character:GetAttribute("ParkourAction")
	local elapsed = Workspace:GetServerTimeNow() - (character:GetAttribute("ActionStart") or 0)
	local targetRun = not action and humanoid.FloorMaterial ~= Enum.Material.Air
		and math.clamp(speed / 38, 0, 1) or 0
	state.run += (targetRun - state.run) * math.min(1, dt * 12)
	if targetRun > 0.1 then
		state.phase += speed * dt * 0.36
	end
	local step = math.sin(state.phase) * state.run
	state.step = step

	if action == "Slide" then
		local alpha = math.clamp(elapsed / 0.12, 0, 1)
		set(joints, "Root", 0.42 * alpha)
		set(joints, "Waist", 0.38 * alpha)
		set(joints, "LeftHip", 1.05 * alpha, 0, -0.12 * alpha)
		set(joints, "RightHip", -0.58 * alpha, 0, 0.1 * alpha)
		set(joints, "LeftKnee", -0.75 * alpha)
		set(joints, "RightKnee", 1.3 * alpha)
		set(joints, "LeftAnkle", 0.22 * alpha)
		set(joints, "RightAnkle", -0.35 * alpha)
		set(joints, "LeftShoulder", 1.1 * alpha, 0, -0.25 * alpha)
		set(joints, "RightShoulder", 0.9 * alpha, 0, 0.15 * alpha)
		set(joints, "LeftElbow", -0.4 * alpha)
		set(joints, "RightElbow", -0.5 * alpha)
	elseif action == "WallKick" then
		set(joints, "Root", -0.15)
		set(joints, "Waist", -0.2)
		set(joints, "LeftHip", 0.85)
		set(joints, "RightHip", -0.65)
		set(joints, "LeftKnee", 0.7)
		set(joints, "RightKnee", 0.8)
		set(joints, "LeftShoulder", 1.55, 0, -0.45)
		set(joints, "RightShoulder", 0.65, 0, 0.5)
		set(joints, "LeftElbow", -0.35)
		set(joints, "RightElbow", -0.9)
	elseif action == "Hang" then
		set(joints, "Root", -0.1)
		set(joints, "Waist", -0.2)
		set(joints, "LeftHip", 0.3)
		set(joints, "RightHip", 0.3)
		set(joints, "LeftKnee", 0.65)
		set(joints, "RightKnee", 0.65)
		set(joints, "LeftShoulder", 2.35, 0, -0.18)
		set(joints, "RightShoulder", 2.35, 0, 0.18)
		set(joints, "LeftElbow", -0.4)
		set(joints, "RightElbow", -0.4)
	elseif action == "Pull" then
		local alpha = math.clamp(elapsed / 0.45, 0, 1)
		set(joints, "Root", 0.2 * alpha)
		set(joints, "Waist", 0.45 * alpha)
		set(joints, "LeftHip", 0.8 * alpha)
		set(joints, "RightHip", 0.6 * alpha)
		set(joints, "LeftKnee", 0.65)
		set(joints, "RightKnee", 0.4)
		set(joints, "LeftShoulder", 2.35 - 0.85 * alpha)
		set(joints, "RightShoulder", 2.35 - 0.85 * alpha)
		set(joints, "LeftElbow", -0.4 - 0.7 * alpha)
		set(joints, "RightElbow", -0.4 - 0.7 * alpha)
	else
		local air = humanoid.FloorMaterial == Enum.Material.Air
		set(joints, "Root", air and -0.08 or 0.1 * state.run)
		set(joints, "Waist", air and -0.08 or 0, math.sin(state.phase) * 0.06 * state.run)
		set(joints, "LeftHip", air and 0.48 or step * 0.72)
		set(joints, "RightHip", air and 0.28 or -step * 0.72)
		set(joints, "LeftKnee", air and 0.45 or math.max(0, -step) * 1.05)
		set(joints, "RightKnee", air and 0.55 or math.max(0, step) * 1.05)
		set(joints, "LeftAnkle", 0)
		set(joints, "RightAnkle", 0)
		set(joints, "LeftShoulder", air and 0.65 or 0.2 - step * 0.55)
		set(joints, "RightShoulder", air and 0.65 or 0.2 + step * 0.55)
		set(joints, "LeftElbow", -0.45)
		set(joints, "RightElbow", -0.45)
	end
end

RunService.PreSimulation:Connect(function(dt)
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character and character.Parent then
			pose(character, rig(character), dt)
		end
	end
end)

local cameraY = 0
local viewCharacter
local viewModel
local viewParts = {}
local visibleParts = {}
local addedConnection

local function setupView(character)
	if viewModel then
		viewModel:Destroy()
	end
	if addedConnection then
		addedConnection:Disconnect()
	end
	viewCharacter = character
	viewParts = {}
	visibleParts = {}
	if not character then
		return
	end
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") then
			table.insert(visibleParts, descendant)
		end
	end
	addedConnection = character.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("BasePart") then
			table.insert(visibleParts, descendant)
		end
	end)
	viewModel = Instance.new("Model")
	viewModel.Name = "ParkourArms"
	viewModel.Parent = Workspace.CurrentCamera
	for _, side in ipairs({ "Left", "Right" }) do
		for _, limb in ipairs({ "UpperArm", "LowerArm", "Hand" }) do
			local source = character:FindFirstChild(side .. limb)
			if source then
				local clone = source:Clone()
				clone.Name = side .. limb
				for _, child in ipairs(clone:GetDescendants()) do
					if child:IsA("Constraint") or child:IsA("JointInstance") then
						child:Destroy()
					end
				end
				clone.Anchored = true
				clone.CanCollide = false
				clone.CanQuery = false
				clone.CastShadow = false
				clone.LocalTransparencyModifier = 0
				clone.Parent = viewModel
				viewParts[side .. limb] = clone
			end
		end
	end
	local chest = character:FindFirstChild("UpperTorso")
	if chest then
		local clone = chest:Clone()
		clone.Name = "Chest"
		for _, child in ipairs(clone:GetDescendants()) do
			if child:IsA("Constraint") or child:IsA("JointInstance") then
				child:Destroy()
			end
		end
		clone.Size *= 0.8
		-- shortcut: camera torso has a neutral shirt color, use a textured viewmodel when avatar cosmetics matter.
		clone.Color = Color3.fromRGB(37, 42, 49)
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CastShadow = false
		clone.Parent = viewModel
		viewParts.Chest = clone
	end
end

local function drawArms()
	local character = localPlayer.Character
	if character ~= viewCharacter then
		setupView(character)
	end
	local camera = Workspace.CurrentCamera
	if not camera or not viewModel then
		return
	end
	if viewModel.Parent ~= camera then
		viewModel.Parent = camera
	end
	local action = character:GetAttribute("ParkourAction")
	local elapsed = Workspace:GetServerTimeNow() - (character:GetAttribute("ActionStart") or 0)
	local blend = 0
	if action == "Slide" then
		blend = math.clamp(elapsed / 0.12, 0, 1) * math.clamp((0.85 - elapsed) / 0.18, 0, 1)
	elseif action == "WallKick" then
		blend = math.clamp(elapsed / 0.08, 0, 1) * math.clamp((0.38 - elapsed) / 0.14, 0, 1)
	elseif action == "Hang" then
		blend = math.clamp(elapsed / 0.22, 0, 1)
	elseif action == "Pull" then
		blend = 1 - math.clamp(elapsed / 0.45, 0, 1)
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local velocity = root and root.AssemblyLinearVelocity or Vector3.zero
	local stride = not action and humanoid and humanoid.FloorMaterial ~= Enum.Material.Air
		and (rig(character).run or 0) or 0
	local high = action == "Hang" or action == "Pull"
	local chest = viewParts.Chest
	if chest then
		chest.CFrame = camera.CFrame * CFrame.new(0, -2.05, -2.7)
			* CFrame.Angles(math.rad(action == "Slide" and 45 or 18), 0, 0)
		chest.LocalTransparencyModifier = camera.CFrame.LookVector.Y < -0.4 and 0 or 1
	end
	for _, side in ipairs({ "Left", "Right" }) do
		local sign = side == "Left" and -1 or 1
		local swing = (rig(character).step or 0) * sign
		local flourish = action == "WallKick" and sign * 0.2 or 0
		for index, limb in ipairs({ "UpperArm", "LowerArm", "Hand" }) do
			local clone = viewParts[side .. limb]
			if clone then
				local idle = {
					{ 1.13, -0.84, -0.89, 48 },
					{ 0.96, -0.78, -1.37, 68 },
					{ 0.77, -0.62, -1.76, 76 },
				}
				local active = high and {
					{ 0.69, -0.28, -0.85, 115 },
					{ 0.60, 0.13, -1.38, 110 },
					{ 0.54, 0.38, -1.73, 90 },
				} or {
					{ 0.68, -0.45 + flourish, -0.82, 85 },
					{ 0.55, -0.39 + flourish, -1.39, 94 },
					{ 0.46, -0.38 + flourish, -1.79, 100 },
				}
				local from = idle[index]
				local to = active[index]
				local x = (from[1] + (to[1] - from[1]) * blend) * sign
				local y = from[2] + (to[2] - from[2]) * blend + math.abs(swing) * 0.04
				local z = from[3] + (to[3] - from[3]) * blend + swing * 0.2
				local rotation = from[4] + (to[4] - from[4]) * blend + swing * 15
				clone.CFrame = camera.CFrame * CFrame.new(x, y, z)
					* CFrame.Angles(math.rad(rotation), 0, math.rad(-sign * 10))
			end
		end
	end
end

RunService:BindToRenderStep("ParkourCamera", Enum.RenderPriority.Camera.Value - 1, function(dt)
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local action = character:GetAttribute("ParkourAction")
	local target = action == "Slide" and -0.5 or action == "Hang" and -0.3
		or action == "Pull" and -0.8 or action == "WallKick" and -0.2 or 0
	cameraY += (target - cameraY) * math.min(1, dt * 13)
	humanoid.CameraOffset = Vector3.new(0, cameraY, 0)
end)

RunService:BindToRenderStep("ParkourVisibility", Enum.RenderPriority.Camera.Value + 1, function()
	UserInputService.MouseIconEnabled = false
	local character = localPlayer.Character
	if not character then
		return
	end
	drawArms()
	for _, child in ipairs(visibleParts) do
		if child.Parent then
			if child.Name == "Head" or child:FindFirstAncestorOfClass("Accessory")
				or child.Name:find("Arm") or child.Name:find("Hand") then
				child.LocalTransparencyModifier = 1
			elseif child.Name == "UpperTorso" or child.Name == "LowerTorso" then
				child.LocalTransparencyModifier = 1
			elseif child.Name ~= "HumanoidRootPart" then
				child.LocalTransparencyModifier = 0
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if player.Character then
		rigs[player.Character] = nil
	end
end)
localPlayer.CharacterAdded:Connect(function()
	cameraY = 0
end)
