-- AAYAN MULTI v7
-- PLAYER JOIN/LEAVE AUTO REFRESH

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local TextChatService=game:GetService("TextChatService")

local LP=Players.LocalPlayer
local PG=LP:WaitForChild("PlayerGui")

local oldGui=PG:FindFirstChild("AAYAN_MULTI")
if oldGui then oldGui:Destroy() end

local Running=false
local Open=true
local Mode="LOOP"
local SwitchSecond=1
local Range=5
local Speed=12

-- Add your own Roblox animation asset ID here
local EmoteAssetId="rbxassetid://PASTE_ASSET_ID_HERE"
local EmoteSpeed=1
local EmoteTrack=nil

local AntiSit=false
local Fakeout=false

local Selected={}
local Buttons={}

local CurrentIndex=1
local Phase=0
local LastSwitch=0

local FakeoutBusy=false
local FakeoutNext=0

local ThemeIndex=1

local Themes={
 {Name="CYAN",Main=Color3.fromRGB(5,9,15),Panel=Color3.fromRGB(10,17,25),Button=Color3.fromRGB(13,23,33),Accent=Color3.fromRGB(0,240,255),Fill=Color3.fromRGB(0,190,235),Text=Color3.fromRGB(225,250,255)},
 {Name="PURPLE",Main=Color3.fromRGB(10,6,18),Panel=Color3.fromRGB(22,10,34),Button=Color3.fromRGB(31,14,45),Accent=Color3.fromRGB(210,55,255),Fill=Color3.fromRGB(175,45,255),Text=Color3.fromRGB(248,225,255)},
 {Name="RED",Main=Color3.fromRGB(18,5,8),Panel=Color3.fromRGB(35,10,15),Button=Color3.fromRGB(47,13,20),Accent=Color3.fromRGB(255,55,75),Fill=Color3.fromRGB(240,40,60),Text=Color3.fromRGB(255,230,235)},
 {Name="GREEN",Main=Color3.fromRGB(5,15,10),Panel=Color3.fromRGB(9,28,17),Button=Color3.fromRGB(12,39,23),Accent=Color3.fromRGB(50,255,130),Fill=Color3.fromRGB(25,220,100),Text=Color3.fromRGB(225,255,235)},
 {Name="GOLD",Main=Color3.fromRGB(17,13,5),Panel=Color3.fromRGB(32,25,8),Button=Color3.fromRGB(43,33,10),Accent=Color3.fromRGB(255,205,55),Fill=Color3.fromRGB(255,175,25),Text=Color3.fromRGB(255,247,220)},
 {Name="ORANGE",Main=Color3.fromRGB(18,8,4),Panel=Color3.fromRGB(34,17,8),Button=Color3.fromRGB(46,23,10),Accent=Color3.fromRGB(255,130,35),Fill=Color3.fromRGB(245,95,20),Text=Color3.fromRGB(255,238,220)},
 {Name="BLUE",Main=Color3.fromRGB(4,8,18),Panel=Color3.fromRGB(8,16,34),Button=Color3.fromRGB(11,24,48),Accent=Color3.fromRGB(55,145,255),Fill=Color3.fromRGB(35,110,240),Text=Color3.fromRGB(225,240,255)},
 {Name="PINK",Main=Color3.fromRGB(18,5,14),Panel=Color3.fromRGB(35,10,28),Button=Color3.fromRGB(47,13,38),Accent=Color3.fromRGB(255,75,185),Fill=Color3.fromRGB(240,50,165),Text=Color3.fromRGB(255,230,248)},
 {Name="WHITE",Main=Color3.fromRGB(14,14,16),Panel=Color3.fromRGB(28,28,31),Button=Color3.fromRGB(40,40,44),Accent=Color3.fromRGB(240,240,245),Fill=Color3.fromRGB(215,215,225),Text=Color3.fromRGB(255,255,255)},
 {Name="DARK",Main=Color3.fromRGB(3,4,7),Panel=Color3.fromRGB(10,11,15),Button=Color3.fromRGB(17,18,23),Accent=Color3.fromRGB(155,160,175),Fill=Color3.fromRGB(115,120,135),Text=Color3.fromRGB(235,235,242)},
 {Name="RAINBOW",Main=Color3.fromRGB(8,5,15),Panel=Color3.fromRGB(18,9,28),Button=Color3.fromRGB(27,13,39),Accent=Color3.fromRGB(255,0,255),Fill=Color3.fromRGB(0,255,255),Text=Color3.fromRGB(255,255,255)}
}

local function T()
 return Themes[ThemeIndex]
end

local function corner(o,r)
 local c=Instance.new("UICorner")
 c.CornerRadius=UDim.new(0,r)
 c.Parent=o
end

local function stroke(o,c,tr)
 local s=Instance.new("UIStroke")
 s.Thickness=1
 s.Color=c
 s.Transparency=tr or 0
 s.Parent=o
 return s
end

local function label(p,txt,sz,pos,font,fs)
 local x=Instance.new("TextLabel")
 x.Parent=p
 x.BackgroundTransparency=1
 x.Text=txt
 x.Size=sz
 x.Position=pos
 x.Font=font
 x.TextSize=fs
 x.TextColor3=T().Text
 x.TextXAlignment=Enum.TextXAlignment.Left
 return x
end

local Gui=Instance.new("ScreenGui")
Gui.Name="AAYAN_MULTI"
Gui.ResetOnSpawn=false
Gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
Gui.Parent=PG

