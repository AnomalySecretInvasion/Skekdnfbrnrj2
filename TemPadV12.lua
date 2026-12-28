local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local PhysicsService = game:GetService("PhysicsService")
local PORTAL_PLAYER_GROUP = "TVA_PortalPlayer"
local PORTAL_WALL_GROUP = "TVA_PortalWall"
pcall(function()
	PhysicsService:RegisterCollisionGroup(PORTAL_PLAYER_GROUP)
	PhysicsService:RegisterCollisionGroup(PORTAL_WALL_GROUP)
	PhysicsService:CollisionGroupSetCollidable(PORTAL_PLAYER_GROUP, PORTAL_WALL_GROUP, false)
end)
local player = Players.LocalPlayer
local backpack = player:WaitForChild("Backpack")
local playerGui = player:WaitForChild("PlayerGui")
local CONFIG_FILE = "TVA_TemPad_Config_v12.json"
local hasFileAPI = (writefile ~= nil and readfile ~= nil and isfile ~= nil)
local PORTAL_COLORS = {
	{ Name = "TVA Default", Hex = "#FF7043" },
	{ Name = "Sacred Cyan", Hex = "#00E5FF" },
	{ Name = "Nexus Red", Hex = "#FF2A55" },
	{ Name = "Void Purple", Hex = "#B538FF" },
	{ Name = "Chrono Green", Hex = "#2ECC71" },
	{ Name = "V1 TVA Model", Hex = "#FFB000" },
	{ Name = "Royal Blue", Hex = "#2979FF" },
	{ Name = "Hot Magenta", Hex = "#FF00AA" },
	{ Name = "Ghost White", Hex = "#E8F1F5" },
	{ Name = "Toxic Lime", Hex = "#AEEA00" },
	{ Name = "Astral Blue", Hex = "#0288D1" },
	{ Name = "V8 TVA TVA", Hex = "#FF6A00" },
	{ Name = "Velvet Maroon", Hex = "#6A1B9A" },
	{ Name = "Spring Meadow", Hex = "#69F0AE" },
	{ Name = "Sunburst Yellow", Hex = "#FFEE58" },
	{ Name = "Cosmic Lilac", Hex = "#CE93D8" },
	{ Name = "Deep Ocean", Hex = "#01579B" },
	{ Name = "Scarlet Ember", Hex = "#E53935" },
	{ Name = "Electric Mint", Hex = "#A7FFEB" },
	{ Name = "Golden Honey", Hex = "#FFB300" },
	{ Name = "Twilight Indigo", Hex = "#283593" },
	{ Name = "Flamingo Pink", Hex = "#F48FB1" },
	{ Name = "Venom Green", Hex = "#64DD17" },
	{ Name = "Smoky Quartz", Hex = "#546E7A" },
	{ Name = "Tangerine Glow", Hex = "#FFA726" },
	{ Name = "Sapphire Spark", Hex = "#304FFE" },
	{ Name = "Cherry Blossom", Hex = "#FFCDD2" },
	{ Name = "Emerald Forest", Hex = "#2E7D32" },
	{ Name = "Mystic Plum", Hex = "#7B1FA2" },
	{ Name = "Arctic Frost", Hex = "#B2EBF2" },
	{ Name = "Lava Core", Hex = "#F4511E" },
	{ Name = "Neon Banana", Hex = "#FFFF00" },
	{ Name = "Steel Blue", Hex = "#455A64" },
	{ Name = "Orchid Mist", Hex = "#F3E5F5" },
	{ Name = "Aquamarine Wave", Hex = "#4DD0E1" },
	{ Name = "Blood Orange", Hex = "#E64A19" },
	{ Name = "Pastel Lime", Hex = "#CCFF90" },
	{ Name = "Midnight Sky", Hex = "#0D47A1" },
	{ Name = "Hot Raspberry", Hex = "#D81B60" },
	{ Name = "Sandstone Gold", Hex = "#FFE082" },
	{ Name = "Cyber Violet", Hex = "#9C27B0" },
	{ Name = "Pine Needle", Hex = "#1B5E20" },
	{ Name = "Coral Reef", Hex = "#FF8A65" },
	{ Name = "Iceberg Cyan", Hex = "#80DEEA" },
	{ Name = "Mahogany Red", Hex = "#8E0000" },
	{ Name = "Electric Periwinkle", Hex = "#536DFE" },
	{ Name = "Soft Apricot", Hex = "#FFCCBC" },
	{ Name = "Moss Agate", Hex = "#558B2F" },
	{ Name = "Grape Soda", Hex = "#8E24AA" },
	{ Name = "Glacier Blue", Hex = "#81D4FA" },
	{ Name = "Bronze Spark", Hex = "#A1887F" },
	{ Name = "Neon Watermelon", Hex = "#FF1744" },
	{ Name = "Olive Glow", Hex = "#9E9D24" },
	{ Name = "Celestial Blue", Hex = "#039BE5" },
	{ Name = "Lavender Blush", Hex = "#E1BEE7" },
	{ Name = "Amber Flame", Hex = "#FB8C00" },
	{ Name = "Deep Teal", Hex = "#004D40" },
	{ Name = "Cotton Candy", Hex = "#F8BBD0" },
	{ Name = "Lime Zest", Hex = "#B2FF59" },
	{ Name = "Storm Cloud", Hex = "#37474F" },
	{ Name = "Sunlit Cream", Hex = "#FFF9C4" },
	{ Name = "Neon Indigo", Hex = "#3F51B5" },
	{ Name = "Crimson Rose", Hex = "#AD1457" },
	{ Name = "Mint Frost", Hex = "#B9F6CA" },
	{ Name = "Copper Rust", Hex = "#6D4C41" },
	{ Name = "Sky Horizon", Hex = "#4FC3F7" },
	{ Name = "Fuchsia Pulse", Hex = "#E040FB" },
	{ Name = "Warm Terracotta", Hex = "#D7CCC8" },
	{ Name = "Deep Sapphire", Hex = "#1565C0" },
	{ Name = "Solar Gold", Hex = "#FDD835" }
}
local PORTAL_SHAPES = {
	"TVA Door", "Doctor Strange", "Rick & Morty", "Space Rift", "Cyber Hex", "Triangle Gate", "Classic Door", "Stargate", "Nether Frame", "Black Hole", "Crystal Diamond", "Pentagon", "Octagon", "Star Gate", "Gothic Arch", "Torii Gate", "Rune Monolith", "Vortex Ring", "Quantum Grid", "Lightning Tear", "Clockwork", "DNA Helix", "Arc Reactor", "Eye of Sauron", "Heart Rift", "Keyhole", "Shield Gate"
}
local UI_THEMES = {
	{ Name = "TVA Classic", Bg = "#16110E", Panel = "#231A14", Row = "#1C1510", Accent = "#FFB000", Text = "#FFE8CD" },
	{ Name = "Void Obsidian", Bg = "#120D1A", Panel = "#1E162B", Row = "#171022", Accent = "#B538FF", Text = "#F2E6FF" },
	{ Name = "Sacred Lab", Bg = "#0B161C", Panel = "#12232C", Row = "#0E1C24", Accent = "#00E5FF", Text = "#E0F7FA" },
	{ Name = "Redline Alert", Bg = "#1A0C0E", Panel = "#2B1418", Row = "#210F12", Accent = "#FF2A55", Text = "#FFE5EA" },
	{ Name = "Terminal Green", Bg = "#0B170E", Panel = "#122617", Row = "#0E1F13", Accent = "#2ECC71", Text = "#E2F9E8" },
	{ Name = "Loki Emerald", Bg = "#0A140F", Panel = "#12241B", Row = "#0E1C15", Accent = "#00FF66", Text = "#E3FFF0" },
	{ Name = "God of Stories", Bg = "#17140B", Panel = "#262112", Row = "#1F1A0E", Accent = "#FFD700", Text = "#FFF8DC" },
	{ Name = "Deep Abyss", Bg = "#08101C", Panel = "#0F1D33", Row = "#0B1626", Accent = "#2979FF", Text = "#E3F2FD" },
	{ Name = "Cyber Magenta", Bg = "#190B16", Panel = "#291224", Row = "#210E1D", Accent = "#FF00AA", Text = "#FCE4EC" },
	{ Name = "Sanctum Gold", Bg = "#1A120B", Panel = "#2B1E12", Row = "#22170E", Accent = "#FF8C00", Text = "#FFF3E0" },
	{ Name = "Arctic Frost", Bg = "#0D171A", Panel = "#16272C", Row = "#111F24", Accent = "#84FFFF", Text = "#E0F7FA" },
	{ Name = "Crimson Eclipse", Bg = "#17090C", Panel = "#260F14", Row = "#1E0C10", Accent = "#FF1744", Text = "#FFEBEE" },
	{ Name = "Quantum Violet", Bg = "#110B1C", Panel = "#1C122E", Row = "#160E24", Accent = "#7C4DFF", Text = "#EDE7F6" },
	{ Name = "Citadel Slate", Bg = "#101417", Panel = "#1B2226", Row = "#151B1F", Accent = "#90A4AE", Text = "#ECEFF1" },
	{ Name = "Toxic Isotope", Bg = "#10170A", Panel = "#1B2611", Row = "#151E0D", Accent = "#AEEA00", Text = "#F4FF81" },
	{ Name = "Solar Flare", Bg = "#1A100A", Panel = "#2B1B11", Row = "#22150D", Accent = "#FF6D00", Text = "#FFE0B2" },
	{ Name = "Nebula Teal", Bg = "#091715", Panel = "#102623", Row = "#0C1E1C", Accent = "#1DE9B6", Text = "#E0F2F1" },
	{ Name = "Royal Sapphire", Bg = "#0A0E1C", Panel = "#121933", Row = "#0E1326", Accent = "#536DFE", Text = "#E8EAF6" },
	{ Name = "Rose Quartz", Bg = "#1A0E13", Panel = "#2B171F", Row = "#221218", Accent = "#FF4081", Text = "#FCE4EC" },
	{ Name = "Bronze Relic", Bg = "#17120E", Panel = "#261E17", Row = "#1F1812", Accent = "#CD7F32", Text = "#EFEBE9" },
	{ Name = "Phantom Silver", Bg = "#121316", Panel = "#1E2024", Row = "#18191C", Accent = "#CFD8DC", Text = "#FAFAFA" },
	{ Name = "Prune Hazard", Bg = "#1A0F0A", Panel = "#2B1911", Row = "#22130D", Accent = "#FF5500", Text = "#FFCCBC" },
	{ Name = "Orchid Dusk", Bg = "#160D1A", Panel = "#24162B", Row = "#1D1122", Accent = "#E040FB", Text = "#F3E5F5" },
	{ Name = "Oceanic Trench", Bg = "#08141A", Panel = "#0E222B", Row = "#0B1B22", Accent = "#00B0FF", Text = "#E1F5FE" },
	{ Name = "Emerald Matrix", Bg = "#08140C", Panel = "#0E2415", Row = "#0B1C11", Accent = "#00E676", Text = "#E8F5E9" },
	{ Name = "Amber Chronos", Bg = "#17130A", Panel = "#261F11", Row = "#1F190D", Accent = "#FFC400", Text = "#FFF8E1" },
	{ Name = "Blood Moon", Bg = "#140808", Panel = "#240E0E", Row = "#1C0B0B", Accent = "#D50000", Text = "#FFCDD2" },
	{ Name = "Astral Indigo", Bg = "#0D0E1A", Panel = "#16182B", Row = "#111322", Accent = "#651FFF", Text = "#EDE7F6" },
	{ Name = "Mint Horizon", Bg = "#0A1712", Panel = "#11261E", Row = "#0D1F18", Accent = "#64FFDA", Text = "#E0F2F1" },
	{ Name = "Volcanic Ash", Bg = "#141110", Panel = "#211C1B", Row = "#1A1615", Accent = "#FF7043", Text = "#FBE9E7" }
}
local ConfigData = {
	PortalColorHex = "#FF7043",
	PortalShape = "TVA Door",
	ThemeName = "TVA Classic",
	MultiPortal = false,
	ShowBillboard = false,
	ViewportPortal = true,
	PortalGlow = true,
	ViewportRadius = 65,
	UiScale = 1.0,
	SelectedSection = "General",
	Sections = {
		{
			Name = "General",
			Expanded = true,
			Waypoints = {
				{ Name = "Origin Point", X = 0, Y = 50, Z = 0, Color = "#00E5FF" }
			}
		}
	}
}
local function HexToColor3(hex)
	hex = (hex or "#FFB000"):gsub("#", "")
	return Color3.fromRGB(
		tonumber(hex:sub(1, 2), 16) or 255,
		tonumber(hex:sub(3, 4), 16) or 176,
		tonumber(hex:sub(5, 6), 16) or 0
	)
end
local function GetCurrentTheme()
	for _, t in ipairs(UI_THEMES) do
		if t.Name == ConfigData.ThemeName then return t end
	end
	ConfigData.ThemeName = UI_THEMES[1].Name
	return UI_THEMES[1]
end
local function SaveConfig()
	if hasFileAPI then
		pcall(function()
			writefile(CONFIG_FILE, HttpService:JSONEncode(ConfigData))
		end)
	end
end
local function LoadConfig()
	if hasFileAPI and isfile(CONFIG_FILE) then
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(readfile(CONFIG_FILE))
		end)
		if ok and type(decoded) == "table" then
			for k, v in pairs(decoded) do
				ConfigData[k] = v
			end
			if type(ConfigData.Sections) ~= "table" or #ConfigData.Sections == 0 then
				ConfigData.Sections = {
					{
						Name = "General",
						Expanded = true,
						Waypoints = {
							{ Name = "Origin Point", X = 0, Y = 50, Z = 0, Color = "#00E5FF" }
						}
					}
				}
			end
			ConfigData.UiScale = math.clamp(tonumber(ConfigData.UiScale) or 1.0, 0.65, 1.35)
			ConfigData.ViewportRadius = math.clamp(tonumber(ConfigData.ViewportRadius) or 65, 20, 200)
		end
	end
end
LoadConfig()
SaveConfig()
local function GetCurrentSectionTable()
	for _, sec in ipairs(ConfigData.Sections) do
		if sec.Name == ConfigData.SelectedSection then
			return sec
		end
	end
	ConfigData.SelectedSection = ConfigData.Sections[1].Name
	return ConfigData.Sections[1]
end
local function PlaySoundEffect(parent, soundId, volume, pitch)
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. tostring(soundId)
	s.Volume = volume or 0.5
	s.PlaybackSpeed = pitch or 1
	s.Parent = parent or playerGui
	s:Play()
	Debris:AddItem(s, 3)
end
local function TriggerLocalTeleportFX(portalColor)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		PlaySoundEffect(hrp, 9118823106, 0.75, 1.15)
		local ring = Instance.new("Part")
		ring.Anchored = true
		ring.CanCollide = false
		ring.Material = ConfigData.PortalGlow and Enum.Material.Neon or Enum.Material.SmoothPlastic
		ring.Color = portalColor
		ring.Shape = Enum.PartType.Ball
		ring.Size = Vector3.new(1, 1, 1)
		ring.Transparency = 0.25
		ring.CFrame = hrp.CFrame
		ring.Parent = workspace
		TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(14, 14, 14),
			Transparency = 1
		}):Play()
		Debris:AddItem(ring, 0.5)
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.TintColor = portalColor
	cc.Brightness = 0.3
	cc.Contrast = 0.2
	cc.Parent = Lighting
	TweenService:Create(cc, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TintColor = Color3.new(1, 1, 1),
		Brightness = 0,
		Contrast = 0
	}):Play()
	Debris:AddItem(cc, 0.45)
end
for _, old in ipairs(backpack:GetChildren()) do
	if old.Name == "TVA TemPad" then old:Destroy() end
end
if player.Character then
	local oldChar = player.Character:FindFirstChild("TVA TemPad")
	if oldChar then oldChar:Destroy() end
