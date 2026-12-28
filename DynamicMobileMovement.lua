local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local HapticService = game:GetService("HapticService")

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

local defaultConfig = {
	autoRunEnabled = true,
	mode = "Dynamic",
	transparency = 0.58,
	color = Color3.fromRGB(28, 30, 33),
	strokeColor = Color3.fromRGB(220, 225, 230),
	autoRunType = "Camera",
	lockButtonEnabled = false,
	jumpButtonEnabled = true,
	jumpScale = 1,
	stickScale = 1,
	deadzone = 0.05,
	hapticsEnabled = true,
	showLine = true,
	editLayout = false,
	fixedPos = UDim2.new(0, 115, 1, -135),
	lockBtnPos = UDim2.new(0, 185, 1, -210),
	jumpBtnPos = UDim2.new(1, -115, 1, -125),
	toggleBtnPos = UDim2.new(1, -110, 0, 12),
	autoRunZonePos = UDim2.new(0, 115, 0.36, 0)
}

local config = table.clone(defaultConfig)

local state = {
	activeInput = nil,
	originPos = Vector2.zero,
	moveVector = Vector2.zero,
	autoRunActive = false,
	autoRunLocked = false,
	autoRunHovered = false,
	lockedWorldDir = Vector3.zero,
	menuOpen = false,
	jumpHeld = false
}

local baseMaxDrag = 70
local activeTweens = {}
local hideGeneration = 0

local function playHaptic(intensity)
	if not config.hapticsEnabled then return end
	pcall(function()
		if HapticService:IsVibrationSupported(Enum.UserInputType.Gamepad1) then
			HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, intensity or 0.4)
			task.delay(0.04, function()
				HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, 0)
			end)
		end
	end)
end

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
touchZone.Active = true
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

local jumpButton = Instance.new("ImageButton")
jumpButton.Name = "CustomJumpButton"
jumpButton.Size = UDim2.new(0, 74, 0, 74)
jumpButton.AnchorPoint = Vector2.new(0.5, 0.5)
jumpButton.Position = config.jumpBtnPos
jumpButton.BackgroundColor3 = config.color
jumpButton.BackgroundTransparency = math.clamp(config.transparency + 0.14, 0, 0.94)
jumpButton.AutoButtonColor = false
jumpButton.Visible = config.jumpButtonEnabled
jumpButton.Parent = overlayGui
Instance.new("UICorner", jumpButton).CornerRadius = UDim.new(1, 0)

local jumpScale = Instance.new("UIScale")
jumpScale.Scale = config.jumpScale
jumpScale.Parent = jumpButton

local jumpStroke = Instance.new("UIStroke")
jumpStroke.Color = config.strokeColor
jumpStroke.Transparency = math.clamp(config.transparency + 0.16, 0, 0.94)
jumpStroke.Thickness = 1.5
jumpStroke.Parent = jumpButton

local jumpIcon = Instance.new("ImageLabel")
jumpIcon.Size = UDim2.new(0, 34, 0, 34)
jumpIcon.Position = UDim2.new(0.5, -17, 0.5, -17)
jumpIcon.BackgroundTransparency = 1
jumpIcon.Image = "rbxasset://textures/ui/Controls/JumpIcon.png"
jumpIcon.ImageColor3 = Color3.fromRGB(245, 247, 250)
jumpIcon.ImageTransparency = 0.15
jumpIcon.Parent = jumpButton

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

local function triggerNativeJump()
	local character = player.Character
	if not character then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Jump = true
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end

do
	local jumpInput = nil
	local dragStart = Vector2.zero
	local startPos = UDim2.new()

