-- Tomdz | Blox Fruits
-- Feature hub rebuilt around the free module data. Black/purple Tomdz UI.

local CONFIG = {
	Name = "Tomdz",
	Game = "Blox Fruits",
	Version = "v1.0",
	Discord = "https://discord.gg/quantumonyx",
}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local function GetService(name)
	local ok, svc = pcall(function() return game:GetService(name) end)
	return ok and svc or nil
end
local VirtualInputManager = GetService("VirtualInputManager")
local VirtualUser = GetService("VirtualUser")


local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
local CommF_ = Remotes and Remotes:WaitForChild("CommF_", 15)
if not CommF_ then
	for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
		if obj.Name == "CommF_" and obj:IsA("RemoteFunction") then CommF_ = obj break end
	end
end

local QUESTS = {
		Sea_1 = {
			{1, 9, "Team-dependent", "Team-dependent", 1},
			{10, 14, "Monkey", "JungleQuest", 1},
			{15, 29, "Gorilla", "JungleQuest", 2, "The Gorilla King", 20},
			{30, 39, "Pirate", "BuggyQuest1", 1},
			{40, 59, "Brute", "BuggyQuest1", 2, "Chef", 55},
			{60, 74, "Desert Bandit", "DesertQuest", 1},
			{75, 89, "Desert Officer", "DesertQuest", 2},
			{90, 99, "Snow Bandit", "SnowQuest", 1},
			{100, 119, "Snowman", "SnowQuest", 2, "Yeti", 105},
			{120, 149, "Chief Petty Officer", "MarineQuest2", 1, "Vice Admiral", 130},
			{150, 174, "Sky Bandit", "SkyQuest", 1},
			{175, 189, "Dark Master", "SkyQuest", 2},
			{190, 209, "Prisoner", "PrisonerQuest", 1},
			{210, 224, "Dangerous Prisoner", "PrisonerQuest", 2},
			{225, 249, "Ruthless Prisoner", "ImpelQuest", 1, "Warden", 230},
			{250, 274, "Toga Warrior", "ColosseumQuest", 1},
			{275, 299, "Gladiator", "ColosseumQuest", 2},
			{300, 324, "Military Soldier", "MagmaQuest", 1},
			{325, 374, "Military Spy", "MagmaQuest", 2, "Magma Admiral", 350},
			{375, 399, "Fishman Warrior", "FishmanQuest", 1},
			{400, 449, "Fishman Commando", "FishmanQuest", 2, "Fishman Lord", 425},
			{450, 474, "God's Guard", "SkyExp1Quest", 1},
			{475, 524, "Shanda", "SkyExp1Quest", 2, "Wysper", 500},
			{525, 549, "Royal Squad", "SkyExp2Quest", 1},
			{550, 624, "Royal Soldier", "SkyExp2Quest", 2, "Thunder God", 575},
			{625, 649, "Galley Pirate", "FountainQuest", 1},
			{650, 9999, "Galley Captain", "FountainQuest", 2, "Cyborg", 675},
		},
		Sea_2 = {
			{700, 724, "Raider", "Area1Quest", 1},
			{725, 774, "Mercenary", "Area1Quest", 2, "Diamond", 750},
			{775, 799, "Swan Pirate", "Area2Quest", 1},
			{800, 874, "Factory Staff", "Area2Quest", 2, "Jeremy", 850},
			{875, 899, "Marine Lieutenant", "MarineQuest3", 1},
			{900, 949, "Marine Captain", "MarineQuest3", 2, "Orbitus", 925},
			{950, 974, "Zombie", "ZombieQuest", 1},
			{975, 999, "Vampire", "ZombieQuest", 2},
			{1000, 1049, "Snow Trooper", "SnowMountainQuest", 1},
			{1050, 1099, "Winter Warrior", "SnowMountainQuest", 2},
			{1100, 1124, "Lab Subordinate", "IceSideQuest", 1},
			{1125, 1174, "Horned Warrior", "IceSideQuest", 2, "Smoke Admiral", 1150},
			{1175, 1199, "Magma Ninja", "FireSideQuest", 1},
			{1200, 1249, "Lava Pirate", "FireSideQuest", 2},
			{1250, 1274, "Ship Deckhand", "ShipQuest1", 1},
			{1275, 1299, "Ship Engineer", "ShipQuest1", 2},
			{1300, 1324, "Ship Steward", "ShipQuest2", 1},
			{1325, 1349, "Ship Officer", "ShipQuest2", 2},
			{1350, 1374, "Arctic Warrior", "FrostQuest", 1},
			{1375, 1424, "Snow Lurker", "FrostQuest", 2, "Awakened Ice Admiral", 1400},
			{1425, 1449, "Sea Soldier", "ForgottenQuest", 1},
			{1450, 9999, "Water Fighter", "ForgottenQuest", 2, "Tide Keeper", 1475},
		},
		Sea_3 = {
			{1500, 1524, "Pirate Millionaire", "PiratePortQuest", 1},
			{1525, 1574, "Pistol Billionaire", "PiratePortQuest", 2, "Stone", 1550},
			{1575, 1599, "Dragon Crew Warrior", "DragonCrewQuest", 1},
			{1600, 1624, "Dragon Crew Archer", "DragonCrewQuest", 2},
			{1625, 1649, "Hydra Enforcer", "VenomCrewQuest", 1},
			{1650, 1699, "Venomous Assailant", "VenomCrewQuest", 2, "Hydra Leader", 1675},
			{1700, 1724, "Marine Commodore", "MarineTreeIsland", 1},
			{1725, 1774, "Marine Rear Admiral", "MarineTreeIsland", 2, "Kilo Admiral", 1750},
			{1775, 1799, "Fishman Raider", "DeepForestIsland3", 1},
			{1800, 1824, "Fishman Captain", "DeepForestIsland3", 2},
			{1825, 1849, "Forest Pirate", "DeepForestIsland", 1},
			{1850, 1899, "Mythological Pirate", "DeepForestIsland", 2, "Captain Elephant", 1875},
			{1900, 1924, "Jungle Pirate", "DeepForestIsland2", 1},
			{1925, 1974, "Musketeer Pirate", "DeepForestIsland2", 2, "Beautiful Pirate", 1950},
			{1975, 1999, "Reborn Skeleton", "HauntedQuest1", 1},
			{2000, 2024, "Living Zombie", "HauntedQuest1", 2},
			{2025, 2049, "Demonic Soul", "HauntedQuest2", 1},
			{2050, 2074, "Posessed Mummy", "HauntedQuest2", 2},
			{2075, 2099, "Peanut Scout", "NutsIslandQuest", 1},
			{2100, 2124, "Peanut President", "NutsIslandQuest", 2},
			{2125, 2149, "Ice Cream Chef", "IceCreamIslandQuest", 1},
			{2150, 2199, "Ice Cream Commander", "IceCreamIslandQuest", 2, "Cake Queen", 2175},
			{2200, 2224, "Cookie Crafter", "CakeQuest1", 1},
			{2225, 2249, "Cake Guard", "CakeQuest1", 2},
			{2250, 2274, "Baking Staff", "CakeQuest2", 1},
			{2275, 2299, "Head Baker", "CakeQuest2", 2},
			{2300, 2324, "Cocoa Warrior", "ChocQuest1", 1},
			{2325, 2349, "Chocolate Bar Battler", "ChocQuest1", 2},
			{2350, 2374, "Sweet Thief", "ChocQuest2", 1},
			{2375, 2399, "Candy Rebel", "ChocQuest2", 2},
			{2400, 2424, "Candy Pirate", "CandyQuest1", 1},
			{2425, 2449, "Snow Demon", "CandyQuest1", 2},
			{2450, 2474, "Isle Outlaw", "TikiQuest1", 1},
			{2475, 2499, "Island Boy", "TikiQuest1", 2},
			{2500, 2524, "Sun-kissed Warrior", "TikiQuest2", 1},
			{2525, 2549, "Isle Champion", "TikiQuest2", 2},
			{2550, 2574, "Serpent Hunter", "TikiQuest3", 1},
			{2575, 2599, "Skull Slayer", "TikiQuest3", 2},
			{2600, 2624, "Reef Bandit", "SubmergedQuest1", 1},
			{2625, 2649, "Coral Pirate", "SubmergedQuest1", 2},
			{2650, 2674, "Sea Chanter", "SubmergedQuest2", 1},
			{2675, 2699, "Ocean Prophet", "SubmergedQuest2", 2},
			{2700, 2724, "High Disciple", "SubmergedQuest3", 1},
			{2725, 9999, "Grand Devotee", "SubmergedQuest3", 2},
		}
	}