end
local tool = Instance.new("Tool")
tool.Name = "TVA TemPad"
tool.ToolTip = "TVA Temportal Pad - Most advanced portal system"
tool.CanBeDropped = false
tool.RequiresHandle = true
local handle = Instance.new("Part")
handle.Name = "Handle"
handle.Size = Vector3.new(1.2, 0.16, 1.65)
handle.Color = Color3.fromRGB(68, 44, 28)
handle.Material = Enum.Material.Metal
handle.Parent = tool
local function AttachDetailPart(name, size, offset, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.Massless = true
	p.CFrame = handle.CFrame * offset
	p.Parent = tool
	local w = Instance.new("WeldConstraint")
	w.Part0 = handle
	w.Part1 = p
	w.Parent = handle
	return p
end
AttachDetailPart("Bezel", Vector3.new(1.06, 0.05, 1.38), CFrame.new(0, 0.08, -0.05), Color3.fromRGB(28, 22, 18), Enum.Material.Metal)
local screenPart = AttachDetailPart("Screen", Vector3.new(0.94, 0.06, 1.12), CFrame.new(0, 0.085, -0.12), HexToColor3(ConfigData.PortalColorHex), Enum.Material.Neon)
AttachDetailPart("SideGripL", Vector3.new(0.08, 0.2, 1.5), CFrame.new(-0.62, 0, 0), Color3.fromRGB(35, 25, 20), Enum.Material.DiamondPlate)
AttachDetailPart("SideGripR", Vector3.new(0.08, 0.2, 1.5), CFrame.new(0.62, 0, 0), Color3.fromRGB(35, 25, 20), Enum.Material.DiamondPlate)
AttachDetailPart("EmitterTop", Vector3.new(0.55, 0.1, 0.14), CFrame.new(0, 0.05, -0.86), Color3.fromRGB(45, 35, 30), Enum.Material.Metal)
local emitterCore = AttachDetailPart("EmitterCore", Vector3.new(0.42, 0.06, 0.08), CFrame.new(0, 0.05, -0.92), HexToColor3(ConfigData.PortalColorHex), Enum.Material.Neon)
AttachDetailPart("Btn1", Vector3.new(0.18, 0.06, 0.14), CFrame.new(-0.3, 0.09, 0.56), Color3.fromRGB(200, 90, 20), Enum.Material.Neon)
AttachDetailPart("Btn2", Vector3.new(0.18, 0.06, 0.14), CFrame.new(0, 0.09, 0.56), Color3.fromRGB(180, 140, 40), Enum.Material.Neon)
AttachDetailPart("Btn3", Vector3.new(0.18, 0.06, 0.14), CFrame.new(0.3, 0.09, 0.56), Color3.fromRGB(160, 45, 45), Enum.Material.Neon)
local screenLight = Instance.new("PointLight")
screenLight.Color = HexToColor3(ConfigData.PortalColorHex)
screenLight.Range = 5
screenLight.Brightness = 1.2
screenLight.Parent = screenPart
tool.Grip = CFrame.new(0.15, -0.12, -0.35) * CFrame.Angles(math.rad(22), math.rad(175), math.rad(-8))
local oldRoot = workspace:FindFirstChild("TVA_Portals_Root")
if oldRoot then oldRoot:Destroy() end
local PortalsRoot = Instance.new("Folder")
PortalsRoot.Name = "TVA_Portals_Root"
PortalsRoot.Parent = workspace
local oldVpFolder = playerGui:FindFirstChild("TVA_PortalViewports")
if oldVpFolder then oldVpFolder:Destroy() end
local ViewportGuiFolder = Instance.new("Folder")
ViewportGuiFolder.Name = "TVA_PortalViewports"
ViewportGuiFolder.Parent = playerGui
local ActivePairs = {}
local portalCooldown = false
local UpdatePortalCounterUI
local function CloseSinglePair(pairData)
	if not pairData or pairData.Closed then return end
	pairData.Closed = true
	if pairData.Connections then
		for _, conn in ipairs(pairData.Connections) do
			conn:Disconnect()
		end
	end
	if pairData.SurfaceGuis then
		for _, sg in ipairs(pairData.SurfaceGuis) do
			sg:Destroy()
		end
	end
	if pairData.Folder and pairData.Folder.Parent then
		for _, part in ipairs(pairData.Folder:GetDescendants()) do
			if part:IsA("BasePart") then
				TweenService:Create(part, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Size = Vector3.new(0.05, 0.05, 0.05),
					Transparency = 1
				}):Play()
			elseif part:IsA("BillboardGui") then
				part.Enabled = false
			end
		end
		Debris:AddItem(pairData.Folder, 0.35)
	end
	for i, item in ipairs(ActivePairs) do
		if item == pairData then
			table.remove(ActivePairs, i)
			break
		end
	end
	if UpdatePortalCounterUI then UpdatePortalCounterUI() end
end
local function CloseAllPortals()
	local copy = {}
	for _, p in ipairs(ActivePairs) do
		table.insert(copy, p)
	end
	for _, p in ipairs(copy) do
		CloseSinglePair(p)
	end
	ActivePairs = {}
	if UpdatePortalCounterUI then UpdatePortalCounterUI() end
end
local function UpdateAllBillboardsVisibility()
	for _, desc in ipairs(PortalsRoot:GetDescendants()) do
if desc:IsA("BillboardGui") and desc.Name == "PortalMetaInfo" then
desc.Enabled = ConfigData.ShowBillboard
end
end
end
local function PopulateOptimizedViewport(corePart, targetCFrame, portalColor, pairData)
	if not ConfigData.ViewportPortal or not targetCFrame then return end
	if not corePart or not corePart.Parent then return end
	local radius = ConfigData.ViewportRadius or 65
	local maxParts = 500
	local maxChars = 4
	local isCylinder = (corePart.Shape == Enum.PartType.Cylinder)
	local faces = isCylinder and { Enum.NormalId.Right, Enum.NormalId.Left } or { Enum.NormalId.Front, Enum.NormalId.Back }
	local baseDoorCFrame = isCylinder and (corePart.CFrame * CFrame.Angles(0, math.rad(-90), 0)) or corePart.CFrame
	local baseTargetCFrame = isCylinder and (targetCFrame * CFrame.Angles(0, math.rad(-90), 0)) or targetCFrame
	for _, face in ipairs(faces) do
		local sg = Instance.new("SurfaceGui")
		sg.Name = "PortalViewport" .. face.Name
		sg.Adornee = corePart
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 60
		sg.LightInfluence = 0
		sg.AlwaysOnTop = false
		sg.Parent = ViewportGuiFolder
		if pairData and pairData.SurfaceGuis then
			table.insert(pairData.SurfaceGuis, sg)
		end
		local vp = Instance.new("ViewportFrame")
		vp.Size = UDim2.new(1, 0, 1, 0)
		local clock = Lighting.ClockTime
if clock >= 6 and clock <= 18 then
	vp.BackgroundColor3 = Color3.fromRGB(115, 175, 235)
	vp.Ambient = Color3.fromRGB(190, 195, 205)
	vp.LightColor = Color3.fromRGB(255, 250, 240)
else
	vp.BackgroundColor3 = Color3.fromRGB(15, 20, 38)
	vp.Ambient = Color3.fromRGB(115, 125, 150)
	vp.LightColor = Color3.fromRGB(165, 180, 215)
end
vp.LightDirection = Vector3.new(-1, -1, -1)
vp.BackgroundTransparency = 0
		vp.Parent = sg
				local antiClipGui = Instance.new("ScreenGui")
		antiClipGui.Name = "PortalAntiClip_" .. face.Name
		antiClipGui.IgnoreGuiInset = true
		antiClipGui.DisplayOrder = -1
		antiClipGui.Enabled = false
		antiClipGui.Parent = ViewportGuiFolder
		if pairData and pairData.SurfaceGuis then
			table.insert(pairData.SurfaceGuis, antiClipGui)
		end
		local fullVp = vp:Clone()
		fullVp.Parent = antiClipGui
		local fullCam = Instance.new("Camera")
		fullCam.Parent = fullVp
		fullVp.CurrentCamera = fullCam
		
		local shape = ConfigData.PortalShape or "TVA Door"
		if shape == "Doctor Strange" or shape == "Rick & Morty" or shape == "Stargate" or shape == "Black Hole" or shape == "Eye of Sauron" or shape == "Arc Reactor" or shape == "Solar Eclipse" or shape == "Vortex Ring" or shape == "Clockwork" or shape == "Cyber Hex" or shape == "Octagon" or shape == "Pentagon" or shape == "Crystal Diamond" or shape == "Heart Rift" then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(1, 0)
			corner.Parent = vp
		elseif shape == "Gothic Arch" or shape == "Keyhole" or shape == "Tombstone" or shape == "Shield Gate" then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.45, 0)
			corner.Parent = vp
		end
		local worldModel = Instance.new("WorldModel")
		worldModel.Parent = vp
		local cam = Instance.new("Camera")
		cam.Parent = vp
		vp.CurrentCamera = cam
		local skyBoxFolder = Instance.new("Model")
		skyBoxFolder.Name = "ViewportSky"
		skyBoxFolder.Parent = worldModel
		local skyObj = Lighting:FindFirstChildOfClass("Sky")
		if skyObj then
			local skySize = 900
			local half = skySize * 0.5
			local facesData = {
				{ Face = Enum.NormalId.Back,  Tex = skyObj.SkyboxFt, Offset = CFrame.new(0, 0, -half) },
				{ Face = Enum.NormalId.Front, Tex = skyObj.SkyboxBk, Offset = CFrame.new(0, 0, half) },
				{ Face = Enum.NormalId.Right, Tex = skyObj.SkyboxLf, Offset = CFrame.new(-half, 0, 0) },
				{ Face = Enum.NormalId.Left,  Tex = skyObj.SkyboxRt, Offset = CFrame.new(half, 0, 0) },
				{ Face = Enum.NormalId.Bottom,Tex = skyObj.SkyboxUp, Offset = CFrame.new(0, half, 0) },
				{ Face = Enum.NormalId.Top,   Tex = skyObj.SkyboxDn, Offset = CFrame.new(0, -half, 0) },
			}
			for _, f in ipairs(facesData) do
				if f.Tex and f.Tex ~= "" then
					local wall = Instance.new("Part")
					wall.Anchored = true
					wall.CanCollide = false
					wall.CastShadow = false
					wall.Transparency = 1
					wall.Size = Vector3.new(
						(f.Offset.X ~= 0) and 1 or skySize,
						(f.Offset.Y ~= 0) and 1 or skySize,
						(f.Offset.Z ~= 0) and 1 or skySize
					)
					wall.CFrame = CFrame.new(baseTargetCFrame.Position) * f.Offset
					wall.Parent = skyBoxFolder
					local decal = Instance.new("Decal")
					decal.Face = f.Face
					decal.Texture = f.Tex
					decal.Parent = wall
				end
			end
		end
				local origin = baseTargetCFrame.Position
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Exclude
		overlapParams.FilterDescendantsInstances = { PortalsRoot }
		local nearbyParts = workspace:GetPartBoundsInRadius(origin, radius, overlapParams)
		local count = 0
		for _, obj in ipairs(nearbyParts) do
			if count >= maxParts then break end
			if obj:IsA("BasePart") and obj.Anchored and obj.Transparency < 0.95 then
				if not obj.Parent:FindFirstChildOfClass("Humanoid") and not obj.Parent:IsA("Accessory") then
					local clone = obj:Clone()
					for _, child in ipairs(clone:GetChildren()) do
						if not (child:IsA("SpecialMesh") or child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance")) then
							child:Destroy()
						end
					end
					clone.Parent = worldModel
					count = count + 1
				end
			end
		end
				local fullWorldClone = worldModel:Clone()
		fullWorldClone.Parent = fullVp
		local trackedChars = {}
		local function ClearCharClone(charModel)
			local data = trackedChars[charModel]
			if data then
				if data.Model then data.Model:Destroy() end
				trackedChars[charModel] = nil
			end
		end

		local function SyncCharacters()
			local activeCount = 0
			local seen = {}
			for _, plr in ipairs(Players:GetPlayers()) do
				if activeCount >= maxChars then break end
				local char = plr.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if char and hrp and (hrp.Position - origin).Magnitude <= radius then
					seen[char] = true
					activeCount = activeCount + 1
					local entry = trackedChars[char]
					if not entry then
						local prevArchivable = char.Archivable
						char.Archivable = true
						local charClone = char:Clone()
						char.Archivable = prevArchivable

						if charClone then
							charClone.Name = "CharProxy_" .. plr.Name
							local partMap = {}

							for _, desc in ipairs(charClone:GetDescendants()) do
								if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("Sound") or desc:IsA("BillboardGui") or desc:IsA("ForceField") then
									desc:Destroy()
								elseif desc:IsA("BasePart") then
									desc.Anchored = true
									desc.CanCollide = false
									if desc.Name == "HumanoidRootPart" then
										desc.Transparency = 1
									end
								end
							end

							for _, origPart in ipairs(char:GetDescendants()) do
								if origPart:IsA("BasePart") then
									local targetParent = (origPart.Parent == char) and charClone or charClone:FindFirstChild(origPart.Parent.Name)
									local clonedPart = targetParent and targetParent:FindFirstChild(origPart.Name)
									if clonedPart and clonedPart:IsA("BasePart") then
										partMap[origPart] = clonedPart
									end
								end
							end

							local hum = charClone:FindFirstChildOfClass("Humanoid")
							if hum then
								hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
							end

							charClone.Parent = worldModel
							entry = { Model = charClone, Parts = partMap }
							trackedChars[char] = entry
						end
					end

					if entry then
						for origPart, clonePart in pairs(entry.Parts) do
							if origPart and origPart.Parent and clonePart and clonePart.Parent then
								clonePart.CFrame = origPart.CFrame
							end
						end
					end
				end
			end
			for charModel, _ in pairs(trackedChars) do
				if not seen[charModel] or not charModel.Parent then
					ClearCharClone(charModel)
				end
			end
		end
		local isFrontSide = (face == Enum.NormalId.Front or face == Enum.NormalId.Right)
				local isFrontSide = (face == Enum.NormalId.Front or face == Enum.NormalId.Right)
		local lastCharUpdate = 0
		local parallaxConn
		parallaxConn = RunService.RenderStepped:Connect(function()
			if not corePart or not corePart.Parent or (pairData and pairData.Closed) then
				if parallaxConn then parallaxConn:Disconnect() end
				return
			end
			local realCam = workspace.CurrentCamera
			if not realCam then return end

			local relCamCF = baseDoorCFrame:ToObjectSpace(realCam.CFrame)
			local relCamPos = relCamCF.Position
			if relCamPos.Magnitude > 120 then
				sg.Enabled = false
				antiClipGui.Enabled = false
				return
			end
			local clampedZ = math.clamp(relCamPos.Z, -4, 4)
			local clampedRelCF = CFrame.new(relCamPos.X * 0.35, relCamPos.Y * 0.35, clampedZ) * (relCamCF - relCamPos)
			local targetCamCF = baseTargetCFrame * clampedRelCF
			local halfW = (isCylinder and corePart.Size.Z or corePart.Size.X) * 0.5
			local halfH = corePart.Size.Y * 0.5
			local inBounds = math.abs(relCamPos.X) <= halfW + 0.5 and math.abs(relCamPos.Y) <= halfH + 0.5
			local nearPlane = isFrontSide and (relCamPos.Z > -8.0 and relCamPos.Z < 1.6) or (not isFrontSide and relCamPos.Z < 8.0 and relCamPos.Z > -1.6)	if inBounds and nearPlane then
				antiClipGui.Enabled = true
				sg.Enabled = false
			else
				antiClipGui.Enabled = false
				sg.Enabled = true
			end

			cam.FieldOfView = realCam.FieldOfView
			cam.CFrame = targetCamCF
			fullCam.FieldOfView = realCam.FieldOfView
			fullCam.CFrame = baseTargetCFrame * relCamCF

			local now = tick()
			if now - lastCharUpdate >= 0.04 then
				lastCharUpdate = now
				SyncCharacters()
			end
		end)
		if pairData and pairData.Connections then
			table.insert(pairData.Connections, parallaxConn)
		end
	end
end
local function CreateDoorBillboard(adorneePart, labelText, coordText, labelColor)
local bb = Instance.new("BillboardGui")
bb.Name = "PortalMetaInfo"
bb.Adornee = adorneePart
bb.Size = UDim2.new(0, 220, 0, 54)
bb.StudsOffset = Vector3.new(0, 5.4, 0)
bb.AlwaysOnTop = true
bb.MaxDistance = 120
bb.Enabled = ConfigData.ShowBillboard
bb.Parent = adorneePart
local bg = Instance.new("Frame")
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(18, 14, 12)
bg.BackgroundTransparency = 0.18
bg.BorderSizePixel = 0
bg.Parent = bb
Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke")
stroke.Color = labelColor
stroke.Thickness = 1.8
stroke.Parent = bg
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 24)
title.Position = UDim2.new(0, 6, 0, 3)
title.BackgroundTransparency = 1
title.Text = labelText
title.Font = Enum.Font.Code
title.TextSize = 14
title.TextColor3 = labelColor
title.TextTruncate = Enum.TextTruncate.AtEnd
title.Parent = bg
local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -12, 0, 18)
sub.Position = UDim2.new(0, 6, 0, 29)
sub.BackgroundTransparency = 1
sub.Text = coordText
sub.Font = Enum.Font.Code
sub.TextSize = 11
sub.TextColor3 = Color3.fromRGB(235, 225, 210)
sub.Parent = bg
end
local function BuildPortalShapeFrame(model, doorCFrame, portalColor, shapeName, W, H, pairData)
	local mat = ConfigData.PortalGlow and Enum.Material.Neon or Enum.Material.SmoothPlastic

	local function SpawnSegment(name, offsetCFrame, targetSize, animStyle, delayTime, partShape)
		local seg = Instance.new("Part")
		seg.Name = name
		seg.Anchored = true
		seg.CanCollide = true
		seg.CollisionGroup = PORTAL_WALL_GROUP
		seg.Shape = partShape or Enum.PartType.Block
		seg.Material = mat
