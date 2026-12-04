local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local event = ReplicatedStorage:WaitForChild("RequestSlide")
local slide

local function stopSlide()
	if slide then
		slide.velocity:Destroy()
		slide.attachment:Destroy()
		slide = nil
	end
end

local function requestSlide()
	event:FireServer()
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.C then
		requestSlide()
	end
end)

if UserInputService.TouchEnabled then
	local gui = Instance.new("ScreenGui")
	gui.Name = "ParkourControls"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local button = Instance.new("TextButton")
	button.Name = "Slide"
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = UDim2.new(1, -24, 1, -160)
	button.Size = UDim2.fromOffset(76, 76)
	button.Text = "Паркур"
	button.TextScaled = true
	button.BackgroundColor3 = Color3.fromRGB(32, 92, 94)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Parent = gui
	button.Activated:Connect(requestSlide)
end

event.OnClientEvent:Connect(function(direction, speed, duration)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		stopSlide()
		local attachment = Instance.new("Attachment")
		attachment.Name = "SlideAttachment"
		attachment.Parent = root
		local velocity = Instance.new("LinearVelocity")
		velocity.Name = "SlideVelocity"
		velocity.Attachment0 = attachment
		velocity.RelativeTo = Enum.ActuatorRelativeTo.World
		velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		velocity.PrimaryTangentAxis = Vector3.xAxis
		velocity.SecondaryTangentAxis = Vector3.zAxis
		velocity.ForceLimitsEnabled = false
		velocity.Parent = root
		slide = {
			character = character,
			direction = direction,
			speed = speed,
			start = os.clock(),
			duration = duration,
			attachment = attachment,
			velocity = velocity,
		}
	end
end)

RunService.PreSimulation:Connect(function()
	if not slide then
		return
	end
	local root = slide.character:FindFirstChild("HumanoidRootPart")
	local humanoid = slide.character:FindFirstChildOfClass("Humanoid")
	local elapsed = os.clock() - slide.start
	if player.Character ~= slide.character or not root or not humanoid
		or humanoid.Health <= 0 or elapsed >= slide.duration
		or humanoid.FloorMaterial == Enum.Material.Air
		or root.AssemblyLinearVelocity.Y > 25
		or slide.character:GetAttribute("ParkourAction") ~= "Slide" then
		stopSlide()
		return
	end
	local steer = humanoid.MoveDirection
	if steer.Magnitude > 0.2 then
		local desired = Vector3.new(steer.X, 0, steer.Z).Unit
		slide.direction = (slide.direction:Lerp(desired, 0.018)).Unit
	end
	slide.velocity.PlaneVelocity = Vector2.new(slide.direction.X * slide.speed, slide.direction.Z * slide.speed)
end)
