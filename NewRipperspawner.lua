--[[ __ __ _ _ ______ _ _ _ _____ __ _____ \ \ / / (_) ( ) | ____| | | (_) | / ____| \ \ / /__ \ \ \ / / _ _ __ ___ ___ _|/ ___ | |__ _ __ | |_ _| |_ _ _ | (___ _ __ __ ___ ___ __ ___ _ __ \ \ / / ) | \ \/ / | | | '_ \| \ \/ / | | | / __| | __| | '_ \| __| | __| | | | \___ \| '_ \ / _` \ \ /\ / / '_ \ / _ \ '__| \ \/ / / / \ /| |_| | | | | |> <| |_| | \__ \ | |____| | | | |_| | |_| |_| | ____) | |_) | (_| |\ V V /| | | | __/ | \ / / /_ \/ \__, |_| |_|_/_/\_\\__,_| |___/ |______|_| |_|\__|_|\__|\__, | |_____/| .__/ \__,_| \_/\_/ |_| |_|\___|_| \/ |____| __/ | __/ | | | |___/ |___/ |_| ]]--
-- ks

if getgenv().RipperSpawnerBla then return getgenv().RipperSpawnerBla end
-- jxbbbvv
loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Functions.lua"))()
local stopHitbox = false

-- \\ Services // --
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RealRunService = game:GetService("RunService")
local RealTweenService = game:GetService("TweenService")
local realTask = task

local Cease = {
	active = false,
	gen = 0,
	tracked = {},      -- [Instance] = true : đồ do script tạo
	saved = {},        -- [Instance] = {prop, value}
	physics = {},      -- [BasePart] = {linear, angular}
	tweens = {},       -- tween của script
	pausedTweens = {},
	shakers = {},      -- CameraShaker tự tạo
	shakes = {},       -- [shakeInstance] = magnitude gốc (false = chưa lưu)
}

function Cease.IsOn()
	return Cease.active or getgenv().CeaseStop == true
end

function Cease.Gate()
	while Cease.IsOn() do realTask.wait() end
end

-- thời gian bị dừng KHÔNG được tính vào thời gian chờ
function Cease.Wait(t)
	t = t or 0
	local total = 0
	repeat
		local dt = realTask.wait()
		if not Cease.IsOn() then total += dt end
	until total >= t and not Cease.IsOn()
	return total
end

function Cease.Delay(t, fn, ...)
	return realTask.spawn(function(...)
		Cease.Wait(t)
		fn(...)
	end, ...)
end

function Cease.Track(inst)
	if not inst or Cease.tracked[inst] then return inst end
	Cease.tracked[inst] = true
	inst.Destroying:Once(function()
		Cease.tracked[inst] = nil
	end)
	return inst
end

local function RegisterTween(tw)
	Cease.tweens[tw] = true
	tw.Completed:Once(function()
		Cease.tweens[tw] = nil
	end)
end

local function Freeze()
	Cease.active = true
	Cease.gen += 1

	for tw in pairs(Cease.tweens) do
		if tw.PlaybackState == Enum.PlaybackState.Playing then
			tw:Pause()
			Cease.pausedTweens[tw] = true
		end
	end

	local info = TweenInfo.new(0.5, Enum.EasingStyle.Linear)

	for root in pairs(Cease.tracked) do
		local list = root:GetDescendants()
		table.insert(list, root)

		for _, v in ipairs(list) do
			local prop = (v:IsA("Sound") and "PlaybackSpeed")
				or (v:IsA("ParticleEmitter") and "TimeScale")

			if prop then
				-- chỉ lưu 1 lần, tránh lưu nhầm số 0 khi bật/tắt liên tục
				if not Cease.saved[v] then
					Cease.saved[v] = {prop, v[prop]}
				end
				RealTweenService:Create(v, info, {[prop] = 0}):Play()
			elseif v:IsA("BasePart") and not v.Anchored then
				Cease.physics[v] = {v.AssemblyLinearVelocity, v.AssemblyAngularVelocity}
				v.Anchored = true
			end
		end
	end

	for s in pairs(Cease.shakers) do
		s:Stop()
	end

	for shake, mag in pairs(Cease.shakes) do
		if not mag then Cease.shakes[shake] = shake.Magnitude end
		shake.Magnitude = 0
	end
end

local function Unfreeze()
	Cease.gen += 1
	local gen = Cease.gen
	local info = TweenInfo.new(0.8, Enum.EasingStyle.Linear)

	for v, data in pairs(Cease.saved) do
		if v.Parent then
			RealTweenService:Create(v, info, {[data[1]] = data[2]}):Play()
		end
	end

	realTask.wait(0.8)
	-- bị bật CeaseStop lại trong lúc đang khôi phục thì bỏ qua
	if gen ~= Cease.gen or getgenv().CeaseStop == true then return end

	for part, vel in pairs(Cease.physics) do
		if part.Parent then
			part.Anchored = false
			part.AssemblyLinearVelocity = vel[1]
			part.AssemblyAngularVelocity = vel[2]
		end
	end

	for s in pairs(Cease.shakers) do
		s:Start()
	end

	for shake, mag in pairs(Cease.shakes) do
		if mag then
			shake.Magnitude = mag
			Cease.shakes[shake] = false
		end
	end

	for tw in pairs(Cease.pausedTweens) do
		RegisterTween(tw)
		tw:Play()
	end

	table.clear(Cease.saved)
	table.clear(Cease.physics)
	table.clear(Cease.pausedTweens)
	Cease.active = false
end

local wanted = false
RealRunService.Heartbeat:Connect(function()
	local now = getgenv().CeaseStop == true
	if now == wanted then return end
	wanted = now
	if now then
		Freeze()
	else
		realTask.spawn(Unfreeze)
	end
end)

-- ===== Bọc task / RunService / TweenService =====
-- Code cũ giữ nguyên nhưng tự động đứng lại khi CeaseStop = true
local task = {
	wait = Cease.Wait,
	delay = Cease.Delay,
	spawn = realTask.spawn,
	defer = realTask.defer,
}

local function WrapSignal(signal)
	return {
		Connect = function(_, fn)
			return signal:Connect(function(...)
				if not Cease.IsOn() then fn(...) end
			end)
		end,
		Wait = function()
			while true do
				local a, b = signal:Wait()
				if not Cease.IsOn() then return a, b end
			end
		end,
	}
end

local RunService = {
	Stepped = WrapSignal(RealRunService.Stepped),
	Heartbeat = WrapSignal(RealRunService.Heartbeat),
	RenderStepped = WrapSignal(RealRunService.RenderStepped),
}

local TweenService = {
	Create = function(_, ...)
		local tw = RealTweenService:Create(...)
		RegisterTween(tw)
		return tw
	end,
}

-- ===== SYNC NGẪU NHIÊN (https://hc-sync.onrender.com) =====
local Sync = { SERVER = "https://hc-sync.onrender.com", TIMEOUT = 6 }
do
	local HttpService = game:GetService("HttpService")
	local JOB = game.JobId ~= "" and game.JobId or "studio"

	local function Hash(text)
		local h = 7
		for i = 1, #text do
			h = (h * 31 + string.byte(text, i)) % 2147483647
		end
		return h
	end

	-- cùng seed + cùng nhãn => cùng kết quả trên mọi máy, không phụ thuộc thứ tự gọi
	function Sync.Rng(seed, label)
		return Random.new(((seed or Hash(JOB)) + Hash(label)) % 2147483647)
	end

	function Sync.PosKey(v)
		return string.format("%.0f,%.0f,%.0f", v.X, v.Y, v.Z)
	end

	-- thứ tự GetChildren có thể khác nhau giữa các máy nên phải sắp xếp theo vị trí
	function Sync.Sort(list)
		table.sort(list, function(a, b)
			local p, q = a:GetPivot().Position, b:GetPivot().Position
			if p.X ~= q.X then return p.X < q.X end
			if p.Y ~= q.Y then return p.Y < q.Y end
			return p.Z < q.Z
		end)
		return list
	end

	-- lấy seed chung; server cũng thả mọi máy cùng lúc (~1.5s)
	function Sync.Seed(key)
		local url = Sync.SERVER .. "/m/sync?room=" .. HttpService:UrlEncode(JOB)
			.. "&key=" .. HttpService:UrlEncode(key)
			.. "&n=" .. HttpService:GenerateGUID(false)
		local done, seed = false, nil

		realTask.spawn(function()
			local ok, data = pcall(function()
				return HttpService:JSONDecode(game:HttpGet(url))
			end)
			if ok and type(data) == "table" then seed = data.seed end
			done = true
		end)

		local start = os.clock()
		while not done and os.clock() - start < Sync.TIMEOUT do
			realTask.wait()
		end

		if not seed then
			warn("[Sync] Không lấy được seed từ server, dùng seed dự phòng theo JobId")
			seed = Hash(JOB .. "|" .. key)
		end
		return seed
	end
end

local function GetGitSound(url, name)
	if not isfile(name .. ".mp3") then
		writefile(name .. ".mp3", game:HttpGet(url))
	end

	local snd = Instance.new("Sound")
	snd.SoundId = (getcustomasset or getsynasset)(name .. ".mp3")
	Cease.Track(snd)
	Cease.Gate()
	return snd
end





-- \\ Variables // --
local ROOT = "https://github.com/RegularVynixu/DOORS-Entity-Spawner-V2/raw/main"
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character.PrimaryPart or Character:FindFirstChildWhichIsA("BasePart", true)
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera
local Remotes = ReplicatedStorage:WaitForChild("RemotesFolder") :: Folder
local GameStats = ReplicatedStorage:WaitForChild("GameStats") :: Folder
local CurrentRooms = workspace:WaitForChild("CurrentRooms") :: Folder
local LatestRoom = ReplicatedStorage.GameData.LatestRoom
local Assets = {
	Repentance = LoadCustomInstance(ROOT.."/Assets/Repentance.rbxm"),
	Earthquake = LoadCustomInstance(ROOT.."/Assets/Earthquake.rbxm")
}

local Modules = {
	Module_Events = require(ReplicatedStorage.ModulesClient.Module_Events :: ModuleScript),
	Main_Game = require(PlayerGui.MainUI.Initiator.Main_Game :: ModuleScript)
}

local Storage = {
	Ambient = {},
	DeathTypes = {
		["Yellow"] = {"yellow", "curious"},
		["Blue"] = {"blue", "guiding"}
	}
}

local CONST = {
	BASE_ENTITY_SPEED = 65,
	ATTR = {
		ENTITY = {
			Running = false,
			CustomEntity = true,
			Paused = false,
			BeingBanished = false,
			Despawning = false,
			Damage = true,
			LastEnteredRoom = -1
		},
		PLAYER = {
			SpawnProtection = 5
		}
	},
	DEFAULT = {
		CONFIG = {
			Entity = {
				Name = "Template Entity",
				Asset = "https://github.com/RegularVynixu/Utilities/raw/refs/heads/main/Doors/Entity%20Spawner/Assets/Entities/Rush.rbxm",
				HeightOffset = 0
			},
			Movement = {
				Speed = 100,
				Delay = 2,
				Reversed = false
			},
			Damage = {
				Enabled = true,
				Range = 40,
				Amount = 125,
				IgnoreHiding = false
			},
			Rebounding = {
				Enabled = true,
				Type = "Ambush", -- "Blitz"
				Min = 2,
				Max = 4,
				Delay = 2
			},
			Lights = {
				Flicker = {
					Enabled = true,
					Duration = 1
				},
				Shatter = true,
				Repair = false
			},
			Earthquake = {
				Enabled = true
			},
			CameraShake = {
				Enabled = true,
				Values = {1.5, 20, 0.1, 1}, -- Magnitude, Roughness, FadeIn, FadeOut
				Range = 100
			},
			Crucifixion = {
				Type = "Curious", -- "Guiding"
				Enabled = true,
				Range = 40,
				Resist = false,
				Break = true
			},
			Death = {
				Type = "Guiding", -- "Curious"
				Hints = {"Death", "Hints", "Go", "Here"},
				Cause = ""
			}
		},
		DEBUG = {
			OnSpawned = function() end,
			OnStartMoving = function() end,
			OnReachedNode = function() end,
			OnEnterRoom = function() end,
			OnLookAt = function() end,
			OnRebounding = function() end,
			OnDespawning = function() end,
			OnDespawned = function() end,
			OnDamagePlayer = function() end,
			CrucifixionOverwrite = nil
		}
	}
}

local Module = { ActiveEntities = {} }

-- \\ Functions // --
local function CloneTable(tbl: any): any
	local new = {}
	for key, value in next, tbl do
		if typeof(value) == "table" then
			new[key] = CloneTable(value)
		else
			new[key] = value
		end
	end
	return new
end

local function ApplyConfigDefaults(tbl, defaults)
	local new = CloneTable(tbl)
	for key, value in next, defaults do
		if new[key] == nil then
			if typeof(value) == "table" then
				new[key] = CloneTable(value)
			else
				new[key] = value
			end
		elseif typeof(value) == "table" then
			if typeof(new[key]) ~= "table" then
				new[key] = {}
			end
			new[key] = ApplyConfigDefaults(new[key], value)
		end
	end
	return new
end

local function OnCharacterAdded(char: Model)
	LastRespawn = tick()
	Character = char
	Humanoid = char:WaitForChild("Humanoid")
	RootPart = char.PrimaryPart or char:FindFirstChildWhichIsA("BasePart")
	Modules.Main_Game = require(PlayerGui:WaitForChild("MainUI").Initiator.Main_Game :: ModuleScript)
end

local function GetCurrentRoom(latest: boolean): Model?
	if latest then
		return CurrentRooms:GetChildren()[#CurrentRooms:GetChildren()]
	end
	return CurrentRooms:FindFirstChild(LocalPlayer:GetAttribute("CurrentRoom"))
end

local function GetRoomAtPoint(vector3: Vector3): Model?
	local whitelist = {}
	for _, room in next, CurrentRooms:GetChildren() do
		local p = room:FindFirstChild(room.Name)
		if p then
			whitelist[#whitelist + 1] = p
		end
	end
	if #whitelist > 0 then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = whitelist
		params.CollisionGroup = "BaseCheck"
		local result = workspace:Raycast(vector3, Vector3.new(0, -100, 0), params)
		if result then
			for _, room in next, CurrentRooms:GetChildren() do
				if result.Instance.Parent == room then
					return room
				end
			end
		end
	end
	return nil
end

local function FixRoomLights(room: Model, seed: number?)
	local roomEntrance = room:FindFirstChild("RoomEntrance")
	if not roomEntrance then return end
	
	for _, c in next, Camera:GetChildren() do
		if c.Name == "Piece" then
			c:Destroy()
		end
	end
	
	Modules.Module_Events.toggle(room, true, Storage.Ambient[room])
	
	local stuff = {}
	for _, d in next, room:GetDescendants() do
		if d:IsA("Model") and (d.Name == "LightStand" or d.Name == "Chandelier") then
			table.insert(stuff, d)
		end
	end
	
	for _, v in next, stuff do
		if v:GetAttribute("Shattered") then
			local random = Sync.Rng(seed, "light|" .. Sync.PosKey(v:GetPivot().Position))
			local r1 = random:NextInteger(-10, 10) / 50
			local r2 = random:NextInteger(5, 20) / 100
			
			task.delay((roomEntrance.Position - v.PrimaryPart.Position).Magnitude / 150 + r1, function()
				local neon = v:FindFirstChild("Neon", true)
				for _, d in next, v:GetDescendants() do
					if d:IsA("Light") then
						TweenService:Create(d, TweenInfo.new(r2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
							Brightness = d:GetAttribute("OGBrightness")
						}):Play()
					elseif d:IsA("Sound") then
						TweenService:Create(d, TweenInfo.new(r2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
							Volume = d:GetAttribute("OGVolume")
						}):Play()
					end
				end
				if neon then
					neon.Transparency = 0.9
					neon.Material = Enum.Material.Neon
					TweenService:Create(neon, TweenInfo.new(r2, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
						Transparency = 0.2
					}):Play()
					task.wait(r2)
				end
				v:SetAttribute("Shattered", nil)
			end)
		end
	end
end

local function PlayerHasItemEquipped(name: string): (boolean, Tool?)
	local tool = Character:FindFirstChildOfClass("Tool")
	if tool and tool.Name == name then
		return true, tool
	end
	return false, nil
end

local function CrucifixEntity(entity: any, tool: Tool)
	local model = entity.Model
	local config = entity.Config
	local resist = config.Crucifixion.Resist
	local toolPivot = tool:GetPivot()
	local entityPivot = model:GetPivot()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {Character, model}
	local result = workspace:Raycast(entityPivot.Position, Vector3.new(0, -1000, 0), params)
	if not result then return end
	
	model:SetAttribute("BeingBanished", true)
	local repentance = Assets.Repentance:Clone()
	local crucifix = repentance.Crucifix
	local pentagram = repentance.Pentagram
	local entityPart = repentance.Entity
	local sound = (config.Crucifixion.Resist and crucifix.SoundFail or crucifix.Sound)
	local shaker = Modules.Main_Game.camShaker:StartShake(5, 20, 2, Vector3.new())
	Cease.shakes[shaker] = false
	
	local function waitUntil(t: number)
		repeat RunService.RenderStepped:Wait() until sound.TimePosition >= t
	end
	
	local function fadeOut()
		for _, c in next, pentagram:GetChildren() do
			if c.Name == "BeamFlat" then
				task.delay(c:GetAttribute("Delay"), function()
					TweenService:Create(c, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
						Brightness = 0
					}):Play()
				end)
			end
		end
	end
	
	repentance:PivotTo(CFrame.new(result.Position))
	crucifix.CFrame = toolPivot
	repentance.Entity.CFrame = entityPivot
	crucifix.BodyPosition.Position = (RootPart.CFrame * CFrame.new(0.5, 3, -6)).Position
	repentance.Parent = workspace
	Cease.Track(repentance)
	sound:Play()
	
	task.spawn(function()
		while model.Parent and repentance.Parent do
			model:PivotTo(entityPart.CFrame)
			task.wait()
		end
		model:Destroy()
	end)
	
	TweenService:Create(pentagram.Circle, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), { CFrame = pentagram.Circle.CFrame - Vector3.new(0, 25, 0) }):Play()
	TweenService:Create(crucifix.BodyAngularVelocity, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { AngularVelocity = Vector3.new(0, 40, 0) }):Play()
	task.delay(2, pentagram.Circle.Destroy, pentagram.Circle)
	
	task.spawn(function()
		waitUntil(2.625)
		TweenService:Create(pentagram.Base.LightAttach.LightBright, TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut), {
			Brightness = 5,
			Range = 40
		}):Play()
		TweenService:Create(crucifix.Light, TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut), {
			Brightness = 11.25,
			Range = 30
		}):Play()
		task.wait(1.5)
		TweenService:Create(pentagram.Base.LightAttach.LightBright, TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut), {
			Brightness = 0,
			Range = 0
		}):Play()
		TweenService:Create(crucifix.Light, TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut), {
			Brightness = 0,
			Range = 0
		}):Play()
		if resist == false then
			TweenService:Create(crucifix.Light, TweenInfo.new(1, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut), { Brightness = 15, Range = 40 }):Play()
			shaker:StartFadeOut(3)
			fadeOut()
			TweenService:Create(crucifix.BodyAngularVelocity, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { AngularVelocity = Vector3.new() }):Play()
		end
	end)
	
	if resist == false then
		waitUntil(2)
		TweenService:Create(entityPart, TweenInfo.new(3, Enum.EasingStyle.Back, Enum.EasingDirection.In), { CFrame = repentance.Entity.CFrame - Vector3.new(0, 25, 0) }):Play()
		for _, v in next, model:GetDescendants() do
			if v:IsA("Sound") and not v:GetAttribute("VolumeIgnore") then
				TweenService:Create(v, TweenInfo.new(3, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Volume = 0 }):Play()
			end
		end
		waitUntil(6.75)
	else
		waitUntil(4)
		TweenService:Create(crucifix.BodyAngularVelocity, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { AngularVelocity = Vector3.new() }):Play()
		TweenService:Create(pentagram.Base.LightAttach.LightBright, TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut), { Brightness = 0, Range = 0, Color = Color3.fromRGB(255, 116, 130) }):Play()
		TweenService:Create(crucifix.Light, TweenInfo.new(1.5, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut), { Brightness = 0, Range = 0, Color = Color3.fromRGB(255, 116, 130) }):Play()
		shaker:StartFadeOut(3)
		
		task.spawn(function()
			local color = Instance.new("Color3Value")
			color.Value = Color3.fromRGB(137, 207, 255)
			local tween = TweenService:Create(color, TweenInfo.new(0.5, Enum.EasingStyle.Sine), { Value = Color3.fromRGB(255, 116, 130) })
			tween:Play()
			while tween.PlaybackState ~= Enum.PlaybackState.Completed
				and tween.PlaybackState ~= Enum.PlaybackState.Cancelled do
				for _, d in next, repentance:GetDescendants() do
					if d.ClassName == "Beam" then
						d.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, color.Value), ColorSequenceKeypoint.new(1, color.Value)}
					elseif d.Name == "Crucifix" then
						d.Color = color.Value
					end
				end
				task.wait()
			end
		end)
		waitUntil(9.625)
	end
	
	TweenService:Create(repentance.Crucifix, TweenInfo.new(1), { Size = repentance.Crucifix.Size * 3, Transparency = 1 }):Play()
	TweenService:Create(repentance.Pentagram.Base.LightAttach.LightBright, TweenInfo.new(1), { Brightness = 0, Range = 0 }):Play()
	TweenService:Create(repentance.Crucifix.Light, TweenInfo.new(1), { Brightness = 0, Range = 0 }):Play()
	
	if not resist then
		repentance.Crucifix.ExplodeParticle:Emit(Sync.Rng(model:GetAttribute("SyncSeed"), "crucifix|" .. LatestRoom.Value):NextInteger(20, 30))
		Modules.Main_Game.camShaker:ShakeOnce(7.5, 7.5, 0.25, 1.5)
	else
		model:SetAttribute("BeingBanished", false)
		model:SetAttribute("Paused", false)
		fadeOut()
	end
	task.delay(5, repentance.Destroy, repentance)