seg.Color = portalColor
seg.Size = Vector3.new(0.05, 0.05, 0.05)
seg.CFrame = doorCFrame
seg.Parent = model
task.delay(delayTime or 0, function()
if not seg.Parent then return end
TweenService:Create(seg, TweenInfo.new(0.42, animStyle or Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
Size = targetSize,
CFrame = doorCFrame * offsetCFrame
}):Play()
end)
return seg
end
if shapeName == "Doctor Strange" then
local segments = 16
local rOuter = 4.3
local rInner = 3.65
local ringParts = {}
for i = 1, segments do
local angle = (i / segments) * math.pi * 2
local offOut = CFrame.new(math.cos(angle) * rOuter, math.sin(angle) * rOuter, 0) * CFrame.Angles(0, 0, angle)
local pOut = SpawnSegment("RingOut_" .. i, offOut, Vector3.new(0.24, 1.85, 0.25), Enum.EasingStyle.Back, i * 0.015)
local offIn = CFrame.new(math.cos(angle) * rInner, math.sin(angle) * rInner, 0) * CFrame.Angles(0, 0, angle + 0.25)
local pIn = SpawnSegment("RingIn_" .. i, offIn, Vector3.new(0.14, 1.45, 0.2), Enum.EasingStyle.Quad, i * 0.015)
table.insert(ringParts, { part = pOut, baseAngle = angle, radius = rOuter, speed = 1.4 })
table.insert(ringParts, { part = pIn, baseAngle = angle, radius = rInner, speed = -2.1 })
end
local t0 = tick()
local conn = RunService.Heartbeat:Connect(function()
if pairData and pairData.Closed then return end
local dt = tick() - t0
for _, item in ipairs(ringParts) do
if item.part and item.part.Parent then
local a = item.baseAngle + dt * item.speed
item.part.CFrame = doorCFrame * CFrame.new(math.cos(a) * item.radius, math.sin(a) * item.radius, 0) * CFrame.Angles(0, 0, a)
end
end
end)
if pairData and pairData.Connections then table.insert(pairData.Connections, conn) end
elseif shapeName == "Rick & Morty" then
local segments = 18
local rx, ry = 3.2, 4.4
local swirlParts = {}
for i = 1, segments do
local angle = (i / segments) * math.pi * 2
local off = CFrame.new(math.cos(angle) * rx, math.sin(angle) * ry, 0) * CFrame.Angles(0, 0, angle)
local p = SpawnSegment("Swirl_" .. i, off, Vector3.new(0.45, 1.5, 0.3), Enum.EasingStyle.Elastic, i * 0.01)
table.insert(swirlParts, { part = p, angle = angle })
end
local t0 = tick()
local conn = RunService.Heartbeat:Connect(function()
if pairData and pairData.Closed then return end
local dt = tick() - t0
for idx, item in ipairs(swirlParts) do
if item.part and item.part.Parent then
local a = item.angle + dt * 2.5
local wave = 1 + math.sin(dt * 6 + idx) * 0.07
item.part.CFrame = doorCFrame * CFrame.new(math.cos(a) * rx * wave, math.sin(a) * ry * wave, 0) * CFrame.Angles(0, 0, a + math.sin(dt * 4) * 0.3)
end
end
end)
if pairData and pairData.Connections then table.insert(pairData.Connections, conn) end
elseif shapeName == "Cyber Hex" then
local sides = 6
local radius = 4.5
for i = 1, sides do
local a1 = (i / sides) * math.pi * 2 + math.pi / 6
local a2 = ((i + 1) / sides) * math.pi * 2 + math.pi / 6
local p1 = Vector3.new(math.cos(a1) * radius, math.sin(a1) * radius, 0)
local p2 = Vector3.new(math.cos(a2) * radius, math.sin(a2) * radius, 0)
local mid = (p1 + p2) * 0.5
local len = (p2 - p1).Magnitude + 0.25
local ang = math.atan2(p2.Y - p1.Y, p2.X - p1.X)
SpawnSegment("HexSide_" .. i, CFrame.new(mid) * CFrame.Angles(0, 0, ang), Vector3.new(len, 0.28, 0.38), Enum.EasingStyle.Back, i * 0.04)
end
elseif shapeName == "Triangle Gate" then
local pts = {
Vector3.new(0, 4.8, 0),
Vector3.new(-4.3, -3.6, 0),
Vector3.new(4.3, -3.6, 0)
}
for i = 1, 3 do
local p1 = pts[i]
local p2 = pts[(i % 3) + 1]
local mid = (p1 + p2) * 0.5
local len = (p2 - p1).Magnitude + 0.3
local ang = math.atan2(p2.Y - p1.Y, p2.X - p1.X)
SpawnSegment("TriSide_" .. i, CFrame.new(mid) * CFrame.Angles(0, 0, ang), Vector3.new(len, 0.3, 0.38), Enum.EasingStyle.Back, i * 0.06)
end
elseif shapeName == "Space Rift" then
local leftPts = {
Vector3.new(0, 4.7, 0),
Vector3.new(-1.8, 2.3, 0),
Vector3.new(-2.6, 0.1, 0),
Vector3.new(-1.5, -2.2, 0),
Vector3.new(0, -4.7, 0)
}
local rightPts = {
Vector3.new(0, 4.7, 0),
Vector3.new(1.6, 2.5, 0),
Vector3.new(2.7, -0.2, 0),
Vector3.new(1.7, -2.4, 0),
Vector3.new(0, -4.7, 0)
}
local function BuildChain(pts, prefix)
for i = 1, #pts - 1 do
local p1, p2 = pts[i], pts[i + 1]
local mid = (p1 + p2) * 0.5
local len = (p2 - p1).Magnitude + 0.2
local ang = math.atan2(p2.Y - p1.Y, p2.X - p1.X)
SpawnSegment(prefix .. i, CFrame.new(mid) * CFrame.Angles(0, 0, ang), Vector3.new(len, 0.22, 0.3), Enum.EasingStyle.Quart, i * 0.03)
end
end
BuildChain(leftPts, "RiftL_")
BuildChain(rightPts, "RiftR_")
elseif shapeName == "Classic Door" then
local borders = {
{ Name = "Top", Offset = CFrame.new(0, H/2, 0), TargetSize = Vector3.new(W + 0.6, 0.32, 0.45) },
{ Name = "Bottom", Offset = CFrame.new(0, -H/2, 0), TargetSize = Vector3.new(W + 0.7, 0.25, 0.55) },
{ Name = "Left", Offset = CFrame.new(-W/2, 0, 0), TargetSize = Vector3.new(0.32, H, 0.45) },
{ Name = "Right", Offset = CFrame.new(W/2, 0, 0), TargetSize = Vector3.new(0.32, H, 0.45) },
			{ Name = "HandleKnob", Offset = CFrame.new(W/2 - 0.55, -0.2, 0.22), TargetSize = Vector3.new(0.24, 0.55, 0.24) },
		}
		for idx, b in ipairs(borders) do SpawnSegment(b.Name, b.Offset, b.TargetSize, Enum.EasingStyle.Back, idx * 0.04) end

	elseif shapeName == "Cyber Hex" or shapeName == "Pentagon" or shapeName == "Octagon" or shapeName == "Crystal Diamond" or shapeName == "Triangle Gate" or shapeName == "Stargate" or shapeName == "Black Hole" or shapeName == "Vortex Ring" or shapeName == "Clockwork" or shapeName == "Arc Reactor" then
		local sides, radius, rot, thick = 6, 4.4, math.pi / 6, 0.3
		if shapeName == "Pentagon" then sides, rot = 5, math.pi / 2
		elseif shapeName == "Octagon" then sides, radius, rot = 8, 4.3, math.pi / 8
		elseif shapeName == "Crystal Diamond" then sides, radius, rot, thick = 4, 4.6, 0, 0.32
		elseif shapeName == "Triangle Gate" then sides, radius, rot, thick = 3, 4.8, math.pi / 2, 0.32
		elseif shapeName == "Stargate" then sides, radius, rot, thick = 24, 4.3, 0, 0.45
		elseif shapeName == "Black Hole" then sides, radius, rot, thick = 24, 4.1, 0, 0.22
		elseif shapeName == "Vortex Ring" then sides, radius, rot, thick = 20, 4.2, 0, 0.25
		elseif shapeName == "Clockwork" then sides, radius, rot, thick = 18, 4.2, 0, 0.28
		elseif shapeName == "Arc Reactor" then sides, radius, rot, thick = 20, 4.2, 0, 0.3
		end
		for i = 1, sides do
			local a1 = (i / sides) * math.pi * 2 + rot
			local a2 = ((i + 1) / sides) * math.pi * 2 + rot
			local p1 = Vector3.new(math.cos(a1) * radius, math.sin(a1) * radius, 0)
			local p2 = Vector3.new(math.cos(a2) * radius, math.sin(a2) * radius, 0)
			local mid = (p1 + p2) * 0.5
			local len = (p2 - p1).Magnitude + 0.25
			local ang = math.atan2(p2.Y - p1.Y, p2.X - p1.X)
			SpawnSegment("Poly_" .. i, CFrame.new(mid) * CFrame.Angles(0, 0, ang), Vector3.new(len, thick, 0.38), Enum.EasingStyle.Back, i * 0.025)
		end
		if shapeName == "Stargate" then
			for i = 1, 9 do
				local a = (i / 9) * math.pi * 2
				SpawnSegment("Chevron_" .. i, CFrame.new(math.cos(a) * 4.5, math.sin(a) * 4.5, 0) * CFrame.Angles(0, 0, a), Vector3.new(0.65, 0.55, 0.6), Enum.EasingStyle.Back, i * 0.03)
			end
		elseif shapeName == "Black Hole" then
			SpawnSegment("AccretionDisk", CFrame.Angles(0, 0, math.rad(15)), Vector3.new(11.5, 0.22, 0.45), Enum.EasingStyle.Elastic, 0.1)
		elseif shapeName == "Clockwork" then
			for i = 1, 12 do
				local a = (i / 12) * math.pi * 2
				SpawnSegment("Tooth_" .. i, CFrame.new(math.cos(a) * 4.55, math.sin(a) * 4.55, 0) * CFrame.Angles(0, 0, a), Vector3.new(0.45, 0.4, 0.35), Enum.EasingStyle.Back, i * 0.02)
			end
		elseif shapeName == "Arc Reactor" then
			for i = 1, 10 do
				local a = (i / 10) * math.pi * 2
				SpawnSegment("Coil_" .. i, CFrame.new(math.cos(a) * 3.85, math.sin(a) * 3.85, 0) * CFrame.Angles(0, 0, a), Vector3.new(0.55, 0.45, 0.45))
			end
		end

	elseif shapeName == "Nether Frame" then
		local t = 0.85
		SpawnSegment("Top", CFrame.new(0, H/2 + t/2, 0), Vector3.new(W + t*2, t, 0.9), Enum.EasingStyle.Bounce, 0.05)
		SpawnSegment("Bot", CFrame.new(0, -H/2 - t/2, 0), Vector3.new(W + t*2, t, 0.9), Enum.EasingStyle.Bounce, 0.1)
		SpawnSegment("Left", CFrame.new(-W/2 - t/2, 0, 0), Vector3.new(t, H, 0.9), Enum.EasingStyle.Bounce, 0.15)
		SpawnSegment("Right", CFrame.new(W/2 + t/2, 0, 0), Vector3.new(t, H, 0.9), Enum.EasingStyle.Bounce, 0.2)

	elseif shapeName == "Torii Gate" then
		SpawnSegment("PillarL", CFrame.new(-2.6, 0, 0), Vector3.new(0.45, 8.4, 0.45), Enum.EasingStyle.Back, 0.05)
		SpawnSegment("PillarR", CFrame.new(2.6, 0, 0), Vector3.new(0.45, 8.4, 0.45), Enum.EasingStyle.Back, 0.05)
		SpawnSegment("TopBeam", CFrame.new(0, 4.3, 0), Vector3.new(7.8, 0.45, 0.55), Enum.EasingStyle.Back, 0.12)
		SpawnSegment("SubBeam", CFrame.new(0, 3.3, 0), Vector3.new(6.4, 0.3, 0.4), Enum.EasingStyle.Back, 0.16)
		SpawnSegment("Base", CFrame.new(0, -4.1, 0), Vector3.new(6.0, 0.25, 0.5), Enum.EasingStyle.Back, 0.2)

	elseif shapeName == "Rune Monolith" then
		SpawnSegment("LeftStone", CFrame.new(-2.9, 0, 0), Vector3.new(0.7, 8.6, 0.6), Enum.EasingStyle.Quart, 0.05)
		SpawnSegment("RightStone", CFrame.new(2.9, 0, 0), Vector3.new(0.7, 8.6, 0.6), Enum.EasingStyle.Quart, 0.05)
		SpawnSegment("CapStone", CFrame.new(0, 4.5, 0), Vector3.new(6.8, 0.8, 0.65), Enum.EasingStyle.Quart, 0.12)
		for y = -2.5, 2.5, 1.6 do
			SpawnSegment("RuneL_" .. y, CFrame.new(-2.9, y, 0.32), Vector3.new(0.25, 0.6, 0.1), Enum.EasingStyle.Quad, 0.2)
			SpawnSegment("RuneR_" .. y, CFrame.new(2.9, y, 0.32), Vector3.new(0.25, 0.6, 0.1), Enum.EasingStyle.Quad, 0.2)
		end

	elseif shapeName == "Quantum Grid" then
		SpawnSegment("Top", CFrame.new(0, H/2, 0), Vector3.new(W + 0.4, 0.25, 0.35))
		SpawnSegment("Bot", CFrame.new(0, -H/2, 0), Vector3.new(W + 0.4, 0.25, 0.35))
		SpawnSegment("Left", CFrame.new(-W/2, 0, 0), Vector3.new(0.25, H, 0.35))
		SpawnSegment("Right", CFrame.new(W/2, 0, 0), Vector3.new(0.25, H, 0.35))
		for i = -1, 1, 2 do
			SpawnSegment("GridV" .. i, CFrame.new(i * 1.3, 0, 0), Vector3.new(0.08, H, 0.12))
			SpawnSegment("GridH" .. i, CFrame.new(0, i * 2.0, 0), Vector3.new(W, 0.08, 0.12))
		end

	elseif shapeName == "DNA Helix" then
		for i = -4, 4 do
			local y = i * 0.95
			local x = math.sin(i * 0.8) * 2.2
			SpawnSegment("DnaL_" .. i, CFrame.new(-x, y, 0), Vector3.new(0.4, 0.4, 0.4), Enum.EasingStyle.Back, (i + 5) * 0.03)
			SpawnSegment("DnaR_" .. i, CFrame.new(x, y, 0), Vector3.new(0.4, 0.4, 0.4), Enum.EasingStyle.Back, (i + 5) * 0.03)
			SpawnSegment("DnaBar_" .. i, CFrame.new(0, y, 0), Vector3.new(math.abs(x) * 2, 0.12, 0.12), Enum.EasingStyle.Quad, (i + 5) * 0.03)
		end

	elseif shapeName == "Star Gate" or shapeName == "Gothic Arch" or shapeName == "Lightning Tear" or shapeName == "Eye of Sauron" or shapeName == "Heart Rift" or shapeName == "Keyhole" or shapeName == "Shield Gate" then
		local function DrawPts(pts, tag, thick)
			for i = 1, #pts - 1 do
				local p1, p2 = pts[i], pts[i + 1]
				local mid = (p1 + p2) * 0.5
				local len = (p2 - p1).Magnitude + 0.2
				local ang = math.atan2(p2.Y - p1.Y, p2.X - p1.X)
				SpawnSegment(tag .. i, CFrame.new(mid) * CFrame.Angles(0, 0, ang), Vector3.new(len, thick or 0.26, 0.34), Enum.EasingStyle.Quart, i * 0.025)
			end
		end
		if shapeName == "Star Gate" then
			local pts = {}
			for i = 0, 10 do
				local r = (i % 2 == 0) and 4.7 or 2.4
				local a = (i / 10) * math.pi * 2 + math.pi / 2
				table.insert(pts, Vector3.new(math.cos(a) * r, math.sin(a) * r, 0))
			end
			DrawPts(pts, "Star_", 0.25)
		elseif shapeName == "Gothic Arch" then
			DrawPts({ Vector3.new(-2.6,-4.1,0), Vector3.new(-2.6,1.2,0), Vector3.new(-1.6,3.1,0), Vector3.new(0,4.5,0), Vector3.new(1.6,3.1,0), Vector3.new(2.6,1.2,0), Vector3.new(2.6,-4.1,0), Vector3.new(-2.6,-4.1,0) }, "Arch_", 0.32)
		elseif shapeName == "Lightning Tear" then
			DrawPts({ Vector3.new(0,4.6,0), Vector3.new(-1.5,2.2,0), Vector3.new(-0.7,1.0,0), Vector3.new(-2.1,-0.5,0), Vector3.new(-0.9,-2.5,0), Vector3.new(0,-4.6,0) }, "BoltL_", 0.25)
			DrawPts({ Vector3.new(0,4.6,0), Vector3.new(1.3,2.0,0), Vector3.new(2.0,0.2,0), Vector3.new(0.8,-1.2,0), Vector3.new(1.7,-2.8,0), Vector3.new(0,-4.6,0) }, "BoltR_", 0.25)
		elseif shapeName == "Eye of Sauron" then
			local tPts, bPts = {}, {}
			for i = -4, 4 do
				local x = i * 1.1
				local y = (1 - (i / 4)^2) * 3.2
				table.insert(tPts, Vector3.new(x, y, 0))
				table.insert(bPts, Vector3.new(x, -y, 0))
			end
			DrawPts(tPts, "EyeT_", 0.28)
			DrawPts(bPts, "EyeB_", 0.28)
			SpawnSegment("Pupil", CFrame.new(0, 0, 0.05), Vector3.new(0.35, 4.8, 0.15))
		elseif shapeName == "Heart Rift" then
			local pts = {}
			for i = 0, 24 do
				local t = (i / 24) * math.pi * 2
				local x = 16 * (math.sin(t)^3) * 0.26
				local y = (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) * 0.26 + 0.5
				table.insert(pts, Vector3.new(x, y, 0))
			end
			DrawPts(pts, "Heart_", 0.26)
		elseif shapeName == "Keyhole" then
			local cPts = {}
			for i = 0, 16 do
				local a = (i / 16) * math.pi * 2
				table.insert(cPts, Vector3.new(math.cos(a) * 2.3, math.sin(a) * 2.3 + 1.5, 0))
			end
			DrawPts(cPts, "KeyC_", 0.28)
			DrawPts({ Vector3.new(-1.2, -0.3, 0), Vector3.new(-2.2, -4.4, 0), Vector3.new(2.2, -4.4, 0), Vector3.new(1.2, -0.3, 0) }, "KeyB_", 0.28)
		elseif shapeName == "Shield Gate" then
			DrawPts({ Vector3.new(-2.7,4.1,0), Vector3.new(2.7,4.1,0), Vector3.new(2.7,-0.5,0), Vector3.new(0,-4.5,0), Vector3.new(-2.7,-0.5,0), Vector3.new(-2.7,4.1,0) }, "Shield_", 0.3)
		end

	else
		local borders = {
			{ Name = "Top", Offset = CFrame.new(0, H/2, 0), TargetSize = Vector3.new(W + 0.35, 0.22, 0.35) },
			{ Name = "Bottom", Offset = CFrame.new(0, -H/2, 0), TargetSize = Vector3.new(W + 0.35, 0.22, 0.35) },
			{ Name = "Left", Offset = CFrame.new(-W/2, 0, 0), TargetSize = Vector3.new(0.22, H, 0.35) },
			{ Name = "Right", Offset = CFrame.new(W/2, 0, 0), TargetSize = Vector3.new(0.22, H, 0.35) },
		}
		for _, b in ipairs(borders) do SpawnSegment(b.Name, b.Offset, b.TargetSize, Enum.EasingStyle.Back, 0) end
	end
