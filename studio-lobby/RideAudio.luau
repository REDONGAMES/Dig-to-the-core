-- Client-only. Door, drive and cutting follow animation time; footsteps follow actor time.
return function(stage)
 local group=Instance.new("Folder")
 group.Name="DrillRideAudio"
 group.Parent=stage
 local clips={}
 local function clip(name,id,low,mid,high)
  local s=Instance.new("Sound")
  s.Name=name
  s.SoundId="rbxassetid://"..id
  s.Volume=0
  local eq=Instance.new("EqualizerSoundEffect")
  eq.LowGain=low
  eq.MidGain=mid
  eq.HighGain=high
  eq.Parent=s
  s.Parent=group
  clips[name]=s
 end
 clip("Latch",9116728376,2,-1,-5)
 clip("Open",115683962919060,2,0,-4)
 clip("Close",86683751602089,2,0,-4)
 clip("Track",99095624539773,3,-2,-8)
 clip("Air",9113052976,-4,-1,-8)
 clip("Drive",199754867,4,-2,-11)
 clip("Spindle",9114241282,2,-3,-10)
 clip("Earth",9114084427,3,0,-3)
 clip("Dig",9114084044,3,0,-4)
 clip("Grit",9118770617,0,0,-6)
 clip("Stone",9125871199,3,-1,-5)
 clip("Chips",9118634451,2,-1,-6)
 clip("Bite",9117695765,3,-2,-9)
 local step=Instance.new("Sound")
 step.Name="Step"
 step.SoundId="rbxasset://sounds/action_jump_land.mp3"
 step.Volume=0
 step.Parent=group
 clips.Step=step
 task.spawn(function()
  pcall(function() game:GetService("ContentProvider"):PreloadAsync(group:GetChildren()) end)
 end)
 local hits={
  {.19,"Latch",.19,1.19,.46},{.24,"Open",.45,.98,1.26},
  {.28,"Track",.21,1.11,1.22},{1.41,"Latch",.23,.82,.56},
  {5.10,"Track",.16,1.38,1.03},{5.46,"Close",.47,1.39,1.15},
  {6.49,"Latch",.28,.79,.64},{6.54,"Air",.13,1.28,.7},
  {6.91,"Dig",.34,.86,1.24},{7.04,"Grit",.23,1.12,1.85},
  {7.29,"Earth",.32,1.08,.77},{7.92,"Earth",.24,.87,.91},
  {8.23,"Dig",.29,1.13,1.08},{8.68,"Stone",.35,.81,1.73},
  {8.75,"Bite",.22,.79,.89},{9.24,"Chips",.28,1.05,1.53},
  {9.64,"Bite",.16,.93,.78},{10.11,"Stone",.24,1.22,1.17},
  {10.41,"Grit",.19,.79,1.03},{10.55,"Air",.14,.86,1.02}
 }
 local steps={1.95,2.29,2.57,2.91,3.36,4.94}
 local active={}
 local j,k=1,1
 local function ramp(x) return math.clamp(x,0,1) end
 local function hit(name,vol,rate,len,age)
  if age>.18 then return end
  local s=clips[name]
  s.PlaybackSpeed=rate
  s.Volume=vol
  s.TimePosition=age*rate
  s:Play()
  active[s]={vol,len-age}
 end
 local last=0
 return function(real,t)
  if not group.Parent then return end
  if t>=11.65 then group:Destroy() return end
  local dt=math.max(0,t-last)
  last=t
  for s,state in active do
   state[2]-=dt
   s.Volume=state[1]*ramp(state[2]/.13)
   if state[2]<=0 then s:Stop() active[s]=nil end
  end
  while hits[j] and t>=hits[j][1] do
   local at,name,vol,rate,len=table.unpack(hits[j])
   hit(name,vol,rate,len,t-at)
   j+=1
  end
  while steps[k] and real>=steps[k] do
   hit("Step",.115,.94+.05*(k%3),.32,real-steps[k])
   k+=1
  end
  local power=ramp((t-6.08)/1.04)
  local release=ramp((t-10.47)/1.12)
  local load=ramp((t-8.67)/.29)
  local torque=power*(1-release)
  if torque>0 then
   local rpm=.42+.46*power-.09*load-.42*release+.017*math.sin(12.4*t)
   local drive,bit=clips.Drive,clips.Spindle
   drive.PlaybackSpeed=rpm
   bit.PlaybackSpeed=rpm*.89
   drive.Volume=.31*torque*(1+.06*math.sin(37.2*t))
   bit.Volume=(.13+.06*load)*torque
   if not drive.Playing then drive.Looped=true drive:Play() end
   if not bit.Playing then bit.Looped=true bit:Play() end
  elseif t>10.47 then
   clips.Drive:Stop()
   clips.Spindle:Stop()
  end
 end
end
