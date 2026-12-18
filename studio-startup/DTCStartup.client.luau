-- DTC startup. Runs once per place join, independent of character respawns.
local player = game:GetService("Players").LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local step = game:GetService("RunService").RenderStepped
local tp = game:GetService("TeleportService")
local lobby = game.PlaceId == 85006610134536
local gui = Instance.new("ScreenGui")
gui.Name = "DTCStartup"
gui.IgnoreGuiInset = true
gui.ScreenInsets = Enum.ScreenInsets.None
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function item(kind,parent,x,y,w,h)
    local o = Instance.new(kind)
    o.BackgroundTransparency = 1
    o.BorderSizePixel = 0
    o.Position = UDim2.fromScale(x/1280,y/720)
    o.Size = UDim2.fromScale(w/1280,h/720)
    o.Parent = parent
    return o
end
local cover = item("TextButton",gui,0,0,1280,720)
cover.Text = ""
cover.BackgroundColor3 = Color3.new(0,0,0)
cover.AutoButtonColor = false
cover.BackgroundTransparency = 0
cover.Modal = true
cover.Selectable = false
local stage = item("Frame",cover,640,360,1280,720)
stage.ZIndex = 2
stage.AnchorPoint = Vector2.new(.5,.5)
local constraint = Instance.new("UIAspectRatioConstraint")
constraint.AspectRatio = 16/9
constraint.Parent = stage
local function label(str,x,y,w,h)
    local o = item("TextLabel",stage,x,y,w,h)
    o.TextScaled = true
    o.Font = Enum.Font.GothamBold
    o.TextColor3 = Color3.fromRGB(255,213,134)
    o.Text = str
    return o
end
local assets = {Panorama="rbxassetid://137364254593750",EarthHD="rbxassetid://135097344945749",MinerHD="rbxassetid://86895524024807",Ink4="rbxassetid://129506973180202",Ink0="rbxassetid://107884225442999",Alloy0="rbxassetid://74689593034707",Alloy1="rbxassetid://117570968796424"}
local studio = game:GetService("RunService"):IsStudio()
local function preloadImages()
    local complete = false
    task.spawn(function()
        local probes = {}
        for name,id in assets do
            if studio or lobby or name=="Panorama" or name=="EarthHD" or name=="MinerHD" then
                local probe = Instance.new("ImageLabel")
                probe.Image = id
                table.insert(probes,probe)
            end
        end
        pcall(function() game.ContentProvider:PreloadAsync(probes) end)
        for _,probe in probes do probe:Destroy() end
        complete = true
    end)
    local deadline = os.clock()+5
    while not complete and os.clock()<deadline do step:Wait() end
end
local function image(name)
    return Content.fromUri(assets[name])
end
local function paint(content,x,y,w,h)
    local o = item("ImageLabel",stage,x,y,w,h)
    o.ImageContent = content
    return o
