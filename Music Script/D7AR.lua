local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local ImageThemes = {
	{
		url = "https://files.catbox.moe/aikyoo.jpeg",
		file = "d7ar_bg_1.jpeg",
		baseColor = Color3.fromRGB(255, 255, 255),
		movingColor = Color3.fromRGB(0, 0, 0),
		glossColor = Color3.fromRGB(255, 255, 255)
	},
	{
		url = "https://files.catbox.moe/grdi78.jpeg",
		file = "d7ar_bg_2.jpeg",
		baseColor = Color3.fromRGB(255, 255, 255),
		movingColor = Color3.fromRGB(115, 235, 255),
		glossColor = Color3.fromRGB(170, 248, 255)
	},
	{
		url = "https://files.catbox.moe/wts984.jpeg",
		file = "d7ar_bg_3.jpeg",
		baseColor = Color3.fromRGB(255, 255, 255),
		movingColor = Color3.fromRGB(125, 255, 165),
		glossColor = Color3.fromRGB(185, 255, 205)
	},
	{
		url = "https://files.catbox.moe/yfa3dk.jpeg",
		file = "d7ar_bg_4.jpeg",
		baseColor = Color3.fromRGB(0, 0, 0),
		movingColor = Color3.fromRGB(255, 255, 255),
		glossColor = Color3.fromRGB(55, 55, 55)
	}
}

local function DownloadAndCache(url, fileName)
	local customAssetFunc = getcustomasset or getsynasset
	local writeFunc = writefile or (syn and syn.write_file)
	local readFunc = readfile or (syn and syn.read_file)
	local existsFunc = isfile or (syn and syn.check_file)

	if customAssetFunc and writeFunc then
		if existsFunc and readFunc then
			local hasExisting = false
			pcall(function()
				hasExisting = existsFunc(fileName)
			end)
			if hasExisting then
				local ok, assetId = pcall(customAssetFunc, fileName)
				if ok and assetId then
					return tostring(assetId)
				end
			end
		end

		local ok, rawData = pcall(function()
			if syn and syn.request then
				local res = syn.request({ Url = url, Method = "GET" })
				return res and res.Body
			elseif request then
				local res = request({ Url = url, Method = "GET" })
				return res and res.Body
			elseif http_request then
				local res = http_request({ Url = url, Method = "GET" })
				return res and res.Body
			else
				return game:HttpGet(url)
			end
		end)

		if ok and type(rawData) == "string" and #rawData > 0 then
			local savedOk = pcall(function()
				writeFunc(fileName, rawData)
			end)
			if savedOk then
				local assetOk, assetId = pcall(customAssetFunc, fileName)
				if assetOk and assetId then
					return tostring(assetId)
				end
			end
		end
	end

	return url
end

local ResolvedAssets = {}
local PreloadList = {}

for i, item in ipairs(ImageThemes) do
	local resolved = DownloadAndCache(item.url, item.file)
	ResolvedAssets[i] = resolved
	table.insert(PreloadList, resolved)
end

local DiscAsset = DownloadAndCache("https://files.catbox.moe/efir3v.png", "d7ar_disc_spin.png")
table.insert(PreloadList, DiscAsset)

local SfxAsset = DownloadAndCache("https://files.catbox.moe/zzvrgx.mp3", "d7ar_ui_sfx.mp3")

local DiscordBannerAsset = DownloadAndCache("https://files.catbox.moe/o8yx08.png", "d7ar_discord_banner.png")
table.insert(PreloadList, DiscordBannerAsset)

local MusicTracks = {
	{
		name = "RA7H",
		title = "RA7H",
		bgUrl = "https://files.catbox.moe/zh2jts.jpeg",
		bgFile = "d7ar_card_ra7h.jpeg",
		audioUrl = "https://files.catbox.moe/rv0cbp.mp3",
		audioFile = "d7ar_audio_ra7h.mp3"
	},
	{
		name = "AROUND",
		title = "AROUND",
		bgUrl = "https://files.catbox.moe/o6adsj.jpeg",
		bgFile = "d7ar_card_around.jpeg",
		audioUrl = "https://files.catbox.moe/lab775.mp3",
		audioFile = "d7ar_audio_around.mp3"
	},
	{
		name = "YallaYaQalbi",
		title = "يلا يا قلبي!",
		bgUrl = "https://files.catbox.moe/4tlfji.jpeg",
		bgFile = "d7ar_card_yalla.jpeg",
		audioUrl = "https://files.catbox.moe/24m6pq.mp3",
		audioFile = "d7ar_audio_yalla.mp3",
		loopStart = 0,
		loopEnd = 37
	},
    {

		name = "3mry",
		title = "تطلب مني عمري",
		bgUrl = "https://files.catbox.moe/97kut3.png",
		bgFile = "d7ar_card_3mry.jpeg",
		audioUrl = "https://files.catbox.moe/yjqsx1.mp3",
		audioFile = "d7ar_audio_3mry.mp3",
		loopStart = 0,
		loopEnd = 31
	},
	{
		name = "JeddahMorning",
		title = "يا جدة صباح الخير!",
		bgUrl = "https://files.catbox.moe/gwq5vp.jpeg",
		bgFile = "d7ar_card_jeddah.jpeg",
		audioUrl = "https://files.catbox.moe/mwkek1.mp3",
		audioFile = "d7ar_audio_jeddah.mp3"
	}
}

for _, track in ipairs(MusicTracks) do
	track.resolvedBg = DownloadAndCache(track.bgUrl, track.bgFile)
	track.resolvedAudio = DownloadAndCache(track.audioUrl, track.audioFile)
	table.insert(PreloadList, track.resolvedBg)
end

pcall(function()
	ContentProvider:PreloadAsync(PreloadList)
end)

