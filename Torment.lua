--[[
	Torment (Doors Hardcore 2.0) - client-sided, bản placeholder
	- Model entity = 1 Part + Highlight (chưa có mặt/model thật)
	- Chưa có sound / particle effect
	- Cơ chế:
	    1. Entity spawn xa, hiện gạch đỏ từ chỗ nó tới ĐÚNG vị trí người chơi lúc đó
	    2. Sau khi báo trước, nó bay dọc gạch: đầu đoạn rất nhanh, cuối đoạn chậm dần
	    3. Không xuyên tường: đụng vật cản giữa đường thì bị nảy bật lại rồi trượt chậm dần
	    4. Hết gạch entity vẫn bị lê tiếp tới khi tốc độ về 0, rồi:
	         - thấy người chơi  => tạo gạch mới tới vị trí người chơi, lặp lại ngay
	         - KHÔNG thấy       => chờ 0.1-2s (càng xa càng lâu) rồi dùng Pathfinding tới khi thấy
	       Gạch bị xóa ngay khi entity bắt đầu bay.
	    5. Lặp cho tới khi bắt được (chạm + nhìn thấy nhau)
]]


-- Script Path: game:GetService("ReplicatedStorage").FloorReplicated.ClientRemote.TormentSpawn
-- Took 0.01s to decompile.
-- Executor: Delta (1.0.750.2046)
local canDespawn = false
local function GetGitSound(GithubSnd, SoundName)
	local url = GithubSnd
	if not isfile(SoundName .. ".mp3") then
		writefile(SoundName .. ".mp3", game:HttpGet(url))
	end
	local sound = Instance.new("Sound")
	sound.SoundId = (getcustomasset or getsynasset)(SoundName .. ".mp3")
	return sound
end

local SPAWN = GetGitSound("https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/tormentspawn.mp3?raw=true","TORMENRSPAWNN")
SPAWN.Parent = workspace 
SPAWN.Volume = 2
SPAWN.Name = "TORMENTAPAA" 
SPAWN.PlaybackSpeed = 1
SPAWN:Play()

local v_u_1 = game:GetService("Players")
local v_u_2 = game:GetService("TweenService")
local v_u_3 = Color3.fromRGB(75, 79, 255)
local function v_u_16() -- name: Gather
-- upvalues: (copy) v_u_1
local v4 = v_u_1.LocalPlayer
local v5 = tonumber(v4:GetAttribute("CurrentRoom"))
local v6 = {}
for _, v7 in workspace.CurrentRooms:GetChildren() do
local v8 = v7.Name
local v9 = tonumber(v8)
if not v9 then
continue
end
if v5 then
local v10 = v9 - v5
if math.abs(v10) > 2 then
continue
end
end
for _, v11 in v7:GetDescendants() do
if not (v11:IsA("Light") and v11.Enabled) then
continue
end
local v12 = v11:FindFirstAncestorWhichIsA("Model")
if v12 == v7 then
v12 = nil
end
if v12 and (v12:GetAttribute("Shattered") or v12:GetAttribute("Broken")) then
continue
end
local v13 = v12 or v11
if not v6[v13] then
if v12 then
v12 = v12:FindFirstChild("Neon", true)
end
local v14 = {
["Lights"] = {}
}
if not (v12 and v12:IsA("BasePart")) then
v12 = nil
end
v14.Neon = v12
v6[v13] = v14
end
local v15 = v6[v13].Lights
table.insert(v15, v11)
end
end
return v6
end
local function v_u_42(p17) -- name: Affect
-- upvalues: (copy) v_u_3, (copy) v_u_2
local v18 = math.random()
local v_u_19 = {}
for _, v20 in p17.Lights do
v_u_19[v20] = {
["Color"] = v20.Color,
["Enabled"] = v20.Enabled
}
end
local v_u_21 = p17.Neon
local v_u_22
if v_u_21 then
v_u_22 = v_u_21.Color
else
v_u_22 = nil
end
local v_u_23
if v_u_21 then
v_u_23 = v_u_21.Material
else
v_u_23 = nil
end
local function v26() -- name: Restore
-- upvalues: (copy) v_u_19, (copy) v_u_21, (copy) v_u_23
for v24, v25 in v_u_19 do
v24.Enabled = v25.Enabled
end
if v_u_21 then
v_u_21.Material = v_u_23
end
end
if v18 < 0.15 then
for v27 in v_u_19 do
v27.Enabled = false
end
if v_u_21 then
v_u_21.Material = Enum.Material.Glass
end
task.delay(1, v26)
else
for v28 in v_u_19 do
local v29 = {
["Color"] = v_u_3
}
v_u_2:Create(v28, TweenInfo.new(0.12, Enum.EasingStyle.Quad), v29):Play()
end
if v_u_21 then
local v30 = {
["Color"] = v_u_3
}
v_u_2:Create(v_u_21, TweenInfo.new(0.12, Enum.EasingStyle.Quad), v30):Play()
end
if v18 < 0.4 then
task.spawn(function()
-- upvalues: (copy) v_u_19, (copy) v_u_21, (copy) v_u_23
local v31 = os.clock()
local v32 = true
while os.clock() - v31 < 0.8 do
v32 = not v32
for v33 in v_u_19 do
v33.Enabled = v32
end
if v_u_21 then
local v34 = v_u_21
local v35
if v32 then
v35 = v_u_23
else
v35 = Enum.Material.Glass
end
v34.Material = v35
end
task.wait(math.random(3, 9) / 100)
end
for v36, v37 in v_u_19 do
v36.Enabled = v37.Enabled
end
if v_u_21 then
v_u_21.Material = v_u_23
end
end)
end
task.delay(0.45000000000000007, function()
-- upvalues: (copy) v_u_19, (ref) v_u_2, (copy) v_u_21, (copy) v_u_22
for v38, v39 in v_u_19 do
local v40 = {
["Color"] = v39.Color
}
v_u_2:Create(v38, TweenInfo.new(0.35, Enum.EasingStyle.Quad), v40):Play()
end
if v_u_21 then
local v41 = {
["Color"] = v_u_22
}
v_u_2:Create(v_u_21, TweenInfo.new(0.35, Enum.EasingStyle.Quad), v41):Play()
end
end)
end
end
local running = true

task.spawn(function()
	
		for _, v in v_u_16() do
			v_u_42(v)
		end
		local CameraShaker = require(game.ReplicatedStorage:WaitForChild("CameraShaker"))
local camera = workspace.CurrentCamera

local spawnShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
	camera.CFrame = camera.CFrame * shakeCf
end)

spawnShake:Start()

spawnShake:ShakeOnce(6, 12, 0.05, 1.45)
end)

local shakeAble = false
local spawnShake

local blaf = game.ReplicatedStorage:FindFirstChild("CameraShaker")
if blaf then
shakeAble = true
local CameraShaker = require(game.ReplicatedStorage:FindFirstChild("CameraShaker"))
local camera = workspace.CurrentCamera

spawnShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
	camera.CFrame = camera.CFrame * shakeCf
end)

spawnShake:Start()
end



local BASE = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/"
local FOLDER = "GameSounds"

-- key trong code = tên file trên GitHub (không gồm .mp3)
local files = {
    charge = "charge",
    closeambient = "closeambient",
    release = "release",
    slam = "slam",
    breakNla = "break",
}

local getAsset = getcustomasset or getsynasset

if not isfolder(FOLDER) then
    makefolder(FOLDER)
end

local Sounds = {}

for key, fileName in pairs(files) do
    local path = FOLDER .. "/" .. fileName .. ".mp3"

    if not isfile(path) then
        local ok, data = pcall(function()
            return game:HttpGet(BASE .. fileName .. ".mp3")
        end)
        if ok and data then
            writefile(path, data)
        else
            warn("Không tải được: " .. fileName)
        end
    end

    if isfile(path) then
        local sound = Instance.new("Sound")
        sound.Name = key
        sound.SoundId = getAsset(path)
        sound.Volume = 1
        sound.Parent = nil
        Sounds[key] = sound
    end
end

-- Dùng luôn ở dưới, ví dụ:
-- Sounds.slam.Parent = workspace
-- Sounds.slam:Play()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")