local ISLANDS = {
		["Sea 1"] = {
			["Pirate Starter"] = CFrame.new(1047, 15, 1506),
			["Marine Starter"] = CFrame.new(-2728, 25, 2056),
			["Middle Town"] = CFrame.new(-688, 15, 1585),
			["Jungle"] = CFrame.new(-1614, 37, 146),
			["Pirate Village"] = CFrame.new(-1173, 45, 3837),
			["Desert"] = CFrame.new(944, 21, 4373),
			["Frozen Village"] = CFrame.new(1298, 87, -1344),
			["Marine Fortress"] = CFrame.new(-4810, 21, 4359),
			["Colosseum"] = CFrame.new(-1535, 7, -3014),
			["Lower Skylands"] = CFrame.new(-4814, 718, -2551),
			["Skylands"] = CFrame.new(-4652, 873, -1754),
			["Upper Skylands"] = CFrame.new(-7895, 5547, -380),
			["Prison"] = CFrame.new(4870, 6, 736),
			["Magma Village"] = CFrame.new(-5290, 9, 8349),
			["Underwater City"] = CFrame.new(61164, 5, 1820),
			["Fountain City"] = CFrame.new(5757, 91, 4017),
			["Jean-Luc Island"] = CFrame.new(-2850, 7, 5355),
		},
		["Sea 2"] = {
			["The Cafe"] = CFrame.new(-382, 73, 290),
			["First Spot"] = CFrame.new(-11, 29, 2771),
			["Dark Arena"] = CFrame.new(3494, 13, -3259),
			["Don Swan Mansion"] = CFrame.new(-317, 331, 597),
			["Don Swan Room"] = CFrame.new(2285, 15, 905),
			["Green Zone"] = CFrame.new(-2258, 73, -2696),
			["Graveyard"] = CFrame.new(-5552, 194, -776),
			["Snow Mountain"] = CFrame.new(752, 408, -5277),
			["Hot and Cold"] = CFrame.new(-6008, 29, -5018),
			["Cursed Ship"] = CFrame.new(919, 125, 32869),
			["Ice Castle"] = CFrame.new(5505, 40, -6178),
			["Forgotten Island"] = CFrame.new(-3050, 240, -10178),
			["Remote Island"] = CFrame.new(4816, 8, 2863),
		},
		["Sea 3"] = {
			["Mansion"] = CFrame.new(-12471, 374, -7551),
			["Port Town"] = CFrame.new(-340, 21, 5524),
			["Great Tree"] = CFrame.new(2205, 22, -6766),
			["Castle On The Sea"] = CFrame.new(-4980, 314, -3018),
			["Hydra Island"] = CFrame.new(5294, 1005, 391),
			["Floating Turtle"] = CFrame.new(-12528, 332, -8658),
			["Haunted Castle"] = CFrame.new(-9517, 142, 5528),
			["Ice Cream Land"] = CFrame.new(-843, 66, -10944),
			["Peanut Land"] = CFrame.new(-2082, 38, -10190),
			["Cake Land"] = CFrame.new(-1897, 14, -11576),
			["Candy Cane Land"] = CFrame.new(-1094, 64, -14519),
			["Chocolate Land"] = CFrame.new(219, 127, -12604),
			["Tiki Outpost"] = CFrame.new(-16224, 9, 439),
		}
	}