local ChosenIndex = math.random(1, #ImageThemes)
local ChosenTheme = ImageThemes[ChosenIndex]
local ChosenImage = ResolvedAssets[ChosenIndex]

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "D7AR_RandomUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

pcall(function()
	ScreenGui.Parent = CoreGui
end)
if not ScreenGui.Parent then
	ScreenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local ClickSound = Instance.new("Sound")
ClickSound.Name = "D7AR_ClickSound"
ClickSound.SoundId = SfxAsset
ClickSound.Volume = 0.85
ClickSound.PlaybackSpeed = 1
ClickSound.Parent = SoundService

local HoverSound = Instance.new("Sound")
HoverSound.Name = "D7AR_HoverSound"
HoverSound.SoundId = SfxAsset
HoverSound.Volume = 0.4
HoverSound.PlaybackSpeed = 1.15
HoverSound.Parent = SoundService

local function PlayClickSound()
	pcall(function()
		ClickSound.TimePosition = 0
		ClickSound:Play()
	end)
end

local function PlayHoverSound()
	pcall(function()
		HoverSound.TimePosition = 0
		HoverSound:Play()
	end)
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 440, 0, 290)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local BlackStroke = Instance.new("UIStroke")
BlackStroke.Name = "BlackBaseStroke"
BlackStroke.Thickness = 4
BlackStroke.Color = Color3.fromRGB(0, 0, 0)
BlackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BlackStroke.Parent = MainFrame

local GlowFrame = Instance.new("Frame")
GlowFrame.Name = "GlowBorder"
GlowFrame.Size = UDim2.new(0, 446, 0, 296)
GlowFrame.Position = MainFrame.Position
GlowFrame.AnchorPoint = Vector2.new(0.5, 0.5)
GlowFrame.BackgroundTransparency = 1
GlowFrame.BorderSizePixel = 0
GlowFrame.ZIndex = 0
GlowFrame.Parent = ScreenGui

local GlowCorner = Instance.new("UICorner")
GlowCorner.CornerRadius = UDim.new(0, 16)
GlowCorner.Parent = GlowFrame

local RotatingStroke = Instance.new("UIStroke")
RotatingStroke.Name = "RotatingStroke"
RotatingStroke.Thickness = 3.5
RotatingStroke.Color = Color3.fromRGB(255, 255, 255)
RotatingStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
RotatingStroke.Parent = GlowFrame

local function BuildGradientColorSequence()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, ChosenTheme.baseColor),
		ColorSequenceKeypoint.new(0.22, ChosenTheme.glossColor),
		ColorSequenceKeypoint.new(0.45, ChosenTheme.movingColor),
		ColorSequenceKeypoint.new(0.68, ChosenTheme.glossColor),
		ColorSequenceKeypoint.new(1, ChosenTheme.baseColor)
	})
end

local function BuildGradientTransparencySequence()
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.22, 0),
		NumberSequenceKeypoint.new(0.45, 0.05),
		NumberSequenceKeypoint.new(0.68, 0),
		NumberSequenceKeypoint.new(1, 0)
	})
end

local StrokeGradient = Instance.new("UIGradient")
StrokeGradient.Color = BuildGradientColorSequence()
StrokeGradient.Transparency = BuildGradientTransparencySequence()
StrokeGradient.Parent = RotatingStroke

local BackgroundImage = Instance.new("ImageLabel")
BackgroundImage.Name = "BackgroundImage"
BackgroundImage.Size = UDim2.new(1, 0, 1, 0)
BackgroundImage.Position = UDim2.new(0, 0, 0, 0)
BackgroundImage.BackgroundTransparency = 1
BackgroundImage.Image = ChosenImage
BackgroundImage.ScaleType = Enum.ScaleType.Crop
BackgroundImage.ZIndex = 1
BackgroundImage.Parent = MainFrame

local BgCorner = Instance.new("UICorner")
BgCorner.CornerRadius = UDim.new(0, 14)
BgCorner.Parent = BackgroundImage

local Overlay = Instance.new("Frame")
Overlay.Size = UDim2.new(1, 0, 1, 0)
Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Overlay.BackgroundTransparency = 0.25
Overlay.BorderSizePixel = 0
Overlay.ZIndex = 2
Overlay.Parent = MainFrame

local OverlayCorner = Instance.new("UICorner")
OverlayCorner.CornerRadius = UDim.new(0, 14)
OverlayCorner.Parent = Overlay

local SyncedGradients = { StrokeGradient }

local function StyleBoxLikeMain(btn, cornerRadius, blackThick, glowThick, hasBgImage)
	btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	btn.BackgroundTransparency = hasBgImage and 0.15 or 0.88
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, cornerRadius or 14)
	corner.Parent = btn

	local bStroke = Instance.new("UIStroke")
	bStroke.Name = "BoxBlackStroke"
	bStroke.Thickness = blackThick or 2.2
	bStroke.Color = Color3.fromRGB(0, 0, 0)
	bStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bStroke.Parent = btn

	local gStroke = Instance.new("UIStroke")
	gStroke.Name = "BoxGlowStroke"
	gStroke.Thickness = glowThick or 1.6
	gStroke.Color = Color3.fromRGB(255, 255, 255)
	gStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	gStroke.Parent = btn

	local grad = Instance.new("UIGradient")
	grad.Color = BuildGradientColorSequence()
	grad.Transparency = BuildGradientTransparencySequence()
	grad.Parent = gStroke
	table.insert(SyncedGradients, grad)

	btn.MouseEnter:Connect(function()
		PlayHoverSound()
		if not hasBgImage then
			btn.BackgroundTransparency = 0.8
		end
	end)

	btn.MouseLeave:Connect(function()
		if not hasBgImage then
			btn.BackgroundTransparency = 0.88
		end
	end)

	btn.MouseButton1Down:Connect(function()
		PlayClickSound()
		if not hasBgImage then
			btn.BackgroundTransparency = 0.72
		end
	end)

	btn.MouseButton1Up:Connect(function()
		if not hasBgImage then
			btn.BackgroundTransparency = 0.82
		end
	end)
end