local ClickSound=Instance.new("Sound")
ClickSound.Name="AAYAN_ClickSound"
ClickSound.SoundId="rbxassetid://226892749"
ClickSound.Volume=.55
ClickSound.Parent=Gui

local function PlayClick()
 if ClickSound.IsPlaying then
  ClickSound:Stop()
 end
 ClickSound:Play()
end

local NotifyHolder=Instance.new("Frame")
NotifyHolder.Size=UDim2.fromOffset(285,250)
NotifyHolder.Position=UDim2.new(1,-300,0,15)
NotifyHolder.BackgroundTransparency=1
NotifyHolder.Parent=Gui

local NL=Instance.new("UIListLayout")
NL.Padding=UDim.new(0,6)
NL.HorizontalAlignment=Enum.HorizontalAlignment.Right
NL.Parent=NotifyHolder

local function Notify(m)
 local n=Instance.new("TextLabel")
 n.Size=UDim2.fromOffset(265,38)
 n.BackgroundColor3=T().Main
 n.Text="  "..m
 n.TextColor3=T().Text
 n.TextXAlignment=Enum.TextXAlignment.Left
 n.Font=Enum.Font.SourceSans
 n.TextSize=10
 n.TextWrapped=true
 n.BorderSizePixel=0
 n.Position=UDim2.fromOffset(285,0)
 n.Parent=NotifyHolder

 corner(n,8)
 stroke(n,T().Accent,.25)

 TweenService:Create(
  n,
  TweenInfo.new(.25,Enum.EasingStyle.Quint),
  {Position=UDim2.fromOffset(0,0)}
 ):Play()

 task.delay(2.2,function()
  if n.Parent then
   local q=TweenService:Create(
    n,
    TweenInfo.new(.25),
    {
     Position=UDim2.fromOffset(285,0),
     TextTransparency=1
    }
   )
   q:Play()
   q.Completed:Wait()
   n:Destroy()
  end
 end)
end

local Toggle=Instance.new("ImageButton")
Toggle.Size=UDim2.fromOffset(52,52)
Toggle.Position=UDim2.new(0,15,.5,-80)
Toggle.BackgroundColor3=T().Main
Toggle.Image="rbxassetid://12492210502"
Toggle.BorderSizePixel=0
Toggle.Parent=Gui

corner(Toggle,26)
local TS=stroke(Toggle,T().Accent,0)

local Main=Instance.new("Frame")
Main.Size=UDim2.fromOffset(285,385)
Main.Position=UDim2.new(.5,-142,.5,-192)
Main.BackgroundColor3=T().Main
Main.BorderSizePixel=0
Main.Parent=Gui

corner(Main,14)

local MS=stroke(Main,T().Accent,0)
local inner=stroke(Main,T().Accent,.72)

local top=Instance.new("Frame")
top.Size=UDim2.new(1,-20,0,2)
top.Position=UDim2.fromOffset(10,8)
top.BackgroundColor3=T().Accent
top.BorderSizePixel=0
top.Parent=Main

local Title=label(
 Main,
 "AAYAN MULTI TARGET// V3",
 UDim2.new(1,-115,0,25),
 UDim2.fromOffset(14,14),
 Enum.Font.PermanentMarker,
 17
)

Title.TextColor3=T().Accent

local Sub=label(
 Main,
 "MADE BY AAYAN",
 UDim2.new(1,-30,0,14),
 UDim2.fromOffset(15,37),
 Enum.Font.SourceSans,
 9
)

Sub.TextColor3=Color3.fromRGB(125,145,155)

local Status=label(
 Main,
 "● SYSTEM READY",
 UDim2.fromOffset(120,16),
 UDim2.new(1,-130,0,15),
 Enum.Font.SourceSans,
 9
)

Status.TextXAlignment=Enum.TextXAlignment.Right
Status.TextColor3=T().Accent

local HL=Instance.new("Frame")
HL.Size=UDim2.new(1,-24,0,1)
HL.Position=UDim2.fromOffset(12,57)
HL.BackgroundColor3=T().Accent
HL.BorderSizePixel=0
HL.Parent=Main

local ThemeButton=Instance.new("TextButton")
ThemeButton.Size=UDim2.fromOffset(78,20)
ThemeButton.Position=UDim2.new(1,-90,0,23)
ThemeButton.BackgroundColor3=T().Button
ThemeButton.Text="THEME // "..T().Name
ThemeButton.Font=Enum.Font.SourceSans
ThemeButton.TextSize=9
ThemeButton.TextColor3=T().Accent
ThemeButton.AutoButtonColor=false
ThemeButton.BorderSizePixel=0
ThemeButton.Parent=Main

corner(ThemeButton,6)
local ThS=stroke(ThemeButton,T().Accent,.5)

local TargetPanel=Instance.new("Frame")
TargetPanel.Size=UDim2.fromOffset(175,168)
TargetPanel.Position=UDim2.fromOffset(9,61)
TargetPanel.BackgroundColor3=T().Panel
TargetPanel.BorderSizePixel=0
TargetPanel.Parent=Main

corner(TargetPanel,9)
local TrS=stroke(TargetPanel,T().Accent,.5)

local TargetTitle=label(
 TargetPanel,
 "TARGET FEED // PLAYERS",
 UDim2.new(1,-12,0,17),
 UDim2.fromOffset(7,6),
 Enum.Font.SourceSans,
 9
)

