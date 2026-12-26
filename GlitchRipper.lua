local ReplicatedStorage = game:GetService("ReplicatedStorage")
local blaSound
local hidingMode = getgenv().RipperHiding == true

local CeaseRun = game:GetService("RunService")
local CeaseRealTween = game:GetService("TweenService")

local CeaseActive = false
local CeaseToken = 0
local CeaseTweens = setmetatable({}, {__mode = "k"})
local CeasePaused = {}
local CeaseSounds = setmetatable({}, {__mode = "k"})
local CeaseSaved = {}

-- TweenService proxy: every tween created through CeaseTween can be paused
local CeaseTween = setmetatable({}, {
	__index = function(_, key)
		if key == "Create" then
			return function(_, ...)
				local tw = CeaseRealTween:Create(...)
				CeaseTweens[tw] = true
				return tw
			end
		end
		local v = CeaseRealTween[key]
		if typeof(v) == "function" then
			return function(_, ...)
				return v(CeaseRealTween, ...)
			end
		end
		return v
	end
})

local function CeaseTrack(inst)
	if inst then CeaseSounds[inst] = true end
	return inst
end

-- Freeze-aware wait (frozen time is not counted)
local function CHeartbeat()
	local dt = CeaseRun.Heartbeat:Wait()
	if CeaseActive then
		repeat CeaseRun.Heartbeat:Wait() until not CeaseActive
		return 1 / 60
	end
	return dt
end

local function CWait(t)
	if not t or t <= 0 then
		CHeartbeat()
		return true
	end
	local elapsed = 0
	while elapsed < t do
		elapsed += CHeartbeat()
	end
	return true
end

local function ApplyCease()
	CeaseActive = true
	CeaseToken += 1

	-- Pause every tween (light color changes)
	for tw in next, CeaseTweens do
		if tw.PlaybackState == Enum.PlaybackState.Playing then
			tw:Pause()
			CeasePaused[tw] = true
		end
	end

	-- Sounds slow to PlaybackSpeed 0 over 0.5s
	for s in next, CeaseSounds do
		if s.Parent then
			if CeaseSaved[s] == nil then CeaseSaved[s] = s.PlaybackSpeed end
			CeaseRealTween:Create(
				s,
				TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{PlaybackSpeed = 0}
			):Play()
		end
	end
end

local function ReleaseCease()
	CeaseToken += 1
	local token = CeaseToken

	-- Resume loops and tweens
	CeaseActive = false
	for tw in next, CeasePaused do
		CeasePaused[tw] = nil
		pcall(tw.Play, tw)
	end

	-- Restore sounds over 0.8s
	for s, orig in next, CeaseSaved do
		pcall(function()
			CeaseRealTween:Create(
				s,
				TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{PlaybackSpeed = orig}
			):Play()
		end)
	end

	task.delay(0.9, function()
		if token == CeaseToken and not CeaseActive then
			CeaseSaved = {}
		end
	end)
end

-- Poll getgenv().CeaseStop from entity spawn until it disappears
local CeaseWatcherRunning = false

local function StartCeaseWatcher(ent)
	if CeaseWatcherRunning then return end
	CeaseWatcherRunning = true

	task.spawn(function()
		while ent:IsAlive() do
			local want = getgenv().CeaseStop == true
			if want and not CeaseActive then
				ApplyCease()
			elseif not want and CeaseActive then
				ReleaseCease()
			end
			CeaseRun.Heartbeat:Wait() -- the watcher uses a real wait
		end

		if CeaseActive then
			ReleaseCease()
		end
		CeaseWatcherRunning = false
	end)
end

local speed

if getgenv().FasterTrouble then
	speed = 225
else
	speed = 180
end

local function GetGitSound(GithubSnd, SoundName)
	local url = GithubSnd
	if not isfile(SoundName .. ".mp3") then
		writefile(SoundName .. ".mp3", game:HttpGet(url))
	end
	local sound = Instance.new("Sound")
	sound.SoundId = (getcustomasset or getsynasset)(SoundName .. ".mp3")
	return sound
end

local gitSoundTemp2 = GetGitSound("https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/XRecorder_Edited_20260810_01.mp3?raw=true", "jjcjfjjc")

blaSound = Instance.new("Sound")
blaSound.SoundId = gitSoundTemp2.SoundId
blaSound.PlaybackSpeed = 1
blaSound.Looped = false
blaSound.TimePosition = 0
blaSound.Volume = 3.5
blaSound.RollOffMaxDistance = 150

blaSound.Ended:Connect(function()
	blaSound:Destroy()
end)

function light(tim, color0, color1)
	local tweenservice = CeaseTween
	local info = TweenInfo.new(tim, Enum.EasingStyle.Linear)
	for _, light in pairs(game.Workspace.CurrentRooms:GetDescendants()) do
		if light:IsA("Light") or light:IsA("SurfaceLight") or light:IsA("SpotLight") then
			local target = {Color = color1}
			local anim = tweenservice:Create(light, info, target)
			anim:Play()
		end
		if light:IsA("MeshPart") and light.Material == Enum.Material.Neon and light.Name ~= "Skybox" then
			local target1 = {Color = color0}
			local anim2 = tweenservice:Create(light, info, target1)
			anim2:Play()
		end
	end
end

local Players = game:GetService("Players")

local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()

local HidingFound = false
local CheckingHiding = false

local function CheckHiding()
	CheckingHiding = true
	HidingFound = false

	task.spawn(function()
		while CheckingHiding do
			if Character:GetAttribute("Hiding") == true then
				HidingFound = true
				break
			end
			task.wait(0.1)
		end
	end)
end

local function CheckNoHidingCount()
	CheckingHiding = false
	getgenv().NoHidingCount = getgenv().NoHidingCount or 0

	if not HidingFound then
		getgenv().NoHidingCount += 1
	end

	if getgenv().NoHidingCount >= 10 then
		if not isfile("AdrenalineGot") then
			writefile("AdrenalineGot", "-- Adrenaline unlocked")

			local CharmsNotify =
				loadstring(game:HttpGet("https://raw.githubusercontent.com/PAKKALCKKWKKJXIODKRBFHHAUJCJJJSNDJ/HAXRHCHHCHCHJSJSLKKKJDPQOIJXHBS/refs/heads/main/CharmUnlock"))()

			CharmsNotify({
				Style = "UNLOCKED ACHIEVEMENT",
				Title = "White Knuckles",
				Description = "Just a hallway, the thing in it, and a heart that refuses to quit.",
				Reason = "Survive 10 entity attacks without hiding.",
				Image = "rbxassetid://99618297248695",
				Time = 5
			})
		end
	end
end

local TweenService = game:GetService("TweenService")