local function CreateSolidWhiteLabel(parent, text, textSize, scaled)
	local lbl = Instance.new("TextLabel")
	lbl.Name = "TitleLabel"
	lbl.Size = UDim2.new(1, -12, 1, -6)
	lbl.Position = UDim2.new(0.5, 0, 0.5, 0)
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextTransparency = 0
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = scaled or false
	lbl.TextSize = textSize or 18
	lbl.TextWrapped = true
	lbl.RichText = false
	lbl.ZIndex = parent.ZIndex + 2
	lbl.Parent = parent

	local tStroke = Instance.new("UIStroke")
	tStroke.Name = "TextSyncedStroke"
	tStroke.Thickness = 1.5
	tStroke.Color = Color3.fromRGB(255, 255, 255)
	tStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	tStroke.Parent = lbl

	local tGrad = Instance.new("UIGradient")
	tGrad.Color = BuildGradientColorSequence()
	tGrad.Transparency = BuildGradientTransparencySequence()
	tGrad.Parent = tStroke
	table.insert(SyncedGradients, tGrad)

	return lbl
end

local HomePage = Instance.new("Frame")
HomePage.Name = "HomePage"
HomePage.Size = UDim2.new(1, -36, 1, -36)
HomePage.Position = UDim2.new(0.5, 0, 0.5, 0)
HomePage.AnchorPoint = Vector2.new(0.5, 0.5)
HomePage.BackgroundTransparency = 1
HomePage.Visible = true
HomePage.ZIndex = 4
HomePage.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.FillDirection = Enum.FillDirection.Vertical
ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
ListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ListLayout.Padding = UDim.new(0, 18)
ListLayout.Parent = HomePage

local function CreateStretchedCard(nameText, displayText)
	local CardButton = Instance.new("TextButton")
	CardButton.Name = nameText
	CardButton.Size = UDim2.new(0.94, 0, 0, 90)
	CardButton.Text = ""
	CardButton.ZIndex = 5
	CardButton.Parent = HomePage

	StyleBoxLikeMain(CardButton, 14, 2.2, 1.6, false)
	CreateSolidWhiteLabel(CardButton, displayText, 24, true)
	return CardButton
end

local MusicBox = CreateStretchedCard("MusicBox", "MUSIC")
local DiscordRightsBox = CreateStretchedCard("DiscordRightsBox", "Discord\nRights")

local MusicPage = Instance.new("Frame")
MusicPage.Name = "MusicPage"
MusicPage.Size = UDim2.new(1, 0, 1, 0)
MusicPage.Position = UDim2.new(0, 0, 0, 0)
MusicPage.BackgroundTransparency = 1
MusicPage.Visible = false
MusicPage.ZIndex = 4
MusicPage.Parent = MainFrame

local BackButton = Instance.new("TextButton")
BackButton.Name = "BackButton"
BackButton.Size = UDim2.new(0, 56, 0, 34)
BackButton.Position = UDim2.new(0, 14, 0, 14)
BackButton.Text = ""
BackButton.ZIndex = 8
BackButton.Parent = MusicPage

StyleBoxLikeMain(BackButton, 10, 1.8, 1.3, false)
local BackLabel = CreateSolidWhiteLabel(BackButton, "—>", 13, false)
BackLabel.Size = UDim2.new(1, -4, 1, -4)

local TracksGrid = Instance.new("ScrollingFrame")
TracksGrid.Name = "TracksGrid"
TracksGrid.Size = UDim2.new(1, -28, 1, -68)
TracksGrid.Position = UDim2.new(0.5, 0, 1, -14)
TracksGrid.AnchorPoint = Vector2.new(0.5, 1)
TracksGrid.BackgroundTransparency = 1
TracksGrid.BorderSizePixel = 0
TracksGrid.ScrollBarThickness = 0
TracksGrid.ScrollBarImageTransparency = 1
TracksGrid.AutomaticCanvasSize = Enum.AutomaticSize.Y
TracksGrid.CanvasSize = UDim2.new(0, 0, 0, 0)
TracksGrid.ZIndex = 5
TracksGrid.Parent = MusicPage

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.48, 0, 0, 102)
GridLayout.CellPadding = UDim2.new(0.04, 0, 0, 12)
GridLayout.FillDirection = Enum.FillDirection.Horizontal
GridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
GridLayout.VerticalAlignment = Enum.VerticalAlignment.Top
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = TracksGrid

local TrackStates = {}

local function StopAllTracksExcept(activeName)
	for name, state in pairs(TrackStates) do
		if name ~= activeName and state.active then
			state.active = false
			state.discHolder.Visible = false
			state.label.Visible = true
			pcall(function()
				state.sound:Stop()
			end)
		end
	end
end