end

local function CreateSingleTimeDoor(parentFolder, doorName, doorCFrame, otherSideCFrame, portalColor, metaName, metaCoords, metaColor, pairData)
	local model = Instance.new("Model")
	model.Name = doorName
	model.Parent = parentFolder

	local shape = ConfigData.PortalShape or "TVA Door"
	local W, H = 5.2, 8.2
	local coreShape = Enum.PartType.Block

	if shape == "Doctor Strange" or shape == "Stargate" or shape == "Black Hole" or shape == "Vortex Ring" or shape == "Clockwork" or shape == "Arc Reactor" or shape == "Cyber Hex" or shape == "Octagon" or shape == "Pentagon" then
		W, H = 7.4, 7.4
		coreShape = Enum.PartType.Cylinder
	elseif shape == "Rick & Morty" or shape == "Heart Rift" then
		W, H = 6.2, 8.2
		coreShape = Enum.PartType.Cylinder
	elseif shape == "Eye of Sauron" then
		W, H = 8.0, 5.4
coreShape = Enum.PartType.Cylinder
elseif shape == "Triangle Gate" or shape == "Star Gate" or shape == "Crystal Diamond" then
W, H = 5.8, 5.8
coreShape = Enum.PartType.Cylinder
elseif shape == "Space Rift" or shape == "Lightning Tear" or shape == "DNA Helix" then
W, H = 2.6, 7.2
elseif shape == "Keyhole" then
W, H = 3.6, 7.4
end
local core = Instance.new("Part")
core.Name = "PortalCore"
core.Anchored = true
core.CanCollide = false
core.Shape = coreShape
core.Material = Enum.Material.ForceField
core.Color = portalColor
core.Transparency = 0.88
core.Size = Vector3.new(0.1, 0.1, 0.1)
core.CFrame = (coreShape == Enum.PartType.Cylinder) and (doorCFrame * CFrame.Angles(0, math.rad(90), 0)) or doorCFrame
core.Parent = model
local innerGlow = Instance.new("Part")
innerGlow.Name = "InnerGlow"
innerGlow.Anchored = true
innerGlow.CanCollide = false
innerGlow.Shape = coreShape
innerGlow.Material = ConfigData.PortalGlow and Enum.Material.Neon or Enum.Material.SmoothPlastic
innerGlow.Color = portalColor
innerGlow.Transparency = 0.72
innerGlow.Size = Vector3.new(0.1, 0.1, 0.05)
innerGlow.CFrame = core.CFrame
innerGlow.Parent = model
BuildPortalShapeFrame(model, doorCFrame, portalColor, shape, W, H, pairData)
local light = Instance.new("PointLight")
light.Color = portalColor
light.Range = 14
light.Brightness = 2.4
light.Parent = core
local emitter = Instance.new("ParticleEmitter")
emitter.Color = ColorSequence.new(portalColor, Color3.new(1, 1, 1))
emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(1, 0) })
emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
emitter.Lifetime = NumberRange.new(0.6, 1.1)
emitter.Rate = 28
emitter.Speed = NumberRange.new(1, 3)
emitter.SpreadAngle = Vector2.new(35, 35)
emitter.LightEmission = 1
emitter.Parent = core
local targetCoreSize = (coreShape == Enum.PartType.Cylinder) and Vector3.new(0.25, H, W) or Vector3.new(W, H, 0.25)
local targetGlowSize = (coreShape == Enum.PartType.Cylinder) and Vector3.new(0.08, H - 0.15, W - 0.15) or Vector3.new(W - 0.15, H - 0.15, 0.08)
TweenService:Create(core, TweenInfo.new(0.38, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
Size = targetCoreSize
}):Play()
TweenService:Create(innerGlow, TweenInfo.new(0.38, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
Size = targetGlowSize
}):Play()
CreateDoorBillboard(core, metaName, metaCoords, metaColor)
task.defer(function()
PopulateOptimizedViewport(core, otherSideCFrame, portalColor, pairData)
end)
return core
end
local function SetWallPassthrough(doorCFrame, enable)
	local char = player.Character
	if not char then return end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CollisionGroup = enable and PORTAL_PLAYER_GROUP or "Default"
		end
	end

	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { PortalsRoot, char }

	local parts = workspace:GetPartBoundsInBox(doorCFrame * CFrame.new(0, 0, -2.5), Vector3.new(7, 9, 5), params)
	for _, obj in ipairs(parts) do
		if obj:IsA("BasePart") and obj.CanCollide and obj.Size.Y > 3 then
			obj.CollisionGroup = enable and PORTAL_WALL_GROUP or "Default"
		end
	end
end

local function CreateThirdPersonProxy(char, worldParent)
	if not char then return nil end
	local prevArch = char.Archivable
	char.Archivable = true
	local proxy = char:Clone()
	char.Archivable = prevArch
	if not proxy then return nil end

	proxy.Name = "TVA_3P_Proxy"
	local partMap = {}

	for _, desc in ipairs(proxy:GetDescendants()) do
		if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("Sound") or desc:IsA("BillboardGui") or desc:IsA("ForceField") then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			desc.CastShadow = false
			if desc.Name == "HumanoidRootPart" then
				desc.Transparency = 1
			end
		end
	end

	for _, origPart in ipairs(char:GetDescendants()) do
		if origPart:IsA("BasePart") then
			local targetParent = (origPart.Parent == char) and proxy or proxy:FindFirstChild(origPart.Parent.Name)
			local clonedPart = targetParent and targetParent:FindFirstChild(origPart.Name)
			if clonedPart and clonedPart:IsA("BasePart") then
				partMap[origPart] = clonedPart
			end
		end
	end

	local hum = proxy:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end

	proxy.Parent = worldParent
	return { Model = proxy, Parts = partMap }
