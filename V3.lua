-- Services
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local screenGui = script.Parent

-- Color Palette
local PRIMARY_BG = Color3.fromRGB(10, 14, 26)
local ACCENT_BLUE = Color3.fromRGB(0, 170, 255)
local GLOW_BLUE = Color3.fromRGB(0, 100, 255)
local SECONDARY_BG = Color3.fromRGB(16, 22, 40)
local HOVER_BG = Color3.fromRGB(25, 35, 65)

-- Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MidnightChasersGUI"
mainFrame.Size = UDim2.new(0, 480, 0, 360)
mainFrame.Position = UDim2.new(0.5, -240, 0.5, -180)
mainFrame.BackgroundColor3 = PRIMARY_BG
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = ACCENT_BLUE
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

-- Top Bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(6, 9, 18)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -50, 1, 0)
titleText.Position = UDim2.new(0, 15, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "⚡ MIDNIGHT CHASERS V3"
titleText.TextColor3 = ACCENT_BLUE
titleText.TextSize = 15
titleText.Font = Enum.Font.GothamBold
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 40, 1, 0)
closeBtn.Position = UDim2.new(1, -40, 0, 0)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
closeBtn.TextSize = 16
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = titleBar

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 120, 1, -40)
sidebar.Position = UDim2.new(0, 0, 0, 40)
sidebar.BackgroundColor3 = Color3.fromRGB(8, 11, 20)
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame

local tabListLayout = Instance.new("UIListLayout")
tabListLayout.Padding = UDim.new(0, 6)
tabListLayout.Parent = sidebar

local tabPadding = Instance.new("UIPadding")
tabPadding.PaddingTop = UDim.new(0, 10)
tabPadding.PaddingLeft = UDim.new(0, 8)
tabPadding.PaddingRight = UDim.new(0, 8)
tabPadding.Parent = sidebar

-- Content Window
local contentContainer = Instance.new("Frame")
contentContainer.Size = UDim2.new(1, -120, 1, -40)
contentContainer.Position = UDim2.new(0, 120, 0, 40)
contentContainer.BackgroundTransparency = 1
contentContainer.Parent = mainFrame

-- Open Button (Minimized Rectangle)
local openButton = Instance.new("TextButton")
openButton.Name = "OpenButton"
openButton.Size = UDim2.new(0, 130, 0, 42)
openButton.Position = UDim2.new(0.02, 0, 0.5, -21)
openButton.BackgroundColor3 = PRIMARY_BG
openButton.Text = "▶ OPEN"
openButton.TextColor3 = ACCENT_BLUE
openButton.Font = Enum.Font.GothamBold
openButton.TextSize = 14
openButton.Visible = false
openButton.Parent = screenGui

local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 8)
openCorner.Parent = openButton

local openStroke = Instance.new("UIStroke")
openStroke.Color = ACCENT_BLUE
openStroke.Thickness = 1.5
openStroke.Parent = openButton

---------------------------------------------------------
-- DRAG SYSTEM
---------------------------------------------------------
local function makeDraggable(guiObject, handleObject)
	handleObject = handleObject or guiObject
	local dragging, dragInput, dragStart, startPos

	handleObject.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = guiObject.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)

	handleObject.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			guiObject.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(mainFrame, titleBar)
makeDraggable(openButton, openButton)

---------------------------------------------------------
-- TAB SYSTEM
---------------------------------------------------------
local tabs, tabButtons = {}, {}

local function createTab(tabName)
	local tabContent = Instance.new("ScrollingFrame")
	tabContent.Size = UDim2.new(1, 0, 1, 0)
	tabContent.BackgroundTransparency = 1
	tabContent.BorderSizePixel = 0
	tabContent.ScrollBarThickness = 3
	tabContent.ScrollBarImageColor3 = ACCENT_BLUE
	tabContent.Visible = false
	tabContent.Parent = contentContainer

	local contentLayout = Instance.new("UIListLayout")
	contentLayout.Padding = UDim.new(0, 10)
	contentLayout.Parent = tabContent

	local contentPadding = Instance.new("UIPadding")
	contentPadding.PaddingTop = UDim.new(0, 12)
	contentPadding.PaddingLeft = UDim.new(0, 12)
	contentPadding.PaddingRight = UDim.new(0, 12)
	contentPadding.Parent = tabContent

	local tabBtn = Instance.new("TextButton")
	tabBtn.Size = UDim2.new(1, 0, 0, 32)
	tabBtn.BackgroundColor3 = SECONDARY_BG
	tabBtn.Text = tabName:upper()
	tabBtn.TextColor3 = Color3.fromRGB(140, 150, 170)
	tabBtn.Font = Enum.Font.GothamSemibold
	tabBtn.TextSize = 12
	tabBtn.Parent = sidebar

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = tabBtn

	tabs[tabName] = tabContent
	tabButtons[tabName] = tabBtn

	tabBtn.MouseButton1Click:Connect(function()
		for name, content in pairs(tabs) do
			local isActive = (name == tabName)
			content.Visible = isActive
			TweenService:Create(tabButtons[name], TweenInfo.new(0.2), {
				BackgroundColor3 = isActive and HOVER_BG or SECONDARY_BG,
				TextColor3 = isActive and ACCENT_BLUE or Color3.fromRGB(140, 150, 170)
			}):Play()
		end
	end)

	return tabContent
end

