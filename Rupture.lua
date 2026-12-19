---====== Load spawner ======---

local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/cjkdkejjfjfjcjjjcjvjtkrkko92888777/piuyqykpcbbejsjbxhdkkksiaokdjhhsjsjhhxhhd/refs/heads/main/Rupturespawn"))()
local stillcrack = true
---====== Create entity ======---

local link = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/RuptureStufflol.rbxm"
local file = "RuptureStufflol.rbxm"

if not isfile(file) then
	writefile(file, game:HttpGet(link))
end

local objs = game:GetObjects(getcustomasset(file))
local obj

if #objs == 1 then
	obj = objs[1]
else
	obj = Instance.new("Folder")
	obj.Name = "RuptureAssets"
	for _, o in ipairs(objs) do
		o.Parent = obj
	end
end

obj.Parent = workspace

local link2 = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/rupturefinalfire2.rbxm"
local file2 = "jcjdkkdkxjdjf"

if not isfile(file2) then
	writefile(file2, game:HttpGet(link2))
end

local objs2 = game:GetObjects(getcustomasset(file2))
local obj2

if #objs2 == 1 then
	obj2 = objs2[1]
else
	obj2 = Instance.new("Folder")
	obj2.Name = "RuptureFire"
	for _, o in ipairs(objs2) do
		o.Parent = obj2
	end
end

local link3 = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/RuptureFar.rbxm"
local file3 = "ndjdjndjsjjdx"

if not isfile(file3) then
	writefile(file3, game:HttpGet(link3))
end

local objs3 = game:GetObjects(getcustomasset(file2))
local obj3

if #objs3 == 1 then
	obj3 = objs3[1]
else
	obj3 = Instance.new("Folder")
	obj3.Name = "RuptureFire"
	for _, o in ipairs(objs3) do
		o.Parent = obj3
	end
end

obj3.Parent = workspace 