for i, track in ipairs(MusicTracks) do
	local CardBtn = Instance.new("TextButton")
	CardBtn.Name = track.name .. "Button"
	CardBtn.LayoutOrder = i
	CardBtn.Text = ""
	CardBtn.ClipsDescendants = true
	CardBtn.ZIndex = 6
	CardBtn.Parent = TracksGrid

	StyleBoxLikeMain(CardBtn, 14, 2.2, 1.6, true)

	local CardBg = Instance.new("ImageLabel")
	CardBg.Name = "CardBackground"
	CardBg.Size = UDim2.new(1, 0, 1, 0)
	CardBg.Position = UDim2.new(0, 0, 0, 0)
	CardBg.BackgroundTransparency = 1
	CardBg.Image = track.resolvedBg
	CardBg.ScaleType = Enum.ScaleType.Crop
	CardBg.ZIndex = 6
	CardBg.Parent = CardBtn

	local CardBgCorner = Instance.new("UICorner")
	CardBgCorner.CornerRadius = UDim.new(0, 14)
	CardBgCorner.Parent = CardBg

	local CardDarken = Instance.new("Frame")
	CardDarken.Size = UDim2.new(1, 0, 1, 0)
	CardDarken.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	CardDarken.BackgroundTransparency = 0.42
	CardDarken.BorderSizePixel = 0
	CardDarken.ZIndex = 7
	CardDarken.Parent = CardBtn

	local CardDarkenCorner = Instance.new("UICorner")
	CardDarkenCorner.CornerRadius = UDim.new(0, 14)
	CardDarkenCorner.Parent = CardDarken

	local TitleLabel = CreateSolidWhiteLabel(CardBtn, track.title, 17, true)
	TitleLabel.Size = UDim2.new(1, -14, 1, -10)
	TitleLabel.ZIndex = 8

	local DiscHolder = Instance.new("Frame")
	DiscHolder.Name = "DiscHolder"
	DiscHolder.Size = UDim2.new(1, 0, 1, 0)
	DiscHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
	DiscHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	DiscHolder.BackgroundTransparency = 1
	DiscHolder.Visible = false
	DiscHolder.ClipsDescendants = true
	DiscHolder.ZIndex = 9
	DiscHolder.Parent = CardBtn

	local DiscImage = Instance.new("ImageLabel")
	DiscImage.Name = "DiscImage"
	DiscImage.Size = UDim2.new(0.56, 0, 0.56, 0)
	DiscImage.Position = UDim2.new(0.5, 0, 0.5, 0)
	DiscImage.AnchorPoint = Vector2.new(0.5, 0.5)
	DiscImage.BackgroundTransparency = 1
	DiscImage.Image = DiscAsset
	DiscImage.ImageTransparency = 0.35
	DiscImage.ScaleType = Enum.ScaleType.Fit
	DiscImage.ZIndex = 10
	DiscImage.Parent = DiscHolder

	local TrackSound = Instance.new("Sound")
	TrackSound.Name = "TVX_" .. track.name .. "_Sound"
	TrackSound.SoundId = track.resolvedAudio
	TrackSound.Looped = true
	TrackSound.Volume = 0.85
	TrackSound.Parent = SoundService

	local state = {
		active = false,
		discImage = DiscImage,
		discHolder = DiscHolder,
		label = TitleLabel,
		sound = TrackSound,
		angle = 0
	}
	TrackStates[track.name] = state

	CardBtn.MouseButton1Click:Connect(function()
		state.active = not state.active
		if state.active then
			StopAllTracksExcept(track.name)
			state.label.Visible = false
			state.discHolder.Visible = true
			pcall(function()
				state.sound.TimePosition = 0
				state.sound:Play()
			end)
		else
			state.discHolder.Visible = false
			state.label.Visible = true
			pcall(function()
				state.sound:Stop()
			end)
		end
	end)
end

local DiscordRightsPage = Instance.new("Frame")
DiscordRightsPage.Name = "DiscordRightsPage"
DiscordRightsPage.Size = UDim2.new(1, 0, 1, 0)
DiscordRightsPage.Position = UDim2.new(0, 0, 0, 0)
DiscordRightsPage.BackgroundTransparency = 1
DiscordRightsPage.Visible = false
DiscordRightsPage.ZIndex = 4
DiscordRightsPage.Parent = MainFrame

local RightsBackButton = Instance.new("TextButton")
RightsBackButton.Name = "RightsBackButton"
RightsBackButton.Size = UDim2.new(0, 56, 0, 34)
RightsBackButton.Position = UDim2.new(0, 14, 0, 14)
RightsBackButton.Text = ""
RightsBackButton.ZIndex = 8
RightsBackButton.Parent = DiscordRightsPage

StyleBoxLikeMain(RightsBackButton, 10, 1.8, 1.3, false)
local RightsBackLabel = CreateSolidWhiteLabel(RightsBackButton, "—>", 13, false)
RightsBackLabel.Size = UDim2.new(1, -4, 1, -4)

local scrollingFrame = Instance.new("ScrollingFrame")
scrollingFrame.Name = "RightsScrollingFrame"
scrollingFrame.Size = UDim2.new(1, -28, 1, -58)
scrollingFrame.Position = UDim2.new(0.5, 0, 1, -10)
scrollingFrame.AnchorPoint = Vector2.new(0.5, 1)
scrollingFrame.BackgroundTransparency = 1
scrollingFrame.BorderSizePixel = 0
scrollingFrame.ScrollBarThickness = 3
scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 390)
scrollingFrame.ZIndex = 5
scrollingFrame.Parent = DiscordRightsPage

local cinematicPlaying = false

