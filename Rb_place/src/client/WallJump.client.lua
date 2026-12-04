local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local event = ReplicatedStorage:WaitForChild("RequestWallJump")
UserInputService.JumpRequest:Connect(function()
	event:FireServer()
end)

event.OnClientEvent:Connect(function(kick)
	local character = game:GetService("Players").LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		local velocity = root:FindFirstChild("SlideVelocity")
		local attachment = root:FindFirstChild("SlideAttachment")
		if velocity then
			velocity:Destroy()
		end
		if attachment then
			attachment:Destroy()
		end
		root.AssemblyLinearVelocity = kick
	end
end)