local CONFIG = {
	Size = Vector3.new(4, 7, 1),
	Color = Color3.fromRGB(40, 90, 255),
		-- Model entity (tải về 1 lần khi chạy script; lỗi thì tự dùng Part placeholder)
		-- Model entity (tải 1 lần khi chạy script, giữ nguyên mọi thứ bên trong)
	ModelUrl = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/TormentMaintenance2real.rbxm",
	ModelFile = "TormentMaintenance2real.rbxm", -- file lưu trong thư mục workspace của executor
	ModelScale = 1,           -- phóng to / thu nhỏ model
	ModelYaw = 0,             -- xoay model (độ) nếu nó quay sai hướng, thử 180
	ModelYOffset = 1,         -- nâng / hạ model so với part chính (studs), chỉnh nếu model lơ lửng hoặc lún sàn
		ChargeTriggerDistance = 20, -- pathfinding mà cách người chơi dưới khoảng này thì phát Charge
	-- Bay theo gạch
		MinSpeed = 20,            -- tốc độ đầu đoạn khi gạch rất ngắn (studs/giây)
	MaxSpeed = 200,           -- tốc độ đầu đoạn khi gạch dài
	LengthForMaxSpeed = 100,  -- độ dài gạch (studs) mà từ đó tốc độ đạt MaxSpeed
	EndSpeedRatio = 0.15,     -- tốc độ CUỐI đoạn = Speed * tỉ lệ này (chậm dần đều)
	TelegraphTime = 0.5,      -- thời gian hiện gạch trước đoạn đầu tiên
		SegmentDelayMax = 0.5,          -- chờ trước các đoạn sau khi entity ở GẦN người chơi
	SegmentDelayMin = 0.1,        -- chờ khi entity ở XA người chơi
	SegmentDelayFarDistance = 100, -- khoảng cách (studs) mà từ đó delay xuống mức min
	ChargeMinTime = 0.1,          -- Charge phát ngắn nhất (gạch rất ngắn)
	CatchDistance = 5,
	ClearSpotChance = 0.5,    -- xác suất pathfinding chọn đúng chỗ thông thoáng (còn lại: chỉ cần thấy người chơi là dừng)
	-- Va chạm / nảy / bị lê tiếp sau khi hết gạch
	Restitution = 0.6,        -- độ nảy: 0 = dính tường, 1 = nảy không mất lực
	Drag = 2.5,               -- lực cản khi trượt (sau hết gạch hoặc sau va chạm)
	StopSpeed = 0.5,          -- chậm hơn mức này thì coi như tốc độ = 0
	MaxSlideTime = 5,         -- giới hạn thời gian trượt (an toàn)
	Kill = false,              -- true: bắt được thì người chơi chết, entity biến mất
	                          -- false: chế độ test, chạm không chết, entity không biến mất
		UseAStar = true,
	AStarFallback = true,        -- A* thất bại thì dùng PathfindingService
	AStarCell = 4,               -- kích thước ô lưới (studs), nhỏ hơn = chính xác hơn nhưng chậm hơn
	AStarStepUp = 3,             -- bước lên tối đa
	AStarStepDown = 12,          -- rơi xuống tối đa
	AStarMargin = 150,           -- vùng tìm kiếm mở rộng quanh đoạn start-đích
	AStarMaxNodes = 40000,       -- quá số này trả về đường một phần
	AStarMaxTime = 6,            -- giây tối đa cho 1 lần tính
	AStarBudget = 0.004,         -- giây tối đa mỗi frame
	AStarHeuristicWeight = 1.4,  -- >1 nhanh hơn nhưng không luôn ngắn nhất
	AStarSmoothLook = 16,        -- nhìn trước bao nhiêu node khi làm mượt
	AStarCacheLifetime = 20,     -- giây giữ cache sàn / va chạm
	-- Pathfinding (khi không thấy người chơi)
	PathSpeed = 15,           -- tốc độ đi theo waypoint (studs/giây)
	PathWaitMin = 0.5,        -- chờ trước khi tìm đường: gần người chơi nhất
	PathWaitMax = 2,          -- chờ trước khi tìm đường: xa người chơi nhất
	PathWaitFarDistance = 100, -- khoảng cách (studs) mà từ đó thời gian chờ đạt tối đa
		PathAccel = 150,          -- gia tốc khi bắt đầu đi tìm đường (studs/giây²)
	PathCandidates = 3,       -- so sánh bao nhiêu chỗ thông thoáng, chọn đường ngắn nhất
	SpotSamples = 24,         -- số điểm lấy mẫu quanh người chơi để tìm chỗ thông thoáng
	SpotRadius = {12, 45},    -- bán kính lấy mẫu quanh người chơi (studs)
	RepathMoveDistance = 12,  -- người chơi đi xa chừng này so với lúc tính đường thì tính lại
		DespawnDistance = 80,     -- phải cách người chơi xa hơn mức này
	DespawnTime = 5,          -- và không thấy người chơi liên tục ngần này giây thì despawn
	DespawnFadeTime = 2,      -- thời gian tween biến mất

	SpawnDistance = {10, 20},
	ShowPath = true,          -- đường đứt đoạn đỏ
	KillOnCatch = false,       -- false = chỉ in ra console

	Loop = true,              -- tự spawn lại
	LoopDelay = {20, 40},
}

-- Dừng script: getgenv().TormentStop()
local env = (getgenv and getgenv()) or _G
if env.TormentStop then pcall(env.TormentStop) end

local player = Players.LocalPlayer
local running = true
local folder = Instance.new("Folder")
folder.Name = "TormentClient"
folder.Parent = Workspace

env.TormentStop = function()
	running = false
	folder:Destroy()
end

----------------------------------------------------------------
-- Model entity: tải 1 lần, giữ nguyên mọi thứ bên trong (không xóa gì)
----------------------------------------------------------------
local modelTemplate

do
	local ok, result = pcall(function()
		assert(writefile and getcustomasset and isfile, "executor thiếu writefile / getcustomasset / isfile")
		if not isfile(CONFIG.ModelFile) then
			writefile(CONFIG.ModelFile, game:HttpGet(CONFIG.ModelUrl))
		end
		return game:GetObjects(getcustomasset(CONFIG.ModelFile))
	end)

	if not ok or type(result) ~= "table" or #result == 0 then
		warn("[Torment] Không tải được model:", result)
		env.TormentStop()
		return
	end

	if #result == 1 and result[1]:IsA("Model") then
		modelTemplate = result[1]
	else
		modelTemplate = Instance.new("Model")
		for _, obj in ipairs(result) do obj.Parent = modelTemplate end
	end

	if CONFIG.ModelScale ~= 1 then
		modelTemplate:ScaleTo(CONFIG.ModelScale)
	end

	-- Part chính của model: làm thân entity (tâm đặt vị trí + kích thước hitbox)
	local mainPart = modelTemplate:FindFirstChildWhichIsA("BasePart")
		or modelTemplate:FindFirstChildWhichIsA("BasePart", true)
	if not mainPart then
		warn("[Torment] Model không có BasePart nào")
		env.TormentStop()
		return
	end
	modelTemplate.PrimaryPart = mainPart
	task.spawn(function() 
	
	modelTemplate.Sounds.Slam.SoundId = Sounds.breakNla.SoundId
	modelTemplate.Sounds.Charge.SoundId = Sounds.charge.SoundId
	modelTemplate.Sounds.Bash.SoundId = Sounds.slam.SoundId
	modelTemplate.Sounds.Release.SoundId = Sounds.release.SoundId
	modelTemplate.Sounds.Release.Volume = 0.2
	modelTemplate.Sounds.Slam.Volume = 0.3

	modelTemplate:FindFirstChildWhichIsA("BasePart").Close.SoundId = Sounds.closeambient.SoundId
	modelTemplate:FindFirstChildWhichIsA("BasePart").Close.Volume = 1.5
end)

	local width = math.max(mainPart.Size.X, mainPart.Size.Z)
	CONFIG.Size = Vector3.new(width, mainPart.Size.Y, width)
	print("[Torment] Part chính:", mainPart:GetFullName(), "| kích thước hitbox:", CONFIG.Size)
end

-- Hộp dùng để dò va chạm (thấp hơn model một chút để không vướng sàn / bậc thang nhỏ)
local CAST_SIZE = Vector3.new(CONFIG.Size.X, math.max(CONFIG.Size.Y - 2, 1), CONFIG.Size.X)
local CAST_OFFSET = Vector3.new(0, 0.5, 0)

----------------------------------------------------------------
-- Tiện ích
----------------------------------------------------------------
local function getRoot()
	local char = player.Character
	return char, char and char:FindFirstChild("HumanoidRootPart")
end

-- Bỏ qua folder của entity và mọi nhân vật người chơi
local function rayParams()
	local list = {folder}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then table.insert(list, plr.Character) end
	end
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	p.FilterDescendantsInstances = list
	p.RespectCanCollide = true
	return p
end

local function canSee(fromPos, char)
	local head = char and char:FindFirstChild("Head")
	if not head then return false end
	return Workspace:Raycast(fromPos, head.Position - fromPos, rayParams()) == nil
end

local function floorAt(pos)
	local r = Workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -40, 0), rayParams())
	return r and r.Position
end

-- Bám sàn (cầu thang, dốc)
local function snapFloor(pos, dt)
	local ground = floorAt(pos)
	if not ground then return pos end
	local targetY = ground.Y + CONFIG.Size.Y / 2
	return Vector3.new(pos.X, pos.Y + (targetY - pos.Y) * math.min(dt * 10, 1), pos.Z)
end

local function distToSegment(p, a, b)
	local ab = b - a
	local len2 = ab:Dot(ab)
	if len2 < 1e-6 then return (p - a).Magnitude end
	local t = math.clamp((p - a):Dot(ab) / len2, 0, 1)
	return (p - (a + ab * t)).Magnitude
end

local function clearAll(list)
	for _, v in ipairs(list) do v:Destroy() end
end

----------------------------------------------------------------
-- Entity + gạch
----------------------------------------------------------------
-- Tìm điểm spawn có sàn và nhìn thấy người chơi
local function findSpawn()
	local latest = game.ReplicatedStorage.GameData.LatestRoom.Value
	local roomNumber = latest - 1

	local room = Workspace.CurrentRooms:FindFirstChild(tostring(roomNumber))
	if not room then
		warn("[Torment] Không tìm thấy phòng:", roomNumber)
		return nil
	end

	local entrance = room:FindFirstChild("RoomEntrance", true)

	if not (entrance and entrance:IsA("BasePart")) then
		warn("[Torment] Không tìm thấy RoomEntrance trong phòng:", roomNumber)
		return nil
	end

	return entrance.CFrame
end

----------------------------------------------------------------
-- Model entity
----------------------------------------------------------------
-- Đặt model: tâm hộp bao của model trùng `pos`, quay mặt theo `dir`
-- Đặt model: part chính nằm đúng tại `pos`, quay mặt theo `dir`, cả model đi theo part chính
-- Part chính của model (chọn giống lúc đo kích thước ở trên)
local function getMainPart(model)
	return model:FindFirstChildWhichIsA("BasePart")
		or model:FindFirstChildWhichIsA("BasePart", true)
end

-- Đặt part chính nằm đúng tại `pos`, quay mặt theo `dir` (các part còn lại đi theo nhờ weld)
local function placeEntity(part, pos, dir)
	part.CFrame = CFrame.lookAt(pos, pos + dir)
		* CFrame.Angles(0, math.rad(CONFIG.ModelYaw), 0)
		+ Vector3.new(0, CONFIG.ModelYOffset, 0)
end

-- Trả về: part chính (entity), model (để destroy)
local function makeEntity(pos)
	local model = modelTemplate:Clone()
	model.Name = "Torment"
	local main = getMainPart(model)

	-- Chỉ chỉnh thuộc tính, không xóa gì
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		end
	end

	model.Parent = folder

	-- Hàn mọi part khác vào part chính, để đổi main.CFrame thì cả model đi theo
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d ~= main then
			local w = Instance.new("WeldConstraint")
			w.Part0 = main
			w.Part1 = d
			w.Parent = d
			d.Anchored = false
		end
	end

	placeEntity(main, pos, Vector3.new(0, 0, 1))
	return main, model
end

local function drawPath(from, to)
	local dashes = {}
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local length = flat.Magnitude
	if length < 1 then return dashes end
	local dir = flat.Unit
	for d = 0, length, 5 do
		local ground = floorAt(from + dir * d)
		if ground then
			local dash = Instance.new("Part")
			dash.Size = Vector3.new(0.5, 0.1, 2.5)
			dash.Color = Color3.fromRGB(255, 30, 30)
			dash.Material = Enum.Material.Neon
			dash.Anchored = true
			dash.CanCollide = false
			dash.CanQuery = false
			dash.CanTouch = false
			dash.CFrame = CFrame.lookAt(ground + Vector3.new(0, 0.1, 0), ground + dir)
			dash.Parent = folder
			table.insert(dashes, dash)
		end
	end
	return dashes