end

local function IsPlayerProtected(): boolean
	return (tick() - LastRespawn) <= LocalPlayer:GetAttribute("SpawnProtection")
end

local function DamagePlayer(entity: any)
	if Humanoid.Health <= 0 or IsPlayerProtected() then return end
	
	local config = entity.Config
	local newHealth = math.clamp(Humanoid.Health - config.Damage.Amount, 0, Humanoid.MaxHealth)
	Humanoid.Health = newHealth
	task.spawn(entity.RunCallback, entity, "OnDamagePlayer", newHealth)
	
	if newHealth == 0 then
		if #config.Death.Hints > 0 then
			PlayerGui.MainUI.Death:GetPropertyChangedSignal("Visible"):Wait()
			Cease.Gate()
			local colour
			for name, values in next, Storage.DeathTypes do
				if table.find(values, config.Death.Type:lower()) then
					colour = name
				end
			end
			if not colour then
				for _, c in next, PlayerGui.MainUI.Initiator.Main_Game.Health.Music:GetChildren() do
					if c.Name:lower() == config.Death.Type:lower() then
						colour = c.Name
					end
				end
			end
			if not colour then colour = "Blue" end
			if firesignal then
				firesignal(Remotes.DeathHint.OnClientEvent, config.Death.Hints, colour)
			end
		end
		local cause = config.Death.Cause
		if typeof(cause) == "string" and cause ~= "" then
			GameStats["Player_".. LocalPlayer.Name].Total.DeathCause.Value = cause
		end
	end