TargetTitle.TextColor3=T().Accent

local TargetCount=label(
 TargetPanel,
 "0 SELECTED",
 UDim2.fromOffset(75,15),
 UDim2.new(1,-82,0,6),
 Enum.Font.SourceSans,
 8
)

TargetCount.TextXAlignment=Enum.TextXAlignment.Right

local tl=Instance.new("Frame")
tl.Size=UDim2.new(1,-14,0,1)
tl.Position=UDim2.fromOffset(7,26)
tl.BackgroundColor3=T().Accent
tl.BackgroundTransparency=.65
tl.BorderSizePixel=0
tl.Parent=TargetPanel

local List=Instance.new("ScrollingFrame")
List.Size=UDim2.new(1,-10,1,-34)
List.Position=UDim2.fromOffset(5,31)
List.BackgroundTransparency=1
List.BorderSizePixel=0
List.ScrollBarThickness=2
List.ScrollBarImageColor3=T().Accent
List.CanvasSize=UDim2.fromOffset(0,0)
List.Parent=TargetPanel

local LL=Instance.new("UIListLayout")
LL.Padding=UDim.new(0,4)
LL.Parent=List

local ControlPanel=Instance.new("Frame")
ControlPanel.Size=UDim2.fromOffset(82,205)
ControlPanel.Position=UDim2.fromOffset(193,61)
ControlPanel.BackgroundColor3=T().Panel
ControlPanel.BorderSizePixel=0
ControlPanel.Parent=Main

corner(ControlPanel,9)
local CS=stroke(ControlPanel,T().Accent,.5)

local CT=label(
 ControlPanel,
 "CONTROL",
 UDim2.new(1,-10,0,17),
 UDim2.fromOffset(6,6),
 Enum.Font.SourceSans,
 9
)

CT.TextColor3=T().Accent

local cl=Instance.new("Frame")
cl.Size=UDim2.new(1,-12,0,1)
cl.Position=UDim2.fromOffset(6,26)
cl.BackgroundColor3=T().Accent
cl.BackgroundTransparency=.65
cl.BorderSizePixel=0
cl.Parent=ControlPanel

local Sliders={}

local function slider(y,name,min,max,val,cb)

 local L=label(
  ControlPanel,
  name.."  "..string.format("%.1f",val),
  UDim2.new(1,-10,0,13),
  UDim2.fromOffset(6,y),
  Enum.Font.SourceSans,
  8
 )

 local B=Instance.new("TextButton")
 B.Size=UDim2.new(1,-12,0,12)
 B.Position=UDim2.fromOffset(6,y+16)
 B.BackgroundColor3=Color3.fromRGB(32,38,46)
 B.Text=""
 B.BorderSizePixel=0
 B.AutoButtonColor=false
 B.Parent=ControlPanel

 corner(B,4)

 local F=Instance.new("Frame")
 F.Size=UDim2.new((val-min)/(max-min),0,1,0)
 F.BackgroundColor3=T().Fill
 F.BorderSizePixel=0
 F.Parent=B
 corner(F,4)

 local K=Instance.new("Frame")
 K.Size=UDim2.fromOffset(15,15)
 K.AnchorPoint=Vector2.new(.5,.5)
 K.Position=UDim2.new((val-min)/(max-min),0,.5,0)
 K.BackgroundColor3=Color3.fromRGB(240,245,255)
 K.BorderSizePixel=0
 K.Parent=B

 corner(K,8)

 local drag=false

 local function upd(x)

  local p=math.clamp(
   (x-B.AbsolutePosition.X)/B.AbsoluteSize.X,
   0,1
  )

  local v=min+(max-min)*p
  v=math.floor(v*10+.5)/10

  local q=(v-min)/(max-min)

  F.Size=UDim2.new(q,0,1,0)
  K.Position=UDim2.new(q,0,.5,0)

  L.Text=name.."  "..string.format("%.1f",v)

  cb(v)

 end

 B.InputBegan:Connect(function(i)

  if i.UserInputType==Enum.UserInputType.MouseButton1
  or i.UserInputType==Enum.UserInputType.Touch then

   PlayClick()
   drag=true
   upd(i.Position.X)

  end

 end)

 UIS.InputChanged:Connect(function(i)

  if drag
  and(
   i.UserInputType==Enum.UserInputType.MouseMovement
   or i.UserInputType==Enum.UserInputType.Touch
  )then

   upd(i.Position.X)

  end

 end)

 UIS.InputEnded:Connect(function(i)

  if i.UserInputType==Enum.UserInputType.MouseButton1
  or i.UserInputType==Enum.UserInputType.Touch then

   drag=false

  end

 end)

 table.insert(Sliders,{L=L,F=F})

end

slider(34,"SWITCH",.1,5,SwitchSecond,function(v)
 SwitchSecond=v
end)

slider(76,"RANGE",1,15,Range,function(v)
 Range=v
end)

slider(118,"SPEED",1,40,Speed,function(v)
 Speed=v
end)

slider(166,"EMOTE SPEED",0.1,3,EmoteSpeed,function(v)
 EmoteSpeed=v
 if EmoteTrack and EmoteTrack.IsPlaying then
  EmoteTrack:AdjustSpeed(EmoteSpeed)
 end
end)

