-- Tomdz Hub
-- KeyAuth-protected loader UI. Black theme, Tomdz branding.

local CONFIG = {
	Name = "Tomdz",
	Version = "v1.0",
	Discord = "https://discord.gg/quantumonyx",
}

local Directory = "https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/Games"
local Scripts = {
	Free = {
		[994732206] = Directory .. "/BloxFruits.lua",
		[9186719164] = Directory .. "/SailorPiece.lua",
		[8191429227] = Directory .. "/CutTrees.lua",
	},
}

local STOCK_LOADER_URL = "https://api.luarmor.net/files/v4/loaders/0ae9fe4cf963e3a13d25eed0e2ce5940.lua"

local KEYAUTH = {
	Api = "https://www.keyauth-manager.online/api/1.2/",
	Name = "roblox",
	OwnerId = "6827420155",
	Secret = "142653c67392ca178f634841f506474d19e1bb37803d9c2204eb4c384c6e24cc",
	Version = "1.0",
}

local FOLDER = "Tomdz"
local KEY_FILE = FOLDER .. "/key.txt"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local GameId = game.GameId

local IsFileFunc = isfile or function() return false end
local ReadFileFunc = readfile or function() return "" end
local WriteFileFunc = writefile or function() end
local MakeFolderFunc = makefolder or function() end
local IsFolderFunc = isfolder or function() return false end

local Palette = {
	Bg = Color3.fromRGB(5, 5, 7),
	Card = Color3.fromRGB(12, 12, 15),
	Card2 = Color3.fromRGB(17, 17, 21),
	Stroke = Color3.fromRGB(42, 42, 50),
	Text = Color3.fromRGB(235, 235, 240),
	SubText = Color3.fromRGB(150, 150, 160),
	Accent = Color3.fromRGB(168, 85, 247),
	AccentDark = Color3.fromRGB(124, 58, 237),
	AccentLight = Color3.fromRGB(216, 180, 254),
	Green = Color3.fromRGB(74, 222, 128),
	Red = Color3.fromRGB(248, 113, 113),
	Orange = Color3.fromRGB(251, 146, 60),
}

-- runtime rebrand of the obfuscated hub UI, see Skin.Start below
local Skin = { running = false }

local function Tween(obj, props, t, style, dir)
	TweenService:Create(obj, TweenInfo.new(t or 0.15, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props):Play()
end

local function Protect(gui)
	local env = (getgenv and getgenv()) or _G
	if env.HIDEUI then
		gui.Parent = env.HIDEUI
	elseif gethui then
		gui.Parent = gethui()
	elseif syn and syn.protect_gui then
		syn.protect_gui(gui)
		gui.Parent = game:GetService("CoreGui")
	else
		gui.Parent = game:GetService("CoreGui")
	end
end

local function New(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		if k ~= "Children" and k ~= "Parent" then
			pcall(function() inst[k] = v end)
		end
	end
	if props.Children then
		for _, c in ipairs(props.Children) do
			pcall(function() c.Parent = inst end)
		end
	end
	inst.Parent = props.Parent or parent
	return inst
end

local function Gradient(colorA, colorB, rotation)
	return New("UIGradient", {
		Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, colorA),
			ColorSequenceKeypoint.new(1, colorB),
		},
		Rotation = rotation or 0,
	})
end

local function Ripple(btn, mx, my)
	task.spawn(function()
		btn.ClipsDescendants = true
		local nx = mx - btn.AbsolutePosition.X
		local ny = my - btn.AbsolutePosition.Y
		local sz = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 1.6
		local c = New("ImageLabel", {
			Image = "rbxassetid://266543268",
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ImageTransparency = 0.82,
			BackgroundTransparency = 1,
			ZIndex = btn.ZIndex + 5,
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0, nx, 0, ny),
		}, btn)
		Tween(c, { Size = UDim2.new(0, sz, 0, sz), Position = UDim2.new(0.5, -sz / 2, 0.5, -sz / 2) }, 0.45, Enum.EasingStyle.Quad)
		Tween(c, { ImageTransparency = 1 }, 0.45, Enum.EasingStyle.Linear)
		task.wait(0.46)
		c:Destroy()
	end)
end

local function Notify(title, desc, duration)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = title or CONFIG.Name,
			Text = desc or "",
			Duration = duration or 5,
		})
	end)
end

