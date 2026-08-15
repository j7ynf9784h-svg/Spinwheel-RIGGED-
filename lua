local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local WHEEL_IMAGE = "rbxassetid://111347052582007"

local SECTION_COUNT = 12
local SECTION_SIZE = 360 / SECTION_COUNT

-- Current selected mode:
-- "RANDOM", "WIN", or "LOSE"
local selectedMode = "RANDOM"

--==================================================
-- REMOVE OLD GUI
--==================================================

local oldGui = playerGui:FindFirstChild("SpinWheelGui")
if oldGui then
	oldGui:Destroy()
end

--==================================================
-- MAIN GUI
--==================================================

local gui = Instance.new("ScreenGui")
gui.Name = "SpinWheelGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

--==================================================
-- WHEEL
--==================================================

local wheel = Instance.new("ImageLabel")
wheel.Name = "Wheel"

wheel.Size = UDim2.fromOffset(360, 360)
wheel.Position = UDim2.fromScale(0.5, 0.5)
wheel.AnchorPoint = Vector2.new(0.5, 0.5)

wheel.BackgroundTransparency = 1
wheel.Image = WHEEL_IMAGE
wheel.ScaleType = Enum.ScaleType.Fit

wheel.Active = true
wheel.Rotation = 0
wheel.ZIndex = 2

wheel.Parent = gui

--==================================================
-- SPIN BUTTON
--==================================================

local spinButton = Instance.new("TextButton")
spinButton.Name = "SpinButton"

spinButton.Size = UDim2.fromOffset(75, 75)
spinButton.Position = wheel.Position
spinButton.AnchorPoint = Vector2.new(0.5, 0.5)

spinButton.BackgroundColor3 = Color3.fromRGB(25, 25, 30)

spinButton.Text = "SPIN"
spinButton.TextColor3 = Color3.fromRGB(255, 255, 255)
spinButton.TextScaled = true
spinButton.Font = Enum.Font.GothamMedium

spinButton.AutoButtonColor = false
spinButton.ZIndex = 10
spinButton.Parent = gui

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(1, 0)
buttonCorner.Parent = spinButton

local buttonStroke = Instance.new("UIStroke")
buttonStroke.Thickness = 2
buttonStroke.Color = Color3.fromRGB(255, 255, 255)
buttonStroke.Transparency = 0.15
buttonStroke.Parent = spinButton

--==================================================
-- RED TRIANGLE
--==================================================

local pointer = Instance.new("TextLabel")
pointer.Name = "Pointer"

pointer.Size = UDim2.fromOffset(48, 38)
pointer.AnchorPoint = Vector2.new(0.5, 0.5)

pointer.BackgroundTransparency = 1
pointer.Text = "▼"

pointer.TextColor3 = Color3.fromRGB(255, 35, 35)
pointer.TextStrokeColor3 = Color3.fromRGB(80, 0, 0)
pointer.TextStrokeTransparency = 0

pointer.TextScaled = true
pointer.Font = Enum.Font.GothamBlack
pointer.ZIndex = 20

pointer.Parent = gui

--==================================================
-- RESULT
--==================================================

local result = Instance.new("TextLabel")
result.Name = "Result"

result.Size = UDim2.fromOffset(300, 55)
result.AnchorPoint = Vector2.new(0.5, 0.5)

result.BackgroundTransparency = 1
result.Text = ""

result.TextScaled = true
result.Font = Enum.Font.GothamMedium
result.TextStrokeTransparency = 0
result.ZIndex = 20

result.Parent = gui

--==================================================
-- RESIZE HANDLE
--==================================================

local resizeHandle = Instance.new("TextButton")
resizeHandle.Name = "ResizeHandle"

resizeHandle.Size = UDim2.fromOffset(30, 30)
resizeHandle.AnchorPoint = Vector2.new(0.5, 0.5)

resizeHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

resizeHandle.Text = "↘"
resizeHandle.TextColor3 = Color3.fromRGB(30, 30, 30)
resizeHandle.TextScaled = true
resizeHandle.Font = Enum.Font.GothamBold

resizeHandle.ZIndex = 30
resizeHandle.Parent = gui

local resizeCorner = Instance.new("UICorner")
resizeCorner.CornerRadius = UDim.new(1, 0)
resizeCorner.Parent = resizeHandle

--==================================================
-- SEPARATE CONTROL GUI
--==================================================

local controlFrame = Instance.new("Frame")
controlFrame.Name = "OutcomeControl"