local ModeButton=Instance.new("TextButton")
ModeButton.Size=UDim2.new(1,-12,0,23)
ModeButton.Position=UDim2.fromOffset(6,140)
ModeButton.BackgroundColor3=T().Button
ModeButton.Text="MODE // LOOP"
ModeButton.Font=Enum.Font.SourceSans
ModeButton.TextSize=9
ModeButton.TextColor3=T().Accent
ModeButton.AutoButtonColor=false
ModeButton.BorderSizePixel=0
ModeButton.Parent=ControlPanel

corner(ModeButton,6)
local MoS=stroke(ModeButton,T().Accent,.55)

local PT=label(
 Main,
 "ULTIMATE ENGAGEMENT PROTOCOLS",
 UDim2.new(1,-20,0,15),
 UDim2.fromOffset(10,270),
 Enum.Font.SourceSans,
 8
)

PT.TextColor3=T().Accent

local pl=Instance.new("Frame")
pl.Size=UDim2.new(1,-20,0,1)
pl.Position=UDim2.fromOffset(10,286)
pl.BackgroundColor3=T().Accent
pl.BackgroundTransparency=.65
pl.BorderSizePixel=0
pl.Parent=Main

local function button(x,txt)

 local b=Instance.new("TextButton")
 b.Size=UDim2.fromOffset(82,26)
 b.Position=UDim2.fromOffset(x,294)
 b.BackgroundColor3=T().Button
 b.Text=txt
 b.Font=Enum.Font.SourceSans
 b.TextSize=9
 b.TextColor3=T().Text
 b.AutoButtonColor=false
 b.BorderSizePixel=0
 b.Parent=Main

 corner(b,6)

 local s=stroke(b,T().Accent,.65)

 return b,s

end

local AntiSitButton,AntiS=button(10,"ANTI-SIT // OFF")
local FakeoutButton,FakeS=button(101,"FAKEOUT // OFF")
local Start,StartS=button(192,"▶ START")

local Footer=label(
 Main,
 "SYS // READY     TARGETS // 0     MODE // LOOP",
 UDim2.new(1,-20,0,14),
 UDim2.fromOffset(10,330),
 Enum.Font.SourceSans,
 8
)

Footer.TextXAlignment=Enum.TextXAlignment.Center
Footer.TextColor3=Color3.fromRGB(115,135,145)

local function avatar(id)

 local ok,x=pcall(function()
  return Players:GetUserThumbnailAsync(
   id,
   Enum.ThumbnailType.HeadShot,
   Enum.ThumbnailSize.Size48x48
  )
 end)

 return ok and x or ""

end

local function rainbow(i)
 return Color3.fromHSV(
  (os.clock()*.22+i*.13)%1,
  .9,
  1
 )
end

local function countSelected()

 local c=0

 for _,v in pairs(Selected) do
  if v then
   c+=1
  end
 end

 TargetCount.Text=c.." SELECTED"

 return c

end

-- PLAYER LIST
local function RefreshPlayers()

 -- OLD BUTTONS COMPLETELY CLEAR
 for _,b in pairs(Buttons) do
  if b and b.Parent then
   b:Destroy()
  end
 end

 table.clear(Buttons)

 local Seen={}

 for _,P in ipairs(Players:GetPlayers()) do

  -- local player skip
  if P~=LP
  and P.Parent==Players
  and not Seen[P.UserId] then

   Seen[P.UserId]=true

   local uid=P.UserId

   local B=Instance.new("TextButton")
   B.Size=UDim2.new(1,-3,0,38)
   B.BackgroundColor3=T().Button
   B.Text=""
   B.BorderSizePixel=0
   B.AutoButtonColor=false
   B:SetAttribute("PlayerUserId",uid)
   B.Parent=List

   corner(B,7)

   local A=Instance.new("ImageLabel")
   A.Size=UDim2.fromOffset(28,28)
   A.Position=UDim2.fromOffset(5,5)
   A.Image=""
   A.BackgroundColor3=T().Main
   A.BorderSizePixel=0
   A.Parent=B

   corner(A,14)

   local AS=stroke(A,T().Accent,.25)

   local N=label(
    B,
    P.DisplayName,
    UDim2.new(1,-65,0,14),
    UDim2.fromOffset(40,4),
    Enum.Font.SourceSans,
    10
   )

   local U=label(
    B,
    "@ "..P.Name,
    UDim2.new(1,-65,0,12),
    UDim2.fromOffset(40,19),
    Enum.Font.SourceSans,
    8
   )

   local C=label(
    B,
    "",
    UDim2.fromOffset(20,20),
    UDim2.new(1,-25,0,8),
    Enum.Font.SourceSansBold,
    12
   )

   C.TextXAlignment=Enum.TextXAlignment.Right

   local function update()

    if Selected[uid] then

     C.Text="✓"

     if T().Name=="RAINBOW" then

      local c=rainbow(uid%25)

      B.BackgroundColor3=c
      N.TextColor3=Color3.fromRGB(10,10,15)
      U.TextColor3=Color3.fromRGB(35,35,40)
      C.TextColor3=Color3.fromRGB(10,10,15)
      AS.Color=c

     else

      B.BackgroundColor3=T().Accent
      N.TextColor3=T().Main
      U.TextColor3=T().Main
      C.TextColor3=T().Main
      AS.Color=T().Main

     end

    else

     C.Text=""
     B.BackgroundColor3=T().Button
     N.TextColor3=T().Text
     U.TextColor3=Color3.fromRGB(135,150,158)
     AS.Color=T().Accent

    end

   end

   update()

   B.MouseButton1Click:Connect(function()

    -- Player leave kar chuka ho to select na ho
    if P.Parent~=Players then
     RefreshPlayers()
     return
    end

    PlayClick()

    Selected[uid]=not Selected[uid]

    update()
    countSelected()

    CurrentIndex=1
    Phase=0
    LastSwitch=os.clock()

    Notify(
     (Selected[uid]
      and "TARGET LOCKED // "
      or "TARGET RELEASED // ")
     ..P.DisplayName
    )

   end)

   Buttons[uid]=B

   -- Avatar async
   task.spawn(function()

    if P.Parent~=Players then
     return
    end

    local img=avatar(uid)

    if B
    and B.Parent
    and P.Parent==Players then

     A.Image=img

    end

   end)

  end

 end

 List.CanvasSize=UDim2.fromOffset(
  0,
  LL.AbsoluteContentSize.Y+5
 )

 countSelected()