end
local function OpenTwoWayPortals(destX, destY, destZ, customLabel, customLabelColorHex)
local char = player.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if not hrp then return end
if not ConfigData.MultiPortal then
CloseAllPortals()
end
PlaySoundEffect(hrp, 9118823106, 0.65, 0.9)
local portalColor = HexToColor3(ConfigData.PortalColorHex)
local labelColor = HexToColor3(customLabelColorHex or "#FFB000")
local labelTitle = (customLabel and customLabel ~= "") and customLabel or "Time Point"
local coordString = string.format("X: %.1f | Y: %.1f | Z: %.1f", destX, destY, destZ)
local pairFolder = Instance.new("Folder")
pairFolder.Name = "PortalPair_" .. tostring(#ActivePairs + 1)
pairFolder.Parent = PortalsRoot
local pairData = { Folder = pairFolder, Closed = false, Connections = {}, SurfaceGuis = {} }
table.insert(ActivePairs, pairData)
local entryPos = (hrp.CFrame * CFrame.new(0, 1.2, -6.5)).Position
local entryCFrame = CFrame.lookAt(entryPos, Vector3.new(hrp.Position.X, entryPos.Y, hrp.Position.Z))
local exitPos = Vector3.new(destX, destY + 1.2, destZ)
local exitCFrame = CFrame.new(exitPos) * (entryCFrame - entryCFrame.Position)
local doorA = CreateSingleTimeDoor(pairFolder, "EntryDoor", entryCFrame, exitCFrame, portalColor, "TO: " .. labelTitle, coordString, labelColor, pairData)
local doorB = CreateSingleTimeDoor(pairFolder, "ExitDoor", exitCFrame, entryCFrame, portalColor, "FROM: " .. labelTitle, coordString, labelColor, pairData)
local function GetTrueDoorCFrame(door)
	if door.Shape == Enum.PartType.Cylinder then
		return door.CFrame * CFrame.Angles(0, math.rad(-90), 0)
	end
	return door.CFrame
end
local function BindSeamlessPassthrough(door1, door2)
	local lastRootZ1, lastRootZ2 = nil, nil
	local lastCamZ1, lastCamZ2 = nil, nil
	local camPeekDoor = nil -- Хранит портал, в который сейчас "заглядывает" камера
	local wallBypassActive = false
	local partCooldowns = {}

	local function ExitCamPeek()
		if camPeekDoor then
			camPeekDoor = nil
			local cam = workspace.CurrentCamera
			if cam then
				cam.CameraType = Enum.CameraType.Custom
			end
		end
	end

	local function CheckDoorCrossing(fromDoor, toDoor, lastRootZ, lastCamZ)
		local c = player.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local cam = workspace.CurrentCamera
		if not root or not cam then return nil, nil end

		local halfW = (fromDoor.Shape == Enum.PartType.Cylinder and fromDoor.Size.Z or fromDoor.Size.X) * 0.5
		local halfH = fromDoor.Size.Y * 0.5
		local fromCF = GetTrueDoorCFrame(fromDoor)
		local toCF = GetTrueDoorCFrame(toDoor)

		local relRootPos = fromCF:PointToObjectSpace(root.Position)
		local nearPortal = math.abs(relRootPos.X) <= halfW + 2.0 and math.abs(relRootPos.Y) <= halfH + 2.0 and math.abs(relRootPos.Z) <= 6.0

		if nearPortal and not wallBypassActive then
			wallBypassActive = true
			SetWallPassthrough(fromCF, true)
			SetWallPassthrough(toCF, true)
		elseif not nearPortal and wallBypassActive then
			wallBypassActive = false
			SetWallPassthrough(fromCF, false)
			SetWallPassthrough(toCF, false)
		end

		if camPeekDoor == fromDoor then
			local virtualCamCF = fromCF * toCF:ToObjectSpace(cam.CFrame)
			local relVirtualPos = fromCF:PointToObjectSpace(virtualCamCF.Position)
			local rootSide = (relRootPos.Z >= 0) and 1 or -1
			local camSide = (relVirtualPos.Z >= 0) and 1 or -1

				local outOfWindow = math.abs(relVirtualPos.X) > halfW + 0.3 or math.abs(relVirtualPos.Y) > halfH + 0.3
			if camSide == rootSide or outOfWindow or not nearPortal then
				ExitCamPeek()
			else
					local zoomDist = (cam.CFrame.Position - cam.Focus.Position).Magnitude
				local lookVec = cam.CFrame.LookVector
				local headPos = root.Position + Vector3.new(0, 1.5, 0)
				local desiredLocalCamPos = headPos - lookVec * zoomDist
				local desiredLocalCamCF = CFrame.lookAt(desiredLocalCamPos, headPos)

				local relDesired = fromCF:ToObjectSpace(desiredLocalCamCF)
			
				local clampedX = math.clamp(relDesired.X, -halfW + 0.2, halfW - 0.2)
				local clampedY = math.clamp(relDesired.Y, -halfH + 0.2, halfH - 0.2)
				local clampedRelCF = CFrame.new(clampedX, clampedY, relDesired.Z) * (relDesired - relDesired.Position)

				cam.CameraType = Enum.CameraType.Scriptable
				cam.CFrame = toCF * clampedRelCF
			end
		elseif camPeekDoor == nil and nearPortal then
			local relCamPos = fromCF:PointToObjectSpace(cam.CFrame.Position)
			local camInBounds = math.abs(relCamPos.X) <= halfW and math.abs(relCamPos.Y) <= halfH and math.abs(relCamPos.Z) <= 5.0
			if camInBounds and lastCamZ ~= nil and ((lastCamZ < 0 and relCamPos.Z >= 0) or (lastCamZ > 0 and relCamPos.Z <= 0)) then
				local rootSide = (relRootPos.Z >= 0) and 1 or -1
				local camSide = (relCamPos.Z >= 0) and 1 or -1
				if camSide ~= rootSide then
					camPeekDoor = fromDoor
					local relCamCF = fromCF:ToObjectSpace(cam.CFrame)
					cam.CameraType = Enum.CameraType.Scriptable
					cam.CFrame = toCF * relCamCF
				end
			end
		end
		local rootInBounds = math.abs(relRootPos.X) <= halfW + 0.8 and math.abs(relRootPos.Y) <= halfH + 1.2 and math.abs(relRootPos.Z) <= 5.0
		if not rootInBounds then
			local curRelCam = fromCF:PointToObjectSpace(cam.CFrame.Position)
			return nil, (math.abs(curRelCam.X) <= halfW and math.abs(curRelCam.Y) <= halfH and math.abs(curRelCam.Z) <= 5.0) and curRelCam.Z or nil
		end

		if lastRootZ ~= nil and ((lastRootZ < 0 and relRootPos.Z >= 0) or (lastRootZ > 0 and relRootPos.Z <= 0)) then
			if portalCooldown then return relRootPos.Z, nil end
			portalCooldown = true

			local wasPeekingThisDoor = (camPeekDoor == fromDoor)
			ExitCamPeek()

			local relHRP = fromCF:ToObjectSpace(root.CFrame)
			local relCam = fromCF:ToObjectSpace(cam.CFrame)
			local exitSideSign = (lastRootZ < 0) and 1 or -1
			local shiftCF = CFrame.new(0, 0, exitSideSign * 0.35)

			root.CFrame = toCF * shiftCF * CFrame.new(relHRP.X, relHRP.Y, 0) * (relHRP - relHRP.Position)
			if not wasPeekingThisDoor then
				cam.CFrame = toCF * shiftCF * relCam
			end

			local relVel = fromCF:VectorToObjectSpace(root.AssemblyLinearVelocity)
			root.AssemblyLinearVelocity = toCF:VectorToWorldSpace(relVel)

			PlaySoundEffect(root, 9118823106, 0.35, 1.25)
			task.delay(0.25, function()
				portalCooldown = false
			end)
			return nil, nil
		end

		local nextCamZ = nil
		if camPeekDoor == nil then
			local curRelCam = fromCF:PointToObjectSpace(cam.CFrame.Position)
			if math.abs(curRelCam.X) <= halfW and math.abs(curRelCam.Y) <= halfH and math.abs(curRelCam.Z) <= 5.0 then
				nextCamZ = curRelCam.Z
			end
		end

		return relRootPos.Z, nextCamZ
	end
	local function BindPartPassthrough(fromDoor, toDoor)
		local conn = fromDoor.Touched:Connect(function(hit)
			if pairData.Closed or not hit or not hit.Parent then return end
			if hit:IsDescendantOf(PortalsRoot) or hit.Anchored then return end
			if player.Character and hit:IsDescendantOf(player.Character) then return end
			if hit.Parent:FindFirstChildOfClass("Humanoid") then return end
			if not hit:IsA("BasePart") or partCooldowns[hit] then return end
			partCooldowns[hit] = true
			local fromCF = GetTrueDoorCFrame(fromDoor)
			local toCF = GetTrueDoorCFrame(toDoor)
			local relCF = fromCF:ToObjectSpace(hit.CFrame)
			local relVel = fromCF:VectorToObjectSpace(hit.AssemblyLinearVelocity)
			local exitVel = toCF:VectorToWorldSpace(relVel)
			local pushSign = (relCF.Z >= 0) and 0.8 or -0.8
			hit.CFrame = toCF * CFrame.new(relCF.X, relCF.Y, pushSign) * (relCF - relCF.Position)
			hit.AssemblyLinearVelocity = exitVel
			task.delay(0.45, function()
				partCooldowns[hit] = nil
			end)
		end)
		table.insert(pairData.Connections, conn)
	end

	BindPartPassthrough(door1, door2)
	BindPartPassthrough(door2, door1)

	local passConn
	passConn = RunService.RenderStepped:Connect(function()
		if pairData.Closed or not door1.Parent or not door2.Parent then
			ExitCamPeek()
			if passConn then passConn:Disconnect() end
			return
		end
		lastRootZ1, lastCamZ1 = CheckDoorCrossing(door1, door2, lastRootZ1, lastCamZ1)
		if not portalCooldown then
			lastRootZ2, lastCamZ2 = CheckDoorCrossing(door2, door1, lastRootZ2, lastCamZ2)
		else
			lastRootZ2, lastCamZ2 = nil, nil
		end
	end)
	table.insert(pairData.Connections, passConn)
end
local function BindPartPassthrough(fromDoor, toDoor)
		local conn = fromDoor.Touched:Connect(function(hit)
			if pairData.Closed or not hit or not hit.Parent then return end
			if hit:IsDescendantOf(PortalsRoot) or hit.Anchored then return end
			if player.Character and hit:IsDescendantOf(player.Character) then return end
			if hit.Parent:FindFirstChildOfClass("Humanoid") then return end
			if not hit:IsA("BasePart") or partCooldowns[hit] then return end
			partCooldowns[hit] = true
			local fromCF = GetTrueDoorCFrame(fromDoor)
			local toCF = GetTrueDoorCFrame(toDoor)
			local relCF = fromCF:ToObjectSpace(hit.CFrame)
			local relVel = fromCF:VectorToObjectSpace(hit.AssemblyLinearVelocity)
			local exitVel = toCF:VectorToWorldSpace(relVel)
			local pushSign = (relCF.Z >= 0) and 0.8 or -0.8
			hit.CFrame = toCF * CFrame.new(relCF.X, relCF.Y, pushSign) * (relCF - relCF.Position)
			hit.AssemblyLinearVelocity = exitVel
			task.delay(0.45, function()
				partCooldowns[hit] = nil
			end)
		end)
		table.insert(pairData.Connections, conn)
	end
	BindPartPassthrough(door1, door2)
	BindPartPassthrough(door2, door1)
			local passConn
	passConn = RunService.RenderStepped:Connect(function()
		if pairData.Closed or not door1.Parent or not door2.Parent then
			if passConn then passConn:Disconnect() end
			return
		end
		lastRootZ1 = CheckDoorCrossing(door1, door2, lastRootZ1)
		if not portalCooldown then
			lastRootZ2 = CheckDoorCrossing(door2, door1, lastRootZ2)
		else
			lastRootZ2 = nil
		end
	end)
	table.insert(pairData.Connections, passConn)
end
BindSeamlessPassthrough(doorA, doorB)
if UpdatePortalCounterUI then UpdatePortalCounterUI() end
end
local function OpenPlacePortal(placeId, customLabel, customLabelColorHex)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	if not ConfigData.MultiPortal then
		CloseAllPortals()
	end
	PlaySoundEffect(hrp, 9118823106, 0.65, 0.85)
	local portalColor = HexToColor3(ConfigData.PortalColorHex)
	local labelColor = HexToColor3(customLabelColorHex or "#FFB000")
	local labelTitle = (customLabel and customLabel ~= "") and customLabel or "Timeline Jump"
	local idString = "PLACE ID: " .. tostring(placeId)

	local pairFolder = Instance.new("Folder")
	pairFolder.Name = "PlacePortal_" .. tostring(#ActivePairs + 1)
	pairFolder.Parent = PortalsRoot

	local pairData = { Folder = pairFolder, Closed = false, Connections = {}, SurfaceGuis = {} }
	table.insert(ActivePairs, pairData)

	local entryPos = (hrp.CFrame * CFrame.new(0, 1.2, -6.5)).Position
	local entryCFrame = CFrame.lookAt(entryPos, Vector3.new(hrp.Position.X, entryPos.Y, hrp.Position.Z))

	local doorA = CreateSingleTimeDoor(pairFolder, "PlaceEntryDoor", entryCFrame, nil, portalColor, "JUMP: " .. labelTitle, idString, labelColor, pairData)

	local function GetTrueDoorCFrame(door)
		if door.Shape == Enum.PartType.Cylinder then
			return door.CFrame * CFrame.Angles(0, math.rad(-90), 0)
		end
		return door.CFrame
	end

	local lastRelZ = nil
	local teleportTriggered = false
	local passConn

	passConn = RunService.RenderStepped:Connect(function()
		if pairData.Closed or not doorA.Parent then
			if passConn then passConn:Disconnect() end
			return
		end
		if teleportTriggered then return end

		local c = player.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if not root then return end

		local halfW = (doorA.Shape == Enum.PartType.Cylinder and doorA.Size.Z or doorA.Size.X) * 0.5 + 0.8
		local halfH = doorA.Size.Y * 0.5 + 1.2
		local fromCF = GetTrueDoorCFrame(doorA)
		local relPos = fromCF:PointToObjectSpace(root.Position)

		local inBounds = math.abs(relPos.X) <= halfW and math.abs(relPos.Y) <= halfH and math.abs(relPos.Z) <= 5.5
		if not inBounds then
			lastRelZ = nil
			return
		end

		if lastRelZ ~= nil and ((lastRelZ < 0 and relPos.Z >= 0) or (lastRelZ > 0 and relPos.Z <= 0)) then
			teleportTriggered = true
			PlaySoundEffect(root, 9118823106, 0.6, 1.35)
			TriggerLocalTeleportFX(portalColor)
			pcall(function()
				TeleportService:Teleport(tonumber(placeId), player)
			end)
			task.delay(3, function()
				teleportTriggered = false
			end)
			return
		end

		lastRelZ = relPos.Z
	end)

	table.insert(pairData.Connections, passConn)
	if UpdatePortalCounterUI then UpdatePortalCounterUI() end
end
local oldGui = playerGui:FindFirstChild("TVATemPadGui")
if oldGui then oldGui:Destroy() end
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TVATemPadGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui
local selectedWpColor = "#00E5FF"
local isMinimized = false
local miniBtn = Instance.new("TextButton")
miniBtn.Name = "MiniTemPadBtn"
miniBtn.Size = UDim2.new(0, 118, 0, 38)
miniBtn.Position = UDim2.new(0.5, -59, 0.08, 0)
miniBtn.BackgroundColor3 = Color3.fromRGB(22, 17, 14)
miniBtn.Text = "T"
miniBtn.Font = Enum.Font.Code
miniBtn.TextSize = 12
miniBtn.TextColor3 = HexToColor3(ConfigData.PortalColorHex)
miniBtn.Visible = false
miniBtn.Active = true
miniBtn.Draggable = true
miniBtn.Parent = screenGui
Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 8)
local miniStroke = Instance.new("UIStroke", miniBtn)
miniStroke.Color = HexToColor3(ConfigData.PortalColorHex)
miniStroke.Thickness = 2
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 480, 0, 445)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(22, 17, 14)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)
local uiScale = Instance.new("UIScale")
uiScale.Scale = 0
uiScale.Parent = mainFrame
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = HexToColor3(ConfigData.PortalColorHex)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(0, 150, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "TVA TemPad // v12"
titleLabel.Font = Enum.Font.Code
titleLabel.TextSize = 13
titleLabel.TextColor3 = HexToColor3(ConfigData.PortalColorHex)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar
local scaleDownBtn = Instance.new("TextButton")
scaleDownBtn.Size = UDim2.new(0, 26, 0, 26)
scaleDownBtn.Position = UDim2.new(1, -206, 0.5, -13)
scaleDownBtn.BackgroundColor3 = Color3.fromRGB(22, 17, 14)
scaleDownBtn.Text = "-"
scaleDownBtn.Font = Enum.Font.Code
scaleDownBtn.TextSize = 14
scaleDownBtn.TextColor3 = Color3.new(1, 1, 1)
scaleDownBtn.Parent = topBar
Instance.new("UICorner", scaleDownBtn).CornerRadius = UDim.new(0, 6)
local scaleUpBtn = Instance.new("TextButton")
scaleUpBtn.Size = UDim2.new(0, 26, 0, 26)
scaleUpBtn.Position = UDim2.new(1, -176, 0.5, -13)
scaleUpBtn.BackgroundColor3 = Color3.fromRGB(22, 17, 14)
scaleUpBtn.Text = "+"
scaleUpBtn.Font = Enum.Font.Code
scaleUpBtn.TextSize = 14
scaleUpBtn.TextColor3 = Color3.new(1, 1, 1)
scaleUpBtn.Parent = topBar
Instance.new("UICorner", scaleUpBtn).CornerRadius = UDim.new(0, 6)
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 44, 0, 26)
minimizeBtn.Position = UDim2.new(1, -146, 0.5, -13)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(22, 17, 14)
minimizeBtn.Text = "MIN"
minimizeBtn.Font = Enum.Font.Code
minimizeBtn.TextSize = 11
minimizeBtn.TextColor3 = Color3.new(1, 1, 1)
minimizeBtn.Parent = topBar
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)
local toggleListBtn = Instance.new("TextButton")
toggleListBtn.Size = UDim2.new(0, 90, 0, 26)
toggleListBtn.Position = UDim2.new(1, -96, 0.5, -13)
toggleListBtn.BackgroundColor3 = HexToColor3(ConfigData.PortalColorHex)
toggleListBtn.Text = "LIST"
toggleListBtn.Font = Enum.Font.Code
toggleListBtn.TextSize = 11
toggleListBtn.TextColor3 = Color3.fromRGB(18, 12, 8)
toggleListBtn.Parent = topBar
Instance.new("UICorner", toggleListBtn).CornerRadius = UDim.new(0, 6)
local homePage = Instance.new("Frame")
homePage.Size = UDim2.new(1, -24, 1, -50)
homePage.Position = UDim2.new(0, 12, 0, 46)
homePage.BackgroundTransparency = 1
homePage.Parent = mainFrame
local coordBox = Instance.new("TextBox")
coordBox.Size = UDim2.new(1, -112, 0, 34)
coordBox.Position = UDim2.new(0, 0, 0, 2)
coordBox.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
coordBox.PlaceholderText = "Coordinates: X, Y, Z"
coordBox.Text = ""
coordBox.Font = Enum.Font.Code
coordBox.TextSize = 13
coordBox.TextColor3 = Color3.fromRGB(255, 232, 205)
coordBox.ClearTextOnFocus = false
coordBox.Parent = homePage
Instance.new("UICorner", coordBox).CornerRadius = UDim.new(0, 6)
local quickPosBtn = Instance.new("TextButton")
quickPosBtn.Size = UDim2.new(0, 106, 0, 34)
quickPosBtn.Position = UDim2.new(1, -106, 0, 2)
quickPosBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
quickPosBtn.Text = "CURRENT POS"
quickPosBtn.Font = Enum.Font.Code
quickPosBtn.TextSize = 12
quickPosBtn.TextColor3 = Color3.fromRGB(255, 232, 205)
quickPosBtn.Parent = homePage
Instance.new("UICorner", quickPosBtn).CornerRadius = UDim.new(0, 6)
local openDoorBtn = Instance.new("TextButton")
openDoorBtn.Size = UDim2.new(1, -124, 0, 36)
openDoorBtn.Position = UDim2.new(0, 0, 0, 42)
openDoorBtn.BackgroundColor3 = HexToColor3(ConfigData.PortalColorHex)
openDoorBtn.Text = "OPT"
openDoorBtn.Font = Enum.Font.Code
openDoorBtn.TextSize = 13
openDoorBtn.TextColor3 = Color3.fromRGB(18, 12, 8)
openDoorBtn.Parent = homePage
Instance.new("UICorner", openDoorBtn).CornerRadius = UDim.new(0, 8)
local closeAllBtn = Instance.new("TextButton")
closeAllBtn.Size = UDim2.new(0, 118, 0, 36)
closeAllBtn.Position = UDim2.new(1, -118, 0, 42)
closeAllBtn.BackgroundColor3 = Color3.fromRGB(150, 35, 35)
closeAllBtn.Text = "CLOSE ALL (0)"
closeAllBtn.Font = Enum.Font.Code
closeAllBtn.TextSize = 12
closeAllBtn.TextColor3 = Color3.new(1, 1, 1)
closeAllBtn.Parent = homePage
Instance.new("UICorner", closeAllBtn).CornerRadius = UDim.new(0, 8)
local togglesRow = Instance.new("Frame")
togglesRow.Size = UDim2.new(1, 0, 0, 30)
togglesRow.Position = UDim2.new(0, 0, 0, 84)
togglesRow.BackgroundTransparency = 1
togglesRow.Parent = homePage
local multiToggleBtn = Instance.new("TextButton")
multiToggleBtn.Size = UDim2.new(0.33, -4, 1, 0)
multiToggleBtn.Position = UDim2.new(0, 0, 0, 0)
multiToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
multiToggleBtn.Font = Enum.Font.Code
multiToggleBtn.TextSize = 10
multiToggleBtn.Parent = togglesRow
Instance.new("UICorner", multiToggleBtn).CornerRadius = UDim.new(0, 6)
local bbToggleBtn = Instance.new("TextButton")
bbToggleBtn.Size = UDim2.new(0.33, -4, 1, 0)
bbToggleBtn.Position = UDim2.new(0.335, 0, 0, 0)
bbToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
bbToggleBtn.Font = Enum.Font.Code
bbToggleBtn.TextSize = 10
bbToggleBtn.Parent = togglesRow
Instance.new("UICorner", bbToggleBtn).CornerRadius = UDim.new(0, 6)
local vpToggleBtn = Instance.new("TextButton")
vpToggleBtn.Size = UDim2.new(0.33, 0, 1, 0)
vpToggleBtn.Position = UDim2.new(0.67, 0, 0, 0)
vpToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
vpToggleBtn.Font = Enum.Font.Code
vpToggleBtn.TextSize = 10
vpToggleBtn.Parent = togglesRow
Instance.new("UICorner", vpToggleBtn).CornerRadius = UDim.new(0, 6)
local radiusRow = Instance.new("Frame")
radiusRow.Size = UDim2.new(1, 0, 0, 28)
radiusRow.Position = UDim2.new(0, 0, 0, 120)
radiusRow.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
radiusRow.Parent = homePage
Instance.new("UICorner", radiusRow).CornerRadius = UDim.new(0, 6)
local radiusLabel = Instance.new("TextLabel")
radiusLabel.Size = UDim2.new(1, -76, 1, 0)
radiusLabel.Position = UDim2.new(0, 10, 0, 0)
radiusLabel.BackgroundTransparency = 1
radiusLabel.Text = "VIEWPORT RADIUS: 65 STUDS"
radiusLabel.Font = Enum.Font.Code
radiusLabel.TextSize = 11
radiusLabel.TextXAlignment = Enum.TextXAlignment.Left
radiusLabel.Parent = radiusRow
local radMinusBtn = Instance.new("TextButton")
radMinusBtn.Size = UDim2.new(0, 30, 0, 22)
radMinusBtn.Position = UDim2.new(1, -68, 0.5, -11)
radMinusBtn.BackgroundColor3 = Color3.fromRGB(22, 17, 14)
radMinusBtn.Text = "-"
radMinusBtn.Font = Enum.Font.Code
radMinusBtn.TextSize = 13
radMinusBtn.TextColor3 = Color3.new(1, 1, 1)
radMinusBtn.Parent = radiusRow
Instance.new("UICorner", radMinusBtn).CornerRadius = UDim.new(0, 4)
local radPlusBtn = Instance.new("TextButton")
radPlusBtn.Size = UDim2.new(0, 30, 0, 22)
radPlusBtn.Position = UDim2.new(1, -34, 0.5, -11)
radPlusBtn.BackgroundColor3 = Color3.fromRGB(22, 17, 14)
radPlusBtn.Text = "+"
radPlusBtn.Font = Enum.Font.Code
radPlusBtn.TextSize = 13
radPlusBtn.TextColor3 = Color3.new(1, 1, 1)
radPlusBtn.Parent = radiusRow
Instance.new("UICorner", radPlusBtn).CornerRadius = UDim.new(0, 4)
local dropRow = Instance.new("Frame")
dropRow.Size = UDim2.new(1, 0, 0, 30)
dropRow.Position = UDim2.new(0, 0, 0, 154)
dropRow.BackgroundTransparency = 1
dropRow.ZIndex = 5
dropRow.Parent = homePage
local portalDropBtn = Instance.new("TextButton")
portalDropBtn.Size = UDim2.new(0.5, -4, 1, 0)
portalDropBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
portalDropBtn.Text = "PORTAL CUSTOMIZE"
portalDropBtn.Font = Enum.Font.Code
portalDropBtn.TextSize = 11
portalDropBtn.TextColor3 = Color3.new(1, 1, 1)
portalDropBtn.ZIndex = 5
portalDropBtn.Parent = dropRow
Instance.new("UICorner", portalDropBtn).CornerRadius = UDim.new(0, 6)
local themeDropBtn = Instance.new("TextButton")
themeDropBtn.Size = UDim2.new(0.5, -4, 1, 0)
themeDropBtn.Position = UDim2.new(0.5, 4, 0, 0)
themeDropBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
themeDropBtn.Text = "UI THEME v"
themeDropBtn.Font = Enum.Font.Code
themeDropBtn.TextSize = 11
themeDropBtn.TextColor3 = Color3.new(1, 1, 1)
themeDropBtn.ZIndex = 5
themeDropBtn.Parent = dropRow
Instance.new("UICorner", themeDropBtn).CornerRadius = UDim.new(0, 6)
local portalCustomFrame = Instance.new("Frame")
portalCustomFrame.Size = UDim2.new(1, 0, 0, 232)
portalCustomFrame.Position = UDim2.new(0, 0, 0, 188)
portalCustomFrame.BackgroundColor3 = Color3.fromRGB(20, 15, 12)
portalCustomFrame.Visible = false
portalCustomFrame.ZIndex = 25
portalCustomFrame.Parent = homePage
Instance.new("UICorner", portalCustomFrame).CornerRadius = UDim.new(0, 8)
local customStroke = Instance.new("UIStroke", portalCustomFrame)
customStroke.Color = HexToColor3(ConfigData.PortalColorHex)
customStroke.Thickness = 1.5
local customHeader = Instance.new("TextLabel")
customHeader.Size = UDim2.new(1, -50, 0, 24)
customHeader.Position = UDim2.new(0, 10, 0, 4)
customHeader.BackgroundTransparency = 1
customHeader.Text = "PORTAL CUSTOMIZATION"
customHeader.Font = Enum.Font.Code
customHeader.TextSize = 12
customHeader.TextColor3 = Color3.new(1, 1, 1)
customHeader.TextXAlignment = Enum.TextXAlignment.Left
customHeader.ZIndex = 26
customHeader.Parent = portalCustomFrame
local closeCustomBtn = Instance.new("TextButton")
closeCustomBtn.Size = UDim2.new(0, 28, 0, 20)
closeCustomBtn.Position = UDim2.new(1, -34, 0, 6)
closeCustomBtn.BackgroundColor3 = Color3.fromRGB(140, 35, 35)
closeCustomBtn.Text = "X"
closeCustomBtn.Font = Enum.Font.Code
closeCustomBtn.TextSize = 11
closeCustomBtn.TextColor3 = Color3.new(1, 1, 1)
closeCustomBtn.ZIndex = 26
closeCustomBtn.Parent = portalCustomFrame
Instance.new("UICorner", closeCustomBtn).CornerRadius = UDim.new(0, 4)
local colorColTitle = Instance.new("TextLabel")
colorColTitle.Size = UDim2.new(0.48, 0, 0, 18)
colorColTitle.Position = UDim2.new(0, 10, 0, 30)
colorColTitle.BackgroundTransparency = 1
colorColTitle.Text = "COLOR:"
colorColTitle.Font = Enum.Font.Code
colorColTitle.TextSize = 10
colorColTitle.TextColor3 = Color3.fromRGB(180, 160, 140)
colorColTitle.TextXAlignment = Enum.TextXAlignment.Left
colorColTitle.ZIndex = 26
colorColTitle.Parent = portalCustomFrame
local portalDropMenu = Instance.new("ScrollingFrame")
portalDropMenu.Size = UDim2.new(0.48, -12, 0, 145)
portalDropMenu.Position = UDim2.new(0, 10, 0, 48)
portalDropMenu.BackgroundColor3 = Color3.fromRGB(28, 22, 18)
portalDropMenu.ZIndex = 26
portalDropMenu.ScrollBarThickness = 4
portalDropMenu.AutomaticCanvasSize = Enum.AutomaticSize.Y
portalDropMenu.CanvasSize = UDim2.new(0, 0, 0, 0)
portalDropMenu.Parent = portalCustomFrame
Instance.new("UICorner", portalDropMenu).CornerRadius = UDim.new(0, 6)
Instance.new("UIListLayout", portalDropMenu).Padding = UDim.new(0, 3)
local shapeColTitle = Instance.new("TextLabel")
shapeColTitle.Size = UDim2.new(0.48, 0, 0, 18)
shapeColTitle.Position = UDim2.new(0.51, 0, 0, 30)
shapeColTitle.BackgroundTransparency = 1
shapeColTitle.Text = "SHAPE:"
shapeColTitle.Font = Enum.Font.Code
shapeColTitle.TextSize = 10
shapeColTitle.TextColor3 = Color3.fromRGB(180, 160, 140)
shapeColTitle.TextXAlignment = Enum.TextXAlignment.Left
shapeColTitle.ZIndex = 26
shapeColTitle.Parent = portalCustomFrame
local shapeDropMenu = Instance.new("ScrollingFrame")
shapeDropMenu.Size = UDim2.new(0.48, -10, 0, 145)
shapeDropMenu.Position = UDim2.new(0.51, 0, 0, 48)
shapeDropMenu.BackgroundColor3 = Color3.fromRGB(28, 22, 18)
shapeDropMenu.ZIndex = 26
shapeDropMenu.ScrollBarThickness = 4
shapeDropMenu.AutomaticCanvasSize = Enum.AutomaticSize.Y
shapeDropMenu.CanvasSize = UDim2.new(0, 0, 0, 0)
shapeDropMenu.Parent = portalCustomFrame
Instance.new("UICorner", shapeDropMenu).CornerRadius = UDim.new(0, 6)
Instance.new("UIListLayout", shapeDropMenu).Padding = UDim.new(0, 3)
local glowToggleBtn = Instance.new("TextButton")
glowToggleBtn.Size = UDim2.new(1, -20, 0, 26)
glowToggleBtn.Position = UDim2.new(0, 10, 1, -32)
glowToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
glowToggleBtn.Font = Enum.Font.Code
glowToggleBtn.TextSize = 11
glowToggleBtn.ZIndex = 26
glowToggleBtn.Parent = portalCustomFrame
Instance.new("UICorner", glowToggleBtn).CornerRadius = UDim.new(0, 6)
local themeDropMenu = Instance.new("ScrollingFrame")
themeDropMenu.Size = UDim2.new(0.5, -4, 0, 150)
themeDropMenu.Position = UDim2.new(0.5, 4, 0, 186)
themeDropMenu.BackgroundColor3 = Color3.fromRGB(20, 15, 12)
themeDropMenu.Visible = false
themeDropMenu.ZIndex = 20
themeDropMenu.ScrollBarThickness = 4
themeDropMenu.AutomaticCanvasSize = Enum.AutomaticSize.Y
themeDropMenu.CanvasSize = UDim2.new(0, 0, 0, 0)
themeDropMenu.Parent = homePage
Instance.new("UICorner", themeDropMenu).CornerRadius = UDim.new(0, 6)
Instance.new("UIListLayout", themeDropMenu).Padding = UDim.new(0, 3)
local saveTitle = Instance.new("TextLabel")
saveTitle.Size = UDim2.new(1, 0, 0, 20)
saveTitle.Position = UDim2.new(0, 0, 0, 192)
saveTitle.BackgroundTransparency = 1
saveTitle.Text = "WAYPOINT LABEL (SECTION: " .. ConfigData.SelectedSection .. ")"
saveTitle.Font = Enum.Font.Code
saveTitle.TextSize = 11
saveTitle.TextColor3 = Color3.fromRGB(170, 140, 115)
saveTitle.TextXAlignment = Enum.TextXAlignment.Left
saveTitle.Parent = homePage
local wpNameBox = Instance.new("TextBox")
wpNameBox.Size = UDim2.new(1, 0, 0, 32)
wpNameBox.Position = UDim2.new(0, 0, 0, 214)
wpNameBox.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
wpNameBox.PlaceholderText = "Waypoint name"
wpNameBox.Text = ""
wpNameBox.Font = Enum.Font.Code
wpNameBox.TextSize = 12
wpNameBox.TextColor3 = Color3.fromRGB(255, 232, 205)
wpNameBox.Parent = homePage
Instance.new("UICorner", wpNameBox).CornerRadius = UDim.new(0, 6)
local wpColorRow = Instance.new("ScrollingFrame")
wpColorRow.Size = UDim2.new(1, 0, 0, 32)
wpColorRow.Position = UDim2.new(0, 0, 0, 250)
wpColorRow.BackgroundTransparency = 1
wpColorRow.BorderSizePixel = 0
wpColorRow.ScrollBarThickness = 3
wpColorRow.ScrollingDirection = Enum.ScrollingDirection.X
wpColorRow.CanvasSize = UDim2.new(0, #PORTAL_COLORS * 28, 0, 0)
wpColorRow.Parent = homePage
local colorDots = {}
for i, item in ipairs(PORTAL_COLORS) do
local dot = Instance.new("TextButton")
dot.Size = UDim2.new(0, 22, 0, 22)
dot.Position = UDim2.new(0, (i - 1) * 28, 0, 2)
dot.BackgroundColor3 = HexToColor3(item.Hex)
dot.Text = ""
dot.Parent = wpColorRow
Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
local st = Instance.new("UIStroke")
st.Color = Color3.new(1, 1, 1)
st.Thickness = (item.Hex == selectedWpColor) and 2 or 0
st.Parent = dot
table.insert(colorDots, { stroke = st, hex = item.Hex })
dot.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.2)
selectedWpColor = item.Hex
for _, d in ipairs(colorDots) do
d.stroke.Thickness = (d.hex == item.Hex) and 2 or 0
end
end)
end
local addWpBtn = Instance.new("TextButton")
addWpBtn.Size = UDim2.new(1, 0, 0, 36)
addWpBtn.Position = UDim2.new(0, 0, 0, 284)
addWpBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
addWpBtn.Text = "SAVE WAYPOINT"
addWpBtn.Font = Enum.Font.Code
addWpBtn.TextSize = 13
addWpBtn.TextColor3 = Color3.fromRGB(255, 232, 205)
addWpBtn.Parent = homePage
Instance.new("UICorner", addWpBtn).CornerRadius = UDim.new(0, 6)
local isPickingPos = false
local isPlaceMode = false
local clickPosBtn = Instance.new("TextButton")
clickPosBtn.Size = UDim2.new(0.5, -4, 0, 24)
clickPosBtn.Position = UDim2.new(0, 0, 0, 326)
clickPosBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
clickPosBtn.Text = "CLICK POS: OFF"
clickPosBtn.Font = Enum.Font.Code
clickPosBtn.TextSize = 11
clickPosBtn.TextColor3 = Color3.fromRGB(255, 232, 205)
clickPosBtn.Parent = homePage
Instance.new("UICorner", clickPosBtn).CornerRadius = UDim.new(0, 5)
local placeContainer = Instance.new("Frame")
placeContainer.Size = UDim2.new(0.5, -4, 0, 24)
placeContainer.Position = UDim2.new(0.5, 4, 0, 326)
placeContainer.BackgroundTransparency = 1
placeContainer.Parent = homePage
local placeIdBox = Instance.new("TextBox")
placeIdBox.Size = UDim2.new(0.56, -4, 1, 0)
placeIdBox.Position = UDim2.new(0, 0, 0, 0)
placeIdBox.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
placeIdBox.PlaceholderText = "ID or Game Name..."
placeIdBox.Text = ""
placeIdBox.Font = Enum.Font.Code
placeIdBox.TextSize = 11
placeIdBox.TextColor3 = Color3.fromRGB(255, 232, 205)
placeIdBox.ClearTextOnFocus = false
placeIdBox.Parent = placeContainer
Instance.new("UICorner", placeIdBox).CornerRadius = UDim.new(0, 5)
local searchPlaceBtn = Instance.new("TextButton")
searchPlaceBtn.Size = UDim2.new(0.24, -4, 1, 0)
searchPlaceBtn.Position = UDim2.new(0.56, 0, 0, 0)
searchPlaceBtn.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
searchPlaceBtn.Text = "FIND"
searchPlaceBtn.Font = Enum.Font.Code
searchPlaceBtn.TextSize = 10
searchPlaceBtn.TextColor3 = Color3.fromRGB(255, 232, 205)
searchPlaceBtn.Parent = placeContainer
Instance.new("UICorner", searchPlaceBtn).CornerRadius = UDim.new(0, 5)
local placeModeBtn = Instance.new("TextButton")
placeModeBtn.Size = UDim2.new(0.2, 0, 1, 0)
placeModeBtn.Position = UDim2.new(0.8, 0, 0, 0)
placeModeBtn.BackgroundColor3 = Color3.fromRGB(22, 17, 14)
placeModeBtn.Text = ""
placeModeBtn.Parent = placeContainer
Instance.new("UICorner", placeModeBtn).CornerRadius = UDim.new(0, 5)
local placeIndicatorStroke = Instance.new("UIStroke")
placeIndicatorStroke.Color = HexToColor3(ConfigData.PortalColorHex)
placeIndicatorStroke.Thickness = 1.5
placeIndicatorStroke.Parent = placeModeBtn
local searchResultsFrame = Instance.new("Frame")
searchResultsFrame.Size = UDim2.new(1, 0, 0, 195)
searchResultsFrame.Position = UDim2.new(0, 0, 0, 126)
searchResultsFrame.BackgroundColor3 = Color3.fromRGB(20, 15, 12)
searchResultsFrame.Visible = false
searchResultsFrame.ZIndex = 30
searchResultsFrame.Parent = homePage
Instance.new("UICorner", searchResultsFrame).CornerRadius = UDim.new(0, 8)
local searchStroke = Instance.new("UIStroke", searchResultsFrame)
searchStroke.Color = HexToColor3(ConfigData.PortalColorHex)
searchStroke.Thickness = 1.5
local searchHeader = Instance.new("TextLabel")
searchHeader.Size = UDim2.new(1, -40, 0, 24)
searchHeader.Position = UDim2.new(0, 10, 0, 4)
searchHeader.BackgroundTransparency = 1
searchHeader.Text = "GLOBAL PLACE SEARCH"
searchHeader.Font = Enum.Font.Code
searchHeader.TextSize = 11
searchHeader.TextColor3 = Color3.new(1, 1, 1)
searchHeader.TextXAlignment = Enum.TextXAlignment.Left
searchHeader.ZIndex = 31
searchHeader.Parent = searchResultsFrame
local closeSearchBtn = Instance.new("TextButton")
closeSearchBtn.Size = UDim2.new(0, 24, 0, 20)
closeSearchBtn.Position = UDim2.new(1, -30, 0, 6)
closeSearchBtn.BackgroundColor3 = Color3.fromRGB(140, 35, 35)
closeSearchBtn.Text = "X"
closeSearchBtn.Font = Enum.Font.Code
closeSearchBtn.TextSize = 11
closeSearchBtn.TextColor3 = Color3.new(1, 1, 1)
closeSearchBtn.ZIndex = 31
closeSearchBtn.Parent = searchResultsFrame
Instance.new("UICorner", closeSearchBtn).CornerRadius = UDim.new(0, 4)
local searchScroll = Instance.new("ScrollingFrame")
searchScroll.Size = UDim2.new(1, -16, 1, -36)
searchScroll.Position = UDim2.new(0, 8, 0, 30)
searchScroll.BackgroundColor3 = Color3.fromRGB(28, 22, 18)
searchScroll.BorderSizePixel = 0
searchScroll.ScrollBarThickness = 4
searchScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
searchScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
searchScroll.ZIndex = 31
searchScroll.Parent = searchResultsFrame
Instance.new("UICorner", searchScroll).CornerRadius = UDim.new(0, 6)
Instance.new("UIListLayout", searchScroll).Padding = UDim.new(0, 4)
local shapeOptionButtons = {}
local function ApplyAllVisualStyles()
local theme = GetCurrentTheme()
local bgC = HexToColor3(theme.Bg)
local panelC = HexToColor3(theme.Panel)
local accentC = HexToColor3(theme.Accent)
local textC = HexToColor3(theme.Text)
local portalC = HexToColor3(ConfigData.PortalColorHex)
mainFrame.BackgroundColor3 = bgC
mainStroke.Color = accentC
topBar.BackgroundColor3 = panelC
titleLabel.TextColor3 = accentC
toggleListBtn.BackgroundColor3 = accentC
miniBtn.BackgroundColor3 = bgC
miniBtn.TextColor3 = accentC
miniStroke.Color = accentC
coordBox.BackgroundColor3 = panelC
coordBox.TextColor3 = textC
quickPosBtn.BackgroundColor3 = panelC
quickPosBtn.TextColor3 = textC
wpNameBox.BackgroundColor3 = panelC
wpNameBox.TextColor3 = textC
addWpBtn.BackgroundColor3 = panelC
addWpBtn.TextColor3 = textC
clickPosBtn.BackgroundColor3 = panelC
clickPosBtn.TextColor3 = isPickingPos and accentC or textC
clickPosBtn.Text = isPickingPos and "CLICK POS: ON" or "CLICK POS: OFF"
placeIdBox.BackgroundColor3 = panelC
placeIdBox.TextColor3 = textC
searchPlaceBtn.BackgroundColor3 = panelC
searchPlaceBtn.TextColor3 = accentC
searchResultsFrame.BackgroundColor3 = bgC
searchStroke.Color = accentC
searchHeader.TextColor3 = accentC
searchScroll.BackgroundColor3 = panelC
placeModeBtn.BackgroundColor3 = isPlaceMode and accentC or bgC
placeIndicatorStroke.Color = accentC
radiusRow.BackgroundColor3 = panelC
radiusLabel.Text = string.format("VIEWPORT RADIUS: %d STUDS", ConfigData.ViewportRadius)
radiusLabel.TextColor3 = ConfigData.ViewportPortal and textC or Color3.fromRGB(120, 100, 85)
radMinusBtn.BackgroundColor3 = bgC
radPlusBtn.BackgroundColor3 = bgC
openDoorBtn.BackgroundColor3 = portalC
screenPart.Color = portalC
emitterCore.Color = portalC
screenLight.Color = portalC
multiToggleBtn.BackgroundColor3 = panelC
multiToggleBtn.Text = ConfigData.MultiPortal and "MULTI: ON" or "MULTI: OFF"
multiToggleBtn.TextColor3 = ConfigData.MultiPortal and accentC or textC
bbToggleBtn.BackgroundColor3 = panelC
bbToggleBtn.Text = ConfigData.ShowBillboard and "INFO: ON" or "INFO: OFF"
bbToggleBtn.TextColor3 = ConfigData.ShowBillboard and accentC or textC
vpToggleBtn.BackgroundColor3 = panelC
vpToggleBtn.Text = ConfigData.ViewportPortal and "VIEWPORT: ON" or "VIEWPORT: OFF"
vpToggleBtn.TextColor3 = ConfigData.ViewportPortal and accentC or textC
portalDropBtn.BackgroundColor3 = panelC
portalDropBtn.TextColor3 = portalC
portalDropBtn.Text = "PORTAL: " .. (ConfigData.PortalShape or "TVA Door"):upper()
themeDropBtn.BackgroundColor3 = panelC
themeDropBtn.TextColor3 = accentC
portalCustomFrame.BackgroundColor3 = bgC
customStroke.Color = portalC
customHeader.TextColor3 = portalC
glowToggleBtn.BackgroundColor3 = panelC
glowToggleBtn.Text = ConfigData.PortalGlow and "NEON GLOW: ON" or "NEON GLOW: OFF"
glowToggleBtn.TextColor3 = ConfigData.PortalGlow and portalC or textC
for _, entry in ipairs(shapeOptionButtons) do
local isSel = (entry.name == ConfigData.PortalShape)
entry.btn.BackgroundColor3 = isSel and portalC or panelC
entry.btn.TextColor3 = isSel and Color3.fromRGB(18, 12, 8) or textC
end
end
radMinusBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 0.95)
ConfigData.ViewportRadius = math.max(20, ConfigData.ViewportRadius - 15)
SaveConfig()
ApplyAllVisualStyles()
end)
radPlusBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.15)
ConfigData.ViewportRadius = math.min(200, ConfigData.ViewportRadius + 15)
SaveConfig()
ApplyAllVisualStyles()
end)
for _, item in ipairs(PORTAL_COLORS) do
local opt = Instance.new("TextButton")
opt.Size = UDim2.new(1, -6, 0, 26)
opt.BackgroundColor3 = Color3.fromRGB(35, 28, 22)
opt.Text = item.Name
opt.Font = Enum.Font.Code
opt.TextSize = 11
opt.TextColor3 = HexToColor3(item.Hex)
opt.ZIndex = 27
opt.Parent = portalDropMenu
Instance.new("UICorner", opt).CornerRadius = UDim.new(0, 4)
opt.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.1)
ConfigData.PortalColorHex = item.Hex
ApplyAllVisualStyles()
SaveConfig()
end)
end
for _, shapeName in ipairs(PORTAL_SHAPES) do
local opt = Instance.new("TextButton")
opt.Size = UDim2.new(1, -6, 0, 26)
opt.BackgroundColor3 = Color3.fromRGB(35, 28, 22)
opt.Text = shapeName
opt.Font = Enum.Font.Code
opt.TextSize = 11
opt.TextColor3 = Color3.new(1, 1, 1)
opt.ZIndex = 27
opt.Parent = shapeDropMenu
Instance.new("UICorner", opt).CornerRadius = UDim.new(0, 4)
table.insert(shapeOptionButtons, { name = shapeName, btn = opt })
opt.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.15)
ConfigData.PortalShape = shapeName
ApplyAllVisualStyles()
SaveConfig()
end)
end
glowToggleBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.1)
ConfigData.PortalGlow = not ConfigData.PortalGlow
ApplyAllVisualStyles()
SaveConfig()
end)
closeCustomBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 0.9)
portalCustomFrame.Visible = false
end)
for _, th in ipairs(UI_THEMES) do
local opt = Instance.new("TextButton")
opt.Size = UDim2.new(1, -6, 0, 26)
opt.BackgroundColor3 = HexToColor3(th.Panel)
opt.Text = th.Name
opt.Font = Enum.Font.Code
opt.TextSize = 11
opt.TextColor3 = HexToColor3(th.Accent)
opt.ZIndex = 21
opt.Parent = themeDropMenu
Instance.new("UICorner", opt).CornerRadius = UDim.new(0, 4)
opt.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.1)
ConfigData.ThemeName = th.Name
themeDropMenu.Visible = false
ApplyAllVisualStyles()
SaveConfig()
end)
end
portalDropBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1)
portalCustomFrame.Visible = not portalCustomFrame.Visible
themeDropMenu.Visible = false
end)
themeDropBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1)
themeDropMenu.Visible = not themeDropMenu.Visible
portalCustomFrame.Visible = false
end)
UpdatePortalCounterUI = function()
closeAllBtn.Text = string.format("CLOSE ALL (%d)", #ActivePairs)
end
multiToggleBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.1)
ConfigData.MultiPortal = not ConfigData.MultiPortal
SaveConfig()
ApplyAllVisualStyles()
end)
bbToggleBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.1)
ConfigData.ShowBillboard = not ConfigData.ShowBillboard
SaveConfig()
ApplyAllVisualStyles()
UpdateAllBillboardsVisibility()
end)
vpToggleBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.1)
ConfigData.ViewportPortal = not ConfigData.ViewportPortal
SaveConfig()
ApplyAllVisualStyles()
end)
local listPage = Instance.new("Frame")
listPage.Size = UDim2.new(1, -24, 1, -50)
listPage.Position = UDim2.new(0, 12, 0, 46)
listPage.BackgroundTransparency = 1
listPage.Visible = false
listPage.Parent = mainFrame
local newSecInput = Instance.new("TextBox")
newSecInput.Size = UDim2.new(1, -116, 0, 30)
newSecInput.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
newSecInput.PlaceholderText = "New section name..."
newSecInput.Text = ""
newSecInput.Font = Enum.Font.Code
newSecInput.TextSize = 12
newSecInput.TextColor3 = Color3.fromRGB(255, 232, 205)
newSecInput.Parent = listPage
Instance.new("UICorner", newSecInput).CornerRadius = UDim.new(0, 6)
local addSecBtn = Instance.new("TextButton")
addSecBtn.Size = UDim2.new(0, 110, 0, 30)
addSecBtn.Position = UDim2.new(1, -110, 0, 0)
addSecBtn.BackgroundColor3 = Color3.fromRGB(80, 55, 35)
addSecBtn.Text = "ADD SECTION"
addSecBtn.Font = Enum.Font.Code
addSecBtn.TextSize = 12
addSecBtn.TextColor3 = Color3.new(1, 1, 1)
addSecBtn.Parent = listPage
Instance.new("UICorner", addSecBtn).CornerRadius = UDim.new(0, 6)
local accordionScroll = Instance.new("ScrollingFrame")
accordionScroll.Size = UDim2.new(1, 0, 1, -38)
accordionScroll.Position = UDim2.new(0, 0, 0, 38)
accordionScroll.BackgroundColor3 = Color3.fromRGB(35, 26, 20)
accordionScroll.BorderSizePixel = 0
accordionScroll.ScrollBarThickness = 4
accordionScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
accordionScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
accordionScroll.Parent = listPage
Instance.new("UICorner", accordionScroll).CornerRadius = UDim.new(0, 8)
local accLayout = Instance.new("UIListLayout")
accLayout.Padding = UDim.new(0, 6)
accLayout.Parent = accordionScroll
local accPad = Instance.new("UIPadding")
accPad.PaddingTop = UDim.new(0, 6)
accPad.PaddingBottom = UDim.new(0, 6)
accPad.PaddingLeft = UDim.new(0, 6)
accPad.PaddingRight = UDim.new(0, 6)
accPad.Parent = accordionScroll
local function ParseCoords(str)
local nums = {}
for num in str:gmatch("[-+]?%d*%.?%d+") do
table.insert(nums, tonumber(num))
end
if #nums >= 3 then
return nums[1], nums[2], nums[3]
end
return nil
end