local function FadeDestroy(model)
	if not model or not model.Parent then
		return
	end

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
				TweenService:Create(v, info, {Brightness = 0, Transparency = NumberSequence.new(1)}):Play()
			end)
		elseif v:IsA("Trail") then
			pcall(function()
				TweenService:Create(v, info, {Transparency = NumberSequence.new(1)}):Play()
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

---====== Load spawner ======---

local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/cjkdkejjfjfjcjjjcjvjtkrkko92888777/HAXRHCHHCHCHJSJSLKKKJDPQOIJXHBS/refs/heads/main/NewRipperspawner.lua"))()

---====== Create entity ======---

local entity = Spawner:Create({
	Entity = {
		Name = "RipperBla",
		Asset = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/Place_131351567799504_Model_RipperMovingkkd_1791822177.txt",
		HeightOffset = 4
	},
	Lights = {
		Flicker = {
			Enabled = false,
			Duration = 1
		},
		Shatter = false,
		Repair = false
	},
	Earthquake = {
		Enabled = false
	},
	CameraShake = {
		Enabled = true,
		Range = 100,
		Values = {10, 27, 0.1, 0.4} -- Magnitude, Roughness, FadeIn, FadeOut
	},
	Movement = {
		Speed = speed,
		Delay = 4,
		Reversed = false
	},
	Rebounding = {
		Enabled = false,
		Type = "Ambush", -- "Blitz"
		Min = 1,
		Max = 1,
		Delay = 2
	},
	Damage = {
		Enabled = false,
		Range = 50,
		Amount = 0.001
	},
	Crucifixion = {
		Enabled = false,
		Range = 40,
		Resist = false,
		Break = true
	},
	Death = {
		Type = "Guiding", -- "Curious"
		Hints = {"Death", "Hints", "Go", "Here"},
		Cause = "Ripper"
	}
})

---====== Debug entity ======---

local function StartRipperCorruption(model)
	local RunService = game:GetService("RunService")
	local BIND = "RipperBerserkCorruption"

	if getgenv().RipperGlitchCleanup then
		pcall(getgenv().RipperGlitchCleanup)
	end

	local root = model:FindFirstChild("Ripe", true)
	if not root then return end

	local rng = Random.new()
	local folder = Instance.new("Folder")
	folder.Name = "RipperGlitchFX"
	folder.Parent = workspace

	local CHANNELS = {Color3.fromRGB(255, 0, 30), Color3.fromRGB(0, 255, 90), Color3.fromRGB(20, 70, 255)}
	local records, parts, mirrors, connections = {}, {}, {}, {}
	local counts = {part = 0, emitter = 0, streak = 0, gui = 0}

	local clock, frozen, finished = 0, false, false
	local intensity, personality, switchAt = 0.2, "ERRATIC", 0
	local burstUntil, calmUntil, nextBurst = 0, 0, 2.5
	local fragmentUntil, fragmentSection, nextFragment = 0, 1, 1
	local offsets = {Vector3.zero, Vector3.zero, Vector3.zero}
	local alphas, nextOffset = {1, 1, 1}, {0, 0, 0}
	local ghostOffset = CFrame.identity
	local lastPosition, direction = root.Position, Vector3.zero

	-------------------------------------------------- Value helpers
	local function R(a, b) return rng:NextNumber(a, b) end
	local function chance(p) return rng:NextNumber() < p end
	local function clamp01(v) return math.clamp(v, 0, 1) end

	local function anyColor(base)
		if chance(0.35) then
			return Color3.new(1 - base.R, 1 - base.G, 1 - base.B)
		end
		return CHANNELS[rng:NextInteger(1, 3)]
	end

	local function scaleSequence(seq, factor, add, limit)
		local keys = {}
		for _, k in ipairs(seq.Keypoints) do
			local value = math.clamp(k.Value * factor + add, 0, limit or 1000)
			local envelope = limit and 0 or k.Envelope * factor
			table.insert(keys, NumberSequenceKeypoint.new(k.Time, value, envelope))
		end
		return NumberSequence.new(keys)
	end

	local function scaleRange(range, factor)
		return NumberRange.new(range.Min * factor, range.Max * factor)
	end

	local function mul(a, b)
		return function(v) return v * R(a, b) end
	end
	local function rangeMul(a, b)
		return function(v) return scaleRange(v, R(a, b)) end
	end
	local function transparencyNumber(v) return clamp01(v + R(0, 0.8)) end
	local function transparencySequence(v) return scaleSequence(v, 1, R(0, 0.8), 1) end
	local function colorSequence() return ColorSequence.new(CHANNELS[rng:NextInteger(1, 3)], anyColor(Color3.new(1, 1, 1))) end
	local function off(v)
		if v and chance(0.5) then return false end
		return v
	end

	-------------------------------------------------- Glitch rules per class
	local RULES = {
		BasePart = {
			Color = anyColor,
			Material = function(v) return chance(0.5) and Enum.Material.Neon or v end,
		},
		MeshPart = {TextureID = function(v) return chance(0.3) and "" or v end},
		Decal = {Transparency = transparencyNumber, Color3 = anyColor},
		ParticleEmitter = {
			Size = function(v) return scaleSequence(v, R(0.4, 1.9), 0) end,
			Transparency = transparencySequence,
			Speed = rangeMul(0.3, 2.2),
			Lifetime = rangeMul(0.5, 1.5),
			Rotation = function(v) local d = R(-180, 180) return NumberRange.new(v.Min + d, v.Max + d) end,
			RotSpeed = function() local s = R(-600, 600) return NumberRange.new(math.min(s, 0), math.max(s, 0)) end,
			Rate = mul(0.1, 2.5),
			Color = colorSequence,
			Enabled = off,
		},
		Trail = {
			Color = colorSequence,
			Transparency = transparencySequence,
			WidthScale = function(v) return scaleSequence(v, R(0.2, 2.5), 0) end,
			Lifetime = mul(0.4, 1.8),
			LightEmission = function() return R(0, 1) end,
			Enabled = off,
		},
		Beam = {
			Color = colorSequence,
			Transparency = transparencySequence,
			Width0 = mul(0.2, 2.5),
			Width1 = mul(0.2, 2.5),
			CurveSize0 = function(v) return v + R(-4, 4) end,
			CurveSize1 = function(v) return v + R(-4, 4) end,
			TextureSpeed = function(v) return v + R(-3, 3) end,
			Enabled = off,
		},
		Light = {
			Brightness = mul(0, 3),
			Range = function(v) return math.clamp(v * R(0.4, 1.7), 0, 60) end,
			Color = anyColor,
			Enabled = off,
		},
		Highlight = {
			FillColor = anyColor,
			OutlineColor = anyColor,
			FillTransparency = transparencyNumber,
			OutlineTransparency = transparencyNumber,
		},
		Fire = {Size = mul(0.4, 2), Heat = mul(0, 2), Color = anyColor, SecondaryColor = anyColor, Enabled = off},
		Smoke = {Size = mul(0.4, 2), Opacity = mul(0.2, 1.5), RiseVelocity = mul(-1, 3), Color = anyColor, Enabled = off},
		Sparkles = {SparkleColor = anyColor, Enabled = off},
		BillboardGui = {Brightness = mul(0.3, 2.5), Enabled = off},
		SurfaceGui = {Brightness = mul(0.3, 2.5), Enabled = off},
		ImageLabel = {ImageColor3 = anyColor, ImageTransparency = transparencyNumber, Rotation = function(v) return v + R(-20, 20) end},
		Attachment = {Position = function(v) return v + Vector3.new(R(-1, 1), R(-1, 1), R(-1, 1)) * intensity end},
		SoundEffect = {Enabled = function(v) return chance(0.3) and not v or v end},
	}

	-------------------------------------------------- Safe property changes
	-- A value is restored only if nothing else changed it in the meantime,
	-- so other scripts (including the jumpscare) always win
	local function restore(record, only)
		for prop, saved in pairs(record.saved) do
			if not only or prop == only then
				pcall(function()
					if record.object[prop] == saved.written then
						record.object[prop] = saved.original
					end
				end)
				record.saved[prop] = nil
			end
		end
	end

	local function set(record, prop, modify)
		pcall(function()
			restore(record, prop)
			local object = record.object
			local original = object[prop]
			object[prop] = modify(original)
			record.saved[prop] = {original = original, written = object[prop]}
		end)
	end

	-------------------------------------------------- Temporary copies
	local function safeClone(object)
		local archivable = object.Archivable
		object.Archivable = true
		local clone = object:Clone()
		object.Archivable = archivable
		return clone
	end

	local function harmless(part)
		part.Anchored = true
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.CastShadow, part.Massless = false, true
	end

	local function hostPart()
		local part = Instance.new("Part")
		part.Size = Vector3.new(0.05, 0.05, 0.05)
		part.Transparency = 1
		harmless(part)
		part.Parent = folder
		return part
	end

	local function partCopy(source, color)
		local clone = safeClone(source)
		for _, child in ipairs(clone:GetChildren()) do
			if not child:IsA("SpecialMesh") and (color or not child:IsA("Decal")) then
				child:Destroy()
			end
		end
		harmless(clone)
		clone.Transparency = 1
		if color then
			clone.Material, clone.Color = Enum.Material.Neon, color
			if clone:IsA("MeshPart") then clone.TextureID = "" end
			local mesh = clone:FindFirstChildOfClass("SpecialMesh")
			if mesh then mesh.TextureId = "" end
		end
		clone.Parent = folder
		return clone
	end

	local function addMirror(source)
		local mirror = {source = source, hosts = {}}
		for c = 1, 3 do
			local entry = {}
			if source:IsA("ParticleEmitter") then
				local host = hostPart()
				local mount = host
				if source.Parent:IsA("Attachment") then
					mount = Instance.new("Attachment")
					mount.Parent = host
				elseif source.Parent:IsA("BasePart") then
					host.Size = source.Parent.Size
				end
				local clone = safeClone(source)
				clone.Color = ColorSequence.new(CHANNELS[c])
				clone.Rate = source.Rate * 0.3
				clone.Enabled = false
				clone.Parent = mount
				entry = {parts = {host}, anchors = {source.Parent}, effect = clone}
			elseif source:IsA("Beam") or source:IsA("Trail") then
				local a0, a1 = source.Attachment0, source.Attachment1
				if not (a0 and a1) then return end
				local h0, h1 = hostPart(), hostPart()
				local m0, m1 = Instance.new("Attachment"), Instance.new("Attachment")
				m0.Parent, m1.Parent = h0, h1
				local clone = safeClone(source)
				clone.Attachment0, clone.Attachment1 = m0, m1
				clone.Color = ColorSequence.new(CHANNELS[c])
				clone.Enabled = false
				clone.Parent = h0
				entry = {parts = {h0, h1}, anchors = {a0, a1}, effect = clone}
			else -- BillboardGui
				local anchor = source.Adornee or source.Parent
				local host = hostPart()
				local gui = safeClone(source)
				for _, child in ipairs(gui:GetDescendants()) do
					if child:IsA("LuaSourceContainer") then
						child:Destroy()
					elseif child:IsA("ImageLabel") then
						child.ImageColor3 = CHANNELS[c]
						child.ImageTransparency = 0.5
					end
				end
				gui.Enabled = false
				gui.Adornee = host
				gui.Parent = host
				entry = {parts = {host}, anchors = {anchor}, effect = gui}
			end
			mirror.hosts[c] = entry
		end
		mirrors[source] = mirror
	end

	-------------------------------------------------- Registration
	local function isFace(object)
		return object.Name == "Face1" or (object:IsA("Attachment") and object:FindFirstChild("Face1") ~= nil)
	end

	local function classify(object)
		if object:IsA("Sound") then return "Sound" end
		if object:IsA("SoundEffect") then return "SoundEffect" end
		if object:IsA("Light") then return "Light" end
		if object:IsA("Decal") then return "Decal" end
		if object:IsA("BasePart") then return "BasePart" end
		return RULES[object.ClassName] and object.ClassName or nil
	end

	local function register(object)
		if finished or records[object] or object.Name == "GlitchSFX" then return end
		if not object:IsDescendantOf(model) or isFace(object) then return end
		local class = classify(object)
		if not class then return end

		local record = {object = object, class = class, saved = {}, nextAt = 0}
		records[object] = record

		if class == "Sound" then
			record.effects = {}
			for _, name in ipairs({"DistortionSoundEffect", "EqualizerSoundEffect", "ChorusSoundEffect",
				"ReverbSoundEffect", "CompressorSoundEffect"}) do
				local effect = Instance.new(name)
				effect.Name = "GlitchSFX"
				effect.Enabled = false
				if name == "DistortionSoundEffect" then effect.Level = 0.6 end
				if name == "EqualizerSoundEffect" then
					effect.LowGain, effect.MidGain, effect.HighGain = -20, 4, -12
				end
				effect.Parent = object
				table.insert(record.effects, effect)
			end
		elseif class == "BasePart" then
			if counts.part < 20 and object.Transparency < 0.95 then
				counts.part += 1
				local part = {source = object, record = record, section = rng:NextInteger(1, 3), copies = {}}
				for c = 1, 3 do
					part.copies[c] = partCopy(object, CHANNELS[c])
				end
				part.ghost = partCopy(object, nil)
				parts[object] = part
			end
		elseif class == "ParticleEmitter" and counts.emitter < 5 then
			counts.emitter += 1
			addMirror(object)
		elseif (class == "Beam" or class == "Trail") and counts.streak < 4 then
			counts.streak += 1
			addMirror(object)
		elseif class == "BillboardGui" and counts.gui < 3 then
			counts.gui += 1
			addMirror(object)
		end
	end

	local function unregister(object)
		local record = records[object]
		if not record then return end
		restore(record)
		for _, effect in ipairs(record.effects or {}) do
			effect:Destroy()
		end
		records[object] = nil

		local part = parts[object]
		if part then
			for _, copy in ipairs(part.copies) do copy:Destroy() end
			part.ghost:Destroy()
			parts[object] = nil
			counts.part -= 1
		end

		local mirror = mirrors[object]
		if mirror then
			for _, entry in ipairs(mirror.hosts) do
				for _, host in ipairs(entry.parts) do host:Destroy() end
			end
			mirrors[object] = nil
			local key = record.class == "ParticleEmitter" and "emitter"
				or record.class == "BillboardGui" and "gui" or "streak"
			counts[key] -= 1
		end
	end

	-------------------------------------------------- Glitch updates
	local function glitchSound(record)
		local sound = record.object
		restore(record)
		for _, effect in ipairs(record.effects) do
			effect.Enabled = chance(intensity * 0.25)
		end
		if not chance(intensity * 0.7) then
			record.nextAt = clock + R(0.15, 0.7)
			return
		end

		local roll = rng:NextNumber()
		if roll < 0.45 then
			set(record, "PlaybackSpeed", mul(0.9, 1.1))
		elseif roll < 0.55 then
			set(record, "PlaybackSpeed", mul(0.55, 0.75))
		elseif roll < 0.75 then
			set(record, "Volume", function(v) return v * R(0, 0.15) end) -- dropout
		elseif roll < 0.85 then
			set(record, "Volume", mul(1.1, 1.35))
		elseif sound.IsPlaying then
			sound.TimePosition = math.max(sound.TimePosition - R(0.05, 0.18), 0) -- stutter
		end
		record.nextAt = clock + R(0.05, 0.2)
	end

	local function glitchRecord(record)
		if record.class == "Sound" then
			glitchSound(record)
			return
		end

		local part = parts[record.object]
		if part and part.hidden then return end
		restore(record)

		local probability = record.class == "BasePart" and 0.35 or 0.7
		if chance(intensity * probability) then
			local groups = {RULES[record.class]}
			if record.object:IsA("MeshPart") then table.insert(groups, RULES.MeshPart) end
			for _, group in ipairs(groups) do
				for prop, modify in pairs(group) do
					if chance(0.45) then set(record, prop, modify) end
				end
			end

			local object = record.object
			if part and chance(0.3) then
				set(record, "LocalTransparencyModifier", function() return R(0.4, 1) end)
			elseif record.class == "ParticleEmitter" and object.Enabled and chance(intensity * 0.5) then
				object:Emit(rng:NextInteger(2, 10))
			elseif record.class == "ImageLabel" then
				set(record, "ImageColor3", anyColor)
			end
			record.nextAt = clock + R(0.03, 0.18)
		else
			record.nextAt = clock + R(0.1, 0.5)
		end
	end

	local function syncEvent()
		for _, record in pairs(records) do
			record.nextAt = 0
		end
		for c = 1, 3 do nextOffset[c] = 0 end
	end

	local function advance(dt)
		clock += dt

		if clock >= switchAt then
			local list = {"ERRATIC", "RGB", "FRAGMENT", "OVERLOAD"}
			local previous = personality
			personality = list[rng:NextInteger(1, clock < 2 and 3 or 4)]
			if personality == previous then personality = previous == "RGB" and "ERRATIC" or "RGB" end
			switchAt = clock + R(0.25, 1.1)
		end

		if clock >= nextBurst then
			if chance(0.3) then
				calmUntil = clock + R(0.3, 0.9)
			else
				burstUntil = clock + R(0.12, 0.5)
				syncEvent() -- everything corrupts at once
			end
			nextBurst = clock + R(0.7, 2.2)
		end

		intensity = 0.15 + 0.3 * math.min(clock / 4, 1) + math.noise(clock * 1.7, 3.1) * 0.2
		if clock < burstUntil then intensity = 1 end
		if clock < calmUntil then intensity = 0.05 end
		intensity = math.clamp(intensity, 0.05, 1)

		local boost = (personality == "RGB" or personality == "OVERLOAD") and 1 or 0.35
		for c = 1, 3 do
			if clock >= nextOffset[c] then
				local spread = (0.3 + 2.5 * intensity) * boost
				offsets[c] = Vector3.new(R(-spread, spread), R(-spread, spread) * 0.4, R(-spread, spread) * 0.5)
				alphas[c] = chance(intensity * (0.4 + boost)) and R(0.45, 0.85) or 1
				nextOffset[c] = clock + R(0.04, 0.22)
			end
		end

		if clock >= nextFragment and (personality == "FRAGMENT" or personality == "OVERLOAD") then
			fragmentSection = rng:NextInteger(1, 3)
			fragmentUntil = clock + R(0.06, 0.2)
			ghostOffset = CFrame.new(-direction * R(1, 2 + 6 * intensity)
				+ Vector3.new(R(-2, 2), R(-1, 1), R(-2, 2)) * intensity)
				* CFrame.Angles(0, 0, R(-0.35, 0.35) * intensity)
			nextFragment = clock + R(0.15, 0.6)
		end

		for _, record in pairs(records) do
			if clock >= record.nextAt then
				glitchRecord(record)
			end
		end
	end

	-------------------------------------------------- Follow the entity
	local function worldCFrame(object)
		if object and object:IsA("Attachment") then return object.WorldCFrame end
		if object and object:IsA("BasePart") then return object.CFrame end
		return root.CFrame
	end

	local function follow()
		local rootCFrame = root.CFrame
		local fragmenting = clock < fragmentUntil

		for source, part in pairs(parts) do
			for c, copy in ipairs(part.copies) do
				copy.CFrame = source.CFrame + rootCFrame:VectorToWorldSpace(offsets[c])
				copy.Transparency = alphas[c]
			end
			if fragmenting and part.section == fragmentSection then
				part.ghost.CFrame = ghostOffset.Rotation * source.CFrame.Rotation
					+ source.Position + ghostOffset.Position
				part.ghost.Transparency = source.Transparency
				if not part.hidden then
					part.hidden = true
					set(part.record, "LocalTransparencyModifier", function() return 1 end)
				end
			elseif part.hidden then
				part.hidden = false
				part.ghost.Transparency = 1
				restore(part.record, "LocalTransparencyModifier")
			end
		end

		local extra = fragmenting and ghostOffset.Position or Vector3.zero
		for _, mirror in pairs(mirrors) do
			for c, entry in ipairs(mirror.hosts) do
				local shift = rootCFrame:VectorToWorldSpace(offsets[c]) + extra
				for i, host in ipairs(entry.parts) do
					host.CFrame = worldCFrame(entry.anchors[i]) + shift
				end
				if not frozen then
					entry.effect.Enabled = alphas[c] < 1
				end
			end
		end
	end

	-------------------------------------------------- CeaseStop and cleanup
	local function setFrozen(value)
		if frozen == value then return end
		frozen = value
		for source, mirror in pairs(mirrors) do
			if source:IsA("ParticleEmitter") then
				for _, entry in ipairs(mirror.hosts) do
					entry.effect.TimeScale = value and 0 or source.TimeScale
				end
			end
		end
		if value then
			-- Visuals hold their state; audio returns to normal so it cannot stick
			for _, record in pairs(records) do
				if record.class == "Sound" then restore(record) end
			end
		end
	end

	local function cleanup()
		if finished then return end
		finished = true
		RunService:UnbindFromRenderStep(BIND)
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		local objects = {}
		for object in pairs(records) do table.insert(objects, object) end
		for _, object in ipairs(objects) do
			unregister(object)
		end
		folder:Destroy()
		getgenv().RipperGlitchCleanup = nil
	end

	getgenv().RipperGlitchCleanup = cleanup

	table.insert(connections, model.DescendantAdded:Connect(function(object)
		task.defer(register, object)
	end))
	table.insert(connections, model.DescendantRemoving:Connect(unregister))
	table.insert(connections, model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(workspace) then cleanup() end
	end))

	for _, object in ipairs(model:GetDescendants()) do
		register(object)
	end

	RunService:BindToRenderStep(BIND, Enum.RenderPriority.Last.Value, function(dt)
		if not root.Parent then
			cleanup()
			return
		end

		local moved = root.Position - lastPosition
		lastPosition = root.Position
		if moved.Magnitude > 0.01 then direction = moved.Unit end

		local ok, err = pcall(function()
			setFrozen(getgenv().CeaseStop == true)
			if not frozen then
				advance(math.min(dt, 1 / 30))
			end
			follow()
		end)
		if not ok then
			warn("Ripper corruption error:", err)
			cleanup()
		end
	end)