end
local function clamp(x) return math.clamp(x,0,1) end
local function intro()
    local untilTime = os.clock()+3
    while not studio and player:GetAttribute("DTCFromMine")==nil and os.clock()<untilTime do step:Wait() end
    local seen = false
    pcall(function() seen = tp:GetTeleportSetting("DTCWingSeen") end)
    if not studio and (player:GetAttribute("DTCFromMine") or seen) then return end
    local shield=item("Frame",gui,0,0,1280,720)
    shield.Name="StartBlack"
    shield.ZIndex=99
    shield.BackgroundColor3=Color3.new(0,0,0)
    shield.BackgroundTransparency=0
    local wings,letters = {},{}
    local cache={}
    local function panel(asset,x,y,w,h)
        local o = Instance.new("ImageLabel")
        o.ImageTransparency = 1
        o.BackgroundTransparency = 1
        o.Size = UDim2.fromScale(w/1280,h/720)
        o.Position = UDim2.fromScale(x/1280,y/720)
        cache[asset]=cache[asset] or image(asset)
        o.ImageContent = cache[asset]
        o.Parent = stage
        o.Name = asset
        return o
    end
    -- One continuous exposure mask spans both full-resolution wing halves.
    for i=0,1 do
        local wing=panel("Alloy"..i,240+i*400,212,400,256)
        wing.ImageTransparency=0
        wings[i+1]=wing
    end
    local veil=item("Frame",stage,240,212,800,256)
    veil.Name="WingSweep"
    veil.BackgroundColor3=Color3.new(0,0,0)
    veil.BackgroundTransparency=0
    veil.ZIndex=3
    local sweep=Instance.new("UIGradient")
    local keys={}
    for _,p in {{0,.64},{.32,.64},{.37,.655},{.405,.69},{.434,.76},{.455,.85},
        {.475,.955},{.49,.995},{.50,1},{.511,.98},{.525,.90},{.542,.73},
        {.562,.48},{.582,.24},{.601,.095},{.62,.025},{.64,0},{1,0}} do
        table.insert(keys,NumberSequenceKeypoint.new(p[1],p[2]))
    end
    sweep.Transparency=NumberSequence.new(keys)
    sweep.Offset=Vector2.new(-.72,0)
    sweep.Parent=veil
    -- Never swap textures or atlas frames while the caption is visible.
    local glyphs={{176,64,-12},{282,56,13},{378,76,-17},{545,86,14},{672,76,-9}}
    local function key(x,r,g,b)
        return ColorSequenceKeypoint.new(x,Color3.fromRGB(r,g,b))
    end
    local stain = ColorSequence.new({
        key(0,184,4,16),key(.22,216,9,20),key(.37,187,3,12),
        key(.46,228,8,18),key(.488,166,2,11),key(.499,255,46,33),
        key(.515,255,205,190),key(.532,255,255,255),key(1,255,255,255)})
    local function caption(id,x,width)
        local o=panel(id,298.667+x*4/9,473.333,width*4/9,44.444)
        o.ImageRectSize=Vector2.new(width,100)
        o.ImageRectOffset=Vector2.new(x%768,0)
        return o
    end
    for i,glyph in glyphs do
        local o=caption("Ink0",glyph[1],glyph[2])
        local ink=Instance.new("UIGradient")
        ink.Color=stain
        ink.Rotation=90+glyph[3]
        ink.Offset=Vector2.new(0,-1)
        ink.Parent=o
        letters[i]=o
    end
    letters[6]=caption("Ink4",768,768)
    gui:SetAttribute("Phase","Intro")
    local sound = Instance.new("Sound")
    sound.Name = "WingCue"
    sound.Volume = .84
    sound.SoundId = script:GetAttribute("IntroAudioId") or "rbxasset://sounds/DTCBoot/DTCWing.ogg"
    sound.Parent = gui
    if game:GetService("RunService"):IsStudio() or script:GetAttribute("IntroAudioId") then
        sound:Play()
    end
    local started = os.clock()
    local t = 0
    while t < 6.5 do
        local fade=clamp((t-5.9)/.6)
        local hold=clamp((t-2.10)/.66)
        local x=(t-1.28)*.5235
        sweep.Offset=Vector2.new(x,0)
        veil.BackgroundTransparency=hold*hold*(3-2*hold)
        for _,wing in wings do wing.ImageTransparency=fade end
        local y=473.333+34.667*(1-clamp((t-2.32)/1.14))^3
        local rise=clamp((t-2.32)/1.06)
        for i,o in letters do
            if i<6 then
                local glyph=glyphs[i]
                local x=(glyph[1]+glyph[2]*.5)/1.5
                local front=((t-3.66)*103-(x-120)*.112+15)*1.5/100-.5
                local u=clamp((front+.68)/1.36)
                local ripple=math.sin(u*math.pi)*(0.03*math.sin(12*u+i)+.02*math.sin(6*u+i))
                local ink=o.UIGradient
                ink.Rotation=90+glyph[3]+math.sin(u*math.pi)*11*math.sin(u*7+i)
                ink.Offset=Vector2.new(0,math.clamp(front+ripple,-.9,.8))
                if u==0 then ink.Enabled=false else ink.Enabled=true end
            end
            o.Position=UDim2.fromScale(o.Position.X.Scale,y/720)
            o.ImageTransparency=math.max(fade,1-rise*rise*(3-2*rise))
        end
        shield.BackgroundTransparency=clamp((t-.22)/.1)
        step:Wait()
        t = os.clock()-started
    end
    shield:Destroy()
    sound:Destroy()
    veil:Destroy()
    for _,wing in wings do wing:Destroy() end
    for _,o in letters do o:Destroy() end
    pcall(function() tp:SetTeleportSetting("DTCWingSeen",true) end)
end
local starter = game:GetService("StarterGui")
local backpack = Enum.CoreGuiType.Backpack
local wasEnabled
local guard
local function hideBag()
    if lobby then return end
    pcall(function()
        local enabled = starter:GetCoreGuiEnabled(backpack)
        if wasEnabled == nil then wasEnabled = enabled end
        if enabled then starter:SetCoreGuiEnabled(backpack,false) end
    end)
end
local function fade(mask,from,to,duration,audio)
    local time = 0
    repeat
        time += step:Wait()
        local a = (1-math.cos(math.pi*math.min(time/duration,1)))/2
        mask.BackgroundTransparency = from+(to-from)*a
        if audio then audio(1-a) end
    until time>=duration