local function SearchRobloxPlaces(queryText)
	if not queryText or queryText:match("^%s*$") == "" then return {} end
	
	local encoded = HttpService:UrlEncode(queryText)
	local sessionId = HttpService:GenerateGUID(false)
	local protocol = "https://"
	local domain = "apis." .. "roblox" .. ".com"
	local path = "/search-api/omni-search?searchQuery="
	local url = protocol .. domain .. path .. encoded .. "&sessionId=" .. sessionId .. "&pageType=all"
	local rawResponse = nil
	local reqFunc = (syn and syn.request) or (http and http.request) or http_request or request
	pcall(function()
		if reqFunc then
			local res = reqFunc({ Url = url, Method = "GET" })
			if res and res.Success then
				rawResponse = res.Body
			end
		else
			rawResponse = game:HttpGet(url)
		end
	end)
	
	if not rawResponse then return {} end
	
	local ok, data = pcall(function()
		return HttpService:JSONDecode(rawResponse)
	end)
	
	local results = {}
	if ok and type(data) == "table" and type(data.searchResults) == "table" then
		for _, group in ipairs(data.searchResults) do
			if type(group.contents) == "table" then
				for _, item in ipairs(group.contents) do
					if item.rootPlaceId and item.name then
						table.insert(results, {
							Name = item.name,
							PlaceId = item.rootPlaceId,
							Players = item.playerCount or 0
						})
					end
				end
			end
		end
	end
	
	return results