end

----------------------------------------------------------------
-- Vật lý đơn giản: di chuyển ngang + va chạm + nảy
----------------------------------------------------------------
-- Trả về: vị trí mới, vận tốc mới, có va chạm không
local function stepPhysics(pos, vel, dt)
	local hit = false
	local delta = Vector3.new(vel.X, 0, vel.Z) * dt
	local newPos = pos

	if delta.Magnitude > 1e-4 then
		local r = Workspace:Blockcast(CFrame.new(pos + CAST_OFFSET), CAST_SIZE, delta, rayParams())
		local n = r and Vector3.new(r.Normal.X, 0, r.Normal.Z)

		if r and n.Magnitude > 0.3 then
			n = n.Unit
			local travel = math.min(math.max(r.Distance - 0.05, 0), delta.Magnitude)
			newPos = pos + delta.Unit * travel
			if vel:Dot(n) < 0 then
				vel = vel - (1 + CONFIG.Restitution) * vel:Dot(n) * n
			end
			hit = true
		else
			newPos = pos + delta
		end
	end

	return snapFloor(newPos, dt), vel, hit
end

-- Đường gạch từ pos tới người chơi có thông thoáng không:
-- vừa nhìn thấy nhau, vừa không có vật cản nào chắn hộp thân của entity trên đường thẳng tới đó
local function hasClearDash(pos, char, root)
	if not canSee(pos, char) then return false end

	local delta = Vector3.new(root.Position.X - pos.X, 0, root.Position.Z - pos.Z)
	if delta.Magnitude < 0.01 then return true end

	local r = Workspace:Blockcast(CFrame.new(pos + CAST_OFFSET), CAST_SIZE, delta, rayParams())
	if not r then return true end

	-- Chỉ là sàn / bậc thấp thì không tính là vật cản (giống stepPhysics)
	local n = Vector3.new(r.Normal.X, 0, r.Normal.Z)
	return n.Magnitude <= 0.3
end

-- Đi thẳng (ngang) từ a tới b có lọt hộp thân entity không
local function clearTo(a, b)
	local delta = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if delta.Magnitude < 0.01 then return true end
	local r = Workspace:Blockcast(CFrame.new(a + CAST_OFFSET), CAST_SIZE, delta, rayParams())
	if not r then return true end
	local n = Vector3.new(r.Normal.X, 0, r.Normal.Z)
	return n.Magnitude <= 0.3
end

-- Lấy mẫu quanh người chơi, trả về các điểm sàn mà từ đó đường gạch tới người chơi thông thoáng
local function findClearSpots(root, char, bad)
	local spots = {}
	for _ = 1, CONFIG.SpotSamples do
		local angle = math.random() * math.pi * 2
		local radius = math.random(CONFIG.SpotRadius[1], CONFIG.SpotRadius[2])
		local guess = root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius
		local ground = floorAt(guess)
		if ground then
			local isBad = false
			for _, b in ipairs(bad) do
				if (b - ground).Magnitude < 8 then isBad = true break end
			end
			local center = ground + Vector3.new(0, CONFIG.Size.Y / 2, 0)
			if not isBad and hasClearDash(center, char, root) then
				table.insert(spots, ground)
			end
		end
	end
	return spots
end

local function pathLength(waypoints)
	local len = 0
	for i = 2, #waypoints do
		len += (waypoints[i].Position - waypoints[i - 1].Position).Magnitude
	end
	return len
end

----------------------------------------------------------------
-- A* (lưới ô, time-sliced, có cache)
----------------------------------------------------------------
local AStar = {}

local DIRS = {{1,0},{1,1},{0,1},{-1,1},{-1,0},{-1,-1},{0,-1},{1,-1}}
local DIR_COST = {}
for i, d in ipairs(DIRS) do DIR_COST[i] = math.sqrt(d[1] * d[1] + d[2] * d[2]) end

local OFF_XZ, OFF_Y = 524288, 2048
local function nodeKey(ix, iz, iy)
	return ((ix + OFF_XZ) * 1048576 + (iz + OFF_XZ)) * 4096 + (iy + OFF_Y)
end

local aCache, aCacheCount, aCacheTime = {}, 0, os.clock()

-- Binary heap
local function hpush(h, node, f)
	local n = h.n + 1
	h.n = n
	local nodes, fs = h.nodes, h.fs
	local i = n
	while i > 1 do
		local p = i // 2
		if fs[p] <= f then break end
		nodes[i], fs[i] = nodes[p], fs[p]
		i = p
	end
	nodes[i], fs[i] = node, f
end

local function hpop(h)
	local n = h.n
	if n == 0 then return nil end
	local nodes, fs = h.nodes, h.fs
	local top, topF = nodes[1], fs[1]
	local last, lastF = nodes[n], fs[n]
	nodes[n], fs[n] = nil, nil
	n -= 1
	h.n = n
	if n > 0 then
		local i = 1
		while true do
			local c = i * 2
			if c > n then break end
			if c < n and fs[c + 1] < fs[c] then c += 1 end
			if fs[c] >= lastF then break end
			nodes[i], fs[i] = nodes[c], fs[c]
			i = c
		end
		nodes[i], fs[i] = last, lastF
	end
	return top, topF
end

-- Trả về danh sách waypoint {Position = Vector3} (có .Partial = true nếu chỉ tới gần đích), hoặc nil
function AStar.find(startFeet, goalPos, abortFn)
	local cell = CONFIG.AStarCell
	local half = CONFIG.Size.Y / 2
	local stepUp, stepDown = CONFIG.AStarStepUp, CONFIG.AStarStepDown
	local params = rayParams()
	local t0 = os.clock()
	local sliceStart = t0
	local aborted = false

	local function slice()
		if os.clock() - sliceStart >= CONFIG.AStarBudget then
			RunService.Heartbeat:Wait()
			sliceStart = os.clock()
			if abortFn and abortFn() then aborted = true end
		end
		return aborted
	end

	if os.clock() - aCacheTime > CONFIG.AStarCacheLifetime or aCacheCount > 300000 then
		aCache, aCacheCount, aCacheTime = {}, 0, os.clock()
	end

	-- Mặt sàn dưới đích
	local gr = Workspace:Raycast(goalPos + Vector3.new(0, 3, 0), Vector3.new(0, -80, 0), params)
	local goal = Vector3.new(goalPos.X, gr and gr.Position.Y or (goalPos.Y - 3), goalPos.Z)

	local margin = CONFIG.AStarMargin
	local minX = math.min(startFeet.X, goal.X) - margin
	local maxX = math.max(startFeet.X, goal.X) + margin
	local minZ = math.min(startFeet.Z, goal.Z) - margin
	local maxZ = math.max(startFeet.Z, goal.Z) + margin

	local hw = CONFIG.AStarHeuristicWeight
	local function hOf(x, z)
		local dx, dz = x - goal.X, z - goal.Z
		return math.sqrt(dx * dx + dz * dz)
	end

	local nodes = {}
	local heap = {n = 0, nodes = {}, fs = {}}

	local sx = math.floor(startFeet.X / cell + 0.5)
	local sz = math.floor(startFeet.Z / cell + 0.5)
	local startNode = {
		ix = sx, iz = sz, x = sx * cell, y = startFeet.Y, z = sz * cell, g = 0,
		key = nodeKey(sx, sz, math.floor(startFeet.Y / 4)),
	}
	startNode.f = hw * hOf(startNode.x, startNode.z)
	nodes[startNode.key] = startNode
	hpush(heap, startNode, startNode.f)

	local best, bestH = startNode, hOf(startNode.x, startNode.z)
	local reached = nil
	local expanded = 0

	while true do
		local cur, f = hpop(heap)
		if not cur then break end
		if cur.closed or f > cur.f + 1e-6 then continue end
		cur.closed = true
		expanded += 1

		local ch = hOf(cur.x, cur.z)
		if ch < bestH then best, bestH = cur, ch end
		if ch <= cell and math.abs(cur.y - goal.Y) < stepUp + stepDown then
			reached = cur
			break
		end
		if expanded > CONFIG.AStarMaxNodes or os.clock() - t0 > CONFIG.AStarMaxTime then break end
		if slice() then return nil end

		local ent = aCache[cur.key]
		if not ent then
			ent = {}
			aCache[cur.key] = ent
			aCacheCount += 1
		end

		for d = 1, 8 do
			local dir = DIRS[d]
			local nix, niz = cur.ix + dir[1], cur.iz + dir[2]
			local nx, nz = nix * cell, niz * cell
			if nx < minX or nx > maxX or nz < minZ or nz > maxZ then continue end

			-- Sàn ở ô kế bên (cache)
			local fy = ent[d]
			if fy == nil then
				local r = Workspace:Raycast(
					Vector3.new(nx, cur.y + stepUp, nz),
					Vector3.new(0, -(stepUp + stepDown), 0), params)
				if r and r.Normal.Y >= 0.6 then fy = r.Position.Y else fy = false end
				ent[d] = fy
			end
			if not fy then continue end

			local g2 = cur.g + DIR_COST[d] * cell + math.abs(fy - cur.y) * 0.5
			local nkey = nodeKey(nix, niz, math.floor(fy / 4))
			local nb = nodes[nkey]
			if nb and (nb.closed or g2 >= nb.g) then continue end

			-- Hộp thân có lọt không (cache)
			local clear = ent[d + 8]
			if clear == nil then
				local from = Vector3.new(cur.x, cur.y + half, cur.z)
				local to = Vector3.new(nx, fy + half, nz)
				local r = Workspace:Blockcast(CFrame.new(from + CAST_OFFSET), CAST_SIZE, to - from, params)
				if r then
					clear = Vector3.new(r.Normal.X, 0, r.Normal.Z).Magnitude <= 0.3
				else
					clear = true
				end
				ent[d + 8] = clear
			end
			if not clear then continue end

			if not nb then
				nb = {ix = nix, iz = niz, x = nx, z = nz, key = nkey}
				nodes[nkey] = nb
			end
			nb.y = fy
			nb.g = g2
			nb.parent = cur
			nb.f = g2 + hw * hOf(nx, nz)
			hpush(heap, nb, nb.f)
		end
	end

	local target = reached or best
	if target == startNode then return nil end

	-- Dựng đường
	local chain = {}
	local n = target
	while n and n ~= startNode do
		table.insert(chain, Vector3.new(n.x, n.y, n.z))
		n = n.parent
	end
	local path = {startFeet}
	for i = #chain, 1, -1 do table.insert(path, chain[i]) end
	if reached then table.insert(path, goal) end

	-- Làm mượt: nối thẳng các điểm xa nhau nếu đi thẳng được
	local function segmentOk(a, b)
		local delta = b - a
		local steps = math.max(math.ceil(delta.Magnitude / (cell * 0.75)), 1)
		for i = 1, steps - 1 do
			local p = a + delta * (i / steps)
			local r = Workspace:Raycast(
				p + Vector3.new(0, stepUp, 0),
				Vector3.new(0, -(stepUp + stepDown), 0), params)
			if not r or r.Normal.Y < 0.6 or math.abs(r.Position.Y - p.Y) > 1.2 then
				return false
			end
		end
		local from = a + Vector3.new(0, half, 0)
		local to = b + Vector3.new(0, half, 0)
		local r = Workspace:Blockcast(CFrame.new(from + CAST_OFFSET), CAST_SIZE, to - from, params)
		return not r or Vector3.new(r.Normal.X, 0, r.Normal.Z).Magnitude <= 0.3
	end

	local smooth = {path[1]}
	local i, N = 1, #path
	while i < N do
		local j = math.min(N, i + CONFIG.AStarSmoothLook)
		while j > i + 1 do
			if slice() then return nil end
			if segmentOk(path[i], path[j]) then break end
			j -= 1
		end
		table.insert(smooth, path[j])
		i = j
	end

	local wps = {Partial = not reached}
	for _, p in ipairs(smooth) do table.insert(wps, {Position = p}) end
	return wps