local SeaEventTargets = {
		"Terror Shark",
		"Sea Beast",
		"Shark",
		"Piranha",
		"Fish Crew Member",
		"Pirate Brigade",
		"Pirate Grand Brigade",
		"Ghost Ship"
	}

local ChestTiers = {
		"Diamond",
		"Gold",
		"Silver"
	}

local DealerFruitList = {
		"Rocket-Rocket",
		"Spin-Spin",
		"Blade-Blade",
		"Spring-Spring",
		"Bomb-Bomb",
		"Smoke-Smoke",
		"Spike-Spike",
		"Flame-Flame",
		"Ice-Ice",
		"Sand-Sand",
		"Dark-Dark",
		"Eagle-Eagle",
		"Diamond-Diamond",
		"Light-Light",
		"Rubber-Rubber",
		"Ghost-Ghost",
		"Magma-Magma",
		"Quake-Quake",
		"Buddha-Buddha",
		"Love-Love",
		"Creation-Creation",
		"Spider-Spider",
		"Sound-Sound",
		"Phoenix-Phoenix",
		"Portal-Portal",
		"Lightning-Lightning",
		"Pain-Pain",
		"Blizzard-Blizzard",
		"Gravity-Gravity",
		"Mammoth-Mammoth",
		"T-Rex-T-Rex",
		"Dough-Dough",
		"Shadow-Shadow",
		"Venom-Venom",
		"Gas-Gas",
		"Spirit-Spirit",
		"Tiger-Tiger",
		"Yeti-Yeti",
		"Kitsune-Kitsune",
		"Control-Control",
		"Dragon-Dragon"
	}

local BossList = {
		Sea_1 = {
			{20, "The Gorilla King", "JungleQuest", 3, CFrame.new(-1602, 37, 153)},
			{55, "Chef", "BuggyQuest1", 3, CFrame.new(-1140, 5, 3827)},
			{105, "Yeti", "SnowQuest", 3, CFrame.new(1387, 87, -1298)},
			{130, "Vice Admiral", "MarineQuest2", 2, CFrame.new(-5036, 29, 4325)},
			{230, "Warden", "ImpelQuest", 2, CFrame.new(5192, 3, 686)},
			{230, "Chief Warden", "ImpelQuest", 2, CFrame.new(5192, 3, 686)},
			{240, "Swan", "ImpelQuest", 2, CFrame.new(5192, 3, 686)},
			{350, "Magma Admiral", "MagmaQuest", 3, CFrame.new(-5315, 12, 8517)},
			{425, "Fishman Lord", "FishmanQuest", 3, CFrame.new(61123, 18, 1569)},
			{500, "Wysper", "SkyExp1Quest", 3, CFrame.new(-7862, 5546, -380)},
			{575, "Thunder God", "SkyExp2Quest", 3, CFrame.new(-7903, 5636, -1411)},
			{675, "Cyborg", "FountainQuest", 3, CFrame.new(5258, 39, 4050)},
		},
		Sea_2 = {
			{750, "Diamond", "Area1Quest", 3, CFrame.new(-428, 73, 1835)},
			{850, "Jeremy", "Area2Quest", 3, CFrame.new(637, 73, 918)},
			{925, "Orbitus", "MarineQuest3", 3, CFrame.new(-2442, 73, -3218)},
			{1150, "Smoke Admiral", "IceSideQuest", 3, CFrame.new(-5429, 16, -5298)},
			{1400, "Awakened Ice Admiral", "FrostQuest", 3, CFrame.new(5669, 29, -6483)},
			{1475, "Tide Keeper", "ForgottenQuest", 3, CFrame.new(-3054, 237, -10145)},
		},
		Sea_3 = {
			{1550, "Stone", "PiratePortQuest", 3, CFrame.new(-290, 44, 5580)},
			{1675, "Hydra Leader", "VenomCrewQuest", 3, CFrame.new(5230, 604, 345)},
			{1750, "Kilo Admiral", "MarineTreeIsland", 3, CFrame.new(2179, 29, -6740)},
			{1875, "Captain Elephant", "DeepForestIsland", 3, CFrame.new(-13233, 332, -7626)},
			{1950, "Beautiful Pirate", "DeepForestIsland2", 3, CFrame.new(-12682, 391, -9902)},
			{2175, "Cake Queen", "IceCreamIslandQuest", 3, CFrame.new(-819, 65, -10967)},
		}
	}

local ZoneList = {
		'Level 1',
		'Level 2',
		'Level 3',
		'Level 4',
		'Level 5',
		'Level 6',
		'Infinite'
	}


