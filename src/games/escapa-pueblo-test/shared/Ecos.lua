local RS=game.ReplicatedStorage
local Run=game:GetService("RunService")
local player=game.Players.LocalPlayer
local rng=Random.new()
local function wire(a,b)
 local w=Instance.new("Wire") w.SourceInstance=a w.TargetInstance=b w.Parent=a return w
end
local function source(name,parent,target,loop)
 local p=Instance.new("AudioPlayer")
 p.Name=name p.Volume=0 p.Asset=RS:WaitForChild(name).SoundId p.Looping=loop==true p.Parent=parent
 wire(p,target) return p
end
local function play(p,volume,rate)
 if p.IsPlaying then p:Stop() end
 p.TimePosition=0 p.Volume=volume p.PlaybackSpeed=rate p:Play()
end
return function(output,state,muted)
 local listener=Instance.new("AudioListener")
 listener.Name="Oídos" listener.AudioInteractionGroup="Cosechador" listener.Parent=workspace.CurrentCamera
 wire(listener,output)
 local effects={}
 local noise={CampanaAlarma=source("CampanaAlarma",game.SoundService,output),Quiebre=source("Quiebre",game.SoundService,output),Cepo=source("Crujido",game.SoundService,output)}
 state:WaitForChild("Susto").OnClientEvent:Connect(function(id,v)
  local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if noise[id] and r then
   local level=math.clamp(1-(r.Position-v).Magnitude/130,.04,1)
   play(noise[id],.61*level,id=="Cepo" and 1.39 or .88)
  end
 end)
 local rush=source("Aliento",game.SoundService,output)
 local nextRush=0
 local torch=nil
 local sleigh=source("Cascabeles",game.SoundService,output)
 local chimes=source("Campanas",game.SoundService,output,true)
 local nextRing=0
 local lower=source("Subsuelo",game.SoundService,output,true)
 local pulse=source("Pulso",game.SoundService,output,true)
 local creak=source("Crujido",game.SoundService,output)
 local grading=Instance.new("ColorCorrectionEffect") grading.Name="Frío" grading.Parent=workspace.CurrentCamera
 local function attach(m,anchor)
  local emitter=Instance.new("AudioEmitter") emitter.Name="Pasos" emitter.AudioInteractionGroup="Cosechador"
  emitter:SetDistanceAttenuation({[0]=1,[10]=.94,[25]=.72,[50]=.41,[82]=.12,[100]=0})
  emitter.Parent=anchor
  effects[m]={anchor=anchor,step=source("Pisada",emitter,emitter),breath=source("Aliento",emitter,emitter),nextBreath=0,vol=0}
  m.Destroying:Once(function() effects[m]=nil end)
 end
 local function step(m,leg)
  local a=effects[m]
  if not a or a.vol<.01 then return end
  play(a.step,math.min(.86,a.vol*.93),(leg==1 and .79 or .7)+rng:NextNumber(-.045,.045))
 end
 local last,nextCreak,nextLight=0,0,0
 local old=0
 local function fade(p,to,speed)
  p.Volume+=(to-p.Volume)*.18
  if to>.005 and not p.IsPlaying then p:Play() end
  if to==0 and p.Volume<.006 and p.IsPlaying then p:Stop() end
  p.PlaybackSpeed=speed
 end
 Run.Heartbeat:Connect(function()
  local t=os.clock() if t-last<.075 then return end last=t
  local phase=state:GetAttribute("Fase")
  local plaza=(phase=="Plaza" or phase=="Grupo") and not muted()
  fade(chimes,plaza and .14 or 0,.72)
  if plaza and t>=nextRing and not sleigh.IsPlaying then
   play(sleigh,.24,rng:NextNumber(.76,.94))
   nextRing=t+rng:NextNumber(12,19)
  elseif not plaza then
   if sleigh.IsPlaying then sleigh:Stop() end
   nextRing=0
  end
  local active=player:GetAttribute("Activo") and not player:GetAttribute("Fuera") and not player:GetAttribute("Gano")
  local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local inside=active and phase=="Casa" and r~=nil
  if inside and (not torch or torch.Parent~=r) then
   if torch then torch:Destroy() end
   torch=Instance.new("PointLight") torch.Name="Lumbre" torch.Range=13 torch.Brightness=.76 torch.Color=Color3.fromHex("ffdfb4") torch.Parent=r
  elseif not inside and torch then torch:Destroy() torch=nil end
  local low=inside and r.Position.Y< -5
  local hidden=player:GetAttribute("Dentro")~=nil
  local danger=0
  for m,a in effects do
   if not m.Parent then effects[m]=nil continue end
   if not active or not r then a.vol=0 a.breath.Volume=0 continue end
   local delta=r.Position-a.anchor.Position
   local d=delta.Magnitude
   local level=math.abs(delta.Y)>13 and .32 or 1
   local pursuit=m:GetAttribute("Conducta")=="Caza"
   local v=math.clamp(1-d/81,0,1)*level
   if pursuit then v=math.min(1,v*1.28) end
   if m:GetAttribute("Carrera") then
    v=math.min(1,v+.24)
    if t>nextRush and d<48 then play(rush,.47*v,1.32) nextRush=t+4.4 end
   end
   a.vol=level*(.39+.49*v)*(hidden and .76 or 1)
   if d>100 then a.vol=0 end
   danger=math.max(danger,v)
   if v>.35 and t>a.nextBreath then
    play(a.breath,.43*v,rng:NextNumber(.79,.91))
    a.nextBreath=t+rng:NextNumber(5.8,9)
   end
   if a.breath.IsPlaying then a.breath.Volume=.46*v end
  end
  fade(lower,low and not muted() and .22 or 0,.82)
  fade(pulse,(inside or phase=="Noche") and not muted() and math.max(0,danger-.26)*.66 or 0,.74+danger*.62)
  if inside and t>nextCreak then
   nextCreak=t+rng:NextNumber(10,18)
   play(creak,low and .23 or .14,rng:NextNumber(.62,.89))
  end
  old+=((low and 1 or 0)-old)*.16
  grading.TintColor=Color3.new(1-.19*old,1-.041*old,1)
  grading.Contrast=.079*old grading.Saturation=-.25*old
 end)
 return {attach=attach,step=step}
end