end

local RenderAccordion
RenderAccordion = function()
local theme = GetCurrentTheme()
accordionScroll.BackgroundColor3 = HexToColor3(theme.Panel)
saveTitle.Text = "WAYPOINT LABEL (SECTION: " .. ConfigData.SelectedSection .. ")"
for _, child in ipairs(accordionScroll:GetChildren()) do
if child:IsA("Frame") then child:Destroy() end
end
for secIdx, sec in ipairs(ConfigData.Sections) do
local isSelectedSec = (sec.Name == ConfigData.SelectedSection)
local secHeader = Instance.new("Frame")
secHeader.Size = UDim2.new(1, 0, 0, 32)
secHeader.BackgroundColor3 = isSelectedSec and Color3.fromRGB(68, 46, 30) or HexToColor3(theme.Row)
secHeader.Parent = accordionScroll
Instance.new("UICorner", secHeader).CornerRadius = UDim.new(0, 6)
local expandBtn = Instance.new("TextButton")
expandBtn.Size = UDim2.new(1, -135, 1, 0)
expandBtn.Position = UDim2.new(0, 8, 0, 0)
expandBtn.BackgroundTransparency = 1
expandBtn.Text = (sec.Expanded and "[-] " or "[+] ") .. sec.Name .. " (" .. #sec.Waypoints .. ")"
expandBtn.Font = Enum.Font.Code
expandBtn.TextSize = 12
expandBtn.TextColor3 = HexToColor3(theme.Text)
expandBtn.TextXAlignment = Enum.TextXAlignment.Left
expandBtn.Parent = secHeader
local renameBox = Instance.new("TextBox")
renameBox.Size = UDim2.new(1, -140, 0, 24)
renameBox.Position = UDim2.new(0, 8, 0.5, -12)
renameBox.BackgroundColor3 = HexToColor3(theme.Bg)
renameBox.Text = sec.Name
renameBox.Font = Enum.Font.Code
renameBox.TextSize = 12
renameBox.TextColor3 = HexToColor3(theme.Text)
renameBox.Visible = false
renameBox.Parent = secHeader
Instance.new("UICorner", renameBox).CornerRadius = UDim.new(0, 4)
expandBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.1)
sec.Expanded = not sec.Expanded
ConfigData.SelectedSection = sec.Name
SaveConfig()
RenderAccordion()
end)
local pinBtn = Instance.new("TextButton")
pinBtn.Size = UDim2.new(0, 36, 0, 24)
pinBtn.Position = UDim2.new(1, -122, 0.5, -12)
pinBtn.BackgroundColor3 = isSelectedSec and HexToColor3(theme.Accent) or HexToColor3(theme.Bg)
pinBtn.Text = "USE"
pinBtn.Font = Enum.Font.Code
pinBtn.TextSize = 10
pinBtn.TextColor3 = isSelectedSec and Color3.fromRGB(20, 12, 8) or HexToColor3(theme.Text)
pinBtn.Parent = secHeader
Instance.new("UICorner", pinBtn).CornerRadius = UDim.new(0, 4)
pinBtn.MouseButton1Click:Connect(function()
ConfigData.SelectedSection = sec.Name
SaveConfig()
RenderAccordion()
end)
local editBtn = Instance.new("TextButton")
editBtn.Size = UDim2.new(0, 42, 0, 24)
editBtn.Position = UDim2.new(1, -82, 0.5, -12)
editBtn.BackgroundColor3 = HexToColor3(theme.Bg)
editBtn.Text = "EDIT"
editBtn.Font = Enum.Font.Code
editBtn.TextSize = 10
editBtn.TextColor3 = HexToColor3(theme.Text)
editBtn.Parent = secHeader
Instance.new("UICorner", editBtn).CornerRadius = UDim.new(0, 4)
editBtn.MouseButton1Click:Connect(function()
expandBtn.Visible = false
renameBox.Visible = true
renameBox:CaptureFocus()
end)
renameBox.FocusLost:Connect(function()
local trimmed = renameBox.Text:match("^%s*(.-)%s*$")
if trimmed ~= "" then
if ConfigData.SelectedSection == sec.Name then
ConfigData.SelectedSection = trimmed
end
sec.Name = trimmed
SaveConfig()
end
RenderAccordion()
end)
local delSecBtn = Instance.new("TextButton")
delSecBtn.Size = UDim2.new(0, 32, 0, 24)
delSecBtn.Position = UDim2.new(1, -36, 0.5, -12)
delSecBtn.BackgroundColor3 = Color3.fromRGB(120, 30, 30)
delSecBtn.Text = "DEL"
delSecBtn.Font = Enum.Font.Code
delSecBtn.TextSize = 10
delSecBtn.TextColor3 = Color3.new(1, 1, 1)
delSecBtn.Parent = secHeader
Instance.new("UICorner", delSecBtn).CornerRadius = UDim.new(0, 4)
delSecBtn.MouseButton1Click:Connect(function()
if #ConfigData.Sections > 1 then
table.remove(ConfigData.Sections, secIdx)
GetCurrentSectionTable()
SaveConfig()
RenderAccordion()
end
end)
if sec.Expanded then
for wpIdx, wp in ipairs(sec.Waypoints) do
local row = Instance.new("Frame")
row.Size = UDim2.new(1, -14, 0, 42)
row.BackgroundColor3 = HexToColor3(theme.Row)
row.Parent = accordionScroll
Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
local bar = Instance.new("Frame")
bar.Size = UDim2.new(0, 5, 1, -8)
bar.Position = UDim2.new(0, 12, 0, 4)
bar.BackgroundColor3 = HexToColor3(wp.Color)
bar.BorderSizePixel = 0
bar.Parent = row
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 3)
local wpTitle = Instance.new("TextLabel")
wpTitle.Size = UDim2.new(1, -145, 0, 18)
wpTitle.Position = UDim2.new(0, 24, 0, 4)
wpTitle.BackgroundTransparency = 1
wpTitle.Text = wp.Name
wpTitle.Font = Enum.Font.Code
wpTitle.TextSize = 12
wpTitle.TextColor3 = HexToColor3(wp.Color)
wpTitle.TextXAlignment = Enum.TextXAlignment.Left
wpTitle.Parent = row
local wpCoords = Instance.new("TextLabel")
wpCoords.Size = UDim2.new(1, -145, 0, 15)
wpCoords.Position = UDim2.new(0, 24, 0, 22)
wpCoords.BackgroundTransparency = 1
if wp.PlaceId then
	wpCoords.Text = "PLACE ID: " .. tostring(wp.PlaceId)