controlFrame.Size = UDim2.fromOffset(210, 175)
controlFrame.Position = UDim2.fromOffset(25, 250)

controlFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
controlFrame.BackgroundTransparency = 0.05

controlFrame.Active = true
controlFrame.ZIndex = 50
controlFrame.Parent = gui

local controlCorner = Instance.new("UICorner")
controlCorner.CornerRadius = UDim.new(0, 12)
controlCorner.Parent = controlFrame

local controlStroke = Instance.new("UIStroke")
controlStroke.Thickness = 2
controlStroke.Color = Color3.fromRGB(70, 70, 80)
controlStroke.Transparency = 0.2
controlStroke.Parent = controlFrame

--==================================================
-- CONTROL TITLE
--==================================================

local controlTitle = Instance.new("TextLabel")
controlTitle.Size = UDim2.new(1, -20, 0, 32)
controlTitle.Position = UDim2.fromOffset(10, 8)

controlTitle.BackgroundTransparency = 1
controlTitle.Text = "OUTCOME CONTROL"

controlTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
controlTitle.TextSize = 17
controlTitle.Font = Enum.Font.GothamBold

controlTitle.ZIndex = 51
controlTitle.Parent = controlFrame

--==================================================
-- CURRENT MODE
--==================================================

local modeLabel = Instance.new("TextLabel")
modeLabel.Size = UDim2.new(1, -20, 0, 25)
modeLabel.Position = UDim2.fromOffset(10, 38)

modeLabel.BackgroundTransparency = 1
modeLabel.Text = "MODE: RANDOM"

modeLabel.TextColor3 = Color3.fromRGB(190, 190, 200)
modeLabel.TextSize = 14
modeLabel.Font = Enum.Font.GothamMedium

modeLabel.ZIndex = 51
modeLabel.Parent = controlFrame

--==================================================
-- BUTTON CREATOR
--==================================================

local function createControlButton(name, text, position, color)

	local button = Instance.new("TextButton")

	button.Name = name
	button.Size = UDim2.fromOffset(58, 42)
	button.Position = position

	button.BackgroundColor3 = color

	button.Text = text
	button.TextColor3 = Color3.fromRGB(255, 255, 255)

	button.TextSize = 13
	button.Font = Enum.Font.GothamBold

	button.AutoButtonColor = false
	button.ZIndex = 52

	button.Parent = controlFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button

	return button
end

local randomButton = createControlButton(
	"RandomButton",
	"RANDOM",
	UDim2.fromOffset(10, 75),
	Color3.fromRGB(70, 70, 80)
)

local winButton = createControlButton(
	"WinButton",
	"WIN",
	UDim2.fromOffset(76, 75),
	Color3.fromRGB(35, 175, 75)
)

local loseButton = createControlButton(
	"LoseButton",
	"LOSE",
	UDim2.fromOffset(142, 75),
	Color3.fromRGB(210, 45, 55)
)

--==================================================
-- CONTROL STATUS
--==================================================

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 30)
statusLabel.Position = UDim2.fromOffset(10, 128)

statusLabel.BackgroundTransparency = 1

statusLabel.Text = "Next spin: RANDOM"

statusLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
statusLabel.TextSize = 13
statusLabel.Font = Enum.Font.GothamMedium

statusLabel.ZIndex = 51
statusLabel.Parent = controlFrame

--==================================================
-- UPDATE MODE
--==================================================

local function updateMode(mode)

	selectedMode = mode

	if mode == "WIN" then

		modeLabel.Text = "MODE: FORCE WIN"
		modeLabel.TextColor3 = Color3.fromRGB(70, 255, 110)

		statusLabel.Text = "Next spin: WIN"
		statusLabel.TextColor3 = Color3.fromRGB(70, 255, 110)

	elseif mode == "LOSE" then

		modeLabel.Text = "MODE: FORCE LOSE"
		modeLabel.TextColor3 = Color3.fromRGB(255, 70, 80)

		statusLabel.Text = "Next spin: LOSE"
		statusLabel.TextColor3 = Color3.fromRGB(255, 70, 80)

	else

		modeLabel.Text = "MODE: RANDOM"
		modeLabel.TextColor3 = Color3.fromRGB(190, 190, 200)

		statusLabel.Text = "Next spin: RANDOM"
		statusLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	end
end

randomButton.MouseButton1Click:Connect(function()
	updateMode("RANDOM")
end)

