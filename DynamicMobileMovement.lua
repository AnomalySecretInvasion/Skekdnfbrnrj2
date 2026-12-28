local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local playerScripts = player:WaitForChild("PlayerScripts")
local camera = workspace.CurrentCamera

local playerModule = require(playerScripts:WaitForChild("PlayerModule"))
local controls = playerModule:GetControls()

pcall(function()
	player.DevTouchMovementMode = Enum.DevTouchMovementMode.Scriptable
end)

local targetRoot = CoreGui
if not pcall(function() local _ = CoreGui.Name end) then
	targetRoot = playerGui
end

local config = {
	autoRunEnabled = true,
	mode = "Dynamic",
	transparency = 0.58,
	color = Color3.fromRGB(28, 30, 33),
	strokeColor = Color3.fromRGB(220, 225, 230),
	autoRunType = "Camera",
	lockButtonEnabled = false,
	fixedPos = UDim2.new(0, 115, 1, -135),
	lockBtnPos = UDim2.new(0, 185, 1, -210),
	toggleBtnPos = UDim2.new(1, -110, 0, 12),
	autoRunZonePos = UDim2.new(0, 115, 0.36, 0)
}

local state = {
	activeInput = nil,
	originPos = Vector2.zero,
	moveVector = Vector2.zero,
	autoRunActive = false,
	autoRunLocked = false,
	autoRunHovered = false,
	lockedWorldDir = Vector3.zero,
	menuOpen = false
}

local maxDrag = 70
local activeTweens = {}
local hideGeneration = 0

local gui = Instance.new("ScreenGui")
gui.Name = "DynamicThumbstickCore"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = -100
gui.Parent = targetRoot

local overlayGui = Instance.new("ScreenGui")
overlayGui.Name = "MovementCustomizeCoreOverlay"
overlayGui.ResetOnSpawn = false
overlayGui.IgnoreGuiInset = true
overlayGui.DisplayOrder = 100
overlayGui.Parent = targetRoot

local touchZone = Instance.new("Frame")
touchZone.Name = "TouchZone"
touchZone.Size = UDim2.new(0.5, 0, 0.5, 0)
touchZone.Position = UDim2.new(0, 0, 0.5, 0)
touchZone.BackgroundTransparency = 1
touchZone.Active = false
touchZone.Parent = gui

local startRing = Instance.new("Frame")
startRing.Size = UDim2.new(0, 26, 0, 26)
startRing.AnchorPoint = Vector2.new(0.5, 0.5)
startRing.BackgroundColor3 = config.color
startRing.BackgroundTransparency = 1
startRing.BorderSizePixel = 0
startRing.Visible = false
startRing.Active = false
startRing.Parent = gui
Instance.new("UICorner", startRing).CornerRadius = UDim.new(1, 0)

local startRingScale = Instance.new("UIScale")
startRingScale.Scale = 0.5
startRingScale.Parent = startRing

local line = Instance.new("Frame")
line.AnchorPoint = Vector2.new(0.5, 0.5)
line.BackgroundColor3 = config.color
line.BackgroundTransparency = 1
line.BorderSizePixel = 0
line.Visible = false
line.Active = false
line.Parent = gui
Instance.new("UICorner", line).CornerRadius = UDim.new(1, 0)

local outerRing = Instance.new("Frame")
outerRing.Size = UDim2.new(0, 92, 0, 92)
outerRing.AnchorPoint = Vector2.new(0.5, 0.5)
outerRing.BackgroundColor3 = config.color
outerRing.BackgroundTransparency = 1
outerRing.BorderSizePixel = 0
outerRing.Visible = false
outerRing.Active = false
outerRing.Parent = gui
Instance.new("UICorner", outerRing).CornerRadius = UDim.new(1, 0)

local outerRingScale = Instance.new("UIScale")
outerRingScale.Scale = 0.6
outerRingScale.Parent = outerRing

local outerStroke = Instance.new("UIStroke")
outerStroke.Color = config.strokeColor
outerStroke.Transparency = 1
outerStroke.Thickness = 1.5
outerStroke.Parent = outerRing

local thumbKnob = Instance.new("Frame")
thumbKnob.Size = UDim2.new(0, 52, 0, 52)
thumbKnob.AnchorPoint = Vector2.new(0.5, 0.5)
thumbKnob.Position = UDim2.new(0.5, 0, 0.5, 0)
thumbKnob.BackgroundColor3 = config.color
thumbKnob.BackgroundTransparency = 1
thumbKnob.BorderSizePixel = 0
thumbKnob.Active = false
thumbKnob.Parent = outerRing
Instance.new("UICorner", thumbKnob).CornerRadius = UDim.new(1, 0)