local QuestList = {}
do
	for _, sea in pairs(QUESTS) do
		for _, q in ipairs(sea) do
			if type(q[3]) == "string" and q[3] ~= "Team-dependent" then
				QuestList[#QuestList + 1] = {
					Min = q[1], Max = q[2], Mob = q[3], QuestKey = q[4], Part = q[5],
					Boss = q[6], BossLevel = q[7],
				}
			end
		end
	end
	QuestList[#QuestList + 1] = { Min = 1, Max = 9, Mob = "Bandit", QuestKey = "BanditQuest", Part = 1 }
	table.sort(QuestList, function(a, b) return a.Min < b.Min end)
end

local Palette = {
	Bg = Color3.fromRGB(5, 5, 7),
	Card = Color3.fromRGB(12, 12, 15),
	Card2 = Color3.fromRGB(18, 18, 23),
	Stroke = Color3.fromRGB(40, 40, 48),
	Text = Color3.fromRGB(235, 235, 240),
	SubText = Color3.fromRGB(150, 150, 160),
	Accent = Color3.fromRGB(168, 85, 247),
	AccentDark = Color3.fromRGB(124, 58, 237),
	AccentLight = Color3.fromRGB(216, 180, 254),
	Green = Color3.fromRGB(74, 222, 128),
	Red = Color3.fromRGB(248, 113, 113),
}

-- helpers ------------------------------------------------------------------
local function Tween(obj, props, t, style)
	TweenService:Create(obj, TweenInfo.new(t or 0.15, style or Enum.EasingStyle.Quint), props):Play()
end

local function Protect(gui)
	local env = (getgenv and getgenv()) or _G
	if env.HIDEUI then
		gui.Parent = env.HIDEUI
	elseif gethui then
		gui.Parent = gethui()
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

local function Gradient(a, b, rotation)
	return New("UIGradient", {
		Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, a),
			ColorSequenceKeypoint.new(1, b),
		},
		Rotation = rotation or 0,
	})
end

local function Notify(title, text)
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = title or CONFIG.Name, Text = text or "", Duration = 4 })
	end)
end

-- state --------------------------------------------------------------------
local State = {
	AutoFarm = false,
	AutoStats = false,
	Stat = "Melee",
	FastAttack = false,
	KillAura = false,
	AuraRange = 60,
	AutoChest = false,
	WalkSpeed = 16,
	JumpPower = 50,
	InfiniteJump = false,
	AntiAFK = true,
	FruitESP = false,
	FruitNotify = true,
	SeaNotify = true,
}

local startTime = os.time()

-- action log, mirrored into the UI so in-game failures are visible
local LogLines = {}
local LogLabel
local function Log(msg)
	msg = tostring(msg)
	if LogLines[1] == msg then return end
	table.insert(LogLines, 1, msg)
	while #LogLines > 6 do
		table.remove(LogLines)
	end
	if LogLabel and LogLabel.Parent then
		LogLabel.Text = table.concat(LogLines, "\n")
	end
	warn("[Tomdz] " .. msg)
end

-- game helpers ---------------------------------------------------------------
local function GetCharacter()
	local char = LocalPlayer.Character
	if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChildOfClass("Humanoid")
		and char:FindFirstChildOfClass("Humanoid").Health > 0 then
		return char
	end
	return nil
end

local function Teleport(cf)
	local char = GetCharacter()
	if not char or not cf then return false end
	char.HumanoidRootPart.CFrame = cf
	return true
end

local function GetLevel()
	local lvl
	pcall(function() lvl = LocalPlayer.Data.Level.Value end)
	if type(lvl) == "number" then return lvl end
	pcall(function() lvl = LocalPlayer.leaderstats.Level.Value end)
	if type(lvl) == "number" then return lvl end
	pcall(function() lvl = LocalPlayer:GetAttribute("Level") end)
	if type(lvl) == "number" then return lvl end
	return 1
end

local function QuestForLevel(level)
	for _, q in ipairs(QuestList) do
		if level >= q.Min and level <= q.Max then return q end
	end
	if level < QuestList[1].Min then return QuestList[1] end
	return QuestList[#QuestList]
end

local function IsQuestActive(mob)
	local ok, active = pcall(function()
		local quest = LocalPlayer.PlayerGui.Main.Quest
		return quest.Visible and quest.QuestTitle.Text:find(mob, 1, true) ~= nil
	end)
	return ok and active
end

local function FindMob(name)
	local char = GetCharacter()
	local pos = char and char.HumanoidRootPart.Position
	local best, bestDist
	local function consider(obj)
		if obj.Name ~= name then return end
		local hum = obj:FindFirstChildOfClass("Humanoid")
		local hrp = obj:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then
			local d = pos and (hrp.Position - pos).Magnitude or 0
			if not bestDist or d < bestDist then best, bestDist = obj, d end
		end
	end
	for _, obj in ipairs(workspace:GetChildren()) do consider(obj) end
	local enemies = workspace:FindFirstChild("Enemies")
	if enemies then for _, obj in ipairs(enemies:GetChildren()) do consider(obj) end end
	return best
end

local function FindQuestNpc(questKey)
	local ok, npc = pcall(function() return workspace:FindFirstChild(questKey, true) end)
	return ok and npc or nil
end

local function NearestEnemy(range)
	local char = GetCharacter()
	if not char then return nil end
	local pos = char.HumanoidRootPart.Position
	local best, bestDist
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:FindFirstChild("HumanoidRootPart") then
			local hum = obj:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local d = (obj.HumanoidRootPart.Position - pos).Magnitude
				if d <= range and (not bestDist or d < bestDist) then
					best, bestDist = obj, d
				end
			end
		end
	end
	return best
end

local function EquipTool()
	local char = GetCharacter()
	if not char then return nil end
	local tool = char:FindFirstChildOfClass("Tool")
	if tool then return tool end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") then
				local name = item.Name
				if name:find("Sword") or name:find("Blade") or name:find("Katana") or name:find("Saber") or name:find("Cutlass") or name:find("Melee") then
					item.Parent = char
					return item
				end
			end
		end
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") then
				item.Parent = char
				return item
			end
		end
	end
	return nil
end

local function ClickAt(position)
	local camera = workspace.CurrentCamera
	if not VirtualInputManager or not camera then return end
	local screen, onScreen = camera:WorldToViewportPoint(position)
	if onScreen then
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(screen.X, screen.Y, 0, true, game, 0)
			VirtualInputManager:SendMouseButtonEvent(screen.X, screen.Y, 0, false, game, 0)
		end)
	end