winButton.MouseButton1Click:Connect(function()
	updateMode("WIN")
end)

loseButton.MouseButton1Click:Connect(function()
	updateMode("LOSE")
end)

--==================================================
-- DRAG CONTROL GUI
--==================================================

local controlDragging = false
local controlDragStart
local controlStartPosition

controlFrame.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		controlDragging = true

		controlDragStart = input.Position
		controlStartPosition = controlFrame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)

	if not controlDragging then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then

		local delta = input.Position - controlDragStart

		controlFrame.Position = UDim2.new(
			controlStartPosition.X.Scale,
			controlStartPosition.X.Offset + delta.X,

			controlStartPosition.Y.Scale,
			controlStartPosition.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		controlDragging = false
	end
end)

--==================================================
-- UPDATE WHEEL UI
--==================================================

local function updateUIPositions()

	local size = wheel.AbsoluteSize.X

	pointer.Position = UDim2.new(
		wheel.Position.X.Scale,
		wheel.Position.X.Offset,

		wheel.Position.Y.Scale,
		wheel.Position.Y.Offset - size / 2 - 7
	)

	spinButton.Position = wheel.Position

	local buttonSize = math.clamp(
		size * 0.21,
		55,
		120
	)

	spinButton.Size = UDim2.fromOffset(
		buttonSize,
		buttonSize
	)

	result.Position = UDim2.new(
		wheel.Position.X.Scale,
		wheel.Position.X.Offset,

		wheel.Position.Y.Scale,
		wheel.Position.Y.Offset + size / 2 + 45
	)

	resizeHandle.Position = UDim2.new(
		wheel.Position.X.Scale,
		wheel.Position.X.Offset + size / 2,

		wheel.Position.Y.Scale,
		wheel.Position.Y.Offset + size / 2
	)
end

wheel:GetPropertyChangedSignal("AbsoluteSize"):Connect(
	updateUIPositions
)

wheel:GetPropertyChangedSignal("Position"):Connect(
	updateUIPositions
)

updateUIPositions()

--==================================================
-- DRAG WHEEL
--==================================================

local dragging = false
local dragStart
local startPosition

wheel.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		dragging = true

		dragStart = input.Position
		startPosition = wheel.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)

	if not dragging then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then

		local delta = input.Position - dragStart

		wheel.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,

			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		dragging = false
	end
end)

--==================================================
-- RESIZE WHEEL
--==================================================

local resizing = false
local resizeStart
local originalSize

resizeHandle.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		resizing = true

		resizeStart = input.Position
		originalSize = wheel.AbsoluteSize.X
	end
end)

UserInputService.InputChanged:Connect(function(input)

	if not resizing then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then

		local delta = input.Position - resizeStart

		local newSize = math.clamp(
			originalSize + delta.X,
			180,
			700
		)

		wheel.Size = UDim2.fromOffset(
			newSize,
			newSize
		)

		updateUIPositions()
	end
end)

UserInputService.InputEnded:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		resizing = false
	end
end)

--==================================================
-- POINTER ANIMATION
--==================================================

local pointerConnection

local function stopPointerAnimation()

	if pointerConnection then

		pointerConnection:Disconnect()
		pointerConnection = nil
	end

	local tween = TweenService:Create(
		pointer,

		TweenInfo.new(
			0.12,
			Enum.EasingStyle.Back,
			Enum.EasingDirection.Out
		),

		{
			Rotation = 0
		}
	)

	tween:Play()
end

local function animatePointer(duration)

	local startTime = os.clock()
	local lastSection = nil

	if pointerConnection then
		pointerConnection:Disconnect()
	end

	pointerConnection = RunService.RenderStepped:Connect(function()

		local elapsed = os.clock() - startTime

		if elapsed >= duration then

			stopPointerAnimation()
			return
		end

		local normalizedRotation =
			((wheel.Rotation % 360) + 360) % 360

		local pointerAngle =
			(-normalizedRotation) % 360

		local section =
			math.floor(
				(pointerAngle + SECTION_SIZE / 2)
				/ SECTION_SIZE
			) % SECTION_COUNT

		if section ~= lastSection then

			lastSection = section

			local direction

			if section % 2 == 0 then
				direction = -1
			else
				direction = 1
			end

			local flick = TweenService:Create(
				pointer,

				TweenInfo.new(
					0.045,
					Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out
				),

				{
					Rotation = direction * 13
				}
			)

			flick:Play()

			task.delay(0.06, function()

				if spinning then

					TweenService:Create(
						pointer,

						TweenInfo.new(
							0.07,
							Enum.EasingStyle.Quad,
							Enum.EasingDirection.Out
						),

						{
							Rotation = 0
						}
					):Play()
				end
			end)
		end
	end)