local thumbKnobScale = Instance.new("UIScale")
thumbKnobScale.Scale = 0.7
thumbKnobScale.Parent = thumbKnob

local knobStroke = Instance.new("UIStroke")
knobStroke.Color = config.strokeColor
knobStroke.Transparency = 1
knobStroke.Thickness = 1
knobStroke.Parent = thumbKnob

local autoBadge = Instance.new("TextLabel")
autoBadge.Size = UDim2.new(0, 22, 0, 22)
autoBadge.AnchorPoint = Vector2.new(0.5, 0.5)
autoBadge.Position = UDim2.new(0.5, 0, 0, -14)
autoBadge.BackgroundColor3 = Color3.fromRGB(40, 175, 105)
autoBadge.BackgroundTransparency = 0.1
autoBadge.Text = "A"
autoBadge.Font = Enum.Font.GothamBold
autoBadge.TextSize = 12
autoBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
autoBadge.Visible = false
autoBadge.Parent = outerRing
Instance.new("UICorner", autoBadge).CornerRadius = UDim.new(1, 0)

local autoRunZone = Instance.new("Frame")
autoRunZone.Name = "AutoRunSnapZone"
autoRunZone.Size = UDim2.new(0, 54, 0, 54)
autoRunZone.AnchorPoint = Vector2.new(0.5, 0.5)
autoRunZone.Position = config.autoRunZonePos
autoRunZone.BackgroundColor3 = Color3.fromRGB(24, 26, 30)
autoRunZone.BackgroundTransparency = 1
autoRunZone.BorderSizePixel = 0
autoRunZone.Visible = false
autoRunZone.Active = false
autoRunZone.Parent = gui
Instance.new("UICorner", autoRunZone).CornerRadius = UDim.new(1, 0)

local autoRunZoneScale = Instance.new("UIScale")
autoRunZoneScale.Scale = 0.75
autoRunZoneScale.Parent = autoRunZone

local autoRunZoneStroke = Instance.new("UIStroke")
autoRunZoneStroke.Color = Color3.fromRGB(220, 225, 230)
autoRunZoneStroke.Transparency = 1
autoRunZoneStroke.Thickness = 2
autoRunZoneStroke.Parent = autoRunZone

local autoRunZoneIcon = Instance.new("TextLabel")
autoRunZoneIcon.Size = UDim2.new(1, 0, 1, 0)
autoRunZoneIcon.BackgroundTransparency = 1
autoRunZoneIcon.Text = "▲"
autoRunZoneIcon.Font = Enum.Font.GothamBold
autoRunZoneIcon.TextSize = 18
autoRunZoneIcon.TextColor3 = Color3.fromRGB(240, 244, 248)
autoRunZoneIcon.TextTransparency = 1
autoRunZoneIcon.Parent = autoRunZone

local lockButton = Instance.new("TextButton")
lockButton.Name = "AutoRunLockBtn"
lockButton.Size = UDim2.new(0, 44, 0, 44)
lockButton.Position = config.lockBtnPos
lockButton.BackgroundColor3 = Color3.fromRGB(25, 27, 29)
lockButton.BackgroundTransparency = 0.25
lockButton.Text = "Unlock"
lockButton.Font = Enum.Font.GothamBold
lockButton.TextSize = 9
lockButton.TextColor3 = Color3.fromRGB(220, 225, 230)
lockButton.Visible = false
lockButton.AutoButtonColor = false
lockButton.Parent = overlayGui
Instance.new("UICorner", lockButton).CornerRadius = UDim.new(1, 0)

local lockBtnStroke = Instance.new("UIStroke")
lockBtnStroke.Color = Color3.fromRGB(220, 225, 230)
lockBtnStroke.Transparency = 0.65
lockBtnStroke.Thickness = 1.5
lockBtnStroke.Parent = lockButton