end

-- INITIAL REFRESH
RefreshPlayers()


-- PLAYER JOIN = REFRESH
Players.PlayerAdded:Connect(function(P)

 task.defer(function()

  if P.Parent==Players then
   RefreshPlayers()
   Notify("PLAYER JOINED // TARGET FEED UPDATED")
  end

 end)

end)


-- PLAYER LEAVE = REFRESH
Players.PlayerRemoving:Connect(function(P)

 -- Selection remove
 Selected[P.UserId]=nil

 -- Old button immediately destroy
 local old=Buttons[P.UserId]

 if old and old.Parent then
  old:Destroy()
 end

 Buttons[P.UserId]=nil

 -- Movement target reset
 CurrentIndex=1
 Phase=0
 LastSwitch=os.clock()

 -- FULL LIST REFRESH
 task.defer(function()

  RefreshPlayers()

  Notify("PLAYER LEFT // TARGET FEED UPDATED")

 end)

end)


-- MODE
ModeButton.MouseButton1Click:Connect(function()

 PlayClick()

 Mode=
  Mode=="LOOP"
  and "FACE"
  or Mode=="FACE"
  and "BACK"
  or "LOOP"

 ModeButton.Text="MODE // "..Mode

 Phase=0

 Notify("MODE // "..Mode)

end)


-- ANTI SIT
local function AntiSitCheck()

 if not AntiSit then
  return
 end

 local c=LP.Character

 if not c then
  return
 end

 local h=c:FindFirstChildOfClass("Humanoid")

 if h then

  if h.Sit then
   h.Sit=false
  end

  if h:GetState()==Enum.HumanoidStateType.Seated then
   h:ChangeState(Enum.HumanoidStateType.GettingUp)
  end

 end

end


-- FAKEOUT
local function DoFakeout()

 if not Fakeout
 or FakeoutBusy
 or os.clock()<FakeoutNext then
  return
 end

 local c=LP.Character

 if not c then
  return
 end

 local r=c:FindFirstChild("HumanoidRootPart")

 if not r then
  return
 end

 FakeoutBusy=true

 local save=r.CFrame

 r.CFrame=
  save+
  Vector3.new(0,-1000,0)

 task.wait(.12)

 if r and r.Parent then
  r.CFrame=save
 end

 FakeoutNext=os.clock()+3
 FakeoutBusy=false

end


-- TARGETS
local function GetTargets()

 local targets={}
 local Seen={}

 for _,P in ipairs(Players:GetPlayers()) do

  if P~=LP
  and P.Parent==Players
  and Selected[P.UserId]
  and not Seen[P.UserId] then

   local c=P.Character

   if c then

    local h=c:FindFirstChildOfClass("Humanoid")
    local r=c:FindFirstChild("HumanoidRootPart")

    if h
    and h.Health>0
    and r then

     Seen[P.UserId]=true
     table.insert(targets,P)

    end

   end

  end

 end

 return targets

end


-- MOVEMENT
local function MoveTarget(Target,DT)

 local mc=LP.Character
 local tc=Target.Character

 if not mc or not tc then
  return
 end

 local mr=mc:FindFirstChild("HumanoidRootPart")
 local tr=tc:FindFirstChild("HumanoidRootPart")
 local th=tc:FindFirstChild("Head")

 if not mr or not tr then
  return
 end

 Phase+=DT*Speed

 if Mode=="FACE" then

  local mouth

  if th then
   mouth=
    th.Position-
    th.CFrame.UpVector*
    (th.Size.Y*.20)
  else
   mouth=tr.Position
  end

  local forward=
   th and th.CFrame.LookVector
   or tr.CFrame.LookVector

  local amount=
   math.sin(Phase)*
   math.min(Range*.25,1.5)

  local desired=
   mouth+
   forward*
   (Range+amount)

  local torso=
   mc:FindFirstChild("LowerTorso")
   or mc:FindFirstChild("Torso")

  local bodyOffset=Vector3.zero

  if torso then
   bodyOffset=
    torso.CFrame.UpVector*
    (torso.Size.Y/2)
  end

  local bodyPoint=
   mr.Position-bodyOffset

  local offset=
   mr.Position-bodyPoint

  local facing=
   CFrame.lookAt(desired,mouth)

  local finalPos=
   desired+offset

  mr.CFrame=
   CFrame.new(finalPos)*
   facing.Rotation

 elseif Mode=="BACK" then

  local amount=
   math.sin(Phase)*
   math.min(Range*.25,1.5)

  local pos=
   tr.Position-
   tr.CFrame.LookVector*
   (Range+amount)

  mr.CFrame=
   CFrame.lookAt(pos,tr.Position)

 else

  local face=
   th
   and(
    th.Position+
    th.CFrame.LookVector*
    Range
   )
   or(
    tr.Position+
    tr.CFrame.LookVector*
    Range
   )

  local back=
   tr.Position-
   tr.CFrame.LookVector*
   Range

  local a=
   (math.sin(Phase)+1)/2

  local pos=
   face:Lerp(back,a)

  mr.CFrame=
   CFrame.lookAt(pos,tr.Position)

 end

