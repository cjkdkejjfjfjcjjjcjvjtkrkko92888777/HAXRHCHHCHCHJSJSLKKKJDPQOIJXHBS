------------------------------------------------------------------
-- CEASE SYSTEM
-- getgenv().CeaseStop = true  -> đóng băng toàn bộ
-- getgenv().CeaseStop = false / nil -> chạy lại
------------------------------------------------------------------
local RunService = game:GetService("RunService")
local RealTweenService = game:GetService("TweenService")

local AllTweens = setmetatable({}, {__mode = "k"}) -- [tween] = props
local PausedTweens = {}
local Tracked = setmetatable({}, {__mode = "k"})
local Saved = { Sound = {}, Particle = {}, Track = {}, Beam = {} }
local CeaseActive = false
local CeaseToken = 0
local CeaseClock = 0

-- Proxy: mọi TweenService:Create của script đều được ghi nhận để pause được
local TweenService = setmetatable({}, {
	__index = function(_, key)
		if key == "Create" then
			return function(_, inst, info, props)
				local tw = RealTweenService:Create(inst, info, props)
				AllTweens[tw] = props
				return tw
			end
		end
		local v = RealTweenService[key]
		if typeof(v) == "function" then
			return function(_, ...)
				return v(RealTweenService, ...)
			end
		end
		return v
	end
})

local function TrackInstance(inst)
	if inst then Tracked[inst] = true end
	return inst
end

-- Đồng hồ không chạy khi freeze (thay cho tick() / os.clock())
RunService.Heartbeat:Connect(function(dt)
	if not CeaseActive then
		CeaseClock += dt
	end
end)

local function CClock()
	return CeaseClock
end

local function WaitCease()
	while CeaseActive do
		RunService.Heartbeat:Wait()
	end
end

-- Các hàm wait "biết đóng băng"
local function CHeartbeat()
	local dt = RunService.Heartbeat:Wait()
	if CeaseActive then
		repeat RunService.Heartbeat:Wait() until not CeaseActive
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

local function CDelay(t, fn, ...)
	local args = table.pack(...)
	task.spawn(function()
		CWait(t)
		fn(table.unpack(args, 1, args.n))
	end)
end

local FREEZE_INFO = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local RESUME_INFO = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local function TweenNumber(from, to, info, callback)
	local v = Instance.new("NumberValue")
	v.Value = from
	v.Changed:Connect(callback)
	local tw = RealTweenService:Create(v, info, {Value = to})
	tw.Completed:Connect(function()
		v:Destroy()
	end)
	tw:Play()
end

local function CollectTargets()
	local sounds, particles, tracks, beams = {}, {}, {}, {}

	local function scan(i)
		if i:IsA("Sound") then
			sounds[i] = true
		elseif i:IsA("ParticleEmitter") then
			particles[i] = true
		elseif i:IsA("Beam") then
			beams[i] = true
		elseif i:IsA("Animator") then
			for _, tr in next, i:GetPlayingAnimationTracks() do
				tracks[tr] = true
			end
		end
	end

	for root in next, Tracked do
		scan(root)
		for _, d in next, root:GetDescendants() do
			scan(d)
		end
	end

	return sounds, particles, tracks, beams
end

local function ApplyCease()
	CeaseActive = true
	CeaseToken += 1

	-- 1) Pause mọi tween của script
	for tw in next, AllTweens do
		if tw.PlaybackState == Enum.PlaybackState.Playing then
			tw:Pause()
			PausedTweens[tw] = true
		end
	end

	-- 2) Sound -> PlaybackSpeed 0, Particle -> TimeScale 0, Beam -> TextureSpeed 0, Animation -> Speed 0 (0.5s)
	local sounds, particles, tracks, beams = CollectTargets()

	for s in next, sounds do
		if Saved.Sound[s] == nil then Saved.Sound[s] = s.PlaybackSpeed end
		RealTweenService:Create(s, FREEZE_INFO, {PlaybackSpeed = 0}):Play()
	end

	for p in next, particles do
		if Saved.Particle[p] == nil then Saved.Particle[p] = p.TimeScale end
		RealTweenService:Create(p, FREEZE_INFO, {TimeScale = 0}):Play()
	end

	for b in next, beams do
		if Saved.Beam[b] == nil then Saved.Beam[b] = b.TextureSpeed end
		RealTweenService:Create(b, FREEZE_INFO, {TextureSpeed = 0}):Play()
	end

	for tr in next, tracks do
		if Saved.Track[tr] == nil then Saved.Track[tr] = tr.Speed end
		TweenNumber(tr.Speed, 0, FREEZE_INFO, function(val)
			pcall(tr.AdjustSpeed, tr, val)
		end)
	end