local floatingToggleBtn = Instance.new("ImageButton")
floatingToggleBtn.Name = "MovementSettingsToggle"
floatingToggleBtn.Size = UDim2.new(0, 36, 0, 36)
floatingToggleBtn.Position = config.toggleBtnPos
floatingToggleBtn.BackgroundColor3 = Color3.fromRGB(18, 19, 22)
floatingToggleBtn.BackgroundTransparency = 0.22
floatingToggleBtn.AutoButtonColor = false
floatingToggleBtn.Parent = overlayGui
Instance.new("UICorner", floatingToggleBtn).CornerRadius = UDim.new(1, 0)

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(255, 255, 255)
toggleStroke.Transparency = 0.82
toggleStroke.Thickness = 1
toggleStroke.Parent = floatingToggleBtn

local toggleIcon = Instance.new("ImageLabel")
toggleIcon.Size = UDim2.new(0, 18, 0, 18)
toggleIcon.Position = UDim2.new(0.5, -9, 0.5, -9)
toggleIcon.BackgroundTransparency = 1
toggleIcon.Image = "rbxasset://textures/ui/Controls/TouchTapIcon.png"
toggleIcon.ImageColor3 = Color3.fromRGB(245, 246, 248)
toggleIcon.Parent = floatingToggleBtn

local function cancelTweens()
	for _, t in ipairs(activeTweens) do
		t:Cancel()
	end
	table.clear(activeTweens)
end

local function playTween(inst, info, props)
	local t = TweenService:Create(inst, info, props)
	table.insert(activeTweens, t)
	t:Play()
	return t
end

local function applyTheme()
	startRing.BackgroundColor3 = config.color
	line.BackgroundColor3 = config.color
	outerRing.BackgroundColor3 = config.color
	thumbKnob.BackgroundColor3 = config.color
	outerStroke.Color = config.strokeColor
	knobStroke.Color = config.strokeColor
	if state.activeInput or state.autoRunActive or config.mode == "Fixed" then
		local baseT = math.clamp(config.transparency + 0.24, 0, 0.96)
		local startT = math.clamp(config.transparency + 0.14, 0, 0.95)
		startRing.BackgroundTransparency = startT
		outerRing.BackgroundTransparency = baseT
		outerStroke.Transparency = math.clamp(config.transparency + 0.2, 0, 0.95)
		thumbKnob.BackgroundTransparency = config.transparency
		knobStroke.Transparency = math.clamp(config.transparency + 0.16, 0, 0.95)
		line.BackgroundTransparency = math.clamp(config.transparency + 0.15, 0, 0.95)
	end
end

local function updateAutoRunZoneVisual(visibilityAlpha, isHovered)
	if not config.autoRunEnabled or visibilityAlpha <= 0.02 then
		if autoRunZone.Visible then
			local hideInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(autoRunZone, hideInfo, {BackgroundTransparency = 1}):Play()
			TweenService:Create(autoRunZoneStroke, hideInfo, {Transparency = 1}):Play()
			local t = TweenService:Create(autoRunZoneIcon, hideInfo, {TextTransparency = 1})
			t:Play()
			t.Completed:Connect(function()
				if autoRunZoneIcon.TextTransparency >= 0.98 then
					autoRunZone.Visible = false
				end
			end)
		end
		return
	end

	autoRunZone.Visible = true
	local targetBgTrans = isHovered and 0.12 or (1 - (visibilityAlpha * 0.72))
	local targetStrokeTrans = isHovered and 0.05 or (1 - (visibilityAlpha * 0.85))
	local targetIconTrans = isHovered and 0 or (1 - visibilityAlpha)
	local targetScale = isHovered and 1.22 or (0.85 + visibilityAlpha * 0.15)
	local targetBgColor = isHovered and Color3.fromRGB(40, 175, 105) or Color3.fromRGB(24, 26, 30)