end

local function AttackMob(mob)
	if not mob or not mob:FindFirstChild("HumanoidRootPart") then return end
	local tool = EquipTool()
	if tool then pcall(function() tool:Activate() end) end
	ClickAt(mob.HumanoidRootPart.Position)
	if VirtualUser then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton1(Vector2.new(workspace.CurrentCamera.ViewportSize.X / 2, workspace.CurrentCamera.ViewportSize.Y / 2))
		end)
	end
end

-- main loops -----------------------------------------------------------------
task.spawn(function()
	while true do
		task.wait(0.2)
		pcall(function()
			if State.AutoFarm then
				local char = GetCharacter()
				if not char then
					if LocalPlayer.Character == nil then LocalPlayer.CharacterAdded:Wait() end
				else
					local level = GetLevel()
					local quest = QuestForLevel(level)
					if quest then
						if not IsQuestActive(quest.Mob) then
							local npc = FindQuestNpc(quest.QuestKey)
							if npc then
								local part = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChildWhichIsA("BasePart")
								if part then
									Teleport(part.CFrame * CFrame.new(0, 3, 0))
									task.wait(0.25)
								end
							end
							if CommF_ then
								pcall(function() CommF_:InvokeServer("StartQuest", quest.Mob, quest.Min) end)
								Log("StartQuest " .. quest.Mob .. " (lvl " .. quest.Min .. ")")
							else
								Log("Remotes.CommF_ not found")
							end
							task.wait(0.3)
						end
						local mob = FindMob(quest.Mob)
						if mob then
							Teleport(mob.HumanoidRootPart.CFrame * CFrame.new(0, 6, 2))
							local camera = workspace.CurrentCamera
							if camera then
								pcall(function() camera.CFrame = CFrame.new(camera.CFrame.Position, mob.HumanoidRootPart.Position) end)
							end
							AttackMob(mob)
						else
							Log("No mob: " .. quest.Mob .. " (lvl " .. level .. ")")
						end
					end
				end
			end
			if State.KillAura then
				local mob = NearestEnemy(State.AuraRange)
				if mob then AttackMob(mob) end
			end
			if State.AutoStats and CommF_ then
				pcall(function() CommF_:InvokeServer("AddStat", State.Stat, 1) end)
			end
			if State.AutoChest then
				for _, obj in ipairs(workspace:GetChildren()) do
					if obj.Name == "Chest" and obj:FindFirstChildWhichIsA("BasePart") then
						Teleport(obj:FindFirstChildWhichIsA("BasePart").CFrame * CFrame.new(0, 4, 0))
						break
					end
				end
			end
		end)
	end
end)

task.spawn(function()
	while true do
		task.wait(0.06)
		if State.FastAttack then
			pcall(function()
				local tool = EquipTool()
				if tool then tool:Activate() end
			end)
		end
	end
end)

-- anti afk / infinite jump / modifiers
pcall(function()
	LocalPlayer.Idled:Connect(function()
		if State.AntiAFK and VirtualUser then
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end
	end)
end)

UserInputService.JumpRequest:Connect(function()
	if State.InfiniteJump then
		local char = GetCharacter()
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

local function ApplyMods()
	local char = GetCharacter()
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = State.WalkSpeed
		hum.JumpPower = State.JumpPower
	end
end

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	ApplyMods()
end)

-- fruit / sea notifiers --------------------------------------------------------
local FruitSet = {}
for _, name in ipairs(DealerFruitList) do FruitSet[name] = true end

local function IsFruit(name)
	if FruitSet[name] then return true end
	return name:find("%-%") ~= nil
end

local function EspFruit(tool)
	if not State.FruitESP or tool:FindFirstChild("TomdzESP") then return end
	local part = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
	if not part then return end
	local adorn = Instance.new("BoxHandleAdornment")
	adorn.Name = "TomdzESP"
	adorn.Adornee = part
	adorn.Size = part.Size
	adorn.AlwaysOnTop = true
	adorn.ZIndex = 5
	adorn.Color3 = Palette.Accent
	adorn.Transparency = 0.4
	adorn.Parent = part
end

workspace.ChildAdded:Connect(function(child)
	pcall(function()
		if child:IsA("Tool") and IsFruit(child.Name) then
			if State.FruitNotify then Notify("Fruit Spawned", child.Name) end
			EspFruit(child)
		elseif State.SeaNotify then
			for _, name in ipairs(SeaEventTargets) do
				if child.Name == name then
					Notify("Sea Event", child.Name)
					break
				end
			end
		end
	end)
end)

-- ui ---------------------------------------------------------------------------
local SG = Instance.new("ScreenGui")
SG.Name = "TomdzBF_" .. tostring(math.random(1e6))
SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
Protect(SG)

local W, H = 560, 430
local Root = New("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, W, 0, H),
	BackgroundColor3 = Palette.Bg,
	BorderSizePixel = 0,
	Parent = SG,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("UIStroke", { Color = Palette.Accent, Transparency = 0.5, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	},
})

local Header = New("Frame", {
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 0, 46),
	Parent = Root,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 14) }),
		New("Frame", {
			BackgroundColor3 = Palette.Card,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.new(1, 0, 0.5, 0),
		}),
	},
})

