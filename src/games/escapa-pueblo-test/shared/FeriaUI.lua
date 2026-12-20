return function(ui,screen,hud,p,state,I,tabs,choose,panel,remote,edge,shade)
 local RS=game.ReplicatedStorage
 local catalog=require(game:GetService("ReplicatedStorage"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest").Catalogo)
 local T=I.t local new,btn,label,frame,round=ui.new,ui.button,ui.label,ui.frame,ui.round
 local gold,mint,ink,white="ffcf53","72ffde","201830","fff5e6"
 local open=ui.shortcut(hud,"PREMIOS","Premios",.645)
 local armed=nil
 local function view(idx)
  if not p:GetAttribute("Activo") or state:GetAttribute("Fase")~="Plaza" then return end
  choose(idx) panel.Visible=true
 end
 open.Activated:Connect(function() view(4) end)
 game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt,pl)
  if pl==p and prompt:GetAttribute("Panel") then view(prompt:GetAttribute("Panel")) end
 end)
 local function preview(parent,id,x,y,w,h)
  local vp=new("ViewportFrame",parent,{BackgroundTransparency=1,Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),Ambient=Color3.fromRGB(190,178,207),LightColor=Color3.fromRGB(255,232,193),LightDirection=Vector3.new(-.56,-.5,-1)})
  local model=RS.Premios[id]:Clone() model.Parent=vp
  local c=new("Camera",vp,{FieldOfView=42}) vp.CurrentCamera=c
  local cf,size=model:GetBoundingBox()
  local d=math.max(size.X,size.Y,size.Z)*(id=="Alfombra" and 1.09 or 1.45)
  c.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.27,id=="Alfombra" and 1.5 or .32,1)*d,cf.Position)
 end
 local cards={}
 local function reveal(it)
  if not panel.Visible or not tabs[4].Visible then return end
  local cover=round(frame(tabs[4],.035,.094,.93,.81,"16122e",.018),14)
  edge(cover,gold,3)
  cover.Active=true
  local function animate(o,d,tbl)
   game.TweenService:Create(o,TweenInfo.new(d,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),tbl):Play()
  end
  local u=UDim2.fromScale
  local msg=label(cover,it.name,.07,.055,.86,.115,gold)
  local art=frame(cover,.24,.17,.52,.61,ink,1)
  preview(art,it.id,0,0,1,1)
  local egg=it.slot=="Pet"
  local shell=round(frame(cover,.34,.22,.32,.51,egg and (it.id=="Zorro" and "ff995c" or "9666ef") or "a44936"),egg and 120 or 10)
  edge(shell,gold,3)
  local stripe=frame(shell,0,.44,1,.13,gold)
  label(shell,"★",.27,.24,.46,.53,white)
  art.Visible=false
  local result=label(cover,"",.05,.79,.9,.138,mint)
  task.delay(.38,function()
   if not cover.Parent then return end
   shell:Destroy()
   art.Position=u(.45,.4) art.Size=u(.1,.12) art.Visible=true
   animate(art,.38,{Position=u(.24,.17),Size=u(.52,.61)})
   for j=1,12 do
    local a=math.pi*j/6
    local star=label(cover,"★",.46,.41,.08,.11,j%2==0 and gold or mint)
    animate(star,.65,{Position=u(.46+.39*math.sin(a),.41+.29*math.cos(a)),TextTransparency=1,Rotation=140})
   end
   result.Text=T("¡Recibido!").."   •   ◆ "..(p:GetAttribute("Monedas") or 0)
  end)
  game.Debris:AddItem(cover,1.58)
 end
 local info=label(panel,"",.06,.942,.88,.047,"ffd1d5")
 local untilTime=0
 state.Aviso.OnClientEvent:Connect(function(txt)
  if panel.Visible and txt=="Te faltan monedas." then
   untilTime=os.clock()+2.4 info.Text=T(txt)
  end
 end)
 local function buy(id)
  if not p:GetAttribute(id) and armed~=id then armed=id return end
  armed=nil remote:FireServer("Canje",id)
 end
 local lobby=label(tabs[4],"Premio a elección • Mascotas y vuelo solo en la plaza",0,0,1,.081,mint)
 local balance=label(tabs[4],"",.06,.91,.88,.08,gold)
 for j,it in catalog.items do
  local x=(j-1)%3 local y=math.floor((j-1)/3)
  local a,tx=btn(tabs[4],"",.007+x*.333,.116+y*.395,.316,.354,ink,white)
  a.Name=it.id
  shade(a,({"ff714c","8549f8","278fd9","b12a99","d88a1a","0bbba8"})[j],"251839")
  edge(a,"b395e3",1.6)
  label(a,it.name,.035,.06,.93,.174,white)
  preview(a,it.id,.12,.23,.76,.50)
  local bar=round(frame(a,.057,.75,.886,.21,ink,.13),6)
  tx.Parent=bar tx.Position=UDim2.fromScale(.025,.08) tx.Size=UDim2.fromScale(.95,.84)
  cards[j]=tx
  p:GetAttributeChangedSignal(it.id):Connect(function() if p:GetAttribute(it.id) then reveal(it) end end)
  a.Activated:Connect(function()
   if p:GetAttribute(it.id) or it.price then buy(it.id) else choose(5) end
  end)
 end
 local pass=tabs[5]
 local title=label(pass,"",0,0,1,.103,gold)
 local track=round(frame(pass,.03,.135,.94,.039,ink))
 local fill=round(frame(track,0,0,0,1,mint))
 local stars={}
 local names={"Alfombra voladora","Rey polar","Corona del invierno","Ciervo de Medianoche"}
 for i,n in catalog.niveles do
  local x=.012+(i-1)*.249
  local a=round(frame(pass,x,.218,.228,.485,"312545"))
  shade(a,i==4 and "7134ab" or "255684","201633")
  edge(a,i==4 and gold or "8369bc")
  stars[i]=label(a,"",.045,.055,.91,.122,mint)
  if i==4 then
   local vp=new("ViewportFrame",a,{BackgroundTransparency=1,Position=UDim2.fromScale(.05,.17),Size=UDim2.fromScale(.90,.56),Ambient=Color3.fromRGB(186,179,199),LightColor=Color3.fromRGB(255,246,205),LightDirection=Vector3.new(.36,-.42,1)})
   local m=RS.Maniquies["5"]:Clone() m.Parent=vp
   local c=new("Camera",vp,{FieldOfView=45}) vp.CurrentCamera=c
   c.CFrame=CFrame.lookAt(Vector3.new(1.6,1.8,-7.7),Vector3.new(0,1,0))
  else preview(a,({"Alfombra","Rey","Corona"})[i],.018,.18,.966,.54) end
  local name=label(a,names[i],.045,.736,.91,.207,white) name.TextWrapped=true
 end
 local bar=round(frame(pass,.012,.757,.976,.225,ink)) shade(bar,"422658","282346")
 local detail=label(bar,"Recompensas exclusivas del pase",.034,.13,.525,.74,gold)
 detail.TextWrapped=true
 local robux,robuxTx=btn(bar,"",.589,.162,.382,.676,mint,ink) robux.Name="Premium"
 local demo=catalog.simulacion
 local price=nil
 local ms=game:GetService("MarketplaceService")
 if catalog.ventas and catalog.paseId>0 then task.spawn(function()
  local ok,info=pcall(ms.GetProductInfoAsync,ms,catalog.paseId,Enum.InfoType.GamePass)
  if ok and info.IsForSale then price=info.PriceInRobux end
 end) end
 robux.Activated:Connect(function()
  if p:GetAttribute("Pase") then
   if p:GetAttribute("Traje5") then remote:FireServer("Vestir",5) panel.Visible=false else choose(4) end
  elseif demo then remote:FireServer("Canje","Demo")
  elseif price and p:GetAttribute("PaseVerificado") and catalog.paseId>0 then ms:PromptGamePassPurchase(p,catalog.paseId) end
 end)
 local prev=0
 return function()
  info.Visible=os.clock()<untilTime
  local plaza=state:GetAttribute("Fase")=="Plaza"
  open.Visible=plaza
  local tab=panel.Visible and (tabs[4].Visible and 4 or tabs[5].Visible and 5) or 0
  if tab~=prev then armed=nil prev=tab end
  if tab==0 then return end
  local xp=p:GetAttribute("XP") or 0
  local coins=p:GetAttribute("Monedas") or 0
  balance.Text=plaza and "◆  "..coins.."      •      "..xp.." XP" or T("Disponible en la plaza")
  for j,it in catalog.items do
   local tx=cards[j]
   tx.TextColor3=Color3.fromHex(p:GetAttribute(it.id) and mint or gold)
   if p:GetAttribute(it.id) then tx.Text=T(p:GetAttribute(it.slot)==it.id and "Quitar" or "Equipar")
   elseif it.price then tx.Text=(armed==it.id and T("Confirmar").."  " or "").."◆ "..it.price
   else
    local need=it.id=="Alfombra" and 0 or it.id=="Rey" and 60 or 130
    tx.Text=T("Pase")..(need>0 and " • "..need.." XP" or " • Robux")
   end
  end
  local own=p:GetAttribute("Pase")
  title.Text=T("PASE DE BATALLA").."   /   "..xp.." XP"
  fill.Size=UDim2.fromScale(math.clamp(xp/250,0,1),1)
  for i,n in catalog.niveles do stars[i].Text=(own and xp>=n and "✓  " or "")..(n==0 and T("Al comprar") or n.." XP") end
  detail.Text=own and T("Pistas activas • Ganá XP jugando") or T(demo and "Prueba gratis • Pase permanente" or "Pase permanente • Pistas y premios")
  local ready=price and p:GetAttribute("PaseVerificado")==true
  robuxTx.Text=own and (p:GetAttribute("Traje5") and T("Vestir ciervo") or T("Ver premios")) or (demo and (T("Probar").." • "..catalog.pasePrueba.." Robux") or ready and price.." Robux" or price and T("No disponible") or T("Robux • Próximamente"))
  robux.Active=own or demo or ready==true robux.AutoButtonColor=robux.Active
  robux.BackgroundColor3=Color3.fromHex(robux.Active and mint or "dacbff")
 end
end