end

-- Entity đứng yên, mọi thứ trong model mờ dần rồi biến mất (blocking, chạy hết `duration` giây)
local function fadeOutEntity(model, duration)
	local items = {} -- {inst, prop, from, to}
	local emitters = {} -- {emitter, lifetime gốc}

	local function add(inst, prop, to)
		local ok, from = pcall(function() return inst[prop] end)
		if ok and type(from) == "number" then
			table.insert(items, {inst, prop, from, to})
		end
	end

	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Sound") then
			add(d, "PlaybackSpeed", 0)
		end
		if d:IsA("ParticleEmitter") then
			table.insert(emitters, {d, d.Lifetime})
		end
		if d:IsA("Light") then -- PointLight / SpotLight / SurfaceLight
			add(d, "Range", 0)
			add(d, "Brightness", 0)
		end
		if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
			add(d, "Transparency", 1)
		end
		if d:IsA("Highlight") then
			add(d, "FillTransparency", 1)
			add(d, "OutlineTransparency", 1)
		end
		if d:IsA("Beam") then
			add(d, "Width0", 0)
			add(d, "Width1", 0)
		end
		if d:IsA("Trail") then
			add(d, "Lifetime", 0)
		end
		if d:IsA("UIStroke") then
			add(d, "Transparency", 1)
		end
		if d:IsA("GuiObject") then
			add(d, "BackgroundTransparency", 1)
		end
		if d:IsA("ImageLabel") or d:IsA("ImageButton") then
			add(d, "ImageTransparency", 1)
		end
		if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
			add(d, "TextTransparency", 1)
		end
	end

	local t0 = os.clock()
	while running do
		local a = math.clamp((os.clock() - t0) / duration, 0, 1)

		for _, it in ipairs(items) do
			if it[1].Parent then
				it[1][it[2]] = it[3] + (it[4] - it[3]) * a
			end
		end
		-- NumberRange không tween bằng TweenService được nên lerp tay: Min/Max -> 0
		for _, e in ipairs(emitters) do
			if e[1].Parent then
				e[1].Lifetime = NumberRange.new(e[2].Min * (1 - a), e[2].Max * (1 - a))
			end
		end

		if a >= 1 then break end
		RunService.Heartbeat:Wait()
	end
end

----------------------------------------------------------------
-- Một lượt spawn
----------------------------------------------------------------
local function runOnce()
	local char, root = getRoot()
if not root then return end

local spawnCFrame = findSpawn()
if not spawnCFrame then return end

local spawnPos = spawnCFrame.Position

local entity, entityModel = makeEntity(spawnPos)
entity.CFrame = spawnCFrame