end

entity:SetCallback("OnSpawned", function()
	print("Entity has spawned")

	StartCeaseWatcher(entity)

	task.spawn(function()
		CheckHiding()
	end)

	if hidingMode then
		light(4, Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 0, 0))
	else
		light(2, Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 0, 0))
	end

	if entity.Model then
		StartRipperCorruption(entity.Model)
	end

	task.spawn(function()
		if not hidingMode then
			local sound5 = Instance.new("Sound")
			sound5.PlaybackSpeed = 1
			sound5.Volume = 1.8
			sound5.SoundId = "rbxassetid://101665501585468"
			sound5.Parent = workspace
			CeaseTrack(sound5)
			sound5:Play()

			CWait(7)
			sound5:Destroy()
		end
	end)
end)

entity:SetCallback("OnStartMoving", function()
	print("Entity has started moving")
end)

local hasTriggered = false

entity:SetCallback("OnEnterRoom", function(room: Model, firstTime: boolean)
	-- 1. Room furniture explosion effects (kept as in the original)
end)

entity:SetCallback("OnLookAt", function(lineOfSight: boolean)
	if lineOfSight == true then

	else

	end
end)

entity:SetCallback("OnRebounding", function(startOfRebound: boolean)
	if startOfRebound == true then
		print("Entity has started rebounding")
	else
		print("Entity has finished rebounding")
	end
end)