New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 16, 0, 0),
	Size = UDim2.new(0, 220, 1, 0),
	Font = Enum.Font.FredokaOne,
	Text = CONFIG.Name,
	TextColor3 = Palette.Text,
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = Header,
	Children = { Gradient(Palette.AccentLight, Palette.Accent, 90) },
})
New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 16, 0, 26),
	Size = UDim2.new(0, 220, 0, 12),
	Font = Enum.Font.Gotham,
	Text = CONFIG.Game .. " · " .. CONFIG.Version,
	TextColor3 = Palette.SubText,
	TextSize = 8,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = Header,
})

local CloseBtn = New("TextButton", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.5, 0),
	Size = UDim2.new(0, 22, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "×",
	TextColor3 = Palette.SubText,
	TextSize = 18,
	Parent = Header,
})
CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, { TextColor3 = Palette.Red }, 0.1) end)
CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, { TextColor3 = Palette.SubText }, 0.1) end)

-- drag
local dragging, dragInput, dragStart, startPos
Header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Root.Position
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
		Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- sidebar
local Sidebar = New("Frame", {
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 10, 0, 56),
	Size = UDim2.new(0, 132, 0, H - 66 - 92),
	Parent = Root,
	Children = { New("UICorner", { CornerRadius = UDim.new(0, 10) }) },
})
local Content = New("Frame", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 152, 0, 56),
	Size = UDim2.new(1, -162, 0, H - 66 - 92),
	Parent = Root,
})

local Tabs = {}
local CurrentTab
local tabY = 8
local function SwitchTab(name)
	CurrentTab = name
	for tabName, data in pairs(Tabs) do
		data.Button.BackgroundColor3 = tabName == name and Palette.Card2 or Palette.Card
		data.Button.TextColor3 = tabName == name and Palette.AccentLight or Palette.SubText
		data.Page.Visible = tabName == name
	end
end

local function CreateTab(name)
	local btn = New("TextButton", {
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 8, 0, tabY),
		Size = UDim2.new(1, -16, 0, 32),
		AutoButtonColor = false,
		Text = "",
		Parent = Sidebar,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(0, 7) }),
			New("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -10, 1, 0),
				Font = Enum.Font.GothamBold,
				Text = name,
				TextColor3 = Palette.SubText,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		},
	})
	tabY = tabY + 38
	local page = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Palette.Accent,
		BorderSizePixel = 0,
		Visible = false,
		Parent = Content,
	})
	New("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, page)
	New("UIPadding", { PaddingTop = UDim.new(0, 2) }, page)
	Tabs[name] = { Button = btn, Page = page }
	btn.MouseButton1Click:Connect(function() SwitchTab(name) end)
	return page
end

local function Section(parent, title)
	local frame = New("Frame", {
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 34),
		Parent = parent,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", { Color = Palette.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			New("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -20, 1, 0),
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = Palette.AccentLight,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		},
	})
	local body = New("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = parent,
		Children = {
			New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		},
	})
	return body
end

local Toggles = {}
local function Toggle(parent, text, default, callback)
	local state = default
	local row = New("Frame", {
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 30),
		Parent = parent,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(0, 6) }),
			New("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -60, 1, 0),
				Font = Enum.Font.Gotham,
				Text = text,
				TextColor3 = Palette.Text,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		},
	})
	local switch = New("Frame", {
		BackgroundColor3 = state and Palette.Accent or Palette.Card2,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, 32, 0, 16),
		Parent = row,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			New("UIStroke", { Color = Palette.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		},
	})
	local knob = New("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, state and 18 or 2, 0.5, 0),
		Size = UDim2.new(0, 12, 0, 12),
		Parent = switch,
		Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
	})
	local click = New("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		Parent = row,
	})
	local function set(v)
		state = v
		Tween(switch, { BackgroundColor3 = state and Palette.Accent or Palette.Card2 }, 0.12)
		Tween(knob, { Position = UDim2.new(0, state and 18 or 2, 0.5, 0) }, 0.12)
		if callback then callback(state) end
	end
	click.MouseButton1Click:Connect(function() set(not state) end)
	Toggles[text] = { Set = set, Get = function() return state end }
	return row
end

local function Button(parent, text, callback)
	local btn = New("TextButton", {
		BackgroundColor3 = Palette.Card2,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 28),
		AutoButtonColor = false,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextColor3 = Palette.Text,
		TextSize = 10,
		Parent = parent,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(0, 6) }),
			New("UIStroke", { Color = Palette.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		},
	})
	btn.MouseEnter:Connect(function() Tween(btn, { BackgroundColor3 = Color3.fromRGB(28, 28, 34) }, 0.1) end)
	btn.MouseLeave:Connect(function() Tween(btn, { BackgroundColor3 = Palette.Card2 }, 0.12) end)
	btn.MouseButton1Click:Connect(function() if callback then callback() end end)
	return btn
end

local function Dropdown(parent, text, options, defaultIndex, callback)
	local index = defaultIndex or 1
	local row = New("Frame", {
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 30),
		Parent = parent,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(0, 6) }),
			New("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -60, 1, 0),
				Font = Enum.Font.Gotham,
				Text = text,
				TextColor3 = Palette.Text,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		},
	})
	local valueBtn = New("TextButton", {
		BackgroundColor3 = Palette.Card2,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, 110, 0, 20),
		AutoButtonColor = false,
		Text = tostring(options[index]),
		Font = Enum.Font.GothamBold,
		TextColor3 = Palette.AccentLight,
		TextSize = 9,
		Parent = row,
		Children = { New("UICorner", { CornerRadius = UDim.new(0, 4) }) },
	})
	valueBtn.MouseButton1Click:Connect(function()
		index = index % #options + 1
		valueBtn.Text = tostring(options[index])
		if callback then callback(options[index], index) end
	end)
	return {
		Row = row,
		Get = function() return options[index], index end,
		SetOptions = function(list)
			options = list
			index = 1
			valueBtn.Text = tostring(options[index])
			if callback then callback(options[index], index) end
		end,
	}