end

local function ReleaseCease()
	CeaseToken += 1
	local token = CeaseToken

	-- 1) Bật lại loop
	CeaseActive = false

	-- 2) Resume tween đã pause (tween có PlaybackSpeed resume sau 0.8s để không tranh quyền với tween hồi phục)
	for tw in next, PausedTweens do
		local props = AllTweens[tw]
		if props and props.PlaybackSpeed ~= nil then
			task.delay(0.8, function()
				if token == CeaseToken and not CeaseActive and PausedTweens[tw] then
					PausedTweens[tw] = nil
					pcall(tw.Play, tw)
				end
			end)
		else
			PausedTweens[tw] = nil
			pcall(tw.Play, tw)
		end
	end

	-- 3) Tween mọi thứ về giá trị gốc (0.8s)
	for s, orig in next, Saved.Sound do
		pcall(function()
			RealTweenService:Create(s, RESUME_INFO, {PlaybackSpeed = orig}):Play()
		end)
	end
	for p, orig in next, Saved.Particle do
		pcall(function()
			RealTweenService:Create(p, RESUME_INFO, {TimeScale = orig}):Play()
		end)
	end
	for b, orig in next, Saved.Beam do
		pcall(function()
			RealTweenService:Create(b, RESUME_INFO, {TextureSpeed = orig}):Play()
		end)
	end
	for tr, orig in next, Saved.Track do
		TweenNumber(tr.Speed, orig, RESUME_INFO, function(val)
			pcall(tr.AdjustSpeed, tr, val)
		end)
	end

	-- 4) Dọn bảng lưu (bỏ qua nếu giữa chừng bị freeze lại)
	task.delay(0.9, function()
		if token == CeaseToken and not CeaseActive then
			Saved.Sound, Saved.Particle, Saved.Track, Saved.Beam = {}, {}, {}, {}
		end
	end)
end

-- Watcher chạy suốt đời script (các đèn điện vẫn chạy loop sau khi Surge biến mất)
task.spawn(function()
	while true do
		local want = getgenv().CeaseStop == true
		if want and not CeaseActive then
			ApplyCease()
		elseif not want and CeaseActive then
			ReleaseCease()
		end
		RunService.Heartbeat:Wait() -- watcher dùng wait thật
	end
end)

------------------------------------------------------------------
-- SCRIPT GỐC
------------------------------------------------------------------
local breakingb = false

local function GetGitSound(url, name)
	if not isfile(name .. ".mp3") then
		writefile(name .. ".mp3", game:HttpGet(url))
	end

	local sound = Instance.new("Sound")
	sound.SoundId = (getcustomasset or getsynasset)(name .. ".mp3")
	return sound
end

local function LoadModel(file, url)
	if not isfile(file) then
		writefile(file, game:HttpGet(url))
	end

	return game:GetObjects((getcustomasset or getsynasset)(file))[1]
end

local dmg = GetGitSound(
	"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/SFX_Electrocute4.mp3?raw=true",
	"vuidkdjxjccn"
)
dmg.Volume = 0.7
dmg.Parent = workspace
TrackInstance(dmg)

local CameraShaker = require(game.ReplicatedStorage:WaitForChild("CameraShaker"))
local camera = workspace.CurrentCamera

local spawnShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
	camera.CFrame = camera.CFrame * shakeCf
end)

spawnShake:Start()