task.delay(4, function()
	canDespawn = true
end)
	local pos = spawnPos
	local facing = Vector3.new(0, 0, 1)
	local caught = false
	

		local function face(dir)
		placeEntity(entity, pos, dir)
	end

		local lastTouchPrint = 0

	local function tryCatch(a, b)
		local c, r = getRoot()
		if not r then return false end
		if distToSegment(r.Position, a, b) <= CONFIG.CatchDistance and canSee(b, c) then
			if not CONFIG.Kill then
				-- Chế độ test: chỉ báo chạm, không chết, entity vẫn chạy tiếp
				if os.clock() - lastTouchPrint > 1 then
					lastTouchPrint = os.clock()
					print("[Torment] Chạm người chơi (Kill = false nên bỏ qua)")
				end
				return false
			end
			caught = true
			return true
		end
		return false
	end
	
		-- Clone sound từ folder Sounds của model entity, gắn vào part chính
	local function cloneSound(name)
		local soundsFolder = entityModel:FindFirstChild("Sounds")
		local src = soundsFolder and soundsFolder:FindFirstChild(name)
		if not (src and src:IsA("Sound")) then
			warn("[Torment] Không có sound:", name)
			return nil
		end
		local s = src:Clone()
		s.Parent = entity
		return s
	end
	
		-- Charge phát sớm khi pathfinding vừa thấy đường gạch thông thoáng
	local pendingCharge = nil

	local function startEarlyCharge()
		if pendingCharge then return end
		local ch = cloneSound("Charge")
		if not ch then return end
		ch.Looped = false
		ch:Play()
		pendingCharge = ch
	end

	local function playRelease()
		local rel = cloneSound("Release")
		if not rel then return end
		
		rel.Ended:Once(function()
			rel:Destroy()
		end)
		
		rel:Play()
		game:GetService("Debris"):AddItem(rel, 15) -- dự phòng nếu Ended không bắn
	end
	
		local lastSlam = 0

	local function playSlam()
		-- Chống phát dồn khi cọ sát tường liên tục
		if os.clock() - lastSlam < 0.2 then return end
		lastSlam = os.clock()

		local slam = cloneSound("Slam")
		if not slam then return end
		slam.Ended:Once(function()
			slam:Destroy()
		end)
		slam:Play()
		
		if shakeAble then
		spawnShake:ShakeOnce(
	5.5,   -- Magnitude (mạnh)
	9,   -- Roughness
	0, -- FadeIn
	0.4, -- FadeOut
	0,    -- PositionInfluence
	0.8   -- RotationInfluence
)
end

		game:GetService("Debris"):AddItem(slam, 15) -- dự phòng nếu Ended không bắn
	end

	-- Một đoạn: hiện gạch -> bay dọc gạch -> (nếu đụng vật cản) nảy bật lại
		local function runSegment()
		local c, r = getRoot()
		if not r then return false end

		local flat = Vector3.new(r.Position.X - pos.X, 0, r.Position.Z - pos.Z)
		local length = flat.Magnitude
		local dir = length > 0.01 and flat.Unit or facing
		facing = dir

				local dashes = CONFIG.ShowPath and drawPath(pos, r.Position) or {}
		face(dir)

		-- Thời gian báo trước: đoạn đầu cố định, các đoạn sau phụ thuộc khoảng cách
		-- (gần người chơi => lâu hơn, xa => nhanh hơn)
				local far = math.clamp(length / CONFIG.SegmentDelayFarDistance, 0, 1)
		local delay = CONFIG.SegmentDelayMax + (CONFIG.SegmentDelayMin - CONFIG.SegmentDelayMax) * far

		-- Charge: tạo cùng lúc với gạch
						-- Chỉ dùng lại Charge đã phát sớm lúc pathfinding (nếu có), không tạo Charge mới khi tạo gạch
		local charge = pendingCharge
		pendingCharge = nil
		local chargeStopped = false
		local chargeAlpha = math.clamp(length / CONFIG.LengthForMaxSpeed, 0, 1)
		if charge then
			charge.Looped = false
		end

		-- Báo trước
		local t0 = os.clock()
		while running and os.clock() - t0 < delay do
			RunService.Heartbeat:Wait()
			if tryCatch(pos, pos) then break end

			-- Gạch càng dài thì Charge phát càng lâu (ChargeMinTime -> TimeLength)
			if charge and not chargeStopped then
				local tl = charge.TimeLength
				local limit = CONFIG.ChargeMinTime
					+ (math.max(tl, CONFIG.ChargeMinTime) - CONFIG.ChargeMinTime) * chargeAlpha
				if charge.TimePosition >= limit then
					charge:Stop()
					chargeStopped = true
				end
			end
		end

		-- Entity bắt đầu bay => xóa gạch, dừng + hủy Charge, phát Release
		clearAll(dashes)
		if charge then
			charge:Stop()
			charge:Destroy()
		end
		if caught or not running then
			return false
		end
		playRelease()

		-- Bay dọc gạch: giảm tốc đều từ Speed xuống Speed * EndSpeedRatio
				-- Gạch càng dài thì bay càng nhanh (MinSpeed -> MaxSpeed)
		local lengthAlpha = math.clamp(length / CONFIG.LengthForMaxSpeed, 0, 1)
		local v0 = CONFIG.MinSpeed + (CONFIG.MaxSpeed - CONFIG.MinSpeed) * lengthAlpha
		local v1 = v0 * CONFIG.EndSpeedRatio
		local duration = math.max(2 * length / (v0 + v1), 0.05)
		local accel = (v1 - v0) / duration
		local t = 0
		local vel = dir * v0

		while running and entity.Parent and t < duration do
			local dt = RunService.Heartbeat:Wait()
			t = math.min(t + dt, duration)
			vel = dir * (v0 + accel * t)

			local prev = pos
			local hit
			pos, vel, hit = stepPhysics(pos, vel, dt)
			face(facing)

						if tryCatch(prev, pos) then break end
			if hit then
				playSlam()
				break
			end
		end

		-- Hết gạch (hoặc đụng vật cản và nảy): vẫn bị lê tiếp cho tới khi tốc độ về 0
		if running and not caught then
			local st = 0
			while running and entity.Parent and st < CONFIG.MaxSlideTime and vel.Magnitude > CONFIG.StopSpeed do
				local dt = RunService.Heartbeat:Wait()
				st += dt
				vel = vel * math.exp(-CONFIG.Drag * dt)

								local prev = pos
				local hit
				pos, vel, hit = stepPhysics(pos, vel, dt)
				face(facing)

				if hit then playSlam() end
				if tryCatch(prev, pos) then break end
			end
		end

		return running and not caught
	end

	-- Không thấy người chơi: dùng Pathfinding đi tìm tới khi thấy được
	-- Trả về true nếu đã thấy, false nếu bỏ cuộc / bị dừng
		-- Không có đường gạch thông thoáng tới người chơi: dùng Pathfinding đi tìm
	-- Trả về true nếu đã tới nơi, false nếu bỏ cuộc / bị dừng
	local function pathfindUntilSeen()
		local path = PathfindingService:CreatePath({
			AgentRadius = CONFIG.Size.X / 2,
			AgentHeight = CONFIG.Size.Y,
			AgentCanJump = false,
			WaypointSpacing = 8,
		})
		local startTime = os.clock()
		local badGoals = {}
		local speed = 0

		-- Mỗi lần đi tìm đường: có thể tìm đúng chỗ thông thoáng, hoặc chỉ tìm chỗ "thấy" người chơi
		local strict = math.random() < CONFIG.ClearSpotChance
						local function arrived(c, r)
			-- Đang pathfinding mà tới gần người chơi => phát Charge
			if (r.Position - pos).Magnitude < CONFIG.ChargeTriggerDistance then
				startEarlyCharge()
			end

			if strict then
				return hasClearDash(pos, c, r)
			end
			return canSee(pos, c)
		end
		
		
		
		-- Despawn: không thấy người chơi + cách xa hơn DespawnDistance, liên tục DespawnTime giây
		local unseenSince = nil
		local function shouldDespawn(c, r)
		if not canDespawn then return end
			if not canSee(pos, c) and (r.Position - pos).Magnitude > CONFIG.DespawnDistance then
				unseenSince = unseenSince or os.clock()
				return os.clock() - unseenSince >= CONFIG.DespawnTime
			end
			unseenSince = nil
			return false
		end

		local function despawn()
		if not canDespawn then return end
			print("[Torment] Không thấy người chơi và quá xa - despawn")
			fadeOutEntity(entityModel, CONFIG.DespawnFadeTime)
			return false
		end
		
				local function computeToRoblox(goal)
			local feet = pos - Vector3.new(0, CONFIG.Size.Y / 2, 0)
			local ok = pcall(function()
				path:ComputeAsync(feet, goal)
			end)
			if ok and path.Status == Enum.PathStatus.Success then
				return path:GetWaypoints()
			end
			return nil
		end

		local function computeTo(goal)
			if CONFIG.UseAStar then
				local feet = pos - Vector3.new(0, CONFIG.Size.Y / 2, 0)
				local wps = AStar.find(feet, goal, function()
					return not running or not entity.Parent
				end)
				if wps then return wps end
				if not running or not entity.Parent then return nil end
				if not CONFIG.AStarFallback then return nil end
			end
			return computeToRoblox(goal)
		end

		-- Chọn đích + tính đường. Trả về waypoints và điểm đích (nil nếu đi thẳng về người chơi)
		local function plan(c, r)
			if strict then
				local spots = findClearSpots(r, c, badGoals)
				table.sort(spots, function(a, b)
					return (a - pos).Magnitude < (b - pos).Magnitude
				end)

				local bestWps, bestLen, bestGoal
				for i = 1, math.min(#spots, CONFIG.PathCandidates) do
					local wps = computeTo(spots[i])
					if wps then
												local len = pathLength(wps) + (wps.Partial and 100000 or 0)
						if not bestLen or len < bestLen then
							bestWps, bestLen, bestGoal = wps, len, spots[i]
						end
					else
						table.insert(badGoals, spots[i]) -- không tới được, đừng thử lại
					end
				end
				if bestWps then return bestWps, bestGoal end
			end
			-- Chế độ lỏng, hoặc không có chỗ thông thoáng nào tới được: đi về phía người chơi
			return computeTo(r.Position), nil
		end

		while running and entity.Parent do
			local c, r = getRoot()
			if not r then return false end
			if arrived(c, r) then return true end
						if shouldDespawn(c, r) then return despawn() end

			local wps, goal = plan(c, r)
			if not wps then
				task.wait(0.3)
				continue
			end

			local planPlayerPos = r.Position
			local nextIdx = 2
			local stuckTimer = 0
			local lastPos = pos

			while running and entity.Parent and nextIdx <= #wps do
				local dt = RunService.Heartbeat:Wait()
				local c2, r2 = getRoot()
				if not r2 then return false end
				if arrived(c2, r2) then return true end
				
								if shouldDespawn(c2, r2) then return despawn() end

				-- Người chơi đã đi xa so với lúc tính đường => tính lại
				if (r2.Position - planPlayerPos).Magnitude > CONFIG.RepathMoveDistance then break end

				-- Cắt góc: đi thẳng tới waypoint kế tiếp được thì bỏ qua waypoint hiện tại
				local nxt = wps[nextIdx + 1]
				if nxt then
					local curFloorY = pos.Y - CONFIG.Size.Y / 2
					if math.abs(nxt.Position.Y - curFloorY) < 1.5 and clearTo(pos, nxt.Position) then
						nextIdx += 1
					end
				end

				-- Di chuyển: tăng tốc dần, xoay mặt từ từ
				local wp = wps[nextIdx].Position
				local flat = Vector3.new(wp.X - pos.X, 0, wp.Z - pos.Z)
				speed = math.min(speed + CONFIG.PathAccel * dt, CONFIG.PathSpeed)
				local stepLen = speed * dt
				local newPos
				if flat.Magnitude <= stepLen then
					newPos = Vector3.new(wp.X, pos.Y, wp.Z)
					nextIdx += 1
				else
					newPos = pos + flat.Unit * stepLen
					local turned = facing:Lerp(flat.Unit, math.min(dt * 10, 1))
					if turned.Magnitude > 0.01 then facing = turned.Unit end
				end
				pos = snapFloor(newPos, dt)
				face(facing)

				-- Chống kẹt: không tiến được thì bỏ điểm đích này, chọn chỗ khác
				stuckTimer += dt
				if stuckTimer >= 0.6 then
					if (pos - lastPos).Magnitude < 1 then
						if goal then table.insert(badGoals, goal) end
						break
					end
					stuckTimer = 0
					lastPos = pos
				end
			end

			RunService.Heartbeat:Wait() -- đảm bảo luôn nhường khung hình giữa các lần tính lại
		end
		return false
	end

	-- Vòng lặp chính
	while running and entity.Parent and not caught do
		if not runSegment() then break end

		local c, r = getRoot()
		if not r then break end
		if not hasClearDash(pos, c, r) then
			-- Càng xa người chơi thì chờ càng lâu trước khi bắt đầu tìm đường (0.1s -> 2s)
			local alpha = math.clamp((r.Position - pos).Magnitude / CONFIG.PathWaitFarDistance, 0, 1)
			task.wait(CONFIG.PathWaitMin + (CONFIG.PathWaitMax - CONFIG.PathWaitMin) * alpha)
			if not running then break end
			if not pathfindUntilSeen() then break end
		end
	end

	if caught then
		print("[Torment] Bạn bị bắt")
				if CONFIG.Kill then
			
-- Script Path: game:GetService("Players").Vitquay2800.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Jumpscares.Torment
-- Took 0.07s to decompile.
-- Executor: Delta (1.0.750.2046)

local BASE2 = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/"
local folder2 = "TormentJumps"

-- key trong code = tên file trên GitHub (không gồm .mp3)
local files2 = {
    chargejump = "chargejump",
    glassbreak = "glassbreak",
    tormentjump = "tormentjump",
}

local getasset2 = getcustomasset or getsynasset

if not isfolder(folder2) then
    makefolder(folder2)
end

local Sounds2 = {}

for key2, filename2 in pairs(files2) do
    local path = folder2 .. "/" .. filename2 .. ".mp3"

    if not isfile(path) then
        local ok, data = pcall(function()
            return game:HttpGet(BASE2 .. filename2 .. ".mp3")
        end)
        if ok and data then
            writefile(path, data)
        else
            warn("Không tải được: " .. filename2)
        end
    end

    if isfile(path) then
        local sound = Instance.new("Sound")
        sound.Name = key2
        sound.SoundId = getasset2(path)
        sound.Volume = 1
        sound.Parent = nil
        Sounds2[key2] = sound
    end
end

local v_u_1 = game:GetService("Players")
local v_u_2 = game:GetService("RunService")
local v_u_3 = game:GetService("TweenService")
local v_u_4 = game:GetService("CaptureService")
local v_u_5 = game:GetService("SoundService")
local v_u_6 = game:GetService("StarterGui")
local v_u_7 = game:GetService("Debris")
local v_u_8 = Color3.fromRGB(75, 79, 255)
local v_u_9 = Color3.fromRGB(225, 232, 255)
local v_u_10 = Color3.fromRGB(70, 72, 95)
local v_u_11 = Color3.fromRGB(255, 40, 40)
local v_u_12 = {
0.035,
0.09,
0.22,
0.42
}
local function v_u_22(p13, p14) -- name: Sample
local v15 = p13.Keypoints
for v16 = 2, #v15 do
local v17 = v15[v16 - 1]
local v18 = v15[v16]
if p14 > v18.Time then
continue
end
local v19 = v17.Value
local v20 = (v18.Value - v17.Value) * (p14 - v17.Time)
local v21 = v18.Time - v17.Time
return v19 + v20 / math.max(v21, 0.0001)
end
return v15[#v15].Value
end
local function v_u_34(p23, p24, p25, p26, p27, p28) -- name: Line
local v29 = p25 - p24
local v30 = Instance.new("Frame")
v30.BorderSizePixel = 0
v30.BackgroundColor3 = p27
v30.AnchorPoint = Vector2.new(0.5, 0.5)
v30.Position = UDim2.fromOffset((p24.X + p25.X) / 2, (p24.Y + p25.Y) / 2)
v30.Size = UDim2.fromOffset(v29.Magnitude, p26)
local v31 = v29.Y
local v32 = v29.X
local v33 = math.atan2(v31, v32)
v30.Rotation = math.deg(v33)
v30.ZIndex = p28
v30.Parent = p23
return v30
end
local function v_u_45(p35, p36, p37, p38) -- name: Trim
local v39 = {}
for v40, v41 in p35 do
local v42 = p35[(v40 - 2) % #p35 + 1]
local v43 = (v41[p36] - p37) * p38 >= 0
if v43 ~= ((v42[p36] - p37) * p38 >= 0) then
local v44 = (p37 - v42[p36]) / (v41[p36] - v42[p36])
table.insert(v39, v42:Lerp(v41, v44))
end
if not v43 then
continue
end
table.insert(v39, v41)
end
return v39
end
local function v_u_48(p46, p47) -- name: Clip
-- upvalues: (copy) v_u_45
return v_u_45(v_u_45(v_u_45(v_u_45(p46, "X", 0, 1), "X", p47.X, -1), "Y", 0, 1), "Y", p47.Y, -1)
end
local function v_u_57(p49, p50) -- name: Span
local v51 = nil
local v52 = nil
for v53, v54 in p49 do
local v55 = p49[v53 % #p49 + 1]
if v54.Y <= p50 == (v55.Y <= p50) then
continue
end
local v56 = v54.X + (p50 - v54.Y) * (v55.X - v54.X) / (v55.Y - v54.Y)
v51 = math.min(v51 or v56, v56)
v52 = math.max(v52 or v56, v56)
end
return v51, v52
end
local function v_u_96(p58, p59, p60, p61) -- name: Shard
-- upvalues: (copy) v_u_48, (copy) v_u_57, (copy) v_u_9, (copy) v_u_34
local v62 = v_u_48(p58, p59)
if #v62 < 3 then
return nil
end
local v63 = Vector2.zero
local v64 = (1 / 0)
local v65 = (1 / 0)
local v66 = (-1 / 0)
local v67 = (-1 / 0)
for _, v68 in v62 do
local v69 = v68.X
v64 = math.min(v64, v69)
local v70 = v68.Y
v65 = math.min(v65, v70)
local v71 = v68.X
v66 = math.max(v66, v71)
local v72 = v68.Y
v67 = math.max(v67, v72)
v63 = v63 + v68 / #v62
end
local v73 = v65 / 4
local v74 = math.floor(v73) * 4
local v75 = Vector2.new(math.floor(v64) - 2, v74 - 2)
local v76 = Vector2.new(math.ceil(v66) + 2, math.ceil(v67) + 2) - v75
local v77 = Instance.new("Frame")
v77.BackgroundTransparency = 1
v77.BorderSizePixel = 0
v77.AnchorPoint = Vector2.new(0.5, 0.5)
v77.Size = UDim2.fromOffset(v76.X, v76.Y)
v77.ZIndex = 2
local v78 = Instance.new("UIScale")
v78.Parent = v77
local v79 = {}
for v80 = v74, v67, 4 do
local v81, v82 = v_u_57(v62, v80 + 2)
if not v81 then
continue
end
local v83 = v81 - 0.5
local v84 = math.floor(v83)
local v85 = v82 + 0.5
local v86 = math.ceil(v85)
local v87 = Instance.new("Frame")
v87.BackgroundTransparency = 1
v87.BorderSizePixel = 0
v87.ClipsDescendants = true
v87.Position = UDim2.fromOffset(v84 - v75.X, v80 - v75.Y)
v87.Size = UDim2.fromOffset(v86 - v84, 4)
local v88 = Instance.new("ImageLabel")
v88.BorderSizePixel = 0
v88.Position = UDim2.fromOffset(-v84, -v80)
v88.Size = UDim2.fromOffset(p59.X, p59.Y)
if p60 then
v88.BackgroundTransparency = 1
v88.Image = p60
else
v88.BackgroundColor3 = v_u_9
v88.BackgroundTransparency = 0.9
end
v88.Parent = v87
v87.Parent = v77
table.insert(v79, v88)
end
local v89 = {}
for v90, v91 in p58 do
local v92 = v_u_34(v77, v91 - v75, p58[v90 % #p58 + 1] - v75, 2, v_u_9, 3)
v92.BackgroundTransparency = 0.3
v92.Visible = false
table.insert(v89, v92)
end
local v93 = v63 - p61
local v94 = {
["Group"] = v77,
["Scale"] = v78,
["Images"] = v79,
["Home"] = v75 + v76 / 2,
["Reach"] = v76.Magnitude / 2,
["Edges"] = v89
}
local v95
if v93.Magnitude > 1 then
v95 = v93.Unit
else
v95 = Vector2.new(0, 1)
end
v94.Away = v95
v94.Distance = v93.Magnitude
v94.Nudge = p59.Y * (0.003 + math.random() * 0.005)
v94.Facet = 0.78 + math.random() * 0.22
v94.Kick = 60 + math.random() * 220
v94.Pop = -(50 + math.random() * 200)
v94.Shrink = 0.35 + math.random() * 0.25
return v94
end

local v_u_1 = game:GetService("Players")
local v_u_2 = game:GetService("RunService")
local v_u_3 = game:GetService("TweenService")
local v_u_4 = game:GetService("CaptureService")
local v_u_5 = game:GetService("SoundService")
local v_u_6 = game:GetService("StarterGui")
local v_u_7 = game:GetService("Debris")
local function runTorment()
local p97 = {}
-- upvalues: (copy) v_u_1, (copy) v_u_5, (copy) v_u_7, (copy) v_u_6, (copy) v_u_4, (copy) v_u_2, (copy) v_u_12, (copy) v_u_96, (copy) v_u_34, (copy) v_u_9, (copy) v_u_11, (copy) v_u_3, (copy) v_u_10, (copy) v_u_8, (copy) v_u_22
p97.deathtick = tick() + 4.55 + 0.35
local v_u_98 = v_u_1.LocalPlayer
local v_u_99 = v_u_98.Character
if v_u_99 then
v_u_99 = v_u_98.Character:FindFirstChild("HumanoidRootPart")
end
if v_u_99 then
v_u_99.Anchored = true
end
local v100 = workspace.CurrentCamera
v100.CameraType = Enum.CameraType.Scriptable
local v101 = Instance.new("Sound")
v101.SoundId = "rbxassetid://79401537713175"
v101.Volume = 0.8
v101.PlaybackSpeed = 1.25
v101.Parent = v_u_5
v_u_7:AddItem(v101, 12)
local v102 = Instance.new("Sound")
v102.SoundId = Sounds2.glassbreak.SoundId
v102.Volume = 0.7
v102.PlaybackSpeed = 1.3
v102.Parent = v_u_5
v_u_7:AddItem(v102, 12)
local v_u_103 = Instance.new("Sound")
v_u_103.SoundId = Sounds2.glassbreak.SoundId
v_u_103.Volume = 1
v_u_103.PlaybackSpeed = 0.9
v_u_103.Parent = v_u_5
v_u_7:AddItem(v_u_103, 12)
local v_u_104 = Instance.new("Sound")
v_u_104.SoundId = Sounds2.chargejump.SoundId
v_u_104.Volume = 1
v_u_104.PlaybackSpeed = 1
v_u_104.Parent = v_u_5
v_u_7:AddItem(v_u_104, 12)
local v_u_105 = Instance.new("Sound")
v_u_105.SoundId = "rbxassetid://87200374809344"
v_u_105.Volume = 1
v_u_105.PlaybackSpeed = 1
v_u_105.Parent = v_u_5
v_u_7:AddItem(v_u_105, 12)
local v_u_106 = Instance.new("Sound")
v_u_106.SoundId = Sounds2.tormentjump.SoundId
v_u_106.Volume = 1
v_u_106.PlaybackSpeed = 1
v_u_106.Parent = v_u_5
v_u_7:AddItem(v_u_106, 12)
local v_u_107 = nil
local function v109()
	v_u_6:SetCoreGuiEnabled(Enum.CoreGuiType.Captures, true)
	v_u_107 = v_u_4:TakeScreenshotCaptureAsync()
	v_u_6:SetCoreGuiEnabled(Enum.CoreGuiType.Captures, false)
end
pcall(v109)
local v110 = os.clock()
while not v_u_107 and os.clock() - v110 < 0.3 do
v_u_2.RenderStepped:Wait()
end
local v_u_111 = Instance.new("ScreenGui")
v_u_111.Name = "TormentJs"
v_u_111.IgnoreGuiInset = true
v_u_111.ResetOnSpawn = false
v_u_111.DisplayOrder = 50
v_u_111.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local v_u_112 = v100.ViewportSize
local v_u_113 = Instance.new("Frame")
v_u_113.BorderSizePixel = 0
v_u_113.BackgroundColor3 = Color3.new()
v_u_113.BackgroundTransparency = 1
v_u_113.Size = UDim2.fromScale(1, 1)
v_u_113.ZIndex = 1
v_u_113.Parent = v_u_111
local v_u_114 = Instance.new("EqualizerSoundEffect")
v_u_114.Name = "TormentMuffle"
v_u_114.LowGain = 0
v_u_114.MidGain = 0
v_u_114.HighGain = 0
v_u_114.Parent = v_u_5:WaitForChild("Main")
v_u_7:AddItem(v_u_114, 16.05)
local v_u_115 = Instance.new("Frame")
v_u_115.BackgroundTransparency = 1
v_u_115.Size = UDim2.fromScale(1, 1)
v_u_115.ZIndex = 2
v_u_115.Parent = v_u_111
local v_u_116 = v_u_112 / 2
local v117 = workspace:FindFirstChild("Torment")
if v117 then
v117 = v117:FindFirstChild("Torment")
end
if v117 then
local v118, v119 = v100:WorldToViewportPoint(v117.Position)
if v119 then
local v120 = Vector2.new
local v121 = v118.X
local v122 = v_u_112.X * 0.2
local v123 = v_u_112.X * 0.8
local v124 = math.clamp(v121, v122, v123)
local v125 = v118.Y
local v126 = v_u_112.Y * 0.2
local v127 = v_u_112.Y * 0.8
v_u_116 = v120(v124, (math.clamp(v125, v126, v127)))
end
end
local v_u_128 = v_u_112.Magnitude
local v_u_129 = v_u_107
local v130 = {}
for v131 = 1, 10 do
local v132 = (v131 + (math.random() - 0.5) * 0.5) / 10 * 3.141592653589793 * 2
local v133 = {}
for v134, v135 in v_u_12 do
local v136 = v132 + (math.random() - 0.5) * 0.12
v133[v134] = v_u_116 + Vector2.new(math.cos(v136), (math.sin(v136))) * v_u_128 * v135 * (0.72 + math.random() * 0.56)
end
local v137 = v_u_116 + Vector2.new(math.cos(v132), (math.sin(v132))) * v_u_128 * 1.5
table.insert(v133, v137)
v130[v131] = v133
end
local v_u_138 = {}
local v_u_139 = {}
local v140 = 1
local function v_u_151(p141, p142, p143, p144) -- name: Seam
-- upvalues: (ref) v_u_116, (copy) v_u_128, (ref) v_u_34, (copy) v_u_115, (ref) v_u_9, (copy) v_u_139
local v145 = (p141 - v_u_116).Magnitude / (v_u_128 * 0.5)
local v146 = math.min(v145, 1)
local v147 = v_u_34(v_u_115, p141, p142, p143 + 3, Color3.new(), 4)
v147.BackgroundTransparency = v146 * 0.3 + 0.45
local v148 = v_u_34(v_u_115, p141, p142, p143, v_u_9, 5)
v148.BackgroundTransparency = v146 * 0.45 + 0.2
v147.Visible = false
v148.Visible = false
local v149 = v_u_139
local v150 = {
["From"] = p141,
["Way"] = (p142 - p141).Unit,
["Long"] = (p142 - p141).Magnitude,
["Delay"] = (p141 - v_u_116).Magnitude / 5000 + p144,
["Frames"] = { v147, v148 }
}
table.insert(v149, v150)
end
local v_u_152 = v140
local function v162(p153, p154, p155, p156) -- name: Split
-- upvalues: (copy) v_u_151
local v157 = p154 - p153
local v158 = p153:Lerp(p154, 0.35 + math.random() * 0.3)
local v159 = Vector2.new(-v157.Y, v157.X).Unit * (math.random() - 0.5)
local v160 = v157.Magnitude * 0.06
local v161 = v158 + v159 * math.min(v160, 8)
v_u_151(p153, v161, p155, p156)
v_u_151(v161, p154, p155, p156)
end
local function v169(p163, p164) -- name: Branch
-- upvalues: (copy) v_u_151
for _ = 1, math.random(1, 2) do
local v165 = p163:Lerp(p164, 0.25 + math.random() * 0.55)
local v166 = p164.Y - p163.Y
local v167 = p164.X - p163.X
local v168 = math.atan2(v166, v167) + (math.random() < 0.5 and -1 or 1) * (0.5 + math.random() * 0.5)
v_u_151(v165, v165 + Vector2.new(math.cos(v168), (math.sin(v168))) * (15 + math.random() * 45), 1, 0.01)
end
end
for v170, v171 in v130 do
local v172 = v130[v170 % 10 + 1]
local v173 = v_u_96({ v_u_116, v171[1], v172[1] }, v_u_112, v_u_129, v_u_116)
if v173 then
local v174 = v173.Distance
v140 = math.max(v_u_152, v174)
v173.Group.Position = UDim2.fromOffset(v173.Home.X, v173.Home.Y)
v173.Group.Parent = v_u_115
table.insert(v_u_138, v173)
v_u_152 = v140
end
v162(v_u_116, v171[1], 2, 0)
v169(v_u_116, v171[1])
for v175 = 1, #v_u_12 do
local v176 = v_u_96({
v171[v175],
v172[v175],
v172[v175 + 1],
v171[v175 + 1]
}, v_u_112, v_u_129, v_u_116)
if v176 then
local v177 = v176.Distance
v140 = math.max(v_u_152, v177)
v176.Group.Position = UDim2.fromOffset(v176.Home.X, v176.Home.Y)
v176.Group.Parent = v_u_115
table.insert(v_u_138, v176)
v_u_152 = v140
end
v162(v171[v175], v171[v175 + 1], 2, 0)
if v175 < 3 or math.random() < 0.55 then
v162(v171[v175], v172[v175], v175 < 3 and 2 or 1, 0.02 + math.random() * 0.05)
end
if v175 >= #v_u_12 then
continue
end
v169(v171[v175], v171[v175 + 1])
end
end
for _ = 1, 12 do
local v178 = math.random() * 3.141592653589793 * 2
v_u_151(v_u_116, v_u_116 + Vector2.new(math.cos(v178), (math.sin(v178))) * (12 + math.random() * 45), 1, 0)
end
local v_u_179 = Instance.new("Frame")
v_u_179.BorderSizePixel = 0
v_u_179.BackgroundColor3 = v_u_9
v_u_179.AnchorPoint = Vector2.new(0.5, 0.5)
v_u_179.Position = UDim2.fromOffset(v_u_116.X, v_u_116.Y)
v_u_179.Size = UDim2.fromOffset(26, 26)
v_u_179.ZIndex = 6
v_u_179.Parent = v_u_115
local v180 = Instance.new("UICorner")
v180.CornerRadius = UDim.new(0.5, 0)
v180.Parent = v_u_179
local v181 = Vector2.new(v_u_112.X / 2, v_u_112.Y * 1.08)
local v182 = v_u_116
local v_u_183 = {}
for v184 = 1, 8 do
local v185 = (v184 / 8) ^ 1.8
local v186 = v_u_116:Lerp(v181, v185)
local v187 = v186 - v182
local v188 = v_u_34(v_u_111, v186 - v187 * 0.28, v186 + v187 * 0.28, v185 * 23 + 3, v_u_11, 6)
v188.Visible = false
v_u_183[v184] = v188
v182 = v186
end
local v_u_189 = {}
if v117 then
for _, v190 in v117:GetDescendants() do
if not v190:IsA("ParticleEmitter") then
continue
end
local v191 = v190.Color.Keypoints[1].Value
local v192 = v190.Brightness
local v193 = v191.R
local v194 = v191.G
local v195 = v191.B
local v196 = math.max(v193, v194, v195) * v192
if v196 > 1 then
v192 = v192 / v196
end
local v197 = {
["Texture"] = nil,
["Color"] = nil,
["Gain"] = nil,
["Size"] = nil,
["Fade"] = nil,
["Life"] = nil,
["Rate"] = nil,
["Turn"] = nil,
["Spin"] = nil,
["Speed"] = nil,
["Tile"] = nil,
["Order"] = nil,
["Owed"] = 0,
["Texture"] = v190.Texture,
["Color"] = Color3.new(v191.R * v192, v191.G * v192, v191.B * v192),
["Gain"] = math.clamp(v196, 1, 2.5),
["Size"] = v190.Size,
["Fade"] = v190.Transparency,
["Life"] = v190.Lifetime,
["Rate"] = v190.Rate * 0.6,
["Turn"] = v190.Rotation,
["Spin"] = v190.RotSpeed,
["Speed"] = v190.Speed,
["Tile"] = v190.FlipbookLayout ~= Enum.ParticleFlipbookLayout.None,
["Order"] = v190.ZOffset
}
table.insert(v_u_189, v197)
end
table.sort(v_u_189, function(p198, p199)
return p198.Order < p199.Order
end)
end
local v_u_200 = Instance.new("Frame")
v_u_200.BackgroundTransparency = 1
v_u_200.AnchorPoint = Vector2.new(0.5, 0.5)
v_u_200.ZIndex = 6
v_u_200.Parent = v_u_111
local v_u_201 = {}
local v_u_202 = {}
local function v_u_215(p203, p204, p205) -- name: Emit
-- upvalues: (copy) v_u_200, (copy) v_u_201
local v206 = Instance.new("ImageLabel")
v206.BackgroundTransparency = 1
v206.Image = p203.Texture
v206.ImageColor3 = p203.Color
v206.ImageTransparency = 1
v206.AnchorPoint = Vector2.new(0.5, 0.5)
v206.ZIndex = p204
if p203.Tile then
v206.ScaleType = Enum.ScaleType.Tile
v206.TileSize = UDim2.fromScale(4, 4)
end
v206.Parent = v_u_200
local v207 = math.random() * 3.141592653589793 * 2
local v208 = v_u_201
local v209 = {
["Label"] = v206,
["Layer"] = p203,
["Born"] = p205
}
local v210 = p203.Life
v209.Life = v210.Min + math.random() * (v210.Max - v210.Min)
local v211 = p203.Turn
v209.Turn = v211.Min + math.random() * (v211.Max - v211.Min)
local v212 = p203.Spin
v209.Spin = v212.Min + math.random() * (v212.Max - v212.Min)
local v213 = Vector2.new(math.cos(v207), (math.sin(v207)))
local v214 = p203.Speed
v209.Drift = v213 * (v214.Min + math.random() * (v214.Max - v214.Min)) * math.random()
table.insert(v208, v209)
end
for v216, v217 in { Color3.new(1, 0.25, 0.3), Color3.new(0.3, 0.4, 1), Color3.new(1, 1, 1) } do
local v218 = Instance.new("ImageLabel")
v218.BackgroundTransparency = 1
v218.Image = "rbxassetid://129919313734523"
v218.ImageColor3 = v217
v218.ImageTransparency = 1
v218.AnchorPoint = Vector2.new(0.5, 0.5)
v218.ZIndex = 6 + v216
v218.Parent = v_u_111
v_u_202[v216] = v218
end
local v_u_219 = Instance.new("Frame")
v_u_219.BorderSizePixel = 0
v_u_219.BackgroundColor3 = v_u_9
v_u_219.Size = UDim2.fromScale(1, 1)
v_u_219.ZIndex = 11
v_u_219.Parent = v_u_111
v_u_111.Parent = v_u_98:WaitForChild("PlayerGui")
v_u_7:AddItem(v_u_111, 16.05)
v101:Play()
v102:Play()
p97.deathtick = tick() + 4.55 + 0.1
local v_u_220 = os.clock()
local v_u_221 = false
local v_u_222 = false
local v_u_223 = false
local v_u_224 = false
local v_u_225 = false
local v_u_226 = v_u_129 ~= nil
local v_u_227 = 0
local v_u_228 = nil
v_u_228 = v_u_2.RenderStepped:Connect(function()
-- upvalues: (copy) v_u_220, (ref) v_u_227, (ref) v_u_228, (copy) v_u_111, (copy) v_u_113, (ref) v_u_3, (copy) v_u_105, (ref) v_u_6, (copy) v_u_99, (copy) v_u_98, (copy) v_u_114, (ref) v_u_129, (ref) v_u_226, (copy) v_u_138, (ref) v_u_221, (copy) v_u_103, (copy) v_u_139, (copy) v_u_179, (copy) v_u_115, (ref) v_u_152, (ref) v_u_10, (copy) v_u_112, (copy) v_u_219, (ref) v_u_9, (ref) v_u_8, (ref) v_u_222, (copy) v_u_104, (ref) v_u_223, (ref) v_u_224, (copy) v_u_106, (copy) v_u_183, (ref) v_u_116, (copy) v_u_200, (ref) v_u_225, (copy) v_u_189, (copy) v_u_215, (copy) v_u_201, (ref) v_u_22, (copy) v_u_202
local v229 = os.clock() - v_u_220
local v230 = v229 - v_u_227
v_u_227 = v229
if v229 >= 4.55 then
v_u_228:Disconnect()
for _, v231 in v_u_111:GetChildren() do
if v231 == v_u_113 then
continue
end
v231:Destroy()
end
v_u_3:Create(v_u_105, TweenInfo.new(0.4), {
["Volume"] = 0
}):Play()
v_u_6:SetCoreGuiEnabled(Enum.CoreGuiType.Captures, false)
if v_u_99 then
v_u_99.Anchored = false
end
task.spawn(function()
-- upvalues: (ref) v_u_98, (ref) v_u_111, (ref) v_u_114
local v232 = v_u_98.PlayerGui:FindFirstChild("MainUI")
if v232 then
v232 = v232:FindFirstChild("Death")
end
local v233 = os.clock()
while v232 and (v232.Parent and (not v232.Visible and os.clock() - v233 < 10)) do
task.wait()
end
task.wait(0.5)
v_u_111:Destroy()
v_u_114:Destroy()
end)
return
else
local v234 = v_u_114
local v235 = v229 / 0.25
local v236 = Enum.EasingStyle.Quad
local v237 = Enum.EasingDirection.Out
v234.HighGain = -80 * v_u_3:GetValue(math.clamp(v235, 0, 1), v236, v237)
local v238 = v_u_114
local v239 = v229 / 0.45
local v240 = Enum.EasingStyle.Quad
local v241 = Enum.EasingDirection.Out
v238.MidGain = -80 * v_u_3:GetValue(math.clamp(v239, 0, 1), v240, v241)
local v242 = v_u_114
local v243 = v229 / 0.6
local v244 = Enum.EasingStyle.Quad
local v245 = Enum.EasingDirection.In
v242.LowGain = -80 * v_u_3:GetValue(math.clamp(v243, 0, 1), v244, v245)
local v246 = v_u_113
local v247 = (v229 - 0.6) / 0.25
local v248 = Enum.EasingStyle.Quad
local v249 = Enum.EasingDirection.Out
v246.BackgroundTransparency = 1 - v_u_3:GetValue(math.clamp(v247, 0, 1), v248, v249)
if v_u_129 and not v_u_226 then
v_u_226 = true
for _, v250 in v_u_138 do
for _, v251 in v250.Images do
v251.Image = v_u_129
v251.BackgroundTransparency = 1
end
end
end
if v229 >= 0.6 and not v_u_221 then
v_u_221 = true
v_u_103:Play()
for _, v252 in v_u_139 do
for _, v253 in v252.Frames do
v253:Destroy()
end
end
local v254 = v_u_139
table.clear(v254)
v_u_179:Destroy()
for _, v255 in v_u_138 do
for _, v256 in v255.Edges do
v256.Visible = true
end
end
end
for _, v257 in v_u_139 do
local v258 = (v229 - v257.Delay) * 5000
local v259 = v257.Long
local v260 = math.clamp(v258, 0, v259)
local v261 = v257.From + v257.Way * v260 / 2
for _, v262 in v257.Frames do
v262.Visible = v260 > 0
v262.Position = UDim2.fromOffset(v261.X, v261.Y)
v262.Size = UDim2.fromOffset(v260, v262.Size.Y.Offset)
end
end
if v_u_179.Parent then
local v263 = v_u_179
local v264 = v229 / 0.3
v263.BackgroundTransparency = math.min(v264, 1)
end
local v265 = 1 - v229 / 0.35
local v266 = math.max(v265, 0) * 10
if v229 >= 0.6 then
local v267 = 1 - (v229 - 0.6) / 0.25
v266 = v266 + math.max(v267, 0) * 6
end
v_u_115.Position = UDim2.fromOffset((math.random() - 0.5) * 2 * v266, (math.random() - 0.5) * 2 * v266)
for _, v268 in v_u_138 do
if not v268.Group.Visible then
continue
end
local v269 = (v229 - 0.1) / 0.08
local v270 = Enum.EasingStyle.Quad
local v271 = Enum.EasingDirection.Out
local v272 = v_u_3:GetValue(math.clamp(v269, 0, 1), v270, v271)
local v273 = v268.Away * v268.Nudge * v272
if v229 >= 0.1 and not v268.Lit then
v268.Lit = true
for _, v274 in v268.Images do
v274.ImageColor3 = Color3.new(v268.Facet, v268.Facet, v268.Facet)
end
end
local v275 = v229 - 0.6 - v268.Distance / v_u_152 * 0.35
local v276
if v275 > 0 then
if not v268.Falling then
v268.Falling = true
for _, v277 in v268.Images do
local v278 = {
["ImageColor3"] = v_u_10
}
v_u_3:Create(v277, TweenInfo.new(0.8), v278):Play()
end
end
v273 = v273 + (v268.Away * v268.Kick * v275 + Vector2.new(0, v268.Pop * v275 + 2400 * v275 * v275 / 2))
local v279 = v268.Shrink
local v280 = Enum.EasingStyle.Quad
local v281 = Enum.EasingDirection.Out
v276 = 1 - v279 * v_u_3:GetValue(math.clamp(v275, 0, 1), v280, v281)
else
v276 = 1
end
v268.Scale.Scale = v276
v268.Group.Position = UDim2.fromOffset(v268.Home.X + v273.X, v268.Home.Y + v273.Y)
if v268.Home.Y + v273.Y - v268.Reach * v276 <= v_u_112.Y then
continue
end
v268.Group.Visible = false
end
if v229 < 3.75 then
v_u_219.BackgroundColor3 = v_u_9
local v282 = v_u_219
local v283 = 0.35 + v229 / 0.12
v282.BackgroundTransparency = math.min(v283, 1)
else
v_u_219.BackgroundColor3 = v_u_8
local v284 = v_u_219
local v285 = 0.25 + (v229 - 3.75) / 0.18
v284.BackgroundTransparency = math.min(v285, 1)
end
if v229 >= 2.1 and not v_u_222 then
v_u_222 = true
v_u_104:Play()
end
if v229 >= 3.45 and not v_u_223 then
v_u_223 = true
v_u_105:Play()
end
if v229 >= 3.75 and not v_u_224 then
v_u_224 = true
v_u_106:Play()
end
for v286, v287 in v_u_183 do
local v288
if 2.1 + (v286 - 1) * 0.1375 <= v229 then
v288 = v229 < 3.45
else
v288 = false
end
v287.Visible = v288
v287.BackgroundTransparency = 0.15 + math.random() * 0.2
end
if v229 >= 1.85 then
local v289, v290, v291, v292, v293
if v229 < 3.45 then
local v294 = (v229 - 2.1) / 1.35
local v295 = Enum.EasingStyle.Quad
local v296 = Enum.EasingDirection.Out
local v297 = v_u_3:GetValue(math.clamp(v294, 0, 1), v295, v296)
v289 = v_u_112.Y * (0.11 - 0.02 * v297)
v290 = v_u_116
v291 = 0.5 + 3 * v297
v292 = 1 + 2 * v297
local v298 = (v229 - 1.85) / 0.25
local v299 = Enum.EasingStyle.Quad
local v300 = Enum.EasingDirection.Out
v293 = 1 - v_u_3:GetValue(math.clamp(v298, 0, 1), v299, v300) * (0.85 + math.random() * 0.15)
elseif v229 < 3.75 then
local v301 = (v229 - 3.45) / 0.2999999999999998
local v302 = Enum.EasingStyle.Quart
local v303 = Enum.EasingDirection.In
local v304 = v_u_3:GetValue(math.clamp(v301, 0, 1), v302, v303)
v289 = v_u_112.Y * (0.09 + 1.41 * v304)
v290 = v_u_116:Lerp(v_u_112 / 2, v304)
v291 = 3 + 6 * v304
v292 = 3 + 6 * v304
v293 = 0
else
v289 = v_u_112.Y * (1.5 + 0.15 * (v229 - 3.75))
v290 = v_u_112 / 2
v292 = 9
v291 = 7
v293 = 0
end
v_u_200.Size = UDim2.fromOffset(v289, v289)
v_u_200.Position = UDim2.fromOffset(v290.X + (math.random() - 0.5) * v291, v290.Y + (math.random() - 0.5) * v291)
if not v_u_225 then
v_u_225 = true
for v305, v306 in v_u_189 do
local v307 = v306.Rate * v306.Life.Min
for _ = 1, math.floor(v307) do
v_u_215(v306, v305, v229 - math.random() * v306.Life.Min)
end
end
end
for v308, v309 in v_u_189 do
v309.Owed = v309.Owed + v309.Rate * v230
while v309.Owed >= 1 do
v309.Owed = v309.Owed - 1
v_u_215(v309, v308, v229)
end
end
for v310 = #v_u_201, 1, -1 do
local v311 = v_u_201[v310]
local v312 = v229 - v311.Born
local v313 = v312 / v311.Life
if v313 >= 1 then
v311.Label:Destroy()
v_u_201[v310] = v_u_201[#v_u_201]
v_u_201[#v_u_201] = nil
else
local v314 = v_u_22(v311.Layer.Size, v313) / 4.5
v311.Label.Size = UDim2.fromScale(v314, v314)
v311.Label.Position = UDim2.fromScale(0.5 + v311.Drift.X * v312 / 4.5, 0.5 + v311.Drift.Y * v312 / 4.5)
v311.Label.Rotation = v311.Turn + v311.Spin * v312
local v315 = v311.Label
local v316 = (1 - v_u_22(v311.Layer.Fade, v313)) * v311.Layer.Gain
v315.ImageTransparency = 1 - math.min(v316, 1) * (1 - v293)
end
end
for v317, v318 in v_u_202 do
local v319
if v317 == 1 then
v319 = v292
else
v319 = v317 ~= 2 and 0 or -v292
end
v318.Size = UDim2.fromOffset(v289, v289)
v318.Position = UDim2.fromOffset(v290.X + v319 + (math.random() - 0.5) * 2 * v291, v290.Y + (math.random() - 0.5) * 2 * v291)
v318.Rotation = (math.random() - 0.5) * (v229 >= 3.75 and 6 or 2)
local v320
if v317 == 3 then
v320 = #v_u_189 ~= 0 and 1 or v293
else
v320 = 0.55 + 0.45 * v293
end
v318.ImageTransparency = v320
end
end
end
end)
end

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local death = player.PlayerGui:WaitForChild("MainUI"):WaitForChild("Death")

task.spawn(function() 
task.wait(5)
local c = player.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if hum then hum.Health = 0 end
			end) 

		local ok, err = pcall(runTorment)  
		if not ok then  
			warn("Torment error:", err)  
		end  

	
		end
	end

		entityModel:Destroy()
end

task.spawn(function()
	repeat
		runOnce()
		if not CONFIG.Loop then break end
		task.wait(math.random(CONFIG.LoopDelay[1], CONFIG.LoopDelay[2]))
	until not running
end)