end

local function Slider(parent, text, min, max, default, callback)
	local value = default
	local row = New("Frame", {
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 46),
		Parent = parent,
		Children = { New("UICorner", { CornerRadius = UDim.new(0, 6) }) },
	})
	New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 0, 4),
		Size = UDim2.new(1, -80, 0, 14),
		Font = Enum.Font.Gotham,
		Text = text,
		TextColor3 = Palette.Text,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local valueLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -70, 0, 4),
		Size = UDim2.new(0, 60, 0, 14),
		Font = Enum.Font.GothamBold,
		Text = tostring(default),
		TextColor3 = Palette.AccentLight,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	local trackBg = New("Frame", {
		BackgroundColor3 = Palette.Card2,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 10, 0, 30),
		Size = UDim2.new(1, -20, 0, 5),
		Parent = row,
		Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
	})
	local fill = New("Frame", {
		BackgroundColor3 = Palette.Accent,
		BorderSizePixel = 0,
		Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
		Parent = trackBg,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Gradient(Palette.AccentLight, Palette.Accent, 0),
		},
	})
	local knob = New("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0),
		Size = UDim2.new(0, 10, 0, 10),
		Parent = trackBg,
		Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
	})
	local hit = New("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 22),
		Size = UDim2.new(1, 0, 0, 20),
		Text = "",
		Parent = row,
	})
	local function setValue(v)
		value = math.clamp(v, min, max)
		local alpha = (value - min) / (max - min)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		valueLabel.Text = tostring(math.floor(value))
		if callback then callback(value) end
	end
	hit.MouseButton1Down:Connect(function()
		local dragging = true
		local conn
		conn = UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local rel = (input.Position.X - trackBg.AbsolutePosition.X) / trackBg.AbsoluteSize.X
				setValue(min + rel * (max - min))
			end
		end)
		UserInputService.InputEnded:Connect(function()
			dragging = false
			if conn then conn:Disconnect() end
		end)
		local rel = (Mouse.X - trackBg.AbsolutePosition.X) / trackBg.AbsoluteSize.X
		setValue(min + rel * (max - min))
	end)
	return { Set = setValue, Get = function() return value end }
end

-- build tabs -------------------------------------------------------------------
local mainPage = CreateTab("Main")
local farmPage = CreateTab("Farm")
local travelPage = CreateTab("Travel")
local miscPage = CreateTab("Misc")
local settingsPage = CreateTab("Settings")

-- main: profile + telemetry like the original app
do
	local profile = New("Frame", {
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 120),
		Parent = mainPage,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", { Color = Palette.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		},
	})
	local ring = New("Frame", {
		BackgroundColor3 = Palette.AccentDark,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 0, 14),
		Size = UDim2.new(0, 54, 0, 54),
		Parent = profile,
		Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
	})
	local avatar = New("ImageLabel", {
		BackgroundColor3 = Palette.Card2,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 48, 0, 48),
		Parent = ring,
		Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) },
	})
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and img then avatar.Image = img end
	end)
	New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 76, 0, 18),
		Size = UDim2.new(1, -88, 0, 16),
		Font = Enum.Font.GothamBold,
		Text = LocalPlayer.DisplayName,
		TextColor3 = Palette.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = profile,
	})
	New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 76, 0, 36),
		Size = UDim2.new(1, -88, 0, 12),
		Font = Enum.Font.Gotham,
		Text = "@" .. LocalPlayer.Name .. "  ·  UID " .. tostring(LocalPlayer.UserId),
		TextColor3 = Palette.SubText,
		TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = profile,
	})
	New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 76, 0, 54),
		Size = UDim2.new(1, -88, 0, 12),
		Font = Enum.Font.GothamBold,
		Text = "Level " .. tostring(GetLevel()) .. "  ·  Tomdz",
		TextColor3 = Palette.AccentLight,
		TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = profile,
	})

	local telemetry = New("Frame", {
		BackgroundColor3 = Palette.Card,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 92),
		Parent = mainPage,
		Children = {
			New("UICorner", { CornerRadius = UDim.new(0, 8) }),
			New("UIStroke", { Color = Palette.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		},
	})
	New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 0, 6),
		Size = UDim2.new(1, -20, 0, 12),
		Font = Enum.Font.GothamBold,
		Text = "System Telemetry",
		TextColor3 = Palette.AccentLight,
		TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = telemetry,
	})
	local fpsLabel, pingLabel, uptimeLabel, playersLabel
	local function cell(x, y, caption)
		New("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, x, 0, y),
			Size = UDim2.new(0, 110, 0, 10),
			Font = Enum.Font.Gotham,
			Text = caption,
			TextColor3 = Palette.SubText,
			TextSize = 8,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = telemetry,
		})
		return New("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, x, 0, y + 10),
			Size = UDim2.new(0, 110, 0, 14),
			Font = Enum.Font.GothamBold,
			Text = "-",
			TextColor3 = Palette.Green,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = telemetry,
		})
	end
	fpsLabel = cell(10, 24, "FPS")
	pingLabel = cell(130, 24, "Network Ping")
	uptimeLabel = cell(10, 54, "Uptime")
	playersLabel = cell(130, 54, "Players")

	local frames, last = 0, os.clock()
	RunService.RenderStepped:Connect(function()
		frames = frames + 1
		local now = os.clock()
		if now - last >= 1 then
			fpsLabel.Text = tostring(frames) .. " FPS"
			frames, last = 0, now
		end
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			pcall(function()
				local stats = game:GetService("Stats")
				pingLabel.Text = tostring(math.floor(stats.Network.ServerStatsItem["Data Ping"]:GetValue())) .. " ms"
			end)
			local secs = os.time() - startTime
			uptimeLabel.Text = string.format("%02d:%02d:%02d", math.floor(secs / 3600), math.floor((secs % 3600) / 60), secs % 60)
			playersLabel.Text = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)
		end
	end)

	Button(mainPage, "Copy Discord", function()
		pcall(function() (setclipboard or toclipboard)(CONFIG.Discord) end)
		Notify("Tomdz", "Discord link copied.")
	end)
	Button(mainPage, "Rejoin", function()
		pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer) end)
	end)