---------------------------------------------------------
-- UI ELEMENTS (Inputs, Buttons, Sliders)
---------------------------------------------------------
local function createButton(parentTab, text, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = SECONDARY_BG
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(220, 230, 245)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 12
	btn.Parent = parentTab

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Color = GLOW_BLUE
	btnStroke.Transparency = 0.7
	btnStroke.Parent = btn

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = HOVER_BG}):Play()
		TweenService:Create(btnStroke, TweenInfo.new(0.15), {Transparency = 0.2}):Play()
	end)

	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = SECONDARY_BG}):Play()
		TweenService:Create(btnStroke, TweenInfo.new(0.15), {Transparency = 0.7}):Play()
	end)

	btn.MouseButton1Click:Connect(callback)
	return btn
end

local function createTextInput(parentTab, titleText, placeholder, callback)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 50)
	container.BackgroundColor3 = SECONDARY_BG
	container.Parent = parentTab

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = container

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, -10, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = titleText
	label.TextColor3 = Color3.fromRGB(200, 210, 230)
	label.Font = Enum.Font.Gotham
	label.TextSize = 11
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = container

	local textBox = Instance.new("TextBox")
	textBox.Size = UDim2.new(0.38, -10, 0.65, 0)
	textBox.Position = UDim2.new(0.6, 0, 0.175, 0)
	textBox.BackgroundColor3 = Color3.fromRGB(8, 12, 22)
	textBox.Text = ""
	textBox.PlaceholderText = placeholder
	textBox.TextColor3 = ACCENT_BLUE
	textBox.PlaceholderColor3 = Color3.fromRGB(100, 115, 140)
	textBox.Font = Enum.Font.GothamBold
	textBox.TextSize = 12
	textBox.Parent = container

	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 4)
	boxCorner.Parent = textBox

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = ACCENT_BLUE
	boxStroke.Transparency = 0.6
	boxStroke.Parent = textBox

	textBox.FocusLost:Connect(function(enterPressed)
		local num = tonumber(textBox.Text)
		if num then
			callback(num)
		end
	end)
end

---------------------------------------------------------
-- VEHICLE MOD TUNING & AUTO DRIVE LOGIC
---------------------------------------------------------
local autoDriving = false
local currentHP = 1000
local currentRatio = 3.55
local currentMaxSpeed = 300

local function getVehicleSeat()
	local char = player.Character
	if char and char:FindFirstChild("Humanoid") then
		local seat = char.Humanoid.SeatPart
		if seat and seat:IsA("VehicleSeat") then
			return seat
		end
	end
	return nil
end

local function applyVehicleMods()
	local seat = getVehicleSeat()
	if seat then
		-- Map final drive ratio multiplier to vehicle torque and speed calculations
		seat.MaxSpeed = currentMaxSpeed
		seat.Torque = (currentHP / 10) * (currentRatio / 3.5)
	end
end

-- 1. Create Tabs
local mainTab = createTab("Main")
local espTab = createTab("ESP")
local miscTab = createTab("Misc")

-- 2. Main Tab - Typing Inputs for HP & Final Drive Ratio
createTextInput(mainTab, "Horsepower (Max 7,500)", "e.g. 7500", function(val)
	currentHP = math.clamp(val, 0, 7500)
	applyVehicleMods()
	print("Horsepower set to: " .. tostring(currentHP) .. " HP")
end)

createTextInput(mainTab, "Final Drive Ratio (1.2 - 7.5)", "e.g. 4.10", function(val)
	currentRatio = math.clamp(val, 1.2, 7.5)
	applyVehicleMods()
	print("Final Drive Ratio set to: " .. tostring(currentRatio))
end)

createButton(mainTab, "📻 Drive Radio Boost", function()
	local seat = getVehicleSeat()
	if seat then
		currentMaxSpeed = 400
		applyVehicleMods()
		print("Drive Radio Boost Active: Speed cap pushed to 400 MPH!")
	else
		print("Get inside a vehicle seat first!")
	end
end)

-- 3. ESP Tab
createButton(espTab, "Toggle ESP", function()
	print("ESP Visuals Toggled")
end)

-- 4. Misc Tab
createButton(miscTab, "TP to Car", function()
	local char = player.Character
	if not char then return end
	for _, obj in pairs(workspace:GetDescendants()) do
		if obj:IsA("VehicleSeat") and not obj.Occupant then
			char:PivotTo(obj.CFrame + Vector3.new(0, 3, 0))
			break
		end
	end
end)

local autoDriveBtn
autoDriveBtn = createButton(miscTab, "Auto Drive (Sky Hideaway): OFF", function()
	local seat = getVehicleSeat()
	if not seat then 
		print("You must be sitting in a vehicle seat!")
		return 
	end

	autoDriving = not autoDriving
	autoDriveBtn.Text = "Auto Drive (Sky Hideaway): " .. (autoDriving and "ON" or "OFF")

	if autoDriving then
		local carModel = seat:FindFirstAncestorOfClass("Model") or seat.Parent
		if carModel then
			carModel:PivotTo(carModel:GetPivot() + Vector3.new(0, 800, 0))
		end

		task.spawn(function()
			local angle = 0
			while autoDriving and seat and seat.Parent do
				angle = angle + 0.05
				seat.Throttle = 1
				seat.Steer = math.sin(angle)
				RunService.Heartbeat:Wait()
			end
			if seat then
				seat.Throttle = 0
				seat.Steer = 0
			end
		end)
	end
end)

-- Default Active Setup
tabButtons["Main"].TextColor3 = ACCENT_BLUE
tabButtons["Main"].BackgroundColor3 = HOVER_BG
tabs["Main"].Visible = true

closeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	openButton.Visible = true
end)

openButton.MouseButton1Click:Connect(function()
	openButton.Visible = false
	mainFrame.Visible = true
end)