local function GetHWID()
	local hwid
	if gethwid then pcall(function() hwid = gethwid() end) end
	if get_hwid then pcall(function() hwid = get_hwid() end) end
	if not hwid or tostring(hwid) == "" then
		pcall(function()
			hwid = game:GetService("RbxAnalyticsService"):GetClientId()
		end)
	end
	if not hwid or tostring(hwid) == "" then
		hwid = "FALLBACK-" .. tostring(LocalPlayer.UserId) .. "-" .. tostring(game.PlaceId)
	end
	return tostring(hwid)
end

local HWID = GetHWID()

-- ------------------------------------------------------------------- keyauth
local Session = { id = nil }

local function UrlEncode(s)
	return (tostring(s):gsub("[^%w%-%._~]", function(c)
		return string.format("%%%02X", string.byte(c))
	end))
end

local function KeyAuth(params)
	params.name = KEYAUTH.Name
	params.ownerid = KEYAUTH.OwnerId
	params.secret = KEYAUTH.Secret
	params.ver = KEYAUTH.Version
	params.hwid = HWID
	if Session.id then params.sessionid = Session.id end
	local parts = {}
	for k, v in pairs(params) do
		table.insert(parts, UrlEncode(k) .. "=" .. UrlEncode(v))
	end
	local url = KEYAUTH.Api .. "?" .. table.concat(parts, "&")
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if not ok or not body or body == "" then
		return { success = false, message = "No connection" }
	end
	local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok2 or type(data) ~= "table" then
		return { success = false, message = "Bad response" }
	end
	if data.sessionid then Session.id = data.sessionid end
	return data
end

local function EnsureInit()
	if Session.id then return true end
	local res = KeyAuth({ type = "init" })
	return res.success == true
end

local function LoadSavedKey()
	pcall(function()
		if IsFolderFunc(FOLDER) and IsFileFunc(KEY_FILE) then
			return tostring(ReadFileFunc(KEY_FILE)):gsub("%s+", "")
		end
	end)
	return ""
end

local function SaveKey(key)
	pcall(function()
		if not IsFolderFunc(FOLDER) then MakeFolderFunc(FOLDER) end
		WriteFileFunc(KEY_FILE, tostring(key))
	end)
end

-- -------------------------------------------------------------------- loading
local function LoadScript(tier)
	if tier == "Free" then
		local url = Scripts.Free[GameId]
		if url then
			pcall(function() loadstring(game:HttpGet(url))() end)
			return true
		end
		return false
	elseif tier == "Premium" then
		pcall(function()
			loadstring(game:HttpGet(STOCK_LOADER_URL))()
		end)
		return true
	end
	return false
end

-- ------------------------------------------------------------------------- ui
local SG = Instance.new("ScreenGui")
SG.Name = "Tomdz_" .. tostring(math.random(1e6))
SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
Protect(SG)

local W, H = 410, 240
local Card = New("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, W, 0, H),
	BackgroundColor3 = Palette.Bg,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Parent = SG,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("UIStroke", {
			Color = Palette.Accent,
			Transparency = 0.45,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
	},
})

New("Frame", {
	BackgroundColor3 = Palette.AccentDark,
	BackgroundTransparency = 0.93,
	BorderSizePixel = 0,
	Position = UDim2.new(0, -70, 0, -70),
	Size = UDim2.new(0, 210, 0, 210),
	Parent = Card,
	Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
})
New("Frame", {
	BackgroundColor3 = Palette.AccentDark,
	BackgroundTransparency = 0.95,
	BorderSizePixel = 0,
	Position = UDim2.new(1, -110, 1, -110),
	Size = UDim2.new(0, 190, 0, 190),
	Parent = Card,
	Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
})

local Header = New("Frame", {
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 0, 44),
	ZIndex = 202,
	Parent = Card,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("Frame", {
			BackgroundColor3 = Palette.Card,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0.5, 0),
			ZIndex = 202,
		}),
	},
})