end

--==================================================
-- RESULT DETECTION
--==================================================

local function getLandedResult(rotation)

	local normalized =
		((rotation % 360) + 360) % 360

	local pointerAngle =
		(-normalized) % 360

	local sectionIndex =
		math.floor(
			(pointerAngle + SECTION_SIZE / 2)
			/ SECTION_SIZE
		) % SECTION_COUNT

	-- Your wheel image:
	-- 0 = WIN
	-- 1 = LOSE
	-- 2 = WIN
	-- 3 = LOSE
	-- etc.

	if sectionIndex % 2 == 0 then
		return "WIN"
	else
		return "LOSE"
	end
end

--==================================================
-- FIND SECTION FOR DESIRED RESULT
--==================================================

local function chooseSectionForResult(desiredResult)

	local sections = {}

	for section = 0, SECTION_COUNT - 1 do

		local sectionResult

		if section % 2 == 0 then
			sectionResult = "WIN"
		else
			sectionResult = "LOSE"
		end

		if sectionResult == desiredResult then

			table.insert(
				sections,
				section
			)
		end
	end

	return sections[
		math.random(1, #sections)
	]
end

--==================================================
-- SPIN
--==================================================

local spinning = false
local currentRotation = 0

spinButton.MouseButton1Click:Connect(function()

	if spinning then
		return
	end

	spinning = true

	spinButton.Text = "..."
	result.Text = ""

	--==================================================
	-- DETERMINE OUTCOME
	--==================================================

	local desiredResult

	if selectedMode == "WIN" then

		desiredResult = "WIN"

	elseif selectedMode == "LOSE" then

		desiredResult = "LOSE"

	else

		-- RANDOM MODE
		if math.random(1, 2) == 1 then
			desiredResult = "WIN"
		else
			desiredResult = "LOSE"
		end
	end

	--==================================================
	-- CHOOSE ACTUAL SECTION
	--==================================================

	local chosenSection =
		chooseSectionForResult(
			desiredResult
		)

	-- Center of section
	local sectionAngle =
		chosenSection * SECTION_SIZE

	-- Small variation while remaining inside section
	local offset =
		math.random(-7, 7)

	sectionAngle =
		sectionAngle + offset

	--==================================================
	-- CALCULATE ROTATION
	--==================================================

	local currentNormalized =
		((currentRotation % 360) + 360) % 360

	-- Wheel rotates clockwise.
	-- Pointer stays fixed at top.
	local desiredRotation =
		(-sectionAngle) % 360

	local difference =
		(desiredRotation - currentNormalized) % 360

	local rotations =
		math.random(6, 9)

	local targetRotation =
		currentRotation
		+ rotations * 360
		+ difference

	local spinDuration = 5.5

	--==================================================
	-- POINTER
	--==================================================

	task.spawn(function()
		animatePointer(spinDuration)
	end)

	--==================================================
	-- SPIN WHEEL
	--==================================================

	local tween = TweenService:Create(

		wheel,

		TweenInfo.new(
			spinDuration,
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.Out
		),

		{
			Rotation = targetRotation
		}
	)

	tween:Play()

	tween.Completed:Wait()

	currentRotation =
		targetRotation

	stopPointerAnimation()

	--==================================================
	-- CHECK ACTUAL LANDING
	--==================================================

	local landedResult =
		getLandedResult(
			currentRotation
		)

	--==================================================
	-- SHOW RESULT
	--==================================================

	if landedResult == "WIN" then

		result.Text = "YOU WIN!"

		result.TextColor3 =
			Color3.fromRGB(
				50,
				255,
				100
			)

	else

		result.Text = "YOU LOSE!"

		result.TextColor3 =
			Color3.fromRGB(
				255,
				50,
				50
			)
	end

	spinButton.Text = "SPIN"

	spinning = false

	--==================================================
	-- AFTER ONE SPIN, RETURN TO RANDOM
	--==================================================

	-- Remove these two lines if you want the selected
	-- outcome to stay active for every spin.
	selectedMode = "RANDOM"
	updateMode("RANDOM")
end)

--==================================================
-- START RANDOM MODE
--==================================================

updateMode("RANDOM")