end

-- farm tab
do
	local body = Section(farmPage, "Farm")
	Toggle(body, "Auto Farm Level", State.AutoFarm, function(v) State.AutoFarm = v end)
	Toggle(body, "Auto Stats", State.AutoStats, function(v) State.AutoStats = v end)
	Dropdown(body, "Stat", { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, 1, function(v) State.Stat = v end)
	Toggle(body, "Fast Attack", State.FastAttack, function(v) State.FastAttack = v end)
	Toggle(body, "Kill Aura", State.KillAura, function(v) State.KillAura = v end)
	Slider(body, "Aura Range", 20, 200, State.AuraRange, function(v) State.AuraRange = v end)
	Toggle(body, "Auto Chest", State.AutoChest, function(v) State.AutoChest = v end)

	local playerBody = Section(farmPage, "Player")
	Slider(playerBody, "Walk Speed", 16, 200, State.WalkSpeed, function(v) State.WalkSpeed = v; ApplyMods() end)
	Slider(playerBody, "Jump Power", 50, 200, State.JumpPower, function(v) State.JumpPower = v; ApplyMods() end)
	Toggle(playerBody, "Infinite Jump", State.InfiniteJump, function(v) State.InfiniteJump = v end)
	Toggle(playerBody, "Anti AFK", State.AntiAFK, function(v) State.AntiAFK = v end)
end

-- travel tab
do
	local body = Section(travelPage, "Teleport")
	local sea = "Sea 1"
	local island = "Jungle"
	local function islandList(s)
		local list = {}
		for name in pairs(ISLANDS[s] or {}) do table.insert(list, name) end
		table.sort(list)
		return list
	end
	local islandDD
	Dropdown(body, "Sea", { "Sea 1", "Sea 2", "Sea 3" }, 1, function(v)
		sea = v
		if islandDD then islandDD.SetOptions(islandList(sea)) end
	end)
	islandDD = Dropdown(body, "Island", islandList(sea), 1, function(v) island = v end)
	Button(body, "Teleport", function()
		local cf = ISLANDS[sea] and ISLANDS[sea][island]
		if cf then
			Teleport(cf)
			Notify("Tomdz", "Teleported to " .. island)
		else
			Notify("Tomdz", "Island not found.")
		end
	end)
	Button(body, "Teleport to Quest Mob", function()
		local quest = QuestForLevel(GetLevel())
		local mob = quest and FindMob(quest.Mob)
		if mob then
			Teleport(mob.HumanoidRootPart.CFrame * CFrame.new(0, 6, 2))
		else
			Notify("Tomdz", "No mob found for your level.")
		end
	end)
end

-- misc tab
do
	local body = Section(miscPage, "Detection")
	Toggle(body, "Fruit ESP", State.FruitESP, function(v)
		State.FruitESP = v
		if v then
			for _, obj in ipairs(workspace:GetChildren()) do
				if obj:IsA("Tool") and IsFruit(obj.Name) then EspFruit(obj) end
			end
		end
	end)
	Toggle(body, "Fruit Notifier", State.FruitNotify, function(v) State.FruitNotify = v end)
	Toggle(body, "Sea Event Notifier", State.SeaNotify, function(v) State.SeaNotify = v end)
end

-- settings tab
do
	local body = Section(settingsPage, "About")
	New("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Font = Enum.Font.GothamBold,
		Text = "Tomdz · " .. CONFIG.Version,
		TextColor3 = Palette.Text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = body,
	})
	New("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Font = Enum.Font.Gotham,
		Text = "Built on the free Quantum Onyx data.",
		TextColor3 = Palette.SubText,
		TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = body,
	})
	Button(body, "Copy Discord", function()
		pcall(function() (setclipboard or toclipboard)(CONFIG.Discord) end)
		Notify("Tomdz", "Discord link copied.")
	end)
	Button(body, "Stop All Features", function()
		for _, t in pairs(Toggles) do t.Set(false) end
		Notify("Tomdz", "All features stopped.")
	end)
	Button(body, "Unload", function()
		SG:Destroy()
	end)
end

local ConsoleFrame = New("Frame", {
	BackgroundColor3 = Palette.Card,
	BorderSizePixel = 0,
	Position = UDim2.new(0, 10, 1, -88),
	Size = UDim2.new(1, -20, 0, 78),
	Parent = Root,
	Children = {
		New("UICorner", { CornerRadius = UDim.new(0, 10) }),
		New("UIStroke", { Color = Palette.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		New("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 10, 0, 4),
			Size = UDim2.new(1, -20, 0, 10),
			Font = Enum.Font.GothamBold,
			Text = "Console",
			TextColor3 = Palette.AccentLight,
			TextSize = 8,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
	},
})
LogLabel = New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 10, 0, 16),
	Size = UDim2.new(1, -20, 1, -20),
	Font = Enum.Font.Code,
	Text = table.concat(LogLines, "\n"),
	TextColor3 = Palette.SubText,
	TextSize = 9,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = ConsoleFrame,
})

-- open first tab
SwitchTab("Main")
Notify("Tomdz", "Loaded. " .. CONFIG.Game .. " " .. CONFIG.Version)