local function ElectrocutedLight(light)
	local rs = game:GetService("ReplicatedStorage")
	local ts = TweenService
	local cs = game:GetService("CollectionService")

	local lr = rs.GameData.LatestRoom
	local room = workspace.CurrentRooms:FindFirstChild(tostring(lr.Value))
	local fixtures = room and room:FindFirstChild("Assets")
		and room.Assets:FindFirstChild("Light_Fixtures")

	if not fixtures then return end

	local ev = require(rs.ModulesClient.Module_Events)
	local lights = {}
	local models = {}

	for _, v in ipairs(fixtures:GetChildren()) do
		if v:IsA("Model") and v.Name == "LightStand" then
			table.insert(models, v)
		end
	end

	for i = #models, 2, -1 do
		local j = math.random(1, i)
		models[i], models[j] = models[j], models[i]
	end

	for i = 1, math.min(light, #models) do
		table.insert(lights, models[i])
	end

	for _, v in ipairs(lights) do
		ev.breakSingleLight(v)
		CWait(0.2)
	end

	CWait(1.3)

	local elec = GetGitSound(
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/surgeline.mp3?raw=true",
		"bvkdkkxjcjjfjf"
	)

	local sound1 = GetGitSound(
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/Electricity%20Static%2017%20(SFX).mp3?raw=true",
		"hcjisksjxjcj"
	)
	sound1.Volume = 0.4
	sound1.RollOffMaxDistance = 100

	local sound2 = GetGitSound(
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/Electricity%20Static%2023%20(SFX).mp3?raw=true",
		"jvjkdkxjjcg"
	)
	sound2.Volume = 0.4
	sound2.RollOffMaxDistance = 100

	local src = LoadModel(
		"SurgeLocalCenter.txt",
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/Place_74871629393921_Attachment_SurgeLocalCenter_1791729897.txt"
	)

	if not src then return end

	local dmggui = LoadModel(
		"SurgeDamageUi.txt",
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/Place_131351567799504_ScreenGui_SurgeReignitedUI_1792302581.txt"
	)

	dmggui.Parent = game.Players.LocalPlayer.PlayerGui

	for _, stand in ipairs(lights) do
		if stand.Parent then
			for _, p in ipairs(stand:GetDescendants()) do
				if p.Name == "LightFixture" and p:IsA("BasePart") then
					local clone = src:Clone()
					clone.Parent = p
					TrackInstance(clone)

					local a1, a2, beam, beam2
					local active = false

					local hitBeam = false
					local dmgCooldown = false

					for _, v in ipairs(clone:GetChildren()) do
						if v:IsA("Attachment") and v.Name == "SurgeActiveSpark" then
							local hasSound = false

							for _, obj in ipairs(v:GetChildren()) do
								if obj:IsA("Sound") then
									hasSound = true
									break
								end
							end

							if hasSound then
								a1 = v
							else
								a2 = v
							end
						end
					end

					if a1 and a2 then
						beam = a1:FindFirstChild("SparkBeam", true)

						if beam and beam:IsA("Beam") then
							beam.Attachment0 = a2
							beam.Enabled = false
						else
							beam = nil
						end
					end

					if a1 and a2 then
						beam2 = a2:FindFirstChild("SparkBeam", true)
					end

					task.spawn(function()
						local sparks = {}
						local shock = {}
						local sounds = {}

						for _, v in ipairs(clone:GetDescendants()) do
							if v:IsA("Sound") and v.Name == "Sound" then
								v.SoundId = elec.SoundId
								table.insert(sounds, v)
							end

							if v.Name == "SurgeActiveSpark" and v:IsA("Attachment") then
								for _, obj in ipairs(v:GetDescendants()) do
									if obj.Name == "SparkParticle" and obj:IsA("ParticleEmitter") then
										table.insert(sparks, obj)
									end
								end
							elseif v.Name == "SurgeShockLight" and v:IsA("PointLight") then
								table.insert(shock, v)
							end
						end

						local residual = clone:FindFirstChild("SurgeResidual", true)
						local electricity = residual and residual:FindFirstChild("SurgeElectricity", true)

						-- Loop gây sát thương
						task.spawn(function()
							while clone.Parent do
								CWait(0.1)

								if not dmgCooldown and active and a2 and a2.Parent then
									local pla = game:GetService("Players").LocalPlayer
									local char = pla.Character
									local hum = char and char:FindFirstChildOfClass("Humanoid")
									local hrp = char and char:FindFirstChild("HumanoidRootPart")
									local root = hrp and hrp:FindFirstChild("RootAttachment")

									if hum and hrp and root and hum.Health > 0
										and (hrp.Position - p.Position).Magnitude < 10 then

										dmgCooldown = true

										if beam2 and beam2.Parent then
											beam2.Attachment0 = root
											beam2.Enabled = true
										end

										hum:TakeDamage(5)

										local img = dmggui:FindFirstChildWhichIsA("ImageLabel", true)

										if img then
											img.Visible = true
											local cur = (img:GetAttribute("AnimId") or 0) + 1
											img:SetAttribute("AnimId", cur)

											task.spawn(function()
												local start = CClock()

												while img.Parent and img.Visible
													and img:GetAttribute("AnimId") == cur
													and CClock() - start < 2 do
													img.Rotation = 180
													CWait(0.2)

													if not img.Parent or not img.Visible
														or img:GetAttribute("AnimId") ~= cur
														or CClock() - start >= 2 then break end

													img.Rotation = 360
													CWait(0.2)
												end

												if img.Parent and img:GetAttribute("AnimId") == cur then
													img.Visible = false
												end
											end)
										end

										local s = dmg:Clone()
										s.Parent = hrp
										TrackInstance(s)
										s:Play()
										s.Ended:Connect(function()
											s:Destroy()
										end)

										CDelay(1.5, function()
											if beam2 and beam2.Parent then
												beam2.Enabled = false
												beam2.Attachment0 = a2
											end
										end)

										CDelay(4, function()
											dmgCooldown = false
										end)
									end
								end
							end
						end)

						-- Loop chớp điện chính
						task.spawn(function()
							while clone.Parent do
								CWait(math.random(10, 20) / 10)
								if not clone.Parent then break end

								active = true

								CDelay(0.5, function()
									active = false
								end)

								if math.random(1, 2) == 1 then
									local trop = sound1:Clone()
									trop.Parent = p
									TrackInstance(trop)
									trop:Play()
									trop.Ended:Connect(function()
										trop:Destroy()
									end)
								else
									local trop = sound2:Clone()
									trop.Parent = p
									TrackInstance(trop)
									trop:Play()
									trop.Ended:Connect(function()
										trop:Destroy()
									end)
								end

								if a2 and a2.Parent and beam and beam.Parent then
									beam.Enabled = true

									local cf = p.CFrame
									local pos = cf:PointToWorldSpace(Vector3.new(
										math.random(-400, 400) / 100,
										math.random(-400, 400) / 100,
										math.random(-400, 400) / 100
									))

									local rot = a2.WorldCFrame - a2.WorldPosition
									a2.WorldCFrame = CFrame.new(pos) * rot
								end

								for _, v in ipairs(sparks) do
									if v.Parent then
										v.Enabled = true
									end
								end

								for _, sound in ipairs(sounds) do
									if sound.Parent and not sound.IsPlaying then
										if sound.TimeLength > 0 then
											sound.TimePosition = math.random() * sound.TimeLength
										end
										sound:Play()
									end
								end

								for _, v in ipairs(shock) do
									if v.Parent then
										local range = v.Range
										v.Enabled = true

										local fade = ts:Create(
											v,
											TweenInfo.new(0.5),
											{Range = 0}
										)

										fade:Play()

										task.spawn(function()
											fade.Completed:Wait()
											if v.Parent then
												v.Range = range
												v.Enabled = false
											end
										end)
									end
								end

								CDelay(0.3, function()
									for _, v in ipairs(sparks) do
										if v.Parent then
											v.Enabled = false
										end
									end

									if beam and beam.Parent and beam ~= beam2 then
										beam.Enabled = false
									end

									for _, sound in ipairs(sounds) do
										if sound.Parent then
											sound:Stop()
										end
									end
								end)

								CWait(0.5)
							end
						end)

						-- Loop chớp sáng residual
						task.spawn(function()
							while clone.Parent do
								CWait(math.random(15, 30) / 10)
								if not clone.Parent then break end

								if electricity and electricity:IsA("PointLight") and electricity.Parent then
									electricity.Enabled = true
								end

								for _, v in ipairs(sparks) do
									if v.Parent then
										v.Enabled = true
									end
								end

								CWait(0.07)

								if electricity and electricity.Parent then
									electricity.Enabled = false
								end

								for _, v in ipairs(sparks) do
									if v.Parent then
										v.Enabled = false
									end
								end
							end
						end)
					end)
				end
			end
		end
	end
end

local finished = false

local thunder = GetGitSound(
	"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/surge_1.mp3?raw=true",
	"jvkdkxjcjjcj"
)
thunder.Volume = 1.7
thunder.Parent = workspace
TrackInstance(thunder)
thunder:Play()

local surgestart = GetGitSound(
	"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/surgeattackLOUD.mp3?raw=true",
	"jckdlkxnxcjjcjcj"
)
surgestart.Volume = 1.7
surgestart.Parent = workspace
TrackInstance(surgestart)

local rs = game:GetService("ReplicatedStorage")
local lr = rs.GameData.LatestRoom
local conn

conn = lr:GetPropertyChangedSignal("Value"):Connect(function()
	WaitCease() -- nếu đang freeze thì chờ rồi mới xử lý

	local room = workspace.CurrentRooms:FindFirstChild(tostring(lr.Value))
	if not room then return end

	local windows = {}
	local windowFolder = room.Assets:FindFirstChild("Windows")

	for _, v in ipairs(room.Assets:GetChildren()) do
		if v:IsA("Model") and (v.Name == "Window" or v.Name == "Window_Tall") then
			table.insert(windows, v)
		end
	end

	if windowFolder then
		for _, v in ipairs(windowFolder:GetChildren()) do
			if v:IsA("Model") and (v.Name == "Window" or v.Name == "Window_Tall") then
				table.insert(windows, v)
			end
		end
	end

	for _, v in ipairs(room.Assets:GetChildren()) do
		if v:IsA("Model") and (v.Name == "Window" or v.Name == "Window_Tall") then
			table.insert(windows, v)
		end
	end

	task.spawn(function()
		if #windows == 0 and math.random(1, 3) == 1 then
			CWait(0.5)
			ElectrocutedLight(6)
		end
	end)

	if #windows == 0 then return end

	conn:Disconnect()

	CWait(1)

	task.spawn(function()
		while not finished do
			spawnShake:ShakeOnce(
				4,    -- Magnitude (mạnh)
				10,   -- Roughness
				0,    -- FadeIn
				0.09, -- FadeOut
				0,    -- PositionInfluence
				0.8   -- RotationInfluence
			)
			CWait(0.04)
		end
	end)

	surgestart:Play()

	local windowsounds = {}
	local winconn

	for _, model in ipairs(windows) do
		for _, v in ipairs(model:GetDescendants()) do
			if v:IsA("Sound") then
				windowsounds[v] = {
					Volume = v.Volume,
					RollOffMaxDistance = v.RollOffMaxDistance
				}

				v.Volume = v.Volume * 2
				v.RollOffMaxDistance = v.RollOffMaxDistance * 1.5
			end
		end
	end

	winconn = game:GetService("RunService").Heartbeat:Connect(function()
		if not finished then return end

		winconn:Disconnect()

		for v, data in pairs(windowsounds) do
			if v.Parent then
				v.Volume = data.Volume
				v.RollOffMaxDistance = data.RollOffMaxDistance
			end
		end

		table.clear(windowsounds)
	end)

	local starttodie = LoadModel(
		"SurgeDamageUi.txt",
		"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/Place_131351567799504_ScreenGui_SurgeReignitedUI_1792302581.txt"
	)

	starttodie.Parent = game.Players.LocalPlayer.PlayerGui

	local ts = TweenService
	local gui = starttodie

	if gui then
		for _, img in ipairs(gui:GetDescendants()) do
			if img:IsA("ImageLabel") then
				img.Visible = true
				img.Size = UDim2.new(1.5, 0, 1.5, 0)

				ts:Create(img, TweenInfo.new(5), {
					Size = UDim2.new(1.1, 0, 1.1, 0)
				}):Play()

				task.spawn(function()
					if finished and img.Parent then
						img:Destroy()
					end

					while img.Parent and not finished do
						img.Rotation = img.Rotation + 180
						CWait(0.1)
					end
				end)
			end
		end
	end

	local col = Color3.fromRGB(255, 241, 115)
	local cons = {}
	local old = {}
	local active = true

	local function Restore()
		if not active then return end
		active = false

		for _, c in ipairs(cons) do
			c:Disconnect()
		end

		for v, data in pairs(old) do
			if v.Parent then
				v.Color = data.Color
				if data.Brightness ~= nil then
					v.Brightness = data.Brightness
				end
				if data.Enabled ~= nil then
					v.Enabled = data.Enabled
				end
			end
		end
	end

	task.spawn(function()
		while not finished and active do
			CWait(0.05)
		end
		Restore()
	end)

	for _, model in ipairs(windows) do
		for _, v in ipairs(model:GetDescendants()) do
			if finished then
				Restore()
				break
			end

			if v.Name == "SkyBox" or v.Name == "Skybox" then
				if v:IsA("BasePart") then
					old[v] = {
						Color = v.Color
					}

					v.Color = col

					table.insert(cons, v:GetPropertyChangedSignal("Color"):Connect(function()
						if active and v.Parent and v.Color ~= col then
							v.Color = col
						end
					end))
				end
			end

			if v:IsA("PointLight") or v:IsA("SurfaceLight") or v:IsA("SpotLight") then
				if not old[v] then
					old[v] = {
						Color = v.Color,
						Brightness = v.Brightness,
						Enabled = v.Enabled
					}
				end

				v.Color = col
				v.Enabled = true
				v.Brightness = 0.7

				table.insert(cons, v:GetPropertyChangedSignal("Color"):Connect(function()
					if active and v.Parent then
						v.Color = col
					end
				end))

				table.insert(cons, v:GetPropertyChangedSignal("Brightness"):Connect(function()
					if active and v.Parent and v.Brightness ~= 0.5 and v.Brightness ~= 0.7 then
						v.Brightness = 0.7
					end
				end))

				table.insert(cons, v:GetPropertyChangedSignal("Enabled"):Connect(function()
					if active and v.Parent and not v.Enabled then
						v.Enabled = true
					end
				end))

				task.spawn(function()
					while active and v.Parent and not finished do
						v.Brightness = 0.5
						CWait(0.03)

						if not active or finished or not v.Parent then break end

						v.Brightness = 0.7
						CWait(0.03)
					end
				end)
			end
		end
	end

	CDelay(6, function()
		breakingb = true
		ElectrocutedLight(100)

		local pla = game:GetService("Players")
		local rs = game:GetService("ReplicatedStorage")
		local ts = TweenService
		local run = game:GetService("RunService")
		local lpla = pla.LocalPlayer
		local char = lpla.Character or lpla.CharacterAdded:Wait()
		local hrp = char:WaitForChild("HumanoidRootPart")

		local function GetGitSound(url, name)
			if not isfile(name .. ".mp3") then
				writefile(name .. ".mp3", game:HttpGet(url))
			end

			local sound = Instance.new("Sound")
			sound.SoundId = (getcustomasset or getsynasset)(name .. ".mp3")
			return sound
		end

		local idle = GetGitSound(
			"https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/surgeidleLOUD.mp3?raw=true",
			"jgjdkjjchfh"
		)

		local file = "SurgeMoving.txt"
		local url = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/Place_131351567799504_Part_SurgeMoving_1792299088.txt"

		if not isfile(file) then
			writefile(file, game:HttpGet(url))
		end

		local obj = game:GetObjects((getcustomasset or getsynasset)(file))[1]
		if not obj then return end

		local lr = rs.GameData.LatestRoom
		local room = workspace.CurrentRooms:FindFirstChild(tostring(lr.Value))
		local assets = room and room:FindFirstChild("Assets")
		local windows = {}
		local windowFolder = assets:FindFirstChild("Windows")

		if assets then
			if windowFolder then
				for _, v in ipairs(windowFolder:GetChildren()) do
					if v:IsA("Model") and (v.Name == "Window" or v.Name == "Window_Tall") then
						table.insert(windows, v)
					end
				end
			end

			for _, v in ipairs(assets:GetChildren()) do
				if v:IsA("Model") and (v.Name == "Window" or v.Name == "Window_Tall") then
					table.insert(windows, v)
				end
			end
		end

		if #windows == 0 then
			obj:Destroy()
			idle:Destroy()
			return
		end

		local win = windows[math.random(1, #windows)]
		obj.Parent = workspace
		TrackInstance(obj)
		obj:PivotTo(win:GetPivot())

		local spawnTime = CClock()
		local ending = false

		for _, v in ipairs(obj:GetDescendants()) do
			if v:IsA("Sound") then
				v.SoundId = idle.SoundId
				v.Volume = v.Volume * 2
			end
		end

		if obj:IsA("BasePart") then
			for _, v in ipairs(obj:GetChildren()) do
				if v:IsA("Sound") then
					v.SoundId = idle.SoundId
				end
			end
		end

		CWait(1)

		local function GetOrigin()
			if obj:IsA("BasePart") then
				return obj.Position
			elseif obj:IsA("Model") then
				return obj:GetPivot().Position
			end
		end

		local part
		if obj:IsA("BasePart") then
			part = obj
		elseif obj:IsA("Model") then
			part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
		end

		if not part then
			obj:Destroy()
			idle:Destroy()
			return
		end

		local hitbox = Instance.new("Part")
		hitbox.Name = "SurgeHitbox"
		hitbox.Size = Vector3.new(80, 80, 80)
		hitbox.Transparency = 1
		hitbox.CanCollide = false
		hitbox.CanTouch = false
		hitbox.CanQuery = false
		hitbox.Massless = true
		hitbox.Anchored = false
		hitbox.CFrame = part.CFrame
		hitbox.Parent = workspace

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = part
		weld.Part1 = hitbox
		weld.Parent = hitbox

		local rooms = workspace:WaitForChild("CurrentRooms")
		local parts = {}

		local function AddPart(v)
			if v:IsA("BasePart") and not v:IsDescendantOf(obj) then
				if not table.find(parts, v) then
					table.insert(parts, v)
				end
			end
		end

		local function RemovePart(v)
			local i = table.find(parts, v)
			if i then
				table.remove(parts, i)
			end
		end

		for _, v in ipairs(rooms:GetDescendants()) do
			AddPart(v)
		end

		local addConn = rooms.DescendantAdded:Connect(AddPart)
		local remConn = rooms.DescendantRemoving:Connect(RemovePart)

		local beams = {}
		local paused = {}
		local targets = {}

		for _, v in ipairs(obj:GetDescendants()) do
			if v:IsA("Beam") then
				table.insert(beams, v)
				v.Enabled = true
				paused[v] = false

				for i = 1, 2 do
					local clone = v:Clone()
					clone.Enabled = true
					clone.Parent = v.Parent
					paused[clone] = false
					table.insert(beams, clone)
				end
			end
		end

		local moving = false
		local triggerRequested = false

		local function IsBlocked(pos, rot)
			local pivot = CFrame.new(pos) * rot
			local boxcf
			local size

			if obj:IsA("Model") then
				boxcf, size = obj:GetBoundingBox()
			else
				boxcf = obj.CFrame
				size = obj.Size
			end

			local offset = obj:GetPivot():ToObjectSpace(boxcf)
			local filter = {obj, hitbox, win}

			char = lpla.Character
			if char then
				table.insert(filter, char)
			end

			local op = OverlapParams.new()
			op.FilterType = Enum.RaycastFilterType.Exclude
			op.FilterDescendantsInstances = filter

			local found = workspace:GetPartBoundsInBox(
				pivot * offset,
				size * 0.8,
				op
			)

			for _, v in ipairs(found) do
				if v:IsA("BasePart") and v.CanCollide then
					return true
				end
			end

			return false
		end

		local function MoveTo(target, duration, wander)
			local pivot = obj:GetPivot()
			local start = pivot.Position
			local rot = pivot - start
			local elapsed = 0

			while elapsed < duration and obj.Parent and not ending do
				local dt = CHeartbeat()
				elapsed += dt

				if wander and triggerRequested then
					return false
				end

				local alpha = math.clamp(elapsed / duration, 0, 1)
				local pos = start:Lerp(target, alpha)

				obj:PivotTo(CFrame.new(pos) * rot)
			end

			return true
		end

		char = lpla.Character
		hrp = char and char:FindFirstChild("HumanoidRootPart")

		-- Loop phát hiện / dịch chuyển khi bị trigger
		task.spawn(function()
			while obj.Parent and not ending do
				CWait(0.05)

				local hiding = char and char:GetAttribute("Hiding") == true
				local detected = false

				if hrp and hitbox.Parent then
					local d = hrp.Position - hitbox.Position

					detected =
						math.abs(d.X) <= hitbox.Size.X / 2
						and math.abs(d.Y) <= hitbox.Size.Y / 2
						and math.abs(d.Z) <= hitbox.Size.Z / 2
				end

				triggerRequested = hiding or detected

				if not triggerRequested or moving or not hrp then
					continue
				end

				moving = true

				local angle = math.random() * math.pi * 2
				local dist = math.random(1, 30)

				local target = Vector3.new(
					hrp.Position.X + math.cos(angle) * dist,
					hrp.Position.Y,
					hrp.Position.Z + math.sin(angle) * dist
				)

				MoveTo(target, 0.35, false)

				moving = false
				CWait(math.random(2, 8) / 20)
			end
		end)

		-- Loop di chuyển ngẫu nhiên trên sàn
		task.spawn(function()
			while obj.Parent and not ending do
				if triggerRequested or moving then
					CWait(0.05)
					continue
				end

				CWait(math.random(1, 20) / 10)

				if ending or triggerRequested or moving then
					continue
				end

				local folder = room and room:FindFirstChild("Parts")
				local floors = {}

				if folder then
					for _, v in ipairs(folder:GetChildren()) do
						if v:IsA("BasePart") and v.Name == "Floor" then
							table.insert(floors, v)
						end
					end
				end

				if #floors == 0 then
					continue
				end

				local floor = floors[math.random(1, #floors)]
				local cf = floor.CFrame
				local size = floor.Size

				local x = (math.random() - 0.5) * size.X
				local z = (math.random() - 0.5) * size.Z
				local surface = cf:PointToWorldSpace(Vector3.new(x, size.Y / 2, z))
				local origin = GetOrigin()

				if not origin then
					continue
				end

				local target = Vector3.new(
					surface.X,
					surface.Y + (origin.Y - floor.Position.Y),
					surface.Z
				)

				moving = true
				MoveTo(target, math.random(25, 60) / 100, true)
				moving = false
			end
		end)

		-- Loop chọn target cho từng beam
		for _, beam in ipairs(beams) do
			task.spawn(function()
				local att

				while beam.Parent and obj.Parent and not ending do
					CWait(0.1)

					if ending or not beam.Parent or not obj.Parent then
						break
					end

					if paused[beam] then
						continue
					end

					local origin = GetOrigin()
					if not origin then break end

					local valid = {}

					for _, p in ipairs(parts) do
						if p.Parent
							and not p:IsDescendantOf(obj)
							and (p.Position - origin).Magnitude < 20 then
							table.insert(valid, p)
						end
					end

					if #valid > 0 then
						local p = valid[math.random(1, #valid)]

						if att then
							att:Destroy()
						end

						att = Instance.new("Attachment")
						att.Name = "SurgeTarget"
						att.Parent = p

						targets[beam] = att
						beam.Attachment0 = att
					else
						if att then
							att:Destroy()
							att = nil
						end

						targets[beam] = nil
						beam.Attachment0 = nil
					end
				end

				if att then
					att:Destroy()
				end
			end)
		end

		local dmg2 = false

		-- Loop gây sát thương của Surge
		task.spawn(function()
			while obj.Parent and not ending do
				CWait(0.1)

				if ending or dmg2 then
					continue
				end

				char = lpla.Character
				hrp = char and char:FindFirstChild("HumanoidRootPart")

				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local root = hrp and hrp:FindFirstChild("RootAttachment")
				local origin = GetOrigin()

				if hum and hum.Health > 0 and root and origin
					and (hrp.Position - origin).Magnitude < 10
					and #beams > 0 then

					local available = {}

					for _, beam in ipairs(beams) do
						if beam.Parent and not paused[beam] then
							table.insert(available, beam)
						end
					end

					if #available == 0 then
						continue
					end

					dmg2 = true

					local beam = available[math.random(1, #available)]
					local old = beam.Attachment0

					beam.Attachment0 = root
					local hiding = char and char:GetAttribute("Hiding") == true
					if not hiding then
						local boom = dmg:Clone()
						boom.Parent = workspace
						TrackInstance(boom)
						boom:Play()
						hum:TakeDamage(15)
						game.ReplicatedStorage.GameStats["Player_" .. game.Players.LocalPlayer.Name].Total.DeathCause.Value = "Surge"
					end

					CWait(0.4)

					if beam.Parent and not ending then
						beam.Attachment0 = old
					end

					dmg2 = false
				end
			end
		end)

		-- Loop kết thúc sau 15s (tính theo đồng hồ không chạy khi freeze)
		task.spawn(function()
			CWait(math.max(0, 15 - (CClock() - spawnTime)))

			if not obj.Parent or ending then
				return
			end

			ending = true
			triggerRequested = false

			if hitbox.Parent then
				hitbox:Destroy()
			end

			finished = true

			if finished then
				starttodie:Destroy()
			end

			for _, beam in ipairs(beams) do
				if beam.Parent then
					beam:Destroy()
				end
			end

			addConn:Disconnect()
			remConn:Disconnect()

			local tweens = {}
			local emitters = {}

			for _, v in ipairs(obj:GetDescendants()) do
				if v:IsA("Sound") then
					table.insert(tweens, ts:Create(
						v,
						TweenInfo.new(4),
						{PlaybackSpeed = 0}
					))
				elseif v:IsA("PointLight")
					or v:IsA("SpotLight")
					or v:IsA("SurfaceLight") then
					table.insert(tweens, ts:Create(
						v,
						TweenInfo.new(4),
						{Range = 0}
					))
				elseif v:IsA("ParticleEmitter") then
					emitters[v] = v.Transparency
				end
			end

			for _, tw in ipairs(tweens) do
				tw:Play()
			end

			local startTime = CClock()

			while CClock() - startTime < 4 and obj.Parent do
				local alpha = math.clamp((CClock() - startTime) / 4, 0, 1)

				for em, seq in pairs(emitters) do
					if em.Parent then
						local keys = {}

						for _, kp in ipairs(seq.Keypoints) do
							table.insert(keys, NumberSequenceKeypoint.new(
								kp.Time,
								kp.Value * (1 - alpha),
								kp.Envelope * (1 - alpha)
							))
						end

						em.Transparency = NumberSequence.new(keys)
					end
				end

				CHeartbeat()
			end

			if obj.Parent then
				obj:Destroy()
			end

			idle:Destroy()
		end)
	end)
end)