end

local function GetNodesFromRoom(room: Model, reversed: boolean): { BasePart }
	local nodes = {}
	local roomEntrance = room:FindFirstChild("RoomEntrance")
	if roomEntrance then
		local n = roomEntrance:Clone()
		n.Name = "0"
		n.CFrame -= Vector3.new(0, 3, 0)
		nodes[1] = n
	end
	local nodesFolder = room:FindFirstChild("PathfindNodes")
	if nodesFolder then
		for _, n in next, nodesFolder:GetChildren() do
			nodes[#nodes + 1] = n
		end
	end
	local roomExit = room:FindFirstChild("RoomExit")
	if roomExit then
		local index = #nodes + 1
		local n = roomExit:Clone()
		n.Name = index
		n.CFrame -= Vector3.new(0, 3, 0)
		nodes[index] = n
	end
	table.sort(nodes, function(a: BasePart, b: BasePart)
		if reversed then
			return tonumber(a.Name) > tonumber(b.Name)
		else
			return tonumber(a.Name) < tonumber(b.Name)
		end
	end)
	return nodes
end

local function GetPathfindNodesAmbush(config: any): { BasePart }
	local pathfindNodes = {}
	local rooms = CurrentRooms:GetChildren()
	
	table.sort(rooms, function(a, b)
    return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
end)

	if config.Movement.Reversed == false then
		for i = 1, #rooms, 1 do
			local room = rooms[i]
			local roomNodes = GetNodesFromRoom(room, false)
			for _, node in next, roomNodes do
				pathfindNodes[#pathfindNodes + 1] = node
			end
		end
	else
		for i = #rooms, 1, -1 do
			local room = rooms[i]
			local roomNodes = GetNodesFromRoom(room, true)
			for _, node in next, roomNodes do
				pathfindNodes[#pathfindNodes + 1] = node
			end
		end
	end
	return pathfindNodes
end

local function GetPathfindNodesBlitz(config: any): ({BasePart}, {BasePart})
	local nodesToCurrent, nodesToEnd = {}, {}
	local currentRoomIndex = LocalPlayer:GetAttribute("CurrentRoom")
	local rooms = CurrentRooms:GetChildren()
	if config.Movement.Reversed == false then
		for _, room in next, rooms do
			local roomNodes = GetNodesFromRoom(room, false)
			local roomIndex = tonumber(room.Name)
			for _, node in next, roomNodes do
				if roomIndex <= currentRoomIndex then
					nodesToCurrent[#nodesToCurrent + 1] = node
				else
					nodesToEnd[#nodesToEnd + 1] = node
				end
			end
		end
	else
		for i = #rooms, 1, -1 do
			local room = rooms[i]
			local roomNodes = GetNodesFromRoom(room, true)
			local roomIndex = tonumber(room.Name)
			for _, node in next, roomNodes do
				if roomIndex >= currentRoomIndex then
					nodesToCurrent[#nodesToCurrent + 1] = node
				else
					nodesToEnd[#nodesToEnd + 1] = node
				end
			end
		end
	end
	return nodesToCurrent, nodesToEnd
end



local function EntityMoveTo(model: Model, cframe: CFrame, speed: number)
print("MOVETO:", model:GetAttribute("RoomExitReached"), model:GetAttribute("RipperSideroomFound"), model:GetAttribute("HitboxTriggered"))
	local reached = false
	local connection
	connection = RunService.Stepped:Connect(function(_, step)
		-- Kiểm tra nếu entity bị pause hoặc đã chạm player (bắt bằng hitbox) thì dừng di chuyển
		if model:GetAttribute("HitboxTriggered")
	or model:GetAttribute("RipperSideroomFound")
	or model:GetAttribute("RoomExitReached") then
	connection:Disconnect()
	reached = true
	return
end
		
		if not model:GetAttribute("Paused") then
			local pivot = model:GetPivot()
			local difference = (cframe.Position - pivot.Position)
			local unit = difference.Unit
			local magnitude = difference.Magnitude
			if magnitude > 0.1 then
				model:PivotTo(pivot + unit * math.min(step * speed, magnitude))
			else
				connection:Disconnect()
				reached = true
			end
		end
	end)
	repeat RunService.Stepped:Wait() until reached
end

local function Earthquake()
	Cease.Gate()
	Cease.Track(Assets.Earthquake.SoundEarthquake)
	Modules.Main_Game.camShaker:ShakeOnce(4, 12, 1, 5)
	Modules.Main_Game.camShaker:ShakeOnce(10, 2, 3, 3)
	Assets.Earthquake.SoundEarthquake:Play()
	local v5 = CollectionService:GetTagged("PartCeiling")
	local v6 = {}
	for _, v7 in v5 do
		local v8 = v7.Size.Magnitude * 0.7
		local v9 = math.clamp(v8, 0, 150)
		for _, v10 in Assets.Earthquake.Particles:GetChildren() do
			local v11 = v10:Clone()
			v11.Parent = v7
			Cease.Track(v11)
			v11:Emit(v9 / 10)
			v11.Enabled = true
			table.insert(v6, v11)
		end
	end
	task.wait(4)
	for _, v12 in v6 do
		v12.Enabled = false
	end
end

-- \\ Setup // --
for name, value in next, CONST.ATTR.PLAYER do
	LocalPlayer:SetAttribute(name, value)
end
LastRespawn = tick() - LocalPlayer:GetAttribute("SpawnProtection")
LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

-- \\ Main // --
Module.Create = function(self, config: any): any?
    local newConfig = ApplyConfigDefaults(config, CONST.DEFAULT.CONFIG)
    newConfig.Movement.Speed = CONST.BASE_ENTITY_SPEED / 100 * config.Movement.Speed

    -- Fetch entity model
    local asset = newConfig.Entity.Asset
    local success, entityModel = false, nil

    if typeof(asset) == "Instance" then
        success, entityModel = true, asset
    elseif typeof(asset) == "string" then
        success, entityModel = pcall(function()
            if asset:match("%.txt$") then
                local temp = "temp_entity.rbxmx"
                writefile(temp, game:HttpGet(asset))
                asset = temp
            end

            local instance: Instance? = LoadCustomInstance(asset)
            if typeof(instance) == "Instance" then
                if instance.ClassName ~= "Model" then
                    error(string.format(
                        debug.traceback("Entity model Instance invalid, expected Model but got '%s'"),
                        instance.ClassName
                    ))
                    return
                end
			else
				error(debug.traceback("Failed to fetch entity model."))
				return
			end
			return instance
		end)
    end
    if not (success and entityModel) then return end

    -- Entity model preparations
    local rootPart = entityModel.PrimaryPart or entityModel:FindFirstChildWhichIsA("BasePart", true)
    if not rootPart then return end

    rootPart.Anchored = true
    entityModel.PrimaryPart = rootPart
    Cease.Track(entityModel)

    local name = config.Entity.Name
    if typeof(name) == "string" and name ~= "" then
        entityModel.Name = name
    end

    for attr, val in next, CONST.ATTR.ENTITY do
        entityModel:SetAttribute(attr, val)
    end

    local c = Instance.new("Configuration")
    c.Name = "RoomsEntered"
    c.Parent = entityModel

    return {
        Model = entityModel,
        Config = newConfig,
        Debug = CloneTable(CONST.DEFAULT.DEBUG),
        SetCallback = function(self, key: string, callback: any)
            assert(typeof(key) == "string" and self.Debug[key], debug.traceback("Callback key is invalid."))
            assert(typeof(callback) == "function", debug.traceback("Callback must be a function."))
            if self.Debug[key] then
                self.Debug[key] = callback
            end
        end,
        RunCallback = function(self, key: string, ...: any?)
        	Cease.Gate()
            local callback = self.Debug[key]
            if typeof(callback) == "function" then
                local success, result = pcall(callback, ...)
                if not success then
                    error(debug.traceback(
                        string.format(
                            "Error in callback: '%s' for entity: '%s':\n%s",
                            key,
                            self.Config.Entity.Name,
                            result
                        )
                    ))
                end
            end
        end,
        IsAlive = function(self): boolean
            return self.Model and self.Model.Parent
        end,
        Pause = function(self)
            if self:IsAlive() then
                self.Model:SetAttribute("Paused", true)
            end
        end,
        Resume = function(self)
            if self:IsAlive() then
                self.ResumeFromRoomStart = true
                self.Model:SetAttribute("Paused", false)
            end
        end,
        Run = function(self, copyEntity: boolean)
            Module:Run(self, copyEntity)
        end,
        Despawn = function(self)
            if self:IsAlive() then
                self.Model:Destroy()
                local i = table.find(Module.ActiveEntities, self)
                if i then
                    table.remove(Module.ActiveEntities, i)
                end
                task.spawn(self.RunCallback, self, "OnDespawned")
            end
        end
    }
end


local function FadeDestroy(model)
	if not model or not model.Parent then return end

	local info = TweenInfo.new(3, Enum.EasingStyle.Linear)

	for _, v in ipairs(model:GetDescendants()) do
		if v:IsA("Sound") then
			pcall(function()
				TweenService:Create(v, info, {PlaybackSpeed = 0}):Play()
			end)
		elseif v:IsA("ParticleEmitter") then
			v.Enabled = false
			pcall(function()
				TweenService:Create(v, info, {Rate = 0}):Play()
			end)
		elseif v:IsA("Beam") then
			pcall(function()
				TweenService:Create(v, info, {
					Brightness = 0,
					Transparency = NumberSequence.new(1)
				}):Play()
			end)
		elseif v:IsA("Trail") then
			pcall(function()
				TweenService:Create(v, info, {
					Transparency = NumberSequence.new(1)
				}):Play()
			end)
		elseif v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
			pcall(function()
				TweenService:Create(v, info, {Brightness = 0}):Play()
			end)
		end
	end

	task.delay(3, function()
		if model.Parent then
			model:Destroy()
		end
	end)
end

local function FadeSub(model)
	if not model or not model.Parent then return end

	local info = TweenInfo.new(1, Enum.EasingStyle.Linear)

	for _, v in ipairs(model:GetDescendants()) do
		if v:IsA("Sound") then
			pcall(function()
				TweenService:Create(v, info, {PlaybackSpeed = 0}):Play()
			end)
		elseif v:IsA("ParticleEmitter") then
			v.Enabled = false
			pcall(function()
				TweenService:Create(v, info, {Rate = 0}):Play()
			end)
		elseif v:IsA("Beam") then
			pcall(function()
				TweenService:Create(v, info, {
					Brightness = 0,
					Transparency = NumberSequence.new(1)
				}):Play()
			end)
		elseif v:IsA("Trail") then
			pcall(function()
				TweenService:Create(v, info, {
					Transparency = NumberSequence.new(1)
				}):Play()
			end)
		elseif v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
			pcall(function()
				TweenService:Create(v, info, {Brightness = 0}):Play()
			end)
		end
	end

	task.delay(3, function()
		if model.Parent then
			model:Destroy()
		end
	end)
end



local function TweenPivot(model, target, info)
	if not model or not model.Parent then return end

	local val = Instance.new("CFrameValue")
	val.Value = model:GetPivot()

	local conn = val:GetPropertyChangedSignal("Value"):Connect(function()
		if model.Parent then
			model:PivotTo(val.Value)
		end
	end)

	local tw = TweenService:Create(val, info, {Value = target})
	tw:Play()
	tw.Completed:Wait()

	conn:Disconnect()
	val:Destroy()
end

local function RunBla(entity)
print("Start breaking") 
	local model = entity.Model

local room = CurrentRooms:FindFirstChild(tostring(LatestRoom.Value))

	local root = model:FindFirstChild("HumanoidRootPart")
		or model.PrimaryPart
		or model:FindFirstChildWhichIsA("BasePart", true)

	local doorModel = room:FindFirstChild("Door")
	if not root or not doorModel then return end

	local chance = 2
	for _, v in ipairs(room:GetDescendants()) do
		if v:IsA("BasePart") and v.Name == "KeyHitbox" then
			chance = 1
			break
		end
	end

	if chance == 1 then
	local snd = GetGitSound(
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/XRecorder_Edited_20261012_01.mp3?raw=true",
		"hvjdjjjc"
	)

	snd.Name = "Slam"
	snd.Volume = 6
	snd.PlaybackSpeed = 1
	snd.Looped = false
	snd.RollOffMaxDistance = 200
	snd.Parent = root
	snd:Play()
	
	local CameraShaker = require(ReplicatedStorage.CameraShaker)
		local camera = workspace.CurrentCamera
		local s = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
			camera.CFrame = camera.CFrame * cf
		end)
		s:Start()
		Cease.shakers[s] = true
		Cease.Delay(3, function() s:Stop() Cease.shakers[s] = nil end)
		s:ShakeOnce(15, 11.5, 0.1, 2, 15, 0.5)
		
		snd.Ended:Wait()
		Cease.Gate()
		
		if entity:IsAlive() then
		entity:Pause()
	end
	
	
	
		
		FadeDestroy(model)
		return
	end

	local snd = GetGitSound(
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/XRecorder_Edited_20260810_01.mp3?raw=true",
		"jjcjfjjc"
	)

	snd.Name = "BlaSound"
	snd.Volume = 3.5
	snd.PlaybackSpeed = 1
	snd.Looped = false
	snd.RollOffMaxDistance = 200
	snd.Parent = root
	snd:Play()

	local original = model:GetPivot()
local door

for _, v in ipairs(doorModel:GetDescendants()) do
	if v:IsA("MeshPart") and v.Name == "Door" then
		door = v
		break
	end
end

if not door then return end

local target = original + door.CFrame.LookVector * -20

TweenPivot(
	model,
	target,
	TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
)

task.wait(1.5)

local target2 = original + door.CFrame.LookVector * -25

TweenPivot(
	model,
	target2,
	TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
)

task.spawn(function()
	if model.Parent then
		TweenPivot(
			model,
			original,
			TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		)
	end
end)

	task.wait(0.6)

	if not model.Parent then return end

	local ok, shaker = pcall(function()
		local CameraShaker = require(ReplicatedStorage.CameraShaker)
		local camera = workspace.CurrentCamera
		local s = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
			camera.CFrame = camera.CFrame * cf
		end)
		s:Start()
		Cease.shakers[s] = true
		Cease.Delay(3, function() s:Stop() Cease.shakers[s] = nil end)
		s:ShakeOnce(15, 11.5, 0.1, 2, 15, 0.5)
		return s
	end)

	local doorSound = root:FindFirstChild("DoorOpen1")
	if doorSound and doorSound:IsA("Sound") then
		doorSound.Volume = 5
		doorSound:Play()
	end

	local function HideHidden(obj)
		for _, v in ipairs(obj:GetDescendants()) do
			if v:IsA("BasePart") and v.Name == "Hidden" then
				v.Transparency = 1
			end
		end

		obj.DescendantAdded:Connect(function(v)
			if v:IsA("BasePart") and v.Name == "Hidden" then
				v.Transparency = 1
			end
		end)
	end

	HideHidden(doorModel)

	local clone = doorModel:Clone()
	clone.Name = "DoorClone"
	clone.Parent = doorModel.Parent

	local cloneDoor
	for _, v in ipairs(clone:GetDescendants()) do
		if v:IsA("MeshPart") and v.Name == "Door" then
			cloneDoor = v
			break
		end
	end

	if cloneDoor then
		cloneDoor.CFrame = cloneDoor.CFrame
			* CFrame.Angles(math.rad(-90), 0, 0)
			* CFrame.new(0, 7, -3.7)
	else
		clone:Destroy()
	end

	for _, v in ipairs(doorModel:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Transparency = 1
		elseif v:IsA("SurfaceGui") and v.Name == "Sign" then
			v:Destroy()
		elseif v:IsA("Sound") then
			v.Volume = 0
		end
	end

	if clone.Parent then
		HideHidden(clone)
	end

	snd.Ended:Wait()
	Cease.Gate()

	if entity:IsAlive() then
		entity:Pause()
	end



	FadeDestroy(model)
end


local function FindRipperDoor(room, seed)
	if not room then return nil end

	local list = {}

	for _, v in ipairs(room:GetChildren()) do
	if v:IsA("Model")
		and v.Name == "BlockedDoorModel"
		and v:GetAttribute("AlreadyPicked") ~= true
		and v:GetAttribute("ForRipper") == true then

		table.insert(list, v)
		v:SetAttribute("AlreadyPicked", true)
	end
end

	if #list == 0 then return nil end
	Sync.Sort(list)
	return list[Sync.Rng(seed, "ripperdoor|" .. room.Name):NextInteger(1, #list)]
end

local function RipperHide(entity, door)
	local model = entity.Model
	if model:GetAttribute("SpecialEntity") then return end

	-- phần code gốc bên dưới
	if not model or not model.Parent or not door or not door.Parent then return end

	local col = door:FindFirstChild("Collision", true)
	if not col or not col:IsA("BasePart") then return end

	local reached = false
	local conn

	conn = RunService.Stepped:Connect(function(_, dt)
		if not model.Parent or model:GetAttribute("HitboxTriggered") then
			conn:Disconnect()
			reached = true
			return
		end

		local pivot = model:GetPivot()
		local dif = col.Position - pivot.Position
		local dist = dif.Magnitude

		if dist <= 0.1 then
			model:PivotTo(CFrame.new(col.Position) * pivot.Rotation)
			conn:Disconnect()
			reached = true
			return
		end

		model:PivotTo(pivot + dif.Unit * math.min(entity.Config.Movement.Speed * dt, dist))
	end)

	repeat RunService.Stepped:Wait() until reached

	if conn.Connected then conn:Disconnect() end
	if not model.Parent or model:GetAttribute("HitboxTriggered") then return end

	for _, v in ipairs(door:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Transparency = 1
		end
	end
	
	if not model:GetAttribute("SpecialEntity") then
	getgenv().RipperHiding = true
end
	
	local snd = GetGitSound(
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/portaling.mp3?raw=true",
		"lcllslkckcjjx"
	)

	snd.Name = "Portal"
	snd.Volume = 5
	snd.PlaybackSpeed = 1
	snd.Looped = false
	snd.RollOffMaxDistance = 500
	snd.Parent = model:FindFirstChildWhichIsA("BasePart") 
	snd:Play()
	
	task.wait(1.5)

	if not model.Parent or model:GetAttribute("HitboxTriggered") then return end

	entity:Pause()


task.spawn(function() 

	FadeSub(model) 
	end) 
	
	task.wait(1.2)


	if model.Parent then
		
		model:Destroy()
	end
	
	game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
	Cease.Gate()
	
	local rooms = workspace:WaitForChild("CurrentRooms")
local latest = game:GetService("ReplicatedStorage").GameData.LatestRoom

local seed = model:GetAttribute("SyncSeed")
local attempt = 0
local room, doors
repeat
	room = rooms:FindFirstChild(tostring(latest.Value))
	doors = {}

	if room then
		local found = {}
		for _, v in ipairs(room:GetDescendants()) do
			if v.Name == "BlockedDoorModel" then
				table.insert(found, v)
			end
		end
		if #found > 0 then
			attempt += 1 -- chỉ tính lượt khi phòng đã có cửa
			local rng = Sync.Rng(seed, "nextdoor|" .. room.Name .. "|" .. attempt)
			for _, v in ipairs(Sync.Sort(found)) do
				if rng:NextInteger(1, 100) <= 60 then
					table.insert(doors, v)
				end
			end
		end
	end

	task.wait(0.5)
until #doors > 0

local door = doors[Sync.Rng(seed, "nextpick|" .. room.Name):NextInteger(1, #doors)]

task.wait(1) 
loadstring(game:HttpGet("https://raw.githubusercontent.com/KJXJSJJCHHCHFHDHHJCJJDKSKDKOPAPPJD/HAXRHCHHCHCHJSJSLKKKJDPQOIJXHBS/refs/heads/main/Ripper"))()
end


-- ===== FLING OBJECT (hitbox theo entity) =====
local attachFlingHitbox
do

	local TARGET_MASS = 0
	local HITBOX_SIZE = Vector3.new(60, 60, 60)

	local FLING_SOUNDS = {
		{id = 4004052860, pitch = 0.5, speed = 0.5},
		{id = 7142857558, pitch = 0.5, speed = 0.5},
		{id = 2174790942, pitch = 0.4, speed = 0.4},
		{id = 7142843615, pitch = 0.4, speed = 0.4},
		{id = 9125992545, pitch = 0.5, speed = 0.5},
	}

	local blacklist = {
		"wardrobe","rafter","bed","rug","carpet","sideroom","key","drawer","breaker",
		"table","desk","gold","dresser","rift","chest","floor","wall","door","ceiling",
		"light","beam","model","chandelier","window","curtain","gate","stairs","vent",
		"lattice","barrelstack","smoothie","rolltop","dupe","boards","crucifix",
		"flashlight","moonfloat","lockpick","candle","skeleton key","fireplace"
	}

	local flungModels = setmetatable({}, {__mode = "k"}) -- mỗi object chỉ fling 1 lần

	local function hasAncestorContaining(object, text)
		local parent = object.Parent
		while parent do
			if parent:IsA("Model") then
				if string.find(string.lower(parent.Name), text, 1, true) then
					return true
				end
			end
			if parent == CurrentRooms then break end
			parent = parent.Parent
		end
		return false
	end

	local function isBlacklisted(object)
		local name = string.lower(object.Name)

		if object:IsA("BasePart") then
			if string.find(name, "book", 1, true) then
				return not hasAncestorContaining(object, "book")
			end
			if string.find(name, "light", 1, true) then
				return not hasAncestorContaining(object, "book")
			end
			if string.find(name, "wall", 1, true) then
				return not hasAncestorContaining(object, "pillar")
			end
			if string.find(name, "board", 1, true) then
				return not hasAncestorContaining(object, "wooden")
			end
		end

		for _, blacklistName in ipairs(blacklist) do
			if string.find(name, blacklistName, 1, true) then
				return true
			end
		end
		return false
	end

	local function isInside(instance, model)
		return instance == model or instance:IsDescendantOf(model)
	end

	local function hasTargetParent(model, room)
		local parent = model.Parent
		while parent and parent ~= room do
			if parent:IsA("Model") and not isBlacklisted(parent) then
				return true
			end
			parent = parent.Parent
		end
		return false
	end

	local function shakeCollision(collision)
		if not collision or collision.Anchored then return end
		if collision:GetAttribute("Shaken") then return end
		collision:SetAttribute("Shaken", true)

		local rng = Sync.Rng(collision:GetAttribute("SyncSeed"), "shake|" .. (collision:GetAttribute("SyncKey") or Sync.PosKey(collision.Position)))
		local mass = collision.AssemblyMass
		local force = mass * 5

		for i = 1, 8 do
			if collision.Parent and not collision.Anchored then
				local look = collision.CFrame.LookVector
				look = Vector3.new(look.X, 0, look.Z)

				if look.Magnitude > 0 then
					look = look.Unit

					local angle = math.rad(rng:NextInteger(-60, 60))
					local direction = CFrame.fromAxisAngle(Vector3.yAxis, angle):VectorToWorldSpace(look)
					direction = Vector3.new(direction.X, 0, direction.Z).Unit

					collision:ApplyImpulse(direction * force)
					collision:ApplyAngularImpulse(
						Vector3.new(rng:NextInteger(-1, 1), rng:NextInteger(-1, 1), rng:NextInteger(-1, 1)) * mass * 15
					)
				end
				task.wait(0.03)
			end
		end
	end

	-- tạo Collision + weld (y hệt setupModel của fling stuff)
	local function buildCollision(model)
		local existingCollision
		local hasScriptCollision = false

		for _, v in ipairs(model:GetDescendants()) do
			if v:IsA("BasePart") and v.Name == "Collision" and v:GetAttribute("WindCollision") == true then
				hasScriptCollision = true
				if v:GetAttribute("Picked") ~= true then
					existingCollision = v
					break
				end
			end
		end

		if existingCollision then return existingCollision end
		if hasScriptCollision then return nil end

		local parts = {}
		for _, v in ipairs(model:GetDescendants()) do
			if v:IsA("BasePart") and v.Name ~= "Collision" and not isBlacklisted(v) then
				table.insert(parts, v)
			end
		end
		if #parts == 0 then return nil end

		local cf, size = model:GetBoundingBox()
		local volume = size.X * size.Y * size.Z
		if volume <= 0 then return nil end

		local density = math.clamp(TARGET_MASS / volume, 0.0001, 100)

		local collision = Instance.new("Part")
		collision.Name = "Collision"
		collision.Size = size
		collision.CFrame = cf
		collision.Transparency = 1
		collision.CanCollide = true
		collision.CanTouch = true
		collision.CanQuery = true
		collision.CastShadow = false
		collision.Anchored = true
		collision.Massless = false
		collision.CustomPhysicalProperties = PhysicalProperties.new(density, 0.3, 0.5, 1, 1)
		collision:SetAttribute("WindCollision", true)
		collision:SetAttribute("Picked", false)
		collision.Parent = model
		Cease.Track(collision)

		collision:GetPropertyChangedSignal("Anchored"):Connect(function()
			if not collision.Anchored then
				task.spawn(shakeCollision, collision)
			end
		end)

		for _, v in ipairs(model:GetDescendants()) do
			if v:IsA("WeldConstraint") or v:IsA("Weld") or v:IsA("ManualWeld")
				or v:IsA("Motor6D") or v:IsA("Snap") or v:IsA("Glue") or v:IsA("RigidConstraint") then
				local p0, p1 = v.Part0, v.Part1
				if p0 and p1 and isInside(p0, model) ~= isInside(p1, model) then
					v:Destroy()
				end
			end
		end

		for _, part in ipairs(parts) do
			part.Anchored = false
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.Massless = true

			local weld = Instance.new("WeldConstraint")
			weld.Part0 = collision
			weld.Part1 = part
			weld.Parent = collision
		end

		return collision
	end

	local function playFlingSound(position, seed)
		local holder = Instance.new("Part")
		holder.Name = "FlingSoundPart"
		holder.Size = Vector3.new(0.2, 0.2, 0.2)
		holder.Transparency = 1
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanTouch = false
		holder.CanQuery = false
		holder.CastShadow = false
		holder.Position = position
		holder.Parent = workspace

		local data = FLING_SOUNDS[Sync.Rng(seed, "flingsnd|" .. Sync.PosKey(position)):NextInteger(1, #FLING_SOUNDS)]

		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. data.id
		sound.PlaybackSpeed = data.speed
		pcall(function() sound.Pitch = data.pitch end)
		sound.TimePosition = 0.017
		sound.Volume = 2
		sound.RollOffMaxDistance = 130
		sound.Parent = holder
		Cease.Track(holder)
		sound:Play()

		sound.Ended:Once(function()
			holder:Destroy()
		end)
		task.delay(20, function() holder:Destroy() end)
	end

		local function isFlung(model)
		if flungModels[model] then return true end
		local p = model
		while p and p ~= CurrentRooms do
			if p:GetAttribute("EntityFlung") then return true end
			p = p.Parent
		end
		return false
	end

	local function flingModel(model, seed)
		if isFlung(model) then return end
		flungModels[model] = true
		model:SetAttribute("EntityFlung", true) -- đánh dấu trước, chặn mọi lần sau

		local ok, cf = pcall(function()
			return (model:GetBoundingBox())
		end)
		local center = ok and cf.Position or model:GetPivot().Position

		local collision = buildCollision(model)
		if not collision then return end

		collision:SetAttribute("Picked", true) -- script fling stuff gốc cũng sẽ bỏ qua

		collision:SetAttribute("SyncSeed", seed)
		collision:SetAttribute("SyncKey", Sync.PosKey(center))

		playFlingSound(center, seed)

		if collision.Anchored then
			collision.Anchored = false -- signal Anchored sẽ gọi shakeCollision
		else
			task.spawn(shakeCollision, collision)
		end
	end

	-- chọn object y hệt fling stuff: Model không blacklist và không có Model cha hợp lệ
	local function resolveTarget(part)
		local room = part
		while room and room.Parent ~= CurrentRooms do
			room = room.Parent
		end
		if not room or not room:IsA("Model") then return nil end

		local current = part.Parent
		while current and current ~= room do
			if current:IsA("Model")
				and not isBlacklisted(current)
				and not hasTargetParent(current, room) then
				return current
			end
			current = current.Parent
		end
		return nil
	end

	-- true nếu không có tường/vật chắn giữa origin và part
	local function hasLineOfSight(origin, targetPart, target, entityModel, hitbox)
		local ignore = {entityModel, hitbox}
		if Character then table.insert(ignore, Character) end

		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.RespectCanCollide = true

		local dir = targetPart.Position - origin

		for i = 1, 15 do
			rp.FilterDescendantsInstances = ignore
			local r = workspace:Raycast(origin, dir, rp)
			if not r then return true end

			local inst = r.Instance
			if inst == targetPart or inst:IsDescendantOf(target) then
				return true
			end

			if not inst:IsDescendantOf(CurrentRooms) then
				table.insert(ignore, inst) -- không thuộc phòng (người chơi, entity khác...) thì bỏ qua
			elseif resolveTarget(inst) then
				table.insert(ignore, inst) -- object fling-được khác không tính là tường
			else
				return false -- tường / cửa / vật blacklist chắn
			end
		end
		return true
	end

	attachFlingHitbox = function(entityModel)
		local rootPart = entityModel.PrimaryPart or entityModel:FindFirstChildWhichIsA("BasePart", true)
		if not rootPart then return end

		local cf = entityModel:GetBoundingBox()

		local hitbox = Instance.new("Part")
		hitbox.Name = "FlingHitbox"
		hitbox.Size = HITBOX_SIZE
		hitbox.CFrame = cf
		hitbox.Transparency = 1
		hitbox.CanCollide = false
		hitbox.CanTouch = false
		hitbox.CanQuery = false
		hitbox.CastShadow = false
		hitbox.Massless = true
		hitbox.Anchored = false
		hitbox.Parent = workspace

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = rootPart
		weld.Part1 = hitbox
		weld.Parent = hitbox

		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = {CurrentRooms}

		local conn
		local acc = 0

		local function cleanup()
			if conn then conn:Disconnect() conn = nil end
			if hitbox then hitbox:Destroy() hitbox = nil end
		end

		conn = RunService.Heartbeat:Connect(function(dt)
			if not hitbox or not entityModel.Parent then
				cleanup()
				return
			end

			acc += dt
			if acc < 0.05 then return end
			acc = 0

			local origin = hitbox.Position
			local failed = {}

			for _, part in ipairs(workspace:GetPartBoundsInBox(hitbox.CFrame, hitbox.Size, params)) do
				if not part:IsDescendantOf(entityModel) then
					local target = resolveTarget(part)
					if target and not isFlung(target) and (failed[target] or 0) < 3 then
						if hasLineOfSight(origin, part, target, entityModel, hitbox) then
							flingModel(target, entityModel:GetAttribute("SyncSeed"))
						else
							failed[target] = (failed[target] or 0) + 1
						end
					end
				end
			end
		end)

		entityModel.Destroying:Once(cleanup)
		return cleanup
	end
end
-- ===== HẾT FLING OBJECT =====

Module.Run = function(self, entity: any, copyEntity: boolean)
	Cease.Gate()
	if copyEntity == true then
		self:Run(CloneTable(entity), false)
		return
	end

	if entity.Model:GetAttribute("Running") then return end

	do
		local rebounding = entity.Config.Rebounding
		if rebounding.Enabled and (rebounding.Min <= 0 or rebounding.Max <= 0 or rebounding.Min > rebounding.Max) then
			error(string.format(debug.traceback("Invalid rebounding minmax values: %s - %s"), rebounding.Min, rebounding.Max))
		end
	end

	local model = entity.Model
	local config = entity.Config
	local debug = entity.Debug
	Cease.Track(model)
	local moveActive = true
	local blaStarted = false
local specialEntity = getgenv().RipperHiding == true
local hidingMode = specialEntity
local hidingDoor

	if hidingMode then
		getgenv().RipperHiding = false
	end

	model:SetAttribute("Running", true)
	model:SetAttribute("SpecialEntity", specialEntity)

	local syncSeed = Sync.Seed("ripper-" .. (specialEntity and "hide-" or "run-") .. LatestRoom.Value)
	model:SetAttribute("SyncSeed", syncSeed)
	Cease.Gate()
	self.ActiveEntities[#self.ActiveEntities + 1] = entity

	local spawnPoint: BasePart? = nil

if hidingMode then
	local rooms = workspace:WaitForChild("CurrentRooms")
	local latest = game:GetService("ReplicatedStorage").GameData.LatestRoom

	local room
	repeat
		room = rooms:FindFirstChild(tostring(latest.Value))
		task.wait(0.1)
	until room

	local doors = {}

	for _, v in ipairs(room:GetChildren()) do
	if v:IsA("Model")
		and v.Name == "BlockedDoorModel"
		and v:GetAttribute("BrokeAlready") ~= true 
		and v:GetAttribute("ForRipper") ~= true then

		local col = v:FindFirstChild("Collision", true)
		if col and col:IsA("BasePart") then
			table.insert(doors, {door = v, col = col})
		end
	end
end

	if #doors > 0 then
		table.sort(doors, function(a, b)
			local p, q = a.col.Position, b.col.Position
			if p.X ~= q.X then return p.X < q.X end
			if p.Y ~= q.Y then return p.Y < q.Y end
			return p.Z < q.Z
		end)
		local chosen = doors[Sync.Rng(syncSeed, "hidespawn|" .. room.Name):NextInteger(1, #doors)]
hidingDoor = chosen.door
hidingDoor:SetAttribute("BrokeAlready", true)
		
		local GOIN = GetGitSound(
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/ripprrgoingout.mp3?raw=true",
		"LCKJDJJCJCJ"
	)

	GOIN.Name = "GOINGOUT"
	GOIN.Volume = 5
	GOIN.PlaybackSpeed = 1
	GOIN.Looped = false
	GOIN.RollOffMaxDistance = 500
	
	

		local col = chosen.col
		local clone = col:Clone()
		clone.Name = "RipperHidingCollision"
		clone.CFrame = col.CFrame - col.CFrame.LookVector * -5
		clone.Parent = hidingDoor
		
		GOIN.Parent = clone
		GOIN:Play()

		local light = Instance.new("SpotLight")
		light.Name = "RipperHidingLight"
		light.Color = Color3.fromRGB(255, 0, 0)
		light.Range = 0
		light.Brightness = 0
		light.Face = Enum.NormalId.Back
		light.Parent = clone

		local start = TweenService:Create(light, TweenInfo.new(3), {
	Range = 30,
	Brightness = 4
})

start:Play()
start.Completed:Wait()
GOIN.Ended:Wait()
Cease.Gate()

light:Destroy() 

spawnPoint = clone
		
		
	end
else
	local rooms = CurrentRooms:GetChildren()

	if config.Movement.Reversed then
		spawnPoint = rooms[#rooms] and rooms[#rooms]:FindFirstChild("RoomExit")
	else
		spawnPoint = rooms[1] and rooms[1]:FindFirstChild("RoomEntrance")
	end
end

if not spawnPoint then
	model:SetAttribute("Running", false)
end

model:PivotTo(spawnPoint.CFrame + Vector3.new(0, 3 + config.Entity.HeightOffset, 0))
model.Parent = workspace
task.spawn(entity.RunCallback, entity, "OnSpawned")

if not hidingMode then
	attachFlingHitbox(model)
end

if hidingMode and hidingDoor then
	for _, v in ipairs(hidingDoor:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Transparency = 1
		end
	end

	
end

	if not hidingMode then
		local currentRoom = GetCurrentRoom(false)

		if currentRoom then
			if config.Lights.Flicker.Enabled then
				Modules.Module_Events.flicker(currentRoom, config.Lights.Flicker.Duration)
			end

			if config.Earthquake.Enabled then
				task.spawn(Earthquake)
			end
		end
	end

	task.spawn(function()
		while entity:IsAlive() and task.wait() do
			if model:GetAttribute("Paused")
				or model:GetAttribute("HitboxTriggered")
				or model:GetAttribute("CeasePaused")
				or model:GetAttribute("RoomExitReached") then
				continue
			end

			local origin = model:GetPivot().Position
			local charOrigin = RootPart.Position
			local dist = (charOrigin - origin).Magnitude
			local inSight = false

			if dist <= config.Damage.Range then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = {
					Character,
					model,
					CollectionService:GetTagged("HidingSpot")
				}
				inSight = workspace:Raycast(origin, charOrigin - origin, params) == nil
			end

			if Humanoid.Health > 0 then
				local _, visible = Camera:WorldToViewportPoint(origin)
				if visible then
					task.spawn(entity.RunCallback, entity, "OnLookAt", inSight)
				end
			end

			local room = GetRoomAtPoint(origin)

			if room then
				local index = tonumber(room.Name)

				if index and index >= 0 and index ~= model:GetAttribute("LastEnteredRoom") then
					model:SetAttribute("LastEnteredRoom", index)

					local entered = model:FindFirstChild("RoomsEntered")

					if entered then
						local firstTime = entered:GetAttribute(room.Name) == nil
						task.spawn(entity.RunCallback, entity, "OnEnterRoom", room, firstTime)

						if firstTime then
							entered:SetAttribute(room.Name, true)
						end

						local latestRoom = GetCurrentRoom(true)

						if room ~= latestRoom then
							if config.Lights.Shatter then
								Modules.Module_Events.shatter(room)
							elseif config.Lights.Repair then
								FixRoomLights(room, model:GetAttribute("SyncSeed"))
							end
						end
					end
				end
			end

			local usedCrucifix = false
			local crucifixion = config.Crucifixion

			if crucifixion.Enabled
				and crucifixion.Range > 0
				and dist <= crucifixion.Range
				and inSight then

				local hasTool, tool = PlayerHasItemEquipped("Crucifix")

				if hasTool and tool and not model:GetAttribute("BeingBanished") then
					if typeof(debug.CrucifixionOverwrite) == "function" then
						entity:RunCallback("CrucifixionOverwrite")
					else
						model:SetAttribute("Paused", true)
						CrucifixEntity(entity, tool)
					end

					usedCrucifix = true
				end
			end

			if not model:GetAttribute("Paused") and not usedCrucifix then
				local damage = config.Damage

				if damage.Enabled
					and damage.Range > 0
					and Humanoid.Health > 0
					and (not Character:GetAttribute("Hiding") or damage.IgnoreHiding)
					and model:GetAttribute("Damage")
					and not model:GetAttribute("BeingBanished")
					and dist <= damage.Range
					and inSight then

					model:SetAttribute("Damage", false)
					model:SetAttribute("HitboxTriggered", true)
					DamagePlayer(entity)
					break
				end
			end

			local camShake = config.CameraShake

			if (not hidingMode or model:GetAttribute("HidingMoving"))
	and camShake.Enabled and camShake.Range > 0 and dist <= camShake.Range then
				local cloned = {}

				for i, v in next, camShake.Values do
					cloned[i] = v
				end

				cloned[1] = camShake.Values[1] / camShake.Range * (camShake.Range - dist)
				cloned[2] = camShake.Values[2] / camShake.Range * (camShake.Range - dist)

				Modules.Main_Game.camShaker:ShakeOnce(table.unpack(cloned))
			end
		end
	end)

	if hidingMode then
	local sounds = {}

	for _, v in ipairs(model:GetDescendants()) do
		if v:IsA("Sound") and (v.Name == "DoorOpen1" or v.Name == "DoorOpen2") then
			table.insert(sounds, v)
		end
	end

	if #sounds > 0 then
		sounds[Sync.Rng(syncSeed, "dooropen"):NextInteger(1, #sounds)]:Play()
	end
	
	task.spawn(function()
		task.wait(3)

		if not entity:IsAlive() or model:GetAttribute("HitboxTriggered") then
			return
		end

		local function move(cf, speed)
			while entity:IsAlive()
				and not model:GetAttribute("HitboxTriggered")
				and not model:GetAttribute("Paused") do

				local dt = RunService.Heartbeat:Wait()
				local p = model:GetPivot()
				local d = cf.Position - p.Position

				if d.Magnitude <= 0.1 then
					model:PivotTo(cf)
					return true
				end

				model:PivotTo(p + d.Unit * math.min(speed * dt, d.Magnitude))
			end

			return false
		end

			task.spawn(entity.RunCallback, entity, "OnStartMoving")
model:SetAttribute("HidingMoving", true)
		attachFlingHitbox(model)
		local rooms = CurrentRooms:GetChildren()

		table.sort(rooms, function(a, b)
			return (tonumber(a.Name) or 0) > (tonumber(b.Name) or 0)
		end)

		for _, room in ipairs(rooms) do
			if not entity:IsAlive() or model:GetAttribute("HitboxTriggered") then
				return
			end

			local nodes = GetNodesFromRoom(room, true)

			for _, n in ipairs(nodes) do
				if n.Name == "0" then
					continue
				end

				if not move(
	n.CFrame + Vector3.new(0, 3 + config.Entity.HeightOffset, 0),
	130
) then
	return
end

				task.spawn(entity.RunCallback, entity, "OnReachedNode", n)
			end
		end

		if entity:IsAlive() and not model:GetAttribute("HitboxTriggered") then
			entity:Despawn()
		end
	end)

	return
end

	task.wait(config.Movement.Delay)
	if not entity:IsAlive() then return end

	task.spawn(entity.RunCallback, entity, "OnStartMoving")

	task.spawn(function()
		while not specialEntity and moveActive and entity:IsAlive()
			and not model:GetAttribute("HitboxTriggered") do

			local room = CurrentRooms:FindFirstChild(tostring(LatestRoom.Value))

			if room then
				local door = room:FindFirstChild("Door")

				if door then
					local dist = (model:GetPivot().Position - door:GetPivot().Position).Magnitude

					if dist <= 8 then
						blaStarted = true
						moveActive = false

						model:SetAttribute("RoomExitReached", true)
						model:SetAttribute("CeasePaused", true)
						entity:Pause()

						task.spawn(function()
							RunBla(entity)
						end)

						break
					end
				end
			end

			task.wait(0.1)
		end
	end)

	local ripperDoor

	model:SetAttribute("RipperSideroomFound", false)

	task.spawn(function()
	if specialEntity then return end
	
		local nodes = GetPathfindNodesAmbush(config)
		if #nodes == 0 then return end


		task.spawn(function()
			while moveActive
				and entity:IsAlive()
				and not model:GetAttribute("HitboxTriggered")
				and not model:GetAttribute("RipperSideroomFound") do

				local room = GetRoomAtPoint(model:GetPivot().Position)

				if room then
					local door = FindRipperDoor(room, model:GetAttribute("SyncSeed"))

					if door then
						ripperDoor = door
						model:SetAttribute("RipperSideroomFound", true)
						break
					end
				end

				task.wait()
			end
		end)

		for _, n in ipairs(nodes) do
			if model:GetAttribute("HitboxTriggered")
				or model:GetAttribute("RipperSideroomFound")
				or not model.Parent then
				break
			end

			EntityMoveTo(
				model,
				n.CFrame + Vector3.new(0, 3 + config.Entity.HeightOffset, 0),
				config.Movement.Speed
			)

			if model:GetAttribute("HitboxTriggered")
				or model:GetAttribute("RipperSideroomFound")
				or not model.Parent then
				break
			end

			task.spawn(entity.RunCallback, entity, "OnReachedNode", n)
		end

		moveActive = false


		if ripperDoor and entity:IsAlive()
			and not model:GetAttribute("HitboxTriggered") then
			RipperHide(entity, ripperDoor)
		end
	end)
end


if not getgenv()._internal_vynixu_entity_spawner then
	getgenv()._internal_vynixu_entity_spawner = true
	local function GetAmbient(room: Model): Color3
		return room:GetAttribute("AmbientOriginal") :: Color3 or room:GetAttribute("Ambient") :: Color3 or Color3.fromRGB(67, 51, 56)
	end
	for _, room in next, CurrentRooms:GetChildren() do
		Storage.Ambient[room] = GetAmbient(room)
	end
	CurrentRooms.ChildAdded:Connect(function(room: Model)
		Storage.Ambient[room] = GetAmbient(room)
	end)
	workspace.DescendantRemoving:Connect(function(instance: Instance)
		if instance.Name == "PathfindNodes" then
			local latestRoom = GetCurrentRoom(true)
			if latestRoom then
				instance:Clone().Parent = latestRoom
			end
		end
	end)
end

Module.Clear = function(self)
	for _, entity in next, self.ActiveEntities do
		entity:Despawn()
	end
end

Module.Unload = function(self)
	self:Clear()
end

getgenv().RipperSpawnerBla = Module
return Module