jumpButton.InputBegan:Connect(function(input)
if jumpInput == nil and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
jumpInput = input
if config.editLayout then
dragStart = Vector2.new(input.Position.X, input.Position.Y)
startPos = jumpButton.Position
else
state.jumpHeld = true
playHaptic(0.25)
triggerNativeJump()
TweenService:Create(jumpScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = config.jumpScale * 0.9}):Play()
TweenService:Create(jumpButton, TweenInfo.new(0.08), {BackgroundTransparency = math.clamp(config.transparency - 0.18, 0.05, 0.9)}):Play()
end
end
end)
UserInputService.InputChanged:Connect(function(input)
if input == jumpInput and config.editLayout then
local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
jumpButton.Position = UDim2.new(
startPos.X.Scale, startPos.X.Offset + delta.X,
startPos.Y.Scale, startPos.Y.Offset + delta.Y
)
config.jumpBtnPos = jumpButton.Position
end
end)
UserInputService.InputEnded:Connect(function(input)
if input == jumpInput then
jumpInput = nil
state.jumpHeld = false
TweenService:Create(jumpScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = config.jumpScale}):Play()
TweenService:Create(jumpButton, TweenInfo.new(0.14), {BackgroundTransparency = math.clamp(config.transparency + 0.14, 0, 0.94)}):Play()
end
end)
end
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
jumpButton.BackgroundColor3 = config.color
jumpButton.BackgroundTransparency = math.clamp(config.transparency + 0.14, 0, 0.94)
jumpStroke.Color = config.strokeColor
jumpStroke.Transparency = math.clamp(config.transparency + 0.16, 0, 0.94)
if state.activeInput or state.autoRunActive or config.mode == "Fixed" then
local baseT = math.clamp(config.transparency + 0.24, 0, 0.96)
local startT = math.clamp(config.transparency + 0.14, 0, 0.95)
startRing.BackgroundTransparency = startT
outerRing.BackgroundTransparency = baseT
outerStroke.Transparency = math.clamp(config.transparency + 0.2, 0, 0.95)
thumbKnob.BackgroundTransparency = config.transparency
knobStroke.Transparency = math.clamp(config.transparency + 0.16, 0, 0.95)
line.BackgroundTransparency = math.clamp(config.transparency + 0.15, 0, 0.95)
outerRingScale.Scale = config.stickScale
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
outerRingScale.Scale = 0.65 * config.stickScale
thumbKnobScale.Scale = 0.75
local baseT = math.clamp(config.transparency + 0.24, 0, 0.96)
local startT = math.clamp(config.transparency + 0.14, 0, 0.95)
playTween(startRingScale, springInfo, {Scale = config.stickScale})
playTween(outerRingScale, springInfo, {Scale = config.stickScale})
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
playHaptic(0.55)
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
playTween(outerRingScale, fadeInfo, {Scale = 0.65 * config.stickScale})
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
local maxDrag = baseMaxDrag * config.stickScale
local delta = currentPos - state.originPos
local dist = delta.Magnitude
local clamped = dist > maxDrag and (delta.Unit * maxDrag) or delta
local visualPos = state.originPos + clamped
outerRing.Position = UDim2.fromOffset(visualPos.X, visualPos.Y)
if dist > 4 then
if config.showLine then
local mid = (state.originPos + visualPos) / 2
line.Visible = true
line.Size = UDim2.fromOffset(clamped.Magnitude, 3)
line.Position = UDim2.fromOffset(mid.X, mid.Y)
line.Rotation = math.deg(math.atan2(clamped.Y, clamped.X))
else
line.Visible = false
end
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
if isHovered and not state.autoRunHovered then
playHaptic(0.35)
end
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
if obj ~= touchZone and not obj:IsDescendantOf(gui) and obj.Visible then
if obj:IsA("GuiButton") or obj:IsA("TextBox") then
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
playHaptic(0.3)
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
touchZone.InputBegan:Connect(function(input, gameProcessed)
if gameProcessed then return end
if state.autoRunActive and state.autoRunLocked then return end
if state.activeInput == nil and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
local pos = Vector2.new(input.Position.X, input.Position.Y)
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
menuFrame.Name = "RobloxTileSettings"
menuFrame.Size = UDim2.new(0, 344, 0, 424)
menuFrame.Position = UDim2.new(0.5, -172, 0.5, -212)
menuFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 27)
menuFrame.BackgroundTransparency = 0.05
menuFrame.BorderSizePixel = 0
menuFrame.Visible = false
menuFrame.Active = true
menuFrame.Parent = overlayGui
Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 14)
local menuScale = Instance.new("UIScale")
menuScale.Scale = 0.94
menuScale.Parent = menuFrame
local menuStroke = Instance.new("UIStroke")
menuStroke.Color = Color3.fromRGB(255, 255, 255)
menuStroke.Transparency = 0.85
menuStroke.Thickness = 1
menuStroke.Parent = menuFrame
local headerBg = Instance.new("Frame")
headerBg.Size = UDim2.new(1, 0, 0, 50)
headerBg.BackgroundTransparency = 1
headerBg.Parent = menuFrame
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -64, 1, 0)
titleLabel.Position = UDim2.new(0, 18, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Movement Controls"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextColor3 = Color3.fromRGB(247, 247, 248)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = headerBg
local headerDivider = Instance.new("Frame")
headerDivider.Size = UDim2.new(1, 0, 0, 1)
headerDivider.Position = UDim2.new(0, 0, 0, 50)
headerDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
headerDivider.BackgroundTransparency = 0.88
headerDivider.BorderSizePixel = 0
headerDivider.Parent = menuFrame
local closeBtn = Instance.new("ImageButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -42, 0, 9)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.BackgroundTransparency = 0.94
closeBtn.AutoButtonColor = false
closeBtn.Parent = headerBg
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
local closeIcon = Instance.new("ImageLabel")
closeIcon.Size = UDim2.new(0, 16, 0, 16)
closeIcon.Position = UDim2.new(0.5, -8, 0.5, -8)
closeIcon.BackgroundTransparency = 1
closeIcon.Image = "rbxasset://textures/ui/InspectMenu/x.png"
closeIcon.ImageColor3 = Color3.fromRGB(240, 242, 245)
closeIcon.Parent = closeBtn
closeBtn.MouseEnter:Connect(function()
TweenService:Create(closeBtn, TweenInfo.new(0.12), {BackgroundTransparency = 0.85}):Play()
end)
closeBtn.MouseLeave:Connect(function()
TweenService:Create(closeBtn, TweenInfo.new(0.12), {BackgroundTransparency = 0.94}):Play()
end)
local gridContainer = Instance.new("ScrollingFrame")
gridContainer.Size = UDim2.new(1, -24, 1, -64)
gridContainer.Position = UDim2.new(0, 12, 0, 58)
gridContainer.BackgroundTransparency = 1
gridContainer.BorderSizePixel = 0
gridContainer.ScrollBarThickness = 3
gridContainer.ScrollBarImageColor3 = Color3.fromRGB(160, 165, 172)
gridContainer.CanvasSize = UDim2.new(0, 0, 0, 616)
gridContainer.Parent = menuFrame
local uiGrid = Instance.new("UIGridLayout")
uiGrid.CellSize = UDim2.new(0.5, -5, 0, 78)
uiGrid.CellPadding = UDim2.new(0, 10, 0, 10)
uiGrid.SortOrder = Enum.SortOrder.LayoutOrder
uiGrid.Parent = gridContainer
local function setTileVisual(tile, isActive)
local stroke = tile:FindFirstChildOfClass("UIStroke")
local status = tile:FindFirstChild("StatusLabel")
local dot = tile:FindFirstChild("IndicatorDot")
if isActive then
TweenService:Create(tile, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(38, 42, 48)}):Play()
if stroke then
TweenService:Create(stroke, TweenInfo.new(0.15), {Color = Color3.fromRGB(247, 247, 248), Transparency = 0.45}):Play()
end
if status then
status.TextColor3 = Color3.fromRGB(247, 247, 248)
end
if dot then
TweenService:Create(dot, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(95, 215, 135)}):Play()
end
else
TweenService:Create(tile, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(30, 33, 38)}):Play()
if stroke then
TweenService:Create(stroke, TweenInfo.new(0.15), {Color = Color3.fromRGB(255, 255, 255), Transparency = 0.88}):Play()
end
if status then
status.TextColor3 = Color3.fromRGB(155, 162, 172)
end
if dot then
TweenService:Create(dot, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(90, 96, 106)}):Play()
end
end
end
local tileRefs = {}
local function createTile(order, key, titleText, initialStatus, isDefaultActive, onClick)
local tile = Instance.new("TextButton")
tile.Size = UDim2.new(0, 150, 0, 78)
tile.BackgroundColor3 = isDefaultActive and Color3.fromRGB(38, 42, 48) or Color3.fromRGB(30, 33, 38)
tile.BackgroundTransparency = 0.1
tile.Text = ""
tile.AutoButtonColor = false
tile.LayoutOrder = order
tile.Parent = gridContainer
Instance.new("UICorner", tile).CornerRadius = UDim.new(0, 10)
local tileScale = Instance.new("UIScale")
tileScale.Scale = 1
tileScale.Parent = tile
local stroke = Instance.new("UIStroke")
stroke.Color = isDefaultActive and Color3.fromRGB(247, 247, 248) or Color3.fromRGB(255, 255, 255)
stroke.Transparency = isDefaultActive and 0.45 or 0.88
stroke.Thickness = 1
stroke.Parent = tile
local dot = Instance.new("Frame")
dot.Name = "IndicatorDot"
dot.Size = UDim2.new(0, 8, 0, 8)
dot.Position = UDim2.new(1, -18, 0, 12)
dot.BackgroundColor3 = isDefaultActive and Color3.fromRGB(95, 215, 135) or Color3.fromRGB(90, 96, 106)
dot.BorderSizePixel = 0
dot.Parent = tile
Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -28, 0, 20)
title.Position = UDim2.new(0, 12, 0, 10)
title.BackgroundTransparency = 1
title.Text = titleText
title.Font = Enum.Font.GothamMedium
title.TextSize = 12
title.TextColor3 = Color3.fromRGB(175, 182, 192)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = tile
local status = Instance.new("TextLabel")
status.Name = "StatusLabel"
status.Size = UDim2.new(1, -24, 0, 24)
status.Position = UDim2.new(0, 12, 1, -34)
status.BackgroundTransparency = 1
status.Text = initialStatus
status.Font = Enum.Font.GothamBold
status.TextSize = 15
status.TextColor3 = isDefaultActive and Color3.fromRGB(247, 247, 248) or Color3.fromRGB(155, 162, 172)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = tile
tile.MouseButton1Click:Connect(function()
playHaptic(0.2)
TweenService:Create(tileScale, TweenInfo.new(0.07), {Scale = 0.96}):Play()
task.delay(0.07, function()
TweenService:Create(tileScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
end)
onClick(tile, status)
end)
tileRefs[key] = {tile = tile, status = status}
return tile, status
end
createTile(1, "autoRun", "AutoRun", "Enabled", true, function(tile, status)
config.autoRunEnabled = not config.autoRunEnabled
status.Text = config.autoRunEnabled and "Enabled" or "Disabled"
setTileVisual(tile, config.autoRunEnabled)
if not config.autoRunEnabled then hideStick(true) end
end)
createTile(2, "jumpBtn", "Jump Button", "Visible", true, function(tile, status)
config.jumpButtonEnabled = not config.jumpButtonEnabled
status.Text = config.jumpButtonEnabled and "Visible" or "Hidden"
jumpButton.Visible = config.jumpButtonEnabled
setTileVisual(tile, config.jumpButtonEnabled)
end)
createTile(3, "mode", "Stick Mode", "Dynamic", true, function(tile, status)
if config.mode == "Dynamic" then
config.mode = "Fixed"
status.Text = "Fixed"
setTileVisual(tile, false)
setFixedOrigin()
showStick()
else
config.mode = "Dynamic"
status.Text = "Dynamic"
setTileVisual(tile, true)
hideStick(true)
end
end)
local jumpScales = {1, 1.18, 1.35, 0.85}
local jumpScaleNames = {"100%", "118%", "135%", "85%"}
local jumpScaleIdx = 1
createTile(4, "jumpScale", "Jump Size", jumpScaleNames[1], true, function(tile, status)
jumpScaleIdx = (jumpScaleIdx % #jumpScales) + 1
config.jumpScale = jumpScales[jumpScaleIdx]
status.Text = jumpScaleNames[jumpScaleIdx]
TweenService:Create(jumpScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = config.jumpScale}):Play()
end)
local stickScales = {1, 1.18, 1.35, 0.85}
local stickScaleNames = {"100%", "118%", "135%", "85%"}
local stickScaleIdx = 1
createTile(5, "stickScale", "Stick Size", stickScaleNames[1], true, function(tile, status)
stickScaleIdx = (stickScaleIdx % #stickScales) + 1
config.stickScale = stickScales[stickScaleIdx]
status.Text = stickScaleNames[stickScaleIdx]
applyTheme()
end)
local deadzones = {0.05, 0.12, 0.22, 0.01}
local deadzoneNames = {"5%", "12%", "22%", "1%"}
local deadzoneIdx = 1
createTile(6, "deadzone", "Deadzone", deadzoneNames[1], true, function(tile, status)
deadzoneIdx = (deadzoneIdx % #deadzones) + 1
config.deadzone = deadzones[deadzoneIdx]
status.Text = deadzoneNames[deadzoneIdx]
end)
local alphas = {0.58, 0.78, 0.90, 0.30}
local alphaNames = {"Standard", "Subtle", "Ghost", "Bold"}
local alphaIdx = 1
createTile(7, "opacity", "Opacity", alphaNames[1], false, function(tile, status)
alphaIdx = (alphaIdx % #alphas) + 1
config.transparency = alphas[alphaIdx]
status.Text = alphaNames[alphaIdx]
applyTheme()
end)
local colorPresets = {
{name = "Graphite", bg = Color3.fromRGB(28, 30, 33), st = Color3.fromRGB(220, 225, 230)},
{name = "White", bg = Color3.fromRGB(235, 238, 242), st = Color3.fromRGB(255, 255, 255)},
{name = "Blue", bg = Color3.fromRGB(45, 115, 225), st = Color3.fromRGB(140, 190, 255)},
{name = "Green", bg = Color3.fromRGB(40, 175, 105), st = Color3.fromRGB(140, 240, 180)},
{name = "Red", bg = Color3.fromRGB(210, 55, 65), st = Color3.fromRGB(255, 150, 155)}
}
local colorIdx = 1
createTile(8, "color", "Theme Color", colorPresets[1].name, false, function(tile, status)
colorIdx = (colorIdx % #colorPresets) + 1
config.color = colorPresets[colorIdx].bg
config.strokeColor = colorPresets[colorIdx].st
status.Text = colorPresets[colorIdx].name
applyTheme()
end)
createTile(9, "runAxis", "Run Axis", "Camera", true, function(tile, status)
if config.autoRunType == "Camera" then
config.autoRunType = "WorldAxis"
status.Text = "World Axis"
setTileVisual(tile, false)
else
config.autoRunType = "Camera"
status.Text = "Camera"
setTileVisual(tile, true)
end
end)
createTile(10, "lockBtn", "Lock Button", "Hidden", false, function(tile, status)
config.lockButtonEnabled = not config.lockButtonEnabled
status.Text = config.lockButtonEnabled and "Visible" or "Hidden"
setTileVisual(tile, config.lockButtonEnabled)
lockButton.Visible = config.lockButtonEnabled
if not config.lockButtonEnabled then
state.autoRunLocked = false
lockButton.Text = "Unlock"
lockBtnStroke.Color = Color3.fromRGB(220, 225, 230)
end
end)
createTile(11, "showLine", "Guide Line", "Visible", true, function(tile, status)
config.showLine = not config.showLine
status.Text = config.showLine and "Visible" or "Hidden"
setTileVisual(tile, config.showLine)
if not config.showLine then line.Visible = false end
end)
createTile(12, "haptics", "Haptics", "On", true, function(tile, status)
config.hapticsEnabled = not config.hapticsEnabled
status.Text = config.hapticsEnabled and "On" or "Off"
setTileVisual(tile, config.hapticsEnabled)
end)
createTile(13, "editLayout", "Edit Layout", "Locked", false, function(tile, status)
config.editLayout = not config.editLayout
status.Text = config.editLayout and "Unlocked" or "Locked"
setTileVisual(tile, config.editLayout)
jumpStroke.Color = config.editLayout and Color3.fromRGB(95, 215, 135) or config.strokeColor
end)
createTile(14, "resetAll", "Reset All", "Default", false, function()
config = table.clone(defaultConfig)
jumpScaleIdx, stickScaleIdx, deadzoneIdx, alphaIdx, colorIdx = 1, 1, 1, 1, 1
jumpButton.Visible = config.jumpButtonEnabled
jumpButton.Position = config.jumpBtnPos
jumpScale.Scale = config.jumpScale
lockButton.Visible = config.lockButtonEnabled
lockButton.Position = config.lockBtnPos
floatingToggleBtn.Position = config.toggleBtnPos
hideStick(true)
applyTheme()
tileRefs.autoRun.status.Text = "Enabled"
setTileVisual(tileRefs.autoRun.tile, true)
tileRefs.jumpBtn.status.Text = "Visible"
setTileVisual(tileRefs.jumpBtn.tile, true)
tileRefs.mode.status.Text = "Dynamic"
setTileVisual(tileRefs.mode.tile, true)
tileRefs.jumpScale.status.Text = "100%"
tileRefs.stickScale.status.Text = "100%"
tileRefs.deadzone.status.Text = "5%"
tileRefs.opacity.status.Text = "Standard"
setTileVisual(tileRefs.opacity.tile, false)
tileRefs.color.status.Text = "Graphite"
setTileVisual(tileRefs.color.tile, false)
tileRefs.runAxis.status.Text = "Camera"
setTileVisual(tileRefs.runAxis.tile, true)
tileRefs.lockBtn.status.Text = "Hidden"
setTileVisual(tileRefs.lockBtn.tile, false)
tileRefs.showLine.status.Text = "Visible"
setTileVisual(tileRefs.showLine.tile, true)
tileRefs.haptics.status.Text = "On"
setTileVisual(tileRefs.haptics.tile, true)
tileRefs.editLayout.status.Text = "Locked"
setTileVisual(tileRefs.editLayout.tile, false)
end)
local function toggleMenu()
state.menuOpen = not state.menuOpen
if state.menuOpen then
menuFrame.Visible = true
menuScale.Scale = 0.94
TweenService:Create(menuScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
else
local t = TweenService:Create(menuScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.94})
t:Play()
t.Completed:Connect(function()
if not state.menuOpen then
menuFrame.Visible = false
end
end)
end
floatingToggleBtn.BackgroundTransparency = state.menuOpen and 0.08 or 0.22
toggleStroke.Color = state.menuOpen and Color3.fromRGB(247, 247, 248) or Color3.fromRGB(255, 255, 255)
toggleStroke.Transparency = state.menuOpen and 0.4 or 0.82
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
RunService:BindToRenderStep("DynamicThumbstickMovement", Enum.RenderPriority.Input.Value + 1, function()
if state.jumpHeld then
triggerNativeJump()
end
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
elseif state.moveVector.Magnitude > config.deadzone then
input3D = Vector3.new(state.moveVector.X, 0, state.moveVector.Y)
relativeToCam = true
end
if controls and controls.moveFunction then
controls.moveFunction(player, input3D, relativeToCam)
else
player:Move(input3D, relativeToCam)
end
if input3D ~= lastInput3D then
lastInput3D = input3D
player:SetAttribute("JoystickMoveVector", input3D)
end
if relativeToCam ~= lastRelToCam then
lastRelToCam = relativeToCam
player:SetAttribute("JoystickRelativeToCamera", relativeToCam)
end
end)