end


-- START / STOP
Start.MouseButton1Click:Connect(function()

 PlayClick()

 Running=not Running

 if Running then

  Start.Text="■ STOP"
  Start.BackgroundColor3=T().Accent
  Start.TextColor3=T().Main
  Status.Text="● SYSTEM ACTIVE"

  CurrentIndex=1
  Phase=0
  LastSwitch=os.clock()

  Notify("MULTI SYSTEM // STARTED")

 else

  
  
  Start.Text="▶ START"
  Start.BackgroundColor3=T().Button
  Start.TextColor3=T().Text
  Status.Text="● SYSTEM READY"

  -- STOP = movement completely OFF
  CurrentIndex=1
  Phase=0
  LastSwitch=os.clock()

  Notify("MULTI SYSTEM // STOPPED")

 end

end)


-- ANTI-SIT
local function AntiSitCheck()

 if not AntiSit then
  return
 end

 local c=LP.Character

 if not c then
  return
 end

 local h=c:FindFirstChildOfClass("Humanoid")

 if h then

  if h.Sit then
   h.Sit=false
  end

  if h:GetState()==Enum.HumanoidStateType.Seated then
   h:ChangeState(Enum.HumanoidStateType.GettingUp)
  end

 end

end


-- FAKEOUT
local function DoFakeout()

 if not Fakeout
 or FakeoutBusy
 or os.clock()<FakeoutNext then
  return
 end

 local c=LP.Character

 if not c then
  return
 end

 local r=c:FindFirstChild("HumanoidRootPart")

 if not r then
  return
 end

 FakeoutBusy=true

 local save=r.CFrame

 r.CFrame=
  save+
  Vector3.new(0,-1000,0)

 task.wait(.12)

 if r and r.Parent then
  r.CFrame=save
 end

 FakeoutNext=os.clock()+3
 FakeoutBusy=false

end


-- TARGETS
local function GetTargets()

 local targets={}
 local Seen={}

 for _,P in ipairs(Players:GetPlayers()) do

  if P~=LP
  and P.Parent==Players
  and Selected[P.UserId]
  and not Seen[P.UserId] then

   local c=P.Character

   if c then

    local h=c:FindFirstChildOfClass("Humanoid")
    local r=c:FindFirstChild("HumanoidRootPart")

    if h
    and h.Health>0
    and r then

     Seen[P.UserId]=true
     table.insert(targets,P)

    end

   end

  end

 end

 return targets

end


-- MOVEMENT
local function MoveTarget(Target,DT)

 local mc=LP.Character
 local tc=Target.Character

 if not mc or not tc then
  return
 end

 local mr=mc:FindFirstChild("HumanoidRootPart")
 local tr=tc:FindFirstChild("HumanoidRootPart")
 local th=tc:FindFirstChild("Head")

 if not mr or not tr then
  return
 end

 Phase+=DT*Speed

 if Mode=="FACE" then

  local mouth

  if th then
   mouth=
    th.Position-
    th.CFrame.UpVector*
    (th.Size.Y*.20)
  else
   mouth=tr.Position
  end

  local forward=
   th and th.CFrame.LookVector
   or tr.CFrame.LookVector

  local amount=
   math.sin(Phase)*
   math.min(Range*.25,1.5)

  local desired=
   mouth+
   forward*
   (Range+amount)

  local torso=
   mc:FindFirstChild("LowerTorso")
   or mc:FindFirstChild("Torso")

  local bodyOffset=Vector3.zero

  if torso then
   bodyOffset=
    torso.CFrame.UpVector*
    (torso.Size.Y/2)
  end

  local bodyPoint=
   mr.Position-bodyOffset

  local offset=
   mr.Position-bodyPoint

  local facing=
   CFrame.lookAt(desired,mouth)

  local finalPos=
   desired+offset

  mr.CFrame=
   CFrame.new(finalPos)*
   facing.Rotation

 elseif Mode=="BACK" then

  local amount=
   math.sin(Phase)*
   math.min(Range*.25,1.5)

  local pos=
   tr.Position-
   tr.CFrame.LookVector*
   (Range+amount)

  mr.CFrame=
   CFrame.lookAt(pos,tr.Position)

 else

  local face=
   th
   and(
    th.Position+
    th.CFrame.LookVector*
    Range
   )
   or(
    tr.Position+
    tr.CFrame.LookVector*
    Range
   )

  local back=
   tr.Position-
   tr.CFrame.LookVector*
   Range

  local a=
   (math.sin(Phase)+1)/2

  local pos=
   face:Lerp(back,a)

  mr.CFrame=
   CFrame.lookAt(pos,tr.Position)

 end

end