New("Frame", {
	BackgroundColor3 = Palette.Accent,
	BackgroundTransparency = 0.75,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 10, 0.5, -11),
	Size = UDim2.new(0, 22, 0, 22),
	ZIndex = 203,
	Parent = Header,
	Children = { New("UICorner", { CornerRadius = UDim.new(0, 6) }) },
})
New("Frame", {
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BorderSizePixel = 0,
	Position = UDim2.new(0, 13, 0.5, -8),
	Size = UDim2.new(0, 16, 0, 16),
	ZIndex = 204,
	Parent = Header,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Gradient(Palette.AccentLight, Palette.AccentDark, 45),
		New("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Font = Enum.Font.FredokaOne,
			Text = "T",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			ZIndex = 205,
		}),
	},
})
New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 38, 0, 0),
	Size = UDim2.new(0, 150, 1, 0),
	Font = Enum.Font.FredokaOne,
	Text = CONFIG.Name,
	TextColor3 = Palette.Text,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 203,
	Parent = Header,
})
New("Frame", {
	BackgroundColor3 = Palette.Card2,
	BorderSizePixel = 0,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -40, 0.5, 0),
	Size = UDim2.new(0, 62, 0, 20),
	ZIndex = 203,
	Parent = Header,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 5) }),
		New("UIStroke", { Color = Palette.Accent, Transparency = 0.5, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Font = Enum.Font.GothamBold,
			Text = CONFIG.Version,
			TextColor3 = Palette.AccentLight,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 204,
		}),
	},
})
local CloseBtn = New("ImageButton", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.new(0, 20, 0, 20),
	Image = "rbxassetid://79324227570635",
	ImageColor3 = Color3.fromRGB(200, 80, 80),
	ZIndex = 203,
	Parent = Header,
})
CloseBtn.MouseButton1Click:Connect(function() SG:Destroy() end)

New("Frame", {
	BackgroundColor3 = Palette.Accent,
	BackgroundTransparency = 0.35,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(1, 0, 0, 1),
	ZIndex = 202,
	Parent = Card,
})

-- drag
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
Header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Card.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
Header.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		Card.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- shared status line
local Status = New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 10, 0, 172),
	Size = UDim2.new(1, -20, 0, 13),
	Font = Enum.Font.GothamBold,
	Text = "",
	TextColor3 = Palette.SubText,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = Card,
})
local function SetStatus(msg, color)
	Status.Text = msg
	Status.TextColor3 = color or Palette.SubText
end

local function MakeButton(label, parent, pos, size, primary, callback)
	local btn = New("TextButton", {
		BackgroundColor3 = primary and Palette.Accent or Palette.Card2,
		BorderSizePixel = 0,
		Position = pos,
		Size = size,
		AutoButtonColor = false,
		Text = "",
		ClipsDescendants = true,
		Parent = parent,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(0, 7) }),
			New("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				Font = Enum.Font.GothamBold,
				Text = label,
				TextColor3 = Palette.Text,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Center,
			}),
		},
	})
	if primary then
		local grad = Gradient(Palette.Accent, Palette.AccentDark, 0)
		grad.Parent = btn
	end
	btn.MouseEnter:Connect(function()
		Tween(btn, { BackgroundColor3 = primary and Palette.AccentLight or Color3.fromRGB(28, 28, 34) }, 0.12)
	end)
	btn.MouseLeave:Connect(function()
		Tween(btn, { BackgroundColor3 = primary and Palette.Accent or Palette.Card2 }, 0.16)
	end)
	btn.MouseButton1Click:Connect(function()
		Ripple(btn, Mouse.X, Mouse.Y)
		callback()
	end)
	return btn
end

-- ------------------------------------------------------------------ login view
local LoginView = New("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(1, 0, 1, -44),
	Parent = Card,
})

local InputBg = New("Frame", {
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 16, 0, 16),
	Size = UDim2.new(1, -32, 0, 38),
	Parent = LoginView,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		New("UIStroke", { Color = Palette.Accent, Transparency = 0.4, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	},
})
local KeyInput = New("TextBox", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 14, 0, 0),
	Size = UDim2.new(1, -28, 1, 0),
	Font = Enum.Font.GothamBold,
	PlaceholderText = "Enter your key...",
	PlaceholderColor3 = Color3.fromRGB(110, 85, 155),
	Text = LoadSavedKey(),
	TextColor3 = Palette.Text,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
	Parent = InputBg,
})

local LoginBtn = MakeButton("Login", LoginView, UDim2.new(0, 16, 0, 66), UDim2.new(1, -32, 0, 34), true, function() end)

local LinksRow = New("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 16, 0, 132),
	Size = UDim2.new(1, -32, 0, 26),
	Parent = LoginView,
})
local function TextButton(label, x, w, cb)
	local b = New("TextButton", {
		BackgroundColor3 = Palette.Card2,
		BorderSizePixel = 0,
		Position = UDim2.new(0, x, 0, 0),
		Size = UDim2.new(0, w, 0, 26),
		AutoButtonColor = false,
		Text = label,
		Font = Enum.Font.GothamBold,
		TextColor3 = Palette.SubText,
		TextSize = 10,
		Parent = LinksRow,
		Children = { New("UICorner", { CornerRadius = UDim.new(0, 6) }) },
	})
	b.MouseEnter:Connect(function() Tween(b, { TextColor3 = Palette.AccentLight }, 0.1) end)
	b.MouseLeave:Connect(function() Tween(b, { TextColor3 = Palette.SubText }, 0.12) end)
	b.MouseButton1Click:Connect(cb)
	return b