local function TriggerDiscordCinematic()
	if cinematicPlaying then
		return
	end
	cinematicPlaying = true

	pcall(function()
		setclipboard("https://discord.gg/FD7eDrD6k")
	end)

	task.spawn(function()
		local Player = Players.LocalPlayer
		local PlayerGui = Player:WaitForChild("PlayerGui")

		local ASSET_ID = "rbxassetid://0"
		local URL_FALLBACK = "https://files.catbox.moe/u2hvl6.png"

		local SOUND_ASSET_ID = "rbxassetid://0"
		local SOUND_URL_FALLBACK = "https://files.catbox.moe/s59qtz.mp3"

		local function ResolveAsset(assetId, url, fileName)
			if assetId and assetId ~= "rbxassetid://0" and assetId ~= "" then
				return assetId
			end
			if typeof(game.HttpGet) == "function" and typeof(writefile) == "function" and typeof(getcustomasset) == "function" then
				local ok, data = pcall(function()
					return game:HttpGet(url)
				end)
				if ok and data and #data > 0 then
					local wrote = pcall(writefile, fileName, data)
					if wrote then
						local loadedOk, customAsset = pcall(getcustomasset, fileName)
						if loadedOk and customAsset then
							return customAsset
						end
					end
				end
			end
			return assetId
		end

		local ResolvedImage = ResolveAsset(ASSET_ID, URL_FALLBACK, "tvx_cinematic_img.png")
		local ResolvedSound = ResolveAsset(SOUND_ASSET_ID, SOUND_URL_FALLBACK, "tvx_cinematic_sound.mp3")

		local CinematicSound = Instance.new("Sound")
		CinematicSound.Name = "CinematicSound"
		CinematicSound.SoundId = ResolvedSound or ""
		CinematicSound.Volume = 0.85
		CinematicSound.Parent = SoundService

		if CinematicSound.SoundId ~= "" and CinematicSound.SoundId ~= "rbxassetid://0" then
			pcall(function()
				ContentProvider:PreloadAsync({ CinematicSound })
			end)
		end

		local Blur = Instance.new("BlurEffect")
		Blur.Name = "CinematicBlur"
		Blur.Size = 0
		Blur.Parent = Lighting

		local Gui = Instance.new("ScreenGui")
		Gui.Name = "CinematicImage"
		Gui.IgnoreGuiInset = true
		Gui.ResetOnSpawn = false
		Gui.DisplayOrder = 9999
		Gui.Parent = PlayerGui

		local Background = Instance.new("Frame")
		Background.Size = UDim2.fromScale(1, 1)
		Background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		Background.BackgroundTransparency = 1
		Background.BorderSizePixel = 0
		Background.Parent = Gui

		local Image = Instance.new("ImageLabel")
		Image.AnchorPoint = Vector2.new(0.5, 0.5)
		Image.Position = UDim2.fromScale(0.5, 0.5)
		Image.Size = UDim2.fromScale(0.15, 0.15)
		Image.BackgroundTransparency = 1
		Image.Image = ResolvedImage
		Image.ImageTransparency = 1
		Image.ScaleType = Enum.ScaleType.Fit
		Image.ClipsDescendants = true
		Image.ZIndex = 5
		Image.Parent = Background

		local Corner = Instance.new("UICorner")
		Corner.CornerRadius = UDim.new(0, 14)
		Corner.Parent = Image

		local Stroke = Instance.new("UIStroke")
		Stroke.Thickness = 2
		Stroke.Color = Color3.fromRGB(255, 255, 255)
		Stroke.Transparency = 0.5
		Stroke.Parent = Image

		local ShineHolder = Instance.new("Frame")
		ShineHolder.Name = "ShineHolder"
		ShineHolder.Size = UDim2.fromScale(1, 1)
		ShineHolder.BackgroundTransparency = 1
		ShineHolder.ClipsDescendants = true
		ShineHolder.ZIndex = 6
		ShineHolder.Parent = Image

		local ShineCorner = Instance.new("UICorner")
		ShineCorner.CornerRadius = UDim.new(0, 14)
		ShineCorner.Parent = ShineHolder

		local ShineBar = Instance.new("Frame")
		ShineBar.Name = "ShineBar"
		ShineBar.AnchorPoint = Vector2.new(0.5, 0.5)
		ShineBar.Position = UDim2.fromScale(-0.45, 0.5)
		ShineBar.Size = UDim2.fromScale(0.32, 2.2)
		ShineBar.Rotation = 22
		ShineBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ShineBar.BackgroundTransparency = 0.35
		ShineBar.BorderSizePixel = 0
		ShineBar.Parent = ShineHolder

		local ShineGradient = Instance.new("UIGradient")
		ShineGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.35, 0.45),
			NumberSequenceKeypoint.new(0.5, 0.08),
			NumberSequenceKeypoint.new(0.65, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		ShineGradient.Parent = ShineBar

		local function Tween(Object, Time, Properties, Style)
			local T = TweenService:Create(
				Object,
				TweenInfo.new(Time, Style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				Properties
			)
			T:Play()
			return T
		end

		local running = true
		local shineLoop = task.spawn(function()
			task.wait(0.85)
			while running and ShineBar.Parent do
				ShineBar.Position = UDim2.fromScale(-0.45, 0.5)
				local sweep = TweenService:Create(
					ShineBar,
					TweenInfo.new(1.15, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut),
					{ Position = UDim2.fromScale(1.45, 0.5) }
				)
				sweep:Play()
				sweep.Completed:Wait()
				if not running then break end
				task.wait(1.1)
			end
		end)

		if CinematicSound.SoundId ~= "" and CinematicSound.SoundId ~= "rbxassetid://0" then
			pcall(function()
				CinematicSound:Play()
			end)
		end

		Tween(Blur, 0.8, { Size = 24 })
		Tween(Background, 0.8, { BackgroundTransparency = 0.25 })

		Tween(Image, 1.1, {
			Size = UDim2.fromScale(0.42, 0.42),
			ImageTransparency = 0
		}, Enum.EasingStyle.Back)

		Tween(Stroke, 1, {
			Transparency = 0
		})

		task.wait(5)

		running = false
		if shineLoop then
			pcall(task.cancel, shineLoop)
		end

		Tween(ShineBar, 0.25, { BackgroundTransparency = 1 })
		Tween(Image, 0.7, {
			Size = UDim2.fromScale(0.15, 0.15),
			ImageTransparency = 1
		})

		Tween(Blur, 0.8, { Size = 0 })
		Tween(Background, 0.8, { BackgroundTransparency = 1 })
		Tween(Stroke, 0.5, { Transparency = 1 })
		Tween(CinematicSound, 0.7, { Volume = 0 })

		task.wait(1)

		pcall(function()
			CinematicSound:Stop()
			CinematicSound:Destroy()
		end)
		Gui:Destroy()
		Blur:Destroy()
		cinematicPlaying = false
	end)
end

local DiscordBannerHolder = Instance.new("Frame")
DiscordBannerHolder.Name = "DiscordBannerHolder"
DiscordBannerHolder.Parent = scrollingFrame
DiscordBannerHolder.Size = UDim2.new(1, -10, 0, 152)
DiscordBannerHolder.Position = UDim2.new(0, 5, 0, 6)
DiscordBannerHolder.BackgroundTransparency = 1
DiscordBannerHolder.ZIndex = 6

local DiscordBannerButton = Instance.new("ImageButton")
DiscordBannerButton.Name = "DiscordBannerButton"
DiscordBannerButton.Parent = DiscordBannerHolder
DiscordBannerButton.Size = UDim2.new(1, 0, 1, 0)
DiscordBannerButton.Position = UDim2.new(0.5, 0, 0.5, 0)
DiscordBannerButton.AnchorPoint = Vector2.new(0.5, 0.5)
DiscordBannerButton.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
DiscordBannerButton.BackgroundTransparency = 0.2
DiscordBannerButton.BorderSizePixel = 0
DiscordBannerButton.Image = DiscordBannerAsset
DiscordBannerButton.ImageColor3 = Color3.fromRGB(255, 255, 255)
DiscordBannerButton.ScaleType = Enum.ScaleType.Fit
DiscordBannerButton.ClipsDescendants = true
DiscordBannerButton.AutoButtonColor = false
DiscordBannerButton.ZIndex = 7

local BannerBgMatch = Instance.new("ImageLabel")
BannerBgMatch.Name = "BannerBgMatch"
BannerBgMatch.Parent = DiscordBannerButton
BannerBgMatch.Size = UDim2.new(1, 0, 1, 0)
BannerBgMatch.Position = UDim2.new(0, 0, 0, 0)
BannerBgMatch.BackgroundTransparency = 1
BannerBgMatch.Image = ChosenImage
BannerBgMatch.ImageTransparency = 0.35
BannerBgMatch.ScaleType = Enum.ScaleType.Crop
BannerBgMatch.ZIndex = 6

local BannerBgCorner = Instance.new("UICorner")
BannerBgCorner.CornerRadius = UDim.new(0, 14)
BannerBgCorner.Parent = BannerBgMatch

local BannerThemeTint = Instance.new("Frame")
BannerThemeTint.Name = "BannerThemeTint"
BannerThemeTint.Parent = DiscordBannerButton
BannerThemeTint.Size = UDim2.new(1, 0, 1, 0)
BannerThemeTint.BackgroundColor3 = ChosenTheme.movingColor
BannerThemeTint.BackgroundTransparency = 0.65
BannerThemeTint.BorderSizePixel = 0
BannerThemeTint.ZIndex = 6

local BannerTintCorner = Instance.new("UICorner")
BannerTintCorner.CornerRadius = UDim.new(0, 14)
BannerTintCorner.Parent = BannerThemeTint

local BannerCorner = Instance.new("UICorner")
BannerCorner.CornerRadius = UDim.new(0, 14)
BannerCorner.Parent = DiscordBannerButton

local BannerBlackStroke = Instance.new("UIStroke")
BannerBlackStroke.Name = "BannerBlackStroke"
BannerBlackStroke.Thickness = 2.4
BannerBlackStroke.Color = Color3.fromRGB(0, 0, 0)
BannerBlackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BannerBlackStroke.Parent = DiscordBannerButton

local BannerGlowStroke = Instance.new("UIStroke")
BannerGlowStroke.Name = "BannerGlowStroke"
BannerGlowStroke.Thickness = 1.6
BannerGlowStroke.Color = Color3.fromRGB(255, 255, 255)
BannerGlowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
BannerGlowStroke.Parent = DiscordBannerButton

local BannerGrad = Instance.new("UIGradient")
BannerGrad.Color = BuildGradientColorSequence()
BannerGrad.Transparency = BuildGradientTransparencySequence()
BannerGrad.Parent = BannerGlowStroke
table.insert(SyncedGradients, BannerGrad)

local BannerScale = Instance.new("UIScale")
BannerScale.Scale = 1
BannerScale.Parent = DiscordBannerButton

local pressBoost = 0

DiscordBannerButton.MouseEnter:Connect(function()
	PlayHoverSound()
	pressBoost = 0.02
end)

DiscordBannerButton.MouseLeave:Connect(function()
	pressBoost = 0
end)

DiscordBannerButton.MouseButton1Down:Connect(function()
	PlayClickSound()
	pressBoost = -0.06
end)

DiscordBannerButton.MouseButton1Up:Connect(function()
	pressBoost = 0.03
end)

DiscordBannerButton.MouseButton1Click:Connect(function()
	TriggerDiscordCinematic()
end)

local frame = Instance.new("Frame")
frame.Name = "Announce_Label_Frame"
frame.Parent = scrollingFrame
frame.Size = UDim2.new(1, -10, 0, 165)
frame.Position = UDim2.new(0, 5, 0, 174)
frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
frame.BackgroundTransparency = 0.88
frame.BorderSizePixel = 0
frame.ZIndex = 6

getgenv().Corner1 = Instance.new("UICorner")
getgenv().Corner1.CornerRadius = UDim.new(0, 14)
getgenv().Corner1.Parent = frame

local FrameBlackStroke = Instance.new("UIStroke")
FrameBlackStroke.Name = "FrameBlackStroke"
FrameBlackStroke.Thickness = 2.2
FrameBlackStroke.Color = Color3.fromRGB(0, 0, 0)
FrameBlackStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
FrameBlackStroke.Parent = frame

getgenv().Stroke1 = Instance.new("UIStroke")
getgenv().Stroke1.Name = "Stroke1"
getgenv().Stroke1.Color = Color3.fromRGB(255, 255, 255)
getgenv().Stroke1.Thickness = 1.6
getgenv().Stroke1.Transparency = 0
getgenv().Stroke1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
getgenv().Stroke1.Parent = frame

local FrameGrad = Instance.new("UIGradient")
FrameGrad.Color = BuildGradientColorSequence()
FrameGrad.Transparency = BuildGradientTransparencySequence()
FrameGrad.Parent = getgenv().Stroke1
table.insert(SyncedGradients, FrameGrad)

getgenv().Title1 = Instance.new("TextLabel")
getgenv().Title1.Name = "Title1"
getgenv().Title1.Parent = frame
getgenv().Title1.Size = UDim2.new(0.5, -14, 0, 25)
getgenv().Title1.Position = UDim2.new(0.5, 0, 0, 5)
getgenv().Title1.BackgroundTransparency = 1
getgenv().Title1.Text = "مطورين السكربت"
getgenv().Title1.TextColor3 = Color3.fromRGB(255, 255, 255)
getgenv().Title1.Font = Enum.Font.GothamBold
getgenv().Title1.TextSize = 16
getgenv().Title1.TextXAlignment = Enum.TextXAlignment.Right
getgenv().Title1.ZIndex = 7

local Title1Stroke = Instance.new("UIStroke")
Title1Stroke.Thickness = 1.4
Title1Stroke.Color = Color3.fromRGB(255, 255, 255)
Title1Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
Title1Stroke.Parent = getgenv().Title1
local Title1Grad = Instance.new("UIGradient")
Title1Grad.Color = BuildGradientColorSequence()
Title1Grad.Transparency = BuildGradientTransparencySequence()
Title1Grad.Parent = Title1Stroke
table.insert(SyncedGradients, Title1Grad)

getgenv().Title2 = Instance.new("TextLabel")
getgenv().Title2.Name = "Title2"
getgenv().Title2.Parent = frame
getgenv().Title2.Size = UDim2.new(0.5, -14, 0, 25)
getgenv().Title2.Position = UDim2.new(0, 14, 0, 5)
getgenv().Title2.BackgroundTransparency = 1
getgenv().Title2.Text = "XXXX"
getgenv().Title2.TextColor3 = Color3.fromRGB(255, 255, 255)
getgenv().Title2.Font = Enum.Font.GothamBold
getgenv().Title2.TextSize = 16
getgenv().Title2.TextXAlignment = Enum.TextXAlignment.Left
getgenv().Title2.ZIndex = 7

local Title2Stroke = Instance.new("UIStroke")
Title2Stroke.Thickness = 1.4
Title2Stroke.Color = Color3.fromRGB(255, 255, 255)
Title2Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
Title2Stroke.Parent = getgenv().Title2
local Title2Grad = Instance.new("UIGradient")
Title2Grad.Color = BuildGradientColorSequence()
Title2Grad.Transparency = BuildGradientTransparencySequence()
Title2Grad.Parent = Title2Stroke
table.insert(SyncedGradients, Title2Grad)

getgenv().DevsFrame = Instance.new("Frame")
getgenv().DevsFrame.Parent = frame
getgenv().DevsFrame.Size = UDim2.new(1, -20, 1, -46)
getgenv().DevsFrame.Position = UDim2.new(0, 10, 0, 32)
getgenv().DevsFrame.BackgroundTransparency = 1
getgenv().DevsFrame.ZIndex = 7

getgenv().Grid = Instance.new("UIGridLayout")
getgenv().Grid.Parent = getgenv().DevsFrame
getgenv().Grid.CellSize = UDim2.new(0, 74, 0, 74)
getgenv().Grid.CellPadding = UDim2.new(0, 12, 0, 10)
getgenv().Grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
getgenv().Grid.VerticalAlignment = Enum.VerticalAlignment.Center

getgenv().RightsLabel = Instance.new("TextLabel")
getgenv().RightsLabel.Parent = frame
getgenv().RightsLabel.Size = UDim2.new(0.6, 0, 0, 14)
getgenv().RightsLabel.Position = UDim2.new(0, 4, 1, 2)
getgenv().RightsLabel.BackgroundTransparency = 1
getgenv().RightsLabel.Text = "© All rights reserved d7ar"
getgenv().RightsLabel.TextSize = 9
getgenv().RightsLabel.Font = Enum.Font.Gotham
getgenv().RightsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
getgenv().RightsLabel.TextXAlignment = Enum.TextXAlignment.Left
getgenv().RightsLabel.ZIndex = 7

getgenv().VersionLabel = Instance.new("TextLabel")
getgenv().VersionLabel.Parent = frame
getgenv().VersionLabel.Size = UDim2.new(0.4, -4, 0, 14)
getgenv().VersionLabel.Position = UDim2.new(0.6, 0, 1, 2)
getgenv().VersionLabel.BackgroundTransparency = 1
getgenv().VersionLabel.Text = tostring("v" .. tostring(ver or "1.0"))
getgenv().VersionLabel.TextSize = 9
getgenv().VersionLabel.Font = Enum.Font.Gotham
getgenv().VersionLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
getgenv().VersionLabel.TextXAlignment = Enum.TextXAlignment.Right
getgenv().VersionLabel.ZIndex = 7

function GetLocalAsset(url, displayValue)
	local fileName = "DevImage_" .. tostring(displayValue) .. ".png"
	local success, response = pcall(function()
		return request({
			Url = url,
			Method = "GET"
		})
	end)

	if not success or not response or response.StatusCode ~= 200 then
		return nil
	end

	local writeSuccess = pcall(function()
		writefile(fileName, response.Body)
	end)

	if not writeSuccess then
		return nil
	end

	local success, asset = pcall(function()
		return getcustomasset(fileName)
	end)

	return success and asset or nil
end

function AddDeveloper(text, displayValue, secondaryText, alternateText, condition)
	local getLocalAsset = displayValue
	if tostring(displayValue):sub(1, 4) == "http" then
		getLocalAsset = GetLocalAsset(displayValue, secondaryText)
	end

	local parent = Instance.new("Frame")
	parent.Name = text .. "_Holder"
	parent.BackgroundTransparency = 1
	parent.ZIndex = 8
	parent.Parent = getgenv().DevsFrame

	local textLabel = Instance.new("TextLabel")
	textLabel.Parent = parent
	textLabel.Size = UDim2.new(1, 0, 0, 15)
	textLabel.Position = UDim2.new(0, 0, 0, -14)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.TextSize = 11
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.ZIndex = 9

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Developer"
	imageLabel.Parent = parent
	imageLabel.Size = UDim2.new(0.82, 0, 0.82, 0)
	imageLabel.BackgroundTransparency = 1
	imageLabel.ScaleType = Enum.ScaleType.Crop
	imageLabel.Position = UDim2.new(0.5, 0, 0.48, 0)
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.Image = getLocalAsset or ""
	imageLabel.ZIndex = 9

	local imageCorner = Instance.new("UICorner")
	imageCorner.CornerRadius = UDim.new(1, 0)
	imageCorner.Parent = imageLabel

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.6
	stroke.Transparency = 0
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = imageLabel

	local devGrad = Instance.new("UIGradient")
	devGrad.Color = BuildGradientColorSequence()
	devGrad.Transparency = BuildGradientTransparencySequence()
	devGrad.Parent = stroke
	table.insert(SyncedGradients, devGrad)

	local textButton = Instance.new("TextButton")
	textButton.Parent = parent
	textButton.Size = UDim2.new(1, 0, 0, 12)
	textButton.Position = UDim2.new(0, 0, 1, -6)
	textButton.BackgroundTransparency = 1
	textButton.Text = "@" .. secondaryText
	textButton.TextSize = 10
	textButton.Font = Enum.Font.GothamBold
	textButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	textButton.AutoButtonColor = false
	textButton.ZIndex = 10

	if alternateText then
		local altLabel = Instance.new("TextLabel")
		altLabel.Parent = parent
		altLabel.Size = UDim2.new(1, 0, 0, 12)
		altLabel.Position = UDim2.new(0, 0, 1, 5)
		altLabel.BackgroundTransparency = 1
		altLabel.Text = alternateText
		altLabel.TextSize = 10
		altLabel.Font = Enum.Font.Gotham
		altLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		altLabel.TextXAlignment = Enum.TextXAlignment.Center
		altLabel.ZIndex = 10
	end

	if condition then
		textButton.MouseButton1Click:Connect(function()
			PlayClickSound()
			pcall(function()
				setclipboard(secondaryText)
			end)
			pcall(function()
				SendNotify("System D7AR", "تم نسخ يوزر دسكورد المطور", 2)
			end)
		end)
	end
end

AddDeveloper("D7AR 🇸🇦", "https://avatar-discord.vercel.app/api/pfp/1373765797616291953/image", "d7arrr", "مطور السكربت", true)

task.wait(0.1)

local function GetPlayersInRadius(secondaryPlayer, secondaryArgument)
	local players = game:GetService("Players")
	local position = {}
	local humanoidRootPartContainer = secondaryPlayer and secondaryPlayer.Character

	if not humanoidRootPartContainer then
		return position
	end

	local HumanoidRootPart = humanoidRootPartContainer:FindFirstChild("HumanoidRootPart")
	if not HumanoidRootPart then
		return position
	end

	for _, item in ipairs(players:GetPlayers()) do
		if item ~= secondaryPlayer then
			local secondaryCharacter = item.Character
			if secondaryCharacter then
				local humanoidRootPartNumber = secondaryCharacter:FindFirstChild("HumanoidRootPart")
				if humanoidRootPartNumber then
					local magnitude = (HumanoidRootPart.Position - humanoidRootPartNumber.Position).Magnitude
					if magnitude <= secondaryArgument then
						table.insert(position, { Player = item, Distance = magnitude })
					end
				end
			end
		end
	end

	table.sort(position, function(a, b)
		return a.Distance < b.Distance
	end)

	local states = {}
	for _, item in ipairs(position) do
		table.insert(states, item.Player)
	end
	return states
end

local function concat(matchState)
	local gmatchData = {}
	local concatCondition = matchState:match("[\216-\219][\128-\191]")

	for concatText in matchState:gmatch("[%z\001-\127\194-\244][\128-\191]*") do
		if concatText == " " then
			table.insert(gmatchData, "  ")
		else
			table.insert(gmatchData, "«" .. concatText .. "»")
		end
	end

	if concatCondition then
		local concatData = {}
		for index = #gmatchData, 1, -1 do
			table.insert(concatData, gmatchData[index])
		end
		return table.concat(concatData, "")
	end

	return table.concat(gmatchData, "")
end

function SetOnline()
	pcall(function()
		getgenv().online = nil
		local success, response = pcall(function()
			local requestData = {
				Url = "https://counter-7sone.onrender.com/counter",
				Method = "GET"
			}
			return request(requestData)
		end)

		if success and response and response.Body then
			local decoded = HttpService:JSONDecode(response.Body)
			for _, item in pairs(decoded) do
				if type(item) == "number" then
					getgenv().online = tostring(item)
					break
				elseif type(item) == "string" then
					local num = item:match("%d")
					if num then
						getgenv().online = num
						break
					end
				end
			end
		end
	end)
end

MusicBox.MouseButton1Click:Connect(function()
	HomePage.Visible = false
	DiscordRightsPage.Visible = false
	MusicPage.Visible = true
end)

DiscordRightsBox.MouseButton1Click:Connect(function()
	HomePage.Visible = false
	MusicPage.Visible = false
	DiscordRightsPage.Visible = true
end)

BackButton.MouseButton1Click:Connect(function()
	MusicPage.Visible = false
	DiscordRightsPage.Visible = false
	HomePage.Visible = true
end)

RightsBackButton.MouseButton1Click:Connect(function()
	DiscordRightsPage.Visible = false
	MusicPage.Visible = false
	HomePage.Visible = true
end)

local dragging = false
local dragInput = nil
local dragStart = Vector3.zero
local startPos = MainFrame.Position
local targetPos = MainFrame.Position

MainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = targetPos
		dragInput = input

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

MainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		targetPos = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

local RotationAngle = 0
local Speed = 5
local HeavyWeight = 7.5
local pulseClock = 0

RunService.RenderStepped:Connect(function(dt)
	local alpha = math.clamp(dt * HeavyWeight, 0, 1)
	local currentX = MainFrame.Position.X.Offset + (targetPos.X.Offset - MainFrame.Position.X.Offset) * alpha
	local currentY = MainFrame.Position.Y.Offset + (targetPos.Y.Offset - MainFrame.Position.Y.Offset) * alpha
	local smoothedPos = UDim2.new(targetPos.X.Scale, currentX, targetPos.Y.Scale, currentY)

	MainFrame.Position = smoothedPos
	GlowFrame.Position = smoothedPos

	RotationAngle = (RotationAngle + (dt * Speed * 60)) % 360
	for _, grad in ipairs(SyncedGradients) do
		grad.Rotation = RotationAngle
	end

	pulseClock += dt * 3.2
	local gentlePulse = 1 + (math.sin(pulseClock) * 0.025) + pressBoost
	local currentScale = BannerScale.Scale
	BannerScale.Scale = currentScale + (gentlePulse - currentScale) * math.clamp(dt * 12, 0, 1)

	for _, state in pairs(TrackStates) do
		if state.active then
			state.angle = (state.angle + (dt * 180)) % 360
			state.discImage.Rotation = state.angle
		end
	end
end)
