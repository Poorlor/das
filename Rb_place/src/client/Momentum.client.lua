local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local round = ReplicatedStorage:WaitForChild("ParkourRound")
local character
local runSpeed = 16
local fov = 76

RunService.PreSimulation:Connect(function(dt)
	local current = player.Character
	local humanoid = current and current:FindFirstChildOfClass("Humanoid")
	local root = current and current:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then
		return
	end
	if character ~= current then
		character = current
		runSpeed = 16
	end
	if current:GetAttribute("ParkourAction") then
		return
	end

	local direction = humanoid.MoveDirection
	local base = round:GetAttribute("RunSpeed") or 38
	local forward = root.CFrame.LookVector
	local intent = direction.Magnitude
	local facing = intent > 0.1 and direction:Dot(forward) / intent or 0
	local target = intent > 0.1 and base * (facing > 0.4 and 1 or 0.76) or 16
	local rate = target > runSpeed and 34 or 55
	runSpeed += math.clamp(target - runSpeed, -rate * dt, rate * dt)
	local velocity = root.AssemblyLinearVelocity
	local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
	humanoid.WalkSpeed = humanoid.FloorMaterial == Enum.Material.Air
		and math.max(runSpeed, math.min(horizontal.Magnitude, 56)) or runSpeed

	if humanoid.FloorMaterial == Enum.Material.Air and intent > 0.1 then
		local desired = direction.Unit * math.max(runSpeed, horizontal.Magnitude)
		local change = desired - horizontal
		if change.Magnitude > 0 then
			local adjusted = horizontal + change.Unit * math.min(change.Magnitude, 13 * dt)
			if adjusted.Magnitude > 56 then
				adjusted = adjusted.Unit * 56
			end
			root.AssemblyLinearVelocity = Vector3.new(adjusted.X, velocity.Y, adjusted.Z)
		end
	end
end)

RunService:BindToRenderStep("ParkourRunFov", Enum.RenderPriority.Camera.Value + 2, function(dt)
	local camera = Workspace.CurrentCamera
	local current = player.Character
	local root = current and current:FindFirstChild("HumanoidRootPart")
	if not camera or not root then
		return
	end
	local velocity = root.AssemblyLinearVelocity
	local planar = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local target = 76 + math.clamp((planar - 15) / 40, 0, 1) * 13
	fov += (target - fov) * math.min(1, dt * 7)
	camera.FieldOfView = fov
end)