-- ANTI-SIT BUTTON
AntiSitButton.MouseButton1Click:Connect(function()

 PlayClick()

 AntiSit=not AntiSit

 AntiSitButton.Text=
  "ANTI-SIT // "
  ..(AntiSit and "ON" or "OFF")

 Notify(
  "ANTI-SIT // "
  ..(AntiSit and "ENABLED" or "DISABLED")
 )

end)


-- FAKEOUT BUTTON
FakeoutButton.MouseButton1Click:Connect(function()

 PlayClick()

 Fakeout=not Fakeout

 FakeoutButton.Text=
  "FAKEOUT // "
  ..(Fakeout and "ON" or "OFF")

 if Fakeout then
  FakeoutNext=os.clock()+3
 end

 Notify(
  "FAKEOUT // "
  ..(Fakeout and "ENABLED" or "DISABLED")
 )

end)


-- MODE
ModeButton.MouseButton1Click:Connect(function()

 PlayClick()

 Mode=
  Mode=="LOOP"
  and "FACE"
  or Mode=="FACE"
  and "BACK"
  or "LOOP"

 ModeButton.Text="MODE // "..Mode

 Phase=0

 Notify("MODE // "..Mode)

end)


-- THEME
local function ApplyTheme()

 local t=T()

 Main.BackgroundColor3=t.Main

 MS.Color=t.Accent
 inner.Color=t.Accent
 top.BackgroundColor3=t.Accent
 HL.BackgroundColor3=t.Accent

 Title.TextColor3=t.Accent

 ThemeButton.BackgroundColor3=t.Button
 ThemeButton.TextColor3=t.Accent
 ThemeButton.Text="THEME // "..t.Name
 ThS.Color=t.Accent

 TargetPanel.BackgroundColor3=t.Panel
 TrS.Color=t.Accent
 TargetTitle.TextColor3=t.Accent
 tl.BackgroundColor3=t.Accent
 List.ScrollBarImageColor3=t.Accent

 ControlPanel.BackgroundColor3=t.Panel
 CS.Color=t.Accent
 CT.TextColor3=t.Accent
 cl.BackgroundColor3=t.Accent

 ModeButton.BackgroundColor3=t.Button
 ModeButton.TextColor3=t.Accent
 ModeButton.Text="MODE // "..Mode
 MoS.Color=t.Accent

 PT.TextColor3=t.Accent
 pl.BackgroundColor3=t.Accent

 AntiSitButton.BackgroundColor3=t.Button
 AntiSitButton.TextColor3=t.Text
 AntiS.Color=t.Accent

 FakeoutButton.BackgroundColor3=t.Button
 FakeoutButton.TextColor3=t.Text
 FakeS.Color=t.Accent

 StartS.Color=t.Accent

 if Running then

  Start.BackgroundColor3=t.Accent
  Start.TextColor3=t.Main

 else

  Start.BackgroundColor3=t.Button
  Start.TextColor3=t.Text

 end

 for _,sl in ipairs(Sliders) do

  sl.L.TextColor3=t.Text
  sl.F.BackgroundColor3=t.Fill

 end

 TS.Color=t.Accent

 -- Theme change ke baad player list bhi refresh
 RefreshPlayers()

end


-- THEME BUTTON
ThemeButton.MouseButton1Click:Connect(function()

 PlayClick()

 ThemeIndex=
  ThemeIndex%#Themes+1

 ApplyTheme()

 Notify("THEME // "..T().Name)

end)


-- LOCAL PLAYER EMOTE
-- Plays only while the local player's Humanoid is moving from normal input.
local function LoadLocalEmote(character)
  EmoteTrack=nil
  local humanoid=character and character:FindFirstChildOfClass("Humanoid")
  if not humanoid then return end

  local animator=humanoid:FindFirstChildOfClass("Animator")
  if not animator then
    animator=Instance.new("Animator")
    animator.Parent=humanoid
  end

  if EmoteAssetId=="" or EmoteAssetId:find("PASTE_ASSET_ID_HERE") then
    return
  end

  local animation=Instance.new("Animation")
  animation.AnimationId=EmoteAssetId

  local ok,track=pcall(function()
    return animator:LoadAnimation(animation)
  end)

  if ok and track then
    EmoteTrack=track
    EmoteTrack.Looped=true
    EmoteTrack.Priority=Enum.AnimationPriority.Movement
  end
end

if LP.Character then
  task.defer(LoadLocalEmote,LP.Character)
end

LP.CharacterAdded:Connect(function(character)
  task.wait(0.5)
  LoadLocalEmote(character)
end)

RunService.Heartbeat:Connect(function()
  local character=LP.Character
  local humanoid=character and character:FindFirstChildOfClass("Humanoid")
  if not humanoid or not EmoteTrack then return end

  if humanoid.MoveDirection.Magnitude>0.05 then
    if not EmoteTrack.IsPlaying then
      EmoteTrack:Play(0.1)
    end
    EmoteTrack:AdjustSpeed(EmoteSpeed)
  elseif EmoteTrack.IsPlaying then
    EmoteTrack:Stop(0.1)
  end
end)