local targetStrokeColor = isHovered and Color3.fromRGB(140, 245, 185) or config.strokeColor
local animInfo = TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
TweenService:Create(autoRunZoneScale, animInfo, {Scale = targetScale}):Play()
TweenService:Create(autoRunZone, TweenInfo.new(0.12), {
BackgroundTransparency = targetBgTrans,
BackgroundColor3 = targetBgColor
}):Play()
TweenService:Create(autoRunZoneStroke, TweenInfo.new(0.12), {
Transparency = targetStrokeTrans,
Color = targetStrokeColor
}):Play()
TweenService:Create(autoRunZoneIcon, TweenInfo.new(0.12), {
TextTransparency = targetIconTrans
}):Play()
end
local function showStick()
hideGeneration += 1
cancelTweens()
local springInfo = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local fadeInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
startRing.Visible = (config.mode == "Dynamic")
outerRing.Visible = true
line.Visible = false
startRingScale.Scale = 0.4
outerRingScale.Scale = 0.65
thumbKnobScale.Scale = 0.75
local baseT = math.clamp(config.transparency + 0.24, 0, 0.96)
local startT = math.clamp(config.transparency + 0.14, 0, 0.95)
playTween(startRingScale, springInfo, {Scale = 1})
playTween(outerRingScale, springInfo, {Scale = 1})
playTween(thumbKnobScale, springInfo, {Scale = 1.08})
playTween(startRing, fadeInfo, {BackgroundTransparency = startT})
playTween(outerRing, fadeInfo, {BackgroundTransparency = baseT})
playTween(outerStroke, fadeInfo, {Transparency = math.clamp(config.transparency + 0.2, 0, 0.95)})
playTween(thumbKnob, fadeInfo, {BackgroundTransparency = config.transparency})
playTween(knobStroke, fadeInfo, {Transparency = math.clamp(config.transparency + 0.16, 0, 0.95)})
playTween(line, fadeInfo, {BackgroundTransparency = math.clamp(config.transparency + 0.15, 0, 0.95)})
end
local function setFixedOrigin()
local vp = camera.ViewportSize
local x = config.fixedPos.X.Offset
local y = vp.Y + config.fixedPos.Y.Offset
state.originPos = Vector2.new(x, y)
startRing.Position = UDim2.fromOffset(x, y)
outerRing.Position = UDim2.fromOffset(x, y)
end
local function hideStick(forceHide)
local wasHovered = state.autoRunHovered
state.activeInput = nil
state.autoRunHovered = false
updateAutoRunZoneVisual(0, false)
if wasHovered and config.autoRunEnabled and not forceHide then
state.autoRunActive = true
autoBadge.Visible = true
local cf = camera.CFrame
local fwd = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
local rgt = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
if fwd.Magnitude > 0 then fwd = fwd.Unit end
if rgt.Magnitude > 0 then rgt = rgt.Unit end
local world = (fwd * -state.moveVector.Y) + (rgt * state.moveVector.X)
state.lockedWorldDir = world.Magnitude > 0 and world.Unit or fwd
local snapPos = autoRunZone.AbsolutePosition + (autoRunZone.AbsoluteSize * 0.5)
local snapInfo = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
playTween(outerRing, snapInfo, {Position = UDim2.fromOffset(snapPos.X, snapPos.Y)})
playTween(thumbKnobScale, snapInfo, {Scale = 0.95})
line.Visible = false
return
end
if state.autoRunActive and not forceHide then
autoBadge.Visible = true
return
end
state.autoRunActive = false
state.autoRunLocked = false
autoBadge.Visible = false
lockButton.Text = "Unlock"
lockBtnStroke.Color = Color3.fromRGB(220, 225, 230)
state.moveVector = Vector2.zero
hideGeneration += 1
local gen = hideGeneration
cancelTweens()
local springInfo = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local fadeInfo = TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
playTween(thumbKnobScale, springInfo, {Scale = 1})
if config.mode == "Fixed" then
setFixedOrigin()
playTween(outerRing, springInfo, {Position = UDim2.fromOffset(state.originPos.X, state.originPos.Y)})
line.Visible = false
return
end
playTween(outerRingScale, fadeInfo, {Scale = 0.65})
playTween(startRingScale, fadeInfo, {Scale = 0.4})
playTween(outerRing, springInfo, {Position = UDim2.fromOffset(state.originPos.X, state.originPos.Y), BackgroundTransparency = 1})
if line.Visible then
playTween(line, springInfo, {Position = UDim2.fromOffset(state.originPos.X, state.originPos.Y), Size = UDim2.fromOffset(0, 3), BackgroundTransparency = 1})
end
playTween(startRing, fadeInfo, {BackgroundTransparency = 1})
playTween(outerStroke, fadeInfo, {Transparency = 1})
playTween(thumbKnob, fadeInfo, {BackgroundTransparency = 1})
local last = playTween(knobStroke, fadeInfo, {Transparency = 1})
last.Completed:Connect(function()
if hideGeneration == gen then
startRing.Visible = false
outerRing.Visible = false
line.Visible = false
end
end)
end
local function updateStick(currentPos)
local delta = currentPos - state.originPos
local dist = delta.Magnitude
local clamped = dist > maxDrag and (delta.Unit * maxDrag) or delta
local visualPos = state.originPos + clamped
outerRing.Position = UDim2.fromOffset(visualPos.X, visualPos.Y)
if dist > 4 then
local mid = (state.originPos + visualPos) / 2
line.Visible = true
line.Size = UDim2.fromOffset(clamped.Magnitude, 3)
line.Position = UDim2.fromOffset(mid.X, mid.Y)
line.Rotation = math.deg(math.atan2(clamped.Y, clamped.X))
state.moveVector = clamped / maxDrag
else
line.Visible = false
state.moveVector = Vector2.zero
end
if config.autoRunEnabled then
local zoneCenter = autoRunZone.AbsolutePosition + (autoRunZone.AbsoluteSize * 0.5)
local distToZone = (currentPos - zoneCenter).Magnitude
local isMovingUp = state.moveVector.Y < -0.25
if isMovingUp or distToZone < 160 then
local proximity = math.clamp(1 - ((distToZone - 38) / 140), 0, 1)
local isHovered = distToZone <= 42
if isHovered ~= state.autoRunHovered or proximity > 0.05 then
state.autoRunHovered = isHovered
updateAutoRunZoneVisual(proximity, isHovered)
end
else
if state.autoRunHovered or autoRunZone.Visible then
state.autoRunHovered = false
updateAutoRunZoneVisual(0, false)
end
end
end
end
local function isHittingGameUI(pos)
for _, root in ipairs({CoreGui, playerGui}) do
local hit = false
pcall(function()
for _, obj in ipairs(root:GetGuiObjectsAtPosition(pos.X, pos.Y)) do
if obj ~= touchZone
and not obj:IsDescendantOf(gui)
and obj.Visible
then
local isInteractable = obj:IsA("GuiButton") or obj:IsA("TextBox") or obj:IsA("ScrollingFrame") or obj.Active
local isVisiblePanel = (obj:IsA("Frame") or obj:IsA("ImageLabel") or obj:IsA("TextLabel")) and obj.BackgroundTransparency < 0.95
if isInteractable or isVisiblePanel then
hit = true
break
end
end
end
end)
if hit then return true end
end
return false
end
local function isInsideTouchZone(pos)
local absPos = touchZone.AbsolutePosition
local absSize = touchZone.AbsoluteSize
return pos.X >= absPos.X and pos.X <= absPos.X + absSize.X
and pos.Y >= absPos.Y and pos.Y <= absPos.Y + absSize.Y
end
do
local dragInput = nil
local dragStart = Vector2.zero
local startBtnPos = UDim2.new()
local moved = false
lockButton.InputBegan:Connect(function(input)
if dragInput == nil and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
dragInput = input
moved = false
dragStart = Vector2.new(input.Position.X, input.Position.Y)
startBtnPos = lockButton.Position
end
end)
UserInputService.InputChanged:Connect(function(input)
if input == dragInput then
local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
if delta.Magnitude > 6 then
moved = true
lockButton.Position = UDim2.new(startBtnPos.X.Scale, startBtnPos.X.Offset + delta.X, startBtnPos.Y.Scale, startBtnPos.Y.Offset + delta.Y)
config.lockBtnPos = lockButton.Position
end
end
end)
UserInputService.InputEnded:Connect(function(input)
if input == dragInput then
dragInput = nil
if not moved and state.autoRunActive then
state.autoRunLocked = not state.autoRunLocked
if state.autoRunLocked then
lockButton.Text = "Locked"
lockBtnStroke.Color = Color3.fromRGB(95, 210, 130)
else
lockButton.Text = "Unlock"
lockBtnStroke.Color = Color3.fromRGB(220, 225, 230)
end
end
end
end)
end
UserInputService.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed then return end
if state.autoRunActive and state.autoRunLocked then return end
if state.activeInput == nil and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
local pos = Vector2.new(input.Position.X, input.Position.Y)
if not isInsideTouchZone(pos) then return end
if isHittingGameUI(pos) then return end
if state.autoRunActive and not state.autoRunLocked then
state.autoRunActive = false
autoBadge.Visible = false
end
state.activeInput = input
if config.mode == "Dynamic" then
state.originPos = pos
startRing.Position = UDim2.fromOffset(state.originPos.X, state.originPos.Y)
outerRing.Position = UDim2.fromOffset(state.originPos.X, state.originPos.Y)
else
setFixedOrigin()
end
showStick()
if config.mode == "Fixed" then
updateStick(pos)
end
end
end)
UserInputService.InputChanged:Connect(function(input)
if input == state.activeInput then
if state.autoRunActive and state.autoRunLocked then return end
updateStick(Vector2.new(input.Position.X, input.Position.Y))
end
end)
UserInputService.InputEnded:Connect(function(input)
if input == state.activeInput then
hideStick(false)
end
end)
local menuFrame = Instance.new("Frame")
menuFrame.Name = "MovementCustomizeWindow"
menuFrame.Size = UDim2.new(0, 326, 0, 384)
menuFrame.Position = UDim2.new(0.5, -163, 0.5, -192)
menuFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
menuFrame.BackgroundTransparency = 0.04
menuFrame.BorderSizePixel = 0
menuFrame.Visible = false
menuFrame.Active = true
menuFrame.Parent = overlayGui
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 18)
local menuScale = Instance.new("UIScale")
menuScale.Scale = 0.92
menuScale.Parent = menuFrame
local menuGradient = Instance.new("UIGradient")
menuGradient.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 32, 40)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 15, 19))
})
menuGradient.Rotation = 135
menuGradient.Parent = menuFrame
local menuStroke = Instance.new("UIStroke")
menuStroke.Color = Color3.fromRGB(255, 255, 255)
menuStroke.Transparency = 0.84
menuStroke.Thickness = 1.2
menuStroke.Parent = menuFrame
local headerBg = Instance.new("Frame")
headerBg.Size = UDim2.new(1, 0, 0, 56)
headerBg.BackgroundTransparency = 1
headerBg.Parent = menuFrame
local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.new(0, 8, 0, 8)
accentDot.Position = UDim2.new(0, 18, 0, 21)
accentDot.BackgroundColor3 = Color3.fromRGB(75, 160, 255)
accentDot.BorderSizePixel = 0
accentDot.Parent = headerBg
Instance.new("UICorner", accentDot).CornerRadius = UDim.new(1, 0)
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -76, 0, 22)
titleLabel.Position = UDim2.new(0, 34, 0, 14)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Movement Studio"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextColor3 = Color3.fromRGB(248, 250, 252)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = headerBg
local subTitleLabel = Instance.new("TextLabel")
subTitleLabel.Size = UDim2.new(1, -76, 0, 14)
subTitleLabel.Position = UDim2.new(0, 34, 0, 35)
subTitleLabel.BackgroundTransparency = 1
subTitleLabel.Text = "Joystick & AutoRun Preferences"
subTitleLabel.Font = Enum.Font.GothamMedium
subTitleLabel.TextSize = 11
subTitleLabel.TextColor3 = Color3.fromRGB(145, 154, 168)
subTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
subTitleLabel.Parent = headerBg
local headerDivider = Instance.new("Frame")
headerDivider.Size = UDim2.new(1, -32, 0, 1)
headerDivider.Position = UDim2.new(0, 16, 0, 56)
headerDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
headerDivider.BackgroundTransparency = 0.9
headerDivider.BorderSizePixel = 0
headerDivider.Parent = menuFrame
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -44, 0, 13)
closeBtn.BackgroundColor3 = Color3.fromRGB(36, 40, 48)
closeBtn.BackgroundTransparency = 0.2
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.TextColor3 = Color3.fromRGB(210, 218, 228)
closeBtn.AutoButtonColor = false
closeBtn.Parent = menuFrame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)
local closeStroke = Instance.new("UIStroke")
closeStroke.Color = Color3.fromRGB(255, 255, 255)
closeStroke.Transparency = 0.88
closeStroke.Thickness = 1
closeStroke.Parent = closeBtn
local listContainer = Instance.new("ScrollingFrame")
listContainer.Size = UDim2.new(1, -24, 1, -72)
listContainer.Position = UDim2.new(0, 12, 0, 64)
listContainer.BackgroundTransparency = 1
listContainer.BorderSizePixel = 0
listContainer.ScrollBarThickness = 2
listContainer.ScrollBarImageColor3 = Color3.fromRGB(120, 135, 155)
listContainer.CanvasSize = UDim2.new(0, 0, 0, 326)
listContainer.Parent = menuFrame
local uiList = Instance.new("UIListLayout")
uiList.Padding = UDim.new(0, 8)
uiList.SortOrder = Enum.SortOrder.LayoutOrder
uiList.Parent = listContainer
local function stylePillButton(btn, isPositive)
local targetBg = isPositive and Color3.fromRGB(45, 125, 245) or Color3.fromRGB(38, 42, 50)
local targetStroke = isPositive and Color3.fromRGB(115, 180, 255) or Color3.fromRGB(255, 255, 255)
local targetStrokeTrans = isPositive and 0.45 or 0.88
TweenService:Create(btn, TweenInfo.new(0.16), {BackgroundColor3 = targetBg}):Play()
local st = btn:FindFirstChildOfClass("UIStroke")
if st then
TweenService:Create(st, TweenInfo.new(0.16), {Color = targetStroke, Transparency = targetStrokeTrans}):Play()
end
end
local function createOptionRow(order, labelText, descText, initialValueText, isAccentDefault, onClick)
local row = Instance.new("Frame")
row.Size = UDim2.new(1, -4, 0, 46)
row.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
row.BackgroundTransparency = 0.25
row.LayoutOrder = order
row.Parent = listContainer
Instance.new("UICorner", row).CornerRadius = UDim.new(0, 12)
local rowStroke = Instance.new("UIStroke")
rowStroke.Color = Color3.fromRGB(255, 255, 255)
rowStroke.Transparency = 0.92
rowStroke.Thickness = 1
rowStroke.Parent = row
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(0.56, 0, 0, 20)
lbl.Position = UDim2.new(0, 14, 0, 6)
lbl.BackgroundTransparency = 1
lbl.Text = labelText
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 13
lbl.TextColor3 = Color3.fromRGB(240, 244, 250)
lbl.TextXAlignment = Enum.TextXAlignment.Left
lbl.Parent = row
local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(0.56, 0, 0, 14)
sub.Position = UDim2.new(0, 14, 0, 25)
sub.BackgroundTransparency = 1
sub.Text = descText
sub.Font = Enum.Font.Gotham
sub.TextSize = 10
sub.TextColor3 = Color3.fromRGB(138, 148, 165)
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = row
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0.36, 0, 0, 30)
btn.Position = UDim2.new(0.61, 0, 0.5, -15)
btn.BackgroundColor3 = isAccentDefault and Color3.fromRGB(45, 125, 245) or Color3.fromRGB(38, 42, 50)
btn.BackgroundTransparency = 0.08
btn.Text = initialValueText
btn.Font = Enum.Font.GothamBold
btn.TextSize = 11
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.AutoButtonColor = false
btn.Parent = row
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
local btnStroke = Instance.new("UIStroke")
btnStroke.Color = isAccentDefault and Color3.fromRGB(115, 180, 255) or Color3.fromRGB(255, 255, 255)
btnStroke.Transparency = isAccentDefault and 0.45 or 0.88
btnStroke.Thickness = 1
btnStroke.Parent = btn
btn.MouseButton1Click:Connect(function()
onClick(btn)
end)
return btn
end
createOptionRow(1, "AutoRun", "Drag up to snap zone", "On", true, function(btn)
config.autoRunEnabled = not config.autoRunEnabled
btn.Text = config.autoRunEnabled and "On" or "Off"
stylePillButton(btn, config.autoRunEnabled)
if not config.autoRunEnabled then hideStick(true) end
end)
createOptionRow(2, "Stick Mode", "Dynamic or fixed spot", "Dynamic", true, function(btn)
if config.mode == "Dynamic" then
config.mode = "Fixed"
btn.Text = "Fixed"
stylePillButton(btn, false)
setFixedOrigin()
showStick()
else
config.mode = "Dynamic"
btn.Text = "Dynamic"
stylePillButton(btn, true)
hideStick(true)
end
end)
local alphas = {0.58, 0.78, 0.90, 0.30}
local alphaNames = {"Standard", "Subtle", "Ghost", "Bold"}
local alphaIdx = 1
createOptionRow(3, "Opacity", "Joystick transparency", alphaNames[1], false, function(btn)
alphaIdx = (alphaIdx % #alphas) + 1
config.transparency = alphas[alphaIdx]
btn.Text = alphaNames[alphaIdx]
applyTheme()
end)
local colorPresets = {
{name = "Obsidian", bg = Color3.fromRGB(28, 30, 33), st = Color3.fromRGB(220, 225, 230)},
{name = "Snow", bg = Color3.fromRGB(235, 238, 242), st = Color3.fromRGB(255, 255, 255)},
{name = "Cobalt", bg = Color3.fromRGB(45, 115, 225), st = Color3.fromRGB(140, 190, 255)},
{name = "Emerald", bg = Color3.fromRGB(40, 175, 105), st = Color3.fromRGB(140, 240, 180)},
{name = "Crimson", bg = Color3.fromRGB(210, 55, 65), st = Color3.fromRGB(255, 150, 155)}
}
local colorIdx = 1
createOptionRow(4, "Theme Color", "Ring & knob palette", colorPresets[1].name, false, function(btn)
colorIdx = (colorIdx % #colorPresets) + 1
config.color = colorPresets[colorIdx].bg
config.strokeColor = colorPresets[colorIdx].st
btn.Text = colorPresets[colorIdx].name
applyTheme()
end)
createOptionRow(5, "Run Direction", "Camera or world axis", "Camera", true, function(btn)
if config.autoRunType == "Camera" then
config.autoRunType = "WorldAxis"
btn.Text = "Axis"
stylePillButton(btn, false)
else
config.autoRunType = "Camera"
btn.Text = "Camera"
stylePillButton(btn, true)
end
end)
createOptionRow(6, "Lock Button", "Prevent accidental stop", "Off", false, function(btn)
config.lockButtonEnabled = not config.lockButtonEnabled
btn.Text = config.lockButtonEnabled and "On" or "Off"
stylePillButton(btn, config.lockButtonEnabled)
lockButton.Visible = config.lockButtonEnabled
if not config.lockButtonEnabled then
state.autoRunLocked = false
lockButton.Text = "Unlock"
lockBtnStroke.Color = Color3.fromRGB(220, 225, 230)
end
end)
local function toggleMenu()
state.menuOpen = not state.menuOpen
if state.menuOpen then
menuFrame.Visible = true
menuScale.Scale = 0.90
TweenService:Create(menuScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
else
local t = TweenService:Create(menuScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.92})
t:Play()
t.Completed:Connect(function()
if not state.menuOpen then
menuFrame.Visible = false
end
end)
end
floatingToggleBtn.BackgroundTransparency = state.menuOpen and 0.08 or 0.22
toggleStroke.Color = state.menuOpen and Color3.fromRGB(110, 185, 255) or Color3.fromRGB(255, 255, 255)
toggleStroke.Transparency = state.menuOpen and 0.35 or 0.82
end
closeBtn.MouseButton1Click:Connect(toggleMenu)
do
local dragInput = nil
local dragStart = Vector2.zero
local startPos = UDim2.new()
local moved = false
floatingToggleBtn.InputBegan:Connect(function(input)
if dragInput == nil and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
dragInput = input
moved = false
dragStart = Vector2.new(input.Position.X, input.Position.Y)
startPos = floatingToggleBtn.Position
end
end)
UserInputService.InputChanged:Connect(function(input)
if input == dragInput then
local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
if delta.Magnitude > 5 then
moved = true
floatingToggleBtn.Position = UDim2.new(
startPos.X.Scale, startPos.X.Offset + delta.X,
startPos.Y.Scale, startPos.Y.Offset + delta.Y
)
config.toggleBtnPos = floatingToggleBtn.Position
end
end
end)
UserInputService.InputEnded:Connect(function(input)
if input == dragInput then
dragInput = nil
if not moved then
toggleMenu()
end
end
end)
end
local lastInput3D = Vector3.zero
local lastRelToCam = true
RunService:BindToRenderStep("DynamicThumbstickMovement", Enum.RenderPriority.Input.Value, function()
local input3D = Vector3.zero
local relativeToCam = true
if state.autoRunActive then
if config.autoRunType == "Camera" then
input3D = Vector3.new(0, 0, -1)
relativeToCam = true
else
input3D = state.lockedWorldDir
relativeToCam = false
end
elseif state.moveVector.Magnitude > 0.05 then
input3D = Vector3.new(state.moveVector.X, 0, state.moveVector.Y)
relativeToCam = true
end
player:Move(input3D, relativeToCam)
if input3D ~= lastInput3D then
lastInput3D = input3D
player:SetAttribute("JoystickMoveVector", input3D)
end
if relativeToCam ~= lastRelToCam then
lastRelToCam = relativeToCam
player:SetAttribute("JoystickRelativeToCamera", relativeToCam)
end
end)