end
local function start()
    if not lobby then
        hideBag()
        guard = step:Connect(hideBag)
    end
    gui.Parent = pg
    game:GetService("ReplicatedFirst"):RemoveDefaultLoadingScreen()
    preloadImages()
    local bg = image("Panorama")
    local titleHD = image("EarthHD")
    local sprites = image("MinerHD")
    if lobby or studio then intro() end
    local walls = item("ImageLabel",cover,0,0,1280,720)
    walls.ImageContent = bg
    walls.ScaleType = Enum.ScaleType.Stretch
    walls.ZIndex = 1
    local track = item("Frame",stage,228,535,824,23)
    track.BackgroundTransparency = 0
    track.BackgroundColor3 = Color3.fromRGB(16,12,18)
    Instance.new("UICorner",track).CornerRadius = UDim.new(.5,0)
    local outline = Instance.new("UIStroke",track)
    outline.Thickness = 2
    outline.Color = Color3.fromRGB(140,103,68)
    if titleHD then paint(titleHD,295.33,56.67,689.34,345.13) else label("DIG TO THE CORE!",110,150,1060,165) end
    local miner
    if sprites then
        miner = paint(sprites,0,414,216,128)
        miner.ImageRectSize = Vector2.new(288,170)
    end
    local bar = item("Frame",stage,233,540,0,13)
    bar.BackgroundTransparency = 0
    bar.BackgroundColor3 = Color3.new(1,1,1)
    Instance.new("UICorner",bar).CornerRadius = UDim.new(.5,0)
    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new(Color3.fromRGB(255,226,79),Color3.fromRGB(255,75,0))
    gradient.Parent = bar
    local status = label("L O A D I N G",235,573,170,23)
    status.TextXAlignment = Enum.TextXAlignment.Left
    local percent = label("",910,570,135,28)
    percent.TextXAlignment = Enum.TextXAlignment.Right
    gui:SetAttribute("Phase","Loading")
    local drill = Instance.new("Sound")
    drill.Name = "DrillLoop"
    drill.Volume = 0
    drill.Looped = true
    drill.SoundId = script:GetAttribute("DrillAudioId") or "rbxasset://sounds/DTCBoot/DTCDrill.ogg"
    drill.PlaybackSpeed = .8
    local filter = Instance.new("EqualizerSoundEffect")
    filter.HighGain = -22
    filter.MidGain = -8
    filter.Parent = drill
    drill.Parent = gui
    local music = Instance.new("Sound")
    music.Name = "LoadingMusic"
    music.Volume = 0
    music.Looped = true
    music.PlaybackSpeed = .94
    music.SoundId = script:GetAttribute("LoadingMusicId") or (game:GetService("RunService"):IsStudio()
        and "rbxasset://sounds/DTCFlow/19_Soft_Ascent_Clear.ogg" or "rbxassetid://126287597408414")
    music.Parent = gui
    music:Play()
    local function mixLoading(level)
        music.Volume = .155 * level
        drill.Volume = .035 * level
    end
    if game:GetService("RunService"):IsStudio() or script:GetAttribute("DrillAudioId") then drill:Play() end
    local elapsed,p = 0,0
    while p<1 do
        local dt = step:Wait()
        elapsed += dt
        local ready = game:IsLoaded() and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        mixLoading(.5-.5*math.cos(math.pi*math.min(1,elapsed/1.5)))
        if elapsed>25 and not ready then break end
        local target = ready and 1 or .94
        p = math.min(target,p+dt/7.3)
        bar.Size = UDim2.fromScale(814*p/1280,13/720)
        percent.Text = math.floor(p*100).."%"
        if miner then
            local f = p>=1 and 16 or math.floor(elapsed*35.65)%16
            miner.Position = UDim2.fromScale((129+810*p)/1280,414/720)
            miner.ImageRectOffset = Vector2.new(f%3*288,math.floor(f/3)*170)
        end
    end
    status.Visible = false
    task.wait(.22)
    local blackout = item("Frame",gui,0,0,1280,720)
    blackout.BackgroundColor3 = Color3.new(0,0,0)
    blackout.ZIndex = 100
    gui:SetAttribute("Phase","FadeOut")
    fade(blackout,1,0,1.15,mixLoading)
    music:Stop()
    drill:Stop()
    cover.Visible = false
    task.wait(.32)
    gui:SetAttribute("Phase","FadeIn")
    fade(blackout,0,1,1.4)
end
local ok,err = xpcall(start,debug.traceback)
if guard then guard:Disconnect() end
-- FirstHUD owns inventory in the mine.
if lobby and wasEnabled and not player:GetAttribute("Site") then
    pcall(function() starter:SetCoreGuiEnabled(backpack,true) end)
end
gui:Destroy()

if not ok then warn(err) end