end
TextButton("Discord", 0, 100, function()
	pcall(function() (setclipboard or toclipboard)(CONFIG.Discord) end)
	SetStatus("Copied Discord link.", Palette.AccentLight)
end)
TextButton("Get Key", 106, 100, function()
	pcall(function() (setclipboard or toclipboard)("https://discord.gg/quantumonyx") end)
	SetStatus("Copied key link.", Palette.AccentLight)
end)
TextButton("Rejoin", 212, 100, function()
	pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer) end)
end)

-- -------------------------------------------------------------------- hub view
local HubView = New("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(1, 0, 1, -44),
	Visible = false,
	Parent = Card,
})

local AccountCard = New("Frame", {
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 16, 0, 14),
	Size = UDim2.new(1, -32, 0, 56),
	Parent = HubView,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 8) }),
		New("UIStroke", { Color = Palette.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	},
})
local AvatarRing = New("Frame", {
	BackgroundColor3 = Palette.AccentDark,
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 10, 0.5, -20),
	Size = UDim2.new(0, 40, 0, 40),
	Parent = AccountCard,
	Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
})
local AvatarImg = New("ImageLabel", {
	BackgroundColor3 = Palette.Card2,
	BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 35, 0, 35),
	Image = "",
	Parent = AvatarRing,
	Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
})
task.spawn(function()
	local ok, img = pcall(function()
		return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok and img then AvatarImg.Image = img end
end)
New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 60, 0, 10),
	Size = UDim2.new(1, -70, 0, 14),
	Font = Enum.Font.GothamBold,
	Text = LocalPlayer.DisplayName,
	TextColor3 = Palette.Text,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Parent = AccountCard,
})
New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 60, 0, 26),
	Size = UDim2.new(1, -70, 0, 12),
	Font = Enum.Font.Gotham,
	Text = "Authenticated via KeyAuth",
	TextColor3 = Palette.SubText,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = AccountCard,
})
New("Frame", {
	BackgroundColor3 = Palette.Card2,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 60, 0, 40),
	Size = UDim2.new(0, 88, 0, 14),
	Parent = AccountCard,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 4) }),
		New("UIStroke", { Color = Palette.Green, Transparency = 0.5, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Font = Enum.Font.GothamBold,
			Text = "Key verified",
			TextColor3 = Palette.Green,
			TextSize = 9,
			TextXAlignment = Enum.TextXAlignment.Center,
		}),
	},
})

local BtnW = math.floor((W - 32 - 18) / 4)
MakeButton("Free Script", HubView, UDim2.new(0, 16, 0, 82), UDim2.new(0, BtnW, 0, 32), false, function()
	if Scripts.Free[GameId] then
		SetStatus("Loading free script...", Palette.AccentLight)
		if LoadScript("Free") then
			Skin.Exclude = SG
			Skin.Start()
			Notify("Tomdz", "Free script injected.")
		else
			SetStatus("Load failed.", Palette.Red)
		end
	else
		SetStatus("No free script for this game.", Palette.Orange)
	end
end)
MakeButton("Premium", HubView, UDim2.new(0, 16 + BtnW + 6, 0, 82), UDim2.new(0, BtnW, 0, 32), false, function()
	SetStatus("Opening premium loader...", Palette.AccentLight)
	Skin.Exclude = SG
	Skin.Start()
	LoadScript("Premium")
end)
MakeButton("Reskin", HubView, UDim2.new(0, 16 + (BtnW + 6) * 2, 0, 82), UDim2.new(0, BtnW, 0, 32), false, function()
	Skin.Exclude = SG
	Skin.Start()
	SetStatus(Skin.running and "Skin active." or "Skin unavailable.", Palette.AccentLight)
end)
MakeButton("Links", HubView, UDim2.new(0, 16 + (BtnW + 6) * 3, 0, 82), UDim2.new(0, BtnW, 0, 32), false, function()
	pcall(function() (setclipboard or toclipboard)(CONFIG.Discord) end)
	SetStatus("Copied Discord link.", Palette.AccentLight)
end)

-- ------------------------------------------------------------------ ui skin
-- The hub UI ships obfuscated, so it is rebranded at runtime: every GUI
-- object created is mapped to the Tomdz palette and name while the hub logic
-- stays untouched.