local entity = Spawner:Create({
	Entity = {
		Name = "Rupture",
		Asset = "https://github.com/lynguyen26031993-design/-u/raw/refs/heads/main/NewRupture.rbxm",
		HeightOffset = 3
	},
	Lights = {
		Flicker = {
			Enabled = false,
			Duration = 4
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
		Values = {10, 10, 0.01, 0.02} -- Magnitude, Roughness, FadeIn, FadeOut
	},
	Movement = {
		Speed = 300,
		Delay = 8,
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
		Enabled = true,
		Range = 12,
		Amount = 0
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
		Cause = "Rupture"
	}
})

---====== Debug entity ======---

entity:SetCallback("OnSpawned", function()
	print("Entity has spawned")

	
end)

entity:SetCallback("OnStartMoving", function()
    print("Entity has started moving")
    task.spawn(function()
	while entity.Model and entity.Model.Parent do
		local rupture = entity.Model.Rupture

		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 1
		part.Size = Vector3.new(1, 1, 1)
		part.CFrame = rupture.CFrame
		part.Parent = workspace
		
		

		local fire2 = rupture.Fire:Clone()
		fire2.Parent = part

		for _, obj in ipairs(fire2:GetDescendants()) do
			if obj:IsA("ParticleEmitter") then
				obj:Emit(5)
			end
		end

	

		task.wait(0.05)
	end
end)

task.spawn(function()
	while entity.Model and entity.Model.Parent do
		local rupture = entity.Model.Rupture

	
		local fire = obj2:Clone()
fire.Parent = workspace
fire.CFrame = rupture.CFrame - Vector3.new(0,6.5,0)
fire.Embers.Lifetime = NumberRange.new(1.5, 2)
fire.Embers.Rate = 30
fire.Fire.Lifetime = NumberRange.new(1, 1)
fire.Fire.Rate = 30
fire.Flare.Rate = 30
fire.Flare.Lifetime = NumberRange.new(1.5, 1.5)
fire.Smoke.Lifetime = NumberRange.new(1.5, 3)

	task.spawn(function() 
	task.wait(11)

local TweenService = game:GetService("TweenService")
local ti = TweenInfo.new(1, Enum.EasingStyle.Linear)

local maxLifetime = 0

for _, v in ipairs(fire:GetDescendants()) do
	if v:IsA("ParticleEmitter") then
		maxLifetime = math.max(maxLifetime, v.Lifetime.Max)
		TweenService:Create(v, ti, { Rate = 0 }):Play()
	elseif v:IsA("Sound") then
		TweenService:Create(v, ti, { Volume = 0 }):Play()
	elseif v:IsA("PointLight") then
		TweenService:Create(v, ti, { Range = 0, Brightness = 0 }):Play()
	end
end

-- let the fade finish, plus time for remaining particles to die out
task.wait(math.max(1, maxLifetime + 1))
fire:Destroy()
end) 

		task.wait(0.02)
	end
end)

    -- Script Path: game:GetService("ReplicatedStorage").FloorReplicated.ClientRemote.Rupture
-- Took 0.05s to decompile.
-- Executor: Delta (1.0.750.2046)
local Players = game:GetService("Players")
local player = Players.LocalPlayer

task.spawn(function()
	local model = entity.Model
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildWhichIsA("Humanoid")

	if not model or not hrp or not hum then return end

	while model.Parent do
		if char:GetAttribute("Hiding") == true then
			local distance = (model:GetPivot().Position - hrp.Position).Magnitude

			if distance <= 30 then
				hum.Health = math.max(0, hum.Health - 20)
				break
			end
		end

		task.wait(0.1)
	end
end)

local CollectionService = game:GetService("CollectionService")
local Main_Game = require(Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game)

local function LoadCustomInstance(link)
    local file = link:match("[^/]+$"):gsub("%?.*", "")

    if not isfile(file) then
        writefile(file, game:HttpGet(link))
    end

    return game:GetObjects(getcustomasset(file))[1]
end

local Earthquake = LoadCustomInstance(
    "https://github.com/RegularVynixu/DOORS-Entity-Spawner-V2/raw/main/Assets/Earthquake.rbxm"
)

local function earthquake()
    Main_Game.camShaker:ShakeOnce(4, 12, 1, 5)
    Main_Game.camShaker:ShakeOnce(10, 2, 3, 3)
local soundbla = Earthquake.SoundEarthquake:Clone() 
soundbla.Parent = workspace
    soundbla.Volume = 1.5
    soundbla:Play()
    
    

    local particles = {}

    for _, part in CollectionService:GetTagged("PartCeiling") do
        local amount = math.clamp(part.Size.Magnitude * 0.7, 0, 150)

        for _, emitter in Earthquake.Particles:GetChildren() do
            local clone = emitter:Clone()
            clone.Parent = part
            clone:Emit(amount / 10)
            clone.Enabled = true

            table.insert(particles, clone)
        end
    end

    task.wait(4)

    for _, emitter in particles do
        emitter.Enabled = false
    end
end

task.spawn(function()
    repeat
        task.wait(0.1)
    until entity.Model

    local model = entity.Model
    local hrp = Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart")

    while model.Parent and hrp.Parent do
        local distance = (model:GetPivot().Position - hrp.Position).Magnitude

        if distance <= 100 then
        for i = 1, 3 do
            task.spawn(earthquake)
            end
            
            task.spawn(function() 
            local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CurrentRooms = workspace:WaitForChild("CurrentRooms")
local Module_Events = require(
	ReplicatedStorage.ModulesClient.Module_Events
)

local FlickeredRooms = {}

for _, room in ipairs(CurrentRooms:GetChildren()) do
	if room:IsA("Model") and not FlickeredRooms[room] then
		FlickeredRooms[room] = true
		Module_Events.flicker(room, 1)
	end
end
end) 

            break
        end

        task.wait(0.1)
    end
end)


local v_u_1 = game:GetService("Players")
local v_u_2 = game:GetService("RunService")
local v_u_3 = game:GetService("SoundService")
local v_u_4 = game:GetService("TweenService")
local v_u_5 = game:GetService("Debris")
local v_u_6 = game:GetService("ContentProvider")
local v_u_7 = require(game.ReplicatedStorage.ModulesClient.Module_Events)
local v_u_8 = Color3.fromRGB(14, 13, 12)
local v_u_9 = Color3.fromRGB(30, 28, 26)
local v_u_10 = nil
local v_u_11 = nil
local function v_u_17(p12, p13, p14) -- name: Play
    -- upvalues: (copy) v_u_5, (copy) v_u_3
    local v15 = p12:Clone()
    v15.PlaybackSpeed = p12.PlaybackSpeed * (p14 or 1)
    if p13 then
        local v16 = Instance.new("Attachment")
        v16.WorldPosition = p13
        v16.Parent = workspace.Terrain
        v15.Parent = v16
        v_u_5:AddItem(v16, 12)
    else
        v15.Parent = v_u_3
        v_u_5:AddItem(v15, 12)
    end
    v15:Play()
    return v15
end
local function v_u_24(p18) -- name: Params
    -- upvalues: (ref) v_u_11, (copy) v_u_1
    local v19 = {}
    if not (v_u_11 and v_u_11.Parent) then
        v_u_11 = Instance.new("Folder")
        v_u_11.Name = "RuptureCracks"
        v_u_11.Parent = workspace
    end
    v19[1] = v_u_11
    local v20 = p18:FindFirstChild("Assets")
    if v20 then
        table.insert(v19, v20)
    end
    for _, v21 in v_u_1:GetPlayers() do
        if not v21.Character then
            continue
        end
        local v22 = v21.Character
        table.insert(v19, v22)
    end
    local v23 = RaycastParams.new()
    v23.FilterType = Enum.RaycastFilterType.Exclude
    v23.FilterDescendantsInstances = v19
    v23.RespectCanCollide = true
    return v23
end
local function v_u_34(p25) -- name: Tall
    if p25 then
        local v26 = p25.Normal.Y
        if math.abs(v26) <= 0.3 and p25.Instance:IsA("BasePart") then
            local v27 = p25.Instance.CFrame
            local v28 = p25.Instance.Size
            local v29 = v27.RightVector.Y
            local v30 = math.abs(v29) * v28.X
            local v31 = v27.UpVector.Y
            local v32 = v30 + math.abs(v31) * v28.Y
            local v33 = v27.LookVector.Y
            return v32 + math.abs(v33) * v28.Z >= 2
        end
    end
    return false
end
local function v_u_56(p_u_35, p_u_36, p_u_37, p_u_38, p39, p_u_40, p41, p42, p43) -- name: Line
    -- upvalues: (copy) v_u_4
    local v44 = p41 or 0
    local v_u_45 = (p_u_37 - p_u_36).Magnitude
    local v46 = p_u_35:GetAttribute("Made") or 0
    if v_u_45 < 0.05 or not p43 and v46 >= 900 then
        return v44
    end
    if not p43 then
        p_u_35:SetAttribute("Made", v46 + 1)
    end
    local v_u_47 = p_u_40 * 0.030000000000000002
    local v_u_48 = Instance.new("Part")
    v_u_48.Anchored = true
    v_u_48.CanCollide = false
    v_u_48.CanQuery = false
    v_u_48.CanTouch = false
    v_u_48.CastShadow = false
    v_u_48.Material = Enum.Material.Basalt
    v_u_48.Color = p39
    v_u_48.Size = Vector3.new(p_u_38, 0.05, 0.05)
    v_u_48.CFrame = CFrame.lookAt(p_u_36, p_u_37, p_u_40) + v_u_47
    local v_u_49 = v_u_45 / (p42 or 14)
    task.delay(v44, function()
        -- upvalues: (copy) p_u_35, (copy) v_u_48, (ref) v_u_4, (copy) v_u_49, (copy) p_u_38, (copy) v_u_45, (copy) p_u_36, (copy) p_u_37, (copy) p_u_40, (copy) v_u_47
        if p_u_35.Parent then
            v_u_48.Parent = p_u_35
            local v50 = v_u_4
            local v51 = v_u_48
            local v52 = TweenInfo.new(v_u_49, Enum.EasingStyle.Linear)
            local v53 = {}
            local v54 = p_u_38
            local v55 = v_u_45 + p_u_38 * 0.5
            v53.Size = Vector3.new(v54, 0.05, v55)
            v53.CFrame = CFrame.lookAt((p_u_36 + p_u_37) / 2, p_u_37, p_u_40) + v_u_47
            v50:Create(v51, v52, v53):Play()
        end
    end)
    return v44 + v_u_49
end
local function v_u_79(p57, p58, p59, p60, p61, p62, p63, p64, p65) -- name: Branch
    -- upvalues: (copy) v_u_56, (copy) v_u_8, (copy) v_u_9, (copy) v_u_79
    local v66 = math.random(3, 4)
    local v67 = p65 or 0
    local v68 = {}
    for _ = 1, v66 do
        local v69 = CFrame.fromAxisAngle
        local v70 = math.random(-28, 28)
        p60 = v69(p61, (math.rad(v70))):VectorToWorldSpace(p60)
        local v71 = p59 + p60 * (p62 / v66)
        local v72 = workspace:Raycast(v71 + p61 * 1.2, -p61 * 2.4, p58)
        if not v72 or v72.Normal:Dot(p61) <= 0.9 then
            v72 = nil
        end
        if not v72 then
            break
        end
        local v73 = v_u_56
        local v74 = v72.Position
        local v75
        if p63 > 0.12 then
            v75 = v_u_8
        else
            v75 = v_u_9
        end
        v67 = v73(p57, p59, v74, p63, v75, p61, v67)
        p59 = v72.Position
        table.insert(v68, p59)
        local v76 = p63 * 0.65
        p63 = math.max(v76, 0.04)
        if p64 >= 1 or math.random() >= 0.35 then
            continue
        end
        local v77 = CFrame.fromAxisAngle
        local v78 = math.random(30, 60) * (math.random() < 0.5 and -1 or 1)
        v_u_79(p57, p58, p59, v77(p61, (math.rad(v78))):VectorToWorldSpace(p60), p61, p62 * 0.5, p63, p64 + 1, v67 + math.random() * 0.6)
    end
    return v68, v67
end
local function v_u_95(p80, p81, p82, p83, p84) -- name: Plate
    local v85 = p81.Instance
    if v85:IsA("BasePart") and not v85:IsA("Terrain") then
        local v86 = p84:Cross(p83).Unit
        local v87 = Instance.new("Part")
        v87.Anchored = true
        v87.CanCollide = false
        v87.CanQuery = false
        v87.CanTouch = false
        v87.Material = v85.Material
        v87.MaterialVariant = v85.MaterialVariant
        v87.Color = v85.Color:Lerp(Color3.new(), 0.3)
        local v88 = 0.6 + math.random() * 1
        local v89 = 0.6 + math.random() * 1
        v87.Size = Vector3.new(v88, 0.3, v89)
        local v90 = 4 + math.random() * 9
        local v91 = math.rad(v90) * (math.random() < 0.5 and -1 or 1)
        local v92 = CFrame.fromMatrix(p82 + p84 * (0.02 + math.random() * 0.12 - 0.15), v86, p84) * CFrame.fromAxisAngle(Vector3.new(0, 0, 1), v91)
        local v93 = CFrame.Angles
        local v94 = math.random(-20, 20)
        v87.CFrame = v92 * v93(0, math.rad(v94), 0)
        v87.Parent = p80
    end
end
local function v_u_114(p96, p97, p98, p99, p100, p101) -- name: Chunks
    for _ = 1, p100 do
        local v102 = math.random() * 3.141592653589793 * 2
        local v103 = math.cos(v102)
        local v104 = math.sin(v102)
        local v105 = p98 + Vector3.new(v103, 0, v104) * math.random() * p101
        local v106 = workspace:Raycast(v105 + Vector3.new(0, 2, 0), Vector3.new(0, -6, 0), p97)
        if not v106 or v106.Normal.Y <= 0.8 then
            continue
        end
        local v107 = 0.15 + math.random() * 0.4
        local v108 = Instance.new("Part")
        v108.Anchored = true
        v108.CanCollide = false
        v108.CanQuery = false
        v108.CanTouch = false
        v108.Material = Enum.Material.Concrete
        v108.Color = p99:Lerp(Color3.new(), math.random() * 0.3)
        local v109 = v107 * (0.5 + math.random() * 0.5)
        local v110 = v107 * (0.7 + math.random() * 0.6)
        v108.Size = Vector3.new(v107, v109, v110)
        local v111 = CFrame.new
        local v112 = v106.Position
        local v113 = v108.Size.Y * 0.35
        v108.CFrame = v111(v112 + Vector3.new(0, v113, 0)) * CFrame.Angles(math.random() * 0.6, math.random() * 3.141592653589793 * 2, math.random() * 0.6)
        v108.Parent = p96
    end
end
local function v_u_145(p115, p116, p117, p118, p119, p120, p121, p122) -- name: Web
    -- upvalues: (copy) v_u_79, (copy) v_u_56, (copy) v_u_9, (copy) v_u_8
    local v123 = p122 or 0
    local v124 = p118:Cross(Vector3.new(0, 1, 0))
    if v124.Magnitude < 0.1 then
        v124 = p118:Cross(Vector3.new(1, 0, 0))
    end
    local v125 = v124.Unit
    local v126 = p118:Cross(v125).Unit
    local v127 = math.random(7, 10)
    local v128 = {}
    local v129 = {}
    for v130 = 1, v127 do
        local v131 = v130 / v127 * 3.141592653589793 * 2 + (math.random() - 0.5) * 0.5
        local v132 = v_u_79(p115, p116, p117, v125 * math.cos(v131) + v126 * math.sin(v131), p118, p119 * (0.6 + math.random() * 0.4), p121 * (0.7 + math.random() * 0.6), p120, v123 + math.random() * 0.1)
        local v133 = v132[1]
        local v134 = v132[2]
        v129[v130] = v133
        v128[v130] = v134
    end
    for v135 = 1, v127 do
        local v136 = v135 % v127 + 1
        for _, v137 in {
            { v129, 0.75, 0.3 },
            { v128, 0.5, 0.6 }
        } do
            local v138 = v137[1][v135]
            local v139 = v137[1][v136]
            if not v138 or (not v139 or math.random() >= v137[2]) then
                continue
            end
            local v140 = (v138 + v139) / 2 + ((v138 + v139) / 2 - p117).Unit * 0.25
            local v141 = workspace:Raycast(v140 + p118 * 1.2, -p118 * 2.4, p116)
            if not v141 or v141.Normal:Dot(p118) <= 0.9 then
                v141 = nil
            end
            if not v141 then
                continue
            end
            local v142 = v_u_56(p115, v138, v141.Position, 0.06 + math.random() * 0.04, v_u_9, p118, v123 + p119 * v137[3] / 14)
            v_u_56(p115, v141.Position, v139, 0.06 + math.random() * 0.04, v_u_9, p118, v142)
        end
    end
    for _ = 1, math.random(2, 3) do
        local v143 = math.random() * 3.141592653589793 * 2
        local v144 = v125 * math.cos(v143) + v126 * math.sin(v143)
        v_u_56(p115, p117 - v144 * (0.2 + math.random() * 0.3), p117 + v144 * (0.2 + math.random() * 0.3), p121 * 1.4, v_u_8, p118, v123, 60)
    end
end
local function v_u_186(p146, p147, p148, p149, p150, p151) -- name: Runner
    -- upvalues: (copy) v_u_34, (copy) v_u_56, (copy) v_u_8, (copy) v_u_79, (copy) v_u_17, (copy) v_u_145
    local v152 = p149.X
    local v153 = p149.Z
    local v154 = Vector3.new(v152, 0, v153)
    if v154.Magnitude < 0.01 then
        return
    end
    local v155 = v154.Unit
    local v156 = workspace:Raycast(p148 + p150 * 3, v155 * 16, p147)
    if not v_u_34(v156) then
        return
    end
    local v157 = v156.Position.X
    local v158 = p148.Y
    local v159 = v156.Position.Z
    local v160 = Vector3.new(v157, v158, v159) - v155 * 0.1
    local v161 = p150:Cross(v155).Unit
    local v162 = (v160 - p148).Magnitude / 1.6
    local v163 = math.floor(v162)
    local v164 = math.max(v163, 1)
    local v165 = p148
    for v166 = 1, v164 do
        local v167 = p148:Lerp(v160, v166 / v164) + (v166 >= v164 and Vector3.new(0, 0, 0) or v161 * (math.random() - 0.5) * 0.8)
        local v168 = v167.X
        local v169 = v165.Y
        local v170 = v167.Z
        local v171 = Vector3.new(v168, v169, v170)
        local v172 = workspace:Raycast(v171 + p150 * 1.2, -p150 * 2.4, p147)
        if not v172 or v172.Normal:Dot(p150) <= 0.9 then
            v172 = nil
        end
        if not v172 then
            break
        end
        p151 = v_u_56(p146, v165, v172.Position, 0.08 + math.random() * 0.08, v_u_8, p150, p151)
        v165 = v172.Position
    end
    local v173 = v156.Position.X - v165.X
    local v174 = v156.Position.Z - v165.Z
    if Vector3.new(v173, 0, v174).Magnitude > 2 then
        return
    else
        local v175 = v156.Position.X
        local v176 = v165.Y + 0.15
        local v177 = v156.Position.Z
        local v178 = Vector3.new(v175, v176, v177)
        local v179 = v156.Normal
        local v180 = workspace:Raycast(v178 + v179 * 1.2, -v179 * 2.4, p147)
        if not v180 or v180.Normal:Dot(v179) <= 0.9 then
            v180 = nil
        end
        if v180 then
            local v181, v182 = v_u_79(p146, p147, v180.Position, Vector3.new(0, 1, 0), v156.Normal, 3 + math.random() * 4, 0.12, 0, p151)
            local v183 = task.delay
            local v184 = v_u_17
            local v185
            if math.random() < 0.5 then
                v185 = obj.Brick
            else
                v185 = obj.DebrisSmall
            end
            v183(p151, v184, v185, v180.Position, 0.5 + math.random())
            if v181[#v181] and math.random() < 0.5 then
                v_u_145(p146, p147, v181[#v181], v156.Normal, 1.5 + math.random(), 1, 0.06, v182)
            end
        end
    end
end
local function v_u_199(p187) -- name: Samples
    local v188 = 0
    local v189 = {}
    for v190 = 1, #p187 - 1 do
        local v191 = p187[v190]
        local v192 = p187[v190 + 1]
        local v193 = (v192 - v191).Magnitude
        local v194 = v193 / 2.5
        local v195 = math.floor(v194)
        local v196 = math.max(v195, 1)
        for v197 = 0, v196 - 1 do
            local v198 = {
                ["Spot"] = v191:Lerp(v192, v197 / v196),
                ["Way"] = v193 <= 0.01 and Vector3.new(0, 0, 1) or (v192 - v191).Unit,
                ["Arc"] = v188 + v193 * v197 / v196
            }
            table.insert(v189, v198)
        end
        v188 = v188 + v193
    end
    return v189
end
local function v_u_223(p200, p201, p202, p203, p204, p205) -- name: Wall
    -- upvalues: (copy) v_u_34, (copy) v_u_145, (copy) v_u_114, (copy) v_u_17
    local v206 = p202.Way.X
    local v207 = p202.Way.Z
    local v208 = Vector3.new(v206, 0, v207)
    if v208.Magnitude < 0.01 then
        return false
    end
    local v209 = (Vector3.new(0, 1, 0)):Cross(v208.Unit) * p205
    local v210 = p202.Spot.X
    local v211 = p203.Y + 2.5 + math.random() * 4.5
    local v212 = p202.Spot.Z
    local v213 = Vector3.new(v210, v211, v212)
    local v214 = workspace:Raycast(v213, v209 * 18, p201)
    if not v_u_34(v214) then
        return false
    end
    local v215 = math.random() * 0.2
    v_u_145(p200, p201, v214.Position, v214.Normal, 3 + math.random() * 2.5, 1, 0.07, v215)
    local v216 = v_u_114
    local v217 = v214.Position.X
    local v218 = p203.Y + 1
    local v219 = v214.Position.Z
    v216(p200, p201, Vector3.new(v217, v218, v219) + v214.Normal * 0.8, v214.Instance.Color, math.random(2, 5), 1.2)
    if p204 then
        local v220 = task.delay
        local v221 = v_u_17
        local v222
        if math.random() < 0.4 then
            v222 = obj.Break
        else
            v222 = obj.DebrisSmall
        end
        v220(v215, v221, v222, v214.Position, 0.5 + math.random())
    end
    return true
end
local function v_u_275(p_u_224, p225, p226) -- name: Shatter
    -- upvalues: (ref) v_u_11, (copy) v_u_5, (copy) v_u_24, (copy) v_u_199, (copy) v_u_56, (copy) v_u_8, (copy) v_u_95, (copy) v_u_79, (copy) v_u_186, (copy) v_u_145, (copy) v_u_114, (copy) v_u_17, (copy) v_u_223
    local v_u_227 = Instance.new("Folder")
    v_u_227.Name = p_u_224.Name
    if not (v_u_11 and v_u_11.Parent) then
        v_u_11 = Instance.new("Folder")
        v_u_11.Name = "RuptureCracks"
        v_u_11.Parent = workspace
    end
    v_u_227.Parent = v_u_11
    v_u_5:AddItem(v_u_227, 90)
    local v_u_228 = v_u_24(p_u_224)
    local v_u_229 = {}
    local v_u_230 = 0
    local v_u_231 = nil
    local v_u_232 = 0
    for _, v233 in { -1, 1 } do
        local v234 = {
            ["Offset"] = v233 * (2.5 + math.random() * 2)
        }
        table.insert(v_u_229, v234)
    end
    for v_u_235, v_u_236 in v_u_199(p225) do
        local v237 = v_u_230 + (math.random() - 0.5) * 0.9
        v_u_230 = math.clamp(v237, -1.2, 1.2)
        for _, v238 in v_u_229 do
            local v239 = v238.Offset + (math.random() - 0.5) * 0.9 * 1.5
            v238.Offset = math.clamp(v239, -5.5, 5.5)
        end
        local v_u_240 = { v_u_229[1].Offset, v_u_229[2].Offset }
        task.delay(v_u_236.Arc / p226, function()
            -- upvalues: (copy) v_u_227, (copy) v_u_236, (copy) v_u_228, (ref) v_u_231, (ref) v_u_230, (ref) v_u_56, (ref) v_u_8, (copy) v_u_229, (copy) v_u_240, (ref) v_u_95, (ref) v_u_79, (ref) v_u_186, (copy) v_u_235, (ref) v_u_145, (ref) v_u_114, (ref) v_u_17, (ref) v_u_5, (ref) v_u_223, (ref) v_u_232
            if v_u_227.Parent then
                local v241 = workspace:Raycast(v_u_236.Spot, Vector3.new(0, -14, 0), v_u_228)
                if v241 and v241.Normal.Y >= 0.9 then
                    local v242 = v241.Normal
                    local v243 = v242:Cross(v_u_236.Way)
                    local v244 = v243.Magnitude <= 0.01 and Vector3.new(1, 0, 0) or v243.Unit
                    local v245 = v241.Position + v244 * (v_u_230 + (math.random() - 0.5) * 0.7)
                    if v_u_231 then
                        local v246 = v_u_231.Y - v245.Y
                        if math.abs(v246) < 0.6 and (v_u_231 - v245).Magnitude < 5 then
                            local v247 = (v_u_231 + v245) / 2 + v244 * (math.random() - 0.5) * 0.6
                            local v248 = v_u_56(v_u_227, v_u_231, v247, 0.22 + math.random() * 0.3, v_u_8, v242, 0, 60, true)
                            v_u_56(v_u_227, v247, v245, 0.22 + math.random() * 0.3, v_u_8, v242, v248, 60, true)
                        end
                    end
                    v_u_231 = v245
                    for v249, v250 in v_u_229 do
                        local v251 = v241.Position + v244 * v_u_240[v249]
                        local v252 = v_u_228
                        local v253 = workspace:Raycast(v251 + v242 * 1.2, -v242 * 2.4, v252)
                        if not v253 or v253.Normal:Dot(v242) <= 0.9 then
                            v253 = nil
                        end
                        if v253 and (v250.Last and math.random() < 0.85) then
                            local v254 = v250.Last.Y - v253.Position.Y
                            if math.abs(v254) < 0.6 and (v250.Last - v253.Position).Magnitude < 6.25 then
                                v_u_56(v_u_227, v250.Last, v253.Position, 0.1 + math.random() * 0.18, v_u_8, v242, math.random() * 0.15, 28)
                            end
                        end
                        if v253 then
                            v253 = v253.Position
                        end
                        v250.Last = v253
                    end
                    if math.random() < 0.35 then
                        v_u_95(v_u_227, v241, v245 + v244 * (0.6 + math.random() * 0.8) * (math.random() < 0.5 and -1 or 1), v_u_236.Way, v242)
                    end
                    if math.random() < 0.3 then
                        local v255 = math.random(25, 75) * (math.random() < 0.5 and -1 or 1)
                        local v256 = math.rad(v255)
                        v_u_79(v_u_227, v_u_228, v245, CFrame.fromAxisAngle(v242, v256):VectorToWorldSpace(v_u_236.Way), v242, 3 + math.random() * 6, 0.07 + math.random() * 0.06, 0, math.random() * 0.6)
                    end
                    if math.random() < 0.25 then
                        v_u_186(v_u_227, v_u_228, v245, v244 * (math.random() < 0.5 and -1 or 1), v242, math.random() * 0.6)
                    end
                    if v_u_235 % 5 == 0 then
                        v_u_145(v_u_227, v_u_228, v245, v242, 5 + math.random() * 4, 0, 0.14, 0)
                        for _, v257 in { -1, 1 } do
                            local v258 = v_u_186
                            local v259 = v_u_227
                            local v260 = v_u_228
                            local v261 = CFrame.fromAxisAngle
                            local v262 = math.random(-25, 25)
                            v258(v259, v260, v245, v261(v242, (math.rad(v262))):VectorToWorldSpace(v244 * v257), v242, 0.1)
                        end
                        for _ = 1, math.random(2, 4) do
                            local v263 = math.random() * 3.141592653589793 * 2
                            local v264 = v_u_95
                            local v265 = v_u_227
                            local v266 = math.cos(v263)
                            local v267 = math.sin(v263)
                            local v268 = v245 + Vector3.new(v266, 0, v267) * (0.8 + math.random() * 1.2)
                            local v269 = math.cos(v263)
                            local v270 = math.sin(v263)
                            v264(v265, v241, v268, Vector3.new(v269, 0, v270), v242)
                        end
                        v_u_114(v_u_227, v_u_228, v245, v241.Instance.Color, math.random(5, 9), 3)
                        v_u_17(obj.Debris, v245, 0.5 + math.random())
                        local v271 = v_u_17
                        local v272
                        if math.random() < 0.5 then
                            v272 = obj.Break
                        else
                            v272 = obj.Brick
                        end
                        v271(v272, v245, 0.5 + math.random())
                        local v273 = Instance.new("Attachment")
                        v273.WorldPosition = v245 + v242 * 0.3
                        v273.Parent = workspace.Terrain
                        local v274 = obj.Dust:Clone()
                        v274.Acceleration = Vector3.new(0, -4, 0)
                        v274.EmissionDirection = Enum.NormalId.Top
                        v274.Parent = v273
                        v274:Emit(25)
                        v_u_5:AddItem(v273, 5)
                    end
                    if v_u_235 % 3 == 2 and v_u_223(v_u_227, v_u_228, v_u_236, v241.Position, v_u_232 < 6, v_u_235 % 6 == 2 and 1 or -1) then
                        v_u_232 = v_u_232 + 1
                    end
                else
                    v_u_231 = nil
                end
            else
                return
            end
        end)
    end
end
local function v_u_288(p276, p277, p278) -- name: Silt
    -- upvalues: (copy) v_u_24, (copy) v_u_17, (copy) v_u_5
    local v279 = v_u_24(p276)
    local v280 = math.random(1, #p277)
    local v281 = p277[v280]
    local v282 = workspace:Raycast(v281, Vector3.new(0, 30, 0), v279)
    local v_u_283 = v282 and v282.Position or nil
    if v_u_283 then
        local v284 = 0
        for v285 = 1, v280 - 1 do
            v284 = v284 + (p277[v285 + 1] - p277[v285]).Magnitude
        end
        task.delay(v284 / p278 + 0.2, function()
            -- upvalues: (copy) v_u_283, (ref) v_u_17, (ref) v_u_5
            local v286 = Instance.new("Attachment")
            v286.WorldPosition = v_u_283 - Vector3.new(0, 0.3, 0)
            v286.Parent = workspace.Terrain
            local v287 = obj.Dust:Clone()
            v287.Parent = v286
            v287:Emit(40)
            v_u_17(obj.Silt, v_u_283, 0.85 + math.random() * 0.3)
            v_u_5:AddItem(v286, 5)
        end)
    end
end
local function v_u_294(p289, p290, p291, p292) -- name: Enter
    -- upvalues: (copy) v_u_7, (copy) v_u_275, (copy) v_u_288
    if p290 and p291[1] then
        local v293 = (p291[1] - workspace.CurrentCamera.CFrame.Position).Magnitude
        if v293 < 160 and p289.camShaker then
            p289.camShaker:ShakeOnce(1 + 6 * (1 - v293 / 160), 14, 0.05, 1.2)
        end
        v_u_7.flicker(p290, 1.2, 1000, Random.new())
        v_u_275(p290, p291, p292)
        v_u_288(p290, p291, p292)
    end
end
local function v_u_300(p295, p296) -- name: Wardrobe
    -- upvalues: (copy) v_u_17, (copy) v_u_1
    local v297 = p296:GetBoundingBox().Position
    v_u_17(obj.Bash, v297, 0.6 + math.random() * 0.5).TimePosition = 0.085
    local v298 = v_u_1.LocalPlayer.Character
    local v299
    if v298 then
        v299 = v298:FindFirstChild("HumanoidRootPart")
    else
        v299 = v298
    end
    if v299 and (v298:GetAttribute("Hiding") and ((v299.Position - v297).Magnitude < 8 and p295.camShaker)) then
        p295.camShaker:ShakeOnce(12, 22, 0, 0.9)
    end
end
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local camShakerbla = nil

task.spawn(function()
	while stillcrack do
		task.wait(0.2)

		if entity and entity.Model then
			local part = entity.Model:FindFirstChildWhichIsA("BasePart")

			if part then
				local path = {
					part.Position,
					part.Position + part.CFrame.LookVector * 40
				}

				v_u_294({
					camShaker = camShaker
				}, entity.Model, path, 14)
			end
		end
	end
end)
end)

entity:SetCallback("OnEnterRoom", function(room: Model, firstTime: boolean)
    if firstTime then
        print("Entity has entered room: "..room.Name.." for the first time")
    else
        print("Entity has entered room: "..room.Name.." again")
    end
end)

entity:SetCallback("OnLookAt", function(lineOfSight: boolean)
	if lineOfSight == true then
		print("Player is looking at entity")
	else
		print("Player view is obstructed by something")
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
    stillcrack = false
    obj3:Destroy() 
end)

entity:SetCallback("OnDespawned", function()
    print("Entity has despawned")

end)

entity:SetCallback("OnDamagePlayer", function(newHealth: number)
	if newHealth <= 0 then
		print("Entity has killed the player")
	else
		print("Entity has damaged the player")
		-- Script Path: game:GetService("Players").Vitquay2800.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Jumpscares.Rupture
-- Took 0.03s to decompile.
-- Executor: Delta (1.0.750.2046)

local v_u_1 = game:GetService("Players")
local v_u_2 = game:GetService("RunService")
local v_u_3 = game:GetService("TweenService")
local v_u_4 = game:GetService("Lighting")
local v_u_5 = game:GetService("SoundService")
local v_u_6 = game:GetService("Debris")
local v_u_7 = Color3.fromRGB(255, 120, 60)
local v_u_8 = Color3.fromRGB(150, 140, 128)
local function v_u_12(p9, p10, p11) -- name: Ease
    -- upvalues: (copy) v_u_3
    return v_u_3:GetValue(math.clamp(p9, 0, 1), p10, p11)
end
local camera = workspace.CurrentCamera

local CameraShaker = require(game.ReplicatedStorage:WaitForChild("CameraShaker"))
local p13 = {
	camShaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
		camera.CFrame = camera.CFrame * cf
	end)
}

local camShaker = p13.camShaker
camShaker:Start()

    -- upvalues: (copy) v_u_1, (copy) v_u_4, (copy) v_u_5, (copy) v_u_6, (copy) v_u_7, (copy) v_u_8, (copy) v_u_2, (copy) v_u_3, (copy) v_u_12
    p13.deathtick = tick() + 3.2
    local v_u_14 = v_u_1.LocalPlayer
    local v_u_15 = workspace.CurrentCamera
    local v_u_16 = v_u_14.Character
    if v_u_16 then
        v_u_16 = v_u_14.Character:FindFirstChild("HumanoidRootPart")
    end
    v_u_15.CameraType = Enum.CameraType.Scriptable
    local v_u_17 = v_u_15.FieldOfView
    local v_u_18 = Instance.new("ColorCorrectionEffect")
    v_u_18.Name = "RuptureGrade"
    v_u_18.Parent = v_u_4
    local v_u_19 = Instance.new("BlurEffect")
    v_u_19.Name = "RuptureBlur"
    v_u_19.Size = 0
    v_u_19.Parent = v_u_4
    local v_u_20 = Instance.new("EqualizerSoundEffect")
    v_u_20.Name = "RuptureMuffle"
    v_u_20.LowGain = 0
    v_u_20.MidGain = 0
    v_u_20.HighGain = 0
    v_u_20.Parent = v_u_5.Main
    v_u_6:AddItem(v_u_20, 14)
    local v_u_21 = Instance.new("ScreenGui")
    v_u_21.Name = "RuptureJs"
    v_u_21.IgnoreGuiInset = true
    v_u_21.ResetOnSpawn = false
    v_u_21.DisplayOrder = 50
    v_u_21.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    v_u_21.Parent = v_u_14:WaitForChild("PlayerGui")
    v_u_6:AddItem(v_u_21, 14.5)
    local v_u_22 = v_u_15.ViewportSize
    local v_u_23 = Instance.new("Frame")
    v_u_23.BorderSizePixel = 0
    v_u_23.BackgroundColor3 = Color3.new()
    v_u_23.BackgroundTransparency = 1
    v_u_23.Size = UDim2.fromScale(1, 1)
    v_u_23.ZIndex = 1
    v_u_23.Parent = v_u_21
    local v_u_24 = Instance.new("Frame")
    v_u_24.BorderSizePixel = 0
    v_u_24.BackgroundColor3 = Color3.new(1, 0.9, 0.8)
    v_u_24.Size = UDim2.fromScale(1, 1)
    v_u_24.ZIndex = 6
    v_u_24.Parent = v_u_21
    local v_u_25 = {}
    for v26, v27 in { Color3.new(1, 0.3, 0.15), Color3.new(1, 0.65, 0.2), Color3.new(1, 1, 1) } do
        local v28 = Instance.new("ImageLabel")
        v28.BackgroundTransparency = 1
        v28.Image = "rbxassetid://108780454191908"
        v28.ImageColor3 = v27
        v28.ImageTransparency = 1
        v28.AnchorPoint = Vector2.new(0.5, 0.5)
        v28.ZIndex = 2 + v26
        v28.Parent = v_u_21
        v_u_25[v26] = v28
    end
    local v_u_29 = {}
    for _ = 1, 140 do
        local v30 = 2 + math.random() * 5
        local v31 = Instance.new("Frame")
        v31.BorderSizePixel = 0
        local v32
        if math.random() < 0.2 then
            v32 = v_u_7
        else
            v32 = v_u_8:Lerp(Color3.new(), math.random() * 0.4)
        end
        v31.BackgroundColor3 = v32
        v31.BackgroundTransparency = 1
        v31.AnchorPoint = Vector2.new(0.5, 0.5)
        v31.Size = UDim2.fromOffset(v30, v30)
        v31.ZIndex = 2
        v31.Parent = v_u_21
        local v33 = {
            ["Frame"] = v31,
            ["Home"] = Vector2.new(math.random() * v_u_22.X, math.random() * v_u_22.Y),
            ["Delay"] = math.random() * 0.9,
            ["Drift"] = (math.random() - 0.5) * 120,
            ["Pop"] = -math.random() * 80,
            ["Spin"] = (math.random() - 0.5) * 300
        }
        table.insert(v_u_29, v33)
    end
    local v34 = Instance.new("Sound")
    v34.SoundId = "rbxassetid://15912193109"
    v34.Volume = 3
    v34.PlaybackSpeed = 1
    v34.SoundGroup = v_u_5.Main
    v34.Parent = v_u_5
    v34:Play()
    v_u_6:AddItem(v34, 6)
    if p13.camShaker then
        p13.camShaker:ShakeOnce(14, 22, 0, 1.4)
    end
    local v_u_35 = os.clock()
    local v_u_36 = false
    local v_u_37 = v_u_15.CFrame
    local v_u_38 = nil
    v_u_38 = v_u_2.RenderStepped:Connect(function()
        -- upvalues: (copy) v_u_35, (ref) v_u_38, (copy) v_u_21, (copy) v_u_23, (copy) v_u_18, (copy) v_u_19, (copy) v_u_15, (copy) v_u_17, (copy) v_u_20, (copy) v_u_14, (copy) v_u_16, (ref) v_u_37, (ref) v_u_3, (copy) v_u_24, (ref) v_u_7, (ref) v_u_8, (ref) v_u_12, (ref) v_u_36, (ref) v_u_5, (ref) v_u_6, (copy) v_u_22, (copy) v_u_25, (copy) v_u_29
        local v39 = os.clock() - v_u_35
        if v39 >= 3 then
            v_u_38:Disconnect()
            for _, v40 in v_u_21:GetChildren() do
                if v40 == v_u_23 then
                    continue
                end
                v40:Destroy()
            end
            v_u_23.BackgroundTransparency = 0
            v_u_18:Destroy()
            v_u_19:Destroy()
            v_u_15.FieldOfView = v_u_17
            v_u_20.LowGain = -80
            v_u_20.MidGain = -80
            v_u_20.HighGain = -80
            task.spawn(function()
                -- upvalues: (ref) v_u_14, (ref) v_u_21, (ref) v_u_20
                local v41 = v_u_14.PlayerGui:FindFirstChild("MainUI")
                if v41 then
                    v41 = v41:FindFirstChild("Death")
                end
                local v42 = os.clock()
                game.Players.LocalPlayer.Character.Humanoid:TakeDamage(100)
                while v41 and (v41.Parent and (not v41.Visible and os.clock() - v42 < 10)) do
                    task.wait()
                end
                task.wait(0.5)
                v_u_21:Destroy()
                v_u_20:Destroy()
                
            end)
        else
            if v39 < 1.2 then
                if v_u_16 and v_u_16.Parent then
                    v_u_37 = v_u_16.CFrame * CFrame.new(0, 1.5, 0)
                end
                v_u_15.CFrame = v_u_37
                local v43 = v_u_15
                local v44 = v_u_17
                local v45 = v39 / 0.3
                local v46 = Enum.EasingStyle.Quad
                local v47 = Enum.EasingDirection.Out
                local v48 = v44 + 25 * v_u_3:GetValue(math.clamp(v45, 0, 1), v46, v47)
                local v49 = (v39 - 0.3) / 0.9
                local v50 = Enum.EasingStyle.Sine
                local v51 = Enum.EasingDirection.InOut
                v43.FieldOfView = v48 - 10 * v_u_3:GetValue(math.clamp(v49, 0, 1), v50, v51)
            else
                local v52 = (v39 - 1.2) / 1.8
                local v53 = Enum.EasingStyle.Quad
                local v54 = Enum.EasingDirection.In
                local v55 = v_u_3:GetValue(math.clamp(v52, 0, 1), v53, v54)
                v_u_15.CFrame = v_u_37 * CFrame.new(0, -3 * v55, 0) * CFrame.Angles(-0.5 * v55, 0, 0.15 * v55)
            end
            local v56 = v_u_24
            local v57 = v39 / 0.25
            v56.BackgroundTransparency = math.min(v57, 1)
            local v58 = v_u_7
            local v59 = Color3.new(1, 1, 1)
            local v60 = v39 / 1.2
            local v61 = v58:Lerp(v59, math.min(v60, 1) * 0.5)
            local v62 = v_u_18
            if v39 >= 1.2 then
                v61 = v61:Lerp(v_u_8, v_u_12((v39 - 1.2) / 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
            end
            v62.TintColor = v61
            local v63 = v_u_18
            local v64
            if v39 < 1.2 then
                v64 = 0.3 - 0.6 * v39 / 1.2
            else
                local v65 = (v39 - 1.2) / 0.6
                v64 = -0.3 - math.min(v65, 1) * 0.7
            end
            v63.Saturation = v64
            local v66 = v_u_18
            local v67 = v39 / 3
            v66.Contrast = 0.5 - math.min(v67, 1) * 0.3
            local v68 = v_u_18
            local v69 = v39 / 0.6
            local v70 = (1 - math.min(v69, 1)) * 0.35
            local v71 = (v39 - 1.2) / 1.8
            v68.Brightness = v70 - math.max(v71, 0) * 0.2
            local v72 = v_u_19
            local v73 = (v39 - 1.2) / 1.8
            v72.Size = math.max(v73, 0) * 14 + 4
            if v39 >= 0.15 and not v_u_36 then
                v_u_36 = true
                local v74 = Instance.new("Sound")
                v74.SoundId = "rbxassetid://136342508171922"
                v74.Volume = 1
                v74.PlaybackSpeed = 0.85
                v74.SoundGroup = v_u_5.Main
                v74.Parent = v_u_5
                v74:Play()
                v_u_6:AddItem(v74, 6)
            end
            if v39 >= 0.15 then
                local v75 = v39 - 0.15
                local v76 = v_u_22.Y
                local v77 = v75 / 0.14
                local v78 = Enum.EasingStyle.Back
                local v79 = Enum.EasingDirection.Out
                local v80 = v76 * (0.25 + 1.2 * v_u_3:GetValue(math.clamp(v77, 0, 1), v78, v79))
                local v81 = (v39 - 10) / 0.25
                local v82 = math.clamp(v81, 0, 1)
                for v83, v84 in v_u_25 do
                    local v85 = v83 == 1 and 9 or (v83 == 2 and -9 or 0)
                    v84.Size = UDim2.fromOffset(v80, v80)
                    v84.Position = UDim2.new(0.5, v85 + (math.random() - 0.5) * 14, 0.5, (math.random() - 0.5) * 14)
                    v84.Rotation = (math.random() - 0.5) * 6
                    local v86
                    if v83 == 3 then
                        v86 = v82
                    else
                        v86 = v82 * 0.45 + 0.55
                    end
                    v84.ImageTransparency = v86
                end
            end
            if v39 >= 1.2 then
                local v87 = (v39 - 1.2) / 0.8
                local v88 = Enum.EasingStyle.Quad
                local v89 = Enum.EasingDirection.Out
                local v90 = v_u_3:GetValue(math.clamp(v87, 0, 1), v88, v89)
                local v91 = (v39 - 1.2 - 0.5) / 1.3
                local v92 = Enum.EasingStyle.Quad
                local v93 = Enum.EasingDirection.In
                local v94 = v_u_3:GetValue(math.clamp(v91, 0, 1), v92, v93)
                v_u_20.HighGain = -60 * v90 - 20 * v94
                v_u_20.MidGain = -30 * v90 - 50 * v94
                v_u_20.LowGain = -80 * v94
                local v95 = v_u_23
                local v96 = (v39 - 1.2) / 1.5
                local v97 = Enum.EasingStyle.Quad
                local v98 = Enum.EasingDirection.In
                v95.BackgroundTransparency = 1 - v_u_3:GetValue(math.clamp(v96, 0, 1), v97, v98)
                for _, v99 in v_u_29 do
                    local v100 = v39 - 1.2 - v99.Delay
                    if v100 <= 0 then
                        continue
                    end
                    local v101 = v99.Home + Vector2.new(v99.Drift * v100, v99.Pop * v100 + 900 * v100 * v100 / 2)
                    v99.Frame.Position = UDim2.fromOffset(v101.X, v101.Y)
                    v99.Frame.Rotation = v99.Spin * v100
                    local v102 = v99.Frame
                    local v103 = v100 / 1.2
                    v102.BackgroundTransparency = math.clamp(v103, 0, 1) * 0.8
                end
            end
        end
    end)

	end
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