entity:SetCallback("OnDespawning", function()
	print("Entity is despawning")

	task.spawn(function()
		CheckNoHidingCount()
	end)
end)

entity:SetCallback("OnDespawned", function()
	print("Entity has despawned")
end)

local workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

---====== Berserk Ripper jumpscare ======---

local GUI_URL = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/Place_131351567799504_Frame_Jumpscare_Ripper_1790262146.txt"
local GUI_FILE = "Jumpscare_Ripper.txt"
local CAMERA_BIND = "RipperBerserkCamera"
local OWNER_TAG = "RipperBerserk"

local GrainSettings = {
	Size = 50,
	Speed = 100
}

local jumpscareRunning = false
local rng = Random.new()

local function SetAllParticlesTimeScale(model, timescale)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			descendant.TimeScale = timescale
		end
	end
end

local function LoadRipperUI(mainUI)
	for _, child in ipairs(mainUI:GetChildren()) do
		if child:GetAttribute(OWNER_TAG) then
			child:Destroy()
		end
	end

	if not isfile(GUI_FILE) then
		writefile(GUI_FILE, game:HttpGet(GUI_URL))
	end

	local object = game:GetObjects(getcustomasset(GUI_FILE))[1]
	if not object then
		return nil, nil
	end
	object:SetAttribute(OWNER_TAG, true)
	object.Parent = mainUI

	local ui = object.Name == "Jumpscare_Ripper" and object
		or object:FindFirstChild("Jumpscare_Ripper", true)
	return ui, object
