local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local state = ReplicatedStorage:WaitForChild("ParkourRound")
local voteEvent = state:WaitForChild("VoteModifier")
local gui = Instance.new("ScreenGui")
gui.Name = "RoundHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Name = "Status"
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0, 16)
label.Size = UDim2.new(0.8, 0, 0, 44)
label.BackgroundTransparency = 0.12
label.BackgroundColor3 = Color3.fromRGB(20, 28, 39)
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamMedium
label.TextScaled = true
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = label
local sizeLimit = Instance.new("UITextSizeConstraint")
sizeLimit.MaxTextSize = 21
sizeLimit.MinTextSize = 12
sizeLimit.Parent = label

local buttons = {}
for index, text in ipairs({ "Спринт", "Высокий прыжок" }) do
	local button = Instance.new("TextButton")
	button.Name = "Vote" .. index
	button.AnchorPoint = Vector2.new(0.5, 0)
	button.Position = UDim2.new(0.5, (index - 1.5) * 150, 0, 70)
	button.Size = UDim2.fromOffset(140, 48)
	button.BackgroundColor3 = Color3.fromRGB(40, 100, 160)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.Text = text
	button.Font = Enum.Font.GothamMedium
	button.Parent = gui
	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 8)
	buttonCorner.Parent = button
	button.Visible = UserInputService.TouchEnabled
	button.Activated:Connect(function()
		voteEvent:FireServer(text)
		button.BackgroundColor3 = Color3.fromRGB(50, 150, 100)
	end)
	buttons[index] = button
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or state:GetAttribute("Phase") ~= "Голосование" then
		return
	end
	local choice = input.KeyCode == Enum.KeyCode.One and "Спринт"
		or input.KeyCode == Enum.KeyCode.Two and "Высокий прыжок"
	if choice then
		voteEvent:FireServer(choice)
	end
end)

while gui.Parent do
	local phase = state:GetAttribute("Phase") or "Подготовка"
	local remaining = math.max(0, math.ceil((state:GetAttribute("Deadline") or 0) - Workspace:GetServerTimeNow()))
	label.Text = phase .. " · " .. remaining .. " с"
	if phase == "Раунд" then
		label.Text ..= " · " .. (state:GetAttribute("Modifier") or "")
		local finished = player:GetAttribute("FinishedTime")
		if finished then
			label.Text = "Финиш · " .. finished .. " с"
		elseif not player:GetAttribute("InRound") then
			label.Text = "Следующий раунд · " .. remaining .. " с"
		end
	elseif phase == "Результаты" then
		label.Text = "Победитель: " .. (state:GetAttribute("Winner") or "") .. " · " .. remaining .. " с"
	elseif phase == "Голосование" and not UserInputService.TouchEnabled then
		label.Text ..= " · 1 Спринт / 2 Высокий прыжок"
	end
	for _, button in ipairs(buttons) do
		button.Visible = phase == "Голосование" and UserInputService.TouchEnabled
		if not button.Visible then
			button.BackgroundColor3 = Color3.fromRGB(40, 100, 160)
		end
	end
	task.wait(0.2)
end