-- PLAYER MOVEMENT LOOP
RunService.Heartbeat:Connect(function(DT)

 AntiSitCheck()

 if Fakeout and Running then
  DoFakeout()
 end

 if not Running or FakeoutBusy then
  return
 end

 local targets=GetTargets()

 Footer.Text=
  "SYS // ACTIVE     TARGETS // "
  ..#targets..
  "     MODE // "
  ..Mode

 -- No selected/current players = movement OFF
 if #targets==0 then

  CurrentIndex=1
  Phase=0

  return

 end

 if CurrentIndex>#targets then
  CurrentIndex=1
 end

 if os.clock()-LastSwitch>=SwitchSecond then

  LastSwitch=os.clock()

  CurrentIndex+=1

  if CurrentIndex>#targets then
   CurrentIndex=1
  end

  Phase=0

 end

 local Target=targets[CurrentIndex]

 -- Sirf currently selected player
 if Target
 and Target.Parent==Players
 and Selected[Target.UserId] then

  MoveTarget(Target,DT)

 end

end)


-- OPEN / CLOSE
local OpenPos=
 UDim2.new(.5,-142,.5,-192)

local ClosedPos=
 UDim2.new(.5,-142,.5,30)

local function OpenGUI()

 Main.Visible=true
 Main.Position=ClosedPos
 Main.Size=UDim2.fromOffset(275,375)

 TweenService:Create(
  Main,
  TweenInfo.new(
   .35,
   Enum.EasingStyle.Quint,
   Enum.EasingDirection.Out
  ),
  {
   Position=OpenPos,
   Size=UDim2.fromOffset(285,385)
  }
 ):Play()

end

local function CloseGUI()

 local q=TweenService:Create(
  Main,
  TweenInfo.new(
   .28,
   Enum.EasingStyle.Quint,
   Enum.EasingDirection.In
  ),
  {
   Position=ClosedPos,
   Size=UDim2.fromOffset(275,375)
  }
 )

 q:Play()

 q.Completed:Connect(function()

  if not Open then
   Main.Visible=false
  end

 end)

end


-- TOGGLE
Toggle.MouseButton1Click:Connect(function()

 PlayClick()

 Open=not Open

 if Open then

  OpenGUI()
  Notify("HUD // OPENED")

 else

  CloseGUI()
  Notify("HUD // CLOSED")

 end

end)


-- MAIN GUI DRAG
local dragging=false
local ds,ms

Title.InputBegan:Connect(function(i)

 if i.UserInputType==Enum.UserInputType.MouseButton1
 or i.UserInputType==Enum.UserInputType.Touch then

  dragging=true
  ds=i.Position
  ms=Main.Position

 end

end)

UIS.InputChanged:Connect(function(i)

 if dragging
 and(
  i.UserInputType==Enum.UserInputType.MouseMovement
  or i.UserInputType==Enum.UserInputType.Touch
 )then

  local d=i.Position-ds

  Main.Position=
   ms+
   UDim2.fromOffset(d.X,d.Y)

 end

end)

UIS.InputEnded:Connect(function(i)

 if i.UserInputType==Enum.UserInputType.MouseButton1
 or i.UserInputType==Enum.UserInputType.Touch then

  dragging=false

 end

end)


-- TOGGLE DRAG
local dt=false
local dts,tp

Toggle.InputBegan:Connect(function(i)

 if i.UserInputType==Enum.UserInputType.MouseButton1
 or i.UserInputType==Enum.UserInputType.Touch then

  dt=true
  dts=i.Position
  tp=Toggle.Position

 end

end)

UIS.InputChanged:Connect(function(i)

 if dt
 and(
  i.UserInputType==Enum.UserInputType.MouseMovement
  or i.UserInputType==Enum.UserInputType.Touch
 )then

  local d=i.Position-dts

  Toggle.Position=
   tp+
   UDim2.fromOffset(d.X,d.Y)

 end

end)

UIS.InputEnded:Connect(function(i)

 if i.UserInputType==Enum.UserInputType.MouseButton1
 or i.UserInputType==Enum.UserInputType.Touch then

  dt=false

 end

end)


-- RAINBOW EFFECT
task.spawn(function()

 while Gui.Parent do

  if T().Name=="RAINBOW" then

   local rgb=
    Color3.fromHSV(
     (os.clock()*.10)%1,
     .8,
     1
    )

   MS.Color=rgb
   TS.Color=rgb
   Title.TextColor3=rgb

   ThemeButton.TextColor3=rgb
   ThS.Color=rgb

   TargetTitle.TextColor3=rgb
   TrS.Color=rgb

   CS.Color=rgb
   CT.TextColor3=rgb

   ModeButton.TextColor3=rgb
   MoS.Color=rgb

   PT.TextColor3=rgb

   for _,sl in ipairs(Sliders) do
    sl.F.BackgroundColor3=rgb
   end

   for uid,B in pairs(Buttons) do

    if Selected[uid]
    and B
    and B.Parent then

     B.BackgroundColor3=
      rainbow(uid%25)

    end

   end

  else

   -- Normal themes = theme accent only
   for uid,B in pairs(Buttons) do

    if Selected[uid]
    and B
    and B.Parent then

     B.BackgroundColor3=T().Accent

    end

   end

  end

  task.wait(.04)

 end

end)


-- SYSTEM LOADED
task.delay(.5,function()

 local msg=
  ""

 pcall(function()

  if TextChatService.ChatVersion==
   Enum.ChatVersion.TextChatService then

   local channels=
    TextChatService:WaitForChild("TextChannels")

   local c=
    channels:FindFirstChild("RBXGeneral")

   if c then
    c:SendAsync(msg)
   end

  end

 end)

 Notify("AAYAN MULTI // SYSTEM LOADED")

end)