function Skin.Start()
	if Skin.running then return end
	Skin.running = true

	local function MapText(text)
		if type(text) ~= "string" then return text end
		local out = text
		out = out:gsub("^Quantum%s*Onyx%s*Project%s*NEXT$", "Tomdz")
		out = out:gsub("QuantumOnyx%s*Development", "Tomdz Development")
		out = out:gsub("Quantum%s*Onyx%s*Development", "Tomdz Development")
		out = out:gsub("Quantum%s*Onyx", "Tomdz")
		out = out:gsub("QuantumOnyx", "Tomdz")
		return out
	end

	local function MapColor(color)
		local r, g, b = color.R * 255, color.G * 255, color.B * 255
		local mx = math.max(r, g, b)
		if mx < 45 then return color end
		local mn = math.min(r, g, b)
		if (mx - mn) / mx < 0.12 then return color end
		if not (b >= g and r >= g) then return color end
		return Color3.fromRGB(math.floor(r * 0.12) + 6, math.floor(g * 0.12) + 5, math.floor(b * 0.12) + 12)
	end

	local function Watch(inst)
		if not inst or not inst.IsA then return end
		if Skin.Exclude then
			local node = inst
			while node do
				if node == Skin.Exclude then return end
				node = node.Parent
			end
		end
		local okGui, isGui = pcall(function() return inst:IsA("GuiObject") end)
		if not okGui or not isGui then return end

		local okText, text = pcall(function() return inst.Text end)
		if okText and type(text) == "string" then
			local apply = function()
				local mapped = MapText(inst.Text)
				if mapped ~= inst.Text then inst.Text = mapped end
			end
			pcall(apply)
			pcall(function() inst:GetPropertyChangedSignal("Text"):Connect(apply) end)
		end

		local okBg, bg = pcall(function() return inst.BackgroundColor3 end)
		if okBg and bg then
			local apply = function()
				local mapped = MapColor(inst.BackgroundColor3)
				if mapped ~= inst.BackgroundColor3 then inst.BackgroundColor3 = mapped end
			end
			pcall(apply)
			pcall(function() inst:GetPropertyChangedSignal("BackgroundColor3"):Connect(apply) end)
		end
	end

	-- hook creation, if the executor supports it
	if hookfunction and newcclosure then
		pcall(function()
			local oldNew = Instance.new
			hookfunction(oldNew, newcclosure(function(class, parent)
				local inst = oldNew(class, parent)
				pcall(Watch, inst)
				return inst
			end))
		end)
	end

	local roots = {}
	pcall(function()
		local hui = gethui and gethui()
		if hui then table.insert(roots, hui) end
	end)
	pcall(function() table.insert(roots, game:GetService("CoreGui")) end)

	for _, root in ipairs(roots) do
		for _, inst in ipairs(root:GetDescendants()) do
			pcall(Watch, inst)
		end
		pcall(function()
			root.DescendantAdded:Connect(function(inst) pcall(Watch, inst) end)
		end)
	end
end

-- ----------------------------------------------------------------------- flow
local loggedIn = false
local function ShowHub()
	if loggedIn then return end
	loggedIn = true
	Tween(LoginView, { BackgroundTransparency = 1 }, 0.1)
	LoginView.Visible = false
	HubView.Visible = true
	SetStatus("Welcome, " .. LocalPlayer.DisplayName .. ".", Palette.Green)
end

local function AttemptLogin(key, silent)
	key = (key or ""):gsub("%s+", "")
	if key == "" then
		if not silent then SetStatus("Enter a key first.", Palette.Orange) end
		return false
	end
	if not silent then SetStatus("Connecting to KeyAuth...", Palette.SubText) end
	if not EnsureInit() then
		if not silent then SetStatus("KeyAuth unreachable.", Palette.Red) end
		return false
	end
	if not silent then SetStatus("Checking key...", Palette.SubText) end
	local res = KeyAuth({ type = "license", key = key })
	if res.success == true then
		SaveKey(key)
		ShowHub()
		Notify("Tomdz", "Key accepted.")
		return true
	end
	local msg = tostring(res.message or "Invalid key")
	SetStatus(msg, Palette.Red)
	return false
end

LoginBtn.MouseButton1Click:Connect(function() AttemptLogin(KeyInput.Text) end)
KeyInput.FocusLost:Connect(function(enter) if enter then AttemptLogin(KeyInput.Text) end end)

task.spawn(function()
	local saved = LoadSavedKey()
	if saved ~= "" then
		AttemptLogin(saved, true)
	else
		SetStatus("HWID: " .. HWID:sub(1, 12) .. "...", Palette.SubText)
	end
end)