end

local function isImage(object)
	return object:IsA("ImageLabel") or object:IsA("ImageButton")
end

-- The largest image that is not grain or static is treated as the Ripper face
local function findFace(ui)
	local viewport = workspace.CurrentCamera.ViewportSize
	local best, bestArea = nil, 0
	local candidates = ui:GetDescendants()
	table.insert(candidates, ui)
	for _, object in ipairs(candidates) do
		if isImage(object) and object.Image ~= ""
			and not object.Name:match("^GrainImage")
			and object.Name ~= "Static" and object.Name ~= "Crash" then
			local size = object.Size
			local area = math.abs((size.X.Scale * viewport.X + size.X.Offset)
				* (size.Y.Scale * viewport.Y + size.Y.Offset))
			if area > bestArea then
				best, bestArea = object, area
			end
		end
	end
	return best
end

local function RunBerserkJumpscare(entityModel, primaryPart, sound)
	local player = Players.LocalPlayer
	local mainUI = player.PlayerGui:WaitForChild("MainUI")

	local temporary, connections = {}, {}
	local aborted = false
	local ui, root, staticSound, staticVolume, crash

	table.insert(connections, player.CharacterAdded:Connect(function()
		aborted = true
	end))

	local function cleanup()
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		for _, object in ipairs(temporary) do
			object:Destroy()
		end
		if staticSound and staticSound.Parent then
			staticSound:Stop()
			staticSound.Volume = staticVolume
		end
		if crash and crash.Parent and crash:IsA("Sound") then
			crash:Stop()
		end
		if root then
			root:Destroy()
		end
		sound:Stop()
		sound:Destroy()
	end
	getgenv().RipperJumpscareCleanup = function()
		aborted = true
	end

	local ok, err = pcall(function()
		ui, root = LoadRipperUI(mainUI)
		if not ui then
			warn("Ripper: Can't find Jumpscare_Ripper GUI")
			return
		end
		ui.Visible = false

		local static = ui:FindFirstChild("Static", true) or mainUI:FindFirstChild("Static", true)
		crash = ui:FindFirstChild("Crash", true) or mainUI:FindFirstChild("Crash", true)
		if static and static:IsA("Sound") then
			staticSound, staticVolume = static, static.Volume
		end
		local staticImage = static and static:IsA("GuiObject") and static:IsDescendantOf(ui) and static or nil
		local crashImage = crash and crash:IsA("GuiObject") and crash:IsDescendantOf(ui) and crash or nil

		-- Grain
		local grains = {}
		for i = 0, 11 do
			local image = ui:FindFirstChild("GrainImage" .. i, true)
			if image then
				image.ImageTransparency = 1
				table.insert(grains, image)
			end
		end

		-- Face and temporary channel copies
		local face = findFace(ui)
		local parent, faceSize, center, faceRotation
local faceColor, faceAlpha = Color3.new(1, 1, 1), 0
		local channels, ghosts, slices = {}, {}, {}

		if face then
			parent = face.Parent
			faceSize, faceRotation = face.Size, face.Rotation
			faceColor, faceAlpha = face.ImageColor3, face.ImageTransparency
			local a, p = face.AnchorPoint, face.Position
			center = UDim2.new(
				p.X.Scale + (0.5 - a.X) * faceSize.X.Scale, p.X.Offset + (0.5 - a.X) * faceSize.X.Offset,
				p.Y.Scale + (0.5 - a.Y) * faceSize.Y.Scale, p.Y.Offset + (0.5 - a.Y) * faceSize.Y.Offset
			)
			face.AnchorPoint = Vector2.new(0.5, 0.5)
			face.Position = center
			local z = face.ZIndex
			face.ZIndex = z + 2

			local function copy(newParent, zIndex)
				local wasArchivable = face.Archivable
				face.Archivable = true
				local clone = face:Clone()
				face.Archivable = wasArchivable
				for _, child in ipairs(clone:GetChildren()) do
					if child:IsA("GuiObject") or child:IsA("Sound") or child:IsA("LuaSourceContainer") then
						child:Destroy()
					end
				end
				clone.Name = "RipperGlitchCopy"
				clone.BackgroundTransparency = 1
				clone.ZIndex = zIndex
				clone.Visible = false
				clone.Parent = newParent
				table.insert(temporary, clone)
				return clone
			end

			for i, color in ipairs({Color3.new(1, 0, 0), Color3.new(0, 1, 0), Color3.new(0, 0, 1)}) do
				channels[i] = {image = copy(parent, z + 1), color = color, offset = Vector2.zero, alpha = 0.5, nextMove = 0}
			end
			for i = 1, 4 do
				ghosts[i] = copy(parent, z)
			end
			for i = 1, 8 do
				local frame = Instance.new("Frame")
				frame.Name = "RipperGlitchSlice"
				frame.BackgroundTransparency = 1
				frame.BorderSizePixel = 0
				frame.ClipsDescendants = true
				frame.ZIndex = z + 3
				frame.Visible = false
				frame.Parent = parent
				table.insert(temporary, frame)
				slices[i] = {frame = frame, image = copy(frame, z + 4), shift = 0}
			end

			for _, grain in ipairs(grains) do
				grain.ZIndex = z + 6
			end
			if staticImage then staticImage.ZIndex = z + 5 end
			if crashImage then crashImage.ZIndex = z + 7 end
		else
			warn("Ripper: no face image found, only grain and static will play")
		end

		-- State
		local elapsed = 0
		local personality, switchAt, nextPose = "ERRATIC", 0, 0
		local pose = {x = 0, y = 0, w = 1, h = 1, r = 0, alpha = 0, color = Color3.new(1, 1, 1)}
		local grainIndex, nextGrain, grainFreeze = 1, 0, 0
		local nextStatic, nextAudio, muteUntil, nextGhost = 0, 0, 0, 0
		local fragmentUntil, nextFragment = 0, 0.5
		local stage = ""

		local function fragment(duration, strength)
			fragmentUntil = elapsed + duration
			for _, slice in ipairs(slices) do
				slice.shift = rng:NextNumber(-strength, strength)
			end
		end

		local function enter(name)
			if stage == name then return false end
			stage = name
			return true
		end

		local function updateGrain(intensity)
			if elapsed < nextGrain or elapsed < grainFreeze or #grains == 0 then return end
			grains[grainIndex].ImageTransparency = 1
			grainIndex = (grainIndex - 1 + rng:NextInteger(1, math.max(#grains - 1, 1))) % #grains + 1
			local grain = grains[grainIndex]
			grain.ImageTransparency = math.clamp(0.85 - 0.65 * intensity + rng:NextNumber(-0.15, 0.15), 0.1, 0.95)
			grain.ImageColor3 = Color3.new(1, 1, 1)

			local interval = 1 / (40 * GrainSettings.Speed * 0.02) * rng:NextNumber(0.6, 5 - 4 * intensity)
			if rng:NextNumber() < 0.15 * intensity then
				interval = 0.008 -- burst
			elseif rng:NextNumber() < 0.06 then
				grainFreeze = elapsed + rng:NextNumber(0.08, 0.2)
			end
			nextGrain = elapsed + interval
		end

		local function updateStatic(intensity)
			if elapsed < nextStatic then return end
			local burst = rng:NextNumber() < 0.15 + 0.5 * intensity
			if staticImage and isImage(staticImage) then
				staticImage.ImageTransparency = burst and rng:NextNumber(0.25, 0.55) or rng:NextNumber(0.75, 1)
				staticImage.Rotation = rng:NextNumber() < 0.5 and 180 or 0
			elseif staticImage then
				staticImage.Visible = burst
			end
			if staticSound then
				staticSound.Volume = burst and 3 * intensity + 0.5 or 1.5 * intensity
			end
			if crashImage then
				crashImage.Visible = burst and intensity > 0.6 and rng:NextNumber() < 0.4
			end
			nextStatic = elapsed + rng:NextNumber(0.03, 0.22 - 0.16 * intensity)
		end

		local function updateAudio(intensity)
			if elapsed >= nextAudio then
				if personality == "FROZEN" then
					muteUntil = elapsed + 0.09
				else
					sound.PlaybackSpeed = personality == "OVERLOAD" and rng:NextNumber(1.1, 1.45)
						or personality == "CORRUPTED" and rng:NextNumber(0.7, 0.95)
						or rng:NextNumber(0.9, 1.1)
					if personality == "OVERLOAD" then
						sound.TimePosition = math.max(sound.TimePosition - 0.12, 0) -- stutter
					end
				end
				nextAudio = elapsed + rng:NextNumber(0.12, 0.4) * (1.4 - intensity)
			end
			sound.Volume = elapsed < muteUntil and 0 or 1 + intensity * 0.8
		end

		local function chooseBehavior(intensity)
			if elapsed >= switchAt then
				local list = intensity < 0.3 and {"ERRATIC", "CORRUPTED"}
					or {"ERRATIC", "CORRUPTED", "OVERLOAD", "FROZEN"}
				local previous = personality
				personality = list[rng:NextInteger(1, #list)]
				if personality == previous then
					personality = previous == "ERRATIC" and "CORRUPTED" or "ERRATIC"
				end
				switchAt = elapsed + (personality == "FROZEN" and rng:NextNumber(0.07, 0.16) or rng:NextNumber(0.18, 0.55))
				nextPose, nextAudio = 0, 0
			end

			if personality == "FROZEN" or elapsed < nextPose then return end
			local k = 0.3 + intensity
			pose.color = faceColor
			pose.alpha = faceAlpha
			if personality == "ERRATIC" then
				pose.x, pose.y = rng:NextNumber(-0.12, 0.12) * k, rng:NextNumber(-0.09, 0.09) * k
				pose.r = rng:NextNumber(-22, 22) * k
				pose.w = rng:NextNumber(0.85, 1.25)
				pose.h = pose.w * rng:NextNumber(0.85, 1.15)
				nextPose = elapsed + rng:NextNumber(0.04, 0.14)
			elseif personality == "CORRUPTED" then
				pose.x, pose.y = rng:NextNumber(-0.04, 0.04), rng:NextNumber(-0.03, 0.03)
				pose.r = rng:NextNumber(-6, 6)
				pose.w, pose.h = rng:NextNumber(0.9, 1.3 + intensity * 0.3), rng:NextNumber(0.7, 1.2)
				pose.alpha = math.clamp(faceAlpha + rng:NextNumber(0, 0.45), 0, 0.7)
				nextPose = elapsed + rng:NextNumber(0.07, 0.18)
			else
				pose.x, pose.y = rng:NextNumber(-0.18, 0.18) * k, rng:NextNumber(-0.14, 0.14) * k
				pose.r = rng:NextNumber(-40, 40) * intensity
				pose.w = rng:NextNumber(0.5, 1.5 + intensity)
				pose.h = rng:NextNumber(0.5, 1.5 + intensity)
				if rng:NextNumber() < 0.25 then
					pose.color = Color3.fromRGB(255, rng:NextInteger(40, 120), rng:NextInteger(40, 120))
				end
				nextPose = elapsed + rng:NextNumber(0.035, 0.08)
			end
		end

		local function render(intensity, separation)
			if not face then return end
			local fragmented = elapsed < fragmentUntil

			if elapsed >= nextGhost then
				for i = #ghosts, 1, -1 do
					local source = i == 1 and face or ghosts[i - 1]
					local ghost = ghosts[i]
					ghost.Position, ghost.Size, ghost.Rotation = source.Position, source.Size, source.Rotation
					ghost.ImageColor3 = Color3.fromRGB(150 - i * 20, 20, 30)
					ghost.ImageTransparency = 0.5 + i * 0.1
					ghost.Visible = intensity > 0.25
				end
				nextGhost = elapsed + 0.05
			end

			local position = center + UDim2.fromScale(pose.x, pose.y)
			local size = UDim2.new(
				faceSize.X.Scale * pose.w, faceSize.X.Offset * pose.w,
				faceSize.Y.Scale * pose.h, faceSize.Y.Offset * pose.h
			)
			face.Visible = not fragmented
			face.Position, face.Size = position, size
			face.Rotation = faceRotation + pose.r
			face.ImageColor3, face.ImageTransparency = pose.color, pose.alpha

			for _, channel in ipairs(channels) do
				if elapsed >= channel.nextMove then
					local spread = separation * (0.4 + intensity)
					channel.offset = Vector2.new(rng:NextNumber(-spread, spread), rng:NextNumber(-spread, spread) * 0.35)
					channel.alpha = rng:NextNumber(0.35, 0.85 - 0.3 * intensity)
					channel.nextMove = elapsed + rng:NextNumber(0.03, 0.14)
				end
				local image = channel.image
				image.Visible = not fragmented
				image.Position = position + UDim2.fromScale(channel.offset.X, channel.offset.Y)
				image.Size, image.Rotation = size, face.Rotation
				image.ImageColor3, image.ImageTransparency = channel.color, channel.alpha
			end

			local area = parent.AbsoluteSize
			local w = size.X.Scale * area.X + size.X.Offset
			local h = size.Y.Scale * area.Y + size.Y.Offset
			local left = position.X.Scale * area.X + position.X.Offset - w / 2
			local top = position.Y.Scale * area.Y + position.Y.Offset - h / 2
			local height = h / #slices
			for i, slice in ipairs(slices) do
				slice.frame.Visible = fragmented
				if fragmented then
					local offset = (i - 1) * height
					slice.frame.Position = UDim2.fromOffset(left + slice.shift * area.X, top + offset)
					slice.frame.Size = UDim2.fromOffset(w, math.ceil(height))
					slice.image.AnchorPoint = Vector2.new(0.5, 0.5)
					slice.image.Position = UDim2.fromOffset(w / 2, h / 2 - offset)
					slice.image.Size = UDim2.fromOffset(w, h)
					slice.image.Rotation = 0
					slice.image.ImageColor3 = i % 3 == 0 and Color3.fromRGB(255, 60, 60) or faceColor
					slice.image.ImageTransparency = faceAlpha
					slice.image.Visible = true
				end
			end
		end

		-- Phase A: signal interruption
		ui.Visible = true
		if staticSound then
			staticSound.Volume = 3
			staticSound:Play()
		end
		if crash and crash:IsA("Sound") then
			crash:Play()
		end
		sound:Play()

		while elapsed < 4.2 and not aborted and ui.Parent do
			local dt = math.min(RunService.RenderStepped:Wait(), 1 / 30)
			elapsed += dt
			local intensity = math.clamp((elapsed - 0.35) / 2.35, 0, 1)
			local separation = 0.035

			if elapsed < 0.35 then
				intensity = 0.8
				pose.alpha = (elapsed % 0.12 < 0.05) and faceAlpha or 1
				pose.x = elapsed % 0.2 < 0.1 and -0.2 or 0.15
			elseif elapsed < 2.7 then
				-- Phases B and C: corrupted manifestation, then overload
				chooseBehavior(intensity)
				updateAudio(intensity)
				if elapsed >= nextFragment and intensity > 0.25 then
					fragment(rng:NextNumber(0.05, 0.14), 0.04 + 0.1 * intensity)
					nextFragment = elapsed + rng:NextNumber(0.25, 0.7)
				end
			elseif elapsed < 3.0 then
				-- Phase D: frozen frame
				if enter("freeze") then
					sound.Volume = 0
					if staticSound then staticSound.Volume = 0 end
					fragmentUntil = 0
					pose.x, pose.y, pose.r, pose.w, pose.h = 0, 0, 0, 1, 1
					pose.color, pose.alpha = faceColor, faceAlpha
				end
			elseif elapsed < 3.25 then
				-- RGB separation burst
				if enter("split") then
					sound.Volume, sound.PlaybackSpeed = 2, 0.6
					for _, channel in ipairs(channels) do channel.nextMove = 0 end
				end
				separation = 0.14
			elseif elapsed < 3.9 then
				-- Stepped enlargement with duplication bursts
				local p = (elapsed - 3.25) / 0.65
				local step = math.floor(p * p * 6)
				local scale = 1 + step * 0.22
				pose.w, pose.h = scale * rng:NextNumber(0.92, 1.08), scale * rng:NextNumber(0.92, 1.08)
				pose.x, pose.y = rng:NextNumber(-0.02, 0.02) * step, rng:NextNumber(-0.02, 0.02) * step
				pose.r = (step % 2 == 0 and 1 or -1) * step * 3
				sound.PlaybackSpeed = 0.7 + step * 0.13
				separation = 0.03 + step * 0.012
				if enter("grow" .. step) and step % 2 == 1 then
					fragment(0.07, 0.15)
				end
			else
				-- Phase E: final impact
				if enter("impact") then
					sound.TimePosition = 0
					sound.PlaybackSpeed, sound.Volume = 1.3, 2.5
					sound:Play()
					if crash and crash:IsA("Sound") then
						crash:Play()
					end
					fragment(0.12, 0.3)
				end
				local collapse = math.clamp((elapsed - 4.05) / 0.15, 0, 1)
				pose.w, pose.h = 2.8 + collapse * 2, math.max(2.8 * (1 - collapse) ^ 3, 0.01)
				pose.x, pose.y, pose.r = 0, 0, 0
				separation = 0.18
			end

			if stage ~= "freeze" then
				updateGrain(intensity)
				updateStatic(intensity)
			end
			render(intensity, separation)
		end
	end)

	if not ok then
		warn("Ripper jumpscare error:", err)
	end
	cleanup()
	getgenv().RipperJumpscareCleanup = nil
	return aborted
end

entity:SetCallback("OnDamagePlayer", function(newHealth)
	if newHealth == 0 then
		print("Entity has killed the player")
		return
	end
	print("Entity has damaged the player")

	if jumpscareRunning then return end

	local model = workspace:WaitForChild("RipperBla")
	local part = model.Ripe
	assert(part, "Model has no Ripe part")

	local player = Players.LocalPlayer
	local hrp = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")

	part.Anchored = true

	task.wait(0.7)

	local current = player.Character
	if not current or current:GetAttribute("Hiding") or jumpscareRunning then
		return
	end
	jumpscareRunning = true

	task.spawn(function()
		local character = player.Character or player.CharacterAdded:Wait()
		local humanoid = character:WaitForChild("Humanoid", 5)
		local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
		local camera = workspace.CurrentCamera

		local entityModel = workspace:FindFirstChild("RipperBla")
		local primaryPart = entityModel and entityModel:FindFirstChild("Ripe")

		if not (entityModel and humanoid and humanoidRootPart and primaryPart and camera) then
			jumpscareRunning = false
			return
		end

		if getgenv().RipperJumpscareCleanup then
			pcall(getgenv().RipperJumpscareCleanup)
		end

		-- Lock movement and controls
		local originalWalkSpeed = humanoid.WalkSpeed
		local originalJumpPower = humanoid.JumpPower
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0

		local controlsModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
		controlsModule:Disable()

		SetAllParticlesTimeScale(entityModel, 1)

		local ripeAttachment = primaryPart:FindFirstChild("Attachment", true)
		if ripeAttachment then
			local emitter = ripeAttachment:FindFirstChild("Face1")
			if emitter then
				emitter.Texture = "rbxassetid://12737595583"
				emitter.Size = NumberSequence.new(10)
				emitter.Squash = NumberSequence.new(0)
				emitter.Enabled = true
				emitter:Emit(20)
				task.wait(0.1)
				emitter.TimeScale = 0
			end
		end

		-- Camera
		local originalType = camera.CameraType
		local originalSubject = camera.CameraSubject
		local originalFov = camera.FieldOfView
		camera.CameraType = Enum.CameraType.Scriptable

		local startCFrame = camera.CFrame
		local look = startCFrame.Rotation
		local cameraTime, nextImpulse = 0, 0
		local impulse = Vector3.zero

		RunService:BindToRenderStep(CAMERA_BIND, Enum.RenderPriority.Camera.Value + 1, function(dt)
			cameraTime += dt
			if primaryPart.Parent then
				local target = CFrame.lookAt(startCFrame.Position, primaryPart.Position).Rotation
				look = look:Lerp(target, 1 - math.exp(-12 * dt))
			end

			local final = cameraTime > 3.2
			local power = math.clamp(cameraTime / 4, 0.15, 1)
			if cameraTime >= nextImpulse then
				impulse = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1.5, 1.5)) * power
				nextImpulse = cameraTime + (final and 0.07 or rng:NextNumber(0.12, 0.45))
			end
			impulse *= math.exp(-10 * dt)

			local frozen = cameraTime > 2.75 and cameraTime < 3.05
			local shake = frozen and 0 or power * power * (final and 0.09 or 0.04)
			camera.CFrame = CFrame.new(startCFrame.Position) * look
				* CFrame.Angles(
					math.noise(cameraTime * 25, 1.5) * shake + impulse.Y * 0.03,
					math.noise(cameraTime * 25, 6.5) * shake + impulse.X * 0.03,
					math.noise(cameraTime * 18, 9.5) * shake * 2 + impulse.Z * 0.09
				)
			camera.FieldOfView = originalFov - (final and 20 * math.min(cameraTime - 3.2, 1) or 0)
				+ (frozen and 0 or impulse.Magnitude * 3)
		end)

		local function restore()
			RunService:UnbindFromRenderStep(CAMERA_BIND)
			camera.FieldOfView = originalFov
			camera.CameraType = originalType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or originalType
			local newHumanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			camera.CameraSubject = (originalSubject and originalSubject.Parent) and originalSubject or newHumanoid
			controlsModule:Enable()
			if humanoid.Parent and humanoid.Health > 0 then
				humanoid.WalkSpeed = originalWalkSpeed
				humanoid.JumpPower = originalJumpPower
			end
		end

		task.wait(0.35)
		SetAllParticlesTimeScale(entityModel, 0)

		local ok, Jumpscare = pcall(GetGitSound, "https://github.com/eoyoustme/back/raw/main/Kill_with_static.mp3", "Kill")
		if not ok then
			warn("Ripper: jumpscare audio failed:", Jumpscare)
			Jumpscare = Instance.new("Sound")
		end
		Jumpscare.Parent = workspace
		Jumpscare.Volume = 1
		Jumpscare.PlaybackSpeed = 1

		-- Mute the entity
		for _, descendant in ipairs(entityModel:GetDescendants()) do
			if descendant:IsA("Sound") then
				descendant.Playing = false
				descendant.Volume = 0
			end
		end

		local startedAt = os.clock()
local aborted = RunBerserkJumpscare(entityModel, primaryPart, Jumpscare)

-- Never kill the player before the full sequence time has passed
local remaining = 4.2 - (os.clock() - startedAt)
if not aborted and remaining > 0 then
	task.wait(remaining)
end

		if aborted then
			restore()
			jumpscareRunning = false
			return
		end

		-- Kill the player
		if humanoid.Parent then humanoid.Health = 0 end

		pcall(function()
			ReplicatedStorage.GameStats["Player_" .. player.Name].Total.DeathCause.Value = "Ripper"
		end)

		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://4988621968"
		sound.Volume = 7
		sound.PlaybackSpeed = 0.6
		sound.Parent = workspace
		sound.Ended:Connect(function()
			sound:Destroy()
		end)
		sound:Play()

		if entityModel.Parent then
			entityModel:Destroy()
		end

		restore()
	end)
end)

--[[

DEVELOPER NOTE:
By overwriting 'CrucifixionOverwrite' the default crucifixion callback will be replaced with your custom callback.

entity:SetCallback("CrucifixionOverwrite", function()
    print("Custom crucifixion callback")
end)

]]--

---====== Run entity ======---

entity:Run(true)