else
	wpCoords.Text = string.format("X: %.1f | Y: %.1f | Z: %.1f", wp.X or 0, wp.Y or 0, wp.Z or 0)
end
wpCoords.Font = Enum.Font.Code
wpCoords.TextSize = 10
wpCoords.TextColor3 = Color3.fromRGB(170, 140, 115)
wpCoords.TextXAlignment = Enum.TextXAlignment.Left
wpCoords.Parent = row
local doorBtn = Instance.new("TextButton")
doorBtn.Size = UDim2.new(0, 68, 0, 26)
doorBtn.Position = UDim2.new(1, -108, 0.5, -13)
doorBtn.BackgroundColor3 = HexToColor3(ConfigData.PortalColorHex)
doorBtn.Text = "PORTAL"
doorBtn.Font = Enum.Font.Code
doorBtn.TextSize = 11
doorBtn.TextColor3 = Color3.fromRGB(18, 12, 8)
doorBtn.Parent = row
Instance.new("UICorner", doorBtn).CornerRadius = UDim.new(0, 5)
doorBtn.MouseButton1Click:Connect(function()
	if wp.PlaceId then
		isPlaceMode = true
		placeIdBox.Text = tostring(wp.PlaceId)
		ApplyAllVisualStyles()
		OpenPlacePortal(wp.PlaceId, wp.Name, wp.Color)
	else
		isPlaceMode = false
		coordBox.Text = string.format("%.1f, %.1f, %.1f", wp.X, wp.Y, wp.Z)
		ApplyAllVisualStyles()
		OpenTwoWayPortals(wp.X, wp.Y, wp.Z, wp.Name, wp.Color)
	end
end)
local delWpBtn = Instance.new("TextButton")
delWpBtn.Size = UDim2.new(0, 32, 0, 26)
delWpBtn.Position = UDim2.new(1, -36, 0.5, -13)
delWpBtn.BackgroundColor3 = Color3.fromRGB(120, 30, 30)
delWpBtn.Text = "DEL"
delWpBtn.Font = Enum.Font.Code
delWpBtn.TextSize = 10
delWpBtn.TextColor3 = Color3.new(1, 1, 1)
delWpBtn.Parent = row
Instance.new("UICorner", delWpBtn).CornerRadius = UDim.new(0, 5)
delWpBtn.MouseButton1Click:Connect(function()
table.remove(sec.Waypoints, wpIdx)
SaveConfig()
RenderAccordion()
end)
end
end
end
end
local isListOpen = false
toggleListBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.1)
isListOpen = not isListOpen
homePage.Visible = not isListOpen
listPage.Visible = isListOpen
toggleListBtn.Text = isListOpen and "BACK" or "LIST"
RenderAccordion()
end)
scaleDownBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 0.9)
ConfigData.UiScale = math.max(0.65, ConfigData.UiScale - 0.1)
SaveConfig()
TweenService:Create(uiScale, TweenInfo.new(0.15), { Scale = ConfigData.UiScale }):Play()
end)
scaleUpBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.2)
ConfigData.UiScale = math.min(1.35, ConfigData.UiScale + 0.1)
SaveConfig()
TweenService:Create(uiScale, TweenInfo.new(0.15), { Scale = ConfigData.UiScale }):Play()
end)
minimizeBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 0.85)
isMinimized = true
mainFrame.Visible = false
miniBtn.Visible = true
end)
miniBtn.MouseButton1Click:Connect(function()
PlaySoundEffect(playerGui, 6895079853, 0.4, 1.25)
isMinimized = false
miniBtn.Visible = false
mainFrame.Visible = true
uiScale.Scale = ConfigData.UiScale
end)
quickPosBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(playerGui, 6895079853, 0.4, 1.15)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then
		local p = hrp.Position
		coordBox.Text = string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)
	end
end)
clickPosBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(playerGui, 6895079853, 0.4, 1.15)
	isPickingPos = not isPickingPos
	ApplyAllVisualStyles()
end)
placeModeBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(playerGui, 6895079853, 0.4, 1.2)
	isPlaceMode = not isPlaceMode
	ApplyAllVisualStyles()
end)
closeSearchBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(playerGui, 6895079853, 0.4, 0.9)
	searchResultsFrame.Visible = false
end)
searchPlaceBtn.MouseButton1Click:Connect(RunPlaceSearch)
placeIdBox.FocusLost:Connect(function(enterPressed)
	if enterPressed and tonumber(placeIdBox.Text) == nil then
		RunPlaceSearch()
	end
end)
local mouse = player:GetMouse()
mouse.Button1Down:Connect(function()
	if not isPickingPos then return end
	mouse.TargetFilter = PortalsRoot
	if mouse.Target then
		local pos = mouse.Hit.Position
		local yOffset = (mouse.TargetSurface == Enum.NormalId.Top) and 3.0 or 0
		coordBox.Text = string.format("%.1f, %.1f, %.1f", pos.X, pos.Y + yOffset, pos.Z)
		PlaySoundEffect(playerGui, 6895079853, 0.5, 1.3)
		isPickingPos = false
		ApplyAllVisualStyles()
	end
end)
openDoorBtn.MouseButton1Click:Connect(function()
	local customLabel = wpNameBox.Text:match("^%s*(.-)%s*$")
	if isPlaceMode then
		local pid = tonumber(placeIdBox.Text:match("%d+"))
		if pid and pid > 0 then
			OpenPlacePortal(pid, customLabel, selectedWpColor)
		else
			PlaySoundEffect(playerGui, 6895079853, 0.4, 0.6)
			openDoorBtn.Text = "INVALID PLACE ID"
			task.delay(1.2, function()
				openDoorBtn.Text = "OPT"
			end)
		end
	else
		local x, y, z = ParseCoords(coordBox.Text)
		if x and y and z then
			OpenTwoWayPortals(x, y, z, customLabel, selectedWpColor)
		else
			PlaySoundEffect(playerGui, 6895079853, 0.4, 0.6)
			openDoorBtn.Text = "INVALID COORDINATES"
			task.delay(1.2, function()
				openDoorBtn.Text = "OPT"
			end)
		end
	end
end)
closeAllBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(playerGui, 6895079853, 0.4, 0.8)
	CloseAllPortals()
end)
addWpBtn.MouseButton1Click:Connect(function()
	local sec = GetCurrentSectionTable()
	local name = wpNameBox.Text:match("^%s*(.-)%s*$")
	if isPlaceMode then
		local pid = tonumber(placeIdBox.Text:match("%d+"))
		if pid and pid > 0 then
			PlaySoundEffect(playerGui, 6895079853, 0.5, 1.3)
			if name == "" then
				name = "Timeline #" .. (#sec.Waypoints + 1)
			end
			table.insert(sec.Waypoints, {
				Name = name,
				PlaceId = pid,
				Color = selectedWpColor
			})
			SaveConfig()
			wpNameBox.Text = ""
			addWpBtn.Text = "SAVED ID TO " .. sec.Name:upper()
			task.delay(1.3, function()
				addWpBtn.Text = "SAVE WAYPOINT"
			end)
		end
		return
	end
	local x, y, z = ParseCoords(coordBox.Text)
	if not x then
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			x, y, z = hrp.Position.X, hrp.Position.Y, hrp.Position.Z
		end
	end
	if x and y and z then
		PlaySoundEffect(playerGui, 6895079853, 0.5, 1.3)
		if name == "" then
			name = "Location #" .. (#sec.Waypoints + 1)
		end
		table.insert(sec.Waypoints, {
			Name = name,
			X = x,
			Y = y,
			Z = z,
			Color = selectedWpColor
		})
		SaveConfig()
		wpNameBox.Text = ""
		addWpBtn.Text = "SAVED TO " .. sec.Name:upper()
		task.delay(1.3, function()
			addWpBtn.Text = "SAVE WAYPOINT"
		end)
	end
end)
addSecBtn.MouseButton1Click:Connect(function()
local name = newSecInput.Text:match("^%s*(.-)%s*$")
if name ~= "" then
PlaySoundEffect(playerGui, 6895079853, 0.5, 1.2)
table.insert(ConfigData.Sections, {
Name = name,
Expanded = true,
Waypoints = {}
})
ConfigData.SelectedSection = name
newSecInput.Text = ""
SaveConfig()
RenderAccordion()
end
end)
local currentTween
tool.Equipped:Connect(function()
PlaySoundEffect(handle, 6895079853, 0.5, 1.15)
if currentTween then currentTween:Cancel() end
	if isMinimized then
		miniBtn.Visible = true
		mainFrame.Visible = false
	else
		miniBtn.Visible = false
		mainFrame.Visible = true
		uiScale.Scale = ConfigData.UiScale * 0.85
		currentTween = TweenService:Create(
			uiScale,
			TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = ConfigData.UiScale }
		)
		currentTween:Play()
	end

end)
tool.Unequipped:Connect(function()
if currentTween then currentTween:Cancel() end
miniBtn.Visible = false
currentTween = TweenService:Create(
uiScale,
TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
{ Scale = 0 }
)
currentTween:Play()
currentTween.Completed:Connect(function(state)
if state == Enum.PlaybackState.Completed and uiScale.Scale == 0 then
mainFrame.Visible = false
end
end)
end)
ApplyAllVisualStyles()
RenderAccordion()
UpdatePortalCounterUI()
local function GiveTemPad()
	local bp = player:WaitForChild("Backpack", 10)
	local char = player.Character
	if bp and not bp:FindFirstChild("TVA TemPad") and not (char and char:FindFirstChild("TVA TemPad")) then
		tool.Parent = bp
	end
end

if player.Character then
	task.spawn(GiveTemPad)
end

player.CharacterAdded:Connect(function()
	task.wait(0.5)
	GiveTemPad()
end)

